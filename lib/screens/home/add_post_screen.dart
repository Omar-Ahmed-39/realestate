import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/add_post_controller.dart';
import '../../widgets/app_text_field.dart';

class AddPostScreen extends StatefulWidget {
  const AddPostScreen({super.key});

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  final formKey = GlobalKey<FormState>();
  final title = TextEditingController();
  final description = TextEditingController();
  final price = TextEditingController();
  final city = TextEditingController();
  final district = TextEditingController();
  final area = TextEditingController();

  @override
  void dispose() {
    title.dispose();
    description.dispose();
    price.dispose();
    city.dispose();
    district.dispose();
    area.dispose();
    super.dispose();
  }

  String? requiredText(String? value) =>
      value == null || value.trim().isEmpty ? 'هذا الحقل مطلوب' : null;

  String? requiredNumber(String? value) {
    if (value == null || value.trim().isEmpty) return 'هذا الحقل مطلوب';
    if (double.tryParse(value) == null) return 'اكتب رقم صحيح';
    return null;
  }

  Future<void> submit(AddPostController controller) async {
    if (!formKey.currentState!.validate()) return;

    final success = await controller.createPost(
      title: title.text,
      description: description.text,
      price: double.parse(price.text),
      city: city.text,
      district: district.text.isEmpty ? null : district.text,
      area: area.text.isEmpty ? null : double.parse(area.text),
    );

    if (success) {
      title.clear();
      description.clear();
      price.clear();
      city.clear();
      district.clear();
      area.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AddPostController>(
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(title: const Text('نشر عقار')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          AppTextField(
                            controller: title,
                            label: 'عنوان العقار',
                            icon: Icons.title,
                            validator: requiredText,
                          ),
                          const SizedBox(height: 12),
                          AppTextField(
                            controller: description,
                            label: 'وصف العقار',
                            icon: Icons.description_outlined,
                            maxLines: 5,
                            validator: requiredText,
                          ),
                          const SizedBox(height: 12),
                          AppTextField(
                            controller: price,
                            label: 'السعر',
                            icon: Icons.payments_outlined,
                            keyboardType: TextInputType.number,
                            validator: requiredNumber,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: AppTextField(
                                  controller: city,
                                  label: 'المدينة',
                                  icon: Icons.location_city,
                                  validator: requiredText,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: AppTextField(
                                  controller: district,
                                  label: 'الحي',
                                  icon: Icons.location_on_outlined,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          AppTextField(
                            controller: area,
                            label: 'المساحة بالمتر',
                            icon: Icons.square_foot,
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: controller.propertyType,
                                  decoration: const InputDecoration(
                                      labelText: 'نوع العقار'),
                                  items: const [
                                    DropdownMenuItem(
                                        value: 'apartment',
                                        child: Text('شقة')),
                                    DropdownMenuItem(
                                        value: 'villa', child: Text('فيلا')),
                                    DropdownMenuItem(
                                        value: 'land', child: Text('أرض')),
                                    DropdownMenuItem(
                                        value: 'office', child: Text('مكتب')),
                                    DropdownMenuItem(
                                        value: 'shop', child: Text('محل')),
                                  ],
                                  onChanged: (value) {
                                    if (value != null) {
                                      controller.setPropertyType(value);
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: controller.purpose,
                                  decoration:
                                      const InputDecoration(labelText: 'الغرض'),
                                  items: const [
                                    DropdownMenuItem(
                                        value: 'sale', child: Text('للبيع')),
                                    DropdownMenuItem(
                                        value: 'rent', child: Text('للإيجار')),
                                  ],
                                  onChanged: (value) {
                                    if (value != null) {
                                      controller.setPurpose(value);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SwitchListTile(
                            value: controller.isPublished,
                            onChanged: controller.setIsPublished,
                            title: const Text('نشر العقار مباشرة'),
                            subtitle: const Text(
                              'إذا أوقفتها سيكون العقار مسودة عندك فقط',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.image_outlined),
                      ),
                      title: const Text('صور العقار'),
                      subtitle: Text(
                        controller.images.isEmpty
                            ? 'اختر صورة أو أكثر'
                            : 'تم اختيار ${controller.images.length} صورة',
                      ),
                      trailing: TextButton(
                        onPressed: controller.pickImages,
                        child: const Text('اختيار'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed:
                        controller.loading ? null : () => submit(controller),
                    icon: controller.loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.cloud_upload_outlined),
                    label: const Text('نشر العقار'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
