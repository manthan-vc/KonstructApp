import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import '../widget/custom_text_t.dart';
import 'language_controller.dart';

class LanguageSelectionScreen extends StatelessWidget {
  LanguageSelectionScreen({super.key});

  final LanguageGetxController controller = Get.put(LanguageGetxController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const TText("Select Language"),
        centerTitle: true,
      ),
      body: Obx(() {
        return Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: controller.supportedLanguages.entries.map((entry) {
                final String title = entry.key;
                final TranslateLanguage value = entry.value;

                final bool isSelected =
                    controller.currentLanguage.value == value;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    onTap: () async {
                      await controller.changeLanguage(value, context: context);
                    },
                    title: TText(title),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : const Icon(Icons.circle_outlined),
                  ),
                );
              }).toList(),
            ),
            if (controller.isLoading.value)
              Container(
                color: Colors.black.withOpacity(0.2),
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
          ],
        );
      }),
    );
  }
}