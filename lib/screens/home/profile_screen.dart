import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/posts_controller.dart';
import '../../core/supabase_client.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/post_card.dart';
import 'post_details_screen.dart';

class ProfileUiController extends GetxController {
  bool editing = false;

  void setEditing(bool value) {
    editing = value;
    update();
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final fullName = TextEditingController();
  final phone = TextEditingController();

  @override
  void initState() {
    super.initState();

    if (!Get.isRegistered<ProfileUiController>()) {
      Get.put(ProfileUiController());
    }

    Future.microtask(() {
      Get.find<PostsController>().loadMyPosts();
      Get.find<AuthController>().loadProfile();
    });
  }

  @override
  void dispose() {
    fullName.dispose();
    phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final email = supabase.auth.currentUser?.email ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('حسابي'),
        actions: [
          IconButton(
            onPressed: () => Get.find<AuthController>().logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Get.find<AuthController>().loadProfile();
          await Get.find<PostsController>().loadMyPosts();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GetBuilder<AuthController>(
              builder: (authController) {
                final profile = authController.profile;

                if (profile != null) {
                  fullName.text = profile.fullName ?? '';
                  phone.text = profile.phone ?? '';
                }

                return GetBuilder<ProfileUiController>(
                  builder: (uiController) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const CircleAvatar(
                              radius: 42,
                              child: Icon(Icons.person, size: 42),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              profile?.fullName?.isNotEmpty == true
                                  ? profile!.fullName!
                                  : 'مستخدم',
                              style: const TextStyle(
                                  fontSize: 22, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 4),
                            Text(email,
                                style: TextStyle(color: Colors.grey.shade600)),
                            const SizedBox(height: 16),
                            if (uiController.editing) ...[
                              AppTextField(
                                controller: fullName,
                                label: 'الاسم',
                                icon: Icons.person_outline,
                              ),
                              const SizedBox(height: 10),
                              AppTextField(
                                controller: phone,
                                label: 'الجوال',
                                icon: Icons.phone_outlined,
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: authController.loading
                                    ? null
                                    : () async {
                                        await authController.updateProfile(
                                          fullName: fullName.text,
                                          phone: phone.text,
                                        );
                                        uiController.setEditing(false);
                                      },
                                child: Text(authController.loading
                                    ? 'جاري الحفظ...'
                                    : 'حفظ'),
                              ),
                            ] else
                              OutlinedButton.icon(
                                onPressed: () => uiController.setEditing(true),
                                icon: const Icon(Icons.edit_outlined),
                                label: const Text('تعديل الملف الشخصي'),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 18),
            const Text(
              'عقاراتي',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            GetBuilder<PostsController>(
              builder: (postsController) {
                if (postsController.loading) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (postsController.myPosts.isEmpty) {
                  return const SizedBox(
                    height: 280,
                    child: EmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: 'لم تنشر عقارات بعد',
                      subtitle: 'انتقل إلى صفحة نشر لإضافة أول عقار.',
                    ),
                  );
                }

                return Column(
                  children: postsController.myPosts.map((post) {
                    return Stack(
                      children: [
                        PostCard(
                          post: post,
                          onTap: () =>
                              Get.to(() => PostDetailsScreen(postId: post.id)),
                        ),
                        Positioned(
                          left: 12,
                          top: 12,
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            child: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => postsController.deletePost(post.id),
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
