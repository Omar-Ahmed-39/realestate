import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/post_details_controller.dart';
import '../../core/supabase_client.dart';
import '../../widgets/empty_state.dart';

class PostDetailsScreen extends StatefulWidget {
  final String postId;

  const PostDetailsScreen({super.key, required this.postId});

  @override
  State<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends State<PostDetailsScreen> {
  late final String tag;
  final commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    tag = widget.postId;
    Get.put(PostDetailsController(widget.postId), tag: tag);
  }

  @override
  void dispose() {
    commentController.dispose();
    if (Get.isRegistered<PostDetailsController>(tag: tag)) {
      Get.delete<PostDetailsController>(tag: tag);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = supabase.auth.currentUser?.id;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: GetBuilder<PostDetailsController>(
        tag: tag,
        builder: (controller) {
          final post = controller.post;

          return Scaffold(
            appBar: AppBar(
              title: const Text('تفاصيل العقار'),
              actions: [
                IconButton(
                  onPressed: controller.toggleFavorite,
                  icon: Icon(
                    controller.isFavorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: controller.isFavorite ? Colors.red : null,
                  ),
                ),
              ],
            ),
            body: controller.loading && post == null
                ? const Center(child: CircularProgressIndicator())
                : post == null
                    ? const Center(child: Text('لم يتم العثور على العقار'))
                    : ListView(
                        padding: const EdgeInsets.only(bottom: 24),
                        children: [
                          SizedBox(
                            height: 280,
                            child: post.images.isEmpty
                                ? Container(
                                    color: Colors.grey.shade100,
                                    child: Icon(
                                      Icons.home_work_outlined,
                                      size: 90,
                                      color: Colors.grey.shade400,
                                    ),
                                  )
                                : PageView(
                                    children: post.images.map((image) {
                                      return CachedNetworkImage(
                                        imageUrl: image.imageUrl,
                                        fit: BoxFit.cover,
                                        placeholder: (_, __) => Container(
                                            color: Colors.grey.shade100),
                                        errorWidget: (_, __, ___) =>
                                            const Center(
                                          child:
                                              Icon(Icons.broken_image_outlined),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  post.title,
                                  style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w900),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${post.price.toStringAsFixed(0)} ريال',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    color: Color(0xFF0F766E),
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    Chip(
                                      avatar:
                                          const Icon(Icons.sell_outlined, size: 18),
                                      label: Text(post.purposeArabic),
                                    ),
                                    Chip(
                                      avatar: const Icon(
                                          Icons.home_work_outlined,
                                          size: 18),
                                      label: Text(post.typeArabic),
                                    ),
                                    Chip(
                                      avatar: const Icon(
                                          Icons.location_on_outlined,
                                          size: 18),
                                      label: Text(post.city),
                                    ),
                                    if (post.area != null)
                                      Chip(
                                        avatar: const Icon(Icons.square_foot,
                                            size: 18),
                                        label: Text('${post.area} م²'),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  'الوصف',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  post.description,
                                  style: const TextStyle(height: 1.7, fontSize: 15),
                                ),
                                const SizedBox(height: 22),
                                Card(
                                  child: ListTile(
                                    leading: const CircleAvatar(
                                      child: Icon(Icons.person),
                                    ),
                                    title: Text(
                                      post.owner?.fullName?.isNotEmpty == true
                                          ? post.owner!.fullName!
                                          : 'مستخدم',
                                    ),
                                    subtitle: Text(
                                      post.owner?.phone?.isNotEmpty == true
                                          ? post.owner!.phone!
                                          : 'صاحب العقار',
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 22),
                                Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        const Text(
                                          'التعليقات',
                                          style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w900),
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: TextField(
                                                controller: commentController,
                                                minLines: 1,
                                                maxLines: 3,
                                                textAlign: TextAlign.right,
                                                decoration:
                                                    const InputDecoration(
                                                  hintText: 'اكتب تعليقك...',
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            FilledButton(
                                              onPressed: () async {
                                                await controller.addComment(
                                                  commentController.text,
                                                );
                                                commentController.clear();
                                              },
                                              child: const Icon(Icons.send),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        if (controller.commentsLoading)
                                          const Center(
                                            child: CircularProgressIndicator(),
                                          )
                                        else if (controller.comments.isEmpty)
                                          const SizedBox(
                                            height: 160,
                                            child: EmptyState(
                                              icon: Icons.chat_bubble_outline,
                                              title: 'لا توجد تعليقات',
                                              subtitle:
                                                  'كن أول من يعلّق على هذا العقار.',
                                            ),
                                          )
                                        else
                                          Column(
                                            children:
                                                controller.comments.map((item) {
                                              return ListTile(
                                                contentPadding: EdgeInsets.zero,
                                                leading: const CircleAvatar(
                                                  child: Icon(Icons.person),
                                                ),
                                                title: Text(
                                                  item.user?.fullName
                                                              ?.isNotEmpty ==
                                                          true
                                                      ? item.user!.fullName!
                                                      : 'مستخدم',
                                                ),
                                                subtitle: Text(item.content),
                                                trailing:
                                                    item.userId == currentUserId
                                                        ? IconButton(
                                                            onPressed: () {
                                                              controller
                                                                  .deleteComment(
                                                                      item.id);
                                                            },
                                                            icon: const Icon(Icons
                                                                .delete_outline),
                                                          )
                                                        : null,
                                              );
                                            }).toList(),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
          );
        },
      ),
    );
  }
}
