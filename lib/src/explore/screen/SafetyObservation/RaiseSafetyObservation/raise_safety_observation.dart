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
import 'raiseSafetyObservationController.dart';

class RaiseSafetyObservation extends StatefulWidget {
  const RaiseSafetyObservation({super.key});

  @override
  State<RaiseSafetyObservation> createState() => _RaiseSafetyObservationState();
}

class _RaiseSafetyObservationState extends State<RaiseSafetyObservation> {
  static const Color primaryBlue = Color(0xFF4169F5);
  static const Color orange = Color(0xFFFF7A22);
  static const Color bgColor = Color(0xFFF4F5F7);

  final RaiseSafetyObservationController controller =
      Get.put(RaiseSafetyObservationController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: ColorConstant.primary,
        elevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: 90,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                ColorConstant.primary,
                ColorConstant.primary.withOpacity(0.8),
              ],
            ),
          ),
        ),
        title: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child:
                    const Icon(Icons.arrow_back, color: Colors.white, size: 20),
              ),
            ),
            const SizedBox(width: 14),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.assignment_outlined, color: Colors.white),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Raise Observation",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.5,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Fill the form to submit your report.",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Form(
          key: controller.formKey,
          child: Column(
            children: [
              _sectionCard(
                number: "1",
                title: "WHAT UNSAFE ACT /\nCONDITION OBSERVED",
                required: true,
                children: [
                  Obx(() => _dropdown<String>(
                        hint: "Select Category...",
                        value: controller.selectedCategory.value,
                        items: controller.categories.map((c) {
                          return DropdownMenuItem<String>(
                            value: c,
                            child:
                                Text(c, style: const TextStyle(fontSize: 12)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          controller.selectedCategory.value = val;
                        },
                      )),
                  const SizedBox(height: 12),
                  _textField("Short answer text", controller.descriptionCtrl),
                ],
              ),
              const SizedBox(height: 14),
              _sectionCard(
                number: "2",
                title: "LOCATION",
                required: true,
                children: [
                  _label("Wing"),
                  Obx(() => _dropdown<String>(
                        hint: "Select Wing...",
                        value: controller.selectedWing.value,
                        items: controller.wings.map((w) {
                          return DropdownMenuItem<String>(
                            value: w,
                            child:
                                Text(w, style: const TextStyle(fontSize: 12)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          controller.selectedWing.value = val;
                        },
                      )),
                  const SizedBox(height: 12),
                  _label("Floor"),
                  Obx(() => _dropdown<String>(
                        hint: "Select Floor...",
                        value: controller.selectedFloor.value,
                        items: controller.floors.map((f) {
                          return DropdownMenuItem<String>(
                            value: f,
                            child:
                                Text(f, style: const TextStyle(fontSize: 12)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          controller.selectedFloor.value = val;
                        },
                      )),
                  const SizedBox(height: 12),
                  _label("Flat/Area"),
                  _textField("Text input", controller.flatAreaCtrl),
                ],
              ),
              const SizedBox(height: 14),
              _sectionCard(
                number: "3",
                title: "PHOTOGRAPH OF UNSAFE ACT / CONDITION",
                required: true,
                children: [
                  _photoUploadSection(),
                ],
              ),
              const SizedBox(height: 14),
              _sectionCard(
                number: "4",
                title: "HAZARD/RISK",
                required: true,
                trailing: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: orange.withOpacity(0.3)),
                  ),
                  child: const Text(
                    "View Risk\nMatrix",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: orange,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                children: [
                  _label("Hazard (Checkboxes)"),
                  _checkbox("1. Physical Hazard"),
                  _checkbox("2. Biological Hazard"),
                  _checkbox("3. Chemical Hazard"),
                  _checkbox("4. Mechanical Hazard"),
                  _checkbox("5. Ergonomical Hazard"),
                  _checkbox("6. Environmental Hazard"),
                  _checkbox("7. Fire/Explosion Hazard"),
                  _checkbox("8. Electrical Hazard"),
                  _checkbox("9. Psychological Hazard"),
                  _checkbox("10. Other Hazards"),
                  const SizedBox(height: 12),
                  _label("Risk"),
                  Obx(() => _dropdown<String>(
                        hint: "Select Risk Level...",
                        value: controller.selectedRisk.value,
                        items: controller.risks.map((r) {
                          return DropdownMenuItem<String>(
                            value: r,
                            child:
                                Text(r, style: const TextStyle(fontSize: 12)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          controller.selectedRisk.value = val;
                        },
                      )),
                ],
              ),
              const SizedBox(height: 14),
              _sectionCard(
                number: "5",
                title: "NAME OF CONTRACTOR",
                required: true,
                children: [
                  Obx(() => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _dropdown<String>(
                            hint: "Select Contractor...",
                            value: controller.selectedContractor.value,
                            items: controller.contractors.map((c) {
                              return DropdownMenuItem<String>(
                                value: c,
                                child: Text(c,
                                    style: const TextStyle(fontSize: 12)),
                              );
                            }).toList(),
                            onChanged: (val) {
                              controller.selectedContractor.value = val;
                            },
                          ),
                          if (controller.selectedContractor.value ==
                              "Other(Please specify)") ...[
                            const SizedBox(height: 12),
                            _label("Please specify contractor"),
                            _textField("Enter contractor name",
                                controller.otherContractorCtrl),
                          ],
                        ],
                      )),
                ],
              ),
              const SizedBox(height: 14),
              _sectionCard(
                number: "6",
                title: "TARGET DATE",
                required: true,
                children: [
                  _label("Date"),
                  GestureDetector(
                    onTap: () async {
                      final dt = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (dt != null) controller.targetDate.value = dt;
                    },
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F2F4),
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(color: const Color(0xFFD1D5DB)),
                      ),
                      alignment: Alignment.centerLeft,
                      child: Obx(() => Text(
                            controller.targetDate.value != null
                                ? "${controller.targetDate.value!.day}/${controller.targetDate.value!.month}/${controller.targetDate.value!.year}"
                                : "Select Date",
                            style: const TextStyle(
                                fontSize: 12, color: Colors.black87),
                          )),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _label("Time (hh:mm)"),
                  GestureDetector(
                    onTap: () async {
                      final t = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (t != null) controller.targetTime.value = t;
                    },
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F2F4),
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(color: const Color(0xFFD1D5DB)),
                      ),
                      alignment: Alignment.centerLeft,
                      child: Obx(() => Text(
                            controller.targetTime.value != null
                                ? controller.targetTime.value!.format(context)
                                : "Select Time",
                            style: const TextStyle(
                                fontSize: 12, color: Colors.black87),
                          )),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _sectionCard(
                number: "7",
                title: "CA/PA TO BE TAKEN",
                required: true,
                children: [
                  _label("Corrective Action"),
                  _textField("Enter CA...", controller.correctiveActionCtrl),
                  const SizedBox(height: 12),
                  _label("Preventive Action"),
                  _textField("Enter PA...", controller.preventiveActionCtrl),
                ],
              ),
              const SizedBox(height: 14),
              _sectionCard(
                number: "8",
                title: "ASSIGN TO MAKER(S)",
                required: true,
                children: [
                  _labelWithRequired("Select Makers"),
                  GestureDetector(
                    onTap: () {
                      controller.isMakerDropdownOpen.value =
                          !controller.isMakerDropdownOpen.value;
                    },
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F2F4),
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(color: const Color(0xFFD1D5DB)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Obx(() {
                              if (controller.selectedMakers.isEmpty) {
                                return const Text("Select makers...",
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.black87));
                              }
                              return Text(
                                controller.selectedMakers
                                    .map(
                                        (m) => m["username"] ?? m["name"] ?? "")
                                    .join(", "),
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.black87),
                                overflow: TextOverflow.ellipsis,
                              );
                            }),
                          ),
                          Obx(() => Icon(
                                controller.isMakerDropdownOpen.value
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                                size: 20,
                              )),
                        ],
                      ),
                    ),
                  ),
                  Obx(() {
                    if (!controller.isMakerDropdownOpen.value) {
                      return const SizedBox.shrink();
                    }
                    return Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(color: const Color(0xFFD1D5DB)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16.0, vertical: 4.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                GestureDetector(
                                  onTap: () => controller.selectAllMakers(),
                                  child: const Text("Select All",
                                      style: TextStyle(
                                          color: primaryBlue,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold)),
                                ),
                                GestureDetector(
                                  onTap: () => controller.clearMakers(),
                                  child: const Text("Clear",
                                      style: TextStyle(
                                          color: Colors.red,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          ),
                          const Divider(),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: controller.makers.length,
                            itemBuilder: (context, index) {
                              final maker = controller.makers[index];
                              return Obx(() {
                                final name = maker["username"] ??
                                    maker["name"] ??
                                    "Unknown";
                                final isSelected =
                                    controller.selectedMakers.contains(maker);
                                return CheckboxListTile(
                                  dense: true,
                                  controlAffinity:
                                      ListTileControlAffinity.leading,
                                  title: Text(name,
                                      style: const TextStyle(fontSize: 13)),
                                  value: isSelected,
                                  activeColor: primaryBlue,
                                  onChanged: (bool? value) {
                                    controller.toggleMaker(maker);
                                  },
                                );
                              });
                            },
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 14),
              _sectionCard(
                number: "9",
                title: "CREATOR SIGNATURE",
                required: true,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Signature(
                        controller: controller.signatureController,
                        height: 150,
                        backgroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => controller.signatureController.clear(),
                      icon: const Icon(Icons.clear, size: 16),
                      label: const Text("Clear Signature",
                          style: TextStyle(fontSize: 12)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFD1D5DB)),
                        ),
                        child: const Center(
                          child: Text(
                            "Cancel",
                            style: TextStyle(
                              color: Color(0xFF1F2937),
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 2,
                    child: Obx(() => GestureDetector(
                          onTap: controller.isSubmitting.value
                              ? null
                              : () => controller.submitObservation(),
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              color: controller.isSubmitting.value
                                  ? Colors.grey
                                  : orange,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (controller.isSubmitting.value)
                                  const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2),
                                  )
                                else
                                  const Icon(Icons.save_outlined,
                                      color: Colors.white, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  controller.isSubmitting.value
                                      ? "Submitting..."
                                      : "Submit\nObservation",
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    height: 1.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String number,
    required String title,
    required bool required,
    required List<Widget> children,
    Widget? trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: orange.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  number,
                  style: const TextStyle(
                    color: orange,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    text: title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1F2937),
                      letterSpacing: 0.3,
                    ),
                    children: [
                      if (required)
                        const TextSpan(
                          text: " *",
                          style: TextStyle(color: Colors.red),
                        ),
                    ],
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing,
              ],
            ],
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _labelWithRequired(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: RichText(
          text: TextSpan(
            text: text,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
            children: const [
              TextSpan(
                text: " *",
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _checkbox(String title) {
    return Obx(() {
      final isSelected = controller.selectedHazards.contains(title);
      return GestureDetector(
        onTap: () => controller.toggleHazard(title),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: isSelected ? primaryBlue : Colors.white,
                  border: Border.all(
                      color:
                          isSelected ? primaryBlue : const Color(0xFF9CA3AF)),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: isSelected
                    ? const Icon(Icons.check, color: Colors.white, size: 14)
                    : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _dropdown<T>({
    required String hint,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required Function(T?) onChanged,
  }) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          hint: Text(
            hint,
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),
          icon: const Icon(Icons.keyboard_arrow_down, size: 20),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _textField(String hint, TextEditingController textController) {
    return TextFormField(
      controller: textController,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primaryBlue, width: 1.5),
        ),
      ),
    );
  }

  Widget _photoUploadSection() {
    return Obx(() {
      if (controller.photoAttachment.value != null) {
        return Column(
          children: [
            Stack(
              alignment: Alignment.topRight,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    controller.photoAttachment.value!,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                GestureDetector(
                  onTap: () => controller.photoAttachment.value = null,
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, color: Colors.red, size: 20),
                  ),
                ),
              ],
            ),
          ],
        );
      }

      return CustomPaint(
        painter: _DashedRectPainter(color: orange.withOpacity(0.5)),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Column(
            children: [
              const Icon(Icons.cloud_upload_outlined, color: orange, size: 44),
              const SizedBox(height: 16),
              const Text(
                "Attach observation photo",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF334155),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "PNG, JPG, JPEG",
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 24),
              _uploadButton(
                icon: Icons.image_outlined,
                label: "Select from Gallery",
                isPrimary: false,
                onTap: () => controller.pickImage(ImageSource.gallery),
              ),
              const SizedBox(height: 14),
              _uploadButton(
                icon: Icons.camera_alt_outlined,
                label: "Take Photo",
                isPrimary: true,
                onTap: () => controller.pickImage(ImageSource.camera),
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 48,
        decoration: BoxDecoration(
          color: isPrimary ? orange : const Color(0xFFFFF7ED),
          borderRadius: BorderRadius.circular(8),
          border: isPrimary ? null : Border.all(color: orange.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isPrimary ? Colors.white : orange, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isPrimary ? Colors.white : orange,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ],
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
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const double dashWidth = 6;
    const double dashSpace = 4;

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(12),
    );

    Path path = Path()..addRRect(rrect);
    Path dashPath = Path();
    for (var metric in path.computeMetrics()) {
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
