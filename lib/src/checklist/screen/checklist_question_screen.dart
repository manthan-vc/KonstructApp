// Dart imports:
import 'dart:io';
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:camerawesome/camerawesome_plugin.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/checklist/controller/check_list_controller.dart';
import 'package:konstruct/src/checklist/model/check_list_model_csm.dart';
import 'package:konstruct/widget/custom_app_bar.dart';
import '../../../sessions/local_preference.dart';
import '../../../widget/custom_text_t.dart';
import '../../../widget/photoView/photo_view.dart';
import '../../../widget/photo_annotation_screen.dart';

class ChecklistQuestionScreen extends StatefulWidget {
  const ChecklistQuestionScreen({
    super.key,
    required this.items,
  });

  final List<Items> items;

  @override
  State<ChecklistQuestionScreen> createState() =>
      _ChecklistQuestionScreenState();
}

class _ChecklistQuestionScreenState extends State<ChecklistQuestionScreen> {
  final CheckListController checkListController =
      Get.find<CheckListController>();

  // Track selected options for each question
  Map<int, Options> selectedOptions = {};

  // Track which questions have comment boxes open
  Set<int> questionsWithComments = {};

  // Track comment text for each question
  Map<int, TextEditingController> commentControllers = {};

  // Support multiple annotated images per question
  Map<int, List<File>> annotatedImages = {};

  Set<int> expandedQuestions = {};

  // Track questions submitted successfully to hide them from the list
  Set<int> submittedQuestionIds = {};

  // Track questions queued for offline sync (pending)
  Set<int> pendingQuestionIds = {};

  // Track whether any submission occurred to notify parent to refresh
  bool anySubmitted = false;

  String? userRole;

  @override
  void initState() {
    super.initState();
    _fetchUserRole();
    _loadPendingState();
  }

  Future<void> _loadPendingState() async {
    try {
      final ids =
          await checkListController.getPendingQuestionIdsForCurrentUnit();
      if (mounted) {
        setState(() {
          pendingQuestionIds = ids;
        });
      }
    } catch (_) {}
  }

  bool _isQuestionCompleted(Items question) =>
      (question.status ?? '').toLowerCase().trim() == 'completed';

  bool _isQuestionActionable(Items question) {
    final role = (userRole ?? '').trim().toUpperCase();
    if (role.isEmpty || role == 'INITIALIZER' || role == 'INTIALIZER') {
      return false;
    }

    final status = (question.status ?? '').trim().toLowerCase();
    if (status.isEmpty) {
      return role == 'CHECKER' || role == 'MAKER' || role == 'SUPERVISOR';
    }

    switch (role) {
      case 'CHECKER':
        return status == 'pending_for_inspector';
      case 'MAKER':
        return const {
          'pending_for_maker',
          'tetmpory_maker',
          'temporary_maker',
          'rejected_by_checker',
        }.contains(status);
      case 'SUPERVISOR':
        return const {
          'pending_for_supervisor',
          'tetmpory_inspctor',
        }.contains(status);
      default:
        return false;
    }
  }

  Future<void> _bulkSubmitMaker() async {
    final items = widget.items
        .where((q) =>
            q.id != null &&
            !submittedQuestionIds.contains(q.id) &&
            _isQuestionActionable(q))
        .toList();
    if (items.isEmpty) return;

    int totalConsidered = 0;
    int skipped = 0;
    int successCount = 0;

    // One loader for the batch
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    _suppressSingleLoading = true;
    _suppressSnackbars = true;
    try {
      final online = await checkListController.isOnline();
      for (final q in items) {
        // Skip if already pending offline
        if (q.id != null && pendingQuestionIds.contains(q.id)) {
          skipped++;
          continue;
        }
        // Skip if photo required but not provided
        if ((q.photoRequired == true) &&
            !(annotatedImages[q.id]?.isNotEmpty == true)) {
          skipped++;
          continue;
        }

        totalConsidered++;
        final comment = (commentControllers[q.id!]?.text ?? '').trim();
        if (!online) {
          // Avoid double enqueue if already pending in Hive (race-safe)
          if (await checkListController.isQuestionSubmissionPending(q.id!)) {
            setState(() {
              pendingQuestionIds.add(q.id!);
            });
            skipped++;
            continue;
          }
          // Enqueue offline for MAKER
          await checkListController.enqueueQuestionSubmission(
            questionId: q.id!,
            role: 'MAKER',
            comment: comment,
            mediaPaths:
                (annotatedImages[q.id] ?? []).map((f) => f.path).toList(),
          );
          setState(() {
            pendingQuestionIds.add(q.id!);
          });
          successCount++;
        } else {
          await _submitAnswer(
            q.id!,
            comment,
            inspectorPhoto: _getLatestPhoto(q.id!),
          );
          if (submittedQuestionIds.contains(q.id)) {
            successCount++;
          }
        }
      }
    } finally {
      _suppressSingleLoading = false;
      _suppressSnackbars = false;
      Get.back();
    }

    final failed = totalConsidered - successCount;
    final msg =
        'Submit All: $successCount submitted, $failed failed, $skipped skipped';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: TText(msg),
        backgroundColor:
            successCount > 0 && failed == 0 ? Colors.green : Colors.orange,
        duration: const Duration(seconds: 3),
      ),
    );
    setState(() {
      anySubmitted = anySubmitted || successCount > 0;
    });
  }

  // Compress image to be under the specified size (default 4 MB)
  Future<File> _compressImageIfNeeded(
    File file, {
    int maxBytes = 500 * 1024, // 500 KB
  }) async {
    try {
      final originalSize = await file.length();
      if (originalSize <= maxBytes) return file;

      final tempDir = await getTemporaryDirectory();
      File? bestSoFar;

      // Try different resolutions and qualities (more aggressive to avoid 413)
      final widths = <int>[1600, 1280, 1024, 800, 640, 480, 360, 320];
      final qualities = <int>[85, 75, 65, 55, 45, 35, 25, 20, 15, 10, 5];

      for (final w in widths) {
        for (final q in qualities) {
          final targetPath =
              '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}_${w}_${q}.jpg';
          final compressedBytes = await FlutterImageCompress.compressWithFile(
            file.absolute.path,
            quality: q,
            format: CompressFormat.jpeg,
            // Strip EXIF to reduce size
            keepExif: false,
            autoCorrectionAngle: true,
            minWidth: w,
          );
          if (compressedBytes == null) continue;

          final result =
              await File(targetPath).writeAsBytes(compressedBytes, flush: true);
          final size = await result.length();

          // Track the smallest result
          if (bestSoFar == null || size < await bestSoFar.length()) {
            bestSoFar = result;
          }

          if (size <= maxBytes) {
            return result;
          }
        }
      }
      return bestSoFar ?? file;
    } catch (_) {
      return file;
    }
  }

  void _fetchUserRole() async {
    String role = await LocalPreference.getRole();
    setState(() {
      userRole = role;
    });
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase().trim()) {
      case 'completed':
        return Colors.green;
      case 'not_started':
      case 'created':
      case 'tetmpory_maker':
      case 'temporary_maker':
        return Colors.orange;
      case 'pending_for_inspector':
      case 'pending_checker':
      case 'pending_for_maker':
      case 'pending_for_supervisor':
      case 'tetmpory_inspctor':
        return Colors.blue;
      case 'rejected_by_checker':
      case 'rejected_by_supervisor':
        return Colors.red;
      default:
        return ColorConstant.primary;
    }
  }

  Color _getOptionColor(Options option, bool isSelected) {
    if (!isSelected) {
      return ColorConstant.primary.withValues(alpha: 0.1);
    }

    // Color coding based on option choice
    switch (option.choice?.toLowerCase()) {
      case 'p': // Positive/Good
      case 'y':
        return Colors.green;
      case 'n': // Negative/Bad
      case 'f': // Fail
        return Colors.red;
      case 'a': // Average
        return Colors.orange;
      default:
        return ColorConstant.primary;
    }
  }

  Color _getOptionTextColor(Options option, bool isSelected) {
    if (!isSelected) {
      return ColorConstant.grey;
    }

    // Selected option always uses white text/icon for contrast
    return Colors.white;
  }

  Color _getOptionBorderColor(Options option, bool isSelected) {
    if (!isSelected) {
      return ColorConstant.primary.withValues(alpha: 0.3);
    }

    // Border color based on option choice
    switch (option.choice?.toLowerCase()) {
      case 'p': // Positive/Good
      case 'y':
        return Colors.green;
      case 'n': // Negative/Bad
      case 'f': // Fail
        return Colors.red;
      case 'a': // Average
        return Colors.orange;
      default:
        return ColorConstant.primary;
    }
  }

  void _selectOption(int questionId, Options option) {
    setState(() {
      selectedOptions[questionId] = option;
    });
  }

  void _toggleComment(int questionId) {
    setState(() {
      if (questionsWithComments.contains(questionId)) {
        questionsWithComments.remove(questionId);
        commentControllers.remove(questionId)?.dispose();
      } else {
        questionsWithComments.add(questionId);
        commentControllers[questionId] = TextEditingController();
      }
    });
  }

  Future<void> _openCamera(int questionId) async {
    try {
      final capturedImagePath = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(
              title: const TText("Capture Image"),
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
            ),
            body: CameraAwesomeBuilder.awesome(
              saveConfig: SaveConfig.photo(), // Only photo capture mode
              onMediaCaptureEvent: (event) {
                if (event.status == MediaCaptureStatus.success &&
                    event.isPicture) {
                  event.captureRequest.when(
                    single: (single) {
                      final path = single.file?.path;
                      if (path != null) {
                        Navigator.pop(context, path);
                      }
                    },
                    multiple: (_) {},
                  );
                }
              },
            ),
          ),
        ),
      );

      if (capturedImagePath != null && capturedImagePath.isNotEmpty) {
        final annotatedBytes = await Navigator.push<Uint8List>(
          context,
          MaterialPageRoute(
            builder: (_) => PhotoAnnotationScreen(imagePath: capturedImagePath),
          ),
        );

        if (annotatedBytes != null) {
          final tempDir = await getTemporaryDirectory();
          final ts = DateTime.now().microsecondsSinceEpoch;
          final filePath = '${tempDir.path}/q_${questionId}_$ts.png';
          final file = File(filePath)..writeAsBytesSync(annotatedBytes);

          setState(() {
            final list = annotatedImages[questionId] ?? <File>[];
            list.add(file);
            annotatedImages[questionId] = list;
          });
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: TText('Failed to open camera'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  File? _getLatestPhoto(int questionId) {
    final list = annotatedImages[questionId];
    if (list == null || list.isEmpty) return null;
    return list.last;
  }

  Future<void> _submitAnswer(int questionId, String text,
      {File? inspectorPhoto}) async {
    // default single-submit shows loader; can be disabled by wrapper
    bool showLoading = true;
    // detect if this call is being wrapped by bulk submit using an inherited flag
    // We'll override via an optional argument using setState before call
    if (_suppressSingleLoading) showLoading = false;
    if (showLoading) {
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );
    }

    try {
      // If offline, enqueue and mark as pending, do not call API
      if (!await checkListController.isOnline()) {
        // If already pending, just reflect state and exit
        if (await checkListController.isQuestionSubmissionPending(questionId)) {
          if (showLoading) Get.back();
          setState(() {
            pendingQuestionIds.add(questionId);
          });
          return;
        }
        final role = (userRole ?? '').toUpperCase();
        final mediaPaths =
            (annotatedImages[questionId] ?? []).map((f) => f.path).toList();
        await checkListController.enqueueQuestionSubmission(
          questionId: questionId,
          role: role,
          optionId: role == 'MAKER' ? null : selectedOptions[questionId]?.id,
          comment: text,
          mediaPaths: mediaPaths,
        );
        if (showLoading) Get.back();
        setState(() {
          pendingQuestionIds.add(questionId);
        });
        if (!_suppressSnackbars) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: TText('Queued for sync. Will submit when online.'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 2),
            ),
          );
        }
        return;
      }

      bool success = false;
      if (userRole == 'MAKER') {
        // Prepare media: if more than one annotated image, compress and send list
        final files = List<File>.from(annotatedImages[questionId] ?? []);
        if (files.length > 1) {
          final compressedList = <File>[];
          for (final f in files) {
            compressedList
                .add(await _compressImageIfNeeded(f, maxBytes: 200 * 1024));
          }
          success = await checkListController.markAsDoneMaker(
            questionId,
            makerRemarks: text,
            makerMediaList: compressedList,
          );
        } else {
          // Prepare optional media with compression for single case
          File? photoToSend = inspectorPhoto;
          if (inspectorPhoto != null) {
            photoToSend = await _compressImageIfNeeded(
              inspectorPhoto,
              maxBytes: 200 * 1024,
            );
          }
          // Call the mark-as-done-maker API with remark and single media
          success = await checkListController.markAsDoneMaker(
            questionId,
            makerRemarks: text,
            makerMedia: photoToSend,
          );
        }
      } else {
        final selectedOption = selectedOptions[questionId];
        if (selectedOption != null) {
          // For CHECKER/SUPERVISOR: if multiple images present, compress and send list
          final files = List<File>.from(annotatedImages[questionId] ?? []);
          if (files.length > 1) {
            final compressedList = <File>[];
            for (final f in files) {
              compressedList
                  .add(await _compressImageIfNeeded(f, maxBytes: 200 * 1024));
            }
            success = await checkListController.submitAnswer(
              questionId,
              selectedOption.id!,
              text,
              inspectorPhotos: compressedList,
            );
          } else {
            File? photoToSend = inspectorPhoto;
            if (inspectorPhoto != null) {
              // Ensure the image is compressed to <= ~0.9 MB before uploading to avoid 413 from nginx
              photoToSend = await _compressImageIfNeeded(
                inspectorPhoto,
                maxBytes: 200 * 1024,
              );
            }
            // Call the API to submit the answer
            success = await checkListController.submitAnswer(
              questionId,
              selectedOption.id!,
              text,
              inspectorPhoto: photoToSend,
            );
          }
        }
      }

      // Close loading dialog if shown
      if (showLoading) Get.back();

      if (success) {
        // Show success message unless suppressed (bulk)
        if (!_suppressSnackbars) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: TText(userRole == 'MAKER'
                  ? 'Marked as done successfully.'
                  : 'Answer submitted: ${selectedOptions[questionId]?.name ?? ''}'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        }
        // Hide this question and clear local state
        setState(() {
          anySubmitted = true;
          submittedQuestionIds.add(questionId);
          selectedOptions.remove(questionId);
          annotatedImages.remove(questionId);
          questionsWithComments.remove(questionId);
          commentControllers.remove(questionId)?.dispose();
        });
      } else {
        // Show error message unless suppressed (bulk)
        if (!_suppressSnackbars) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: TText(userRole == 'MAKER'
                  ? 'Failed to mark as done. Please try again.'
                  : 'Failed to submit answer. Please try again.'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      // Close loading dialog if shown
      if (showLoading) Get.back();
      // Show error message
      if (!_suppressSnackbars) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: TText('An error occurred. Please try again.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  // Helpers to find Yes/No options
  Options? _findYesOption(List<Options>? options) {
    if (options == null) return null;
    for (final o in options) {
      final name = (o.name ?? '').toLowerCase();
      final choice = (o.choice ?? '').toLowerCase();
      if (name == 'yes' ||
          name.contains('yes') ||
          choice == 'p' ||
          choice == 'y') {
        return o;
      }
    }
    return null;
  }

  Options? _findNoOption(List<Options>? options) {
    if (options == null) return null;
    for (final o in options) {
      final name = (o.name ?? '').toLowerCase();
      final choice = (o.choice ?? '').toLowerCase();
      if (name == 'no' || name.contains('no') || choice == 'n') {
        return o;
      }
    }
    return null;
  }

  bool _suppressSingleLoading = false;
  bool _suppressSnackbars = false;

  Widget _buildMediaGrid(String title, List<String> urls) {
    if (urls.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TText(title, style: _subLabelStyle()),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: urls
              .map((u) => GestureDetector(
                    onTap: () {
                      Get.to(() => PhotoViewScreen(
                          imageUrl: u)); // u is image URL or file path string
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        u,
                        height: 72,
                        width: 72,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Future<void> _bulkSubmit({required bool passAll}) async {
    final items = widget.items
        .where((q) =>
            q.id != null &&
            !submittedQuestionIds.contains(q.id) &&
            _isQuestionActionable(q))
        .toList();
    if (items.isEmpty) return;

    int totalConsidered = 0;
    int skipped = 0;
    int successCount = 0;

    // Show one loader for the whole batch
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    _suppressSingleLoading = true;
    _suppressSnackbars = true;
    try {
      final online = await checkListController.isOnline();
      for (final q in items) {
        final option =
            passAll ? _findYesOption(q.options) : _findNoOption(q.options);
        if (option == null) {
          skipped++;
          continue;
        }
        // Skip if already pending offline
        if (q.id != null && pendingQuestionIds.contains(q.id)) {
          skipped++;
          continue;
        }
        // Skip if photo required but not provided
        if (!passAll &&
            (q.photoRequired == true) &&
            !(annotatedImages[q.id]?.isNotEmpty == true)) {
          skipped++;
          continue;
        }

        totalConsidered++;
        setState(() {
          selectedOptions[q.id!] = option;
        });

        final comment = (commentControllers[q.id!]?.text ?? '').trim();
        if (!online) {
          // Avoid double enqueue if already pending in Hive (race-safe)
          if (await checkListController.isQuestionSubmissionPending(q.id!)) {
            setState(() {
              pendingQuestionIds.add(q.id!);
            });
            skipped++;
            continue;
          }
          // Enqueue offline for CHECKER/SUPERVISOR
          await checkListController.enqueueQuestionSubmission(
            questionId: q.id!,
            role: (userRole ?? '').toUpperCase(),
            optionId: option.id,
            comment: comment,
            mediaPaths:
                (annotatedImages[q.id] ?? []).map((f) => f.path).toList(),
          );
          setState(() {
            pendingQuestionIds.add(q.id!);
          });
          successCount++;
        } else {
          await _submitAnswer(
            q.id!,
            comment,
            inspectorPhoto: _getLatestPhoto(q.id!),
          );
          // If submitted successfully, it will be moved to submittedQuestionIds in _submitAnswer
          if (submittedQuestionIds.contains(q.id)) {
            successCount++;
          }
        }
      }
    } finally {
      _suppressSingleLoading = false;
      _suppressSnackbars = false;
      Get.back();
    }

    final failed = totalConsidered - successCount;
    final msg =
        'Bulk ${passAll ? 'Pass' : 'Fail'}: $successCount submitted, $failed failed, $skipped skipped';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: TText(msg),
        backgroundColor:
            successCount > 0 && failed == 0 ? Colors.green : Colors.orange,
        duration: const Duration(seconds: 3),
      ),
    );
    setState(() {
      anySubmitted = anySubmitted || successCount > 0;
    });
  }

  Widget _buildQuestionCard(Items question, int index) {
    final isCompleted = _isQuestionCompleted(question);
    final isActionable = _isQuestionActionable(question);
    final isPendingOffline = pendingQuestionIds.contains(question.id!);
    final canEdit = isActionable && !isPendingOffline;
    final isOptionSelected =
        canEdit && selectedOptions.containsKey(question.id);
    final selectedOption = selectedOptions[question.id];
    final rawStatus = (question.status ?? '').trim();
    final statusColor = _getStatusColor(rawStatus);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColorConstant.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isOptionSelected
              ? ColorConstant.primary.withValues(alpha: 0.38)
              : const Color(0xFFE6EAF2),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: ColorConstant.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Center(
                  child: TText(
                    '${index + 1}',
                    style: const TextStyle(
                      color: ColorConstant.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: TText(
                    question.title ?? 'N/A',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15.5,
                      color: Color(0xFF0F172A),
                      height: 1.35,
                    ),
                  ),
                ),
              ),
              if (isCompleted) ...[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16A34A).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF16A34A).withValues(alpha: 0.35),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_rounded,
                          size: 13, color: Color(0xFF16A34A)),
                      SizedBox(width: 4),
                      TText(
                        'COMPLETED',
                        style: TextStyle(
                          color: Color(0xFF16A34A),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (!isActionable &&
                  userRole != null &&
                  rawStatus.isNotEmpty) ...[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      TText(
                        rawStatus.replaceAll('_', ' ').toUpperCase(),
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          // Only show options if actionable for current role, not pending offline, and userRole is not 'MAKER'
          if (canEdit &&
              userRole != 'MAKER' &&
              question.options?.isNotEmpty == true) ...[
            const SizedBox(height: 12),
            const TText(
              'Select Option',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10.0,
              runSpacing: 8.0,
              children: question.options!.map((option) {
                final isSelected = selectedOption?.id == option.id;
                return GestureDetector(
                  onTap: () => _selectOption(question.id!, option),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? _getOptionColor(option, true)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? _getOptionBorderColor(option, true)
                            : const Color(0xFFE2E8F0),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isSelected
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 16,
                          color: isSelected
                              ? _getOptionTextColor(option, true)
                              : const Color(0xFF64748B),
                        ),
                        const SizedBox(width: 7),
                        TText(
                          option.name ?? 'Unknown',
                          style: TextStyle(
                            color: isSelected
                                ? _getOptionTextColor(option, true)
                                : const Color(0xFF334155),
                            fontSize: 13.5,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          if (canEdit && questionsWithComments.contains(question.id!)) ...[
            const SizedBox(height: 12),
            TextField(
              controller: commentControllers[question.id!],
              maxLines: 2,
              minLines: 1,
              decoration: InputDecoration(
                hintText: 'Enter your comment here...',
                hintStyle: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF94A3B8),
                ),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: ColorConstant.primary, width: 1.5),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              ),
              style: const TextStyle(fontSize: 13.5, color: Color(0xFF0F172A)),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              // Comment icon
              if (canEdit)
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _toggleComment(question.id!),
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: questionsWithComments.contains(question.id!)
                          ? ColorConstant.primary.withValues(alpha: 0.12)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: questionsWithComments.contains(question.id!)
                            ? ColorConstant.primary.withValues(alpha: 0.35)
                            : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Icon(
                      questionsWithComments.contains(question.id!)
                          ? Icons.comment_rounded
                          : Icons.comment_outlined,
                      size: 18,
                      color: questionsWithComments.contains(question.id!)
                          ? ColorConstant.primary
                          : const Color(0xFF475569),
                    ),
                  ),
                ),
              if (canEdit) const SizedBox(width: 10),
              // Camera icon
              if (canEdit)
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _openCamera(question.id!),
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: (annotatedImages[question.id]?.isNotEmpty ?? false)
                          ? ColorConstant.primary.withValues(alpha: 0.12)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color:
                            (annotatedImages[question.id]?.isNotEmpty ?? false)
                                ? ColorConstant.primary.withValues(alpha: 0.35)
                                : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.camera_alt_outlined,
                          size: 18,
                          color: (annotatedImages[question.id]?.isNotEmpty ??
                                  false)
                              ? ColorConstant.primary
                              : const Color(0xFF475569),
                        ),
                        if ((annotatedImages[question.id]?.isNotEmpty ??
                            false)) ...[
                          const SizedBox(width: 4),
                          TText(
                            '${annotatedImages[question.id]!.length}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: ColorConstant.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              const Spacer(),
              // View more link
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  setState(() {
                    if (expandedQuestions.contains(question.id)) {
                      expandedQuestions.remove(question.id);
                    } else {
                      expandedQuestions.add(question.id!);
                    }
                  });
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: ColorConstant.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TText(
                        expandedQuestions.contains(question.id)
                            ? 'View Less'
                            : 'View More',
                        style: const TextStyle(
                          color: ColorConstant.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        expandedQuestions.contains(question.id)
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: ColorConstant.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (pendingQuestionIds.contains(question.id!)) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.sync, color: Colors.orange, size: 16),
                  SizedBox(width: 8),
                  TText('Pending (will sync online)',
                      style: TextStyle(
                          color: Colors.orange, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
          if (canEdit && question.photoRequired == true) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.camera_alt, size: 14, color: Colors.orange),
                  const SizedBox(width: 4),
                  TText(
                    'Photo Required',
                    style: TextStyle(
                      color: Colors.orange,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Thumbnails for multiple annotated images
          if ((annotatedImages[question.id]?.isNotEmpty ?? false)) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (int i = 0;
                    i < (annotatedImages[question.id]?.length ?? 0);
                    i++)
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          annotatedImages[question.id]![i],
                          height: 72,
                          width: 72,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        right: -8,
                        top: -8,
                        child: IconButton(
                          icon: const Icon(Icons.cancel,
                              size: 18, color: Colors.red),
                          onPressed: () {
                            setState(() {
                              try {
                                annotatedImages[question.id]![i].deleteSync();
                              } catch (_) {}
                              annotatedImages[question.id]!.removeAt(i);
                              if (annotatedImages[question.id]!.isEmpty) {
                                annotatedImages.remove(question.id);
                              }
                            });
                          },
                        ),
                      ),
                    ],
                  )
              ],
            ),
          ],

          if (expandedQuestions.contains(question.id) &&
              question.submissions != null &&
              question.submissions!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: question.submissions!.map((submission) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (submission.makerMedia != null) ...[
                        TText('Maker Photo:', style: _subLabelStyle()),
                        const SizedBox(height: 4),
                        GestureDetector(
                            onTap: () {
                              Get.to(() => PhotoViewScreen(
                                  imageUrl: submission.makerMedia));
                            },
                            child: Image.network(submission.makerMedia,
                                height: 100, fit: BoxFit.cover)),
                        const SizedBox(height: 8),
                      ],
                      if (submission.reviewerPhoto != null) ...[
                        TText('Supervisor Photo:', style: _subLabelStyle()),
                        const SizedBox(height: 4),
                        GestureDetector(
                            onTap: () {
                              Get.to(() => PhotoViewScreen(
                                  imageUrl: submission.reviewerPhoto));
                            },
                            child: Image.network(submission.reviewerPhoto,
                                height: 100, fit: BoxFit.cover)),
                        const SizedBox(height: 8),
                      ],
                      if (submission.inspectorPhoto != null) ...[
                        TText('Checker Photo:', style: _subLabelStyle()),
                        const SizedBox(height: 4),
                        GestureDetector(
                            onTap: () {
                              Get.to(() => PhotoViewScreen(
                                  imageUrl: submission.inspectorPhoto));
                            },
                            child: Image.network(submission.inspectorPhoto,
                                height: 100, fit: BoxFit.cover)),
                        const SizedBox(height: 8),
                      ],
                      if (submission.sendMakerMediaMulti != null &&
                          submission.sendMakerMediaMulti!.isNotEmpty)
                        _buildMediaGrid(
                            'Maker Photos:', submission.sendMakerMediaMulti!),
                      if (submission.sendSupervisorMediaMulti != null &&
                          submission.sendSupervisorMediaMulti!.isNotEmpty)
                        _buildMediaGrid('Supervisor Photos:',
                            submission.sendSupervisorMediaMulti!),
                      if (submission.sendCheckerMediaMulti != null &&
                          submission.sendCheckerMediaMulti!.isNotEmpty)
                        _buildMediaGrid('Checker Photos:',
                            submission.sendCheckerMediaMulti!),
                      _buildSubmissionRow(
                          'Attempts:', submission.attempts?.toString()),
                      _buildSubmissionRow('Status:', submission.status),
                      if (submission.makerRemarks != null &&
                          submission.makerRemarks!.isNotEmpty)
                        _buildSubmissionRow(
                            'Maker Remarks:', submission.makerRemarks),
                      if (submission.supervisorRemarks != null &&
                          submission.supervisorRemarks!.isNotEmpty)
                        _buildSubmissionRow('Supervisor Remarks:',
                            submission.supervisorRemarks),
                      if (submission.checkerRemarks != null &&
                          submission.checkerRemarks!.isNotEmpty)
                        _buildSubmissionRow(
                            'Checker Remarks:', submission.checkerRemarks),
                      if (submission.remarks != null)
                        _buildSubmissionRow('Remarks:', submission.remarks),
                      if (submission.createdAt != null)
                        _buildSubmissionRow('Submitted At:',
                            _formatDate(submission.createdAt!)),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],

          // Show submit button: always for MAKER, for others only if an option is selected
          if (canEdit && ((userRole == 'MAKER') || isOptionSelected)) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Validation: comment required
                  final comment =
                      (commentControllers[question.id]?.text ?? '').trim();
                  // if (comment.isEmpty) {
                  //   ScaffoldMessenger.of(context).showSnackBar(
                  //     const SnackBar(
                  //       content: TText('Comment is required'),
                  //       backgroundColor: Colors.red,
                  //     ),
                  //   );
                  //   return;
                  // }

                  // Photo validation logic
                  if (question.photoRequired == true &&
                      !(annotatedImages[question.id]?.isNotEmpty == true)) {
                    if (userRole == 'MAKER') {
                      // For MAKER: always require photo if photoRequired is true
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: TText('Photo is required'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    } else {
                      // For CHECKER/SUPERVISOR: only require photo if answer is negative
                      final selectedOpt = selectedOptions[question.id];
                      final isNegativeAnswer = selectedOpt != null &&
                          ((selectedOpt.choice ?? '').toLowerCase() == 'n');

                      if (isNegativeAnswer) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: TText('Photo is required'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }
                    }
                  }

                  _submitAnswer(
                    question.id!,
                    comment,
                    inspectorPhoto: _getLatestPhoto(question.id!),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConstant.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const TText(
                  'Submit Answer',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  TextStyle _subLabelStyle() => const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 13,
      );

  Widget _buildSubmissionRow(String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TText('$label ',
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          Expanded(
            child: TText(value, style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr).toLocal();
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute}';
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Build a filtered list excluding already submitted questions
    final visibleItems = widget.items
        .where((q) => q.id != null && !submittedQuestionIds.contains(q.id))
        .toList();

    return WillPopScope(
      onWillPop: () async {
        // Return whether a refresh is needed to the previous screen
        Get.back(result: anySubmitted);
        return false; // prevent default pop since we handled it
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FB),
        appBar: CustomAppBar(title: "Questions"),
        body: visibleItems.isEmpty
            ? SafeArea(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: ColorConstant.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.question_answer,
                          size: 48,
                          color: ColorConstant.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const TText(
                        'No Questions Available',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TText(
                        'No questions found for this checklist.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: ColorConstant.grey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : SafeArea(
                child: Column(
                  children: [
                    Container(
                      color: ColorConstant.white,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 3.5,
                                height: 15,
                                decoration: BoxDecoration(
                                  color: ColorConstant.primary,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 8),
                              TText(
                                '${visibleItems.length} Questions',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                          if (visibleItems.any(_isQuestionActionable)) ...[
                            const SizedBox(height: 10),
                            if (userRole != 'MAKER')
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () =>
                                          _bulkSubmit(passAll: true),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF16A34A),
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 11),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      icon: const Icon(
                                          Icons.check_circle_rounded,
                                          size: 18),
                                      label: const TText(
                                        'Pass All',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () =>
                                          _bulkSubmit(passAll: false),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFFDC2626),
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 11),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      icon: const Icon(Icons.cancel_rounded,
                                          size: 18),
                                      label: const TText(
                                        'Fail All',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            else
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: _bulkSubmitMaker,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: ColorConstant.primary,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: const Icon(Icons.publish_rounded,
                                      size: 18),
                                  label: const TText(
                                    'Done All',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFE2E8F0)),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        itemCount: visibleItems.length,
                        itemBuilder: (context, index) =>
                            _buildQuestionCard(visibleItems[index], index),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  @override
  void dispose() {
    // Dispose all text controllers
    for (var controller in commentControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
}
