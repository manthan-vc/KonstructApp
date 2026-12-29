// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../../../widget/custom_text_t.dart';
import 'personal_details_controller.dart';

class PersonalDetailsPage extends StatelessWidget {
  const PersonalDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final PersonalDetailsController controller =
        Get.find<PersonalDetailsController>();
    final padding = MediaQuery.of(context).size.width * 0.04;

    return Scaffold(
      backgroundColor: ColorConstant.white,
      body: Form(
        key: controller.formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProfilePhotoSection(controller),
              const SizedBox(height: 16),
              _buildNameRow(controller),
              const SizedBox(height: 12),
              _buildGenderDateRow(controller),
              const SizedBox(height: 12),
              _buildContactTradeRow(controller),
              const SizedBox(height: 12),
              _buildSkillLevelSection(controller),
              const SizedBox(height: 12),
              _buildTextField(
                  'Contractor Firm Name*',
                  controller.firmNameController,
                  Icons.business_outlined,
                  'Firm Name',
                  'Firm name is required'),
              const SizedBox(height: 12),
              _buildIdProofSection(controller),
              const SizedBox(height: 12),
              _buildIdDocumentSection(controller),
              const SizedBox(height: 12),
              _buildTextField('ID Number*', controller.idNumberController,
                  Icons.numbers, 'Enter ID Number', 'ID number is required'),
              const SizedBox(height: 12),
              _buildNote(),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfilePhotoSection(PersonalDetailsController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TText('Profile Photo*',
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey)),
        const SizedBox(height: 8),
        Row(
          children: [
            Obx(() => Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: ColorConstant.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(35),
                    border: Border.all(
                        color: ColorConstant.primary.withValues(alpha: 0.3)),
                  ),
                  child: controller.profileImage.value != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(35),
                          child: Image.file(controller.profileImage.value!,
                              fit: BoxFit.cover),
                        )
                      : Icon(Icons.person,
                          size: 30,
                          color: ColorConstant.primary.withValues(alpha: 0.5)),
                )),
            const SizedBox(width: 12),
            Column(
              children: [
                _buildImageButton('Upload', Icons.upload_file,
                    () => controller.pickProfileImage(fromCamera: false)),
                const SizedBox(height: 6),
                _buildImageButton('Capture', Icons.camera_alt,
                    () => controller.pickProfileImage(fromCamera: true)),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildImageButton(String text, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: ColorConstant.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
          border:
              Border.all(color: ColorConstant.primary.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: ColorConstant.primary),
            const SizedBox(width: 4),
            TText(text,
                style: TextStyle(
                    color: ColorConstant.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildNameRow(PersonalDetailsController controller) {
    return Row(
      children: [
        Expanded(
            child: _buildTextField(
                'First Name*',
                controller.firstNameController,
                Icons.person_outline,
                'First Name',
                'First name is required')),
        const SizedBox(width: 10),
        Expanded(
            child: _buildTextField('Last Name*', controller.lastNameController,
                Icons.person_outline, 'Last Name', 'Last name is required')),
      ],
    );
  }

  Widget _buildGenderDateRow(PersonalDetailsController controller) {
    return Row(
      children: [
        Expanded(child: _buildGenderField(controller)),
        const SizedBox(width: 10),
        Expanded(child: _buildDateField(controller)),
      ],
    );
  }

  Widget _buildContactTradeRow(PersonalDetailsController controller) {
    return Row(
      children: [
        Expanded(child: _buildContactField(controller)),
        const SizedBox(width: 10),
        Expanded(child: _buildTradeField(controller)),
      ],
    );
  }

  Widget _buildTextField(String label, TextEditingController textController,
      IconData icon, String hint, String errorMessage,
      {TextInputType? keyboardType, List<TextInputFormatter>? formatters}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TText(label,
            style: const TextStyle(
                fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: ColorConstant.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: TextFormField(
            controller: textController,
            keyboardType: keyboardType,
            inputFormatters: formatters,
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(fontSize: 12),
              border: InputBorder.none,
              prefixIcon: Icon(icon, size: 18),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            validator: (value) =>
                (value == null || value.trim().isEmpty) ? errorMessage : null,
            onChanged: (value) =>
                Get.find<PersonalDetailsController>().updateValidation(),
          ),
        ),
      ],
    );
  }

  Widget _buildGenderField(PersonalDetailsController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TText('Gender*',
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey)),
        const SizedBox(height: 6),
        Obx(() => Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: ColorConstant.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: DropdownButtonFormField<String>(
                value: controller.selectedGender.value.isEmpty
                    ? null
                    : controller.selectedGender.value,
                style: const TextStyle(fontSize: 13, color: Colors.black),
                decoration: const InputDecoration(
                  hintText: 'Select',
                  hintStyle: TextStyle(fontSize: 12),
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.people_outline, size: 18),
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
                items: controller.genderOptions
                    .map((gender) =>
                        DropdownMenuItem(value: gender, child: TText(gender)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    controller.selectedGender.value = value;
                    controller.updateValidation();
                  }
                },
                validator: (value) =>
                    (value == null || value.isEmpty) ? 'Select gender' : null,
              ),
            )),
      ],
    );
  }

  Widget _buildDateField(PersonalDetailsController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TText('Date of Birth*',
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey)),
        const SizedBox(height: 6),
        Obx(() => Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: ColorConstant.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: InkWell(
                onTap: () => _selectDate(controller),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.calendar_month, size: 18),
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: TText(
                    controller.selectedDateOfBirth.value != null
                        ? "${controller.selectedDateOfBirth.value!.day.toString().padLeft(2, '0')}/${controller.selectedDateOfBirth.value!.month.toString().padLeft(2, '0')}/${controller.selectedDateOfBirth.value!.year}"
                        : 'DD/MM/YYYY',
                    style: TextStyle(
                      fontSize: 13,
                      color: controller.selectedDateOfBirth.value != null
                          ? Colors.black
                          : Colors.grey,
                    ),
                  ),
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildContactField(PersonalDetailsController controller) {
    return _buildTextField(
      'Contact Number*',
      controller.contactNumberController,
      Icons.phone_outlined,
      '10-digit number',
      'Enter valid 10-digit number',
      keyboardType: TextInputType.phone,
      formatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(10)
      ],
    );
  }

  Widget _buildTradeField(PersonalDetailsController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TText('Trade*',
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey)),
        const SizedBox(height: 6),
        Obx(() => Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: ColorConstant.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: DropdownButtonFormField<String>(
                value: controller.selectedTrade.value.isEmpty
                    ? null
                    : controller.selectedTrade.value,
                style: const TextStyle(fontSize: 11, color: Colors.black),
                decoration: const InputDecoration(
                  hintText: 'Select Trade',
                  hintStyle: TextStyle(fontSize: 12),
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.work_outline, size: 18),
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
                items: controller.tradeOptions
                    .map((trade) =>
                        DropdownMenuItem(value: trade, child: TText(trade)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    controller.selectedTrade.value = value;
                    controller.updateValidation();
                  }
                },
                validator: (value) =>
                    (value == null || value.isEmpty) ? 'Select trade' : null,
              ),
            )),
      ],
    );
  }

  Widget _buildSkillLevelSection(PersonalDetailsController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TText('Skill Level*',
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey)),
        const SizedBox(height: 6),
        Obx(() => Row(
              children: controller.skillLevelOptions
                  .map((level) => Expanded(
                        child: RadioListTile<String>(
                          title: TText(level,
                              style: const TextStyle(fontSize: 12)),
                          value: level,
                          groupValue: controller.selectedSkillLevel.value,
                          onChanged: (value) {
                            if (value != null) {
                              controller.selectedSkillLevel.value = value;
                              controller.updateValidation();
                            }
                          },
                          activeColor: ColorConstant.primary,
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        ),
                      ))
                  .toList(),
            )),
      ],
    );
  }

  Widget _buildIdProofSection(PersonalDetailsController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TText('ID Proof*',
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey)),
        const SizedBox(height: 6),
        Obx(() => Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: ColorConstant.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: DropdownButtonFormField<String>(
                value: controller.selectedIdType.value.isEmpty
                    ? null
                    : controller.selectedIdType.value,
                style: const TextStyle(fontSize: 13, color: Colors.black),
                decoration: const InputDecoration(
                  hintText: 'Select ID type',
                  hintStyle: TextStyle(fontSize: 12),
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.badge_outlined, size: 18),
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
                items: controller.idTypeOptions
                    .map((idType) =>
                        DropdownMenuItem(value: idType, child: TText(idType)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    controller.selectedIdType.value = value;
                    controller.updateValidation();
                  }
                },
                validator: (value) =>
                    (value == null || value.isEmpty) ? 'Select ID type' : null,
              ),
            )),
      ],
    );
  }

  Widget _buildIdDocumentSection(PersonalDetailsController controller) {
    return Row(
      children: [
        Obx(() => Container(
              width: 60,
              height: 50,
              decoration: BoxDecoration(
                color: ColorConstant.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                    color: ColorConstant.primary.withValues(alpha: 0.3)),
              ),
              child: controller.idDocument.value != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.file(controller.idDocument.value!,
                          fit: BoxFit.cover),
                    )
                  : Icon(Icons.image_outlined,
                      size: 25,
                      color: ColorConstant.primary.withValues(alpha: 0.5)),
            )),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TText('Upload or Capture Document Photo',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
              const SizedBox(height: 6),
              Row(
                children: [
                  _buildImageButton('Upload', Icons.upload_file,
                      () => controller.pickIdDocument(fromCamera: false)),
                  const SizedBox(width: 8),
                  _buildImageButton('Capture', Icons.camera_alt,
                      () => controller.pickIdDocument(fromCamera: true)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNote() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: ColorConstant.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: ColorConstant.primary.withValues(alpha: 0.3)),
      ),
      child: const TText(
        'Same as mentioned in the Aadhaar card Number above',
        style: TextStyle(
            fontSize: 10, color: Colors.grey, fontStyle: FontStyle.italic),
      ),
    );
  }

  Future<void> _selectDate(PersonalDetailsController controller) async {
    final picked = await showDatePicker(
      context: Get.context!,
      initialDate: DateTime.now().subtract(const Duration(days: 6570)),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      controller.selectedDateOfBirth.value = picked;
      controller.updateValidation();
    }
  }
}
