// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:signature/signature.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/home/model/project_by_user_model.dart';
import 'raiseSafetyObservationController.dart';

class RaiseSafetyObservation extends StatefulWidget {
  const RaiseSafetyObservation({super.key});

  @override
  State<RaiseSafetyObservation> createState() => _RaiseSafetyObservationState();
}

class _RaiseSafetyObservationState extends State<RaiseSafetyObservation> {
  static const Color primaryBlue = ColorConstant.primary;
  static const Color safetyOrange = Color(0xFFEA580C);
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color surfaceBg = Color(0xFFF3F6FA);
  static const Color inputFill = Color(0xFFF8FAFC);
  static const Color borderColor = Color(0xFFE2E8F0);

  final RaiseSafetyObservationController controller =
      Get.put(RaiseSafetyObservationController());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (controller.projects.isEmpty && !controller.isLoadingProjects.value) {
        controller.fetchProjects();
      } else if (controller.projects.isNotEmpty &&
          controller.selectedProject.value == null) {
        controller.onProjectSelected(controller.projects.first);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surfaceBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: 68,
        titleSpacing: 16,
        title: Row(
          children: [
            Material(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => Navigator.of(context).pop(),
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: slate900,
                    size: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: safetyOrange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: safetyOrange.withValues(alpha: 0.25),
                ),
              ),
              child: const Icon(
                Icons.health_and_safety_rounded,
                color: safetyOrange,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Raise Observation",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: slate900,
                      letterSpacing: -0.2,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    "Site HSE Safety Inspection",
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: slate500,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: primaryBlue.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: primaryBlue.withValues(alpha: 0.2)),
              ),
              child: const Text(
                "8 Steps",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: primaryBlue,
                ),
              ),
            ),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: borderColor),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTopNoticeBanner(),
                const SizedBox(height: 14),
                _sectionCard(
                  step: "01",
                  icon: Icons.report_problem_outlined,
                  title: "Unsafe Act / Condition",
                  isRequired: true,
                  children: [
                    _fieldLabel("Observation Category", required: true),
                    Obx(() {
                      return Row(
                        children: controller.categories.asMap().entries.map(
                          (entry) {
                            final index = entry.key;
                            final category = entry.value;
                            final isSelected =
                                controller.selectedCategory.value == category;
                            final isAct =
                                category.toLowerCase().contains('act');
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: index == 0 ? 10 : 0,
                                ),
                                child: GestureDetector(
                                  onTap: () {
                                    controller.selectedCategory.value =
                                        category;
                                  },
                                  child: AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? primaryBlue.withValues(alpha: 0.08)
                                          : inputFill,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: isSelected
                                            ? primaryBlue
                                            : borderColor,
                                        width: isSelected ? 1.5 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 30,
                                          height: 30,
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? primaryBlue
                                                : Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border: isSelected
                                                ? null
                                                : Border.all(
                                                    color: borderColor),
                                          ),
                                          child: Icon(
                                            isAct
                                                ? Icons.engineering_outlined
                                                : Icons.warning_amber_rounded,
                                            size: 17,
                                            color: isSelected
                                                ? Colors.white
                                                : slate500,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            category,
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: isSelected
                                                  ? FontWeight.w700
                                                  : FontWeight.w600,
                                              color: isSelected
                                                  ? primaryBlue
                                                  : slate700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ).toList(),
                      );
                    }),
                    const SizedBox(height: 14),
                    _fieldLabel("Description", required: true),
                    _textField(
                      "Describe the unsafe act or site condition observed...",
                      controller.descriptionCtrl,
                      maxLines: 3,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _sectionCard(
                  step: "02",
                  icon: Icons.location_on_outlined,
                  title: "Site Location",
                  isRequired: true,
                  children: [
                    _fieldLabel("Project", required: true),
                    Obx(() {
                      if (controller.isLoadingProjects.value) {
                        return _loadingBox("Loading projects...");
                      }

                      if (controller.projects.isEmpty) {
                        return _disabledDropdownBox<ProjectByUserModel>(
                          text: "No data available",
                          icon: Icons.apartment_rounded,
                        );
                      }

                      final selected = controller.selectedProject.value;
                      final currentProject = selected == null
                          ? null
                          : controller.projects.firstWhereOrNull(
                              (p) =>
                                  identical(p, selected) ||
                                  (selected.id != null && p.id == selected.id),
                            );

                      return _dropdown<ProjectByUserModel>(
                        hint: "Select Project...",
                        prefixIcon: Icons.apartment_rounded,
                        value: currentProject,
                        items: controller.projects.map((p) {
                          return DropdownMenuItem<ProjectByUserModel>(
                            value: p,
                            child: Text(
                              p.name ?? "N/A",
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: slate900,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          controller.onProjectSelected(val);
                        },
                      );
                    }),
                    const SizedBox(height: 12),
                    _fieldLabel("Wing / Building", required: true),
                    Obx(() {
                      if (controller.isLoadingWings.value) {
                        return _loadingBox("Loading wings...");
                      }

                      if (controller.wings.isEmpty) {
                        return _disabledDropdownBox<String>(
                          text: "No data available",
                          icon: Icons.domain_rounded,
                        );
                      }

                      final currentWing = controller.wings
                              .contains(controller.selectedWing.value)
                          ? controller.selectedWing.value
                          : null;

                      return _dropdown<String>(
                        hint: "Select Wing...",
                        prefixIcon: Icons.domain_rounded,
                        value: currentWing,
                        items: controller.wings.map((w) {
                          return DropdownMenuItem<String>(
                            value: w,
                            child: Text(
                              w,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: slate900,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          controller.onWingSelected(val);
                        },
                      );
                    }),
                    const SizedBox(height: 12),
                    _fieldLabel("Floor / Level", required: true),
                    Obx(() {
                      if (controller.isLoadingFloors.value) {
                        return _loadingBox("Loading floors...");
                      }

                      if (controller.selectedWing.value == null ||
                          controller.floors.isEmpty) {
                        final emptyText = controller.selectedWing.value == null
                            ? "Select Wing first..."
                            : "No data available";
                        return _disabledDropdownBox<String>(
                          text: emptyText,
                          icon: Icons.layers_outlined,
                        );
                      }

                      final currentFloor = controller.floors
                              .contains(controller.selectedFloor.value)
                          ? controller.selectedFloor.value
                          : null;

                      return _dropdown<String>(
                        hint: "Select Floor...",
                        prefixIcon: Icons.layers_outlined,
                        value: currentFloor,
                        items: controller.floors.map((f) {
                          return DropdownMenuItem<String>(
                            value: f,
                            child: Text(
                              f,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: slate900,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          controller.selectedFloor.value = val;
                        },
                      );
                    }),
                    const SizedBox(height: 12),
                    _fieldLabel("Flat / Work Area", required: true),
                    _textField(
                      "e.g. Flat 302, Shaft B, Staircase...",
                      controller.flatAreaCtrl,
                      prefixIcon: Icons.place_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _sectionCard(
                  step: "03",
                  icon: Icons.photo_camera_outlined,
                  title: "Site Photograph",
                  isRequired: true,
                  children: [
                    _photoUploadSection(),
                  ],
                ),
                const SizedBox(height: 14),
                _sectionCard(
                  step: "04",
                  icon: Icons.shield_outlined,
                  title: "Hazard & Risk Assessment",
                  isRequired: true,
                  trailing: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: safetyOrange.withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.grid_view_rounded,
                          color: safetyOrange,
                          size: 13,
                        ),
                        SizedBox(width: 4),
                        Text(
                          "Risk Matrix",
                          style: TextStyle(
                            color: safetyOrange,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  children: [
                    _fieldLabel("Identified Hazards", required: true),
                    _hazardGrid([
                      "1. Physical Hazard",
                      "2. Biological Hazard",
                      "3. Chemical Hazard",
                      "4. Mechanical Hazard",
                      "5. Ergonomical Hazard",
                      "6. Environmental Hazard",
                      "7. Fire/Explosion Hazard",
                      "8. Electrical Hazard",
                      "9. Psychological Hazard",
                      "10. Other Hazards",
                    ]),
                    const SizedBox(height: 16),
                    _fieldLabel("Risk Severity Level", required: true),
                    Obx(() {
                      return Row(
                        children: controller.risks.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final risk = entry.value;
                          final isSelected =
                              controller.selectedRisk.value == risk;
                          final riskColor = _riskColor(risk);
                          final shortLabel = risk.replaceAll(' Risk', '');
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: idx < controller.risks.length - 1 ? 8 : 0,
                              ),
                              child: GestureDetector(
                                onTap: () => controller.selectedRisk.value = risk,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 11,
                                    horizontal: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? riskColor.withValues(alpha: 0.1)
                                        : inputFill,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color:
                                          isSelected ? riskColor : borderColor,
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: riskColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          shortLabel,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: isSelected
                                                ? FontWeight.w700
                                                : FontWeight.w600,
                                            color: isSelected
                                                ? riskColor
                                                : slate700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 14),
                _sectionCard(
                  step: "05",
                  icon: Icons.business_center_outlined,
                  title: "Contractor Details",
                  isRequired: true,
                  children: [
                    _fieldLabel("Responsible Contractor", required: true),
                    Obx(() => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _dropdown<String>(
                              hint: "Select Contractor...",
                              prefixIcon: Icons.engineering_outlined,
                              value: controller.selectedContractor.value,
                              items: controller.contractors.map((c) {
                                return DropdownMenuItem<String>(
                                  value: c,
                                  child: Text(
                                    c,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: slate900,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                controller.selectedContractor.value = val;
                              },
                            ),
                            if (controller.selectedContractor.value ==
                                "Other(Please specify)") ...[
                              const SizedBox(height: 12),
                              _fieldLabel("Specify Contractor Name",
                                  required: true),
                              _textField(
                                "Enter contractor name",
                                controller.otherContractorCtrl,
                                prefixIcon: Icons.edit_outlined,
                              ),
                            ],
                          ],
                        )),
                  ],
                ),
                const SizedBox(height: 14),
                _sectionCard(
                  step: "06",
                  icon: Icons.event_available_outlined,
                  title: "Target Closure Schedule",
                  isRequired: true,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel("Target Date", required: true),
                              Obx(() {
                                final dt = controller.targetDate.value;
                                final hasVal = dt != null;
                                return _pickerTile(
                                  icon: Icons.calendar_today_rounded,
                                  text: hasVal
                                      ? "${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}"
                                      : "Select Date",
                                  isSelected: hasVal,
                                  onTap: () async {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: DateTime.now(),
                                      firstDate: DateTime(2000),
                                      lastDate: DateTime(2100),
                                    );
                                    if (picked != null) {
                                      controller.targetDate.value = picked;
                                    }
                                  },
                                );
                              }),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel("Target Time", required: true),
                              Obx(() {
                                final t = controller.targetTime.value;
                                final hasVal = t != null;
                                return _pickerTile(
                                  icon: Icons.access_time_rounded,
                                  text: hasVal
                                      ? t.format(context)
                                      : "Select Time",
                                  isSelected: hasVal,
                                  onTap: () async {
                                    final picked = await showTimePicker(
                                      context: context,
                                      initialTime: TimeOfDay.now(),
                                    );
                                    if (picked != null) {
                                      controller.targetTime.value = picked;
                                    }
                                  },
                                );
                              }),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _sectionCard(
                  step: "07",
                  icon: Icons.build_circle_outlined,
                  title: "Corrective & Preventive Action",
                  isRequired: true,
                  children: [
                    _fieldLabel("Corrective Action (CA)", required: true),
                    _textField(
                      "Immediate action required to fix the hazard...",
                      controller.correctiveActionCtrl,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),
                    _fieldLabel("Preventive Action (PA)"),
                    _textField(
                      "Long-term measure to prevent recurrence...",
                      controller.preventiveActionCtrl,
                      maxLines: 2,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _sectionCard(
                  step: "08",
                  icon: Icons.draw_outlined,
                  title: "Creator Signature",
                  isRequired: true,
                  trailing: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => controller.signatureController.clear(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFFFECACA),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.refresh_rounded,
                            size: 13,
                            color: Color(0xFFDC2626),
                          ),
                          SizedBox(width: 4),
                          Text(
                            "Clear",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: inputFill,
                        border: Border.all(color: borderColor, width: 1.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(11),
                            ),
                            child: Signature(
                              controller: controller.signatureController,
                              height: 145,
                              backgroundColor: Colors.white,
                            ),
                          ),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: const BoxDecoration(
                              color: inputFill,
                              borderRadius: BorderRadius.vertical(
                                bottom: Radius.circular(11),
                              ),
                              border: Border(
                                top: BorderSide(color: borderColor),
                              ),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.gesture_rounded,
                                  size: 14,
                                  color: slate400,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  "Sign above with your finger before submitting",
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: slate500,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildTopNoticeBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: safetyOrange.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.verified_user_outlined,
              color: Color(0xFFFB923C),
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "HSE Field Observation Report",
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  "Complete all mandatory (*) fields with site photo evidence.",
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFFCBD5E1),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: borderColor)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: borderColor, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Cancel",
                      style: TextStyle(
                        color: slate700,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Obx(() {
                  final submitting = controller.isSubmitting.value;
                  return SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: submitting
                          ? null
                          : () => controller.submitObservation(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: safetyOrange,
                        disabledBackgroundColor:
                            safetyOrange.withValues(alpha: 0.6),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (submitting)
                            const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          else
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              color: Colors.white,
                              size: 19,
                            ),
                          const SizedBox(width: 8),
                          Text(
                            submitting
                                ? "Submitting..."
                                : "Submit Observation",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String step,
    required IconData icon,
    required String title,
    required bool isRequired,
    required List<Widget> children,
    Widget? trailing,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: primaryBlue.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, color: primaryBlue, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "STEP $step",
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: safetyOrange,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 1),
                      RichText(
                        text: TextSpan(
                          text: title,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: slate900,
                          ),
                          children: [
                            if (isRequired)
                              const TextSpan(
                                text: " *",
                                style: TextStyle(
                                  color: Color(0xFFDC2626),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  trailing,
                ],
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String text, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            fontSize: 12,
            color: slate500,
            fontWeight: FontWeight.w600,
          ),
          children: [
            if (required)
              const TextSpan(
                text: " *",
                style: TextStyle(
                  color: Color(0xFFDC2626),
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _riskColor(String risk) {
    final lower = risk.toLowerCase();
    if (lower.contains('high')) return const Color(0xFFDC2626);
    if (lower.contains('medium')) return const Color(0xFFD97706);
    return const Color(0xFF16A34A);
  }

  Widget _hazardGrid(List<String> items) {
    return Obx(() {
      return Column(
        children: [
          for (int i = 0; i < items.length; i += 2)
            Padding(
              padding: EdgeInsets.only(bottom: i + 2 < items.length ? 8 : 0),
              child: Row(
                children: [
                  Expanded(child: _hazardTile(items[i])),
                  const SizedBox(width: 8),
                  Expanded(
                    child: i + 1 < items.length
                        ? _hazardTile(items[i + 1])
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
        ],
      );
    });
  }

  Widget _hazardTile(String title) {
    final isSelected = controller.selectedHazards.contains(title);
    return GestureDetector(
      onTap: () => controller.toggleHazard(title),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? primaryBlue.withValues(alpha: 0.08)
              : inputFill,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? primaryBlue : borderColor,
            width: isSelected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: isSelected ? primaryBlue : Colors.white,
                border: Border.all(
                  color: isSelected ? primaryBlue : slate400,
                  width: 1.3,
                ),
                borderRadius: BorderRadius.circular(5),
              ),
              child: isSelected
                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 13)
                  : null,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? primaryBlue : slate700,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pickerTile({
    required IconData icon,
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: inputFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? primaryBlue.withValues(alpha: 0.5) : borderColor,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 17,
              color: isSelected ? primaryBlue : slate500,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? slate900 : slate400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loadingBox(String message) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: inputFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation(primaryBlue),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            message,
            style: const TextStyle(
              fontSize: 13,
              color: slate500,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _disabledDropdownBox<T>({
    required String text,
    required IconData icon,
  }) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: inputFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: slate400),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<T>(
                value: null,
                isExpanded: true,
                disabledHint: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 13,
                    color: slate400,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: slate400,
                ),
                items: const [],
                onChanged: null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dropdown<T>({
    required String hint,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required Function(T?) onChanged,
    IconData? prefixIcon,
  }) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: inputFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          if (prefixIcon != null) ...[
            Icon(prefixIcon, size: 18, color: primaryBlue),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<T>(
                value: value,
                isExpanded: true,
                dropdownColor: Colors.white,
                borderRadius: BorderRadius.circular(12),
                hint: Text(
                  hint,
                  style: const TextStyle(
                    fontSize: 13,
                    color: slate400,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: slate500,
                ),
                items: items,
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _textField(
    String hint,
    TextEditingController textController, {
    int maxLines = 1,
    IconData? prefixIcon,
  }) {
    return TextFormField(
      controller: textController,
      maxLines: maxLines,
      minLines: maxLines > 1 ? maxLines : 1,
      style: const TextStyle(
        fontSize: 13.5,
        color: slate900,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12.5, color: slate400),
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, size: 18, color: slate500)
            : null,
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryBlue, width: 1.5),
        ),
      ),
    );
  }

  Widget _photoUploadSection() {
    return Obx(() {
      if (controller.photoAttachment.value != null) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            children: [
              GestureDetector(
                onTap: () => controller.editPhotoAttachment(),
                child: Image.file(
                  controller.photoAttachment.value!,
                  height: 210,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: GestureDetector(
                  onTap: () => controller.photoAttachment.value = null,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 10,
                bottom: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF4ADE80),
                        size: 14,
                      ),
                      SizedBox(width: 5),
                      Text(
                        "Photo Attached",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 10,
                bottom: 10,
                child: GestureDetector(
                  onTap: () => controller.editPhotoAttachment(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: primaryBlue.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.edit_outlined,
                          color: Colors.white,
                          size: 14,
                        ),
                        SizedBox(width: 5),
                        Text(
                          "Mark Image",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return CustomPaint(
        foregroundPainter: _DashedRectPainter(
          color: safetyOrange.withValues(alpha: 0.45),
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBF7),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: safetyOrange.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add_a_photo_outlined,
                  color: safetyOrange,
                  size: 24,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Capture or Upload Evidence",
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: slate900,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                "Supported formats: JPG, JPEG, PNG",
                style: TextStyle(
                  fontSize: 11.5,
                  color: slate500,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _uploadButton(
                      icon: Icons.photo_library_outlined,
                      label: "Gallery",
                      isPrimary: false,
                      onTap: () => controller.pickImage(ImageSource.gallery),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _uploadButton(
                      icon: Icons.camera_alt_outlined,
                      label: "Camera",
                      isPrimary: true,
                      onTap: () => controller.pickImage(ImageSource.camera),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _uploadButton({
    required IconData icon,
    required String label,
    required bool isPrimary,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      height: 44,
      child: Material(
        color: isPrimary ? safetyOrange : Colors.white,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: isPrimary
                  ? null
                  : Border.all(color: safetyOrange.withValues(alpha: 0.4)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: isPrimary ? Colors.white : safetyOrange,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: isPrimary ? Colors.white : safetyOrange,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  final Color color;
  _DashedRectPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    const double dashWidth = 6;
    const double dashSpace = 4;

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(12),
    );

    final path = Path()..addRRect(rrect);
    final dashPath = Path();
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        dashPath.addPath(
          metric.extractPath(distance, distance + dashWidth),
          Offset.zero,
        );
        distance += dashWidth + dashSpace;
      }
    }

    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
