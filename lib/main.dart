import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:timer/page/home_page.dart';
import 'package:timer/page/timer_page.dart';

void main() async{
  await GetStorage.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: HomePage(),
    );
  }
}
