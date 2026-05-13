import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/posts_controller.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/post_card.dart';
import 'post_details_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final cityController = TextEditingController();

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PostsController>(
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('العقارات المنشورة'),
            actions: [
              IconButton(
                onPressed: controller.loadPosts,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: controller.loadPosts,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        TextField(
                          controller: cityController,
                          textAlign: TextAlign.right,
                          decoration: const InputDecoration(
                            labelText: 'ابحث بالمدينة',
                            prefixIcon: Icon(Icons.search),
                          ),
                          onChanged: controller.setCitySearch,
                          onSubmitted: (_) => controller.applyFilters(),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String?>(
                                value: controller.purpose,
                                decoration:
                                    const InputDecoration(labelText: 'الغرض'),
                                items: const [
                                  DropdownMenuItem(
                                      value: null, child: Text('الكل')),
                                  DropdownMenuItem(
                                      value: 'sale', child: Text('للبيع')),
                                  DropdownMenuItem(
                                      value: 'rent', child: Text('للإيجار')),
                                ],
                                onChanged: controller.setPurpose,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: DropdownButtonFormField<String?>(
                                value: controller.propertyType,
                                decoration:
                                    const InputDecoration(labelText: 'النوع'),
                                items: const [
                                  DropdownMenuItem(
                                      value: null, child: Text('الكل')),
                                  DropdownMenuItem(
                                      value: 'apartment', child: Text('شقة')),
                                  DropdownMenuItem(
                                      value: 'villa', child: Text('فيلا')),
                                  DropdownMenuItem(
                                      value: 'land', child: Text('أرض')),
                                  DropdownMenuItem(
                                      value: 'office', child: Text('مكتب')),
                                  DropdownMenuItem(
                                      value: 'shop', child: Text('محل')),
                                ],
                                onChanged: controller.setPropertyType,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: controller.applyFilters,
                          icon: const Icon(Icons.tune),
                          label: const Text('تطبيق البحث'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (controller.loading)
                  const Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (controller.error != null)
                  Center(child: Text('خطأ: ${controller.error}'))
                else if (controller.posts.isEmpty)
                  const SizedBox(
                    height: 420,
                    child: EmptyState(
                      icon: Icons.home_work_outlined,
                      title: 'لا توجد عقارات',
                      subtitle: 'جرّب تغيير الفلاتر أو انشر أول عقار.',
                    ),
                  )
                else
                  Column(
                    children: controller.posts.map((post) {
                      return PostCard(
                        post: post,
                        onTap: () =>
                            Get.to(() => PostDetailsScreen(postId: post.id)),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
