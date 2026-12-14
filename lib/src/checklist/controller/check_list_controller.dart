// Dart imports:
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

// Project imports:
import 'package:konstruct/apiservices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/checklist/model/checklist_status_model.dart';
import 'package:konstruct/src/checklist/model/init_context_model.dart';
import 'package:konstruct/src/checklist/model/rooms_model.dart';
import 'package:konstruct/src/checklist/screen/checklist_question_screen.dart';
import 'package:konstruct/widget/toast_dialog.dart';
import '../../../apiservices/api_services.dart';
import '../model/checklist_model_intializer.dart';

import 'package:konstruct/src/checklist/model/check_list_model_csm.dart'
    as regular;
import 'package:konstruct/src/checklist/model/checklist_model_intializer.dart'
    as intializer;


class CheckListController extends GetxController {
  var checkListData = <regular.Results>[].obs;
  var availableToMeData = <regular.Results>[].obs;
  var roomTypeList = <RoomsModel>[].obs;
  var question = [].obs;
  var checkListStatus = Rxn<ChecklistStatusModel>();
  var userGeneratedChecklists = <dynamic>[].obs;
  var trackedChecklists = <dynamic>[].obs;

  // Currently selected room tab per primary tab (for pre-filling AddChecklistScreen)
  var activeAvailableRoomId = Rxn<int>();
  var activeAvailableRoomName = RxnString();
  var activeAssignedRoomId = Rxn<int>();
  var activeAssignedRoomName = RxnString();

  RxBool isLoading = false.obs;
  RxBool isLoadingAvailable = false.obs;
  RxBool isLoadingMoreAssigned = false.obs;
  RxBool isLoadingMoreAvailable = false.obs;
  RxBool isInitialized = false.obs;

  RxString errorMessage = ''.obs;
  RxString errorMessageAvailable = ''.obs;

  String? projectId;
  String? phaseIDv;
  String? towerIDv;
  String? buildingIDv;
  String? levelIDv;
  String? flatId;
  bool isIntializerUser = false;
  String? _currentKey;
  static const String _pendingInitBox = 'pendingInitBox';
  static const String _pendingQuestionBox = 'pendingQuestionSubmissions';

  // ===== Offline download progress (per unit) =====
  final RxMap<String, double> unitDownloadProgress =
      <String, double>{}.obs; // key => 0..1
  final RxSet<String> unitDownloading =
      <String>{}.obs; // keys currently downloading
  final RxSet<String> unitDownloaded =
      <String>{}.obs; // keys verified as cached

  // Pagination next URLs (server provides full URLs)
  String? _nextAssignedUrl;
  String? _nextAvailableUrl;

  @override
  void onInit() {
    super.onInit();
    _loadOfflineRoomTypes(); // Load room types from cache if available
  }

  // Prefetch all assigned pages for the current unit and update cache after each page
  Future<void> _prefetchAllAssignedAndCache(
      String projectId, String flatId) async {
    int guard = 0; // prevent infinite loops
    while (_nextAssignedUrl != null &&
        _nextAssignedUrl!.isNotEmpty &&
        guard < 100) {
      guard++;
      log('Prefetch assigned page $guard -> $_nextAssignedUrl');
      await loadMoreAssigned();
      await _cacheAssignedChecklists(projectId, flatId);
      log('After assigned page $guard: rooms=${checkListData.length}');
      // If no more pages, break naturally
    }
    // Final cache to ensure latest merge persisted
    await _cacheAssignedChecklists(projectId, flatId);
  }

  // Prefetch all available pages for the current unit and update cache after each page
  Future<void> _prefetchAllAvailableAndCache(
      String projectId, String flatId) async {
    int guard = 0; // prevent infinite loops
    while (_nextAvailableUrl != null &&
        _nextAvailableUrl!.isNotEmpty &&
        guard < 100) {
      guard++;
      log('Prefetch available page $guard -> $_nextAvailableUrl');
      await loadMoreAvailable();
      await _cacheAvailableChecklists(projectId, flatId);
      log('After available page $guard: rooms=${availableToMeData.length}');
    }
    // Final cache to ensure latest merge persisted
    await _cacheAvailableChecklists(projectId, flatId);
  }

  // Public method to prefetch all remaining assigned pages (for Initialize All feature)
  Future<void> prefetchAllAssignedPages() async {
    int guard = 0;
    while (_nextAssignedUrl != null &&
        _nextAssignedUrl!.isNotEmpty &&
        guard < 100) {
      guard++;
      log('Prefetching assigned page $guard for Initialize All');
      await loadMoreAssigned();
      // Small delay to avoid overwhelming the server
      await Future.delayed(const Duration(milliseconds: 100));
    }
    log('Prefetched all assigned pages. Total rooms: ${checkListData.length}');
  }

  // Sync pending questions with progress callback
  Future<void> syncPendingQuestionSubmissionsWithProgress(
      void Function(int processed, int total, int success, int fail)
          onProgress) async {
    int success = 0;
    int fail = 0;
    final clearedKeys = <String>{};
    final online = await isOnline();
    final pending = await getAllPendingQuestionSubmissions();
    final total = pending.length;
    if (!online || total == 0) {
      onProgress(0, total, 0, 0);
      return;
    }
    int processed = 0;
    for (final entry in pending) {
      try {
        final qid = entry['questionId'] as int?;
        final role = (entry['role']?.toString() ?? '').toUpperCase();
        final optionId = entry['optionId'] as int?;
        final comment = entry['comment']?.toString();
        final proj = entry['projectId']?.toString();
        final flat = entry['flatId']?.toString();
        final rawMediaPaths =
            (entry['mediaPaths'] as List?)?.cast<String>() ?? <String>[];
        // Filter only existing files and compress before upload
        final existingFiles = <File>[];
        for (final p in rawMediaPaths) {
          final f = File(p);
          if (await f.exists()) {
            existingFiles
                .add(await _compressFileIfNeeded(f, maxBytes: 200 * 1024));
          }
        }
        bool ok = false;
        if (qid != null) {
          if (role == 'MAKER') {
            if (existingFiles.length > 1) {
              ok = await markAsDoneMaker(qid,
                  makerRemarks: comment, makerMediaList: existingFiles);
            } else {
              File? single;
              if (existingFiles.isNotEmpty) single = existingFiles.last;
              ok = await markAsDoneMaker(qid,
                  makerRemarks: comment, makerMedia: single);
            }
          } else {
            if (optionId != null) {
              if (existingFiles.length > 1) {
                ok = await submitAnswer(qid, optionId, comment ?? '',
                    inspectorPhotos: existingFiles);
              } else {
                File? single;
                if (existingFiles.isNotEmpty) single = existingFiles.last;
                ok = await submitAnswer(qid, optionId, comment ?? '',
                    inspectorPhoto: single);
              }
            }
          }
        }
        if (ok) {
          success++;
          await removePendingQuestionSubmission(qid ?? -1,
              projectIdOverride: proj, flatIdOverride: flat);
          try {
            await _cleanupFiles(rawMediaPaths);
          } catch (_) {}
          if (proj != null &&
              proj.isNotEmpty &&
              flat != null &&
              flat.isNotEmpty) {
            final key = '${proj}_${flat}';
            if (!clearedKeys.contains(key)) {
              try {
                await clearChecklistCacheFor(proj, flat);
              } catch (_) {}
              clearedKeys.add(key);
            }
          }
        } else {
          fail++;
        }
      } catch (_) {
        fail++;
      } finally {
        processed++;
        onProgress(processed, total, success, fail);
      }
    }
  }

  // Sync pending initializations with progress callback
  Future<void> syncPendingInitializationsWithProgress(
      void Function(int processed, int total, int success, int fail)
          onProgress) async {
    final online = await isOnline();
    final pending = await getAllPendingInitializations();
    final total = pending.length;
    if (!online || total == 0) {
      onProgress(0, total, 0, 0);
      return;
    }
    int processed = 0;
    int success = 0;
    int fail = 0;
    for (final entry in pending) {
      try {
        final checklistId = entry['checklistId'] as int?;
        final proj = entry['projectId']?.toString();
        final flat = entry['flatId']?.toString();
        bool ok = false;
        if (checklistId != null) {
          ok = await startChecklist(checklistId);
        }
        if (ok) {
          success++;
          await markPendingInitializationSynced(checklistId ?? -1,
              projectIdOverride: proj, flatIdOverride: flat);
          if (proj != null &&
              proj.isNotEmpty &&
              flat != null &&
              flat.isNotEmpty) {
            try {
              await clearChecklistCacheFor(proj, flat);
            } catch (_) {}
          }
        } else {
          fail++;
        }
      } catch (_) {
        fail++;
      } finally {
        processed++;
        onProgress(processed, total, success, fail);
      }
    }
  }

  String unitKey(String projectId, String flatId) => '${projectId}_${flatId}';

  Future<bool> isUnitCached(String projectId, String flatId) async {
    try {
      final key = unitKey(projectId, flatId);
      final assigned = await Hive.openBox('assignedChecklistsBox');
      final available = await Hive.openBox('availableChecklistsBox');
      bool ok = false;
      if (assigned.containsKey(key)) {
        final raw = assigned.get(key);
        if (raw is Map &&
            (raw['data'] is List) &&
            (raw['data'] as List).isNotEmpty) ok = true;
      }
      if (!ok && available.containsKey(key)) {
        final raw = available.get(key);
        if (raw is Map &&
            (raw['data'] is List) &&
            (raw['data'] as List).isNotEmpty) ok = true;
      }
      if (ok) unitDownloaded.add(key);
      return ok;
    } catch (_) {
      return false;
    }
  }

  Future<void> downloadUnitForOffline(String projectId, String flatId,
      String phaseID, String towerID, String levelID) async {
    final key = unitKey(projectId, flatId);
    if (unitDownloading.contains(key)) return; // already running
    unitDownloading.add(key);
    unitDownloadProgress[key] = 0.02;
    try {
      final online = await isOnline();
      if (!online) {
        // stop early
        unitDownloading.remove(key);
        unitDownloadProgress.remove(key);
        return;
      }

      // Ensure room types are loaded and cached for offline tabs rendering
      if (roomTypeList.isEmpty) {
        unitDownloadProgress[key] = 0.06;
        await fetchRoomType();
      }

      // Clear existing cache to ensure fresh
      unitDownloadProgress[key] = 0.08;
      await clearChecklistCacheFor(projectId, flatId);

      // Role
      unitDownloadProgress[key] = 0.12;
      final initUser = await isInitializerUser();

      // Fetch assigned
      unitDownloadProgress[key] = 0.35;
      if (initUser) {
        await fetchCheckListIntializer(
            projectId, flatId, phaseID, levelID, towerID);
      } else {
        await fetchCheckList(projectId, flatId, phaseID, levelID, towerID);
      }

      // Prefetch all remaining assigned pages and cache
      unitDownloadProgress[key] = 0.5;
      await _prefetchAllAssignedAndCache(projectId, flatId);

      // Fetch available
      unitDownloadProgress[key] = 0.7;
      if (initUser) {
        await fetchAvailableToMeIntializer(
            projectId, flatId, phaseID, levelID, towerID);
      } else {
        await fetchAvailableToMe(projectId, flatId, phaseID, levelID, towerID);
      }

      // Prefetch all remaining available pages and cache
      unitDownloadProgress[key] = 0.85;
      await _prefetchAllAvailableAndCache(projectId, flatId);

      // Verify cache
      final ok = await isUnitCached(projectId, flatId);
      unitDownloadProgress[key] = ok ? 1.0 : 0.0;
      if (!ok) {
        showToastDialog(msg: "No Checklist Available");
      }
      if (ok) unitDownloaded.add(key);
    } catch (e) {
      log('downloadUnitForOffline error: $e');
    } finally {
      unitDownloading.remove(key);
      // keep progress at 1.0 if completed, else remove to reset UI
      if ((unitDownloadProgress[key] ?? 0) < 1.0) {
        unitDownloadProgress.remove(key);
      }
    }
  }

  // Check if a specific question is already queued as pending for current/specified unit
  Future<bool> isQuestionSubmissionPending(int questionId,
      {String? projectIdOverride, String? flatIdOverride}) async {
    try {
      final box = await Hive.openBox(_pendingQuestionBox);
      final key = _composePendingKey(
          questionId, projectIdOverride ?? projectId, flatIdOverride ?? flatId);
      return box.containsKey(key);
    } catch (_) {
      return false;
    }
  }

  // Get all pending question IDs for the current project/flat
  Future<Set<int>> getPendingQuestionIdsForCurrentUnit() async {
    final ids = <int>{};
    try {
      final box = await Hive.openBox(_pendingQuestionBox);
      for (final k in box.keys) {
        final v = box.get(k);
        if (v is Map) {
          final map = Map<String, dynamic>.from(v as Map);
          if (map['projectId']?.toString() == (projectId ?? '') &&
              map['flatId']?.toString() == (flatId ?? '')) {
            final qid = map['questionId'];
            if (qid is int) ids.add(qid);
          }
        }
      }
    } catch (_) {}
    return ids;
  }

  // ================== Pending Question Submissions (Offline) ==================
  // Enqueue a question submission when offline
  Future<void> enqueueQuestionSubmission({
    required int questionId,
    required String role, // 'MAKER', 'CHECKER', 'SUPERVISOR'
    int? optionId, // required for non-MAKER
    String? comment,
    List<String>? mediaPaths, // local file paths
  }) async {
    try {
      final box = await Hive.openBox(_pendingQuestionBox);
      final key = '${projectId ?? ''}_${flatId ?? ''}_$questionId';
      // Persist media paths to app documents directory to survive restarts/cleanup
      List<String> persistedPaths = [];
      if (mediaPaths != null && mediaPaths.isNotEmpty) {
        persistedPaths = await _persistMediaPaths(mediaPaths);
      }
      final entry = {
        'projectId': projectId,
        'flatId': flatId,
        'questionId': questionId,
        'role': role,
        'optionId': optionId,
        'comment': comment,
        'mediaPaths': persistedPaths,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };
      await box.put(key, entry);
      log('Queued question $questionId submission (role=$role)');
    } catch (e) {
      log('Error queueing question submission: $e');
    }
  }

  Future<int> getTotalPendingQuestionSubmissions() async {
    try {
      final box = await Hive.openBox(_pendingQuestionBox);
      return box.length;
    } catch (_) {
      return 0;
    }
  }

  Future<List<Map<String, dynamic>>> getAllPendingQuestionSubmissions() async {
    final List<Map<String, dynamic>> pending = [];
    try {
      final box = await Hive.openBox(_pendingQuestionBox);
      for (final k in box.keys) {
        final v = box.get(k);
        if (v is Map) pending.add(Map<String, dynamic>.from(v));
      }
    } catch (e) {
      log('Error reading pending question submissions: $e');
    }
    return pending;
  }

  Future<void> removePendingQuestionSubmission(int questionId,
      {String? projectIdOverride, String? flatIdOverride}) async {
    try {
      final box = await Hive.openBox(_pendingQuestionBox);
      final key = _composePendingKey(
          questionId, projectIdOverride ?? projectId, flatIdOverride ?? flatId);
      await box.delete(key);
    } catch (e) {
      log('Error removing pending question submission: $e');
    }
  }

  /// Submit a single initialization (wrapper for batch processing)
  /// Called in parallel batches by SyncPendingChecklistController
  Future<void> submitSingleInitialization(Map<String, dynamic> item) async {
    final checklistId = item['checklistId'] as int?;

    if (checklistId == null) {
      throw Exception('Invalid checklistId in pending initialization');
    }

    // Use existing startChecklist method
    final success = await startChecklist(checklistId);

    if (!success) {
      throw Exception('Failed to start checklist $checklistId');
    }

    log("Successfully submitted initialization for checklist $checklistId");
  }

  /// Submit a single question submission (wrapper for batch processing)
  /// Called in parallel batches by SyncPendingChecklistController
  Future<void> submitSingleQuestionSubmission(Map<String, dynamic> item) async {
    try {
      final qid = item['questionId'] as int?;
      final role = item['role']?.toString().toUpperCase() ?? '';
      final optionId = item['optionId'] as int?;
      final comment = item['comment']?.toString();
      final rawMediaPaths =
          (item['mediaPaths'] as List?)?.cast<String>() ?? <String>[];

      if (qid == null) {
        throw Exception('Invalid questionId in pending submission');
      }

      // Filter only existing files and compress before upload
      final existingFiles = <File>[];
      for (final p in rawMediaPaths) {
        final f = File(p);
        if (await f.exists()) {
          existingFiles
              .add(await _compressFileIfNeeded(f, maxBytes: 200 * 1024));
        }
      }

      bool success = false;

      // Handle MAKER role
      if (role == 'MAKER') {
        if (existingFiles.length > 1) {
          // Multiple images
          success = await markAsDoneMaker(
            qid,
            makerRemarks: comment,
            makerMediaList: existingFiles,
          );
        } else {
          // Single image or no image
          File? single;
          if (existingFiles.isNotEmpty) single = existingFiles.last;
          success = await markAsDoneMaker(
            qid,
            makerRemarks: comment,
            makerMedia: single,
          );
        }
      }
      // Handle CHECKER/SUPERVISOR roles
      else {
        if (optionId == null) {
          throw Exception('Invalid optionId for non-MAKER role');
        }

        if (existingFiles.length > 1) {
          // Multiple images
          success = await submitAnswer(
            qid,
            optionId,
            comment ?? '',
            inspectorPhotos: existingFiles,
          );
        } else {
          // Single image or no image
          File? single;
          if (existingFiles.isNotEmpty) single = existingFiles.last;
          success = await submitAnswer(
            qid,
            optionId,
            comment ?? '',
            inspectorPhoto: single,
          );
        }
      }

      if (!success) {
        throw Exception('Failed to submit question $qid');
      }

      log("Successfully submitted question $qid (role: $role)");

      // Cleanup media files after successful submission
      try {
        await _cleanupFiles(rawMediaPaths);
      } catch (e) {
        log("Error cleaning up files after submission: $e");
      }
    } catch (e) {
      log("Error in submitSingleQuestionSubmission: $e");
      rethrow;
    }
  }

  Future<void> purgeAllPendingQuestionSubmissions() async {
    try {
      final box = await Hive.openBox(_pendingQuestionBox);
      await box.clear();
    } catch (e) {
      log('Error purging pending question submissions: $e');
    }
  }

  // Sync all pending question submissions (call from a sync screen/controller)
  Future<(int success, int fail)> syncPendingQuestionSubmissions() async {
    int success = 0;
    int fail = 0;
    final clearedKeys = <String>{};
    final online = await isOnline();
    if (!online) return (0, 0);
    final pending = await getAllPendingQuestionSubmissions();
    for (final entry in pending) {
      try {
        final qid = entry['questionId'] as int?;
        final role = (entry['role']?.toString() ?? '').toUpperCase();
        final optionId = entry['optionId'] as int?;
        final comment = entry['comment']?.toString();
        final proj = entry['projectId']?.toString();
        final flat = entry['flatId']?.toString();
        final rawMediaPaths =
            (entry['mediaPaths'] as List?)?.cast<String>() ?? <String>[];
        // Filter only existing files and compress before upload
        final existingFiles = <File>[];
        for (final p in rawMediaPaths) {
          final f = File(p);
          if (await f.exists()) {
            existingFiles
                .add(await _compressFileIfNeeded(f, maxBytes: 200 * 1024));
          }
        }
        if (qid == null) {
          fail++;
          continue;
        }

        bool ok = false;
        if (role == 'MAKER') {
          // If multiple images, pass list; else single
          if (existingFiles.length > 1) {
            ok = await markAsDoneMaker(qid,
                makerRemarks: comment, makerMediaList: existingFiles);
          } else {
            File? single;
            if (existingFiles.isNotEmpty) single = existingFiles.last;
            ok = await markAsDoneMaker(qid,
                makerRemarks: comment, makerMedia: single);
          }
        } else {
          if (optionId == null) {
            fail++;
            continue;
          }
          if (existingFiles.length > 1) {
            ok = await submitAnswer(qid, optionId, comment ?? '',
                inspectorPhotos: existingFiles);
          } else {
            File? single;
            if (existingFiles.isNotEmpty) single = existingFiles.last;
            ok = await submitAnswer(qid, optionId, comment ?? '',
                inspectorPhoto: single);
          }
        }

        if (ok) {
          success++;
          await removePendingQuestionSubmission(qid,
              projectIdOverride: proj, flatIdOverride: flat);
          // Cleanup persisted media files
          try {
            await _cleanupFiles(rawMediaPaths);
          } catch (_) {}
          // Clear checklist caches for this unit once per run
          if (proj != null &&
              proj.isNotEmpty &&
              flat != null &&
              flat.isNotEmpty) {
            final key = '${proj}_${flat}';
            if (!clearedKeys.contains(key)) {
              try {
                await clearChecklistCacheFor(proj, flat);
              } catch (_) {}
              clearedKeys.add(key);
            }
          }
        } else {
          fail++;
        }
      } catch (e) {
        fail++;
        log('Error syncing pending question: $e');
      }
    }
    return (success, fail);
  }

  // Persist media files to a durable folder and return new file paths
  Future<List<String>> _persistMediaPaths(List<String> paths) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final mediaDir = Directory('${dir.path}/pending_media');
      if (!await mediaDir.exists()) {
        await mediaDir.create(recursive: true);
      }
      final List<String> out = [];
      for (final p in paths) {
        try {
          final src = File(p);
          if (!await src.exists()) continue;
          final ext = p.split('.').last;
          final ts = DateTime.now().microsecondsSinceEpoch;
          final destPath = '${mediaDir.path}/$ts.${ext.isEmpty ? 'jpg' : ext}';
          final dest = await src.copy(destPath);
          out.add(dest.path);
        } catch (_) {}
      }
      return out;
    } catch (e) {
      log('Error persisting media: $e');
      return paths;
    }
  }

  Future<void> _cleanupFiles(List<String> paths) async {
    for (final p in paths) {
      try {
        final f = File(p);
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
  }

  Future<File> _compressFileIfNeeded(File file,
      {int maxBytes = 200 * 1024}) async {
    try {
      final size = await file.length();
      if (size <= maxBytes) return file;

      final dir = await getTemporaryDirectory();
      final targetPath =
          '${dir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      final compressedBytes = await FlutterImageCompress.compressWithFile(
        file.absolute.path,
        quality: 70,
        format: CompressFormat.jpeg,
        keepExif: false,
        autoCorrectionAngle: true,
        minWidth: 1280,
      );
      if (compressedBytes == null) return file;
      final result =
          await File(targetPath).writeAsBytes(compressedBytes, flush: true);
      final newSize = await result.length();
      return newSize <= size ? result : file;
    } catch (_) {
      return file;
    }
  }

  // Lightweight connectivity check
  Future<bool> isOnline() async {
    try {
      final result = await InternetAddress.lookup('example.com');
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  // Initialize checklist with offline support: if offline, queue as pending
  Future<bool> initializeChecklist(int checklistId,
      {String? checklistName}) async {
    final online = await isOnline();
    if (online) {
      return await startChecklist(checklistId);
    }

    // Queue pending locally
    await _addPendingInitialization(checklistId, checklistName: checklistName);
    return true;
  }

  // Remove only a specific checklist id from assigned cache for a given unit
  Future<void> removeChecklistFromAssignedCache(
      String projectId, String flatId, int checklistId) async {
    try {
      final box = await Hive.openBox('assignedChecklistsBox');
      final key = "${projectId}_${flatId}";
      if (!box.containsKey(key)) return;
      final cachedDataRaw = box.get(key);
      final cachedData =
          _convertDynamicMap(cachedDataRaw) as Map<String, dynamic>;
      final data = List.from(cachedData['data'] as List);

      final updatedData = data.map((item) {
        final map = Map<String, dynamic>.from(item as Map);
        final assigned = (map['assignedToMe'] as List?) ?? [];
        final filtered = assigned.where((c) {
          final conv = _convertDynamicMap(c) as Map<String, dynamic>;
          return conv['id'] != checklistId;
        }).toList();
        map['assignedToMe'] = filtered;
        return map;
      }).toList();

      final newCache = {
        'data': updatedData,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'nextUrl': cachedData['nextUrl'],
        'userType': cachedData['userType'],
      };
      await box.put(key, newCache);
      log('Removed checklist $checklistId from assigned cache for $key');
    } catch (e) {
      log('Error removing checklist from assigned cache: $e');
    }
  }

  // Add an entry to pending initialization Hive box
  Future<void> _addPendingInitialization(int checklistId,
      {String? checklistName}) async {
    try {
      final box = await Hive.openBox(_pendingInitBox);
      final entry = {
        'projectId': projectId,
        'flatId': flatId,
        'checklistId': checklistId,
        'checklistName': checklistName,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };
      await box.put(_pendingKey(checklistId), entry);
      log('Queued checklist $checklistId as pending initialization');
    } catch (e) {
      log('Error queuing pending initialization: $e');
    }
  }

  // Remove a pending initialization entry for current or specified unit
  Future<void> removePendingInitialization(int checklistId,
      {String? projectIdOverride, String? flatIdOverride}) async {
    try {
      final box = await Hive.openBox(_pendingInitBox);
      final key = _composePendingKey(checklistId,
          projectIdOverride ?? projectId, flatIdOverride ?? flatId);
      await box.delete(key);
    } catch (e) {
      log('Error removing pending initialization: $e');
    }
  }

  // Check if a checklist is pending initialization (uses current project/flat)
  Future<bool> isChecklistPending(int checklistId) async {
    try {
      final box = await Hive.openBox(_pendingInitBox);
      return box.containsKey(_pendingKey(checklistId));
    } catch (_) {
      return false;
    }
  }

  String _pendingKey(int checklistId) =>
      _composePendingKey(checklistId, projectId, flatId);
  String _composePendingKey(int checklistId, String? proj, String? flat) =>
      '${proj ?? ''}_${flat ?? ''}_$checklistId';

  // Count total pending initializations across all units
  Future<int> getTotalPendingInitializations() async {
    try {
      final box = await Hive.openBox(_pendingInitBox);
      return box.length;
    } catch (_) {
      return 0;
    }
  }

  // Return a list of pending entries (as Map) for syncing
  Future<List<Map<String, dynamic>>> getAllPendingInitializations() async {
    final List<Map<String, dynamic>> pending = [];
    try {
      final box = await Hive.openBox(_pendingInitBox);
      for (final k in box.keys) {
        final v = box.get(k);
        if (v is Map) pending.add(Map<String, dynamic>.from(v));
      }
    } catch (e) {
      log('Error reading pending initializations: $e');
    }
    return pending;
  }

  // After successful sync of a checklistId, remove from pending
  Future<void> markPendingInitializationSynced(int checklistId,
      {String? projectIdOverride, String? flatIdOverride}) async {
    await removePendingInitialization(checklistId,
        projectIdOverride: projectIdOverride, flatIdOverride: flatIdOverride);
  }

  // Utility: purge all pending initializations (use with caution)
  Future<void> purgeAllPendingInitializations() async {
    try {
      final box = await Hive.openBox(_pendingInitBox);
      await box.clear();
    } catch (e) {
      log('Error purging pending initializations: $e');
    }
  }

  // Public helper: clear checklist cache for a specific project-flat key
  Future<void> clearChecklistCacheFor(String projectId, String flatId) async {
    try {
      final key = "${projectId}_${flatId}";
      final assignedBox = await Hive.openBox('assignedChecklistsBox');
      final availableBox = await Hive.openBox('availableChecklistsBox');

      if (assignedBox.containsKey(key)) {
        await assignedBox.delete(key);
        log("Cleared assigned checklist cache for key: $key");
      }

      if (availableBox.containsKey(key)) {
        await availableBox.delete(key);
        log("Cleared available checklist cache for key: $key");
      }
    } catch (e) {
      log("Error clearing checklist cache for key ${projectId}_$flatId: $e");
    }
  }

  /// Recursively converts Map<dynamic, dynamic> to Map<String, dynamic>
  /// and handles nested lists and maps
  dynamic _convertDynamicMap(dynamic item) {
    if (item is Map) {
      // Convert Map<dynamic, dynamic> to Map<String, dynamic>
      final Map<String, dynamic> converted = {};
      item.forEach((key, value) {
        converted[key.toString()] = _convertDynamicMap(value);
      });
      return converted;
    } else if (item is List) {
      // Handle lists recursively
      return item.map((e) => _convertDynamicMap(e)).toList();
    } else {
      // Return primitive types as-is
      return item;
    }
  }

  // Prevent multiple initializations for the same project-flat
  init({
    required String projectId,
    required String flatID,
    required String phaseID,
    required String towerID,
    required String levelID,
  }) async {
    final key = "${projectId}_${flatID}";

    // If already initialized for this project-flat combination, skip
    if (isInitialized.value && _currentKey == key) {
      // Only skip if we actually have non-empty data in either list
      final hasData =
          (checkListData.isNotEmpty || availableToMeData.isNotEmpty);
      if (hasData) {
        log('Already initialized for $key with cached data, skipping...');
        return;
      } else {
        log('Initialized for $key but lists are empty (cache likely cleared). Proceeding to reload...');
      }
    }

    // If loading is in progress for the same key, wait for it to complete
    if (isLoadingAvailable.value && _currentKey == key) {
      log('Loading already in progress for $key, waiting...');
      return;
    }

    try {
      isLoadingAvailable.value = true;
      this.projectId = projectId;
      phaseIDv = phaseID;
      towerIDv = towerID;
      buildingIDv = towerID;
      levelIDv = levelID;
      flatId = flatID;
      _currentKey = key;

      isIntializerUser = await isInitializerUser();

      // Load room types only if not already loaded
      if (roomTypeList.isEmpty) {
        await fetchRoomType();
      }

      // IMPORTANT: Clear current in-memory data before loading another unit,
      // so that units without cache do not show stale data when offline.
      checkListData.clear();
      availableToMeData.clear();
      activeAvailableRoomId.value = null;
      activeAvailableRoomName.value = null;
      activeAssignedRoomId.value = null;
      activeAssignedRoomName.value = null;
      errorMessage.value = '';
      errorMessageAvailable.value = '';

      // Commented the offline load checklist in open checklist screen

      // Try loading from cache first
      // final hasOfflineData = await _loadOfflineChecklistsForFlat(projectId, flatID);
      // log('Offline data present for $key: $hasOfflineData, assigned:${checkListData.length}, available:${availableToMeData.length}');

      // If no offline data OR lists are empty, fetch from API
      // if (!hasOfflineData || (checkListData.isEmpty && availableToMeData.isEmpty)) {
      log('Forcing API fetch for $key (offline missing or empty).');
      if (isIntializerUser) {
        await fetchInitConTText(
            projectID: projectId,
            phaseID: phaseID,
            towerID: towerID,
            levelID: levelID,
            unitID: flatID);
        await fetchCheckListIntializer(
            projectId, flatID, phaseID, levelID, towerID);
        await fetchAvailableToMeIntializer(
            projectId, flatID, phaseID, levelID, towerID);
      } else {
        await fetchCheckList(projectId, flatID, phaseID, levelID, towerID);
        await fetchAvailableToMe(projectId, flatID, phaseID, levelID, towerID);
      }
      // }

      isInitialized.value = true;
      log('Successfully initialized for $key');
    } catch (e, stackTrace) {
      log('Checklist Init Error: $e\n$stackTrace');
      errorMessageAvailable.value = 'Failed to load data.';
    } finally {
      isLoadingAvailable.value = false;
    }
  }

  // Cache assigned checklists after successful API fetch
  Future<void> _cacheAssignedChecklists(String projectId, String flatId) async {
    try {
      final box = await Hive.openBox('assignedChecklistsBox');
      final key = "${projectId}_${flatId}";

      // Convert to JSON strings then parse to ensure proper typing
      final dataToCache = checkListData.map((result) {
        final resultJson = {
          'roomId': result.roomId,
          'roomDetails': result.roomDetails,
          'assignedToMe': result.assignedToMe?.map((checklist) {
            // Convert to JSON string then parse back to ensure Map<String, dynamic>
            final jsonString = jsonEncode(checklist.toJson());
            return jsonDecode(jsonString) as Map<String, dynamic>;
          }).toList(),
        };
        return resultJson;
      }).toList();

      final cacheData = {
        'data': dataToCache,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'nextUrl': _nextAssignedUrl,
        'userType': isIntializerUser ? 'intializer' : 'regular',
      };

      await box.put(key, cacheData);

      log("Cached ${checkListData.length} assigned checklist results for $projectId-$flatId");
    } catch (e) {
      log("Error caching assigned checklists: $e");
    }
  }

  // Cache available checklists after successful API fetch
  Future<void> _cacheAvailableChecklists(
      String projectId, String flatId) async {
    try {
      final box = await Hive.openBox('availableChecklistsBox');
      final key = "${projectId}_${flatId}";

      final dataToCache = availableToMeData.map((result) {
        final resultJson = {
          'roomId': result.roomId,
          'roomDetails': result.roomDetails,
          'availableForMe': result.availableForMe?.map((checklist) {
            // Convert to JSON string then parse back to ensure Map<String, dynamic>
            final jsonString = jsonEncode(checklist.toJson());
            return jsonDecode(jsonString) as Map<String, dynamic>;
          }).toList(),
        };
        return resultJson;
      }).toList();

      final cacheData = {
        'data': dataToCache,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'nextUrl': _nextAvailableUrl,
        'userType': isIntializerUser ? 'intializer' : 'regular',
      };

      await box.put(key, cacheData);

      log("Cached ${availableToMeData.length} available checklist results for $projectId-$flatId");
    } catch (e) {
      log("Error caching available checklists: $e");
    }
  }

  // Cache room types offline
  Future<void> _cacheRoomTypes() async {
    try {
      final box = await Hive.openBox('roomTypesBox');
      final roomTypesJson = roomTypeList.map((room) => room.toJson()).toList();

      final cacheData = {
        'data': roomTypesJson,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };

      await box.put('roomTypes', cacheData);
      log("Cached ${roomTypeList.length} room types");
    } catch (e) {
      log("Error caching room types: $e");
    }
  }

  // Load room types from cache
  Future<void> _loadOfflineRoomTypes() async {
    try {
      final box = await Hive.openBox('roomTypesBox');

      if (box.containsKey('roomTypes')) {
        final cachedDataRaw = box.get('roomTypes');
        final cachedData =
            _convertDynamicMap(cachedDataRaw) as Map<String, dynamic>;
        final data = cachedData['data'] as List;

        roomTypeList.value = data.map((json) {
          final convertedJson =
              _convertDynamicMap(json) as Map<String, dynamic>;
          return RoomsModel.fromJson(convertedJson);
        }).toList();

        log("Loaded ${roomTypeList.length} room types from offline storage");
      }
    } catch (e) {
      log("Error loading offline room types: $e");
    }
  }

  // Load offline checklists for specific project-flat combination
  Future<bool> _loadOfflineChecklistsForFlat(
      String projectId, String flatId) async {
    try {
      final key = "${projectId}_${flatId}";
      await _loadOfflineAssignedForKey(key);
      await _loadOfflineAvailableForKey(key);

      // Only report true if at least one list actually has data
      final hasAnyData =
          (checkListData.isNotEmpty || availableToMeData.isNotEmpty);
      return hasAnyData;
    } catch (e) {
      log("Error loading offline checklists for $projectId-$flatId: $e");
      return false;
    }
  }

  // Load offline assigned checklists for specific key
  Future<bool> _loadOfflineAssignedForKey(String key) async {
    try {
      final box = await Hive.openBox('assignedChecklistsBox');

      if (box.containsKey(key)) {
        final cachedDataRaw = box.get(key);

        // Convert Map<dynamic, dynamic> to Map<String, dynamic>
        final cachedData =
            _convertDynamicMap(cachedDataRaw) as Map<String, dynamic>;
        final data = cachedData['data'] as List;
        _nextAssignedUrl = cachedData['nextUrl'];

        // Convert back to regular.Results format
        final results = <regular.Results>[];
        for (final item in data) {
          final assignedList = <regular.Checklist>[];

          if (item['assignedToMe'] != null) {
            for (final checklistJson in (item['assignedToMe'] as List)) {
              // Convert each checklist map before parsing
              final convertedJson =
                  _convertDynamicMap(checklistJson) as Map<String, dynamic>;
              assignedList.add(regular.Checklist.fromJson(convertedJson));
            }
          }

          results.add(regular.Results(
            roomId: item['roomId'],
            roomDetails: item['roomDetails'],
            assignedToMe: assignedList,
            availableForMe: [],
          ));
        }

        checkListData.value = results;
        log("Loaded ${results.length} assigned checklist results from offline storage for key: $key");
        // Keep cache even if empty to avoid forced API reload while offline
        return true;
      }

      return false;
    } catch (e) {
      log("Error loading offline assigned checklists for key $key: $e");
      return false;
    }
  }

  // Load offline available checklists for specific key
  Future<bool> _loadOfflineAvailableForKey(String key) async {
    try {
      final box = await Hive.openBox('availableChecklistsBox');

      if (box.containsKey(key)) {
        final cachedDataRaw = box.get(key);

        // Convert Map<dynamic, dynamic> to Map<String, dynamic>
        final cachedData =
            _convertDynamicMap(cachedDataRaw) as Map<String, dynamic>;
        final data = cachedData['data'] as List;
        _nextAvailableUrl = cachedData['nextUrl'];

        final results = <regular.Results>[];
        for (final item in data) {
          final availableList = <regular.Checklist>[];

          if (item['availableForMe'] != null) {
            for (final checklistJson in (item['availableForMe'] as List)) {
              // Convert each checklist map before parsing
              final convertedJson =
                  _convertDynamicMap(checklistJson) as Map<String, dynamic>;
              availableList.add(regular.Checklist.fromJson(convertedJson));
            }
          }

          results.add(regular.Results(
            roomId: item['roomId'],
            roomDetails: item['roomDetails'],
            assignedToMe: [],
            availableForMe: availableList,
          ));
        }

        availableToMeData.value = results;
        log("Loaded ${results.length} available checklist results from offline storage for key: $key");
        // Keep cache even if empty to avoid forced API reload while offline
        return true;
      }

      return false;
    } catch (e) {
      log("Error loading offline available checklists for key $key: $e");
      return false;
    }
  }

  // Clear offline checklist cache
  Future<void> clearOfflineChecklists() async {
    try {
      final assignedBox = await Hive.openBox('assignedChecklistsBox');
      final availableBox = await Hive.openBox('availableChecklistsBox');
      final roomTypesBox = await Hive.openBox('roomTypesBox');

      await assignedBox.clear();
      await availableBox.clear();
      await roomTypesBox.clear();

      checkListData.clear();
      availableToMeData.clear();
      activeAvailableRoomId.value = null;
      activeAvailableRoomName.value = null;
      activeAssignedRoomId.value = null;
      activeAssignedRoomName.value = null;
      roomTypeList.clear();

      // Reset initialization so next init() will fetch from API
      isInitialized.value = false;
      _currentKey = null;

      log("Cleared offline checklist cache");
    } catch (e) {
      log("Error clearing offline checklist cache: $e");
    }
  }

  // Clear specific checklist cache for current project-flat combination
  Future<void> _clearChecklistCacheForCurrentFlat() async {
    if (projectId != null && flatId != null) {
      try {
        final key = "${projectId}_${flatId}";
        final assignedBox = await Hive.openBox('assignedChecklistsBox');
        final availableBox = await Hive.openBox('availableChecklistsBox');

        if (assignedBox.containsKey(key)) {
          await assignedBox.delete(key);
          log("Cleared assigned checklist cache for key: $key");
        }

        if (availableBox.containsKey(key)) {
          await availableBox.delete(key);
          log("Cleared available checklist cache for key: $key");
        }

        // Reset initialization so next init() will fetch from API
        isInitialized.value = false;
        _currentKey = null;
      } catch (e) {
        log("Error clearing checklist cache for current flat: $e");
      }
    }
  }

  Future fetchCheckListStatus(String flatID) async {
    try {
      String url = "${ApplicationUrl.checkListStatus}$flatID/";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        var parsed = jsonDecode(response.body);
        checkListStatus.value = ChecklistStatusModel.fromJson(parsed);
      } else {
        log(response.body);
      }
    } catch (e) {
      log(e.toString());
    }
  }

  // Debug method to log all user roles
  Future debugUserRoles() async {
    try {
      final accessList = await LocalPreference.getAccessList();
      log('=== DEBUG USER ROLES ===');
      log('Access list: $accessList');
      if (accessList != null) {
        for (var access in accessList) {
          log('Project ${access.projectId}: roles=${access.roles}');
        }
      }
      log('=== END DEBUG USER ROLES ===');
    } catch (e) {
      log('Error debugging user roles: $e');
    }
  }

  // Check if user has Intializer role
  Future<bool> isInitializerUser() async {
    try {
      // final accessList = await LocalPreference.getAccessList();
      // if (accessList != null) {
      //   for (var access in accessList) {
      //     if (access.roles != null) {
      //       if (access.roles!.contains('Intializer')) {
      //         return true;
      //       }
      //     }
      //   }
      // }
      final accessList = await LocalPreference.getRole();
      if (accessList.trim().toLowerCase() == 'intializer') {
        return true;
      }
      return false;
    } catch (e) {
      log('Error checking Intializer role: $e');
      return false;
    }
  }

  // Method to handle navigation to checklist question screen with role check
  Future navigateToChecklistQuestion(regular.Checklist checklist) async {
    bool isInitializer = await isInitializerUser();
    if (isInitializer) {
      showToastDialog(
          msg: "Intializer users cannot access checklist questions");
      return;
    }

    // Show loading while preparing fresh items
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    // Prepare items with a fresh fetch
    List<regular.Items> items = [];
    try {
      if (projectId != null && flatId != null) {
        try {
          await Future.wait([
            fetchCheckList(
                projectId!, flatId!, phaseIDv!, levelIDv!, towerIDv!),
            fetchAvailableToMe(
                projectId!, flatId!, phaseIDv!, levelIDv!, towerIDv!),
          ]);
        } catch (_) {}
      }

      final cid = checklist.id;
      if (cid != null) {
        // Search AvailableToMe first, then AssignedToMe
        for (final res in availableToMeData) {
          final lists = res.availableForMe ?? [];
          for (final cl in lists) {
            if (cl.id == cid) {
              items = cl.items ?? [];
              break;
            }
          }
          if (items.isNotEmpty) break;
        }

        if (items.isEmpty) {
          for (final res in checkListData) {
            final lists = res.assignedToMe ?? [];
            for (final cl in lists) {
              if (cl.id == cid) {
                items = cl.items ?? [];
                break;
              }
            }
            if (items.isNotEmpty) break;
          }
        }

        if (items.isEmpty) {
          items = checklist.items ?? [];
        }
      }
    } finally {
      // Close loader before navigating
      if (Get.isDialogOpen == true) Get.back();
    }

    final result = await Get.to(() => ChecklistQuestionScreen(items: items));
    // If any submissions happened, refresh data so lists reflect updated state
    if (result == true) {
      if (projectId != null && flatId != null) {
        // Clear initialization flag to force refresh
        isInitialized.value = false;
        _currentKey = null;

        // Refresh both tabs' sources to be safe
        await Future.wait([
          fetchCheckList(projectId!, flatId!, phaseIDv!, levelIDv!, towerIDv!),
          fetchAvailableToMe(
              projectId!, flatId!, phaseIDv!, levelIDv!, towerIDv!),
        ]);
      }
    }
  }

  Future fetchRoomType() async {
    // Skip if already loading or recently loaded
    if (isLoading.value || roomTypeList.isNotEmpty) {
      return;
    }

    try {
      String url = ApplicationUrl.roomTypeList;
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        roomTypeList.value =
            (parsed as List).map((v) => RoomsModel.fromJson(v)).toList();

        // Cache the room types
        await _cacheRoomTypes();

        log('Loaded ${roomTypeList.length} room types from API');
      } else {
        log('Failed to load room types. Status: ${response.statusCode}');
      }
    } catch (e) {
      log('Error loading room types: $e');
      // Don't clear cached data on network error
    }
  }

  Future fetchCheckListIntializer(String projectId, String flatID,
      String phaseID, String levelID, String towerID) async {
    final userRole = await LocalPreference.getRole();
    isLoading.value = true;
    errorMessage.value = '';

    try {
      String url =
          "${ApplicationUrl.checkList}project_id=$projectId&flat_id=$flatID&status=not_started&role_id=$userRole&phase_id=$phaseID&tower_id=$towerID&building_id=$towerID&level_id=$levelID";

      log('Fetching Intializer Assign To Me checklist from URL: $url');

      final response = await getHttp(url);

      log('Intializer Response status code: ${response.statusCode}');
      log('Intializer Response body: ${response.body}');

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);

        intializer.CheckListModelIntializer checkListModel =
            intializer.CheckListModelIntializer.fromJson(parsed);

        log('Intializer CheckListModel results count: ${checkListModel.results?.length}');

        // Pagination
        _nextAssignedUrl = checkListModel.next is String &&
                (checkListModel.next as String).isNotEmpty
            ? checkListModel.next
            : null;

        List<regular.Results> assignedResults = [];
        Map<int, List<regular.Checklist>> groupedByRoom = {};

        for (var checklist in checkListModel.results ?? []) {
          final regChecklist = regular.Checklist(
            id: checklist.id,

            // ✅ SAFE items mapping
            items: (checklist.items is List)
                ? (checklist.items as List)
                    .map((item) => regular.Items(
                          id: item.id,

                          // ✅ SAFE options mapping
                          options: (item.options is List)
                              ? (item.options as List)
                                  .map((option) => regular.Options(
                                        id: option.id,
                                        name: option.name,
                                        choice: option.choice,
                                        checklistItem: option.checklistItem,
                                      ))
                                  .toList()
                              : null,

                          roomId: item.roomId,
                          title: item.title,
                          description: item.description,
                          status: item.status,
                          ignoreNow: item.ignoreNow,
                          photoRequired: item.photoRequired,
                          checklist: item.checklist,
                          submissions: item.submissions,
                        ))
                    .toList()
                : null,

            name: checklist.name,
            description: checklist.description,
            status: checklist.status,
            projectId: checklist.projectId,
            buildingId: checklist.buildingId,
            roomId: checklist.roomId,
            flatId: checklist.flatId,
            levelId: checklist.levelId,
            phaseId: checklist.phaseId,
            stageId: checklist.stageId,
            category: checklist.category,
            remarks: checklist.remarks,
            createdById: checklist.createdById,
            createdAt: checklist.createdAt,
            updatedAt: checklist.updatedAt,
          );

          // ✅ Separate bucket for null roomId
          final roomKey = checklist.roomId ?? -1;

          if (!groupedByRoom.containsKey(roomKey)) {
            groupedByRoom[roomKey] = [];
          }

          groupedByRoom[roomKey]!.add(regChecklist);
        }

        groupedByRoom.forEach((roomId, checklists) {
          assignedResults.add(
            regular.Results(
              roomId: roomId,
              roomDetails: null,
              assignedToMe: checklists,
              availableForMe: [],
            ),
          );
        });

        checkListData.value = assignedResults;

        log('Final Intializer Assign To Me checkListData length: ${checkListData.length}');
      } else {
        // API failed → try offline
        await _loadOfflineChecklistsForFlat(projectId, flatID);

        if (checkListData.isEmpty) {
          errorMessage.value =
              'Failed to load Intializer Assign To Me checklist data. Status: ${response.statusCode}';

          log('Intializer Error response: ${response.body}');
        }
      }
    } catch (e, stackTrace) {
      // Exception → try offline
      await _loadOfflineChecklistsForFlat(projectId, flatID);

      if (checkListData.isEmpty) {
        errorMessage.value =
            'Error loading Intializer Assign To Me checklist data: $e';

        log('Intializer Exception caught: $e');
        log('Stack trace: $stackTrace');
      }
    } finally {
      isLoading.value = false;
    }
  }

  // Future fetchAvailableToMeIntializer(String projectId, String flatID, String phaseID,String levelID,String towerID) async {
  //   // isLoadingAvailable.value = true;
  //   errorMessageAvailable.value = '';
  //   final userRole = await LocalPreference.getRole();
  //   try {
  //     // Intializer API call with status=in_progress
  //     String url = "${ApplicationUrl.checkList}project_id=$projectId&flat_id=$flatID&status=in_progress&role_id=$userRole&phase_id=$phaseID&tower_id=$towerID&building_id=$towerID&level_id=$levelID";
  //     log('Fetching Intializer Available To Me checklist from URL: $url');
  //     final response = await getHttp(url);
  //     log('Intializer Available To Me Response status code: ${response.statusCode}');
  //     log('Intializer Available To Me Response body: ${response.body}');
  //
  //     if (response.statusCode == 200) {
  //       final parsed = jsonDecode(response.body);
  //       final model = intializer.CheckListModelIntializer.fromJson(parsed);
  //       _nextAvailableUrl = model.next is String && (model.next as String).isNotEmpty ? model.next : null;
  //       intializer.CheckListModelIntializer checkListModel = intializer.CheckListModelIntializer.fromJson(parsed);
  //       log('Intializer Available To Me CheckListModel results count: ${checkListModel.results?.length}');
  //
  //       // Convert Intializer results to regular Results format for UI compatibility
  //       List<regular.Results> availableResults = [];
  //       if (checkListModel.results != null) {
  //         for (var result in checkListModel.results!) {
  //           log('Intializer Room ${result.roomId}: checklists=${result.checklists?.length}');
  //           if (result.checklists != null && result.checklists!.isNotEmpty) {
  //             // Create a regular Results object with availableForMe populated from checklists
  //             // Convert Intializer checklists to regular checklists
  //             List<regular.Checklist> regularChecklists = [];
  //             if (result.checklists != null) {
  //               for (var checklist in result.checklists!) {
  //                 regularChecklists.add(regular.Checklist(
  //                   id: checklist.id,
  //                   items: checklist.items != null
  //                       ? checklist.items!
  //                       .map((item) => regular.Items(
  //                     id: item.id,
  //                     options: item.options != null
  //                         ? item.options!
  //                         .map((option) => regular.Options(
  //                       id: option.id,
  //                       name: option.name,
  //                       choice: option.choice,
  //                       checklistItem: option.checklistItem,
  //                     ))
  //                         .toList()
  //                         : null,
  //                     roomId: item.roomId,
  //                     title: item.title,
  //                     description: item.description,
  //                     status: item.status,
  //                     ignoreNow: item.ignoreNow,
  //                     photoRequired: item.photoRequired,
  //                     checklist: item.checklist,
  //                     submissions: item.submissions,
  //                   ))
  //                       .toList()
  //                       : null,
  //                   name: checklist.name,
  //                   description: checklist.description,
  //                   status: checklist.status,
  //                   userGeneratedId: checklist.userGeneratedId,
  //                   projectId: checklist.projectId,
  //                   buildingId: checklist.buildingId,
  //                   zoneId: checklist.zoneId,
  //                   roomId: checklist.roomId,
  //                   flatId: checklist.flatId,
  //                   subzoneId: checklist.subzoneId,
  //                   levelId: checklist.levelId,
  //                   purposeId: checklist.purposeId,
  //                   phaseId: checklist.phaseId,
  //                   stageId: checklist.stageId,
  //                   category: checklist.category,
  //                   categoryLevel1: checklist.categoryLevel1,
  //                   categoryLevel2: checklist.categoryLevel2,
  //                   categoryLevel3: checklist.categoryLevel3,
  //                   categoryLevel4: checklist.categoryLevel4,
  //                   categoryLevel5: checklist.categoryLevel5,
  //                   categoryLevel6: checklist.categoryLevel6,
  //                   remarks: checklist.remarks,
  //                   createdById: checklist.createdById,
  //                   createdAt: checklist.createdAt,
  //                   updatedAt: checklist.updatedAt,
  //                 ));
  //               }
  //             }
  //
  //             regular.Results regularResult = regular.Results(
  //               roomId: result.roomId,
  //               roomDetails: result.roomDetails,
  //               assignedToMe: [],
  //               availableForMe: regularChecklists,
  //             );
  //             availableResults.add(regularResult);
  //           }
  //         }
  //       }
  //
  //       availableToMeData.value = availableResults;
  //       log('Final Intializer Available To Me availableToMeData length: ${availableToMeData.length}');
  //
  //       // Cache the data after successful fetch
  //       // await _cacheAvailableChecklists(projectId, flatID);
  //
  //       // Prefetch ALL remaining pages so full dataset is available and cached
  //       // await _prefetchAllAvailableAndCache(projectId, flatID);
  //     } else {
  //       // If API fails, try loading from cache
  //       await _loadOfflineChecklistsForFlat(projectId, flatID);
  //       if (availableToMeData.isEmpty) {
  //         errorMessageAvailable.value = 'Failed to load Intializer Available To Me checklist data. Status: ${response.statusCode}';
  //         log('Intializer Available To Me Error response: ${response.body}');
  //       }
  //     }
  //   } catch (e, stackTrace) {
  //     // On error, try loading from cache
  //     await _loadOfflineChecklistsForFlat(projectId, flatID);
  //     if (availableToMeData.isEmpty) {
  //       errorMessageAvailable.value = 'Error loading Intializer Available To Me checklist data: $e';
  //       log('Intializer Available To Me Exception caught: $e');
  //       log('Stack trace: $stackTrace');
  //     }
  //   } finally {
  //     // isLoadingAvailable.value = false;
  //   }
  // }

  Future fetchAvailableToMeIntializer(String projectId, String flatID,
      String phaseID, String levelID, String towerID) async {
    errorMessageAvailable.value = '';
    final userRole = await LocalPreference.getRole();

    try {
      String url =
          "${ApplicationUrl.checkList}project_id=$projectId&flat_id=$flatID&status=in_progress,work_in_progress&role_id=$userRole&phase_id=$phaseID&tower_id=$towerID&building_id=$towerID&level_id=$levelID";

      log('Fetching Intializer Available To Me checklist from URL: $url');

      final response = await getHttp(url);

      log('Status code: ${response.statusCode}');
      log('Body: ${response.body}');

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);

        final model = intializer.CheckListModelIntializer.fromJson(parsed);

        _nextAvailableUrl =
            model.next is String && (model.next as String).isNotEmpty
                ? model.next
                : null;

        log('Results count: ${model.results?.length}');

        List<regular.Results> availableResults = [];

        /// ✅ GROUP BY ROOM ID
        Map<int, List<regular.Checklist>> groupedByRoom = {};

        if (model.results != null) {
          for (var checklist in model.results!) {
            /// 🔁 Convert to regular model
            final regChecklist = regular.Checklist(
              id: checklist.id,
              items: checklist.items
                  ?.map((item) => regular.Items(
                        id: item.id,
                        options: item.options
                            ?.map((option) => regular.Options(
                                  id: option.id,
                                  name: option.name,
                                  choice: option.choice,
                                  checklistItem: option.checklistItem,
                                ))
                            .toList(),
                        roomId: item.roomId,
                        title: item.title,
                        description: item.description,
                        status: item.status,
                        ignoreNow: item.ignoreNow,
                        photoRequired: item.photoRequired,
                        checklist: item.checklist,
                        submissions: item.submissions,
                      ))
                  .toList(),
              name: checklist.name,
              description: checklist.description,
              status: checklist.status,
              userGeneratedId: checklist.userGeneratedId,
              projectId: checklist.projectId,
              buildingId: checklist.buildingId,
              zoneId: checklist.zoneId,
              roomId: checklist.roomId,
              flatId: checklist.flatId,
              subzoneId: checklist.subzoneId,
              levelId: checklist.levelId,
              purposeId: checklist.purposeId,
              phaseId: checklist.phaseId,
              stageId: checklist.stageId,
              category: checklist.category,
              categoryLevel1: checklist.categoryLevel1,
              categoryLevel2: checklist.categoryLevel2,
              categoryLevel3: checklist.categoryLevel3,
              categoryLevel4: checklist.categoryLevel4,
              categoryLevel5: checklist.categoryLevel5,
              categoryLevel6: checklist.categoryLevel6,
              remarks: checklist.remarks,
              createdById: checklist.createdById,
              createdAt: checklist.createdAt,
              updatedAt: checklist.updatedAt,
            );

            /// ✅ Group by roomId
            final roomId = checklist.roomId ?? 0;

            if (!groupedByRoom.containsKey(roomId)) {
              groupedByRoom[roomId] = [];
            }

            groupedByRoom[roomId]!.add(regChecklist);
          }
        }

        /// ✅ Convert grouped map → UI format
        groupedByRoom.forEach((roomId, checklists) {
          availableResults.add(
            regular.Results(
              roomId: roomId,
              roomDetails: null, // API no longer provides this
              assignedToMe: [],
              availableForMe: checklists,
            ),
          );
        });

        availableToMeData.value = availableResults;

        log('Final availableToMeData length: ${availableToMeData.length}');
      } else {
        await _loadOfflineChecklistsForFlat(projectId, flatID);

        if (availableToMeData.isEmpty) {
          errorMessageAvailable.value =
              'Failed to load checklist data. Status: ${response.statusCode}';
        }
      }
    } catch (e, stackTrace) {
      await _loadOfflineChecklistsForFlat(projectId, flatID);

      if (availableToMeData.isEmpty) {
        errorMessageAvailable.value = 'Error loading checklist data: $e';
        log('Exception: $e');
        log('Stack: $stackTrace');
      }
    }
  }

  Future fetchCheckList(String projectId, String flatID, String phaseID,
      String levelID, String towerID) async {
    isLoading.value = true;
    final userRole = await LocalPreference.getRole();
    errorMessage.value = '';
    try {
      String url =
          "${ApplicationUrl.checkList}project_id=$projectId&flat_id=$flatID&role_id=$userRole&phase_id=$phaseID&tower_id=$towerID&building_id=$towerID&level_id=$levelID";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        regular.CheckListModelCSM checkListModel =
            regular.CheckListModelCSM.fromJson(parsed);
        log('CheckListModel results count: ${checkListModel.results?.length}');
        log('=== DEBUG ROOM TYPES ===');
        for (var roomType in roomTypeList) {
          log('RoomType: ${roomType.rooms}, id=${roomType.id} (type: ${roomType.id.runtimeType})');
        }
        log('=== DEBUG RESULTS ===');
        if (checkListModel.results != null) {
          for (var result in checkListModel.results!) {
            log('Result: roomId=${result.roomId} (type: ${result.roomId.runtimeType}), roomDetails=${result.roomDetails} (type: ${result.roomDetails.runtimeType})');
          }
        }
        log('=== END DEBUG ===');

        // set next for pagination
        _nextAssignedUrl = checkListModel.next is String &&
                (checkListModel.next as String).isNotEmpty
            ? checkListModel.next
            : null;

        List<regular.Results> assignedResults = [];
        if (checkListModel.results != null) {
          for (var result in checkListModel.results!) {
            log('Room ${result.roomId}: assignedToMe=${result.assignedToMe?.length}, availableForMe=${result.availableForMe?.length}');
            if (result.assignedToMe != null &&
                result.assignedToMe!.isNotEmpty) {
              assignedResults.add(result);
            }
          }
        }

        checkListData.value = assignedResults;
        log('Final Assign To Me checkListData length: ${checkListData.length}');

        // Cache the data after successful fetch
        // await _cacheAssignedChecklists(projectId, flatID);

        // Prefetch next pages to surface more categories and at least 10 per room if possible
        await _prefetchAssignedInitial(minPerRoom: 10, maxPages: 5);
      } else {
        // If API fails, try loading from cache
        await _loadOfflineChecklistsForFlat(projectId, flatID);
        if (checkListData.isEmpty) {
          errorMessage.value =
              'Failed to load Assign To Me checklist data. Status: ${response.statusCode}';
          log('Error response: ${response.body}');
        }
      }
    } catch (e, stackTrace) {
      // On error, try loading from cache
      await _loadOfflineChecklistsForFlat(projectId, flatID);
      if (checkListData.isEmpty) {
        errorMessage.value = 'Error loading Assign To Me checklist data: $e';
        log('Exception caught: $e');
        log('Stack trace: $stackTrace');
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future fetchAvailableToMe(String projectId, String flatID, String phaseID,
      String levelID, String towerID) async {
    // isLoadingAvailable.value = true;
    errorMessageAvailable.value = '';
    final userRole = await LocalPreference.getRole();
    try {
      // API call without status filter - returns both assigned_to_me and available_for_me
      String url =
          "${ApplicationUrl.checkList}project_id=$projectId&flat_id=$flatID&role_id=$userRole&phase_id=$phaseID&tower_id=$towerID&building_id=$towerID&level_id=$levelID&limit=50&offset=0";
      log('Fetching Available To Me checklist from URL: $url');
      final response = await getHttp(url);
      log('Available To Me Response status code: ${response.statusCode}');
      log('Available To Me Response body: ${response.body}');

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        regular.CheckListModelCSM checkListModel =
            regular.CheckListModelCSM.fromJson(parsed);

        userGeneratedChecklists
            .assignAll(checkListModel.userGeneratedChecklists ?? []);
        trackedChecklists.assignAll(checkListModel.trackedChecklists ?? []);

        log('Available To Me CheckListModel results count: ${checkListModel.results?.length}');

        // set next for pagination
        _nextAvailableUrl = checkListModel.next is String &&
                (checkListModel.next as String).isNotEmpty
            ? checkListModel.next
            : null;

        // Extract available_for_me data for Available To Me tab
        List<regular.Results> availableResults = [];
        if (checkListModel.results != null) {
          for (var result in checkListModel.results!) {
            log('Room ${result.roomId}: assignedToMe=${result.assignedToMe?.length}, availableForMe=${result.availableForMe?.length}');
            if (result.availableForMe != null &&
                result.availableForMe!.isNotEmpty) {
              availableResults.add(result);
            }
          }
        }

        availableToMeData.value = availableResults;
        log('Final Available To Me availableToMeData length: ${availableToMeData.length}');

        // Cache the data after successful fetch
        // await _cacheAvailableChecklists(projectId, flatID);

        // Prefetch next pages to surface more categories and at least 10 per room if possible
        await _prefetchAvailableInitial(minPerRoom: 10, maxPages: 5);
      } else {
        // If API fails, try loading from cache
        await _loadOfflineChecklistsForFlat(projectId, flatID);
        if (availableToMeData.isEmpty) {
          errorMessageAvailable.value =
              'Failed to load Available To Me checklist data. Status: ${response.statusCode}';
          log('Available To Me Error response: ${response.body}');
        }
      }
    } catch (e, stackTrace) {
      // On error, try loading from cache
      await _loadOfflineChecklistsForFlat(projectId, flatID);
      if (availableToMeData.isEmpty) {
        errorMessageAvailable.value =
            'Error loading Available To Me checklist data: $e';
        log('Available To Me Exception caught: $e');
        log('Stack trace: $stackTrace');
      }
    } finally {
      // isLoadingAvailable.value = false;
    }
  }

  // Load more for Assign To Me
  // Future loadMoreAssigned() async {
  //   if (_nextAssignedUrl == null || _nextAssignedUrl!.isEmpty || isLoadingMoreAssigned.value) return;
  //
  //   isLoadingMoreAssigned.value = true;
  //   try {
  //     final response = await getHttp(_nextAssignedUrl!);
  //     if (response.statusCode == 200) {
  //       final parsed = jsonDecode(response.body);
  //
  //       if (isIntializerUser) {
  //         final model = intializer.CheckListModelIntializer.fromJson(parsed);
  //         _nextAssignedUrl = model.next is String && (model.next as String).isNotEmpty ? model.next : null;
  //
  //         final List<regular.Results> incoming = [];
  //         if (model.results != null) {
  //           for (var result in model.results!) {
  //             if (result.checklists != null && result.checklists!.isNotEmpty) {
  //               final regs = result.checklists!
  //                   .map((checklist) => regular.Checklist(
  //                 id: checklist.id,
  //                 items: checklist.items != null
  //                     ? checklist.items!
  //                     .map((item) => regular.Items(
  //                   id: item.id,
  //                   options: item.options != null
  //                       ? item.options!
  //                       .map((option) => regular.Options(
  //                     id: option.id,
  //                     name: option.name,
  //                     choice: option.choice,
  //                     checklistItem: option.checklistItem,
  //                   ))
  //                       .toList()
  //                       : null,
  //                   roomId: item.roomId,
  //                   title: item.title,
  //                   description: item.description,
  //                   status: item.status,
  //                   ignoreNow: item.ignoreNow,
  //                   photoRequired: item.photoRequired,
  //                   checklist: item.checklist,
  //                   submissions: item.submissions,
  //                 ))
  //                     .toList()
  //                     : null,
  //                 name: checklist.name,
  //                 description: checklist.description,
  //                 status: checklist.status,
  //                 userGeneratedId: checklist.userGeneratedId,
  //                 projectId: checklist.projectId,
  //                 buildingId: checklist.buildingId,
  //                 zoneId: checklist.zoneId,
  //                 roomId: checklist.roomId,
  //                 flatId: checklist.flatId,
  //                 subzoneId: checklist.subzoneId,
  //                 levelId: checklist.levelId,
  //                 purposeId: checklist.purposeId,
  //                 phaseId: checklist.phaseId,
  //                 stageId: checklist.stageId,
  //                 category: checklist.category,
  //                 categoryLevel1: checklist.categoryLevel1,
  //                 categoryLevel2: checklist.categoryLevel2,
  //                 categoryLevel3: checklist.categoryLevel3,
  //                 categoryLevel4: checklist.categoryLevel4,
  //                 categoryLevel5: checklist.categoryLevel5,
  //                 categoryLevel6: checklist.categoryLevel6,
  //                 remarks: checklist.remarks,
  //                 createdById: checklist.createdById,
  //                 createdAt: checklist.createdAt,
  //                 updatedAt: checklist.updatedAt,
  //               ))
  //                   .toList();
  //
  //               incoming.add(regular.Results(
  //                 roomId: result.roomId,
  //                 roomDetails: result.roomDetails,
  //                 assignedToMe: regs,
  //                 availableForMe: [],
  //               ));
  //             }
  //           }
  //         }
  //         _mergeAssigned(incoming);
  //       } else {
  //         final model = regular.CheckListModelCSM.fromJson(parsed);
  //         _nextAssignedUrl = model.next is String && (model.next as String).isNotEmpty ? model.next : null;
  //
  //         final List<regular.Results> incoming = [];
  //         if (model.results != null) {
  //           for (var result in model.results!) {
  //             // if (result.assignedToMe != null && result.assignedToMe!.isNotEmpty) {
  //             //   incoming.add(result);
  //             // }
  //           }
  //         }
  //         _mergeAssigned(incoming);
  //       }
  //     }
  //   } catch (e, st) {
  //     log('loadMoreAssigned error: $e');
  //     log('stack: $st');
  //   } finally {
  //     isLoadingMoreAssigned.value = false;
  //   }
  // }

  Future loadMoreAssigned() async {
    if (_nextAssignedUrl == null ||
        _nextAssignedUrl!.isEmpty ||
        isLoadingMoreAssigned.value) return;

    isLoadingMoreAssigned.value = true;

    try {
      final response = await getHttp(_nextAssignedUrl!);

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);

        if (isIntializerUser) {
          final model = intializer.CheckListModelIntializer.fromJson(parsed);

          _nextAssignedUrl =
              model.next is String && (model.next as String).isNotEmpty
                  ? model.next
                  : null;

          final Map<int, List<regular.Checklist>> groupedByRoom = {};

          if (model.results != null) {
            for (var checklist in model.results!) {
              final regChecklist = regular.Checklist(
                id: checklist.id,
                items: checklist.items
                    ?.map((item) => regular.Items(
                          id: item.id,
                          options: item.options
                              ?.map((option) => regular.Options(
                                    id: option.id,
                                    name: option.name,
                                    choice: option.choice,
                                    checklistItem: option.checklistItem,
                                  ))
                              .toList(),
                          roomId: item.roomId,
                          title: item.title,
                          description: item.description,
                          status: item.status,
                          ignoreNow: item.ignoreNow,
                          photoRequired: item.photoRequired,
                          checklist: item.checklist,
                          submissions: item.submissions,
                        ))
                    .toList(),
                name: checklist.name,
                description: checklist.description,
                status: checklist.status,
                userGeneratedId: checklist.userGeneratedId,
                projectId: checklist.projectId,
                buildingId: checklist.buildingId,
                zoneId: checklist.zoneId,
                roomId: checklist.roomId,
                flatId: checklist.flatId,
                subzoneId: checklist.subzoneId,
                levelId: checklist.levelId,
                purposeId: checklist.purposeId,
                phaseId: checklist.phaseId,
                stageId: checklist.stageId,
                category: checklist.category,
                remarks: checklist.remarks,
                createdById: checklist.createdById,
                createdAt: checklist.createdAt,
                updatedAt: checklist.updatedAt,
              );

              final roomId = checklist.roomId ?? 0;

              groupedByRoom.putIfAbsent(roomId, () => []);
              groupedByRoom[roomId]!.add(regChecklist);
            }
          }

          final List<regular.Results> incoming = [];

          groupedByRoom.forEach((roomId, checklists) {
            incoming.add(
              regular.Results(
                roomId: roomId,
                roomDetails: null,
                assignedToMe: checklists,
                availableForMe: [],
              ),
            );
          });

          _mergeAssigned(incoming);
        }
      }
    } catch (e, st) {
      log('loadMoreAssigned error: $e');
      log('stack: $st');
    } finally {
      isLoadingMoreAssigned.value = false;
    }
  }

  // Load more for Available To Me
  // Future loadMoreAvailable() async {
  //   if (_nextAvailableUrl == null || _nextAvailableUrl!.isEmpty || isLoadingMoreAvailable.value) return;
  //
  //   isLoadingMoreAvailable.value = true;
  //   try {
  //     final response = await getHttp(_nextAvailableUrl!);
  //     if (response.statusCode == 200) {
  //       final parsed = jsonDecode(response.body);
  //
  //       if (isIntializerUser) {
  //         final model = intializer.CheckListModelIntializer.fromJson(parsed);
  //         _nextAvailableUrl = model.next is String && (model.next as String).isNotEmpty ? model.next : null;
  //
  //         final List<regular.Results> incoming = [];
  //         if (model.results != null) {
  //           for (var result in model.results!) {
  //             if (result.checklists != null && result.checklists!.isNotEmpty) {
  //               final regs = result.checklists!
  //                   .map((checklist) => regular.Checklist(
  //                 id: checklist.id,
  //                 items: checklist.items != null
  //                     ? checklist.items!
  //                     .map((item) => regular.Items(
  //                   id: item.id,
  //                   options: item.options != null
  //                       ? item.options!
  //                       .map((option) => regular.Options(
  //                     id: option.id,
  //                     name: option.name,
  //                     choice: option.choice,
  //                     checklistItem: option.checklistItem,
  //                   ))
  //                       .toList()
  //                       : null,
  //                   roomId: item.roomId,
  //                   title: item.title,
  //                   description: item.description,
  //                   status: item.status,
  //                   ignoreNow: item.ignoreNow,
  //                   photoRequired: item.photoRequired,
  //                   checklist: item.checklist,
  //                   submissions: item.submissions,
  //                 ))
  //                     .toList()
  //                     : null,
  //                 name: checklist.name,
  //                 description: checklist.description,
  //                 status: checklist.status,
  //                 userGeneratedId: checklist.userGeneratedId,
  //                 projectId: checklist.projectId,
  //                 buildingId: checklist.buildingId,
  //                 zoneId: checklist.zoneId,
  //                 roomId: checklist.roomId,
  //                 flatId: checklist.flatId,
  //                 subzoneId: checklist.subzoneId,
  //                 levelId: checklist.levelId,
  //                 purposeId: checklist.purposeId,
  //                 phaseId: checklist.phaseId,
  //                 stageId: checklist.stageId,
  //                 category: checklist.category,
  //                 categoryLevel1: checklist.categoryLevel1,
  //                 categoryLevel2: checklist.categoryLevel2,
  //                 categoryLevel3: checklist.categoryLevel3,
  //                 categoryLevel4: checklist.categoryLevel4,
  //                 categoryLevel5: checklist.categoryLevel5,
  //                 categoryLevel6: checklist.categoryLevel6,
  //                 remarks: checklist.remarks,
  //                 createdById: checklist.createdById,
  //                 createdAt: checklist.createdAt,
  //                 updatedAt: checklist.updatedAt,
  //               ))
  //                   .toList();
  //
  //               incoming.add(regular.Results(
  //                 roomId: result.roomId,
  //                 roomDetails: result.roomDetails,
  //                 assignedToMe: [],
  //                 availableForMe: regs,
  //               ));
  //             }
  //           }
  //         }
  //         _mergeAvailable(incoming);
  //       } else {
  //         final model = regular.CheckListModelCSM.fromJson(parsed);
  //         _nextAvailableUrl = model.next is String && (model.next as String).isNotEmpty ? model.next : null;
  //
  //         final List<regular.Results> incoming = [];
  //         if (model.results != null) {
  //           for (var result in model.results!) {
  //             // if (result.availableForMe != null && result.availableForMe!.isNotEmpty) {
  //             //   incoming.add(result);
  //             // }
  //           }
  //         }
  //         _mergeAvailable(incoming);
  //       }
  //     }
  //   } catch (e, st) {
  //     log('loadMoreAvailable error: $e');
  //     log('stack: $st');
  //   } finally {
  //     isLoadingMoreAvailable.value = false;
  //   }
  // }

  Future loadMoreAvailable() async {
    if (_nextAvailableUrl == null ||
        _nextAvailableUrl!.isEmpty ||
        isLoadingMoreAvailable.value) return;

    isLoadingMoreAvailable.value = true;

    try {
      final response = await getHttp(_nextAvailableUrl!);

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);

        if (isIntializerUser) {
          final model = intializer.CheckListModelIntializer.fromJson(parsed);

          _nextAvailableUrl =
              model.next is String && (model.next as String).isNotEmpty
                  ? model.next
                  : null;

          final Map<int, List<regular.Checklist>> groupedByRoom = {};

          if (model.results != null) {
            for (var checklist in model.results!) {
              final regChecklist = regular.Checklist(
                id: checklist.id,
                items: checklist.items
                    ?.map((item) => regular.Items(
                          id: item.id,
                          options: item.options
                              ?.map((option) => regular.Options(
                                    id: option.id,
                                    name: option.name,
                                    choice: option.choice,
                                    checklistItem: option.checklistItem,
                                  ))
                              .toList(),
                          roomId: item.roomId,
                          title: item.title,
                          description: item.description,
                          status: item.status,
                          ignoreNow: item.ignoreNow,
                          photoRequired: item.photoRequired,
                          checklist: item.checklist,
                          submissions: item.submissions,
                        ))
                    .toList(),
                name: checklist.name,
                description: checklist.description,
                status: checklist.status,
                userGeneratedId: checklist.userGeneratedId,
                projectId: checklist.projectId,
                buildingId: checklist.buildingId,
                zoneId: checklist.zoneId,
                roomId: checklist.roomId,
                flatId: checklist.flatId,
                subzoneId: checklist.subzoneId,
                levelId: checklist.levelId,
                purposeId: checklist.purposeId,
                phaseId: checklist.phaseId,
                stageId: checklist.stageId,
                category: checklist.category,
                remarks: checklist.remarks,
                createdById: checklist.createdById,
                createdAt: checklist.createdAt,
                updatedAt: checklist.updatedAt,
              );

              final roomId = checklist.roomId ?? 0;

              groupedByRoom.putIfAbsent(roomId, () => []);
              groupedByRoom[roomId]!.add(regChecklist);
            }
          }

          final List<regular.Results> incoming = [];

          groupedByRoom.forEach((roomId, checklists) {
            incoming.add(
              regular.Results(
                roomId: roomId,
                roomDetails: null,
                assignedToMe: [],
                availableForMe: checklists,
              ),
            );
          });

          _mergeAvailable(incoming);
        }
      }
    } catch (e, st) {
      log('loadMoreAvailable error: $e');
      log('stack: $st');
    } finally {
      isLoadingMoreAvailable.value = false;
    }
  }

  void _mergeAssigned(List<regular.Results> incoming) {
    final current = List<regular.Results>.from(checkListData);
    for (final inc in incoming) {
      final idx = current.indexWhere((r) => r.roomId == inc.roomId);
      if (idx >= 0) {
        final existing = current[idx];
        final mergedAssigned = [
          ...?existing.assignedToMe,
          ...?inc.assignedToMe,
        ];
        current[idx] = existing.copyWith(assignedToMe: mergedAssigned);
      } else {
        current.add(inc);
      }
    }
    checkListData.value = current
        .where((r) => r.assignedToMe != null && r.assignedToMe!.isNotEmpty)
        .toList();
  }

  void _mergeAvailable(List<regular.Results> incoming) {
    final current = List<regular.Results>.from(availableToMeData);
    for (final inc in incoming) {
      final idx = current.indexWhere((r) => r.roomId == inc.roomId);
      if (idx >= 0) {
        final existing = current[idx];
        final mergedAvailable = [
          ...?existing.availableForMe,
          ...?inc.availableForMe,
        ];
        current[idx] = existing.copyWith(availableForMe: mergedAvailable);
      } else {
        current.add(inc);
      }
    }
    availableToMeData.value = current
        .where((r) => r.availableForMe != null && r.availableForMe!.isNotEmpty)
        .toList();
  }

  // Prefetch helpers to improve initial UX: try to load more pages so that
  // (a) more categories (rooms) are visible immediately, and
  // (b) each room has up to [minPerRoom] items if available.
  Future _prefetchAssignedInitial(
      {int minPerRoom = 10, int maxPages = 5}) async {
    int pages = 0;
    int lastRoomCount = checkListData.length;

    while (pages < maxPages &&
        _nextAssignedUrl != null &&
        _nextAssignedUrl!.isNotEmpty) {
      await loadMoreAssigned();
      pages++;

      // If no new rooms were added and all rooms meet threshold, stop early
      final currentRoomCount = checkListData.length;
      if (currentRoomCount == lastRoomCount &&
          !_hasRoomBelowThreshold(checkListData, minPerRoom, assigned: true)) {
        break;
      }
      lastRoomCount = currentRoomCount;
    }
  }

  Future _prefetchAvailableInitial(
      {int minPerRoom = 10, int maxPages = 5}) async {
    int pages = 0;
    int lastRoomCount = availableToMeData.length;

    while (pages < maxPages &&
        _nextAvailableUrl != null &&
        _nextAvailableUrl!.isNotEmpty) {
      await loadMoreAvailable();
      pages++;

      final currentRoomCount = availableToMeData.length;
      if (currentRoomCount == lastRoomCount &&
          !_hasRoomBelowThreshold(availableToMeData, minPerRoom,
              assigned: false)) {
        break;
      }
      lastRoomCount = currentRoomCount;
    }
  }

  bool _hasRoomBelowThreshold(List<regular.Results> data, int minPerRoom,
      {required bool assigned}) {
    for (final r in data) {
      final len = assigned
          ? (r.assignedToMe?.length ?? 0)
          : (r.availableForMe?.length ?? 0);
      if (len > 0 && len < minPerRoom) return true;
    }
    return false;
  }

  // Method to start/initialize a checklist
  Future<bool> startChecklist(int checklistId) async {
    try {
      String url =
          '${ApplicationUrl.baseUrlCheckList}start-checklist/$checklistId/';
      log('Starting checklist with URL: $url');
      final response = await postHttp(url, '{}');
      log('Start checklist response status: ${response.statusCode}');
      log('Start checklist response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        log('Checklist started successfully!');
        // Remove only this checklist from in-memory and cached assigned list
        try {
          removeChecklistFromAssigned(checklistId);
          if (projectId != null && flatId != null) {
            await removeChecklistFromAssignedCache(
                projectId!, flatId!, checklistId);
            // Refresh Available To Me so the initialized checklist appears there
            try {
              if (isIntializerUser) {
                await fetchAvailableToMeIntializer(
                    projectId!, flatId!, phaseIDv!, levelIDv!, towerIDv!);
              } else {
                await fetchAvailableToMe(
                    projectId!, flatId!, phaseIDv!, levelIDv!, towerIDv!);
              }
            } catch (e) {
              log('Error refreshing Available To Me after start: $e');
            }
          }
        } catch (e) {
          log('Error updating caches after startChecklist: $e');
        }

        return true;
      } else {
        log('Failed to start checklist. Status: ${response.statusCode}');
        log('Error response: ${response.body}');
        return false;
      }
    } catch (e, stackTrace) {
      log('Exception while starting checklist: $e');
      log('Stack trace: $stackTrace');
      return false;
    }
  }

  // Method to submit answer for a question
  Future<bool> submitAnswer(int questionId, int optionId, String comment,
      {File? inspectorPhoto, List<File>? inspectorPhotos}) async {
    final token = await ApiServices.accessToken();
    try {
      String url =
          '${ApplicationUrl.baseUrlCheckList}Decsion-makeing-forSuer-Inspector/';
      final userRole = await LocalPreference.getRole();
      // Map field names based on role
      String remarkField = 'check_remark';
      String photoField = 'inspector_photo';
      String mediaMultiField = 'checker_media_multi';

      if (userRole == 'SUPERVISOR') {
        remarkField = 'supervisor_remarks';
        photoField = 'reviewer_photo';
        mediaMultiField = 'supervisor_media_multi';
      } else if (userRole == 'CHECKER') {
        remarkField = 'check_remark';
        photoField = 'inspector_photo';
        mediaMultiField = 'checker_media_multi';
      }

      // If more than one image is provided, send JSON with base64 list as per requirement
      final multiList = (inspectorPhotos ?? [])
        ..removeWhere((f) => f.path.isEmpty);
      if (multiList.length > 1) {
        final mediaList = <String>[];
        for (final f in multiList) {
          try {
            final bytes = await f.readAsBytes();
            final b64 = base64Encode(bytes);
            final isPng = f.path.toLowerCase().endsWith('.png');
            final prefix =
                isPng ? 'data:image/png;base64,' : 'data:image/jpeg;base64,';
            mediaList.add(prefix + b64);
          } catch (e) {
            log('Error encoding file ${f.path}: $e');
          }
        }

        final body = {
          'checklist_item_id': questionId,
          'role': userRole.toLowerCase(),
          'option_id': optionId,
          remarkField: comment,
          mediaMultiField: mediaList,
        };

        final response = await http.patch(
          Uri.parse(url),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode(body),
        );

        log('Submit answer (multi) role: $userRole, fields => remark:$remarkField, media_multi:$mediaMultiField count=${mediaList.length}');
        log('Submit answer (multi) response status: ${response.statusCode}');
        log('Body: ${response.body}');
        return response.statusCode == 200 || response.statusCode == 201;
      }

      // Default single image or none: keep multipart behavior
      var request = http.MultipartRequest('PATCH', Uri.parse(url));

      // Do not set Content-Type manually for MultipartRequest; it will set
      // the correct multipart/form-data boundary automatically.
      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      request.fields['checklist_item_id'] = questionId.toString();
      request.fields['role'] = userRole;
      request.fields['option_id'] = optionId.toString();
      request.fields[remarkField] = comment;

      if (inspectorPhoto != null) {
        request.files.add(
            await http.MultipartFile.fromPath(photoField, inspectorPhoto.path));
      }

      var response = await request.send();
      final responseBody = await response.stream.bytesToString();

      log('Submit answer role: $userRole, fields => remark:$remarkField, photo:$photoField');
      log('Submit answer response status: ${response.statusCode}');
      log('Body: $responseBody');

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e, stackTrace) {
      log('Exception: $e');
      log('Stack trace: $stackTrace');
      return false;
    }
  }

  // Call mark-as-done-maker API for MAKER role with optional remarks and media
  Future<bool> markAsDoneMaker(
    int checklistItemId, {
    String? makerRemarks,
    File? makerMedia,
    List<File>? makerMediaList,
  }) async {
    try {
      final token = await ApiServices.accessToken();
      final url = '${ApplicationUrl.baseUrlCheckList}done-maker/';
      // If more than one image, send JSON with maker_media_multi payload
      final multi = (makerMediaList ?? [])..removeWhere((f) => f.path.isEmpty);
      if (multi.length > 1) {
        final mediaList = <String>[];
        for (final f in multi) {
          try {
            final bytes = await f.readAsBytes();
            final b64 = base64Encode(bytes);
            final isPng = f.path.toLowerCase().endsWith('.png');
            final prefix =
                isPng ? 'data:image/png;base64,' : 'data:image/jpeg;base64,';
            mediaList.add(prefix + b64);
          } catch (e) {
            log('Error encoding maker file ${f.path}: $e');
          }
        }

        final body = {
          'checklist_item_id': checklistItemId,
          if (makerRemarks != null && makerRemarks.isNotEmpty)
            'maker_remark': makerRemarks,
          'maker_media_multi': mediaList,
        };

        final response = await http.post(
          Uri.parse(url),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode(body),
        );

        log('mark-as-done-maker (multi) status: ${response.statusCode}');
        log('mark-as-done-maker (multi) body: ${response.body}');
        return response.statusCode == 200 || response.statusCode == 201;
      }

      // Default single image or none: keep multipart
      final request = http.MultipartRequest('POST', Uri.parse(url));

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      request.fields['checklist_item_id'] = checklistItemId.toString();

      if (makerRemarks != null && makerRemarks.isNotEmpty) {
        // API expects 'maker_remark' (singular)
        request.fields['maker_remark'] = makerRemarks;
      }

      if (makerMedia != null) {
        request.files.add(
            await http.MultipartFile.fromPath('maker_media', makerMedia.path));
      }

      final response = await request.send();
      final body = await response.stream.bytesToString();

      log('mark-as-done-maker status: ${response.statusCode}');
      log('mark-as-done-maker body: $body');

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      log('Error in markAsDoneMaker: ${e.toString()}');
      return false;
    }
  }

  // Remove a checklist from assignedToMe by checklist id
  void removeChecklistFromAssigned(int checklistId) {
    final updatedResults = checkListData
        .map((result) {
          final updatedAssigned =
              result.assignedToMe?.where((c) => c.id != checklistId).toList();
          return result.copyWith(assignedToMe: updatedAssigned);
        })
        .where((result) =>
            result.assignedToMe != null && result.assignedToMe!.isNotEmpty)
        .toList();

    checkListData.value = updatedResults;
  }

  var initContext = Rxn<InitContextModel>();

  Future<void> fetchInitConTText(
      {required String projectID,
      required String phaseID,
      required String towerID,
      required String levelID,
      required String unitID}) async {
    try {
      String url =
          "${ApplicationUrl.baseUrlCheckList}init-context/?project_id=$projectID&phase_id=$phaseID&building_id=$towerID&tower_id=$towerID&level_id=$levelID&flat_id=$unitID";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        initContext.value = InitContextModel.fromJson(parsed);
        if (initContext.value?.message == "Template found") {
          await createLiveCheckList(
            buildingID: initContext.value?.buildingId.toString() ?? "",
            unitID: unitID,
            levelID: levelID,
            phaseID: phaseID,
            projectID: projectID,
            purposeID: initContext.value?.purposeId.toString() ?? "",
            stageID: initContext.value?.stageId.toString() ?? "",
          );
        }
      } else {
        log("${response.statusCode}");
      }
    } catch (e) {
      log(e.toString());
    }
  }

  Future<void> createLiveCheckList({
    required String buildingID,
    required String unitID,
    required String levelID,
    required String phaseID,
    required String projectID,
    required String purposeID,
    required String stageID,
  }) async {
    try {
      String url =
          "${ApplicationUrl.baseUrlCheckList}create-live-checklist-from-template/";
      final body = {
        "building_id": buildingID,
        "flat_id": unitID,
        "level_id": levelID,
        "phase_id": phaseID,
        "project_id": projectID,
        "purpose_id": purposeID,
        "stage_id": stageID,
        "tower_id": buildingID,
      };
      final response = await postHttpToken(url, jsonEncode(body));
      if (response.statusCode == 201) {
      } else {}
    } catch (e) {}
  }

  var floorData = Rxn<CheckListModelIntializer>();
  var result = <Checklist>[].obs;

  Future<void> fetchTransferChecklist(
      {required String projectID,
      required String phaseID,
      required String towerID,
      required String levelID}) async {
    try {
      String url =
          "${ApplicationUrl.baseUrlCheckList}transfer-getchchklist/?project_id=$projectID&tower_id=$towerID&building_id=$towerID&limit=50&offset=0&role_id=intializer&phase_id=$phaseID&level_id=$levelID";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        floorData.value = CheckListModelIntializer.fromJson(parsed);
        result.value = floorData.value?.results ?? [];
      } else {
        log("${response.statusCode}");
      }
    } catch (e) {
      log(e.toString());
    }
  }
}
