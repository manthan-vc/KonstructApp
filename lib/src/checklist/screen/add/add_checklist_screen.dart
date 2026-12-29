// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/checklist/controller/add/add_checklist_controller.dart';
import 'package:konstruct/src/checklist/model/add/checklist_category_model.dart';
import 'package:konstruct/src/checklist/model/add/checklist_phase_model.dart';
import 'package:konstruct/src/checklist/model/add/checklist_purpose_model.dart';
import 'package:konstruct/src/checklist/model/add/checklist_stage_model.dart';
import 'package:konstruct/widget/custom_material_button.dart';
import 'package:konstruct/widget/custom_text_field.dart';
import '../../../../widget/custom_dropdown.dart';
import '../../../../widget/custom_text_t.dart';
import '../../../../widget/photo_annotation_screen.dart';
import '../../../project/model/flat_level_model.dart';
import '../../../project/model/tower_model.dart';
import '../../model/add/checklist_item.dart';

class AddChecklistScreen extends StatefulWidget {
  const AddChecklistScreen({
    super.key,
    required this.projectID,
    required this.flatID,
    required this.towerID,
    required this.levelID,
    required this.type,
    this.file,
    this.initialPhaseId,
    this.initialPhaseName,
    this.initialRoomId,
    this.initialRoomName,
  });

  final String projectID;
  final String flatID;
  final String towerID;
  final String levelID;
  final String type;
  final File? file;
  final String? initialPhaseId;
  final String? initialPhaseName;
  final int? initialRoomId;
  final String? initialRoomName;

  @override
  State<AddChecklistScreen> createState() => _AddChecklistScreenState();
}

class _AddChecklistScreenState extends State<AddChecklistScreen> {
  late final AddChecklistController controller;

  final TextEditingController questionController = TextEditingController();

  // Convenience getter for cleaner conditional checks
  bool get isUnitType => widget.type.toLowerCase() == 'unit';

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<AddChecklistController>()) {
      Get.delete<AddChecklistController>();
    }
    controller = Get.put(AddChecklistController());
    controller.fetchPurpose(
      widget.projectID,
      initialPhaseId: widget.initialPhaseId,
      initialPhaseName: widget.initialPhaseName,
    );
    controller.fetchCategory(widget.projectID);

    // Only fetch rooms if type is 'unit'
    if (isUnitType) {
      controller.fetchRoom(
        widget.projectID,
        initialRoomId: widget.initialRoomId,
        initialRoomName: widget.initialRoomName,
      );
    }
    if (widget.flatID.isEmpty &&
        widget.towerID.isEmpty &&
        widget.levelID.isEmpty) {
      controller.fetchTower();
    }
    if (widget.file != null) {
      controller.addQuestion(
        defaultImage: widget.file,
      );
    } else {
      controller.addQuestion();
    }
  }

  @override
  void dispose() {
    controller.titleController.dispose();
    questionController.dispose();
    super.dispose();
  }

  Widget _buildSectionHeader(
      String title, VoidCallback? onToggle, bool isExpanded) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: TText(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: ColorConstant.black,
              ),
            ),
          ),
          if (onToggle != null)
            IconButton(
              onPressed: onToggle,
              icon: Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                color: ColorConstant.grey,
              ),
            ),
        ],
      ),
    );
  }

  /// Rooms section — only rendered when type == 'unit'
  Widget _buildRoomsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 15.0, top: 10.0),
          child: TText("Rooms"),
        ),
        Container(
          padding: const EdgeInsets.only(left: 20, top: 10.0),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Obx(() {
              return Row(
                children: controller.rooms.map((room) {
                  final isSelected = controller.selectedRooms.contains(room);
                  return GestureDetector(
                    onTap: () {
                      if (controller.selectedRooms.contains(room)) {
                        controller.selectedRooms.remove(room);
                      } else {
                        controller.selectedRooms.add(room);
                      }
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? ColorConstant.primary
                            : Colors.grey[100],
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? ColorConstant.primary.withValues(alpha: 0.6)
                              : Colors.transparent,
                        ),
                      ),
                      child: TText(
                        room.rooms ?? "",
                        style: TextStyle(
                          color:
                              isSelected ? Colors.white : ColorConstant.primary,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildTitleSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: ColorConstant.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[300]!),
        boxShadow: [
          BoxShadow(
            color: ColorConstant.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextField(
            controller: controller.titleController,
            label: 'Enter Title',
            enableBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  BorderSide(color: ColorConstant.grey.withValues(alpha: 0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: ColorConstant.primary),
            ),
          ),

          if (widget.flatID.isEmpty &&
              widget.towerID.isEmpty &&
              widget.levelID.isEmpty) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(left: 15),
              child: TText("Tower"),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
              child: CustomDropdown<TowerModel, AddChecklistController>(
                hintText: "Select Tower",
                items: controller.tower,
                selectedItem: controller.selectedTower,
                getLabel: (item) => item.name ?? "",
                onChanged: (value) {
                  controller.selectedTower.value = value;
                  controller.fetchFloor(
                      controller.selectedTower.value?.id.toString() ?? "");
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 15),
              child: TText("Floor"),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
              child: CustomDropdown<FlatLevelModel, AddChecklistController>(
                hintText: "Select Floor",
                items: controller.floor,
                selectedItem: controller.selectedFloor,
                getLabel: (item) => item.name ?? "",
                onChanged: (value) {
                  controller.selectedFloor.value = value;
                  controller.selectedFlat.value = null;
                },
              ),
            ),
            Obx(() {
              final flats = (controller.selectedFloor.value?.flats ?? []).obs;

              if (flats.isEmpty) {
                return const SizedBox();
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 15),
                    child: TText("Flat"),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                    child: CustomDropdown<Flats, AddChecklistController>(
                      key: ValueKey(controller.selectedFloor.value?.id),
                      hintText: "Select Flat",
                      items: flats,
                      selectedItem: controller.selectedFlat,
                      getLabel: (item) => item.number ?? "",
                      onChanged: (value) {
                        controller.selectedFlat.value = value;
                      },
                    ),
                  ),
                ],
              );
            }),
          ],

          Padding(
            padding: const EdgeInsets.only(left: 15.0),
            child: TText("Purpose"),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
            child:
                CustomDropdown<ChecklistPurposeModel, AddChecklistController>(
              hintText: 'Select Purpose',
              items: controller.purpose,
              selectedItem: controller.selectedPurpose,
              getLabel: (purpose) => purpose.name?.purpose?.name ?? "",
              onChanged: (selected) {
                controller.selectedPurpose.value = selected;
                controller.selectedPhase.value = null;
                controller.selectedStage.value = null;
                controller.phase.clear();
                controller.stage.clear();
                if (selected != null) {
                  controller.fetchPhase(selected.id.toString());
                }
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(left: 15.0),
            child: TText("Phase"),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
            child: CustomDropdown<ChecklistPhaseModel, AddChecklistController>(
              hintText: 'Select Phase',
              items: controller.phase,
              selectedItem: controller.selectedPhase,
              getLabel: (phase) => phase.name ?? "",
              onChanged: (selected) {
                controller.selectedPhase.value = selected;
                controller.selectedStage.value = null;
                controller.stage.clear();
                if (selected != null) {
                  controller.fetchStage(selected.id.toString());
                }
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(left: 15.0),
            child: TText("Stage"),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
            child: CustomDropdown<ChecklistStageModel, AddChecklistController>(
              hintText: 'Select Stage',
              items: controller.stage,
              selectedItem: controller.selectedStage,
              getLabel: (stage) => stage.name ?? "",
              onChanged: (selected) {
                controller.selectedStage.value = selected;
              },
            ),
          ),

          /// CATEGORY
          Padding(
            padding: const EdgeInsets.only(left: 15.0),
            child: TText("Category"),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
            child:
                CustomDropdown<ChecklistCategoryModel, AddChecklistController>(
              hintText: 'Select Category',
              items: controller.category,
              selectedItem: controller.selectedCategory,
              getLabel: (category) => category.name ?? "",
              onChanged: (selected) {
                controller.selectedCategory.value = selected;
                controller.level1Items.value = selected?.level1 ?? [];
                controller.clearAllLevels();
              },
            ),
          ),

          /// LEVEL 1
          Obx(() {
            final level1Items = controller.selectedCategory.value?.level1 ?? [];
            if (level1Items.isEmpty) return const SizedBox();

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
              child: CustomDropdown<Level1, AddChecklistController>(
                key: ValueKey(controller.level1Items.hashCode.toString()),
                hintText: 'Select Level 1',
                items: controller.level1Items,
                selectedItem: controller.selectedLevel1,
                getLabel: (level) => level.name ?? "",
                onChanged: (selected) {
                  controller.selectedLevel1.value = selected;
                  controller.level2Items.value = selected?.level2 ?? [];
                  controller.selectedLevel2.value = null;
                  controller.selectedLevel3.value = null;
                  controller.selectedLevel4.value = null;
                  controller.selectedLevel5.value = null;
                  controller.selectedLevel6.value = null;
                },
              ),
            );
          }),

          /// LEVEL 2
          Obx(() {
            final level2Items = controller.selectedLevel1.value?.level2 ?? [];
            if (level2Items.isEmpty) return const SizedBox();

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
              child: CustomDropdown<Level2, AddChecklistController>(
                hintText: 'Select Level 2',
                items: controller.level2Items,
                selectedItem: controller.selectedLevel2,
                getLabel: (level) => level.name ?? "",
                onChanged: (selected) {
                  controller.selectedLevel2.value = selected;
                  controller.level3Items.value = selected?.level3 ?? [];
                  controller.selectedLevel3.value = null;
                  controller.selectedLevel4.value = null;
                  controller.selectedLevel5.value = null;
                  controller.selectedLevel6.value = null;
                },
              ),
            );
          }),

          /// LEVEL 3
          Obx(() {
            final level3Items = controller.selectedLevel2.value?.level3 ?? [];
            if (level3Items.isEmpty) return const SizedBox();

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
              child: CustomDropdown<Level3, AddChecklistController>(
                hintText: 'Select Level 3',
                items: controller.level3Items,
                selectedItem: controller.selectedLevel3,
                getLabel: (level) => level.name ?? "",
                onChanged: (selected) {
                  controller.selectedLevel3.value = selected;
                  controller.level4Items.value = selected?.level4 ?? [];
                  controller.selectedLevel4.value = null;
                  controller.selectedLevel5.value = null;
                  controller.selectedLevel6.value = null;
                },
              ),
            );
          }),

          /// LEVEL 4
          Obx(() {
            final level4Items = controller.selectedLevel3.value?.level4 ?? [];
            if (level4Items.isEmpty) return const SizedBox();

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
              child: CustomDropdown<Level4, AddChecklistController>(
                hintText: 'Select Level 4',
                items: controller.level4Items,
                selectedItem: controller.selectedLevel4,
                getLabel: (level) => level.name ?? "",
                onChanged: (selected) {
                  controller.selectedLevel4.value = selected;
                  controller.level5Items.value = selected?.level5 ?? [];
                  controller.selectedLevel5.value = null;
                  controller.selectedLevel6.value = null;
                },
              ),
            );
          }),

          /// LEVEL 5
          Obx(() {
            final level5Items = controller.selectedLevel4.value?.level5 ?? [];
            if (level5Items.isEmpty) return const SizedBox();

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
              child: CustomDropdown<Level5, AddChecklistController>(
                hintText: 'Select Level 5',
                items: controller.level5Items,
                selectedItem: controller.selectedLevel5,
                getLabel: (level) => level.name ?? "",
                onChanged: (selected) {
                  controller.selectedLevel5.value = selected;
                  controller.level6Items.value = selected?.level6 ?? [];
                  controller.selectedLevel6.value = null;
                },
              ),
            );
          }),

          /// LEVEL 6
          Obx(() {
            final level6Items = controller.selectedLevel5.value?.level6 ?? [];
            if (level6Items.isEmpty) return const SizedBox();

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
              child: CustomDropdown<Level6, AddChecklistController>(
                hintText: 'Select Level 6',
                items: controller.level6Items,
                selectedItem: controller.selectedLevel6,
                getLabel: (level) => level.name ?? "",
                onChanged: (selected) {
                  controller.selectedLevel6.value = selected;
                },
              ),
            );
          }),

          /// ROOMS — only visible when type == 'unit'
          if (isUnitType || controller.selectedFlat.value != null)
            _buildRoomsSection(),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: TText(
                    'Questions',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ColorConstant.black,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: controller.addQuestion,
                  icon: const Icon(Icons.add, color: ColorConstant.black),
                ),
              ],
            ),
          ),

          // Dynamic Questions
          Obx(() => Column(
                children: controller.questions.asMap().entries.map((entry) {
                  int qIndex = entry.key;
                  ChecklistItem question = entry.value;

                  return Container(
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Question Title
                        CustomTextField(
                          controller: question.controller, // ✅ fixed
                          label: "Enter Question ${qIndex + 1}",
                          hintText: "Enter your question",
                        ),

                        Row(
                          children: [
                            ElevatedButton.icon(
                              onPressed: () {
                                controller.captureQuestionImage(question);
                              },
                              icon: const Icon(Icons.camera_alt),
                              label: const Text("Add Photo"),
                            ),
                            TextButton(
                              child: const TText(
                                "Delete Question",
                                style: TextStyle(color: Colors.red),
                              ),
                              onPressed: () =>
                                  controller.removeQuestion(qIndex),
                            ),
                          ],
                        ),

                        Obx(() {
                          return Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: question.attachments
                                .asMap()
                                .entries
                                .map((entry) {
                              final index = entry.key;
                              final image = entry.value;

                              return Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.file(
                                      image,
                                      width: 100,
                                      height: 100,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    right: 0,
                                    top: 0,
                                    child: InkWell(
                                      onTap: () {
                                        question.attachments.removeAt(index);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          size: 15,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: InkWell(
                                      onTap: () async {
                                        final editedBytes = await Get.to(
                                          () => PhotoAnnotationScreen(
                                            imagePath: image.path,
                                          ),
                                        );

                                        if (editedBytes != null) {
                                          await image.writeAsBytes(
                                            editedBytes,
                                          );
                                          question.attachments.refresh();
                                        }
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        color: Colors.black54,
                                        child: const Icon(
                                          Icons.edit,
                                          color: Colors.white,
                                          size: 15,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          );
                        })
                      ],
                    ),
                  );
                }).toList(),
              )),

          CustomMaterialButton(
            title: "Submit",
            onPressed: () {
              controller.submitUserChecklist(
                widget.projectID,
                widget.flatID.isNotEmpty
                    ? widget.flatID
                    : (controller.selectedFlat.value?.id?.toString() ?? ""),
                widget.towerID.isNotEmpty
                    ? widget.towerID
                    : (controller.selectedTower.value?.id?.toString() ?? ""),
                widget.levelID.isNotEmpty
                    ? widget.levelID
                    : (controller.selectedFloor.value?.id?.toString() ?? ""),
              );
            },
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: ColorConstant.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back, color: ColorConstant.black),
        ),
        title: const TText(
          'ADD CHECKLIST',
          style: TextStyle(
            color: ColorConstant.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Container(
          color: Colors.grey[50],
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                _buildTitleSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
