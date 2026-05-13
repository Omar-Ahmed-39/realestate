import 'package:get/get.dart';

import '../core/supabase_client.dart';
import '../models/app_models.dart';

class PostsController extends GetxController {
  static const String postSelect = '''
    *,
    profiles:user_id(full_name, phone, avatar_url),
    post_images(*)
  ''';

  bool loading = false;
  String? error;

  List<Post> posts = [];
  List<Post> favorites = [];
  List<Post> myPosts = [];

  String citySearch = '';
  String? purpose;
  String? propertyType;

  @override
  void onInit() {
    super.onInit();
    loadPosts();
  }

  Future<void> loadPosts() async {
    try {
      loading = true;
      error = null;
      update();

      dynamic query =
          supabase.from('posts').select(postSelect).eq('is_published', true);

      if (citySearch.trim().isNotEmpty) {
        query = query.ilike('city', '%${citySearch.trim()}%');
      }
      if (purpose != null && purpose!.isNotEmpty) {
        query = query.eq('purpose', purpose!);
      }
      if (propertyType != null && propertyType!.isNotEmpty) {
        query = query.eq('property_type', propertyType!);
      }

      final data = await query.order('created_at', ascending: false);

      posts = (data as List)
          .map((item) => Post.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      update();
    }
  }

  Future<void> loadFavorites() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      loading = true;
      update();

      final data = await supabase
          .from('favorites')
          .select('posts($postSelect)')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      favorites = (data as List)
          .map((item) => Post.fromJson(item['posts'] as Map<String, dynamic>))
          .toList();
    } catch (e) {
      Get.snackbar('خطأ', 'فشل تحميل المفضلة: $e');
    } finally {
      loading = false;
      update();
    }
  }

  Future<void> loadMyPosts() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      loading = true;
      update();

      final data = await supabase
          .from('posts')
          .select(postSelect)
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      myPosts = (data as List)
          .map((item) => Post.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      Get.snackbar('خطأ', 'فشل تحميل عقاراتي: $e');
    } finally {
      loading = false;
      update();
    }
  }

  void setCitySearch(String value) {
    citySearch = value;
    update();
  }

  void setPurpose(String? value) {
    purpose = value;
    update();
  }

  void setPropertyType(String? value) {
    propertyType = value;
    update();
  }

  Future<void> applyFilters() async {
    await loadPosts();
  }

  Future<void> deletePost(String postId) async {
    try {
      await supabase.from('posts').delete().eq('id', postId);
      myPosts.removeWhere((post) => post.id == postId);
      posts.removeWhere((post) => post.id == postId);
      favorites.removeWhere((post) => post.id == postId);
      update();
      Get.snackbar('تم', 'تم حذف العقار');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل حذف العقار: $e');
    }
  }
}
