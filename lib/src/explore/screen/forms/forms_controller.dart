// forms_controller.dart - FIXED FIELD EXTRACTION

// Dart imports:
import 'dart:convert';
import 'dart:io';

// Package imports:
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

// Project imports:
import 'package:konstruct/apiServices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/explore/screen/forms/form_project_model.dart';
import 'package:konstruct/src/explore/screen/forms/form_schema_model.dart';
import 'package:konstruct/widget/toast_dialog.dart';

class FormsController extends GetxController {
  var projectList = <FormProjectModel>[].obs;
  var selectedProjectID = "".obs;
  var formsList = <FormResponse>[].obs;
  var isLoading = false.obs;
  var formData = <String, dynamic>{}.obs;
  var isSubmitting = false.obs;
  final ImagePicker _picker = ImagePicker();

  FormResponse? currentForm;

  @override
  void onInit() {
    super.onInit();
    fetchProject();
  }

  Future<void> fetchProject() async {
    try {
      isLoading.value = true;
      final orgID = await LocalPreference.getOrg();
      String url = "${ApplicationUrl.projectListForms}${orgID.toString()}";
      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        projectList.value =
            (parsed as List).map((v) => FormProjectModel.fromJson(v)).toList();

        if (projectList.isNotEmpty) {
          selectedProjectID.value = projectList.first.id.toString();
          await fetchForms();
        }
      } else {
        showToastDialog(msg: "Failed to load Project ${response.statusCode}");
      }
    } catch (e) {
      showToastDialog(msg: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchForms() async {
    try {
      isLoading.value = true;
      String url =
          "https://konstruct.world/users/forms/assigned/?project_id=$selectedProjectID";
      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        formsList.value =
            (parsed as List).map((v) => FormResponse.fromJson(v)).toList();
      } else {
        showToastDialog(msg: "Failed to load Forms ${response.statusCode}");
      }
    } catch (e) {
      showToastDialog(msg: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void updateFieldValue(String key, dynamic value) {
    formData[key] = value;
  }

  Future<void> pickImage(String key, {bool fromCamera = false}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 60,
      );

      if (image != null) {
        // Store the image path in formData
        formData[key] = image.path;
        // Force refresh to update UI
        formData.refresh();
        update([key]);

        print('Image stored for key: $key, path: ${image.path}');
      }
    } catch (e) {
      showToastDialog(msg: "Failed to pick image: $e");
    }
  }

  Future<Map<String, dynamic>> _prepareAnswersForSubmission() async {
    Map<String, dynamic> answers = {};

    for (var entry in formData.entries) {
      final value = entry.value;

      if (value is String &&
          !value.startsWith('data:image') &&
          File(value).existsSync()) {
        try {
          final bytes = await File(value).readAsBytes();
          final base64Image = 'data:image/jpeg;base64,${base64Encode(bytes)}';
          answers[entry.key] = base64Image;
        } catch (e) {
          print('Error converting image to base64: $e');
          answers[entry.key] = value;
        }
      } else {
        answers[entry.key] = value;
      }
    }

    return answers;
  }

  Future<void> submitForm() async {
    if (currentForm == null) {
      showToastDialog(msg: "No form selected");
      return;
    }

    try {
      isSubmitting.value = true;

      final answers = await _prepareAnswersForSubmission();

      final payload = {
        "template_version": currentForm!.templateVersionDetail?.id,
        "assignment": currentForm!.id,
        "project_id": int.parse(selectedProjectID.value),
        "client_id": null,
        "related_object_type": "",
        "related_object_id": "",
        "status": "SUBMITTED",
        "answers": answers,
      };

      String url = "https://konstruct.world/users/forms/responses/";

      final response = await postHttp(url, jsonEncode(payload));

      if (response.statusCode == 200 || response.statusCode == 201) {
        showToastDialog(msg: "Form submitted successfully");
        formData.clear();
        Get.back();
      } else {
        showToastDialog(msg: "Failed to submit form: ${response.statusCode}");
      }
    } catch (e) {
      showToastDialog(msg: "Error submitting form: $e");
    } finally {
      isSubmitting.value = false;
    }
  }

  // Extract all form fields from the schema.
  // FIELD blocks may live in non-top-left merged cells, so we must not skip
  // those cells unconditionally – only skip empty non-top-left merged cells.
  List<FormItem> extractFormItems(FormSchema? schema) {
    List<FormItem> items = [];
    final Set<String> addedFieldKeys = {};

    if (schema?.sections == null) return items;

    for (var section in schema!.sections!) {
      if (section.rows == null) continue;

      for (var row in section.rows!) {
        if (row.columns == null || row.columns!.isEmpty) continue;

        for (var column in row.columns!) {
          final blocks = column.blocks ?? [];
          if (blocks.isEmpty) continue;

          FormBlock? labelBlock;
          FormBlock? fieldBlock;

          for (var block in blocks) {
            if (block.blockType == 'TEXT_STATIC') {
              labelBlock = block;
            } else if (block.blockType == 'FIELD') {
              fieldBlock = block;
            }
            // IMAGE blocks (logos) are intentionally ignored – not user input.
          }

          final isMergedNonTopLeft =
              column.merge?.isMerged == true && column.merge?.isTopLeft != true;

          // For non-top-left merged cells, only process them if they carry a FIELD.
          if (isMergedNonTopLeft && fieldBlock == null) continue;

          // Process FIELD blocks (works for both top-left and non-top-left cells).
          if (fieldBlock != null && fieldBlock.field != null) {
            final fieldKey = fieldBlock.field!.key ?? '';
            if (fieldKey.isNotEmpty && !addedFieldKeys.contains(fieldKey)) {
              addedFieldKeys.add(fieldKey);
              items.add(FormItem(
                label: labelBlock,
                field: fieldBlock,
                type: FormItemType.field,
                rowIndex: row.excelRow,
              ));
            }
            continue;
          }

          // Standalone HEADER labels (only top-left / non-merged cells).
          if (!isMergedNonTopLeft &&
              labelBlock != null &&
              labelBlock.style == 'HEADER' &&
              (labelBlock.text ?? '').isNotEmpty) {
            items.add(FormItem(
              label: labelBlock,
              field: null,
              type: FormItemType.label,
              rowIndex: row.excelRow,
            ));
          }
        }
      }
    }

    return items;
  }
}

class FormItem {
  final FormBlock? label;
  final FormBlock? field;
  final FormItemType type;
  final int? rowIndex;

  FormItem({
    this.label,
    this.field,
    required this.type,
    this.rowIndex,
  });
}

enum FormItemType {
  label,
  field,
  image,
}
