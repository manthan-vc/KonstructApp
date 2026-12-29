// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../sessions/local_preference.dart';
import '../../../widget/custom_text_t.dart';
import '../MIRForm/users_model.dart';
import 'WIRForm/wir_form_screen.dart';
import 'my_wirs_controller.dart';
import 'wir_model.dart';

class WirDetailScreen extends StatelessWidget {
  final int wirId;
  const WirDetailScreen({Key? key, required this.wirId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MyWirsController>();
    final padding = MediaQuery.of(context).size.width * 0.04;
    controller.fetchWirDetail(wirId);

    return Scaffold(
      backgroundColor: ColorConstant.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        title: const TText('WIR Details',
            style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            onPressed: () => controller.downloadWIR(wirId),
            icon: const Icon(Icons.remove_red_eye, color: ColorConstant.white),
            tooltip: 'View PDF',
          ),
          Obx(() {
            // Access wirDetail here to make it reactive
            final wir = controller.wirDetail.value;

            return FutureBuilder<int?>(
              future: LocalPreference.getUserID(),
              builder: (context, snapshot) {
                final userId = snapshot.data;
                final showEditIcon = userId != null &&
                    wir != null &&
                    userId == wir.currentAssignee;

                if (!showEditIcon) return const SizedBox.shrink();

                return IconButton(
                  onPressed: () async {
                    if (controller.wirDetail.value != null) {
                      final result = await Get.to(
                        () => WIRScreen(
                          isEdit: true,
                          wirData: controller.wirDetail.value,
                        ),
                      );
                      if (result == true) {
                        controller.fetchWirDetail(wirId);
                      }
                    }
                  },
                  icon: Icon(Icons.edit),
                  color: ColorConstant.white,
                  tooltip: 'Edit WIR',
                );
              },
            );
          }),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoadingDetail.value)
            return const Center(child: CircularProgressIndicator());
          if (controller.detailErrorMessage.value.isNotEmpty) {
            return Center(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline,
                        size: 60, color: Colors.red.shade300),
                    const SizedBox(height: 16),
                    Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: TText(controller.detailErrorMessage.value,
                            style: const TextStyle(
                                fontSize: 16, color: Colors.red),
                            textAlign: TextAlign.center)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                        onPressed: () => controller.refreshWirDetail(wirId),
                        child: const TText('Retry')),
                  ]),
            );
          }
          if (controller.wirDetail.value == null)
            return const Center(child: TText('No WIR details available'));

          final wir = controller.wirDetail.value!;
          return SingleChildScrollView(
            child: Column(children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(padding),
                decoration: BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [ColorConstant.primary, ColorConstant.white])),
                child: Column(children: [
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: ColorConstant.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              spreadRadius: 1,
                              blurRadius: 4,
                              offset: const Offset(0, 2))
                        ]),
                    child: Column(children: [
                      Row(children: [
                        if (wir.clientLogo != null &&
                            wir.clientLogo!.isNotEmpty)
                          Container(
                            height: 50,
                            width: 50,
                            decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                      color: Colors.grey.withOpacity(0.2),
                                      spreadRadius: 1,
                                      blurRadius: 4,
                                      offset: const Offset(0, 2))
                                ]),
                            child: ClipOval(
                                child: Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Image.network(wir.clientLogo!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Icon(
                                            Icons.construction_outlined,
                                            color: ColorConstant.primary,
                                            size: 24)))),
                          )
                        else
                          Container(
                              height: 50,
                              width: 50,
                              decoration: BoxDecoration(
                                  color: ColorConstant.primary.withOpacity(0.1),
                                  shape: BoxShape.circle),
                              child: Icon(Icons.construction_outlined,
                                  color: ColorConstant.primary, size: 24)),
                        SizedBox(width: 12),
                        TText(
                            wir.inspectionRequestNo.isNotEmpty
                                ? 'WIR ${wir.inspectionRequestNo}'
                                : 'WIR N/A',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: ColorConstant.primary)),
                        Spacer(),
                        // Container(padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6), decoration: BoxDecoration(color: Color(int.parse(controller.getStatusColor(wir.status))), borderRadius: BorderRadius.circular(20)), child: TText(wir.status, style: TextStyle(fontSize: 11, color: ColorConstant.white, fontWeight: FontWeight.w600))),
                      ]),
                      SizedBox(height: 12),
                      if (wir.descriptionOfWork.isNotEmpty)
                        TText(wir.descriptionOfWork,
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
                                wir.locationGridlines.isNotEmpty
                                    ? wir.locationGridlines
                                    : 'Not specified',
                                style: TextStyle(
                                    fontSize: 13, color: Colors.grey[600])))
                      ]),
                      SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                            child: _buildInfoItem('Date',
                                controller.formatDate(wir.dateOfSubmission))),
                        Expanded(
                            child:
                                _buildInfoItem('Time', wir.timeOfInspection)),
                        Expanded(
                            child:
                                _buildInfoItem('Created By', wir.createdByName))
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
                            'WIR Number',
                            wir.inspectionRequestNo.isNotEmpty
                                ? wir.inspectionRequestNo
                                : 'N/A'),
                        _buildDetailRow('Date of Submission',
                            controller.formatDate(wir.dateOfSubmission)),
                        _buildDetailRow('Date of Inspection',
                            controller.formatDate(wir.dateOfInspection)),
                        _buildDetailRow(
                            'Time of Inspection', wir.timeOfInspection),
                        _buildDetailRow(
                            'Description of Work',
                            wir.descriptionOfWork.isNotEmpty
                                ? wir.descriptionOfWork
                                : 'N/A'),
                        _buildDetailRow(
                            'Location/Gridlines', wir.locationGridlines),
                        _buildDetailRow('Decision', wir.decisionDisplay),
                        _buildDetailRow('Decision', wir.decision),
                        _buildDetailRow(
                            'Current Assignee', wir.currentAssigneeName),
                        _buildDetailRow(
                            'Current Assignee', wir.currentAssignee.toString()),
                        FutureBuilder<int?>(
                          future: LocalPreference.getUserID(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return _buildDetailRow(
                                  'Your User ID', 'Loading...');
                            }
                            if (snapshot.hasError) {
                              return _buildDetailRow(
                                  'Your User ID', 'Error loading');
                            }
                            final userId = snapshot.data;
                            return _buildDetailRow(
                                'Your User ID', userId?.toString() ?? 'N/A');
                          },
                        ),
                      ]),
                      SizedBox(height: 16),
                      _buildSectionCard('Project Details', [
                        _buildDetailRow('Zone Area', wir.zoneArea),
                        _buildDetailRow(
                            'Approved WMS Ref No', wir.approvedWmsRefNo),
                        _buildDetailRow('Element', wir.element),
                      ]),
                      SizedBox(height: 16),
                      if (wir.workTypes.isNotEmpty) ...[
                        _buildSectionCard('Work Types', [
                          Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: wir.workTypes
                                  .map((type) => Chip(
                                      label: TText(type,
                                          style: TextStyle(fontSize: 12)),
                                      backgroundColor: ColorConstant.primary
                                          .withOpacity(0.1),
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4)))
                                  .toList()),
                        ]),
                        SizedBox(height: 16),
                      ],
                      if (wir.attachments.isNotEmpty) ...[
                        _buildSectionCard('Attachments', [
                          ...wir.attachments.map(
                              (attachment) => _buildAttachmentItem(attachment))
                        ]),
                        SizedBox(height: 16),
                      ],
                      _buildSectionCard('Team Signatures', [
                        _buildSignatureRow(
                            'Contractor Rep',
                            wir.contractorRepName,
                            wir.contractorRepSign,
                            controller
                                .formatDateTime(wir.contractorRepSignDate)),
                        if (wir.inspectorName.isNotEmpty) ...[
                          Divider(
                              height: 24,
                              thickness: 1,
                              color: Colors.grey[300]),
                          _buildSignatureRow(
                              'Inspector',
                              wir.inspectorName,
                              wir.inspectorSign ?? '',
                              controller.formatDateTime(wir.inspectorSignDate)),
                        ],
                      ]),
                      SizedBox(height: 16),
                      if (wir.actions.isNotEmpty) ...[
                        _buildSectionCard('Actions History', [
                          ...wir.actions.map(
                              (action) => _buildActionItem(action, controller))
                        ]),
                      ],
                      // Add this after the actions history section and before final SizedBox(height: 20)
                      FutureBuilder<int?>(
                        future: LocalPreference.getUserID(),
                        builder: (context, snapshot) {
                          final userId = snapshot.data;
                          final showForwardButton = userId != null &&
                              wir.currentAssignee == userId &&
                              wir.projectId != null;

                          if (!showForwardButton)
                            return const SizedBox.shrink();

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => _showForwardDialog(
                                    context, controller, wirId, wir.projectId!),
                                icon: const Icon(Icons.forward_outlined),
                                label: const TText("Forward WIR"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 20),
                    ]),
              ),
            ]),
          );
        }),
      ),
    );
  }

  void _showForwardDialog(BuildContext context, MyWirsController controller,
      int wirId, int projectId) {
    final TextEditingController commentController = TextEditingController();
    controller.fetchUsers(projectId);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const TText("Forward WIR"),
          content: SizedBox(
            width: double.maxFinite,
            height: 250,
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
                      const TText("Select User",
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
                const TText("Comment (Optional)",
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
                          controller.forwardWir(
                            wirId,
                            controller.selectedUser.value!.id!,
                            comment: commentController.text.trim(),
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
            border: Border.all(color: Colors.grey.withOpacity(0.1)),
            boxShadow: [
              BoxShadow(
                  color: Colors.grey.withOpacity(0.05),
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
              child: TText(
            value,
            style: TextStyle(fontSize: 13, color: ColorConstant.black),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          )),
        ]),
      );

  Widget _buildAttachmentItem(Attachment attachment) => InkWell(
        onTap: () => _openAttachment(attachment.file),
        child: Container(
          margin: EdgeInsets.only(bottom: 8),
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.withOpacity(0.3))),
          child: Row(children: [
            Icon(Icons.attach_file, color: ColorConstant.primary, size: 20),
            SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  TText(attachment.name,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: ColorConstant.black)),
                  if (attachment.description.isNotEmpty)
                    TText(attachment.description,
                        style: TextStyle(fontSize: 11, color: Colors.grey[600]))
                ])),
            // Icon(Icons.download, color: ColorConstant.primary, size: 20),
          ]),
        ),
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
                          border:
                              Border.all(color: Colors.grey.withOpacity(0.3))),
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
                      border: Border.all(color: Colors.grey.withOpacity(0.3))),
                  child: Center(
                      child: TText('No Signature',
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey[600])))),
          ]),
        ],
      );

  Widget _buildActionItem(WirAction action, MyWirsController controller) =>
      Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.withOpacity(0.3))),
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
                                style: TextStyle(color: Colors.black)))))),
            Positioned(
                top: 10,
                right: 10,
                child: IconButton(
                    icon: Icon(Icons.close, color: Colors.black, size: 30),
                    onPressed: () => Navigator.pop(context))),
          ]),
        ),
      );

  void _openAttachment(String fileUrl) async {
    final Uri url = Uri.parse(fileUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      // Get.snackbar('Error', 'Cannot open attachment', snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red, colorText: Colors.white);
    }
  }
}
