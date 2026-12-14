// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../sessions/local_preference.dart';
import '../../../widget/custom_text_t.dart';
import '../../../widget/pdfView/pdf_viewer_screen.dart';
import '../MIRForm/mir_form_screen.dart';
import '../MIRForm/users_model.dart';
import 'mir_model.dart';
import 'my_mirs_controller.dart';

class MirDetailScreen extends StatelessWidget {
  final int mirId;
  const MirDetailScreen({super.key, required this.mirId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MyMirsController>();
    final padding = MediaQuery.of(context).size.width * 0.04;
    controller.fetchMirDetail(mirId);

    return Scaffold(
      backgroundColor: ColorConstant.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        title: const TText('MIR Details',
            style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600)),
        actions: [
          Obx(() => IconButton(
                onPressed: controller.isGeneratingPdf.value
                    ? null
                    : () async {
                        final pdfPath = await controller.generatePdf();
                        if (pdfPath != null) {
                          Get.to(
                            () => PdfViewerScreen(
                              filePath: pdfPath,
                              fileName:
                                  'MIR_${controller.mirDetail.value?.mirNumber ?? 'Report'}.pdf',
                            ),
                          );
                        }
                      },
                icon: controller.isGeneratingPdf.value
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                              ColorConstant.white),
                        ),
                      )
                    : Icon(Icons.remove_red_eye),
                color: ColorConstant.white,
                tooltip: 'Generate PDF',
              )),
          IconButton(
            onPressed: () async {
              if (controller.mirDetail.value != null) {
                final result =
                    await Get.to(() => MaterialInspectionReportScreen(
                          isEdit: true,
                          mirData: controller.mirDetail.value,
                        ));

                // Refresh data if update was successful
                if (result == true) {
                  controller.fetchMirDetail(mirId);
                }
              }
            },
            icon: Icon(Icons.edit),
            color: ColorConstant.white,
            tooltip: 'Edit MIR',
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoadingDetail.value)
            return const Center(child: CircularProgressIndicator());
          if (controller.detailErrorMessage.value.isNotEmpty) {
            final isNoInternet = controller.detailErrorMessage.value
                .toLowerCase()
                .contains('internet');
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isNoInternet
                            ? Icons.wifi_off_rounded
                            : Icons.error_outline_rounded,
                        size: 48,
                        color: Colors.red.shade400,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TText(
                      isNoInternet
                          ? "No Internet Connection"
                          : "Unable to load MIR Details",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E293B),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    TText(
                      controller.detailErrorMessage.value,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => controller.refreshMirDetail(mirId),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorConstant.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const TText(
                        'Retry',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          if (controller.mirDetail.value == null)
            return const Center(child: TText('No MIR details available'));

          final mir = controller.mirDetail.value!;
          return FutureBuilder<int?>(
              future: LocalPreference.getUserID(),
              builder: (context, snapshot) {
                final userId = snapshot.data;
                final showActions =
                    userId != null && userId == mir.currentAssignee;
                return SingleChildScrollView(
                  child: Column(children: [
                    // Action Buttons - Add this after the header container
                    if (showActions)
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: padding, vertical: 12),
                        color: ColorConstant.primary,
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildActionButton(
                                label: 'Accept',
                                icon: Icons.check_circle_outline,
                                color: Colors.green,
                                onPressed: () => controller.acceptMir(mirId),
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: _buildActionButton(
                                label: 'Reject',
                                icon: Icons.cancel_outlined,
                                color: Colors.red,
                                onPressed: () => _showRejectDialog(
                                    context, controller, mirId),
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: _buildActionButton(
                                label: 'Forward',
                                icon: Icons.forward_outlined,
                                color: Colors.blue,
                                onPressed: () => showForwardDialog(context,
                                    controller, mirId, mir.projectId ?? 1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(padding),
                      decoration: BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                            ColorConstant.primary,
                            ColorConstant.white
                          ])),
                      child: Column(children: [
                        Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                              color: ColorConstant.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.grey.withValues(alpha: 0.1),
                                    spreadRadius: 1,
                                    blurRadius: 4,
                                    offset: const Offset(0, 2))
                              ]),
                          child: Column(children: [
                            Row(children: [
                              if (mir.logo != null && mir.logo!.isNotEmpty)
                                Container(
                                  height: 50,
                                  width: 50,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.grey.withValues(alpha: 0.2),
                                        spreadRadius: 1,
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: ClipOval(
                                    child: Padding(
                                      padding: EdgeInsets.all(8),
                                      child: Image.network(
                                        mir.logo!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Icon(
                                          Icons.inventory_2_outlined,
                                          color: ColorConstant.primary,
                                          size: 24,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              else
                                Container(
                                  height: 50,
                                  width: 50,
                                  decoration: BoxDecoration(
                                    color: ColorConstant.primary
                                        .withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.inventory_2_outlined,
                                    color: ColorConstant.primary,
                                    size: 24,
                                  ),
                                ),
                              SizedBox(width: 12),
                              TText(
                                mir.mirNumber.isNotEmpty
                                    ? '#${mir.mirNumber}'
                                    : 'MIR #N/A',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: ColorConstant.primary,
                                ),
                              ),
                              Spacer(),
                              Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 6),
                                  decoration: BoxDecoration(
                                      color: Color(int.parse(controller
                                          .getStatusColor(mir.status))),
                                      borderRadius: BorderRadius.circular(20)),
                                  child: TText(mir.status,
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: ColorConstant.white,
                                          fontWeight: FontWeight.w600))),
                            ]),
                            SizedBox(height: 12),
                            if (mir.materialName.isNotEmpty)
                              TText(mir.materialName,
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: ColorConstant.black)),
                            SizedBox(height: 8),
                            Row(children: [
                              Icon(Icons.location_on,
                                  size: 16, color: Colors.grey[600]),
                              SizedBox(width: 4),
                              Expanded(
                                  child: TText(
                                      mir.location.isNotEmpty
                                          ? mir.location
                                          : 'Not specified',
                                      style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey[600])))
                            ]),
                            SizedBox(height: 12),
                            Row(children: [
                              Expanded(
                                  child: _buildInfoItem(
                                      'Date', controller.formatDate(mir.date))),
                              Expanded(
                                  child:
                                      _buildInfoItem('Source', mir.sourceType)),
                              Expanded(
                                  child: _buildInfoItem(
                                      'Created By', mir.createdByName))
                            ]),
                          ]),
                        ),
                        SizedBox(height: 20),
                      ]),
                    ),
                    Container(
                      color: ColorConstant.white,
                      padding: EdgeInsets.all(padding),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionCard('Basic Information', [
                              _buildDetailRow(
                                  'MIR Number',
                                  mir.mirNumber.isNotEmpty
                                      ? mir.mirNumber
                                      : 'N/A'),
                              _buildDetailRow(
                                  'Material ID',
                                  mir.materialId.isNotEmpty
                                      ? mir.materialId
                                      : 'N/A'),
                              _buildDetailRow('Current Assignee',
                                  mir.currentAssigneeName ?? 'N/A'),
                              _buildDetailRow(
                                  'Material Name',
                                  mir.materialName.isNotEmpty
                                      ? mir.materialName
                                      : 'N/A'),
                              _buildDetailRow(
                                  'Location',
                                  mir.location.isNotEmpty
                                      ? mir.location
                                      : 'N/A')
                            ]),
                            SizedBox(height: 16),
                            _buildSectionCard('Material Details', [
                              _buildDetailRow(
                                  'Specification',
                                  mir.materialSpecification.isNotEmpty
                                      ? mir.materialSpecification
                                      : 'N/A'),
                              _buildDetailRow(
                                  'Description',
                                  mir.materialDescription.isNotEmpty
                                      ? mir.materialDescription
                                      : 'N/A'),
                              _buildDetailRow(
                                  'Unique ID',
                                  mir.materialId.isNotEmpty
                                      ? mir.materialId
                                      : 'N/A'),
                              _buildDetailRow(
                                  'Manufacturer',
                                  mir.manufacturerName.isNotEmpty
                                      ? mir.manufacturerName
                                      : 'N/A')
                            ]),
                            SizedBox(height: 16),
                            _buildSectionCard('QC & Quantity', [
                              // _buildDetailRow('QC Report No', mir.supplierQcReportNo.isNotEmpty ? mir.supplierQcReportNo : 'N/A'),
                              _buildDetailRow(
                                  'QC Report Date',
                                  controller
                                      .formatDate(mir.supplierQcReportDate)),
                              _buildDetailRow(
                                  'Total Qty', mir.totalQtyTxt ?? 'N/A'),
                              _buildDetailRow(
                                  'Accepted Qty', mir.acceptedQtyTxt ?? 'N/A'),
                              _buildDetailRow(
                                  'Rejected Qty', mir.rejectedQtyTxt ?? 'N/A'),
                              if (mir.rejectionReason.isNotEmpty)
                                _buildDetailRow(
                                    'Rejection Reason', mir.rejectionReason)
                            ]),
                            SizedBox(height: 16),
                            _buildSectionCard('Test Results', [
                              //_buildDetailRow('Visual Test', mir.visualTestResult.isNotEmpty ? mir.visualTestResult : 'N/A'),
                              //_buildDetailRow('Criteria Test', mir.criteriaTestResult.isNotEmpty ? mir.criteriaTestResult : 'N/A'),
                              _buildDetailRow('STC Min/Max',
                                  '${mir.stcMinLimitTxt ?? 'N/A'} / ${mir.stcMaxLimitTxt ?? 'N/A'}'),
                              _buildDetailRow('Inspection Min/Max',
                                  '${mir.inspectionMinLimitTxt ?? 'N/A'} / ${mir.inspectionMaxLimitTxt ?? 'N/A'}'),
                              _buildDetailRow('Inspection Actual',
                                  mir.inspectionActualValueTxt ?? 'N/A')
                            ]),
                            SizedBox(height: 16),
                            _buildSectionCard('Company Info', [
                              _buildDetailRow('Company Name', mir.companyName),
                              _buildDetailRow('IMS Title', mir.imsTitle),
                              _buildDetailRow('Report Title', mir.reportTitle),
                              //_buildDetailRow('Certificate No', mir.certificateNo.isNotEmpty ? mir.certificateNo : 'N/A')
                            ]),
                            SizedBox(height: 16),
                            if (mir.materialImages.isNotEmpty) ...[
                              _buildSectionCard('Material Images', [
                                SizedBox(
                                  height: 120,
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: mir.materialImages.length,
                                    itemBuilder: (context, index) {
                                      final image = mir.materialImages[index];
                                      return Container(
                                        margin: EdgeInsets.only(right: 12),
                                        child: GestureDetector(
                                          onTap: () =>
                                              _viewImage(context, image.image),
                                          child: Column(children: [
                                            ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                child: Image.network(
                                                    image.image,
                                                    height: 100,
                                                    width: 100,
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (_, __,
                                                            ___) =>
                                                        Container(
                                                            height: 100,
                                                            width: 100,
                                                            color: Colors
                                                                .grey[200],
                                                            child: Icon(
                                                                Icons
                                                                    .broken_image,
                                                                color: Colors
                                                                    .grey)))),
                                            if (image.caption.isNotEmpty)
                                              SizedBox(
                                                  width: 100,
                                                  child: TText(image.caption,
                                                      style: TextStyle(
                                                          fontSize: 10,
                                                          color:
                                                              Colors.grey[600]),
                                                      maxLines: 1,
                                                      overflow: TextOverflow
                                                          .ellipsis)),
                                          ]),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ]),
                              SizedBox(height: 16),
                            ],
                            // if (mir.attachments.isNotEmpty) ...[
                            //   _buildSectionCard('Attachments', [
                            //     ...mir.attachments.map((attachment) => InkWell(
                            //       onTap: () => _openAttachment(attachment.file),
                            //       child: Container(
                            //         margin: EdgeInsets.only(bottom: 8),
                            //         padding: EdgeInsets.all(12),
                            //         decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.withValues(alpha: 0.3))),
                            //         child: Row(children: [
                            //           Icon(Icons.attach_file, color: ColorConstant.primary, size: 20),
                            //           SizedBox(width: 12),
                            //           Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [TText(attachment.name, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: ColorConstant.black)), if (attachment.description.isNotEmpty) TText(attachment.description, style: TextStyle(fontSize: 11, color: Colors.grey[600]))])),
                            //           Icon(Icons.download, color: ColorConstant.primary, size: 20),
                            //         ]),
                            //       ),
                            //     ))
                            //   ]),
                            //   SizedBox(height: 16),
                            // ],
                            // Replace the commented section (around line 398) with this:
                            // Replace the commented section (around line 398) with this:
                            if (mir.attachments.isNotEmpty) ...[
                              _buildSectionCard('Attachments', [
                                ...mir.attachments.map((attachment) => InkWell(
                                      onTap: () =>
                                          _openAttachment(attachment.file),
                                      child: Container(
                                        margin: EdgeInsets.only(bottom: 8),
                                        padding: EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                            color: Colors.grey[50],
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border: Border.all(
                                                color: Colors.grey
                                                    .withValues(alpha: 0.3))),
                                        child: Row(children: [
                                          Icon(Icons.attach_file,
                                              color: ColorConstant.primary,
                                              size: 20),
                                          SizedBox(width: 12),
                                          Expanded(
                                              child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                TText(attachment.name,
                                                    style: TextStyle(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: ColorConstant
                                                            .black)),
                                                if (attachment
                                                    .description.isNotEmpty)
                                                  TText(attachment.description,
                                                      style: TextStyle(
                                                          fontSize: 11,
                                                          color:
                                                              Colors.grey[600]))
                                              ])),
                                          // Icon(Icons.download, color: ColorConstant.primary, size: 20),
                                        ]),
                                      ),
                                    ))
                              ]),
                              SizedBox(height: 16),
                            ],
                            // _buildSectionCard('Team Signatures', [
                            //   _buildSignatureRow('Store Team', mir.storeTeamName, mir.storeTeamSign, controller.formatDateTime(mir.storeTeamSignDate)),
                            //   Divider(height: 24, thickness: 1, color: Colors.grey[300]),
                            //   _buildSignatureRow('QC Team', mir.qcTeamName, mir.qcTeamSign, controller.formatDateTime(mir.qcTeamSignDate)),
                            //   Divider(height: 24, thickness: 1, color: Colors.grey[300]),
                            //   _buildSignatureRow('Project Incharge', mir.projectInchargeName, mir.projectInchargeSign, controller.formatDateTime(mir.projectInchargeSignDate)),
                            // ]),
                            // SizedBox(height: 16),
                            if (mir.actions.isNotEmpty) ...[
                              _buildSectionCard('Actions History', [
                                ...mir.actions.map((action) =>
                                    _buildActionItem(action, controller))
                              ]),
                            ],
                            SizedBox(height: 20),
                          ]),
                    ),
                  ]),
                );
              });
        }),
      ),
    );
  }

  void _showRejectDialog(
      BuildContext context, MyMirsController controller, int mirId) {
    final TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const TText("Reject MIR"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const TText("Enter rejection reason:"),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "Reason for rejection...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const TText("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              final reason = reasonController.text.trim();
              if (reason.isEmpty) {
                Get.snackbar("Error", "Please enter a reason",
                    snackPosition: SnackPosition.BOTTOM);
                return;
              }
              Navigator.pop(context);
              controller.rejectMir(mirId, reason); // Pass dynamic reason
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const TText("Reject"),
          ),
        ],
      ),
    );
  }

  void showForwardDialog(BuildContext context, MyMirsController controller,
      int mirId, int projectId) {
    final TextEditingController commentController = TextEditingController();

    controller.fetchUsers(projectId);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const TText("Forward MIR"),
          content: SizedBox(
            width: double.maxFinite,
            height: 350, // Increased height for comment field
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // User Dropdown Section
                Obx(() {
                  if (controller.isLoadingUsers.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (controller.users.isEmpty) {
                    return const Center(child: TText("No users found"));
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const TText("Select User:",
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<UserModel>(
                            value: controller.selectedUser.value,
                            hint: const TText("Choose a user"),
                            isExpanded: true,
                            items: controller.users.map((user) {
                              return DropdownMenuItem(
                                value: user,
                                child: TText(user.username ?? 'Unknown'),
                              );
                            }).toList(),
                            onChanged: (user) {
                              controller.selectedUser.value = user;
                              setState(() {}); // Refresh dialog UI
                            },
                          ),
                        ),
                      ),
                    ],
                  );
                }),

                const SizedBox(height: 16),

                // Optional Comment Field
                const TText("Comment (Optional):",
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: commentController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: "Add optional comment...",
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const TText("Cancel"),
            ),
            Obx(() => ElevatedButton(
                  onPressed: controller.selectedUser.value != null
                      ? () {
                          Navigator.pop(context);
                          controller.forwardMir(
                            mirId,
                            controller.selectedUser.value!.id!,
                            comment: commentController.text
                                .trim(), // Pass dynamic comment
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: const TText("Forward"),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TText(label, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
        SizedBox(height: 4),
        TText(value,
            style: TextStyle(
                fontSize: 12,
                color: ColorConstant.black,
                fontWeight: FontWeight.w500))
      ]);

  Widget _buildSectionCard(String title, List<Widget> children) => Container(
        width: double.infinity,
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: ColorConstant.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
            boxShadow: [
              BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.05),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, 1))
            ]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          TText(title,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: ColorConstant.black)),
          SizedBox(height: 12),
          ...children
        ]),
      );

  Widget _buildDetailRow(String label, String value) => Padding(
        padding: EdgeInsets.only(bottom: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 130,
              child: TText(label,
                  style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500))),
          TText(': ', style: TextStyle(fontSize: 13, color: Colors.grey[700])),
          Expanded(
              child: TText(value,
                  style: TextStyle(fontSize: 13, color: ColorConstant.black))),
        ]),
      );

  Widget _buildSignatureRow(
          String role, String name, String? signUrl, String? date) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TText(role,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: ColorConstant.primary)),
          SizedBox(height: 8),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  TText('Name: ${name.isNotEmpty ? name : 'N/A'}',
                      style: TextStyle(fontSize: 13, color: Colors.grey[700])),
                  SizedBox(height: 4),
                  TText('Date: ${date ?? 'N/A'}',
                      style: TextStyle(fontSize: 13, color: Colors.grey[700]))
                ])),
            if (signUrl != null && signUrl.isNotEmpty)
              GestureDetector(
                  onTap: () => _viewImage(Get.context!, signUrl),
                  child: Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: Colors.grey.withValues(alpha: 0.3))),
                      child: Image.network(signUrl,
                          height: 60,
                          width: 100,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Container(
                              height: 60,
                              width: 100,
                              color: Colors.grey[200],
                              child: Icon(Icons.broken_image,
                                  size: 30, color: Colors.grey)))))
            else
              Container(
                  height: 60,
                  width: 100,
                  decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: Colors.grey.withValues(alpha: 0.3))),
                  child: Center(
                      child: TText('No Signature',
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey[600])))),
          ]),
        ],
      );

  Widget _buildActionItem(MirAction action, MyMirsController controller) =>
      Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.3))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: _getActionColor(action.action),
                    borderRadius: BorderRadius.circular(12)),
                child: TText(action.action,
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.white))),
            Spacer(),
            TText(controller.formatDateTime(action.createdAt),
                style: TextStyle(fontSize: 11, color: Colors.grey[600]))
          ]),
          SizedBox(height: 8),
          TText('From: ${action.fromUserName}',
              style: TextStyle(fontSize: 12, color: Colors.grey[700])),
          TText('To: ${action.toUserName}',
              style: TextStyle(fontSize: 12, color: Colors.grey[700])),
          TText('Status: ${action.previousStatus} → ${action.newStatus}',
              style: TextStyle(fontSize: 12, color: Colors.grey[700])),
          if (action.comment.isNotEmpty)
            TText('Comment: ${action.comment}',
                style: TextStyle(fontSize: 12, color: Colors.grey[700])),
        ]),
      );

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) =>
      ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: color.withOpacity(0.4),
          padding: EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24),
            SizedBox(height: 4),
            TText(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );

  Color _getActionColor(String action) {
    switch (action.toUpperCase()) {
      case 'FORWARDED':
        return Colors.blue;
      case 'ACCEPTED':
        return Colors.green;
      case 'REJECTED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _viewImage(BuildContext context, String imageUrl) => showDialog(
      context: context,
      builder: (context) => Dialog(
          backgroundColor: Colors.white,
          child: Stack(children: [
            Center(
                child: InteractiveViewer(
                    child: Image.network(imageUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Center(
                            child: TText('Failed to load image',
                                style: TextStyle(color: Colors.white)))))),
            Positioned(
                top: 10,
                right: 10,
                child: IconButton(
                    icon: Icon(Icons.close, color: Colors.black, size: 30),
                    onPressed: () => Navigator.pop(context))),
          ])));

  void _openAttachment(String fileUrl) async {
    final Uri url = Uri.parse(fileUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar('Error', 'Cannot open attachment',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    }
  }
}
