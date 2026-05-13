import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/add_post_controller.dart';
import '../../controllers/posts_controller.dart';
import 'add_post_screen.dart';
import 'favorites_screen.dart';
import 'feed_screen.dart';
import 'profile_screen.dart';

class HomeController extends GetxController {
  int index = 0;

  void changeIndex(int value) {
    index = value;
    update();
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final screens = const [
    FeedScreen(),
    FavoritesScreen(),
    AddPostScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();

    if (!Get.isRegistered<HomeController>()) {
      Get.put(HomeController());
    }
    if (!Get.isRegistered<PostsController>()) {
      Get.put(PostsController());
    }
    if (!Get.isRegistered<AddPostController>()) {
      Get.put(AddPostController());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: GetBuilder<HomeController>(
        builder: (controller) {
          return Scaffold(
            body: screens[controller.index],
            bottomNavigationBar: NavigationBar(
              selectedIndex: controller.index,
              onDestinationSelected: controller.changeIndex,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore),
                  label: 'العقارات',
                ),
                NavigationDestination(
                  icon: Icon(Icons.favorite_border),
                  selectedIcon: Icon(Icons.favorite),
                  label: 'المفضلة',
                ),
                NavigationDestination(
                  icon: Icon(Icons.add_box_outlined),
                  selectedIcon: Icon(Icons.add_box),
                  label: 'نشر',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'حسابي',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
