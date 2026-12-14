// Dart imports:
import 'dart:io';
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:image_painter/image_painter.dart';
import 'package:path_provider/path_provider.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/checklist/screen/add/add_checklist_screen.dart';
import 'package:konstruct/widget/custom_app_bar.dart';
import '../../../../widget/custom_text_t.dart';

class EditImageScreen extends StatefulWidget {
  final File imageFile;
  final bool isSnagging;

  const EditImageScreen({
    super.key,
    required this.imageFile,
    required this.isSnagging,
  });

  @override
  State<EditImageScreen> createState() => _EditImageScreenState();
}

class _EditImageScreenState extends State<EditImageScreen> {
  final _imageKey = GlobalKey();
  late final ImagePainterController _controller;
  final TextEditingController _commentController = TextEditingController();
  var selectedProject = "";

  @override
  void initState() {
    super.initState();
    _controller = ImagePainterController();
    loadSelectedProject();
  }

  @override
  void dispose() {
    // _controller.dispose();
    _commentController.dispose();
    super.dispose();
  }

  void loadSelectedProject() async {
    final selectedProj = await LocalPreference.getSelectedProject();
    selectedProject = selectedProj?.projectId.toString() ?? "";
    setState(() {});
  }

  Future<void> _saveImage() async {
    if (widget.isSnagging) {
      await _showSnaggingDialog();
    } else {
      await _showSubmitCommentDialog();
    }
  }

  Future<void> _showSubmitCommentDialog() async {
    final result = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const TText('Submit Comment'),
        content: TextField(
          controller: _commentController,
          decoration: const InputDecoration(
            hintText: 'Add a comment...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const TText('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            child: const TText('Submit'),
          ),
        ],
      ),
      barrierDismissible: false,
    );

    if (!mounted) return;

    if (result == true) {
      await _saveImageAndProceed();
    }
  }

  Future<void> _showSnaggingDialog() async {
    final bool? shouldSave = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const TText(
              'NEW CREATION',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            IconButton(
              onPressed: () => Get.back(result: false),
              icon: const Icon(Icons.close),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        content: const TText(
          'Do you want to Create a Snag or a Observation?',
          style: TextStyle(
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
        actions: [
          Row(
            children: [
              // Expanded(
              //   child: ElevatedButton(
              //     onPressed: () => Get.back(result: true),
              //     style: ElevatedButton.styleFrom(
              //       backgroundColor: ColorConstant.primary,
              //       foregroundColor: Colors.white,
              //       padding: const EdgeInsets.symmetric(vertical: 16),
              //       shape: RoundedRectangleBorder(
              //         borderRadius: BorderRadius.circular(8),
              //       ),
              //     ),
              //     child: const TText(
              //       'SNAG',
              //       style: TextStyle(
              //         fontSize: 12,
              //         fontWeight: FontWeight.bold,
              //       ),
              //     ),
              //   ),
              // ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    Get.dialog(
                      const Center(
                        child: CircularProgressIndicator(),
                      ),
                      barrierDismissible: false,
                    );
                    try {
                      final Uint8List? bytes = await _controller.exportImage();
                      if (bytes == null) {
                        Get.back();
                        return;
                      }
                      final directory =
                          await getApplicationDocumentsDirectory();
                      final filePath =
                          '${directory.path}/edited_${DateTime.now().millisecondsSinceEpoch}.png';
                      final editedFile = File(filePath);
                      await editedFile.writeAsBytes(bytes);
                      Get.back(); // loading
                      Get.back(); // observation dialog
                      Get.off(
                        () => AddChecklistScreen(
                          projectID: selectedProject,
                          flatID: "",
                          towerID: "",
                          levelID: "",
                          type: "unit",
                          file: editedFile,
                        ),
                      );
                    } catch (e) {
                      Get.back();
                      Get.snackbar(
                        "Error",
                        e.toString(),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorConstant.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const TText(
                    'OBSERVATION',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
        titlePadding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
      ),
      barrierDismissible: false,
    );

    if (!mounted) return;

    if (shouldSave == true) {
      await _saveImageAndProceed();
    }
  }

  Future<void> _saveImageAndProceed() async {
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      final Uint8List? byteArray = await _controller.exportImage();
      if (!mounted) return;

      Get.back(); // Close loading dialog

      if (byteArray != null) {
        final directory = await getApplicationDocumentsDirectory();
        if (!mounted) return;

        final String filePath =
            '${directory.path}/edited_image_${DateTime.now().millisecondsSinceEpoch}.png';
        final File imgFile = File(filePath);
        await imgFile.writeAsBytes(byteArray);
        if (!mounted) return;

        Get.back(result: imgFile);
      } else {
        Get.snackbar(
          'Error',
          'Failed to export image',
          backgroundColor: Colors.red.withValues(alpha: 0.7),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      if (mounted) {
        Get.back(); // Close loading dialog
        Get.snackbar(
          'Error',
          'Error saving image: $e',
          backgroundColor: Colors.red.withValues(alpha: 0.7),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: "Edit Image",
        action: [
          TextButton(
            onPressed: _saveImage,
            child: const TText(
              'Save',
              style: TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ImagePainter.file(
          widget.imageFile,
          key: _imageKey,
          controller: _controller,
          scalable: true,
        ),
      ),
    );
  }
}
