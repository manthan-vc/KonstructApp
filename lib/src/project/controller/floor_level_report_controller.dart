// Dart imports:
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

// Project imports:
import 'package:konstruct/constant/application_url.dart';
import '../../../apiservices/core_http.dart';
import '../../../widget/custom_text_t.dart';
import '../../../widget/pdfView/pdf_viewer_screen.dart';

class FloorLevelReportController extends GetxController {
  final isLoading = false.obs;
  final isPreviewLoading = false.obs;
  final isDownloading = false.obs;
  final errorMessage = ''.obs;

  final reportData = Rxn<Map<String, dynamic>>();
  final pdfBytes = Rxn<Uint8List>();
  final selectedChecklistId = Rxn<int>();

  String buildOverviewUrl({
    required int levelId,
    required int projectId,
    required int towerId,
    required int buildingId,
    required String roleId,
    required int phaseId,
  }) {
    final queryParams = {
      'project_id': projectId.toString(),
      'tower_id': towerId.toString(),
      'building_id': buildingId.toString(),
      'role_id': roleId,
      'phase_id': phaseId.toString(),
      'level_id': levelId.toString(),
    };

    final uri = Uri.parse(
      '${ApplicationUrl.baseUrlCheckList}reports/floor-overview/$levelId/',
    ).replace(queryParameters: queryParams);

    return uri.toString();
  }

  String buildDownloadUrl({
    required int levelId,
    required int projectId,
    required int towerId,
    required int buildingId,
    required String roleId,
    required int phaseId,
    int? checklistId,
  }) {
    final queryParams = {
      'project_id': projectId.toString(),
      'tower_id': towerId.toString(),
      'building_id': buildingId.toString(),
      'role_id': roleId,
      'phase_id': phaseId.toString(),
      'level_id': levelId.toString(),
    };

    // Add only if not null
    if (checklistId != null) {
      queryParams['checklist_id'] = checklistId.toString();
    }

    final uri = Uri.parse(
      '${ApplicationUrl.baseUrlCheckList}reports/floor-overview/$levelId/download/',
    ).replace(queryParameters: queryParams);

    return uri.toString();
  }

  Future<void> fetchFloorReport({
    required int levelId,
    required int projectId,
    required int towerId,
    required int buildingId,
    required String roleId,
    required int phaseId,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final url = buildOverviewUrl(
        levelId: levelId,
        projectId: projectId,
        towerId: towerId,
        buildingId: buildingId,
        roleId: roleId,
        phaseId: phaseId,
      );

      final response = await getHttp(url);

      if (response.statusCode == 200) {
        reportData.value = Map<String, dynamic>.from(
          jsonDecode(response.body),
        );
      } else {
        errorMessage.value =
            'Failed to load report. Status: ${response.statusCode}';
      }
    } catch (e) {
      errorMessage.value = 'Failed to load report: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> previewFloorReportPdf({
    required int levelId,
    required int projectId,
    required int towerId,
    required int buildingId,
    required String roleId,
    required int phaseId,
    int? checklistId,
  }) async {
    try {
      isPreviewLoading.value = true;
      errorMessage.value = '';
      pdfBytes.value = null;

      final url = buildDownloadUrl(
          levelId: levelId,
          projectId: projectId,
          towerId: towerId,
          buildingId: buildingId,
          roleId: roleId,
          phaseId: phaseId,
          checklistId: checklistId);

      final response = await getHttpBytes(url);

      if (response.statusCode == 200) {
        pdfBytes.value = response.bodyBytes;
        return true;
      } else {
        errorMessage.value =
            'Failed to preview report. Status: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      errorMessage.value = 'Failed to preview report: $e';
      return false;
    } finally {
      isPreviewLoading.value = false;
    }
  }

  Future<String?> downloadFloorReportPdf({
    required int levelId,
  }) async {
    try {
      if (pdfBytes.value == null) {
        Get.snackbar('Error', 'Please preview the report first');
        return null;
      }

      isDownloading.value = true;

      final dir = await getApplicationDocumentsDirectory();
      final filePath =
          '${dir.path}/floor_report_$levelId${DateTime.now().millisecondsSinceEpoch}.pdf';

      final file = File(filePath);
      await file.writeAsBytes(pdfBytes.value!, flush: true);

      Get.snackbar('Success', 'Report downloaded successfully');
      return filePath;
    } catch (e) {
      Get.snackbar('Error', 'Failed to download report: $e');
      return null;
    } finally {
      isDownloading.value = false;
    }
  }

  Future<void> openDownloadedFile(String filePath) async {
    try {
      // await OpenFilex.open(filePath);
    } catch (e) {
      Get.snackbar('Error', 'Unable to open file: $e');
    }
  }

  List<Map<String, dynamic>> get allChecklists {
    final stages = reportData.value?['stages'] as List?;
    if (stages == null) return [];

    final List<Map<String, dynamic>> result = [];
    for (final stageObj in stages) {
      final stage = stageObj as Map<String, dynamic>;
      final stageId = stage['stage_id'];
      final stageName = stage['stage_name'];
      final checklists = (stage['checklists'] as List?) ?? [];

      for (final checklistObj in checklists) {
        final checklist = Map<String, dynamic>.from(checklistObj as Map);
        checklist['stage_id'] = checklist['stage_id'] ?? stageId;
        checklist['stage_name'] = checklist['stage_name'] ?? stageName;
        result.add(checklist);
      }
    }
    return result;
  }

  List<Map<String, dynamic>> get filteredStages {
    final stages = reportData.value?['stages'] as List?;
    if (stages == null) return [];

    final selectedId = selectedChecklistId.value;
    if (selectedId == null) {
      return stages
          .map((e) => Map<String, dynamic>.from(e as Map<String, dynamic>))
          .toList();
    }

    final List<Map<String, dynamic>> filtered = [];
    for (final stageObj in stages) {
      final stage = Map<String, dynamic>.from(stageObj as Map<String, dynamic>);
      final checklists = (stage['checklists'] as List?) ?? [];
      final matchedChecklists = checklists
          .where((checklistObj) {
            final checklist = checklistObj as Map<String, dynamic>;
            return ((checklist['id'] ?? 0) as num).toInt() == selectedId;
          })
          .map((e) => Map<String, dynamic>.from(e as Map<String, dynamic>))
          .toList();

      if (matchedChecklists.isNotEmpty) {
        stage['checklists'] = matchedChecklists;
        filtered.add(stage);
      }
    }
    return filtered;
  }

  void selectChecklist(int? checklistId) {
    selectedChecklistId.value = checklistId;
  }

  int _getChecklistCount(List<Map<String, dynamic>> stages) {
    int total = 0;
    for (final stage in stages) {
      final checklists = (stage['checklists'] as List?) ?? [];
      total += checklists.length;
    }
    return total;
  }

  int _getQuestionCount(List<Map<String, dynamic>> stages) {
    int total = 0;
    for (final stage in stages) {
      final checklists = (stage['checklists'] as List?) ?? [];
      for (final checklistObj in checklists) {
        final checklist = checklistObj as Map<String, dynamic>;
        final questionCounts =
            checklist['question_counts'] as Map<String, dynamic>?;
        total += ((questionCounts?['total'] ?? 0) as num).toInt();
      }
    }
    return total;
  }

  int _getCompletedQuestionCount(List<Map<String, dynamic>> stages) {
    int total = 0;
    for (final stage in stages) {
      final checklists = (stage['checklists'] as List?) ?? [];
      for (final checklistObj in checklists) {
        final checklist = checklistObj as Map<String, dynamic>;
        final questionCounts =
            checklist['question_counts'] as Map<String, dynamic>?;
        total += ((questionCounts?['completed'] ?? 0) as num).toInt();
      }
    }
    return total;
  }

  int get totalChecklists => _getChecklistCount(filteredStages);

  int get totalQuestions => _getQuestionCount(filteredStages);

  int get completedQuestions => _getCompletedQuestionCount(filteredStages);

  int get pendingQuestions => totalQuestions - completedQuestions;

  Future<void> downloadAndOpenPdf(BuildContext context, String url) async {
    try {
      final uri = Uri.parse(url);

      final response = await getHttp(url);

      if (response.statusCode != 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: TText('Failed to load PDF (${response.statusCode})')),
        );
        return;
      }

      final dir = await getTemporaryDirectory();
      final fileName = uri.pathSegments.isNotEmpty
          ? uri.pathSegments.last.isNotEmpty
              ? uri.pathSegments.last
              : 'report.pdf'
          : 'report.pdf';

      final filePath = '${dir.path}/$fileName';
      final file = File(filePath);

      await file.writeAsBytes(response.bodyBytes, flush: true);

      Get.to(() => PdfViewerScreen(
            filePath: filePath,
            fileName: fileName,
            isPreviewFile: true,
          ));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: TText('Error while loading PDF: $e')),
      );
    }
  }
}
