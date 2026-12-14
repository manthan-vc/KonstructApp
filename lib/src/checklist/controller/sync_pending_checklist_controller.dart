// Package imports:
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/src/checklist/controller/check_list_controller.dart';

class SyncPendingChecklistController extends GetxController {
  var pendingChecklistInits = 0.obs;
  var pendingQuestions = 0.obs;

  // Initialization sync progress
  var syncingInits = false.obs;
  var initsProcessed = 0.obs;
  var initsTotal = 0.obs;
  var initsSuccess = 0.obs;
  var initsFail = 0.obs;

  // Question sync progress
  var syncingQuestions = false.obs;
  var quesProcessed = 0.obs;
  var quesTotal = 0.obs;
  var quesSuccess = 0.obs;
  var quesFail = 0.obs;

  // Batch processing configuration
  static const int BATCH_SIZE = 10; // Process 10 requests concurrently
  static const int MAX_RETRIES = 2; // Retry failed requests twice

  // Check if any sync is in progress
  bool get isSyncing => syncingInits.value || syncingQuestions.value;

  @override
  void onInit() {
    super.onInit();
    _loadCounts();
  }

  // Optimized batch sync for pending questions
  Future<void> syncPendingQuestions() async {
    final clc = Get.isRegistered<CheckListController>()
        ? Get.find<CheckListController>()
        : Get.put(CheckListController());

    final online = await clc.isOnline();
    if (!online) {
      Fluttertoast.showToast(msg: 'Please connect to the internet to sync.');
      return;
    }

    syncingQuestions.value = true;
    quesProcessed.value = 0;
    quesSuccess.value = 0;
    quesFail.value = 0;

    try {
      // Get all pending questions
      final allPending = await clc.getAllPendingQuestionSubmissions();
      quesTotal.value = allPending.length;

      if (allPending.isEmpty) {
        Fluttertoast.showToast(msg: 'No pending questions to sync');
        syncingQuestions.value = false;
        return;
      }

      final successfulIds = <int>{};

      // Process in batches
      for (int i = 0; i < allPending.length; i += BATCH_SIZE) {
        final batch = allPending.skip(i).take(BATCH_SIZE).toList();

        // Process batch in parallel
        final results = await Future.wait(
          batch.map((item) async {
            final qid = item['questionId'] as int?;
            final success = await _submitQuestionWithRetry(clc, item);
            if (success && qid != null) {
              successfulIds.add(qid);
            }
            return success;
          }),
          eagerError: false, // Don't stop on first error
        );

        // Update progress
        for (var success in results) {
          quesProcessed.value++;
          if (success) {
            quesSuccess.value++;
          } else {
            quesFail.value++;
          }
        }
      }

      // Cleanup successful submissions
      if (quesSuccess.value > 0) {
        await clc.purgeAllPendingQuestionSubmissions();
      }

      await _loadCounts();
      Fluttertoast.showToast(
        msg:
            'Questions: ${quesSuccess.value} submitted, ${quesFail.value} failed',
        toastLength: Toast.LENGTH_LONG,
      );
    } catch (e) {
      Fluttertoast.showToast(msg: 'Sync error: $e');
    } finally {
      syncingQuestions.value = false;
    }
  }

  // Submit single question with retry logic
  Future<bool> _submitQuestionWithRetry(
    CheckListController clc,
    Map<String, dynamic> questionItem,
  ) async {
    for (int attempt = 0; attempt <= MAX_RETRIES; attempt++) {
      try {
        await clc.submitSingleQuestionSubmission(questionItem);
        return true;
      } catch (e) {
        if (attempt == MAX_RETRIES) {
          return false;
        }
        // Small delay before retry
        await Future.delayed(Duration(milliseconds: 200));
      }
    }
    return false;
  }

  // Optimized batch sync for pending initializations
  Future<void> syncPendingInitializations() async {
    final clc = Get.isRegistered<CheckListController>()
        ? Get.find<CheckListController>()
        : Get.put(CheckListController());

    final online = await clc.isOnline();
    if (!online) {
      Fluttertoast.showToast(msg: 'Please connect to the internet to sync.');
      return;
    }

    syncingInits.value = true;
    initsProcessed.value = 0;
    initsSuccess.value = 0;
    initsFail.value = 0;

    try {
      // Get all pending initializations
      final allPending = await clc.getAllPendingInitializations();
      initsTotal.value = allPending.length;

      if (allPending.isEmpty) {
        Fluttertoast.showToast(msg: 'No pending initializations to sync');
        syncingInits.value = false;
        return;
      }

      final successfulIds = <int>{};

      // Process in batches
      for (int i = 0; i < allPending.length; i += BATCH_SIZE) {
        final batch = allPending.skip(i).take(BATCH_SIZE).toList();

        // Process batch in parallel
        final results = await Future.wait(
          batch.map((item) async {
            final checklistId = item['checklistId'] as int?;
            final success = await _submitInitializationWithRetry(clc, item);
            if (success && checklistId != null) {
              successfulIds.add(checklistId);
            }
            return success;
          }),
          eagerError: false,
        );

        // Update progress
        for (var success in results) {
          initsProcessed.value++;
          if (success) {
            initsSuccess.value++;
          } else {
            initsFail.value++;
          }
        }
      }

      // Cleanup successful submissions
      if (initsSuccess.value > 0) {
        await clc.purgeAllPendingInitializations();
      }

      await _loadCounts();
      Fluttertoast.showToast(
        msg: 'Initialized: ${initsSuccess.value}, Failed: ${initsFail.value}',
        toastLength: Toast.LENGTH_LONG,
      );
    } catch (e) {
      Fluttertoast.showToast(msg: 'Sync error: $e');
    } finally {
      syncingInits.value = false;
    }
  }

  // Submit single initialization with retry logic
  Future<bool> _submitInitializationWithRetry(
    CheckListController clc,
    Map<String, dynamic> initItem,
  ) async {
    for (int attempt = 0; attempt <= MAX_RETRIES; attempt++) {
      try {
        await clc.submitSingleInitialization(initItem);
        return true;
      } catch (e) {
        if (attempt == MAX_RETRIES) {
          return false;
        }
        await Future.delayed(Duration(milliseconds: 200));
      }
    }
    return false;
  }

  Future<void> _loadCounts() async {
    try {
      final clc = Get.isRegistered<CheckListController>()
          ? Get.find<CheckListController>()
          : Get.put(CheckListController());
      final initCount = await clc.getTotalPendingInitializations();
      final quesCount = await clc.getTotalPendingQuestionSubmissions();
      pendingChecklistInits.value = initCount;
      pendingQuestions.value = quesCount;
    } catch (_) {
      pendingChecklistInits.value = 0;
      pendingQuestions.value = 0;
    }
  }

  Future<void> refreshPendingChecklistCount() async {
    await _loadCounts();
  }

  // Handle back button press
  bool handleBackPress() {
    if (isSyncing) {
      Fluttertoast.showToast(
        msg:
            'Sync in progress! Please wait, leaving now will cause submission to fail.',
        toastLength: Toast.LENGTH_LONG,
      );
      return false; // Prevent navigation
    }
    return true; // Allow navigation
  }
}
