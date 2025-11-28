import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../controller/extract_data_controller.dart';

class DetailView extends StatelessWidget {
  DetailView({super.key});
  final extractDataController = Get.put(ExtractDataController());

  final labelStyle = const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w300,
    color: Color(0xff979797),
  );
  final valueStyle = const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: Colors.deepPurple,
  );
  final notFoundStyle = const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w300,
    color: Colors.red,
  );

  Widget _buildImagePreview() {
    if (extractDataController.imagePaths.isEmpty) {
      return const SizedBox();
    }

    final imagePath = extractDataController.imagePaths.last;

    return Container(
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          width: 3,
          color: Colors.black87,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: kIsWeb
            ? Image.network(
                imagePath,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error, color: Colors.red, size: 50),
                        SizedBox(height: 10),
                        Text('Image not available'),
                      ],
                    ),
                  );
                },
              )
            : Image.file(
                File(imagePath),
                fit: BoxFit.cover,
                width: double.infinity,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // Back button at top
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () {
                      Get.back();
                    },
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.deepPurple,
                      size: 30,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Image preview
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Visibility(
                  visible: extractDataController.imagePath.value.isNotEmpty,
                  child: _buildImagePreview(),
                ),
              ),

              const SizedBox(height: 20),

              // DATA header
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 0, horizontal: 20),
                child: SizedBox(
                  width: MediaQuery.of(context).size.width,
                  height: 50,
                  child: Card(
                    color: Colors.deepPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6.0),
                    ),
                    child: const Center(
                      child: Text(
                        "EXTRACTED DATA",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Data card
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                child: Card(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 20),
                    child: Column(
                      children: [
                        _buildDataRow(
                            "ID Number", extractDataController.idNumber.value),
                        const SizedBox(height: 12),
                        const Divider(
                          color: Color(0xFFEDECEC),
                          height: 1,
                        ),
                        const SizedBox(height: 12),
                        _buildDataRow(
                            "Full Name", extractDataController.fullName.value),
                        const SizedBox(height: 12),
                        const Divider(
                          color: Color(0xFFEDECEC),
                          height: 1,
                        ),
                        const SizedBox(height: 12),
                        _buildDataRow("Name", extractDataController.name.value),
                        const SizedBox(height: 12),
                        const Divider(
                          color: Color(0xFFEDECEC),
                          height: 1,
                        ),
                        const SizedBox(height: 12),
                        _buildDataRow(
                            "Surname", extractDataController.surname.value),
                        const SizedBox(height: 12),
                        const Divider(
                          color: Color(0xFFEDECEC),
                          height: 1,
                        ),
                        const SizedBox(height: 12),
                        _buildDataRow("Birth Date",
                            extractDataController.birthDate.value),
                        const SizedBox(height: 12),
                        const Divider(
                          color: Color(0xFFEDECEC),
                          height: 1,
                        ),
                        const SizedBox(height: 12),
                        _buildDataRow("Birth Place",
                            extractDataController.birthPlace.value),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Scan again button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                    ),
                    onPressed: () {
                      extractDataController.clearData();
                      Get.back();
                    },
                    child: const Text(
                      "SCAN ANOTHER ID",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDataRow(String label, String value) {
    bool isNotFound = value.isEmpty || value == "Not Found";

    return Row(
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: labelStyle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            isNotFound ? "Not Found" : value,
            style: isNotFound ? notFoundStyle : valueStyle,
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
