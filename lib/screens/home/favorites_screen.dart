import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/posts_controller.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/post_card.dart';
import 'post_details_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => Get.find<PostsController>().loadFavorites());
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PostsController>(
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('المفضلة'),
            actions: [
              IconButton(
                onPressed: controller.loadFavorites,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: controller.loading
              ? const Center(child: CircularProgressIndicator())
              : controller.favorites.isEmpty
                  ? const EmptyState(
                      icon: Icons.favorite_border,
                      title: 'لا توجد مفضلة',
                      subtitle: 'اضغط القلب في تفاصيل العقار لحفظه هنا.',
                    )
                  : RefreshIndicator(
                      onRefresh: controller.loadFavorites,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: controller.favorites.length,
                        itemBuilder: (context, index) {
                          final post = controller.favorites[index];
                          return PostCard(
                            post: post,
                            onTap: () =>
                                Get.to(() => PostDetailsScreen(postId: post.id)),
                          );
                        },
                      ),
                    ),
        );
      },
    );
  }
}
