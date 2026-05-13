import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../widgets/app_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final formKey = GlobalKey<FormState>();
  final fullName = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  @override
  void dispose() {
    fullName.dispose();
    phone.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;

    final success = await Get.find<AuthController>().register(
      fullName: fullName.text,
      phone: phone.text,
      email: email.text,
      password: password.text,
    );

    if (success) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('إنشاء حساب')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  AppTextField(
                    controller: fullName,
                    label: 'الاسم الكامل',
                    icon: Icons.person_outline,
                    validator: (value) =>
                        value == null || value.trim().length < 3
                            ? 'اكتب الاسم'
                            : null,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: phone,
                    label: 'رقم الجوال',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: email,
                    label: 'البريد الإلكتروني',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) =>
                        value == null || !value.contains('@')
                            ? 'اكتب بريد صحيح'
                            : null,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: password,
                    label: 'كلمة المرور',
                    icon: Icons.lock_outline,
                    obscureText: true,
                    validator: (value) =>
                        value == null || value.length < 6
                            ? 'كلمة المرور 6 أحرف على الأقل'
                            : null,
                  ),
                  const SizedBox(height: 22),
                  GetBuilder<AuthController>(
                    builder: (controller) {
                      return ElevatedButton(
                        onPressed: controller.loading ? null : submit,
                        child: controller.loading
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('إنشاء الحساب'),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
