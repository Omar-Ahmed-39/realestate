import 'dart:typed_data';

import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_client.dart';
import 'posts_controller.dart';

class AddPostController extends GetxController {
  static const String bucket = 'post-images';

  bool loading = false;
  String propertyType = 'apartment';
  String purpose = 'sale';
  bool isPublished = true;
  List<XFile> images = [];

  void setPropertyType(String value) {
    propertyType = value;
    update();
  }

  void setPurpose(String value) {
    purpose = value;
    update();
  }

  void setIsPublished(bool value) {
    isPublished = value;
    update();
  }

  Future<void> pickImages() async {
    final selected =
        await ImagePicker().pickMultiImage(imageQuality: 82, maxWidth: 1600);

    if (selected.isNotEmpty) {
      images = selected.take(8).toList();
      update();
    }
  }

  Future<List<String>> uploadImages({
    required String userId,
    required String postId,
  }) async {
    final urls = <String>[];

    for (int i = 0; i < images.length; i++) {
      final file = images[i];
      final Uint8List bytes = await file.readAsBytes();

      final ext = file.name.split('.').last.toLowerCase();
      final safeExt = ['jpg', 'jpeg', 'png', 'webp'].contains(ext) ? ext : 'jpg';

      final path =
          '$userId/$postId/${DateTime.now().millisecondsSinceEpoch}_$i.$safeExt';

      await supabase.storage.from(bucket).uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(
              contentType: safeExt == 'png'
                  ? 'image/png'
                  : safeExt == 'webp'
                      ? 'image/webp'
                      : 'image/jpeg',
              upsert: false,
            ),
          );

      final publicUrl = supabase.storage.from(bucket).getPublicUrl(path);
      urls.add(publicUrl);
    }

    return urls;
  }

  Future<bool> createPost({
    required String title,
    required String description,
    required double price,
    required String city,
    String? district,
    double? area,
  }) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      Get.snackbar('تنبيه', 'يجب تسجيل الدخول');
      return false;
    }

    try {
      loading = true;
      update();

      final postData = await supabase
          .from('posts')
          .insert({
            'user_id': user.id,
            'title': title.trim(),
            'description': description.trim(),
            'price': price,
            'city': city.trim(),
            'district': district?.trim(),
            'property_type': propertyType,
            'purpose': purpose,
            'area': area,
            'is_published': isPublished,
          })
          .select('id')
          .single();

      final postId = postData['id'] as String;

      if (images.isNotEmpty) {
        final urls = await uploadImages(userId: user.id, postId: postId);

        final rows = <Map<String, dynamic>>[];
        for (int i = 0; i < urls.length; i++) {
          rows.add({
            'post_id': postId,
            'image_url': urls[i],
            'sort_order': i,
            'is_main': i == 0,
          });
        }

        await supabase.from('post_images').insert(rows);
      }

      images.clear();
      propertyType = 'apartment';
      purpose = 'sale';
      isPublished = true;

      if (Get.isRegistered<PostsController>()) {
        await Get.find<PostsController>().loadPosts();
        await Get.find<PostsController>().loadMyPosts();
      }

      Get.snackbar('تم', 'تم نشر العقار بنجاح');
      return true;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل نشر العقار: $e');
      return false;
    } finally {
      loading = false;
      update();
    }
  }
}
