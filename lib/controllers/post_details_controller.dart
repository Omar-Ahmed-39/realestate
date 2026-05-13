import 'package:get/get.dart';

import '../core/supabase_client.dart';
import '../models/app_models.dart';
import 'posts_controller.dart';

class PostDetailsController extends GetxController {
  final String postId;

  PostDetailsController(this.postId);

  static const String postSelect = '''
    *,
    profiles:user_id(full_name, phone, avatar_url),
    post_images(*)
  ''';

  bool loading = false;
  bool commentsLoading = false;
  bool isFavorite = false;
  Post? post;
  List<PostComment> comments = [];

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    await Future.wait([loadPost(), loadComments(), checkFavorite()]);
  }

  Future<void> loadPost() async {
    try {
      loading = true;
      update();

      final data = await supabase
          .from('posts')
          .select(postSelect)
          .eq('id', postId)
          .single();

      post = Post.fromJson(data);
    } catch (e) {
      Get.snackbar('خطأ', 'فشل تحميل العقار: $e');
    } finally {
      loading = false;
      update();
    }
  }

  Future<void> loadComments() async {
    try {
      commentsLoading = true;
      update();

      final data = await supabase
          .from('comments')
          .select('*, profiles:user_id(full_name, avatar_url)')
          .eq('post_id', postId)
          .order('created_at', ascending: false);

      comments = (data as List)
          .map((item) => PostComment.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      Get.snackbar('خطأ', 'فشل تحميل التعليقات: $e');
    } finally {
      commentsLoading = false;
      update();
    }
  }

  Future<void> checkFavorite() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final data = await supabase
        .from('favorites')
        .select('id')
        .eq('user_id', user.id)
        .eq('post_id', postId)
        .maybeSingle();

    isFavorite = data != null;
    update();
  }

  Future<void> toggleFavorite() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      Get.snackbar('تنبيه', 'يجب تسجيل الدخول');
      return;
    }

    try {
      if (isFavorite) {
        await supabase
            .from('favorites')
            .delete()
            .eq('user_id', user.id)
            .eq('post_id', postId);
        isFavorite = false;
      } else {
        await supabase.from('favorites').insert({
          'user_id': user.id,
          'post_id': postId,
        });
        isFavorite = true;
      }

      update();

      if (Get.isRegistered<PostsController>()) {
        await Get.find<PostsController>().loadFavorites();
      }
    } catch (e) {
      Get.snackbar('خطأ', 'فشل تحديث المفضلة: $e');
    }
  }

  Future<void> addComment(String content) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      Get.snackbar('تنبيه', 'يجب تسجيل الدخول');
      return;
    }

    if (content.trim().isEmpty) return;

    try {
      await supabase.from('comments').insert({
        'post_id': postId,
        'user_id': user.id,
        'content': content.trim(),
      });

      await loadComments();
    } catch (e) {
      Get.snackbar('خطأ', 'فشل إضافة التعليق: $e');
    }
  }

  Future<void> deleteComment(String commentId) async {
    try {
      await supabase.from('comments').delete().eq('id', commentId);
      comments.removeWhere((comment) => comment.id == commentId);
      update();
    } catch (e) {
      Get.snackbar('خطأ', 'فشل حذف التعليق: $e');
    }
  }
}
