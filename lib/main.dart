import 'package:flutter/material.dart';
import 'package:get/get.dart'; // Add this import
import 'package:detect_text_from_image/view/scan_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key); // Use Key? for null safety

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      home: const ScanView(),
      debugShowCheckedModeBanner: false,
    );
  }
}
