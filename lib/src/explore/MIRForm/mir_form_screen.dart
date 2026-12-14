// Dart imports:
import 'dart:io';
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:dropdown_search/dropdown_search.dart';
import 'package:get/get.dart';
import 'package:signature/signature.dart';

// Project imports:
import 'package:konstruct/sessions/local_preference.dart';
import '../../../constant/color_constant.dart';
import '../../../widget/custom_text_t.dart';
import 'mir_form_controller.dart';
import 'users_model.dart';

class MaterialInspectionReportScreen extends StatelessWidget {
  final bool isEdit;
  final dynamic mirData;
  const MaterialInspectionReportScreen({
    super.key,
    this.isEdit = false,
    this.mirData,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MaterialInspectionReportController());
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Auto-select first project if not in edit mode and projects are available
      if (!isEdit && controller.selectedProject.value == null) {
        controller.onProjectSelected();
      }

      controller.initializeController(isEdit: isEdit, mirData: mirData);
    });
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        title: TText(
          isEdit
              ? 'Edit Material Inspection Report'
              : 'Material Inspection Report Form',
          style: TextStyle(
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
              ColorConstant.primary.withValues(alpha: 0.7),
              ColorConstant.white.withValues(alpha: 0.9),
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
                      if (!isEdit)
                        Container(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const TText('In House'),
                              Obx(() => Switch(
                                    value: controller.isInHouse.value,
                                    onChanged: controller.toggleInHouse,
                                  )),
                              const TText('Contractor'),
                            ],
                          ),
                        ),
                      _buildSelectionSection(controller),
                      const SizedBox(height: 12),
                      _buildHeaderSection(controller),
                      const SizedBox(height: 12),
                      _buildMaterialDetailsSection(controller),
                      const SizedBox(height: 12),
                      _buildInspectionSection(controller),
                      const SizedBox(height: 12),
                      _buildQuantitiesSection(controller),
                      const SizedBox(height: 12),
                      //_buildSignatureSection(controller),
                      //const SizedBox(height: 20),
                      _buildAdditionalInfoSection(controller),
                      const SizedBox(height: 12),
                      _buildBottomButton(controller),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // PROJECT / USER SELECTION WITH LOGO & FORWARD
  Widget _buildSelectionSection(MaterialInspectionReportController c) {
    return Obx(
      () => _buildCard(
        'Project & User Selection',
        c.selectionExpanded.value,
        () => c.toggleSection('selection'),
        Column(
          children: [
            // Logo Picker
            Obx(
              () => InkWell(
                onTap: c.pickLogo,
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: c.logoImage.value != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(c.logoImage.value!.path),
                            fit: BoxFit.cover,
                          ),
                        )
                      : Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.image, size: 40, color: Colors.blue),
                              SizedBox(height: 8),
                              TText('Click to select Logo'),
                            ],
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Project Dropdown
            // Obx(() => c.isLoadingProjects.value
            //       ? const Center(child: CircularProgressIndicator())
            //       : DropdownButtonFormField<int>(
            //     initialValue: c.selectedProject.value?.projectId,
            //     decoration: const InputDecoration(
            //       labelText: 'Select Project',
            //       border: OutlineInputBorder(),
            //     ),
            //     hint: const TText('Select Project'),
            //     isExpanded: true,
            //     items: c.projects
            //         .map(
            //           (project) => DropdownMenuItem<int>(
            //         value: project.projectId,
            //         child: TText(
            //           project.projectName ?? "N/A",
            //           overflow: TextOverflow.ellipsis,
            //           maxLines: 1,
            //         ),
            //       ),
            //     )
            //         .toList(),
            //     onChanged: (val) {
            //       final project =
            //       c.projects.firstWhere((p) => p.projectId == val);
            //       c.onProjectSelected(project);
            //     },
            //   ),
            // ),
            // const SizedBox(height: 12),
            // User Dropdown
            // User Dropdown with Search
            Obx(
              () => c.isLoadingUsers.value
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
                        DropdownSearch<UserModel>(
                          items: (filter, infiniteScrollProps) =>
                              c.filteredUsers,
                          selectedItem: c.selectedUser.value,
                          itemAsString: (UserModel user) =>
                              "${user.displayName} (${user.username})",
                          onChanged: (UserModel? user) {
                            c.selectedUser.value = user;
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
                            // ✅ itemBuilder moved inside popupProps
                            itemBuilder:
                                (context, item, isDisabled, isSelected) {
                              return ListTile(
                                title: TText(
                                  item.displayName ?? "N/A",
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                subtitle: TText(
                                  item.username ?? "N/A",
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
                              "${selectedItem.displayName} (${selectedItem.username})",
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
            // const SizedBox(height: 12),
            // // Forward Comment
            // _buildTextField(
            //   'Forward Comment',
            //   c.forwardCommentController,
            //   maxLines: 3,
            // ),
            // const SizedBox(height: 12),
            // // Attachment fields
            // _buildTextField(
            //   'Attachment Name',
            //   c.attachmentsNameController,
            // ),
            // const SizedBox(height: 12),
            // _buildTextField(
            //   'Attachment Description',
            //   c.attachmentsDescriptionController,
            //   maxLines: 3,
            // ),
            // const SizedBox(height: 12),
            // // Attachment Picker
            // Obx(
            //       () => InkWell(
            //     onTap: c.pickAttachment,
            //     child: Container(
            //       height: 100,
            //       decoration: BoxDecoration(
            //         border: Border.all(color: Colors.grey.shade300),
            //         borderRadius: BorderRadius.circular(8),
            //       ),
            //       child: c.attachmentFile.value != null
            //           ? ClipRRect(
            //         borderRadius: BorderRadius.circular(8),
            //         child: Image.file(
            //           File(c.attachmentFile.value!.path),
            //           fit: BoxFit.cover,
            //         ),
            //       )
            //           : Center(
            //         child: Column(
            //           mainAxisAlignment: MainAxisAlignment.center,
            //           children: const [
            //             Icon(Icons.attach_file,
            //                 size: 32, color: Colors.blue),
            //             SizedBox(height: 8),
            //             TText('Click to attach file'),
            //           ],
            //         ),
            //       ),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  // HEADER SECTION
  Widget _buildHeaderSection(MaterialInspectionReportController c) {
    return Obx(
      () => _buildCard(
        'Header Section',
        c.headerExpanded.value,
        () => c.toggleSection('header'),
        Column(
          children: [
            // _buildTextField('MIR No', c.mirNoController, isRequired: true),
            _buildTextField('Company Name', c.companyNameController),
            const SizedBox(height: 12),
            InkWell(
              onTap: c.selectDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Date',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                child: TText(
                  c.selectedDate.value != null
                      ? '${c.selectedDate.value!.day}/${c.selectedDate.value!.month}/${c.selectedDate.value!.year}'
                      : 'Select Date',
                ),
              ),
            ),
            const SizedBox(height: 12),
            _buildTextField(
              'Location',
              c.locationController,
              suffixIcon: IconButton(
                icon: Icon(
                  Icons.my_location,
                  color: ColorConstant.primary,
                ),
                onPressed: () => c.openLocationPicker(),
              ),
            ),
            const SizedBox(height: 12),
            _buildTextField('Manufacturer Name', c.manufacturerNameController),
            const SizedBox(height: 12),
            // _buildTextField('Certificate No', c.certificateNoController),
            // const SizedBox(height: 12),
            // InkWell(
            //   onTap: c.selectCertificateDate,
            //   child: InputDecorator(
            //     decoration: const InputDecoration(
            //       labelText: 'Certificate Date',
            //       border: OutlineInputBorder(),
            //       suffixIcon: Icon(Icons.calendar_today),
            //     ),
            //     child: TText(
            //       c.certificateDate.value != null
            //           ? '${c.certificateDate.value!.day}/${c.certificateDate.value!.month}/${c.certificateDate.value!.year}'
            //           : 'Select Certificate Date',
            //     ),
            //   ),
            // ),
            // const SizedBox(height: 12),
            // _buildTextField('IMS Title', c.imsTitleController),
            // const SizedBox(height: 12),
            // _buildTextField('Report Title', c.reportTitleController),
            // const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  // MATERIAL DETAILS
  Widget _buildMaterialDetailsSection(MaterialInspectionReportController c) {
    return Obx(
      () => _buildCard(
        'Material Details Section',
        c.materialDetailsExpanded.value,
        () => c.toggleSection('material'),
        Column(
          children: [
            _buildTextField('Material ID', c.materialIdController),
            const SizedBox(height: 12),
            _buildTextField('Material Name', c.materialNameController),
            const SizedBox(height: 12),
            _buildTextField(
              'Material Specification',
              c.materialSpecController,
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              'Description of material',
              c.materialDescController,
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            // _buildTextField(
            //   'Material Unique ID/Serial/Type',
            //   c.materialUniqueIdController,
            // ),
            // const SizedBox(height: 12),
            _buildTextField(
              'Material Images Caption',
              c.materialImagesCaptionController,
            ),
            const SizedBox(height: 12),

            // ✅ NEW: Material Images Section
            const TText(
              'Material Images',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 8),
            if (!isEdit)
              OutlinedButton.icon(
                onPressed: c.showMaterialImageSourceDialog,
                icon: const Icon(Icons.add_photo_alternate),
                label: const TText('Add Material Image'),
                style: OutlinedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                ),
              ),
            const SizedBox(height: 12),
            // Display Selected Images
            Obx(
              () => c.materialImages.isEmpty
                  ? Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: TText(
                          'No images selected',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                  : GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 1,
                      ),
                      itemCount: c.materialImages.length,
                      itemBuilder: (context, index) {
                        final file = c.materialImages[index];
                        return Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                file,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () => c.removeMaterialImage(index),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // INSPECTION SECTION
  Widget _buildInspectionSection(MaterialInspectionReportController c) {
    return Obx(
      () => _buildCard(
        'Inspection Section',
        c.inspectionExpanded.value,
        () => c.toggleSection('inspection'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // _buildTextField(
            //   'Supplier QC Report No',
            //   c.supplierQcReportNoController,
            // ),
            const SizedBox(height: 12),
            InkWell(
              onTap: c.selectSupplierQcDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Supplier QC Report Date',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                child: TText(
                  c.supplierQcDate.value != null
                      ? '${c.supplierQcDate.value!.day}/${c.supplierQcDate.value!.month}/${c.supplierQcDate.value!.year}'
                      : 'Select Date',
                ),
              ),
            ),
            const SizedBox(height: 12),
            _buildTextField(
              'Enter inspection details',
              c.detailsOfInspectionController,
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            // const TText('Doc Reference', style: TextStyle(fontSize: 14)),
            // const SizedBox(height: 8),
            // _buildClickToViewButton(),
            const SizedBox(height: 12),
            // _buildTextField(
            //   'As per Supplier Test Certificate',
            //   c.stcParameterNameController,
            //   maxLines: 3,
            // ),
            // Supplier Test Checkbox
            Obx(
              () => CheckboxListTile(
                title: const TText(
                  'Supplier Test Certificate Accepted',
                  style: TextStyle(fontSize: 14),
                ),
                value: c.supplierTestAccepted.value,
                onChanged: (value) {
                  c.supplierTestAccepted.value = value ?? false;
                },
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                activeColor: ColorConstant.primary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    'Min. Limit',
                    c.stcMinLimitController,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField(
                    'Max. Limit',
                    c.stcMaxLimitController,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // const TText('Doc Reference', style: TextStyle(fontSize: 14)),
            // const SizedBox(height: 8),
            // _buildClickToViewButton(),
            // const SizedBox(height: 12),
            // _buildTextField(
            //   'STC Parameter Name',
            //   c.stcParameterNameController,
            // ),
            const SizedBox(height: 12),
            // _buildTextField(
            //   'As per Actual Inspection',
            //   c.inspectionActualValueController,
            //   maxLines: 3,
            // ),
            Obx(
              () => CheckboxListTile(
                title: const TText(
                  'Actual Inspection Test Accepted',
                  style: TextStyle(fontSize: 14),
                ),
                value: c.actualInspectionAccepted.value,
                onChanged: (value) {
                  c.actualInspectionAccepted.value = value ?? false;
                },
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                activeColor: ColorConstant.primary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    'Min. Limit',
                    c.inspectionMinLimitController,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField(
                    'Max. Limit',
                    c.inspectionMaxLimitController,
                  ),
                ),
              ],
            ),
            // const SizedBox(height: 12),
            // _buildTextField(
            //   'Inspection Actual Value',
            //   c.inspectionActualValueController,
            // ),
            //const SizedBox(height: 12),
            // _buildTextField(
            //   'Process Compatibility Test',
            //   c.processCompatibilityTestController,
            //   maxLines: 2,
            // ),
            const SizedBox(height: 12),
            _buildTextField(
              'Other Required Tests',
              c.otherRequiredTestsController,
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            // _buildTextField(
            //   'Visual Test Result',
            //   c.visualTestResultController,
            // ),
            // const SizedBox(height: 12),
            // _buildTextField(
            //   'Criteria Test Result',
            //   c.criteriaTestResultController,
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildClickToViewButton() {
    return InkWell(
      onTap: () {
        Get.snackbar(
          'Info',
          'Open document viewer here',
          snackPosition: SnackPosition.BOTTOM,
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Center(
          child: TText(
            'Click to view',
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
        ),
      ),
    );
  }

  // QUANTITIES
  Widget _buildQuantitiesSection(MaterialInspectionReportController c) {
    return Obx(
      () => _buildCard(
        'Quantities & Results Section',
        c.quantitiesExpanded.value,
        () => c.toggleSection('quantities'),
        Column(
          children: [
            _buildTextField(
              'Total Qty.',
              c.totalQtyController,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              'Accepted Qty',
              c.acceptedQtyController,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              'Rejected Qty',
              c.rejectedQtyController,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              'Rejection Reason',
              c.rejectionReasonController,
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  // SIGNATURE SECTION
  Widget _buildSignatureSection(MaterialInspectionReportController c) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildSignatureBox(
              'QC Team',
              c.qcSignatureController,
              c.qcSignatureSaved,
              c.qcSignatureBytes,
              'qc',
              c,
              nameController: c.qcTeamNameController,
              dateRx: c.qcTeamSignDate,
            ),
            const SizedBox(height: 12),
            Obx(() {
              bool isHouse = c.isInHouse.value;
              return _buildSignatureBox(
                isHouse ? 'Contractor Team' : 'Store Team',
                c.storeSignatureController,
                c.storeSignatureSaved,
                c.storeSignatureBytes,
                'store',
                c,
                nameController: c.storeTeamNameController,
                dateRx: c.storeTeamSignDate,
              );
            }),
            const SizedBox(height: 12),
            _buildSignatureBox(
              'Project In-charge',
              c.projectSignatureController,
              c.projectSignatureSaved,
              c.projectSignatureBytes,
              'project',
              c,
              nameController: c.projectInchargeNameController,
              dateRx: c.projectInchargeSignDate,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignatureBox(
    String title,
    SignatureController sigController,
    RxBool isSaved,
    Rx<Uint8List?> bytes,
    String type,
    MaterialInspectionReportController c, {
    required TextEditingController nameController,
    required Rx<DateTime?> dateRx,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TText(title,
                style:
                    const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
            OutlinedButton.icon(
              onPressed: () => c.showSignatureSourceDialog(type, title),
              icon: const Icon(Icons.upload, size: 16),
              label: const TText('Upload/Draw', style: TextStyle(fontSize: 12)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                minimumSize: const Size(0, 0),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildTextField('$title Name', nameController),
        const SizedBox(height: 8),
        Obx(
          () => InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Sign Date (Auto-set on save)',
              border: OutlineInputBorder(),
              suffixIcon: Icon(Icons.calendar_today),
            ),
            child: TText(
              dateRx.value != null
                  ? '${dateRx.value!.day}/${dateRx.value!.month}/${dateRx.value!.year}'
                  : 'Will be set automatically',
              style: TextStyle(
                color: dateRx.value != null ? Colors.black : Colors.grey,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Obx(
          () => Container(
            height: 100,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
            ),
            child: isSaved.value && bytes.value != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(bytes.value!, fit: BoxFit.contain),
                  )
                : Signature(
                    controller: sigController,
                    backgroundColor: Colors.white,
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => c.clearSignature(type),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                child: const TText('Clear'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Obx(
                () => ElevatedButton(
                  onPressed: isSaved.value ? null : () => c.saveSignature(type),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isSaved.value ? Colors.green : ColorConstant.primary,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: TText(
                    isSaved.value ? 'Saved' : 'Save',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ADDITIONAL INFORMATION SECTION
  Widget _buildAdditionalInfoSection(MaterialInspectionReportController c) {
    return Obx(
      () => _buildCard(
        'Additional Information',
        c.additionalInfoExpanded.value,
        () => c.toggleSection('additionalInfo'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // _buildTextField(
            //   'Display Name',
            //   c.additionalDisplayNameController,
            // ),
            // const SizedBox(height: 12),
            // _buildTextField(
            //   'Description',
            //   c.additionalDescriptionController,
            //   maxLines: 3,
            // ),
            // const SizedBox(height: 12),

            // Attachments Section
            const TText(
              'Attachments',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 8),

            // Add Attachment Button (Camera/Gallery/Files)
            OutlinedButton.icon(
              onPressed: c.showAdditionalAttachmentSourceDialog,
              icon: const Icon(Icons.add),
              label: const TText('Add Attachment'),
              style: OutlinedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              ),
            ),
            const SizedBox(height: 12),

            // Display Selected Files
            Obx(
              () => c.additionalAttachments.isEmpty
                  ? Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: TText(
                          'No files selected',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: c.additionalAttachments.length,
                      itemBuilder: (context, index) {
                        final file = c.additionalAttachments[index];
                        final fileName = file.path.split('/').last;
                        final fileSize = file.lengthSync();
                        final fileSizeKB = (fileSize / 1024).toStringAsFixed(2);

                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: Icon(
                              _getFileIcon(fileName),
                              color: ColorConstant.primary,
                            ),
                            title: TText(
                              fileName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: TText('$fileSizeKB KB'),
                            trailing: IconButton(
                              icon: const Icon(Icons.close, color: Colors.red),
                              onPressed: () =>
                                  c.removeAdditionalAttachment(index),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

// Helper method to get file icon based on extension
  IconData _getFileIcon(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image;
      default:
        return Icons.insert_drive_file;
    }
  }

  Widget _buildBottomButton(MaterialInspectionReportController c) {
    return Obx(
      () => SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: c.isSubmitting.value
              ? null
              : (c.isEditMode.value ? c.updateMIR : c.saveReport),
          style: ElevatedButton.styleFrom(
            backgroundColor: ColorConstant.primary,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: c.isSubmitting.value
              ? const CircularProgressIndicator(color: Colors.white)
              : TText(
                  c.isEditMode.value ? 'Update Report' : 'Save Report',
                  style: TextStyle(color: Colors.white),
                ),
        ),
      ),
    );
  }

  // CARD
  Widget _buildCard(
    String title,
    bool isExpanded,
    VoidCallback onTap,
    Widget child,
  ) {
    return Card(
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TText(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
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

  // TEXT FIELD
  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    String? hintText,
    int maxLines = 1,
    bool onlyNumber = false,
    Widget? suffixIcon,
    bool isRequired = false, // Add required parameter
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: TextInputType.text, //onlyNumber ? TextInputType.number :
      inputFormatters:
          onlyNumber ? [FilteringTextInputFormatter.digitsOnly] : null,
      decoration: InputDecoration(
        // Use label with star if required, otherwise use labelText
        labelText: !isRequired && label.isNotEmpty ? label : null,
        label: isRequired && label.isNotEmpty
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TText(label),
                  const TText(
                    ' *',
                    style: TextStyle(color: Colors.red, fontSize: 16),
                  ),
                ],
              )
            : null,
        hintText: hintText,
        border: const OutlineInputBorder(),
        suffixIcon: suffixIcon,
      ),
      validator: isRequired
          ? (value) {
              if (value == null || value.trim().isEmpty) {
                return '$label is required';
              }
              return null;
            }
          : null,
    );
  }
}
