import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_client.dart';
import '../models/app_models.dart';

class AuthController extends GetxController {
  bool loading = false;
  Session? session;
  UserProfile? profile;

  bool get isLoggedIn => session != null;

  @override
  void onInit() {
    super.onInit();
    session = supabase.auth.currentSession;

    supabase.auth.onAuthStateChange.listen((data) async {
      session = data.session;
      if (session != null) {
        await loadProfile();
      } else {
        profile = null;
      }
      update();
    });

    if (session != null) {
      loadProfile();
    }
  }

  Future<void> loadProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final data =
        await supabase.from('profiles').select().eq('id', user.id).maybeSingle();

    if (data != null) {
      profile = UserProfile.fromJson(data);
    }

    update();
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      loading = true;
      update();

      await supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      return true;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل تسجيل الدخول: $e');
      return false;
    } finally {
      loading = false;
      update();
    }
  }

  Future<bool> register({
    required String fullName,
    required String phone,
    required String email,
    required String password,
  }) async {
    try {
      loading = true;
      update();

      await supabase.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'full_name': fullName.trim(),
          'phone': phone.trim(),
        },
      );

      Get.snackbar(
        'تم',
        'تم إنشاء الحساب. إذا كان تأكيد البريد مفعلاً، فعّل حسابك من الإيميل.',
      );

      return true;
    } catch (e) {
      Get.snackbar('خطأ', 'فشل إنشاء الحساب: $e');
      return false;
    } finally {
      loading = false;
      update();
    }
  }

  Future<void> logout() async {
    await supabase.auth.signOut();
    session = null;
    profile = null;
    update();
  }

  Future<void> updateProfile({
    required String fullName,
    required String phone,
  }) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      loading = true;
      update();

      await supabase.from('profiles').update({
        'full_name': fullName.trim(),
        'phone': phone.trim(),
      }).eq('id', user.id);

      await loadProfile();
      Get.snackbar('تم', 'تم تحديث الملف الشخصي');
    } catch (e) {
      Get.snackbar('خطأ', 'فشل تحديث الملف الشخصي: $e');
    } finally {
      loading = false;
      update();
    }
  }
}
