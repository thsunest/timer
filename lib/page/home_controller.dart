import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:timer/page/task_page.dart';
import 'package:timer/page/timer_page.dart';

class HomeController extends GetxController {
  RxInt currentIndex = 0.obs;

  final List<Widget> pages = [TimerPage(), TaskPage()];
  final List<NavigationDestination> items = [
    NavigationDestination(
      selectedIcon: Icon(Icons.timer_outlined),
      icon: Icon(Icons.timer),
      label: 'Timer',
    ),
    NavigationDestination(
      selectedIcon: Icon(Icons.list_outlined),
      icon: Icon(Icons.list),
      label: 'Tasks',
    ),
  ];
  final List<BottomNavigationBarItem> items2 = [
    BottomNavigationBarItem(
      icon: Icon(Icons.timer),
      label: 'Timer',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.list),
      label: 'Tasks',
    ),
  ];
  void changeIndex(int index) {
    if (currentIndex.value != index) {
      currentIndex.value = index;

      // pageController.jumpToPage(index); // 跳转到对应的页面
    }
  }
}
