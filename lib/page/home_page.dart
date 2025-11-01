import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:timer/page/home_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.put(HomeController());
    return Theme(
      data: ThemeData(
       useMaterial3: false,
      ),
      child: Scaffold(
        
        body: Obx(() => controller.pages[controller.currentIndex.value]),
        // bottomNavigationBar: Obx(() => NavigationBar(
        //   destinations: controller.items,
        //   selectedIndex: controller.currentIndex.value,
        //   onDestinationSelected: controller.changeIndex,
        // )),
        bottomNavigationBar: Obx(() => BottomNavigationBar(

          selectedItemColor: Color.fromARGB(255, 0, 82, 217),
          selectedLabelStyle: TextStyle(fontSize: 12),
          unselectedLabelStyle: TextStyle(fontSize: 12),
          key: ValueKey(controller.currentIndex.value),
          type: BottomNavigationBarType.fixed,
          items: controller.items2,
          currentIndex: controller.currentIndex.value,
          onTap: (index) {
            controller.changeIndex(index);
          },
        )),
      
      ),
    );
  }
}