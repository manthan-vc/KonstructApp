// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:dropdown_search/dropdown_search.dart';
import 'package:get/get.dart';
import 'package:signature/signature.dart';

// Project imports:
import '../../../../constant/color_constant.dart';
import '../../../../widget/custom_text_t.dart';
import '../wir_model.dart';
import 'wir_form_controller.dart';

class WIRScreen extends StatelessWidget {
  final bool isEdit;
  final WirModel? wirData;
  WIRScreen({
    Key? key,
    this.isEdit = false,
    this.wirData,
  }) : super(key: key);

  final WIRController controller = Get.put(WIRController());

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.initializeController(isEdit: isEdit, wirData: wirData);
    });
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        title: TText(
          isEdit
              ? 'Edit Work Inspection Request (WIR)'
              : 'Work Inspection Request (WIR)',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              ColorConstant.primary,
              ColorConstant.primary.withOpacity(0.7),
              ColorConstant.white.withOpacity(0.9),
              ColorConstant.white,
            ],
            stops: const [0.0, 0.15, 0.3, 0.5],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildProjectSelectionSection(),
                      const SizedBox(height: 12),
                      _buildLogosSection(),
                      const SizedBox(height: 12),
                      _buildBasicDetailsSection(),
                      const SizedBox(height: 12),
                      _buildWorkCategorySection(),
                      const SizedBox(height: 12),
                      _buildLocationDetailsSection(),
                      const SizedBox(height: 12),
                      _buildAttachmentsSection(),
                      const SizedBox(height: 12),
                      _buildContractorSection(),
                      const SizedBox(height: 12),
                      if (isEdit) ...[
                        _buildConsultantSection(),
                        const SizedBox(height: 12),
                        _buildInspectorSection(),
                        const SizedBox(height: 12),
                      ],
                      _buildExtraDataSection(),
                      const SizedBox(height: 12),
                      _buildDisclaimer(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  // PROJECT SELECTION SECTION
  Widget _buildProjectSelectionSection() {
    return Obx(
      () => _buildCard(
        'Project & User Selection',
        controller.isProjectSelectionExpanded.value,
        () => controller.isProjectSelectionExpanded.value =
            !controller.isProjectSelectionExpanded.value,
        Column(
          children: [
            Obx(
              () => controller.isLoadingProjects.value
                  ? const Center(child: CircularProgressIndicator())
                  : DropdownButtonFormField<int>(
                      value: controller.selectedProject.value?.id,
                      decoration: const InputDecoration(
                        labelText: 'Select Project',
                        border: OutlineInputBorder(),
                      ),
                      hint: const TText('Select Project'),
                      isExpanded: true,
                      items: controller.projects
                          .map(
                            (project) => DropdownMenuItem<int>(
                              value: project.id,
                              child: TText(
                                project.name,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          final project = controller.projects
                              .firstWhere((p) => p.id == val);
                          controller.onProjectSelected(project);
                        }
                      },
                    ),
            ),
            const SizedBox(height: 12),
// User Dropdown with Search
            Obx(
              () => controller.isLoadingUsers.value
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const TText(
                          'Select User (Forward To)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownSearch<dynamic>(
                          items: (filter, infiniteScrollProps) =>
                              controller.users,
                          selectedItem: controller.selectedUser.value,
                          itemAsString: (user) =>
                              "${user.displayName ?? user.username} (${user.username})",
                          onChanged: (user) {
                            controller.selectedUser.value = user;
                          },
                          popupProps: PopupProps.menu(
                            showSearchBox: true,
                            searchFieldProps: TextFieldProps(
                              decoration: InputDecoration(
                                hintText: 'Search user...',
                                hintStyle: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.black54,
                                ),
                                prefixIcon: const Icon(Icons.search, size: 20),
                                filled: true,
                                fillColor: Colors.grey[100],
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide:
                                      BorderSide(color: Colors.grey[300]!),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide:
                                      const BorderSide(color: Colors.blue),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                              ),
                              style: const TextStyle(fontSize: 13),
                            ),
                            itemBuilder:
                                (context, item, isDisabled, isSelected) {
                              return ListTile(
                                title: TText(
                                  item.displayName ?? item.username,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                subtitle: TText(
                                  item.username,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                                selected: isSelected,
                              );
                            },
                            emptyBuilder: (context, searchEntry) =>
                                const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: TText(
                                  'No user found',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          decoratorProps: DropDownDecoratorProps(
                            decoration: InputDecoration(
                              hintStyle: const TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                              filled: true,
                              fillColor: Colors.grey[100],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide:
                                    const BorderSide(color: Colors.blue),
                              ),
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: const BorderSide(color: Colors.red),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              errorStyle: const TextStyle(fontSize: 10),
                            ),
                          ),
                          compareFn: (item1, item2) => item1.id == item2.id,
                          dropdownBuilder: (context, selectedItem) {
                            if (selectedItem == null) {
                              return const TText(
                                'Select User',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.black54,
                                ),
                              );
                            }
                            return TText(
                              "${selectedItem.displayName ?? selectedItem.username} (${selectedItem.username})",
                              style: const TextStyle(fontSize: 13),
                              overflow: TextOverflow.ellipsis,
                            );
                          },
                          validator: (v) =>
                              v == null ? 'Please select user' : null,
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 12),
            _buildTextField(
              'Forward Comment',
              controller.forwardCommentController,
              hintText: 'Add a comment for the user you are forwarding to',
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  // BASIC DETAILS SECTION
  Widget _buildBasicDetailsSection() {
    return Obx(
      () => _buildCard(
        'Basic Details',
        controller.isBasicDetailsExpanded.value,
        () => controller.isBasicDetailsExpanded.value =
            !controller.isBasicDetailsExpanded.value,
        Column(
          children: [
            _buildTextField(
              'Project Name',
              controller.projectNameController,
              readOnly: true,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              'Inspection Request No.',
              controller.inspectionRequestNoController,
              hintText: 'Enter inspection request number',
            ),
            const SizedBox(height: 12),
            Obx(() => InkWell(
                  onTap: () => controller.pickDateRx(
                      Get.context!, controller.dateOfSubmission),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date of Submission (Auto-set to Today)',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    child: TText(
                      controller.dateOfSubmission.value.isEmpty
                          ? 'Select Date'
                          : controller.dateOfSubmission.value,
                      style: TextStyle(
                        color: controller.dateOfSubmission.value.isEmpty
                            ? Colors.grey
                            : Colors.black,
                      ),
                    ),
                  ),
                )),
            const SizedBox(height: 12),
            Obx(() => InkWell(
                  onTap: () => controller.pickDateRx(
                      Get.context!, controller.dateOfInspection),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date of Inspection',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    child: TText(
                      controller.dateOfInspection.value.isEmpty
                          ? 'Select Date'
                          : controller.dateOfInspection.value,
                      style: TextStyle(
                        color: controller.dateOfInspection.value.isEmpty
                            ? Colors.grey
                            : Colors.black,
                      ),
                    ),
                  ),
                )),
            const SizedBox(height: 12),
            Obx(() => InkWell(
                  onTap: () => controller.pickTimeRx(
                      Get.context!, controller.timeOfInspection),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Time of Inspection',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.access_time),
                    ),
                    child: TText(
                      controller.timeOfInspection.value.isEmpty
                          ? 'Select Time'
                          : controller.timeOfInspection.value,
                      style: TextStyle(
                        color: controller.timeOfInspection.value.isEmpty
                            ? Colors.grey
                            : Colors.black,
                      ),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  // LOGOS SECTION
  Widget _buildLogosSection() {
    return Obx(
      () => _buildCard(
        'Logos',
        controller.isLogosExpanded.value,
        () => controller.isLogosExpanded.value =
            !controller.isLogosExpanded.value,
        Column(
          children: [
            _buildLogoPickerBox('Client Logo', controller.clientLogo, 'client'),
            const SizedBox(height: 12),
            _buildLogoPickerBox('PMC Logo', controller.pmcLogo, 'pmc'),
            const SizedBox(height: 12),
            _buildLogoPickerBox(
                'Contractor Logo', controller.contractorLogo, 'contractor'),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoPickerBox(String title, Rx<dynamic> logoRx, String type) {
    return Obx(
      () => InkWell(
        onTap: () => controller.pickLogo(type),
        child: Container(
          height: 120,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
            color: logoRx.value != null ? Colors.green[50] : Colors.white,
          ),
          child: logoRx.value != null
              ? Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(logoRx.value!.path),
                        fit: BoxFit.contain,
                        width: double.infinity,
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(Icons.check,
                            size: 16, color: Colors.white),
                      ),
                    ),
                  ],
                )
              : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.image, size: 40, color: ColorConstant.primary),
                      const SizedBox(height: 8),
                      TText(
                        'Click to select $title',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  // WORK CATEGORY SECTION
  Widget _buildWorkCategorySection() {
    return Obx(
      () => _buildCard(
        'Work Category',
        controller.isWorkCategoryExpanded.value,
        () => controller.isWorkCategoryExpanded.value =
            !controller.isWorkCategoryExpanded.value,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TText(
              'The following work is completed as per the received contract documents and is to the approved method statement',
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            _buildTextField(
              'Description of Work',
              controller.descriptionOfWorkController,
              hintText: 'Describe the work performed',
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            const TText(
              'Select Work Types:',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Obx(
              () => Column(
                children: controller.workCategories.map((category) {
                  final isSelected =
                      controller.workCategorySelected.contains(category);
                  return InkWell(
                    onTap: () => controller.toggleWorkCategory(category),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? ColorConstant.primary
                                  : Colors.transparent,
                              border: Border.all(
                                color: isSelected
                                    ? ColorConstant.primary
                                    : Colors.grey[400]!,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: isSelected
                                ? const Icon(Icons.check,
                                    size: 14, color: Colors.white)
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TText(
                              category,
                              style: TextStyle(
                                  fontSize: 14, color: Colors.grey[800]),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // LOCATION DETAILS SECTION
  Widget _buildLocationDetailsSection() {
    return Obx(
      () => _buildCard(
        'Location Details',
        controller.isDescriptionLocationExpanded.value,
        () => controller.isDescriptionLocationExpanded.value =
            !controller.isDescriptionLocationExpanded.value,
        Column(
          children: [
            // Updated location field with suffix icon
            _buildTextField(
              'Location Gridlines',
              controller.locationGridlinesController,
              hintText: 'Tap icon to select location from map or type manually',
              suffixIcon: IconButton(
                icon: Icon(
                  Icons.my_location,
                  color: ColorConstant.primary,
                ),
                onPressed: () => controller.openLocationPicker(),
              ),
            ),
            const SizedBox(height: 12),
            _buildTextField(
              'Zone',
              controller.zoneController,
              hintText: 'e.g., Zone C, Area 3',
            ),
            const SizedBox(height: 12),
            _buildTextField(
              'Approved WMS Ref. No.',
              controller.wmsRefController,
              hintText: 'e.g., WMS-2023-01-001',
            ),
            const SizedBox(height: 12),
            _buildTextField(
              'Element',
              controller.elementController,
              hintText: 'e.g., Slab, Column, Beam',
            ),
          ],
        ),
      ),
    );
  }

  // ATTACHMENTS SECTION
  Widget _buildAttachmentsSection() {
    return Obx(
      () => _buildCard(
        'Attachments (Checklist Files)',
        controller.isAttachmentsExpanded.value,
        () => controller.isAttachmentsExpanded.value =
            !controller.isAttachmentsExpanded.value,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TText(
              'Supported formats: PDF, Word (doc/docx), Excel (xls/xlsx), Images (jpg/jpeg/png)',
              style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 12),
            Obx(
              () => Column(
                children: List.generate(controller.attachments.length, (index) {
                  final attachment = controller.attachments[index];
                  final isUploaded = attachment['uploaded'] ?? false;
                  final file = attachment['file'];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                        color: isUploaded ? Colors.green[50] : Colors.white,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TText(
                                      attachment['title'],
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.grey[800],
                                      ),
                                    ),
                                    if (isUploaded && file != null) ...[
                                      const SizedBox(height: 4),
                                      TText(
                                        'File: ${file.path.split('/').last}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (isUploaded)
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red, size: 20),
                                  onPressed: () =>
                                      controller.removeAttachment(index),
                                )
                              else
                                IconButton(
                                  icon: Icon(
                                    Icons.attach_file,
                                    color: ColorConstant.primary,
                                    size: 24,
                                  ),
                                  onPressed: () =>
                                      controller.uploadAttachment(index),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
            Obx(() {
              final otherUploaded =
                  controller.attachments[4]['uploaded'] ?? false;
              if (otherUploaded) {
                return Column(
                  children: [
                    const SizedBox(height: 12),
                    _buildTextField(
                      'Other Document Description',
                      controller.attOtherTextController,
                      hintText: 'Describe the other document',
                      maxLines: 2,
                    ),
                  ],
                );
              }
              return const SizedBox.shrink();
            }),
          ],
        ),
      ),
    );
  }

  // CONTRACTOR SECTION
  Widget _buildContractorSection() {
    return Obx(
      () => _buildCard(
        'Contractor',
        controller.isContractorExpanded.value,
        () => controller.isContractorExpanded.value =
            !controller.isContractorExpanded.value,
        Column(
          children: [
            _buildTextField(
              "Contractor's Representative Name",
              controller.contractorNameController,
              hintText: 'Enter name',
            ),
            const SizedBox(height: 12),
            Obx(
              () => Container(
                height: 250,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
                child: controller.contractorSignatureSaved.value &&
                        controller.contractorSignatureBytes.value != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          controller.contractorSignatureBytes.value!,
                          fit: BoxFit.contain,
                        ),
                      )
                    : Signature(
                        controller: controller.contractorSignatureController,
                        backgroundColor: Colors.white,
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => controller.clearSignature('contractor'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      side: BorderSide(color: ColorConstant.primary),
                    ),
                    child: const TText('Clear'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(
                    () => ElevatedButton(
                      onPressed: controller.contractorSignatureSaved.value
                          ? null
                          : () => controller.saveSignature('contractor'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            controller.contractorSignatureSaved.value
                                ? Colors.green
                                : ColorConstant.primary,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: TText(
                        controller.contractorSignatureSaved.value
                            ? 'Saved'
                            : 'Save',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Date (Auto-set on save)',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
              child: TText(
                controller.contractorDateController.text.isEmpty
                    ? 'Will be set automatically'
                    : controller.contractorDateController.text,
                style: TextStyle(
                  color: controller.contractorDateController.text.isEmpty
                      ? Colors.grey
                      : Colors.black,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // CONSULTANT SECTION
  Widget _buildConsultantSection() {
    return Obx(
      () => _buildCard(
        "Consultant's Comments",
        controller.isConsultantExpanded.value,
        () => controller.isConsultantExpanded.value =
            !controller.isConsultantExpanded.value,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTextField(
              "Consultant's Comments",
              controller.consultantCommentsController,
              hintText: 'Enter comments here...',
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            const TText(
              'Required Action(s) / Decision',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            TText(
              'A - Proceed With Works\nB - Proceed With Works As Noted Above\nC - Revise and Re-Submit\nD - Rejected',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 12),
            Obx(
              () => Column(
                children: controller.actions.map((action) {
                  final isSelected = controller.selectedAction.value == action;
                  return InkWell(
                    onTap: () => controller.selectedAction.value = action,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? ColorConstant.primary
                                    : Colors.grey[400]!,
                                width: 2,
                              ),
                            ),
                            child: isSelected
                                ? Center(
                                    child: Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: ColorConstant.primary,
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TText(
                              action,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[800],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // INSPECTOR SECTION
  Widget _buildInspectorSection() {
    return Obx(
      () => _buildCard(
        'PMC Details',
        controller.isInspectorExpanded.value,
        () => controller.isInspectorExpanded.value =
            !controller.isInspectorExpanded.value,
        Column(
          children: [
            _buildTextField(
              'PMC Name',
              controller.inspectorNameController,
              hintText: 'Enter PMC name',
            ),
            const SizedBox(height: 12),
            Obx(
              () => Container(
                height: 250,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
                child: controller.inspectorSignatureSaved.value &&
                        controller.inspectorSignatureBytes.value != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          controller.inspectorSignatureBytes.value!,
                          fit: BoxFit.contain,
                        ),
                      )
                    : Signature(
                        controller: controller.inspectorSignatureController,
                        backgroundColor: Colors.white,
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => controller.clearSignature('inspector'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      side: BorderSide(color: ColorConstant.primary),
                    ),
                    child: const TText('Clear'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(
                    () => ElevatedButton(
                      onPressed: controller.inspectorSignatureSaved.value
                          ? null
                          : () => controller.saveSignature('inspector'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            controller.inspectorSignatureSaved.value
                                ? Colors.green
                                : ColorConstant.primary,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: TText(
                        controller.inspectorSignatureSaved.value
                            ? 'Saved'
                            : 'Save',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Date (Auto-set on save)',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
              child: TText(
                controller.inspectorDateController.text.isEmpty
                    ? 'Will be set automatically'
                    : controller.inspectorDateController.text,
                style: TextStyle(
                  color: controller.inspectorDateController.text.isEmpty
                      ? Colors.grey
                      : Colors.black,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // EXTRA DATA SECTION
  // EXTRA DATA SECTION
  Widget _buildExtraDataSection() {
    return Obx(
      // Wrap with Obx
      () => _buildCard(
        'Additional Information',
        controller.isExtraDataExpanded.value, // Use the reactive variable
        () => controller.isExtraDataExpanded.value =
            !controller.isExtraDataExpanded.value, // Toggle function
        Column(
          children: [
            _buildTextField(
              'WIR Title',
              controller.wirTitleController,
              hintText: 'Default: WORK INSPECTION REQUEST (WIR)',
            ),
            const SizedBox(height: 12),
            _buildTextField(
              'Request Note',
              controller.requestNoteController,
              hintText: 'Add any additional notes',
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              'Contractor Required Actions',
              controller.contractorRequiredActionsController,
              hintText: 'Specify actions required from contractor',
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  // DISCLAIMER
  Widget _buildDisclaimer() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TText(
            'Disclaimer',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.red[900],
            ),
          ),
          const SizedBox(height: 8),
          TText(
            'The main contractor Request WIR form is for inter-project management purposes only. All signatures are valid; the documents are saved in servers and cloud for reference purpose.',
            style: TextStyle(
              fontSize: 12,
              color: Colors.red[800],
            ),
          ),
        ],
      ),
    );
  }

  // BOTTOM BAR
  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: SafeArea(
              child: Obx(
                () => ElevatedButton(
                  onPressed: controller.isSubmitting.value
                      ? null
                      : (controller.isEditMode.value
                          ? controller.updateWIR
                          : controller.submitForm),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: ColorConstant.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: controller.isSubmitting.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : TText(
                          controller.isEditMode.value
                              ? 'Update WIR'
                              : 'Submit WIR',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // CARD WIDGET
  Widget _buildCard(
    String title,
    bool isExpanded,
    VoidCallback onTap,
    Widget child,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TText(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: ColorConstant.primary,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: child,
            ),
        ],
      ),
    );
  }

  // TEXT FIELD WIDGET
  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    String? hintText,
    int maxLines = 1,
    bool readOnly = false,
    Widget? suffixIcon, // Add this parameter
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      readOnly: readOnly,
      decoration: InputDecoration(
        labelText: label.isNotEmpty ? label : null,
        hintText: hintText,
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: readOnly ? Colors.grey[100] : Colors.white,
        suffixIcon: suffixIcon, // Add this line
      ),
    );
  }
}
