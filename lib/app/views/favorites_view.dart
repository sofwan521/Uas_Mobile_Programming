import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/demo_session_controller.dart';
import '../routes/app_routes.dart';
import '../widgets/common.dart';
import '../widgets/demo_ui.dart';

class FavoritesView extends GetView<DemoSessionController> {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context) => PageContent(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Favorites', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 6),
        Obx(() => Text('${controller.favorites.length} saved movies')),
        const SizedBox(height: 18),
        Obx(() {
          if (!controller.favoritesReady.value) {
            return const Center(child: CircularProgressIndicator());
          }
          if (controller.favoriteMovies.isEmpty) {
            return const CinemaPanel(
              child: Text('No favorites yet. Save movies from their details.'),
            );
          }
          return Column(
            children: controller.favoriteMovies
                .map(
                  (movie) => Padding(
                    key: Key('favorite-${movie.id}'),
                    padding: const EdgeInsets.only(bottom: 16),
                    child: MovieIdentity(
                      movie: movie,
                      onTitleTap: () =>
                          Get.toNamed(AppRoutes.movie, arguments: movie),
                      children: [
                        SmallAction(
                          label: 'Remove favorite',
                          destructive: true,
                          onPressed: () => controller.toggleFavorite(movie),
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
