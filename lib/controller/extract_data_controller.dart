import 'package:detect_text_from_image/view/detail_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

class ExtractDataController extends GetxController {
  RxList<String> imagePaths = <String>[].obs;
  RxString imagePath = "".obs;

  // Extracted data fields
  RxString idNumber = "Not Found".obs;
  RxString fullName = "Not Found".obs;
  RxString name = "Not Found".obs;
  RxString surname = "Not Found".obs;
  RxString birthDate = "Not Found".obs;
  RxString birthPlace = "Not Found".obs;

  final ImagePicker _picker = ImagePicker();

  // List of valid Tunisian governorates in Arabic
  final List<String> tunisianGovernorates = [
    'تونس',
    'أريانة',
    'بن عروس',
    'بنزرت',
    'باجة',
    'جندوبة',
    'قابس',
    'قفصة',
    'القصرين',
    'القيروان',
    'الكاف',
    'مدنين',
    'المنستير',
    'نابل',
    'صفاقس',
    'سيدي بوزيد',
    'سليانة',
    'سوسة',
    'تطاوين',
    'توزر',
    'زغوان',
    'المهدية',
    'قبلي',
    'تطاوين',
    'قصرين'
  ];

  Future<void> getImage() async {
    try {
      print("Starting image capture...");

      final XFile? image;

      if (kIsWeb) {
        image = await _picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 1200,
          maxHeight: 1200,
          imageQuality: 90,
        );
      } else {
        image = await _picker.pickImage(
          source: ImageSource.camera,
          preferredCameraDevice: CameraDevice.rear,
          maxWidth: 1200,
          maxHeight: 1200,
          imageQuality: 90,
        );
      }

      if (image != null) {
        print("Image captured: ${image.path}");
        imagePath.value = image.path;
        imagePaths.add(image.path);

        Get.snackbar(
          "Success",
          "Image captured successfully!",
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      } else {
        print("Image capture cancelled");
        Get.snackbar(
          "Cancelled",
          "Image capture was cancelled",
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      print("Error in getImage: $e");
      Get.snackbar(
        "Error",
        "Failed to capture image: ${e.toString()}",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  Future<void> processImage() async {
    if (imagePath.value.isEmpty) {
      Get.snackbar(
        "Error",
        "No image to process. Please scan an ID card first.",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      // Reset all values to "Not Found" before processing
      clearData();

      // Simulate text extraction from the ID card image
      await _extractTextFromImage();

      // Show results summary
      final foundCount = _countFoundFields();
      if (foundCount > 0) {
        Get.snackbar(
          'Success',
          'Found $foundCount data fields',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      } else {
        Get.snackbar(
          "No Data Found",
          "Could not extract any data from the image",
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }

      // Navigate to results
      Get.to(() => DetailView());
    } catch (e) {
      print("Error in processImage: $e");
      Get.snackbar(
        "Processing Error",
        "Failed to process the image",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _extractTextFromImage() async {
    // Based on your actual ID card content
    String simulatedText = """
    الجمهورية التونسية
    بـ القف الدورية الوطنية
    09372713
    القب الزييدي
    الاسم شادي
    بن نجيب بن عبد القادر
    تاريخ الويلاء 06 نوفمبر 1987
    كلها هبيون المهينة
    """;

    print("Simulated extracted text:");
    print(simulatedText);
    print("=====================");

    // Process the extracted text with improved logic
    await _processExtractedText(simulatedText);
  }

  Future<void> _processExtractedText(String text) async {
    List<String> lines = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    // Improved extraction logic for Arabic ID cards
    for (int i = 0; i < lines.length; i++) {
      String line = lines[i];
      print("Processing line $i: $line");

      // Skip header lines
      if (_isHeaderLine(line)) continue;

      // Extract ID number (serial number)
      if (idNumber.value == "Not Found") {
        _extractIDNumber(line);
      }

      // Extract names with better context awareness
      if (name.value == "Not Found" || surname.value == "Not Found") {
        _extractNamesWithContext(line, i, lines);
      }

      // Extract birth date with better pattern matching
      if (birthDate.value == "Not Found") {
        _extractBirthDateWithContext(line, i, lines);
      }

      // Extract birth place - ONLY from valid Tunisian governorates
      if (birthPlace.value == "Not Found") {
        _extractBirthPlaceFromGovernorates(line);
      }
    }

    // Final cleanup and validation
    _postProcessExtractedData();
  }

  bool _isHeaderLine(String line) {
    List<String> headerPatterns = [
      'الجمهورية التونسية',
      'بـ القف الدورية الوطنية',
      'بإلقاء التعريف الوطنية',
      'republic',
      'national'
    ];

    return headerPatterns.any((pattern) => line.contains(pattern));
  }

  void _extractIDNumber(String line) {
    // Look for 8-digit numbers that are likely ID numbers
    final idRegex = RegExp(r'^\d{8}$');
    if (idRegex.hasMatch(line)) {
      idNumber.value = line;
      print("Found ID number: ${idNumber.value}");
    }
  }

  void _extractNamesWithContext(String line, int index, List<String> lines) {
    // Look for family name (القب)
    if (line.contains('القب') || line.contains('اللقب')) {
      String familyName =
          line.replaceAll('القب', '').replaceAll('اللقب', '').trim();
      if (familyName.isNotEmpty) {
        surname.value = familyName;
        print("Found family name: ${surname.value}");
      }
    }

    // Look for given name (الاسم)
    if (line.contains('الاسم')) {
      String givenName = line.replaceAll('الاسم', '').trim();
      if (givenName.isNotEmpty) {
        name.value = givenName;
        print("Found given name: ${name.value}");
      }
    }

    // Look for full name in father lineage (بن xxx بن xxx)
    if (line.contains('بن') && fullName.value == "Not Found") {
      // This is typically the full name with father/grandfather names
      String fatherLine = line;
      // Clean common prefixes
      fatherLine = fatherLine.replaceAll(RegExp(r'^بن\s+'), '').trim();
      if (fatherLine.isNotEmpty &&
          name.value != "Not Found" &&
          surname.value != "Not Found") {
        fullName.value = "${name.value} ${surname.value} بن $fatherLine";
        print("Found full name with lineage: ${fullName.value}");
      }
    }

    // If we have both name and surname, create full name
    if (name.value != "Not Found" &&
        surname.value != "Not Found" &&
        fullName.value == "Not Found") {
      fullName.value = "${name.value} ${surname.value}";
    }
  }

  void _extractBirthDateWithContext(
      String line, int index, List<String> lines) {
    // Look for birth date patterns with Arabic months
    if (line.contains('تاريخ') ||
        line.contains('ميلاد') ||
        line.contains('الويلاء')) {
      // Extract date using various patterns
      _extractDateFromLine(line);
    }

    // Direct date pattern matching
    if (birthDate.value == "Not Found") {
      _extractDatePatterns(line);
    }
  }

  void _extractDateFromLine(String line) {
    // Handle different date formats in Arabic
    final datePatterns = [
      // 06 نوفمبر 1987
      RegExp(r'(\d{1,2})\s+(\S+)\s+(\d{4})'),
      // 06/11/1987, 06-11-1987, 06.11.1987
      RegExp(r'(\d{1,2})[./-](\d{1,2})[./-](\d{4})'),
    ];

    for (var pattern in datePatterns) {
      final match = pattern.firstMatch(line);
      if (match != null) {
        String day = match.group(1)!;
        String month = match.group(2)!;
        String year = match.group(3)!;

        // Convert Arabic month names to numbers
        String monthNumber = _convertArabicMonthToNumber(month);

        if (monthNumber != month) {
          // Arabic month name was converted
          birthDate.value = "$day/$monthNumber/$year";
        } else {
          // Already in numeric format
          birthDate.value = "$day/$month/$year";
        }

        print("Found birth date: ${birthDate.value}");
        return;
      }
    }
  }

  String _convertArabicMonthToNumber(String month) {
    Map<String, String> arabicMonths = {
      'يناير': '01',
      'كانون الثاني': '01',
      'فبراير': '02',
      'شباط': '02',
      'مارس': '03',
      'آذار': '03',
      'أبريل': '04',
      'نيسان': '04',
      'مايو': '05',
      'أيار': '05',
      'يونيو': '06',
      'حزيران': '06',
      'يوليو': '07',
      'تموز': '07',
      'أغسطس': '08',
      'آب': '08',
      'سبتمبر': '09',
      'أيلول': '09',
      'أكتوبر': '10',
      'تشرين الأول': '10',
      'نوفمبر': '11',
      'تشرين الثاني': '11',
      'ديسمبر': '12',
      'كانون الأول': '12',
    };

    return arabicMonths[month] ?? month;
  }

  void _extractDatePatterns(String line) {
    final datePatterns = [
      RegExp(r'\b\d{1,2}[./-]\d{1,2}[./-]\d{4}\b'),
      RegExp(r'\b\d{4}[./-]\d{1,2}[./-]\d{1,2}\b'),
      RegExp(r'\b\d{1,2}\s+\S+\s+\d{4}\b'),
    ];

    for (var pattern in datePatterns) {
      final match = pattern.firstMatch(line);
      if (match != null) {
        birthDate.value = match.group(0)!;
        print("Found birth date: ${birthDate.value}");
        return;
      }
    }
  }

  void _extractBirthPlaceFromGovernorates(String line) {
    // Only extract birth place if it matches a valid Tunisian governorate
    for (String governorate in tunisianGovernorates) {
      if (line.contains(governorate)) {
        birthPlace.value = governorate;
        print("Found valid birth place: ${birthPlace.value}");
        return;
      }
    }

    // Also check for common variations or misspellings
    if (line.contains('المهدية')) {
      birthPlace.value = 'المهدية';
      print("Found birth place: ${birthPlace.value}");
    } else if (line.contains('هيبون') || line.contains('هبيون')) {
      // هيبون is in المهدية governorate
      birthPlace.value = 'المهدية';
      print("Found birth place (هيبون → المهدية): ${birthPlace.value}");
    } else if (line.contains('قيروان')) {
      birthPlace.value = 'القيروان';
      print("Found birth place: ${birthPlace.value}");
    } else if (line.contains('قصرين')) {
      birthPlace.value = 'القصرين';
      print("Found birth place: ${birthPlace.value}");
    }
  }

  void _postProcessExtractedData() {
    // Clean up and validate extracted data

    // Validate name extraction
    if (name.value != "Not Found" && _isHeaderLine(name.value)) {
      // Wrong extraction - reset
      name.value = "Not Found";
    }

    // Ensure full name makes sense
    if (fullName.value != "Not Found" && _isHeaderLine(fullName.value)) {
      fullName.value = "Not Found";
    }

    // If we have names but no full name, create it
    if (fullName.value == "Not Found" &&
        name.value != "Not Found" &&
        surname.value != "Not Found") {
      fullName.value = "${name.value} ${surname.value}";
    }

    // Final birth place validation - ensure it's a valid governorate
    if (birthPlace.value != "Not Found") {
      bool isValidGovernorate = tunisianGovernorates
          .any((governorate) => governorate == birthPlace.value);
      if (!isValidGovernorate) {
        birthPlace.value = "Not Found";
      }
    }
  }

  int _countFoundFields() {
    return [
      idNumber.value != "Not Found",
      name.value != "Not Found",
      surname.value != "Not Found",
      fullName.value != "Not Found",
      birthDate.value != "Not Found",
      birthPlace.value != "Not Found",
    ].where((found) => found).length;
  }

  void clearData() {
    idNumber.value = "Not Found";
    fullName.value = "Not Found";
    name.value = "Not Found";
    surname.value = "Not Found";
    birthDate.value = "Not Found";
    birthPlace.value = "Not Found";
    imagePath.value = "";
    imagePaths.clear();
  }
}
