// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/src/explore/screen/new_forms/controller/create_new_forms_controller.dart';
import 'package:konstruct/src/explore/screen/new_forms/model/manual_template_model.dart';
import 'package:konstruct/widget/custom_app_bar.dart';
import 'package:konstruct/widget/custom_material_button.dart';
import '../model/assign_user_role_model.dart';
import '../model/manual_floor_model.dart';
import '../model/manual_phase_model.dart';
import '../model/manual_stage_model.dart';
import '../model/manual_tower_model.dart';

class CreateNewFormScreen extends StatefulWidget {
  const CreateNewFormScreen({super.key});

  @override
  State<CreateNewFormScreen> createState() => _CreateNewFormScreenState();
}

class _CreateNewFormScreenState extends State<CreateNewFormScreen> {
  final TextEditingController templateSearchController =
      TextEditingController();
  final TextEditingController assignUserSearchController =
      TextEditingController();
  final TextEditingController phaseController = TextEditingController();
  final TextEditingController stageController = TextEditingController();
  final TextEditingController towerController = TextEditingController();
  final TextEditingController floorController = TextEditingController();

  final Map<int, bool> showCommentField = {};
  final Map<int, TextEditingController> commentControllers = {};

  @override
  void dispose() {
    templateSearchController.dispose();
    assignUserSearchController.dispose();

    for (final controller in commentControllers.values) {
      controller.dispose();
    }

    super.dispose();
  }

  TextEditingController _getCommentController(int questionId) {
    if (!commentControllers.containsKey(questionId)) {
      commentControllers[questionId] = TextEditingController();
    }
    return commentControllers[questionId]!;
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CreateNewFormsController());
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xffF6F8FB),
      appBar: CustomAppBar(title: "New Form"),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildNoticeCard(),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    DropdownMenu<ManualTemplateModel>(
                      controller: templateSearchController,
                      expandedInsets: EdgeInsets.zero,
                      requestFocusOnTap: true,
                      enableSearch: true,
                      enableFilter: true,
                      menuHeight: 320,
                      hintText: "Search and select template",
                      initialSelection: controller.selectedTemplate.value,
                      // leadingIcon: const Icon(
                      //   Icons.dashboard_customize_outlined,
                      //   color: Color(0xff64748B),
                      // ),
                      inputDecorationTheme: _dropdownDecorationTheme(),
                      onSelected: (value) {
                        controller.selectTemplate(value);
                      },
                      dropdownMenuEntries:
                          controller.manualChecklist.map((template) {
                        return DropdownMenuEntry<ManualTemplateModel>(
                          value: template,
                          label: template.name ?? "",
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    DropdownMenu<ManualPhaseModel>(
                      controller: phaseController,
                      expandedInsets: EdgeInsets.zero,
                      requestFocusOnTap: true,
                      enableSearch: true,
                      enableFilter: true,
                      menuHeight: 320,
                      hintText: "Search and select phase",
                      initialSelection: controller.selectedPhase.value,
                      // leadingIcon: const Icon(
                      //   Icons.dashboard_customize_outlined,
                      //   color: Color(0xff64748B),
                      // ),
                      inputDecorationTheme: _dropdownDecorationTheme(),
                      onSelected: (value) {
                        controller.selectPhase(value);
                        stageController.clear();
                        controller.fetchStage(value!.phaseId.toString());
                      },
                      dropdownMenuEntries: controller.phaseModel.map((phase) {
                        return DropdownMenuEntry<ManualPhaseModel>(
                          value: phase,
                          label: phase.phaseName ?? "",
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    DropdownMenu<ManualStageModel>(
                      controller: stageController,
                      expandedInsets: EdgeInsets.zero,
                      requestFocusOnTap: true,
                      enableSearch: true,
                      enableFilter: true,
                      menuHeight: 320,
                      hintText: "Search and select stage",
                      initialSelection: controller.selectedStage.value,
                      // leadingIcon: const Icon(
                      //   Icons.dashboard_customize_outlined,
                      //   color: Color(0xff64748B),
                      // ),
                      inputDecorationTheme: _dropdownDecorationTheme(),
                      onSelected: (value) {
                        controller.selectStage(value);
                        towerController.clear();
                        controller.fetchTower();
                      },
                      dropdownMenuEntries: controller.stageModel.map((stage) {
                        return DropdownMenuEntry<ManualStageModel>(
                          value: stage,
                          label: stage.stageName ?? "",
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    DropdownMenu<ManualTowerModel>(
                      controller: towerController,
                      expandedInsets: EdgeInsets.zero,
                      requestFocusOnTap: true,
                      enableSearch: true,
                      enableFilter: true,
                      menuHeight: 320,
                      hintText: "Search and select tower",
                      initialSelection: controller.selectedTower.value,
                      // leadingIcon: const Icon(
                      //   Icons.dashboard_customize_outlined,
                      //   color: Color(0xff64748B),
                      // ),
                      inputDecorationTheme: _dropdownDecorationTheme(),
                      onSelected: (value) {
                        controller.selectTower(value);
                        floorController.clear();
                        controller.fetchFloor(value!.buildingId.toString());
                      },
                      dropdownMenuEntries: controller.towerModel.map((tower) {
                        return DropdownMenuEntry<ManualTowerModel>(
                          value: tower,
                          label: tower.buildingName ?? "",
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    DropdownMenu<ManualFloorModel>(
                      controller: floorController,
                      expandedInsets: EdgeInsets.zero,
                      requestFocusOnTap: true,
                      enableSearch: true,
                      enableFilter: true,
                      menuHeight: 320,
                      hintText: "Search and select floor",
                      initialSelection: controller.selectedFloor.value,
                      // leadingIcon: const Icon(
                      //   Icons.dashboard_customize_outlined,
                      //   color: Color(0xff64748B),
                      // ),
                      inputDecorationTheme: _dropdownDecorationTheme(),
                      onSelected: (value) {
                        controller.selectFloor(value);
                      },
                      dropdownMenuEntries: controller.floorModel.map((floor) {
                        return DropdownMenuEntry<ManualFloorModel>(
                          value: floor,
                          label: floor.name ?? "",
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    Obx(() {
                      return InkWell(
                        onTap: () {
                          _showUserSelectionSheet(
                            context,
                            controller,
                          );
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xffF8FAFC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color(0xffE2E8F0),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Assign Users",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              if (controller.selectedUsers.isEmpty)
                                const Text(
                                  "Tap to select users",
                                  style: TextStyle(
                                    color: Color(0xff64748B),
                                  ),
                                )
                              else
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children:
                                      controller.selectedUsers.map((user) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xffDBEAFE),
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      child: Text(
                                        user.displayName,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 14),
                    TextField(
                      controller: controller.locationController,
                      decoration: _inputDecoration(
                        labelText: "Location",
                        hintText: "Enter location",
                        // prefixIcon: Icons.location_on_outlined,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildDateTimeSection(context, controller),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (controller.selectedTemplate.value != null) ...[
                ...controller.selectedTemplate.value!.sections!.map((section) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 18),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              height: 42,
                              width: 42,
                              decoration: BoxDecoration(
                                color: const Color(0xffE0ECFF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.fact_check_outlined,
                                color: Color(0xff2563EB),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                section.title ?? "",
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xff0F172A),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if ((section.description ?? "").isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            section.description ?? "",
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: const Color(0xff64748B),
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        ...section.questions!.map((question) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xffF8FAFC),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color(0xffE2E8F0),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        question.title ?? "",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15.5,
                                          color: Color(0xff0F172A),
                                        ),
                                      ),
                                    ),
                                    if (question.photoRequired == true)
                                      Container(
                                        margin: const EdgeInsets.only(left: 8),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xffFEF3C7),
                                          borderRadius:
                                              BorderRadius.circular(30),
                                        ),
                                        child: const Text(
                                          "Photo Required",
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xff92400E),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Obx(() {
                                  return Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: question.options?.map((option) {
                                          final isSelected =
                                              controller.selectedAnswers[
                                                      question.id] ==
                                                  option.id;

                                          Color selectedColor;
                                          Color lightColor;

                                          switch ((option.choice ?? "")
                                              .toLowerCase()) {
                                            case 'p':
                                              selectedColor =
                                                  const Color(0xff16A34A);
                                              lightColor =
                                                  const Color(0xffDCFCE7);
                                              break;
                                            case 'n':
                                              selectedColor =
                                                  const Color(0xffDC2626);
                                              lightColor =
                                                  const Color(0xffFEE2E2);
                                              break;
                                            case 'a':
                                              selectedColor =
                                                  const Color(0xffEA580C);
                                              lightColor =
                                                  const Color(0xffFFEDD5);
                                              break;
                                            default:
                                              selectedColor =
                                                  const Color(0xff475569);
                                              lightColor =
                                                  const Color(0xffE2E8F0);
                                          }

                                          return InkWell(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            onTap: null,
                                            //     () {
                                            //   controller.selectAnswer(
                                            //     question.id!,
                                            //     option.id!,
                                            //   );
                                            // },
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                  milliseconds: 180),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 12,
                                              ),
                                              decoration: BoxDecoration(
                                                color: isSelected
                                                    ? selectedColor
                                                    : lightColor,
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                border: Border.all(
                                                  color: isSelected
                                                      ? selectedColor
                                                      : selectedColor
                                                          .withValues(
                                                              alpha: 0.25),
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    isSelected
                                                        ? Icons
                                                            .check_circle_rounded
                                                        : Icons
                                                            .radio_button_unchecked_rounded,
                                                    size: 18,
                                                    color: isSelected
                                                        ? Colors.white
                                                        : selectedColor,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    option.name ?? "",
                                                    style: TextStyle(
                                                      color: isSelected
                                                          ? Colors.white
                                                          : selectedColor,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        }).toList() ??
                                        [],
                                  );
                                }),
                                // const SizedBox(height: 14),
                                // Row(
                                //   children: [
                                //     Container(
                                //       decoration: BoxDecoration(
                                //         color: Colors.white,
                                //         borderRadius: BorderRadius.circular(12),
                                //         border: Border.all(
                                //           color: const Color(0xffCBD5E1),
                                //         ),
                                //       ),
                                //       child: IconButton(
                                //         onPressed: null,
                                //         //     () {
                                //         //   setState(() {
                                //         //     showCommentField[question.id!] =
                                //         //     !(showCommentField[question.id!] ?? false);
                                //         //   });
                                //         // },
                                //         icon: const Icon(
                                //           Icons.chat_bubble_outline_rounded,
                                //           color: Color(0xff334155),
                                //         ),
                                //       ),
                                //     ),
                                //     const SizedBox(width: 10),
                                //     Container(
                                //       decoration: BoxDecoration(
                                //         color: const Color(0xff2563EB),
                                //         borderRadius: BorderRadius.circular(12),
                                //       ),
                                //       child: IconButton(
                                //         onPressed: null,
                                //         //     () async {
                                //         //   controller.setAttachment(
                                //         //     question.id!,
                                //         //     "file_path",
                                //         //   );
                                //         // },
                                //         icon: const Icon(
                                //           Icons.attach_file_rounded,
                                //           color: Colors.white,
                                //         ),
                                //       ),
                                //     ),
                                //   ],
                                // ),

                                const SizedBox(height: 24),

                                // if (showCommentField[question.id!] == true) ...[
                                //   const SizedBox(height: 14),
                                //   TextField(
                                //     controller:
                                //     _getCommentController(question.id!),
                                //     maxLines: 3,
                                //     decoration: _inputDecoration(
                                //       labelText: "Comment",
                                //       hintText: "Write your comment here",
                                //       prefixIcon:
                                //       Icons.mode_comment_outlined,
                                //     ),
                                //   ),
                                // ],
                                // const SizedBox(height: 14),
                                // Obx(() {
                                //   final hasSelection =
                                //       controller.selectedAnswers[question.id] !=
                                //           null;
                                //
                                //   if (!hasSelection) {
                                //     return const SizedBox.shrink();
                                //   }
                                //
                                //   return SizedBox(
                                //     width: double.infinity,
                                //     child: ElevatedButton(
                                //       onPressed: () {
                                //         // Question-level submit action
                                //       },
                                //       style: ElevatedButton.styleFrom(
                                //         elevation: 0,
                                //         backgroundColor:
                                //         const Color(0xff0F172A),
                                //         foregroundColor: Colors.white,
                                //         padding: const EdgeInsets.symmetric(
                                //           vertical: 14,
                                //         ),
                                //         shape: RoundedRectangleBorder(
                                //           borderRadius:
                                //           BorderRadius.circular(14),
                                //         ),
                                //       ),
                                //       child: const Text(
                                //         "Submit Question",
                                //         style: TextStyle(
                                //           fontWeight: FontWeight.w700,
                                //         ),
                                //       ),
                                //     ),
                                //   );
                                // }),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  );
                }),
              ] else
                Center(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          height: 70,
                          width: 70,
                          decoration: BoxDecoration(
                            color: const Color(0xffE0ECFF),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.assignment_outlined,
                            size: 34,
                            color: Color(0xff2563EB),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          "No Template Selected",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xff0F172A),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Select a checklist template to start filling the form.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xff64748B),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: CustomMaterialButton(
                  onPressed: () {
                    controller.submitChecklist();
                  },
                  title: "Submit Checklist",
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  void _showUserSelectionSheet(
    BuildContext context,
    CreateNewFormsController controller,
  ) {
    final searchController = TextEditingController();

    final RxList<AssignUserRoleModel> filteredUsers =
        <AssignUserRoleModel>[].obs;

    filteredUsers.assignAll(controller.userList);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Obx(() {
              return Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                ),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.75,
                  child: Column(
                    children: [
                      TextField(
                        controller: searchController,
                        decoration: const InputDecoration(
                          hintText: "Search users",
                          prefixIcon: Icon(Icons.search),
                        ),
                        onChanged: (value) {
                          filteredUsers.assignAll(
                            controller.userList.where((user) {
                              final text = "${user.firstName} "
                                      "${user.lastName} "
                                      "${user.role}"
                                  .toLowerCase();

                              return text.contains(
                                value.toLowerCase(),
                              );
                            }).toList(),
                          );

                          setSheetState(() {});
                        },
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: ListView.builder(
                          itemCount: filteredUsers.length,
                          itemBuilder: (_, index) {
                            final user = filteredUsers[index];

                            final isSelected = controller.selectedUsers.any(
                              (e) =>
                                  e.userId == user.userId &&
                                  e.role == user.role,
                            );

                            return CheckboxListTile(
                              value: isSelected,
                              onChanged: (_) {
                                controller.toggleUserSelection(
                                  user,
                                );

                                setSheetState(() {});
                              },
                              title: Text(
                                user.displayName,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            });
          },
        );
      },
    );
  }

  static InputDecoration _inputDecoration({
    required String labelText,
    String? hintText,
    IconData? prefixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, color: const Color(0xff64748B))
          : null,
      filled: true,
      fillColor: const Color(0xffF8FAFC),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: Colors.grey.shade200,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xff2563EB),
          width: 1.2,
        ),
      ),
    );
  }

  static InputDecorationTheme _dropdownDecorationTheme() {
    return InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xffF8FAFC),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),
      hintStyle: const TextStyle(
        color: Color(0xff94A3B8),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xffE2E8F0),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xff2563EB),
          width: 1.2,
        ),
      ),
    );
  }

  Widget _buildNoticeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFFDE68A),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD97706).withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              color: Color(0xFFFEF3C7),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              color: Color(0xFFD97706),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "This is a preview page for your reference only. You can take action after submitting the checklist from the list page.",
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF78350F),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateTimeSection(
    BuildContext context,
    CreateNewFormsController controller,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 320;
        final dateWidget = _buildDateCard(context, controller);
        final timeWidget = _buildTimeCard(context, controller);

        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              dateWidget,
              const SizedBox(height: 12),
              timeWidget,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: dateWidget),
            const SizedBox(width: 10),
            Expanded(child: timeWidget),
          ],
        );
      },
    );
  }

  Widget _buildDateCard(
    BuildContext context,
    CreateNewFormsController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RichText(
              text: const TextSpan(
                text: "Checklist Date ",
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF334155),
                ),
                children: [
                  TextSpan(
                    text: "*",
                    style: TextStyle(
                      color: Color(0xFFEF4444),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: () {
                controller.selectedChecklistDate.value = DateTime.now();
              },
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0).withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  "TODAY",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF64748B),
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            _arrowIconButton(
              icon: Icons.chevron_left_rounded,
              onTap: () {
                controller.selectedChecklistDate.value =
                    controller.selectedChecklistDate.value.subtract(
                  const Duration(days: 1),
                );
              },
            ),
            const SizedBox(width: 4),
            Expanded(
              child: InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: controller.selectedChecklistDate.value,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2035),
                  );
                  if (picked != null) {
                    controller.selectedChecklistDate.value = picked;
                  }
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Obx(() {
                          return Text(
                            controller.displayChecklistDate,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0F172A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          );
                        }),
                      ),
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 14,
                        color: Color(0xFF64748B),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            _arrowIconButton(
              icon: Icons.chevron_right_rounded,
              onTap: () {
                controller.selectedChecklistDate.value =
                    controller.selectedChecklistDate.value.add(
                  const Duration(days: 1),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTimeCard(
    BuildContext context,
    CreateNewFormsController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RichText(
              text: const TextSpan(
                text: "Checklist Time ",
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF334155),
                ),
                children: [
                  TextSpan(
                    text: "*",
                    style: TextStyle(
                      color: Color(0xFFEF4444),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: () {
                controller.selectedChecklistTime.value = TimeOfDay.now();
              },
              child: const Text(
                "Set to Current",
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2563EB),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: controller.selectedChecklistTime.value,
                  );
                  if (picked != null) {
                    controller.selectedChecklistTime.value = picked;
                  }
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Obx(() {
                          return Text(
                            controller.displayChecklistTime,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0F172A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          );
                        }),
                      ),
                      const Icon(
                        Icons.access_time_rounded,
                        size: 15,
                        color: Color(0xFF64748B),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            InkWell(
              onTap: () {
                controller.selectedChecklistTime.value = TimeOfDay.now();
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Text(
                  "Now",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF334155),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _arrowIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 32,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Icon(
          icon,
          size: 20,
          color: const Color(0xFF475569),
        ),
      ),
    );
  }
}
