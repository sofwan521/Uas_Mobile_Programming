import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/demo_session_controller.dart';
import '../controllers/recommendations_controller.dart';
import '../routes/app_routes.dart';
import '../widgets/common.dart';
import '../widgets/demo_ui.dart';

class RecommendationsView extends GetView<RecommendationsController> {
  const RecommendationsView({super.key});

  @override
  Widget build(BuildContext context) => PageContent(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('For You', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 6),
        Obx(
          () => Text(
            controller.genre == 'Not available'
                ? 'Based on your 4–5 star reviews'
                : 'Because you enjoyed ${controller.genre}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: 10),
        Obx(
          () => Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: controller.enableNotifications,
                icon: Icon(
                  controller.notificationsEnabled.value
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_none_outlined,
                ),
                label: Text(
                  controller.notificationsEnabled.value
                      ? 'Notifications on'
                      : 'Enable notifications',
                ),
              ),
              TextButton.icon(
                onPressed: controller.load,
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh'),
              ),
            ],
          ),
        ),
        Obx(
          () => controller.notificationMessage.value.isEmpty
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(controller.notificationMessage.value),
                ),
        ),
        const SizedBox(height: 10),
        Obx(() {
          if (controller.loading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          if (controller.error.value.isNotEmpty) {
            return CinemaPanel(child: Text(controller.error.value));
          }
          if (controller.genre == 'Not available') {
            return const CinemaPanel(
              child: Text(
                'Write a review and rate a movie 4 or 5 stars to get genre-based picks.',
              ),
            );
          }
          if (controller.recommendations.isEmpty) {
            return const CinemaPanel(
              child: Text('No matching movies found for this genre yet.'),
            );
          }
          final session = Get.find<DemoSessionController>();
          return Column(
            children: controller.recommendations
                .map(
                  (movie) => Padding(
                    key: Key('recommendation-${movie.id}'),
                    padding: const EdgeInsets.only(bottom: 16),
                    child: MovieIdentity(
                      movie: movie,
                      onTitleTap: () =>
                          Get.toNamed(AppRoutes.movie, arguments: movie),
                      children: [
                        Wrap(
                          spacing: 6,
                          children: [
                            SmallAction(
                              label: 'Details',
                              onPressed: () => Get.toNamed(
                                AppRoutes.movie,
                                arguments: movie,
                              ),
                            ),
                            SmallAction(
                              label: session.isFavorite(movie.id)
                                  ? 'Saved'
                                  : 'Favorite',
                              onPressed: () => session.toggleFavorite(movie),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          );
        }),
      ],
    ),
  );
}
