// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/checklist/controller/check_list_controller.dart';
import 'package:konstruct/src/checklist/controller/sync_pending_checklist_controller.dart';
import '../../../widget/custom_text_t.dart';

class SyncPendingChecklistScreen extends StatefulWidget {
  SyncPendingChecklistScreen({super.key});

  @override
  State<SyncPendingChecklistScreen> createState() =>
      _SyncPendingChecklistScreenState();
}

class _SyncPendingChecklistScreenState
    extends State<SyncPendingChecklistScreen> {
  final SyncPendingChecklistController controller =
      Get.put(SyncPendingChecklistController());
  bool? _isInitializer;

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    final clc = Get.isRegistered<CheckListController>()
        ? Get.find<CheckListController>()
        : Get.put(CheckListController());
    final isInit = await clc.isInitializerUser();
    if (mounted) setState(() => _isInitializer = isInit);
  }

  Widget _buildPendingChecklistCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ColorConstant.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[300]!),
        boxShadow: [
          BoxShadow(
            color: ColorConstant.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TText(
            'Pending Checklist Initializations',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: ColorConstant.black,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ColorConstant.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ColorConstant.blue, width: 2),
            ),
            child: Column(
              children: [
                const TText(
                  'Pending Checklist Inits',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.grey,
                  ),
                ),
                const SizedBox(height: 8),
                Obx(() => TText(
                      '${controller.pendingChecklistInits.value}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: ColorConstant.black,
                      ),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Obx(() {
            final syncing = controller.syncingInits.value;
            final total = controller.initsTotal.value;
            final processed = controller.initsProcessed.value;
            final success = controller.initsSuccess.value;
            final fail = controller.initsFail.value;
            final hasItems =
                controller.pendingChecklistInits.value > 0 || total > 0;
            final progress =
                (total > 0) ? (processed / total).clamp(0.0, 1.0) : 0.0;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (syncing) ...[
                  LinearProgressIndicator(
                    value: progress.isNaN ? null : progress,
                    minHeight: 8,
                    color: ColorConstant.primary,
                    backgroundColor: ColorConstant.grey.withValues(alpha: 0.2),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      TText('${(progress * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(width: 12),
                      TText('Success: $success'),
                      const SizedBox(width: 12),
                      TText('Failed: $fail'),
                    ],
                  ),
                  const SizedBox(height: 8),
                ] else if (total > 0 && processed == total) ...[
                  Row(
                    children: [
                      TText('Completed • Success: $success, Failed: $fail',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      const Spacer(),
                      if (fail > 0)
                        TextButton(
                          onPressed: controller.syncPendingInitializations,
                          child: const TText('Retry failed'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: (!syncing && hasItems)
                        ? controller.syncPendingInitializations
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorConstant.primary,
                      disabledBackgroundColor:
                          ColorConstant.grey.withValues(alpha: 0.3),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.sync, color: Colors.white, size: 18),
                    label: TText(
                      syncing ? 'Syncing...' : 'Sync Pending',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600),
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

  Widget _buildPendingQuestionsCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ColorConstant.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[300]!),
        boxShadow: [
          BoxShadow(
            color: ColorConstant.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TText(
            'Pending Question Submissions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: ColorConstant.black,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ColorConstant.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ColorConstant.blue, width: 2),
            ),
            child: Column(
              children: [
                const TText(
                  'Pending Questions',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.grey,
                  ),
                ),
                const SizedBox(height: 8),
                Obx(() => TText(
                      '${controller.pendingQuestions.value}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: ColorConstant.black,
                      ),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Obx(() {
            final syncing = controller.syncingQuestions.value;
            final total = controller.quesTotal.value;
            final processed = controller.quesProcessed.value;
            final success = controller.quesSuccess.value;
            final fail = controller.quesFail.value;
            final hasItems = controller.pendingQuestions.value > 0 || total > 0;
            final progress =
                (total > 0) ? (processed / total).clamp(0.0, 1.0) : 0.0;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (syncing) ...[
                  LinearProgressIndicator(
                    value: progress.isNaN ? null : progress,
                    minHeight: 8,
                    color: ColorConstant.primary,
                    backgroundColor: ColorConstant.grey.withValues(alpha: 0.2),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      TText('${(progress * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(width: 12),
                      TText('Success: $success'),
                      const SizedBox(width: 12),
                      TText('Failed: $fail'),
                    ],
                  ),
                  const SizedBox(height: 8),
                ] else if (total > 0 && processed == total) ...[
                  Row(
                    children: [
                      TText('Completed • Success: $success, Failed: $fail',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      const Spacer(),
                      if (fail > 0)
                        TextButton(
                          onPressed: controller.syncPendingQuestions,
                          child: const TText('Retry failed'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: (!syncing && hasItems)
                        ? controller.syncPendingQuestions
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorConstant.primary,
                      disabledBackgroundColor:
                          ColorConstant.grey.withValues(alpha: 0.3),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.sync, color: Colors.white, size: 18),
                    label: TText(
                      syncing ? 'Syncing...' : 'Sync Questions',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600),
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: ColorConstant.green.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_outline,
              color: ColorConstant.green,
              size: 48,
            ),
          ),
          const SizedBox(height: 16),
          const TText(
            'No Pending Checklists',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: ColorConstant.black,
            ),
          ),
          const SizedBox(height: 8),
          TText(
            'All checklists are synchronized',
            style: TextStyle(
              fontSize: 14,
              color: ColorConstant.grey,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return controller.handleBackPress();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: ColorConstant.white,
          elevation: 0,
          leading: IconButton(
            onPressed: () {
              if (controller.handleBackPress()) {
                Get.back();
              }
            },
            icon: const Icon(Icons.arrow_back, color: ColorConstant.black),
          ),
          title: const TText(
            'Pending Checklists',
            style: TextStyle(
              color: ColorConstant.black,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              onPressed: controller.refreshPendingChecklistCount,
              icon: const Icon(Icons.refresh, color: ColorConstant.black),
            ),
          ],
        ),
        body: Container(
          color: Colors.grey[50],
          child: _isInitializer == null
              ? const Center(child: CircularProgressIndicator())
              : Obx(() {
                  final showInitCard = _isInitializer == true &&
                      controller.pendingChecklistInits.value >= 0;
                  final showQuestionCard = _isInitializer == false &&
                      controller.pendingQuestions.value >= 0;

                  // Determine if there is anything to show for this role
                  final hasAny = (_isInitializer == true
                      ? controller.pendingChecklistInits.value > 0
                      : controller.pendingQuestions.value > 0);

                  if (!hasAny) {
                    return _buildEmptyState();
                  }

                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        if (showInitCard) _buildPendingChecklistCard(),
                        if (showQuestionCard) _buildPendingQuestionsCard(),
                      ],
                    ),
                  );
                }),
        ),
      ),
    );
  }
}
