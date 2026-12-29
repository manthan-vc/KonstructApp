// Dart imports:
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:printing/printing.dart';

// Project imports:
import 'package:konstruct/src/project/controller/floor_level_report_controller.dart';
import 'package:konstruct/widget/custom_app_bar.dart';
import '../../../constant/color_constant.dart';
import '../../../widget/custom_text_t.dart';

class FloorLevelReportScreen extends StatefulWidget {
  const FloorLevelReportScreen({
    super.key,
    required this.appbar,
    required this.projectId,
    required this.towerId,
    required this.buildingId,
    required this.phaseId,
    required this.levelId,
    required this.roleId,
  });

  final String appbar;
  final int projectId;
  final int towerId;
  final int buildingId;
  final int phaseId;
  final int levelId;
  final String roleId;

  @override
  State<FloorLevelReportScreen> createState() => _FloorLevelReportScreenState();
}

class _FloorLevelReportScreenState extends State<FloorLevelReportScreen> {
  final controller = Get.put(FloorLevelReportController());

  @override
  void initState() {
    super.initState();
    controller.fetchFloorReport(
      levelId: widget.levelId,
      projectId: widget.projectId,
      towerId: widget.towerId,
      buildingId: widget.buildingId,
      roleId: widget.roleId,
      phaseId: widget.phaseId,
    );
  }

  Future<void> _previewReport() async {
    final success = await controller.previewFloorReportPdf(
        levelId: widget.levelId,
        projectId: widget.projectId,
        towerId: widget.towerId,
        buildingId: widget.buildingId,
        roleId: widget.roleId,
        phaseId: widget.phaseId,
        checklistId: controller.selectedChecklistId.value);

    if (!success) return;

    final Uint8List? bytes = controller.pdfBytes.value;
    if (bytes == null) return;
    if (!mounted) return;

    await Get.to(
      () => FloorReportPdfPreviewScreen(
        pdfBytes: bytes,
        levelId: widget.levelId,
        controller: controller,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xffF7F8FA),
      appBar: CustomAppBar(title: widget.appbar),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.value.isNotEmpty &&
            controller.reportData.value == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: TText(
                controller.errorMessage.value,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontSize: 14,
                ),
              ),
            ),
          );
        }

        final data = controller.reportData.value;
        if (data == null) {
          return const Center(
            child: TText(
              'No report found',
              style: TextStyle(fontSize: 14),
            ),
          );
        }

        final floor = (data['floor'] as Map<String, dynamic>?) ?? {};
        final stages = controller.filteredStages;
        final allChecklists = controller.allChecklists;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed:
                      controller.isPreviewLoading.value ? null : _previewReport,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: ColorConstant.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: controller.isPreviewLoading.value
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.remove_red_eye_outlined, size: 20),
                  label: const TText(
                    'Preview Report',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xffE8E8E8)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryTile(
                            label: 'Floor',
                            value: floor['name']?.toString() ?? '-',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SummaryTile(
                            label: 'Building',
                            value: floor['building_name']?.toString() ?? '-',
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Divider(height: 1, color: Color(0xffECECEC)),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryTile(
                            label: 'Checklists',
                            value: controller.totalChecklists.toString(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SummaryTile(
                            label: 'Questions',
                            value: controller.totalQuestions.toString(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryTile(
                            label: 'Completed',
                            value: controller.completedQuestions.toString(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SummaryTile(
                            label: 'Pending',
                            value: controller.pendingQuestions.toString(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xffE8E8E8)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const TText(
                      'Checklist-wise Report',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonHideUnderline(
                      child: DropdownButtonFormField<int?>(
                        value: controller.selectedChecklistId.value,
                        isExpanded: true,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Color(0xff666666),
                          size: 22,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Select checklist',
                          hintStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: Color(0xff9E9E9E),
                          ),
                          filled: true,
                          fillColor: const Color(0xffFAFAFA),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: Color(0xffE8E8E8)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: Color(0xffE8E8E8)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: ColorConstant.primary),
                          ),
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                        selectedItemBuilder: (context) {
                          final items = [
                            {'id': null, 'name': 'All Checklists'},
                            ...allChecklists.map((checklist) => {
                                  'id': ((checklist['id'] ?? 0) as num).toInt(),
                                  'name': checklist['name']?.toString() ?? '-',
                                }),
                          ];

                          return items.map((item) {
                            return Align(
                              alignment: Alignment.centerLeft,
                              child: TText(
                                item['name']?.toString() ?? '-',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xff222222),
                                ),
                              ),
                            );
                          }).toList();
                        },
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: TText(
                              'All Checklists',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Color(0xff333333),
                              ),
                            ),
                          ),
                          ...allChecklists.map((checklist) {
                            final checklistId =
                                ((checklist['id'] ?? 0) as num).toInt();
                            final checklistName =
                                checklist['name']?.toString() ?? '-';

                            return DropdownMenuItem<int?>(
                              value: checklistId,
                              child: TText(
                                checklistName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xff333333),
                                ),
                              ),
                            );
                          }).toList(),
                        ],
                        onChanged: controller.selectChecklist,
                        dropdownColor: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        menuMaxHeight: 280,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (stages.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xffE8E8E8)),
                  ),
                  child: const TText(
                    'No checklist report found',
                    style: TextStyle(fontSize: 14),
                  ),
                )
              else
                ...stages.map((stage) {
                  final checklists = (stage['checklists'] as List?) ?? [];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xffE8E8E8)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TText(
                            stage['stage_name']?.toString() ?? 'Stage',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...checklists.map((e) {
                            final checklist = e as Map<String, dynamic>;
                            return _ChecklistTile(checklist: checklist);
                          }).toList(),
                        ],
                      ),
                    ),
                  );
                }).toList(),
            ],
          ),
        );
      }),
    );
  }
}

class FloorReportPdfPreviewScreen extends StatelessWidget {
  const FloorReportPdfPreviewScreen({
    super.key,
    required this.pdfBytes,
    required this.levelId,
    required this.controller,
  });

  final Uint8List pdfBytes;
  final int levelId;
  final FloorLevelReportController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: ColorConstant.primary,
        title: const TText(
          'Report Preview',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: PdfPreview(
        build: (format) async => pdfBytes,
        allowPrinting: false,
        allowSharing: false,
        canChangePageFormat: false,
        canDebug: false,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Obx(
            () => SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: controller.isDownloading.value
                    ? null
                    : () async {
                        final path = await controller.downloadFloorReportPdf(
                          levelId: levelId,
                        );
                        if (path != null) {
                          await controller.openDownloadedFile(path);
                        }
                      },
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: ColorConstant.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: controller.isDownloading.value
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.download_rounded),
                label: const TText(
                  'Download Report',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TText(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xff7A7A7A),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          TText(
            value,
            style: const TextStyle(
              fontSize: 16,
              color: ColorConstant.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistTile extends StatelessWidget {
  const _ChecklistTile({
    required this.checklist,
  });

  final Map<String, dynamic> checklist;

  @override
  Widget build(BuildContext context) {
    final questionCounts =
        (checklist['question_counts'] as Map<String, dynamic>?) ?? {};
    final items = (checklist['items'] as List?) ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xffFAFAFA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xffECECEC)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          title: TText(
            checklist['name']?.toString() ?? '-',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black87,
              fontSize: 14,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoRow(
                  label: 'Status',
                  value: checklist['status']?.toString() ?? '-',
                ),
                const SizedBox(height: 4),
                _InfoRow(
                  label: 'Current Role',
                  value:
                      checklist['current_accountable_role']?.toString() ?? '-',
                ),
                const SizedBox(height: 4),
                _InfoRow(
                  label: 'Questions',
                  value:
                      '${questionCounts['total'] ?? 0}  •  Completed ${questionCounts['completed'] ?? 0}',
                ),
              ],
            ),
          ),
          children: [
            const Divider(height: 20, color: Color(0xffEAEAEA)),
            ...items.map((itemObj) {
              final item = itemObj as Map<String, dynamic>;
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xffECECEC)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TText(
                      item['title']?.toString() ?? '-',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                        color: ColorConstant.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _InfoRow(
                      label: 'Status',
                      value: item['status']?.toString() ?? '-',
                    ),
                    const SizedBox(height: 4),
                    _InfoRow(
                      label: 'Attempts',
                      value: '${((item['attempts'] ?? 0) as num).toInt()}',
                    ),
                    const SizedBox(height: 4),
                    _InfoRow(
                      label: 'Latest Submission',
                      value:
                          item['latest_submission_status']?.toString() ?? '-',
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 110,
          child: TText(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xff7A7A7A),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: TText(
            value,
            style: const TextStyle(
              fontSize: 12.5,
              color: ColorConstant.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
