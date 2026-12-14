// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:camerawesome/camerawesome_plugin.dart';
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/src/project/controller/floor_level_checklist_controller.dart';
import 'package:konstruct/widget/custom_app_bar.dart';
import 'package:konstruct/widget/custom_material_button.dart';
import '../../../sessions/local_preference.dart';
import '../../../widget/custom_text_t.dart';
import '../../../widget/photoView/photo_view.dart';
import '../../../widget/toast_dialog.dart';
import '../../checklist/model/check_list_model_csm.dart';

class FloorLevelChecklistScreen extends StatefulWidget {
  const FloorLevelChecklistScreen(
      {super.key,
      required this.mode,
      required this.projectID,
      required this.phaseID,
      required this.towerName,
      required this.towerID,
      required this.floorID});

  final String mode;
  final String projectID;
  final String phaseID;
  final String towerName;
  final String towerID;
  final String floorID;

  @override
  State<FloorLevelChecklistScreen> createState() =>
      _FloorLevelChecklistScreenState();
}

class _FloorLevelChecklistScreenState extends State<FloorLevelChecklistScreen> {
  late FloorLevelChecklistController controller;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<FloorLevelChecklistController>()) {
      controller = Get.find<FloorLevelChecklistController>();
    } else {
      controller = Get.put(FloorLevelChecklistController());
    }
    Future.delayed(
      Duration.zero,
      () async {
        final role = await LocalPreference.getRole();
        if (role.trim().toLowerCase() == "intializer") {
          await controller.fetchInitConTText(
              projectID: widget.projectID,
              phaseID: widget.phaseID,
              towerID: widget.towerID,
              levelID: widget.floorID);
        }

        await controller.fetchTowerChecklistData(
            projectId: widget.projectID,
            phaseId: widget.phaseID,
            towerId: widget.towerID,
            buildingId: widget.towerID,
            levelId: widget.floorID);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.mode.trim().toLowerCase() == "intializer") {
      return _InitializerView();
    }

    return Scaffold(
      appBar: CustomAppBar(title: "Question"),
      body: Obx(() {
        final model = controller.floorChecklistResponse.value;
        final init = controller.initializerList;

        if (controller.floorNotificationLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
        if (model == null) {
          return const Center(child: TText("No questions found"));
        }
        final checklists = _getAllChecklists(model, init);

        final filteredChecklists = checklists
            .map((checklist) {
              final filteredItems = checklist.items
                  ?.where(
                      (item) => !controller.submittedItemIds.contains(item.id))
                  .toList();

              return Checklist(
                id: checklist.id,
                name: checklist.name,
                items: filteredItems,
              );
            })
            .where((c) => c.items != null && c.items!.isNotEmpty)
            .toList();

        if (filteredChecklists.isEmpty) {
          return const Center(child: TText("No questions found"));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: filteredChecklists.length,
          itemBuilder: (context, index) {
            return ChecklistGroupCard(
              checklist: filteredChecklists[index],
            );
          },
        );
      }),
    );
  }

  List<Checklist> _getAllChecklists(
      CheckListModelCSM model, List<Checklist> check) {
    final List<Checklist> allChecklists = [];

    if (model.results == null) return allChecklists;

    if (widget.mode.trim().toLowerCase() == "maker") {
      allChecklists.addAll(check);
      return allChecklists;
    }

    for (final result in model.results!) {
      if (result.assignedToMe != null) {
        allChecklists.addAll(result.assignedToMe!);
      }
      if (result.availableForMe != null) {
        allChecklists.addAll(result.availableForMe!);
      }
    }

    return allChecklists;
  }
}

class _QuestionCard extends StatefulWidget {
  final Items item;

  const _QuestionCard({required this.item});

  @override
  State<_QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<_QuestionCard> {
  bool showLogs = false;

  bool showComment = false;
  bool showCamera = false;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FloorLevelChecklistController>();

    final isMaker = controller.role.value.trim().toLowerCase() == "maker";
    final isCompleted = widget.item.status?.toLowerCase() == "completed";

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          final selectedOptionId = controller.selectedOptionId(widget.item.id!);
          final isOptionSelected = selectedOptionId != null;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// 🔹 TITLE
              TText(
                widget.item.title ?? "Question",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 12),

              /// 🔹 ICON ROW (only before selection)
              if (!isCompleted) // && !isOptionSelected
                Row(
                  children: [
                    /// COMMENT ICON
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          showComment = !showComment;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: showComment
                              ? Colors.orange.withOpacity(0.2)
                              : Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          showComment ? Icons.comment : Icons.comment_outlined,
                          size: 20,
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    /// CAMERA ICON
                    GestureDetector(
                      onTap: () async {
                        setState(() {
                          showCamera = !showCamera;
                        });

                        if (showCamera) {
                          await openCamera(
                              context, widget.item.id!, controller);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: showCamera
                              ? Colors.orange.withOpacity(0.2)
                              : Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.camera_alt, size: 20),
                      ),
                    ),
                  ],
                ),

              /// 🔹 COMMENT FIELD
              if (showComment)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: TextField(
                    key: ValueKey(widget.item.id),
                    onChanged: (value) {
                      controller.setRemark(widget.item.id!, value);
                    },
                    decoration: InputDecoration(
                      hintText: "Enter your comment...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

              /// 🔹 IMAGE COUNT
              if (showCamera)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Obx(() {
                    final images = controller.images[widget.item.id] ?? [];
                    return TText("${images.length} images added");
                  }),
                ),

              const SizedBox(height: 16),

              /// 🔹 OPTIONS + SUBMIT
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isMaker)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.item.options?.map((option) {
                            final isSelected = selectedOptionId == option.id;

                            Color bgColor;
                            Color textColor;

                            switch ((option.choice ?? "").toLowerCase()) {
                              case 'p':
                                bgColor = isSelected
                                    ? Colors.green
                                    : Colors.green.withOpacity(0.1);
                                textColor =
                                    isSelected ? Colors.white : Colors.green;
                                break;
                              case 'n':
                                bgColor = isSelected
                                    ? Colors.red
                                    : Colors.red.withOpacity(0.1);
                                textColor =
                                    isSelected ? Colors.white : Colors.red;
                                break;
                              case 'a':
                                bgColor = isSelected
                                    ? Colors.orange
                                    : Colors.orange.withOpacity(0.1);
                                textColor =
                                    isSelected ? Colors.white : Colors.orange;
                                break;
                              default:
                                bgColor = isSelected
                                    ? Colors.grey
                                    : Colors.grey.withOpacity(0.1);
                                textColor =
                                    isSelected ? Colors.white : Colors.grey;
                            }

                            return GestureDetector(
                              onTap: isCompleted
                                  ? null
                                  : () {
                                      controller.selectOption(
                                        itemId: widget.item.id!,
                                        optionId: option.id!,
                                      );
                                    },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: bgColor,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: textColor),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isSelected
                                          ? Icons.radio_button_checked
                                          : Icons.radio_button_unchecked,
                                      size: 16,
                                      color: textColor,
                                    ),
                                    const SizedBox(width: 6),
                                    TText(
                                      option.name ?? "",
                                      style: TextStyle(
                                        color: textColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList() ??
                          [],
                    ),

                  /// 🔥 SUBMIT BUTTON
                  if (!isMaker && isOptionSelected)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: CustomMaterialButton(
                        onPressed: () {
                          controller.submitAnswer(itemId: widget.item.id!);
                        },
                        title: "Submit",
                      ),
                    ),

                  /// 🔹 MAKER
                  if (isMaker && widget.item.status == "pending_for_maker")
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: CustomMaterialButton(
                        onPressed: isCompleted
                            ? null
                            : () {
                                controller.submitMakerAnswer(
                                    itemId: widget.item.id!);
                              },
                        title: "Submit",
                      ),
                    ),
                ],
              ),

              /// 🔹 STATUS
              Container(
                margin: const EdgeInsets.only(top: 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? Colors.green.shade100
                      : Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TText(
                  widget.item.status ?? "pending",
                  style: TextStyle(
                    fontSize: 12,
                    color: isCompleted ? Colors.green : Colors.orange,
                  ),
                ),
              ),

              /// 🔹 LOGS
              if (widget.item.submissions != null &&
                  widget.item.submissions!.isNotEmpty) ...[
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      showLogs = !showLogs;
                    });
                  },
                  child: TText(
                    showLogs ? "Hide Logs ▲" : "View Logs ▼",
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (showLogs) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: widget.item.submissions!.map((submission) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (submission.makerMedia != null) ...[
                                TText('Maker Photo:', style: _subLabelStyle()),
                                const SizedBox(height: 4),
                                GestureDetector(
                                    onTap: () {
                                      Get.to(() => PhotoViewScreen(
                                          imageUrl: submission.makerMedia));
                                    },
                                    child: Image.network(submission.makerMedia,
                                        height: 100, fit: BoxFit.cover)),
                                const SizedBox(height: 8),
                              ],
                              if (submission.reviewerPhoto != null) ...[
                                TText('Supervisor Photo:',
                                    style: _subLabelStyle()),
                                const SizedBox(height: 4),
                                GestureDetector(
                                    onTap: () {
                                      Get.to(() => PhotoViewScreen(
                                          imageUrl: submission.reviewerPhoto));
                                    },
                                    child: Image.network(
                                        submission.reviewerPhoto,
                                        height: 100,
                                        fit: BoxFit.cover)),
                                const SizedBox(height: 8),
                              ],
                              if (submission.inspectorPhoto != null) ...[
                                TText('Checker Photo:',
                                    style: _subLabelStyle()),
                                const SizedBox(height: 4),
                                GestureDetector(
                                    onTap: () {
                                      Get.to(() => PhotoViewScreen(
                                          imageUrl: submission.inspectorPhoto));
                                    },
                                    child: Image.network(
                                        submission.inspectorPhoto,
                                        height: 100,
                                        fit: BoxFit.cover)),
                                const SizedBox(height: 8),
                              ],
                              if (submission.sendMakerMediaMulti != null &&
                                  submission.sendMakerMediaMulti!.isNotEmpty)
                                _buildMediaGrid('Maker Photos:',
                                    submission.sendMakerMediaMulti!),
                              if (submission.sendSupervisorMediaMulti != null &&
                                  submission
                                      .sendSupervisorMediaMulti!.isNotEmpty)
                                _buildMediaGrid('Supervisor Photos:',
                                    submission.sendSupervisorMediaMulti!),
                              if (submission.sendCheckerMediaMulti != null &&
                                  submission.sendCheckerMediaMulti!.isNotEmpty)
                                _buildMediaGrid('Checker Photos:',
                                    submission.sendCheckerMediaMulti!),
                              _buildSubmissionRow(
                                  'Attempts:', submission.attempts?.toString()),
                              _buildSubmissionRow('Status:', submission.status),
                              if (submission.makerRemarks != null &&
                                  submission.makerRemarks!.isNotEmpty)
                                _buildSubmissionRow(
                                    'Maker Remarks:', submission.makerRemarks),
                              if (submission.supervisorRemarks != null &&
                                  submission.supervisorRemarks!.isNotEmpty)
                                _buildSubmissionRow('Supervisor Remarks:',
                                    submission.supervisorRemarks),
                              if (submission.checkerRemarks != null &&
                                  submission.checkerRemarks!.isNotEmpty)
                                _buildSubmissionRow('Checker Remarks:',
                                    submission.checkerRemarks),
                              if (submission.remarks != null)
                                _buildSubmissionRow(
                                    'Remarks:', submission.remarks),
                              if (submission.createdAt != null)
                                _buildSubmissionRow('Submitted At:',
                                    _formatDate(submission.createdAt!)),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ]
              ],
            ],
          );
        }),
      ),
    );
  }

  TextStyle _subLabelStyle() => const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 13,
      );

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr).toLocal();
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute}';
    } catch (e) {
      return dateStr;
    }
  }

  Widget _buildMediaGrid(String title, List<String> urls) {
    if (urls.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TText(title, style: _subLabelStyle()),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: urls
              .map((u) => GestureDetector(
                    onTap: () {
                      Get.to(() => PhotoViewScreen(
                          imageUrl: u)); // u is image URL or file path string
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        u,
                        height: 72,
                        width: 72,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildSubmissionRow(String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TText('$label ',
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          Expanded(
            child: TText(value, style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Future<void> openCamera(BuildContext context, int itemId,
      FloorLevelChecklistController controller) async {
    try {
      final capturedImagePath = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(
              title: const TText("Capture Image"),
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
            ),
            body: CameraAwesomeBuilder.awesome(
              saveConfig: SaveConfig.photo(),
              onMediaCaptureEvent: (event) {
                if (event.status == MediaCaptureStatus.success &&
                    event.isPicture) {
                  event.captureRequest.when(
                    single: (single) {
                      final path = single.file?.path;
                      if (path != null) {
                        Navigator.pop(context, path);
                      }
                    },
                    multiple: (_) {},
                  );
                }
              },
            ),
          ),
        ),
      );

      if (capturedImagePath != null && capturedImagePath.isNotEmpty) {
        final file = File(capturedImagePath);
        final list = controller.images[itemId] ?? [];
        list.add(file);
        controller.images[itemId] = list;
      }
    } catch (e) {
      showToastDialog(msg: "Camera failed");
    }
  }
}

class _InitializerView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FloorLevelChecklistController>();

    return Scaffold(
      appBar: CustomAppBar(title: "Checklists"),
      body: Obx(() {
        final data = controller.initializerList
            .where((c) =>
                !controller.initializedChecklistIds.contains(c.id.toString()))
            .toList();

        if (data.isEmpty) {
          return const Center(child: TText("No checklists found"));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: data.length,
          itemBuilder: (context, index) {
            final checklist = data[index];

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: ExpansionTile(
                title: TText(checklist.name ?? "Checklist"),
                subtitle: TText(
                  "${checklist.items?.length ?? 0} items",
                  style: const TextStyle(fontSize: 12),
                ),
                children: [
                  // Initialize button
                  if (checklist.status == "not_started")
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: CustomMaterialButton(
                        onPressed: () {
                          controller
                              .initializeChecklist(checklist.id.toString());
                        },
                        title: "Initialize",
                      ),
                    ),

                  Row(
                    children: [
                      const SizedBox(
                        width: 15.0,
                      ),
                      TText("Questions"),
                    ],
                  ),

                  // Questions list (VIEW ONLY)
                  ...checklist.items!.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;

                    final status = (item.status ?? "").trim().toLowerCase();
                    final canInitiateQuestion =
                        status == "not_started" || status == "pending";
                    final isItemInitialized =
                        status == "in_progress" || status == "completed";

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TText(
                                  "${index + 1}. ${item.title ?? "Question"}",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                                if (item.description != null &&
                                    item.description!.trim().isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  TText(
                                    item.description!,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                                if (item.options != null &&
                                    item.options!.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    children: item.options!.map((opt) {
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade200,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: TText(
                                          opt.name ?? "",
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isItemInitialized
                                              ? Colors.green.shade100
                                              : Colors.orange.shade100,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: TText(
                                          item.status ?? "pending",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: isItemInitialized
                                                ? Colors.green.shade800
                                                : Colors.orange.shade800,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    if (canInitiateQuestion)
                                      Expanded(
                                        child: CustomMaterialButton(
                                          onPressed: () {
                                            controller.initializeChecklistItem(
                                              checklistId:
                                                  checklist.id.toString(),
                                              itemId: item.id.toString(),
                                            );
                                          },
                                          title: "Initiate",
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 1),
                      ],
                    );
                  }).toList(),

                  if (checklist.items == null || checklist.items!.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: TText("No questions available"),
                    ),
                ],
              ),
            );
          },
        );
      }),
    );
  }
}

class ChecklistGroupCard extends StatefulWidget {
  final Checklist checklist;

  const ChecklistGroupCard({super.key, required this.checklist});

  @override
  State<ChecklistGroupCard> createState() => _ChecklistGroupCardState();
}

class _ChecklistGroupCardState extends State<ChecklistGroupCard> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FloorLevelChecklistController>();

    final items = widget.checklist.items
            ?.where((item) => !controller.submittedItemIds.contains(item.id))
            .toList() ??
        [];

    if (items.isEmpty) return const SizedBox();

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔹 HEADER
            Row(
              children: [
                Expanded(
                  child: TText(
                    widget.checklist.name ?? "Checklist",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      isExpanded = !isExpanded;
                    });
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TText(
                      isExpanded ? "Collapse" : "Expand",
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                )
              ],
            ),

            const SizedBox(height: 6),

            TText(
              "${items.length} items",
              style: TextStyle(fontSize: 12),
            ),

            const SizedBox(height: 12),

            /// 🔽 QUESTIONS
            if (isExpanded)
              Column(
                children: items.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _QuestionCard(item: item),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}
