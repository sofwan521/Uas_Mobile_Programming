import 'dart:async';

import 'package:get/get.dart';

import '../models/movie.dart';
import '../repositories/movie_repository.dart';
import '../services/recommendation_notifications.dart';
import 'demo_session_controller.dart';

class RecommendationsController extends GetxController {
  RecommendationsController(this.repository, this.session);

  final MovieRepository repository;
  final DemoSessionController session;
  final recommendations = <Movie>[].obs;
  final loading = false.obs;
  final error = ''.obs;
  final notificationsEnabled = false.obs;
  final notificationMessage = ''.obs;

  String get genre => session.favoriteGenre;

  @override
  void onInit() {
    super.onInit();
    unawaited(_readNotificationSetting());
    unawaited(load());
  }

  Future<void> _readNotificationSetting() async {
    notificationsEnabled.value = await RecommendationNotifications.isEnabled(
      session.favoriteStorageScope,
    );
  }

  Future<void> load() async {
    if (loading.value) return;
    loading.value = true;
    error.value = '';
    try {
      if (session.onlineReviews && !session.reviewsReady.value) {
        await session.loadReviews();
      }
      if (session.onlineReviews && !session.reviewsReady.value) {
        recommendations.clear();
        return;
      }
      final pickedGenre = genre;
      if (pickedGenre == 'Not available') {
        recommendations.clear();
        return;
      }
      final seen = session.reviews.map((review) => review.movieId).toSet();
      final excluded = {...seen, ...session.watchlist, ...session.favorites};
      final found = await repository.recommendationsForGenre(pickedGenre);
      recommendations.assignAll(
        found.where((movie) => !excluded.contains(movie.id)).take(20),
      );
      if (recommendationsEnabled && recommendations.isNotEmpty) {
        unawaited(
          RecommendationNotifications.maybeShowOncePerDay(
            owner: session.favoriteStorageScope,
            genre: pickedGenre,
            movieTitle: recommendations.first.title,
          ),
        );
      }
    } catch (failure) {
      error.value = failure.toString();
    } finally {
      loading.value = false;
    }
  }

  bool get recommendationsEnabled => notificationsEnabled.value;

  Future<void> enableNotifications() async {
    notificationMessage.value = '';
    try {
      final granted = await RecommendationNotifications.requestAndEnable(
        session.favoriteStorageScope,
      );
      notificationsEnabled.value = granted;
      notificationMessage.value = granted
          ? 'Daily movie recommendations are enabled.'
          : 'Allow notifications in Android settings to receive movie picks.';
      if (granted && recommendations.isEmpty) await load();
      if (granted && recommendations.isNotEmpty) {
        await RecommendationNotifications.maybeShowOncePerDay(
          owner: session.favoriteStorageScope,
          genre: genre,
          movieTitle: recommendations.first.title,
        );
      }
    } catch (_) {
      notificationMessage.value = 'Unable to enable notifications.';
    }
  }
}
