// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:signature/signature.dart';

// Project imports:
import 'package:konstruct/widget/mark_image_screen.dart';
import 'package:konstruct/widget/toast_dialog.dart';
import 'ncrDetailsController.dart';

class NcrDetails extends StatefulWidget {
  final int? ncrId;
  const NcrDetails({super.key, this.ncrId});

  @override
  State<NcrDetails> createState() => _NcrDetailsState();
}

class _NcrDetailsState extends State<NcrDetails> {
  final NcrDetailsController controller = Get.put(NcrDetailsController());
  late final SignatureController _makerSigController;
  late final SignatureController _checkerSigController;

  @override
  void initState() {
    super.initState();
    _makerSigController = SignatureController(
      penStrokeWidth: 3,
      penColor: Colors.black,
      exportBackgroundColor: Colors.white,
    );
    _checkerSigController = SignatureController(
      penStrokeWidth: 3,
      penColor: Colors.black,
      exportBackgroundColor: Colors.white,
    );

    int targetId = widget.ncrId ?? 0;
    if (targetId == 0 && Get.arguments != null) {
      if (Get.arguments is int) {
        targetId = Get.arguments;
      } else if (Get.arguments is Map && Get.arguments.containsKey('id')) {
        targetId = int.tryParse(Get.arguments['id'].toString()) ?? 0;
      }
    }
    if (targetId > 0) {
      controller.fetchNcrDetails(targetId);
    }
  }

  @override
  void dispose() {
    _makerSigController.dispose();
    _checkerSigController.dispose();
    super.dispose();
  }

  Future<File?> _getSignatureFile(
      SignatureController sigController, String filename) async {
    if (sigController.isEmpty) return null;
    final bytes = await sigController.toPngBytes();
    if (bytes == null) return null;
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$filename');
    await file.writeAsBytes(bytes);
    return file;
  }

  void _showImageSourceSheet(bool isMaker) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading:
                  const Icon(Icons.camera_alt_outlined, color: Colors.blue),
              title: const Text('Take Photo (Camera)'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(isMaker, ImageSource.camera);
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.photo_library_outlined, color: Colors.blue),
              title: const Text('Choose from Gallery (Multiple)'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(isMaker, ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(bool isMaker, ImageSource source) async {
    final picker = ImagePicker();
    try {
      if (source == ImageSource.camera) {
        final picked = await picker.pickImage(
          source: source,
          maxWidth: 1600,
          maxHeight: 1600,
          imageQuality: 75,
        );
        if (picked != null) {
          final markedFile = await Get.to<File?>(
            () => MarkImageScreen(imageFile: File(picked.path)),
          );
          final fileToAdd = markedFile ?? File(picked.path);
          final compressed = await controller.compressImageIfNeeded(fileToAdd);
          if (isMaker) {
            controller.correctiveImages.add(compressed);
          } else {
            controller.verificationImages.add(compressed);
          }
        }
      } else {
        final List<XFile> pickedList = await picker.pickMultiImage(
          maxWidth: 1600,
          maxHeight: 1600,
          imageQuality: 75,
        );
        if (pickedList.isNotEmpty) {
          for (final xFile in pickedList) {
            final compressed =
                await controller.compressImageIfNeeded(File(xFile.path));
            if (isMaker) {
              controller.correctiveImages.add(compressed);
            } else {
              controller.verificationImages.add(compressed);
            }
          }
        }
      }
    } catch (e) {
      debugPrint("Error picking images: $e");
    }
  }

  Future<void> _editImage(bool isMaker, int index) async {
    final list =
        isMaker ? controller.correctiveImages : controller.verificationImages;
    if (index < 0 || index >= list.length) return;
    final currentFile = list[index];
    final markedFile = await Get.to<File?>(
      () => MarkImageScreen(imageFile: currentFile),
    );
    if (markedFile != null) {
      final compressed = await controller.compressImageIfNeeded(markedFile);
      list[index] = compressed;
    }
  }

  String formatDateTime(String? rawIso) {
    if (rawIso == null || rawIso.isEmpty) return 'Not provided';
    try {
      if (rawIso.contains('T')) {
        final parts = rawIso.split('T');
        final datePart = parts[0];
        final timePart = parts[1].split('.')[0].split('+')[0];

        final datePieces = datePart.split('-');
        if (datePieces.length == 3) {
          final formattedDate =
              '${datePieces[2]}/${datePieces[1]}/${datePieces[0]}';
          return '$formattedDate, $timePart';
        }
      }
    } catch (_) {}
    return rawIso;
  }

  String _getCompleteUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.trim().isEmpty) return '';
    String url = rawUrl.trim();
    if (url.startsWith('https://konstruct.world/media/')) {
      return url.replaceFirst(
          'https://konstruct.world/media/', 'https://konstruct.world/media/');
    }
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }
    if (!url.startsWith('/')) {
      url = '/$url';
    }
    return 'https://konstruct.world$url';
  }

  void _viewImage(BuildContext context, String imageUrl) {
    final String fullUrl = _getCompleteUrl(imageUrl);
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                child: CachedNetworkImage(
                  imageUrl: fullUrl,
                  fit: BoxFit.contain,
                  placeholder: (context, url) => const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                  errorWidget: (_, __, ___) => const Center(
                    child: Text(
                      'Failed to load image',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90),
        child: Obx(() {
          final data = controller.ncrData.value ?? {};
          final ncrNo = data['ncr_no']?.toString() ??
              (data['id'] != null ? "NCR/QC/${data['id']}" : 'NCR Details');
          final status = data['status']?.toString() ?? 'Pending';

          final statusLower = status.toLowerCase().trim();
          final isClosed =
              statusLower.contains('close') || statusLower.contains('approve');

          return AppBar(
            automaticallyImplyLeading: false,
            toolbarHeight: 90,
            titleSpacing: 0,
            backgroundColor: Colors.blue.shade700,
            surfaceTintColor: Colors.blue.shade700,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back,
                color: Colors.white,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          ncrNo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          status,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Review the full NCR record & history',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: Colors.white70),
                  ),
                ],
              ),
            ),
            actions: [
              if (isClosed) ...[
                IconButton(
                  padding: const EdgeInsets.all(8),
                  constraints: const BoxConstraints(),
                  onPressed: controller.isDownloadingReport.value
                      ? null
                      : () {
                          final id = data['id'] is int
                              ? data['id']
                              : int.tryParse(data['id']?.toString() ?? '0') ??
                                  (widget.ncrId ?? 0);
                          controller.downloadReport(id);
                        },
                  icon: controller.isDownloadingReport.value
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.download_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                  tooltip: 'Download Report',
                ),
                const SizedBox(width: 8),
              ],
            ],
          );
        }),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = controller.ncrData.value;
        if (data == null || data.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.info_outline, size: 48, color: Colors.grey.shade400),
                const SizedBox(height: 12),
                Text(
                  "No details available for this NCR.",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                ),
              ],
            ),
          );
        }

        final currentRound = data['current_round']?.toString() ?? '1';
        final status = data['status']?.toString() ?? '';
        final int targetId = data['id'] is int
            ? data['id']
            : int.tryParse(data['id']?.toString() ?? '0') ?? 0;
        final attachments = (data['attachments'] as List?) ?? [];
        final makerResponses = (data['maker_responses'] as List?) ?? [];
        final verifications = (data['verifications'] as List?) ?? [];
        final workflowLogs = (data['workflow_logs'] as List?) ?? [];

        final role = controller.userRole.value.toLowerCase().trim();
        final isMaker = role.contains('maker');
        final isChecker = role.contains('checker');

        final statusLower = status.toLowerCase().trim();
        final bool isClosed =
            statusLower.contains('close') || statusLower.contains('approve');

        final bool showMakerForm = isMaker &&
            (statusLower == 'assigned_to_maker' ||
                statusLower == 'resubmission_required' ||
                statusLower == 'open' ||
                statusLower == 'rejected' ||
                statusLower.contains('resubmit') ||
                statusLower.contains('pending_maker') ||
                statusLower == 're-assigned');

        final bool showCheckerForm = isChecker &&
            (statusLower == 'maker_submitted' ||
                statusLower == 'in_review' ||
                statusLower.contains('pending_checker') ||
                statusLower == 'submitted');

        String bannerTitle = 'Status: $status';
        String bannerSub = 'NCR round $currentRound';
        Color bannerBg = Colors.amber.shade50;
        Color bannerBorder = Colors.amber.shade300;
        Color bannerText = Colors.amber.shade900;
        IconData bannerIcon = Icons.watch_later_outlined;

        if (statusLower == 'resubmission_required' ||
            statusLower.contains('resubmit')) {
          bannerTitle = 'Resubmission Required';
          bannerSub =
              'Checker requested resubmission for round $currentRound. Maker action required.';
          bannerBg = Colors.orange.shade50;
          bannerBorder = Colors.orange.shade300;
          bannerText = Colors.orange.shade900;
          bannerIcon = Icons.replay_outlined;
        } else if (statusLower == 'maker_submitted' ||
            statusLower == 'submitted' ||
            statusLower == 'in_review' ||
            statusLower.contains('pending_checker') ||
            statusLower.contains('checker')) {
          bannerTitle = 'Awaiting Checker Verification';
          bannerSub =
              'Maker submitted response for round $currentRound. Awaiting checker verification.';
          bannerBg = Colors.blue.shade50;
          bannerBorder = Colors.blue.shade300;
          bannerText = Colors.blue.shade900;
          bannerIcon = Icons.rate_review_outlined;
        } else if (statusLower == 'assigned_to_maker' ||
            statusLower == 'open' ||
            statusLower == 're-assigned' ||
            statusLower.contains('pending_maker') ||
            statusLower.contains('maker')) {
          bannerTitle = 'Waiting for Maker Response';
          bannerSub =
              'This NCR is currently awaiting maker response for round $currentRound.';
          bannerBg = Colors.amber.shade50;
          bannerBorder = Colors.amber.shade300;
          bannerText = Colors.amber.shade900;
          bannerIcon = Icons.pending_actions;
        } else if (statusLower.contains('close') ||
            statusLower.contains('approve')) {
          bannerTitle = 'NCR Closed & Approved';
          bannerSub = 'Checker has verified and approved this NCR.';
          bannerBg = Colors.green.shade50;
          bannerBorder = Colors.green.shade300;
          bannerText = Colors.green.shade900;
          bannerIcon = Icons.check_circle_outline;
        } else if (statusLower.contains('reject')) {
          bannerTitle = 'NCR Rejected';
          bannerSub =
              'Checker rejected response for round $currentRound. Maker must resubmit.';
          bannerBg = Colors.red.shade50;
          bannerBorder = Colors.red.shade300;
          bannerText = Colors.red.shade900;
          bannerIcon = Icons.cancel_outlined;
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Top PDF Actions (Preview & Download) - ONLY show after NCR is closed
              if (isClosed)
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    children: [
                      // Preview PDF Button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: (controller.isPreviewingReport.value ||
                                  controller.isDownloadingReport.value)
                              ? null
                              : () => controller.previewPdf(targetId),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF1D4ED8),
                            disabledBackgroundColor: Colors.grey.shade100,
                            elevation: 1,
                            side: const BorderSide(
                                color: Color(0xFF1D4ED8), width: 1.5),
                            padding: const EdgeInsets.symmetric(
                                vertical: 12, horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: controller.isPreviewingReport.value
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF1D4ED8),
                                  ),
                                )
                              : const Icon(Icons.remove_red_eye_outlined,
                                  size: 19, color: Color(0xFF1D4ED8)),
                          label: Text(
                            controller.isPreviewingReport.value
                                ? "Loading..."
                                : "Preview PDF",
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1D4ED8),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Download Report Button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: (controller.isPreviewingReport.value ||
                                  controller.isDownloadingReport.value)
                              ? null
                              : () => controller.downloadReport(targetId),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1D4ED8),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: const Color(0xFF93C5FD),
                            elevation: 1.5,
                            padding: const EdgeInsets.symmetric(
                                vertical: 12, horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: controller.isDownloadingReport.value
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.download_rounded,
                                  size: 19, color: Colors.white),
                          label: Text(
                            controller.isDownloadingReport.value
                                ? "Downloading..."
                                : "Download PDF",
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Top Status Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: bannerBg,
                  border: Border.all(color: bannerBorder, width: 1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          bannerIcon,
                          color: bannerText,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          bannerTitle,
                          style: TextStyle(
                            fontSize: 15,
                            color: bannerText,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      bannerSub,
                      style: TextStyle(
                        fontSize: 13,
                        color: bannerText.withValues(alpha: 0.9),
                      ),
                    )
                  ],
                ),
              ),

              // A. Basic Information
              _buildSectionCard(
                letter: "A",
                title: "A. Basic Information",
                child: Wrap(
                  spacing: 24,
                  runSpacing: 20,
                  children: [
                    _buildInfoItem(
                        context, "DOC NO", data['doc_no']?.toString()),
                    _buildInfoItem(
                        context, "NCR NO", data['ncr_no']?.toString()),
                    _buildInfoItem(
                        context, "PROJECT", data['project_name']?.toString()),
                    _buildInfoItem(
                        context, "TOWER", data['tower_name']?.toString()),
                    _buildInfoItem(context, "LOCATION TEXT",
                        data['location_text']?.toString()),
                    _buildInfoItem(context, "FULL LOCATION",
                        data['full_location']?.toString()),
                    _buildInfoItem(context, "NON-CONFORMITY RELATED TO",
                        data['non_conformity_related_to']?.toString()),
                    _buildInfoItem(context, "RAISED BY",
                        data['raised_by_name']?.toString()),
                    _buildInfoItem(context, "RAISED AT",
                        formatDateTime(data['raised_at']?.toString())),
                    _buildInfoItem(
                        context, "CURRENT ROUND", currentRound.toString()),
                    _buildInfoItem(context, "IDENTIFICATION OF NON-CONFORMANCE",
                        data['identification_of_non_conformance']?.toString(),
                        isFullWidth: true),
                  ],
                ),
              ),

              // B. Root Cause Analysis
              _buildSectionCard(
                letter: "B",
                title: "B. Root Cause Analysis",
                child: Wrap(
                  spacing: 24,
                  runSpacing: 20,
                  children: [
                    _buildInfoItem(context, "ROOT CAUSE ANALYSIS",
                        data['root_cause_analysis']?.toString(),
                        isFullWidth: true),
                  ],
                ),
              ),

              // C. Correction / Action Required
              _buildSectionCard(
                letter: "C",
                title: "C. Correction / Action Required",
                child: Wrap(
                  spacing: 24,
                  runSpacing: 20,
                  children: [
                    _buildInfoItem(
                        context, "CORRECTION", data['correction']?.toString(),
                        isFullWidth: true),
                    _buildInfoItem(context, "CORRECTIVE ACTION",
                        data['corrective_action']?.toString(),
                        isFullWidth: true),
                    _buildInfoItem(context, "PREVENTIVE ACTION",
                        data['preventive_action']?.toString(),
                        isFullWidth: true),
                  ],
                ),
              ),

              // D. Responsibility & Timeline
              _buildSectionCard(
                letter: "D",
                title: "D. Responsibility & Timeline",
                child: Wrap(
                  spacing: 24,
                  runSpacing: 20,
                  children: [
                    _buildInfoItem(context, "FOLLOW-UP RESPONSIBILITY",
                        data['follow_up_responsibility']?.toString()),
                    _buildInfoItem(context, "VERIFICATION RESPONSIBILITY",
                        data['verification_responsibility']?.toString()),
                    _buildInfoItem(context, "TARGET DATE OF COMPLIANCE",
                        data['target_date_of_compliance']?.toString()),
                    _buildInfoItem(
                        context, "STATUS", data['status']?.toString()),
                  ],
                ),
              ),

              // E. Checker Attachments
              _buildSectionCard(
                letter: "E",
                title: "E. Checker Attachments",
                child: (attachments.isEmpty &&
                        (data['checker_signature'] == null ||
                            data['checker_signature'].toString().isEmpty))
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          "No attachments uploaded.",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      )
                    : Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          ...attachments.map((att) {
                            final rawFile = att['file_url']?.toString() ??
                                att['file']?.toString() ??
                                '';
                            final fullUrl = _getCompleteUrl(rawFile);
                            final label = att['attachment_type']?.toString() ??
                                'attachment';

                            return GestureDetector(
                              onTap: () {
                                if (fullUrl.isNotEmpty) {
                                  _viewImage(context, fullUrl);
                                }
                              },
                              child: Container(
                                width: 140,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color: const Color(0xFFE2E8F0)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: AspectRatio(
                                        aspectRatio: 1.2,
                                        child: CachedNetworkImage(
                                          imageUrl: fullUrl,
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) =>
                                              Container(
                                            color: Colors.grey.shade100,
                                            child: const Center(
                                              child: SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                        strokeWidth: 2),
                                              ),
                                            ),
                                          ),
                                          errorWidget: (_, __, ___) =>
                                              Container(
                                            color: Colors.grey.shade200,
                                            child: const Icon(
                                              Icons.insert_drive_file_outlined,
                                              color: Colors.grey,
                                              size: 32,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.blue,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                          if (data['checker_signature'] != null &&
                              data['checker_signature']
                                  .toString()
                                  .isNotEmpty) ...[
                            GestureDetector(
                              onTap: () {
                                final sigUrl = _getCompleteUrl(
                                    data['checker_signature'].toString());
                                if (sigUrl.isNotEmpty) {
                                  _viewImage(context, sigUrl);
                                }
                              },
                              child: Container(
                                width: 140,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color: const Color(0xFFE2E8F0)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: AspectRatio(
                                        aspectRatio: 1.2,
                                        child: CachedNetworkImage(
                                          imageUrl: _getCompleteUrl(
                                              data['checker_signature']
                                                  .toString()),
                                          fit: BoxFit.contain,
                                          placeholder: (context, url) =>
                                              Container(
                                            color: Colors.grey.shade100,
                                            child: const Center(
                                              child: SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                        strokeWidth: 2),
                                              ),
                                            ),
                                          ),
                                          errorWidget: (_, __, ___) =>
                                              Container(
                                            color: Colors.grey.shade200,
                                            child: const Icon(
                                              Icons.draw_outlined,
                                              color: Colors.grey,
                                              size: 32,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      "checker signature",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.blue,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
              ),

              // F. Maker Responses
              _buildSectionCard(
                letter: "F",
                title: "F. Maker Responses",
                child: makerResponses.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          "No maker responses submitted yet.",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      )
                    : Column(
                        children: makerResponses.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final res = entry.value is Map
                              ? (entry.value as Map<String, dynamic>)
                              : <String, dynamic>{};
                          final corrective = (res['corrective_action_taken'] ??
                                  res['corrective_action'] ??
                                  res['remarks'] ??
                                  '')
                              .toString();
                          final preventive = (res['preventive_action_taken'] ??
                                  res['preventive_action'] ??
                                  '')
                              .toString();
                          final performedBy = (res['performed_by_name'] ??
                                  res['maker_name'] ??
                                  '')
                              .toString();
                          final createdAt = formatDateTime(
                              (res['created_at'] ?? res['submitted_at'])
                                  ?.toString());
                          final sigUrl = _getCompleteUrl(
                              (res['maker_signature'] ?? res['signature'])
                                  ?.toString());

                          return Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.blue.shade100),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Round ${idx + 1} Response",
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Color(0xFF1E293B)),
                                    ),
                                    if (createdAt.isNotEmpty)
                                      Text(
                                        createdAt,
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade600),
                                      ),
                                  ],
                                ),
                                if (performedBy.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    "By: $performedBy",
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ],
                                const Divider(height: 16),
                                if (corrective.isNotEmpty) ...[
                                  const Text("Corrective Action Taken:",
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                          color: Color(0xFF64748B))),
                                  const SizedBox(height: 2),
                                  Text(corrective,
                                      style: const TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF1E293B))),
                                  const SizedBox(height: 8),
                                ],
                                if (preventive.isNotEmpty) ...[
                                  const Text("Preventive Action Taken:",
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                          color: Color(0xFF64748B))),
                                  const SizedBox(height: 2),
                                  Text(preventive,
                                      style: const TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF1E293B))),
                                  const SizedBox(height: 8),
                                ],
                                if (sigUrl.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  GestureDetector(
                                    onTap: () => _viewImage(context, sigUrl),
                                    child: const Row(
                                      children: [
                                        Icon(Icons.gesture,
                                            size: 16, color: Colors.blue),
                                        SizedBox(width: 6),
                                        Text("View Maker Signature",
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.blue,
                                                fontWeight: FontWeight.w600)),
                                      ],
                                    ),
                                  ),
                                ],
                                Builder(builder: (context) {
                                  final resAttachments =
                                      (res['attachments'] as List?) ??
                                          (res['corrective_images'] as List?) ??
                                          (res['images'] as List?) ??
                                          [];
                                  if (resAttachments.isEmpty) {
                                    return const SizedBox.shrink();
                                  }
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 10),
                                      const Text("Attached Images:",
                                          style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 12,
                                              color: Color(0xFF64748B))),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: resAttachments.map((att) {
                                          final rawFile = (att is Map
                                                      ? (att['file_url'] ??
                                                          att['file'] ??
                                                          att['image'])
                                                      : att)
                                                  ?.toString() ??
                                              '';
                                          final fullUrl =
                                              _getCompleteUrl(rawFile);
                                          if (fullUrl.isEmpty) {
                                            return const SizedBox.shrink();
                                          }
                                          return GestureDetector(
                                            onTap: () =>
                                                _viewImage(context, fullUrl),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              child: CachedNetworkImage(
                                                imageUrl: fullUrl,
                                                width: 64,
                                                height: 64,
                                                fit: BoxFit.cover,
                                                placeholder: (_, __) =>
                                                    Container(
                                                        color: Colors
                                                            .grey.shade200),
                                                errorWidget: (_, __, ___) =>
                                                    Container(
                                                  color: Colors.grey.shade200,
                                                  width: 64,
                                                  height: 64,
                                                  child: const Icon(
                                                      Icons.broken_image,
                                                      size: 24,
                                                      color: Colors.grey),
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  );
                                }),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ),

              // G. Checker Verifications
              _buildSectionCard(
                letter: "G",
                title: "G. Checker Verifications",
                child: verifications.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          "No checker verifications available yet.",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      )
                    : Column(
                        children: verifications.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final v = entry.value is Map
                              ? (entry.value as Map<String, dynamic>)
                              : <String, dynamic>{};
                          final remarks =
                              (v['verification_status_of_remedial'] ??
                                      v['remarks'] ??
                                      v['verification_status'] ??
                                      '')
                                  .toString();
                          final result =
                              (v['result'] ?? v['status'] ?? '').toString();
                          final performedBy = (v['performed_by_name'] ??
                                  v['checker_name'] ??
                                  '')
                              .toString();
                          final createdAt = formatDateTime(
                              (v['created_at'] ?? v['verified_at'])
                                  ?.toString());
                          final sigUrl = _getCompleteUrl(
                              (v['checker_signature'] ?? v['signature'])
                                  ?.toString());

                          final isApproved =
                              result.toLowerCase().contains('close') ||
                                  result.toLowerCase().contains('approve');

                          return Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isApproved
                                  ? Colors.green.shade50.withValues(alpha: 0.5)
                                  : Colors.red.shade50.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: isApproved
                                      ? Colors.green.shade200
                                      : Colors.red.shade200),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Round ${idx + 1} Verification",
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Color(0xFF1E293B)),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: isApproved
                                            ? Colors.green.shade100
                                            : Colors.red.shade100,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        isApproved
                                            ? "Approved & Closed"
                                            : "Rejected",
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: isApproved
                                              ? Colors.green.shade800
                                              : Colors.red.shade800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (performedBy.isNotEmpty ||
                                    createdAt.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    "By: ${performedBy.isEmpty ? 'Checker' : performedBy} ${createdAt.isNotEmpty ? '• $createdAt' : ''}",
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ],
                                const Divider(height: 16),
                                if (remarks.isNotEmpty) ...[
                                  const Text("Verification Feedback:",
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                          color: Color(0xFF64748B))),
                                  const SizedBox(height: 2),
                                  Text(remarks,
                                      style: const TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF1E293B))),
                                  const SizedBox(height: 8),
                                ],
                                if (sigUrl.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  GestureDetector(
                                    onTap: () => _viewImage(context, sigUrl),
                                    child: const Row(
                                      children: [
                                        Icon(Icons.gesture,
                                            size: 16, color: Colors.blue),
                                        SizedBox(width: 6),
                                        Text("View Checker Signature",
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.blue,
                                                fontWeight: FontWeight.w600)),
                                      ],
                                    ),
                                  ),
                                ],
                                Builder(builder: (context) {
                                  final vAttachments =
                                      (v['attachments'] as List?) ??
                                          (v['verification_images'] as List?) ??
                                          (v['images'] as List?) ??
                                          [];
                                  if (vAttachments.isEmpty) {
                                    return const SizedBox.shrink();
                                  }
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 10),
                                      const Text("Attached Images:",
                                          style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 12,
                                              color: Color(0xFF64748B))),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: vAttachments.map((att) {
                                          final rawFile = (att is Map
                                                      ? (att['file_url'] ??
                                                          att['file'] ??
                                                          att['image'])
                                                      : att)
                                                  ?.toString() ??
                                              '';
                                          final fullUrl =
                                              _getCompleteUrl(rawFile);
                                          if (fullUrl.isEmpty) {
                                            return const SizedBox.shrink();
                                          }
                                          return GestureDetector(
                                            onTap: () =>
                                                _viewImage(context, fullUrl),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              child: CachedNetworkImage(
                                                imageUrl: fullUrl,
                                                width: 64,
                                                height: 64,
                                                fit: BoxFit.cover,
                                                placeholder: (_, __) =>
                                                    Container(
                                                        color: Colors
                                                            .grey.shade200),
                                                errorWidget: (_, __, ___) =>
                                                    Container(
                                                  color: Colors.grey.shade200,
                                                  width: 64,
                                                  height: 64,
                                                  child: const Icon(
                                                      Icons.broken_image,
                                                      size: 24,
                                                      color: Colors.grey),
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  );
                                }),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ),

              // I. Workflow Logs
              _buildSectionCard(
                letter: "I",
                title: "I. Workflow Logs",
                child: workflowLogs.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          "No workflow logs available.",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      )
                    : Column(
                        children: workflowLogs.map((log) {
                          final action = log['action']?.toString() ?? '';
                          final createdAt =
                              formatDateTime(log['created_at']?.toString());
                          final remarks = log['remarks']?.toString() ?? '';
                          final performedBy =
                              log['performed_by_name']?.toString() ?? '';

                          return Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border:
                                  Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      action,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                    Text(
                                      createdAt,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ],
                                ),
                                if (remarks.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    remarks,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                                if (performedBy.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    "By: $performedBy",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade500,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ),

              // H. Maker Response Form (Active when awaiting maker action)
              if (showMakerForm) _buildMakerActionForm(context, targetId),

              // J. Checker Verification Form (Active when awaiting checker verification)
              if (showCheckerForm) _buildCheckerActionForm(context, targetId),

              if (!showMakerForm && !showCheckerForm) ...[
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 24),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline,
                          color: Colors.blue.shade700, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              statusLower.contains('close') ||
                                      statusLower.contains('approve')
                                  ? "NCR Workflow Completed"
                                  : (statusLower == 'maker_submitted' ||
                                          statusLower.contains('checker') ||
                                          statusLower == 'submitted')
                                      ? "Response Submitted"
                                      : isMaker
                                          ? "Awaiting Maker Response"
                                          : "Waiting for Maker Action",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.blue.shade900,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              statusLower.contains('close') ||
                                      statusLower.contains('approve')
                                  ? "This NCR has been verified and closed by the checker."
                                  : (statusLower == 'maker_submitted' ||
                                          statusLower.contains('checker') ||
                                          statusLower == 'submitted')
                                      ? "Maker response for Round $currentRound has been submitted. Waiting for checker verification."
                                      : isMaker
                                          ? "Please submit your response for Round $currentRound."
                                          : "Waiting for maker response for Round $currentRound.",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      }),
    );
  }

  Widget _buildMakerActionForm(BuildContext context, int ncrId) {
    return _buildSectionCard(
      letter: "H",
      title: "H. Maker Response Form",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Corrective Action Taken *",
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF1E293B)),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller.correctiveActionController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: "Enter corrective action taken...",
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "Preventive Action Taken *",
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF1E293B)),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller.preventiveActionController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: "Enter preventive action taken...",
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(height: 16),
          _buildImageUploadSection(
            isMaker: true,
            title: "Corrective Images (Optional)",
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Maker Digital Signature *",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF1E293B)),
              ),
              TextButton(
                onPressed: () => _makerSigController.clear(),
                child: const Text("Clear Signature"),
              ),
            ],
          ),
          Container(
            height: 120,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey.shade50,
            ),
            child: Signature(
              controller: _makerSigController,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          Obx(() {
            return SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: controller.isSubmitting.value
                    ? null
                    : () async {
                        final corrective =
                            controller.correctiveActionController.text.trim();
                        final preventive =
                            controller.preventiveActionController.text.trim();
                        if (corrective.isEmpty) {
                          showToastDialog(
                              msg: "Please enter corrective action taken");
                          return;
                        }
                        if (preventive.isEmpty) {
                          showToastDialog(
                              msg: "Please enter preventive action taken");
                          return;
                        }
                        if (_makerSigController.isEmpty) {
                          showToastDialog(
                              msg: "Please provide your digital signature");
                          return;
                        }

                        final sigFile = await _getSignatureFile(
                            _makerSigController, "maker_sig_$ncrId.png");
                        if (sigFile == null) {
                          showToastDialog(
                              msg: "Failed to generate signature file");
                          return;
                        }

                        final success = await controller.submitMakerResponse(
                          id: ncrId,
                          correctiveAction: corrective,
                          preventiveAction: preventive,
                          signatureFile: sigFile,
                          correctiveImages:
                              controller.correctiveImages.toList(),
                        );

                        if (success) {
                          showToastDialog(
                              msg:
                                  "Response submitted to Checker successfully");
                          controller.resetMakerForm();
                          _makerSigController.clear();
                        }
                      },
                icon: controller.isSubmitting.value
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(
                  controller.isSubmitting.value
                      ? "Submitting..."
                      : "Submit to Checker",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCheckerActionForm(BuildContext context, int ncrId) {
    return _buildSectionCard(
      letter: "J",
      title: "J. Checker Verification Form",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Remedial Verification Status / Remarks *",
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF1E293B)),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller.verificationStatusController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: "Enter verification remarks / feedback...",
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(height: 16),
          _buildImageUploadSection(
            isMaker: false,
            title: "Verification Images (Optional)",
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Checker Digital Signature *",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF1E293B)),
              ),
              TextButton(
                onPressed: () => _checkerSigController.clear(),
                child: const Text("Clear Signature"),
              ),
            ],
          ),
          Container(
            height: 120,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey.shade50,
            ),
            child: Signature(
              controller: _checkerSigController,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          Obx(() {
            final isBusy = controller.isCheckVerifying.value;
            return Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: isBusy
                          ? null
                          : () =>
                              _handleCheckerSubmit(context, ncrId, 'rejected'),
                      icon: const Icon(Icons.close_rounded, color: Colors.red),
                      label: const Text(
                        "Reject & Re-Assign",
                        style: TextStyle(
                            color: Colors.red, fontWeight: FontWeight.bold),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red, width: 1.5),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: isBusy
                          ? null
                          : () =>
                              _handleCheckerSubmit(context, ncrId, 'closed'),
                      icon: isBusy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.check_circle_outline),
                      label: Text(
                        isBusy ? "Processing..." : "Approve & Close",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildImageUploadSection({
    required bool isMaker,
    required String title,
  }) {
    final targetList =
        isMaker ? controller.correctiveImages : controller.verificationImages;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF1E293B),
              ),
            ),
            Obx(() {
              if (targetList.isEmpty) return const SizedBox.shrink();
              return InkWell(
                onTap: () => _showImageSourceSheet(isMaker),
                child: Row(
                  children: [
                    Icon(Icons.add_photo_alternate_outlined,
                        size: 16, color: Colors.blue.shade700),
                    const SizedBox(width: 4),
                    Text(
                      "Add More",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
        const SizedBox(height: 8),
        Obx(() {
          if (targetList.isEmpty) {
            return InkWell(
              onTap: () => _showImageSourceSheet(isMaker),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  border: Border.all(
                    color: const Color(0xFFCBD5E1),
                    width: 1.2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Icon(Icons.upload_outlined,
                        size: 28, color: Colors.blueGrey.shade600),
                    const SizedBox(height: 8),
                    const Text(
                      "Click to upload image(s)",
                      style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF1E293B),
                          fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "JPG, PNG, WebP — Multiple images supported",
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            );
          }

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: targetList.length + 1,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
            itemBuilder: (context, index) {
              if (index == targetList.length) {
                return InkWell(
                  onTap: () => _showImageSourceSheet(isMaker),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      border: Border.all(
                        color: const Color(0xFFCBD5E1),
                        width: 1.2,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_circle_outline,
                            size: 32, color: Colors.blue.shade600),
                        const SizedBox(height: 8),
                        Text(
                          "Add Image",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final file = targetList[index];
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(9),
                            ),
                            child: Image.file(
                              file,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 6,
                            right: 6,
                            child: InkWell(
                              onTap: () => targetList.removeAt(index),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              "Image ${index + 1}",
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => _editImage(isMaker, index),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.edit_outlined,
                                    size: 14,
                                    color: Colors.blue.shade700,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    "Mark",
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.blue.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        }),
      ],
    );
  }

  Future<void> _handleCheckerSubmit(
      BuildContext context, int ncrId, String result) async {
    final statusText = controller.verificationStatusController.text.trim();
    if (statusText.isEmpty) {
      showToastDialog(msg: "Please enter verification remarks");
      return;
    }
    if (_checkerSigController.isEmpty) {
      showToastDialog(msg: "Please provide your digital signature");
      return;
    }

    final sigFile = await _getSignatureFile(
        _checkerSigController, "checker_sig_$ncrId.png");
    if (sigFile == null) {
      showToastDialog(msg: "Failed to generate signature file");
      return;
    }

    final success = await controller.submitCheckerVerification(
      id: ncrId,
      result: result,
      verificationStatus: statusText,
      signatureFile: sigFile,
      verificationImages: controller.verificationImages.toList(),
    );

    if (success) {
      final actionText = result == 'closed'
          ? "Approved & Closed"
          : "Rejected & Sent back to Maker";
      showToastDialog(msg: "NCR $actionText successfully");
      controller.resetCheckerForm();
      _checkerSigController.clear();
    }
  }

  Widget _buildSectionCard({
    required String letter,
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Color(0xFFE2E8F0),
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade600,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    letter,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
          // Section Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, String label, String? value,
      {bool isFullWidth = false}) {
    final double itemWidth = isFullWidth
        ? double.infinity
        : (MediaQuery.of(context).size.width / 2) - 44;
    final bool isEmpty = value == null || value.trim().isEmpty;

    return SizedBox(
      width: itemWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isEmpty ? "Not provided" : value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isEmpty ? FontWeight.normal : FontWeight.w500,
              color: isEmpty ? Colors.grey : const Color(0xFF1E293B),
              fontStyle: isEmpty ? FontStyle.italic : FontStyle.normal,
            ),
          ),
        ],
      ),
    );
  }
}
