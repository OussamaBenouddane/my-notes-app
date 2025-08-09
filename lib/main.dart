import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:notes_app/bindings/initial_bindings.dart';

import 'controllers/theme_controller.dart';
import 'view/home.dart';
import 'view/make_note.dart';

void main() async {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    Get.put(ThemeController());
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: "My Notes",
      theme: ThemeData.light().copyWith(
        textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Rubik'),
      ),
      darkTheme: ThemeData.dark().copyWith(
        textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Rubik'),
      ),
      themeMode: Get.find<ThemeController>().themeMode,
      initialRoute: '/home',
      initialBinding: NotesBinding(),
      getPages: [
        GetPage(name: '/home', page: () => Home()),
        GetPage(name: '/makenote', page: () => MakeNote()),
      ],
    );
  }
}
