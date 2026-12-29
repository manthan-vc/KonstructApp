// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/checklist/controller/check_list_controller.dart';
import 'package:konstruct/widget/custom_material_button.dart';
import '../../../../widget/custom_text_t.dart';

import 'package:konstruct/src/checklist/model/check_list_model_csm.dart'
    as regular;


class AssignToMeScreen extends StatefulWidget {
  const AssignToMeScreen({
    super.key,
    required this.projectId,
    required this.flatID,
    required this.phaseID,
    required this.towerID,
    required this.levelID,
  });

  final String projectId;
  final String flatID;
  final String phaseID;
  final String towerID;
  final String levelID;

  @override
  State<AssignToMeScreen> createState() => _AssignToMeScreenState();
}

class _AssignToMeScreenState extends State<AssignToMeScreen>
    with AutomaticKeepAliveClientMixin {
  final CheckListController checkListController = Get.find();
  final Set<int> _locallyPending = <int>{};

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkListController.init(
          projectId: widget.projectId,
          flatID: widget.flatID,
          towerID: widget.towerID,
          phaseID: widget.phaseID,
          levelID: widget.levelID);
    });
    super.initState();
  }

  Future<void> _confirmAndInitializeAll() async {
    // Show initial loading to fetch all pages
    Get.dialog(
      const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
          ],
        ),
      ),
      barrierDismissible: false,
    );

    try {
      // Prefetch ALL remaining pages before gathering checklists
      await checkListController.prefetchAllAssignedPages();

      Get.back(); // Close loading dialog

      // Now gather all checklists from all loaded pages (including user-generated)
      final toInitialize = <dynamic>[];
      for (final res in checkListController.checkListData) {
        final lists = res.assignedToMe ?? [];
        for (final cl in lists) {
          final status = (cl.status ?? '').toString().toLowerCase();
          if (status.isEmpty ||
              status == 'not_started' ||
              status == 'created') {
            toInitialize.add(cl);
          }
        }
      }

      // Also check user-generated checklists (only not_started/created status)
      for (final item in checkListController.userGeneratedChecklists) {
        try {
          final map = Map<String, dynamic>.from(item as Map);
          final status = (map['status'] ?? '').toString().toLowerCase();
          if (status.isEmpty ||
              status == 'not_started' ||
              status == 'created') {
            toInitialize.add(map);
          }
        } catch (_) {}
      }

      if (toInitialize.isEmpty) {
        Get.snackbar(
          'Nothing to initialize',
          'No checklists are pending initialization.',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 2),
        );
        return;
      }

      // Show confirmation dialog
      Get.dialog(
        AlertDialog(
          title: const TText('Initialize All'),
          content: TText(
              'Initialize ${toInitialize.length} checklist(s) from all pages?'),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const TText('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Get.back();
                await _initializeAll(toInitialize);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorConstant.primary,
                foregroundColor: Colors.white,
              ),
              child: const TText('Initialize'),
            ),
          ],
        ),
      );
    } catch (e) {
      Get.back(); // Close loading dialog
      Get.snackbar(
        'Error',
        'Failed to fetch all checklists: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
      );
    }
  }

  Future<void> _initializeAll(List<dynamic> checklists) async {
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );
    int success = 0;
    int fail = 0;
    try {
      final online = await checkListController.isOnline();
      for (final cl in checklists) {
        int? checklistId;
        String? checklistName;

        if (cl is regular.Checklist) {
          checklistId = cl.id;
          checklistName = cl.name;
        } else if (cl is Map) {
          checklistId = cl['id'];
          checklistName = cl['name'];
        }

        if (checklistId == null) {
          fail++;
          continue;
        }

        final ok = await checkListController.initializeChecklist(checklistId,
            checklistName: checklistName);
        if (ok) {
          success++;
          if (online) {
            checkListController.removeChecklistFromAssigned(checklistId);
          } else {
            setState(() {
              _locallyPending.add(checklistId!);
            });
          }
        } else {
          fail++;
        }
      }
    } finally {
      Get.back();
    }

    Get.snackbar(
      'Initialize All',
      'Completed: $success, Failed: $fail',
      backgroundColor: success > 0 && fail == 0 ? Colors.green : Colors.orange,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 3),
    );

    // Refresh only if online to reflect server-side changes
    if (await checkListController.isOnline()) {
      await checkListController.init(
        projectId: widget.projectId,
        flatID: widget.flatID,
        levelID: widget.levelID,
        phaseID: widget.phaseID,
        towerID: widget.towerID,
      );
    }
  }

  @override
  bool get wantKeepAlive => true;

  Widget _buildEmptyState(String title, String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: ColorConstant.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 48, color: ColorConstant.primary),
          ),
          const SizedBox(height: 16),
          TText(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TText(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: ColorConstant.grey, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.error_outline, size: 48, color: Colors.red),
          ),
          const SizedBox(height: 16),
          TText(
            checkListController.errorMessage.value,
            textAlign: TextAlign.center,
            style: TextStyle(color: ColorConstant.grey),
          ),
          const SizedBox(height: 16),
          CustomMaterialButton(
            onPressed: () => checkListController.fetchCheckList(
                checkListController.projectId ?? '',
                checkListController.flatId ?? '',
                widget.phaseID,
                widget.levelID,
                widget.towerID),
            title: 'Retry',
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistCard(dynamic checklist) {
    // Handle both regular.Checklist and Map types
    int? checklistId;
    String? checklistName;
    String? checklistStatus;
    int? itemCount;

    if (checklist is regular.Checklist) {
      checklistId = checklist.id;
      checklistName = checklist.name;
      checklistStatus = checklist.status;
      itemCount = checklist.items?.length ?? 0;
    } else if (checklist is Map) {
      checklistId = checklist['id'];
      checklistName = checklist['name'];
      checklistStatus = checklist['status'];
      final items = checklist['items'];
      itemCount = items is List ? items.length : 0;
    }

    final statusColor = _getStatusColor(checklistStatus);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: ColorConstant.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE6EAF2)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            if (checklist is regular.Checklist) {
              checkListController.navigateToChecklistQuestion(checklist);
            } else {
              // Convert Map to regular.Checklist for navigation
              try {
                final converted = regular.Checklist.fromJson(
                    Map<String, dynamic>.from(checklist as Map));
                checkListController.navigateToChecklistQuestion(converted);
              } catch (e) {
                log('Error navigating to checklist: $e');
              }
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        Icons.assignment_outlined,
                        color: statusColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TText(
                        checklistName ?? 'Unnamed Checklist',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15.5,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: statusColor.withValues(alpha: 0.3)),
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
                            checklistStatus
                                    ?.replaceAll('_', ' ')
                                    .toUpperCase() ??
                                'Unknown',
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
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.checklist_rounded,
                              size: 14, color: Color(0xFF475569)),
                          const SizedBox(width: 5),
                          TText(
                            '$itemCount items',
                            style: const TextStyle(
                              color: Color(0xFF475569),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
                // Initialize button or Pending tag for Intializer users with offline support
                if (checkListController.isIntializerUser) ...[
                  const SizedBox(height: 16),
                  // Show pending immediately if locally queued; otherwise check persisted pending
                  if (_locallyPending.contains(checklistId ?? -1))
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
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
                          TText(
                            'Pending (will sync online)',
                            style: TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    FutureBuilder<bool>(
                      future: checkListController
                          .isChecklistPending(checklistId ?? -1),
                      builder: (context, snapshot) {
                        final isPending = snapshot.data == true;
                        if (isPending) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.orange.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.orange),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.sync,
                                    color: Colors.orange, size: 16),
                                SizedBox(width: 8),
                                TText(
                                  'Pending (will sync online)',
                                  style: TextStyle(
                                    color: Colors.orange,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        return CustomMaterialButton(
                          onPressed: () =>
                              _handleInitializeChecklist(checklist),
                          title: 'Initialize Checklist',
                        );
                      },
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoomTab(String roomName, List checklists) {
    if (checklists.isEmpty) {
      return _buildEmptyState(
        'No assigned checklists for $roomName',
        'No checklists found for this room type.',
        Icons.room_outlined,
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - 200 &&
            !checkListController.isLoadingMoreAssigned.value) {
          checkListController.loadMoreAssigned();
        }
        return false;
      },
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: checklists.length +
            (checkListController.isLoadingMoreAssigned.value ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < checklists.length) {
            return _buildChecklistCard(checklists[index]);
          }
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          );
        },
      ),
    );
  }

  void _handleInitializeChecklist(dynamic checklist) {
    String? checklistName;

    if (checklist is regular.Checklist) {
      checklistName = checklist.name;
    } else if (checklist is Map) {
      checklistName = checklist['name'];
    }

    Get.dialog(
      AlertDialog(
        title: const TText('Initialize Checklist'),
        content: TText(
          'Are you sure you want to initialize "${checklistName ?? 'this checklist'}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const TText('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              _performInitializeChecklist(checklist);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorConstant.primary,
              foregroundColor: Colors.white,
            ),
            child: const TText('Initialize'),
          ),
        ],
      ),
    );
  }

  void _performInitializeChecklist(dynamic checklist) async {
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );
    try {
      final online = await checkListController.isOnline();

      int? checklistId;
      String? checklistName;

      if (checklist is regular.Checklist) {
        checklistId = checklist.id;
        checklistName = checklist.name;
      } else if (checklist is Map) {
        checklistId = checklist['id'];
        checklistName = checklist['name'];
      }

      if (checklistId == null) {
        Get.back();
        Get.snackbar(
          'Error',
          'Invalid checklist data',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
          snackPosition: SnackPosition.TOP,
        );
        return;
      }

      bool success = await checkListController.initializeChecklist(
        checklistId,
        checklistName: checklistName,
      );
      Get.back();
      if (success) {
        if (online) {
          checkListController.removeChecklistFromAssigned(checklistId);
          await checkListController.init(
              projectId: widget.projectId,
              flatID: widget.flatID,
              towerID: widget.towerID,
              phaseID: widget.phaseID,
              levelID: widget.levelID);
        } else {
          setState(() {
            _locallyPending.add(checklistId!);
          });
        }
      } else {
        Get.snackbar(
          'Error',
          'Failed to initialize checklist "$checklistName". Please try again.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      Get.back();
      Get.snackbar(
        'Error',
        'An error occurred while initializing the checklist. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'in_progress':
      case 'work_in_progress':
        return ColorConstant.primary;
      case 'not_started':
      case 'created':
        return Colors.orange;
      case 'pending_for_inspector':
        return Colors.blue;
      default:
        return ColorConstant.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Obx(() {
      if (checkListController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (checkListController.errorMessage.isNotEmpty) {
        return _buildErrorState();
      }

      if (checkListController.checkListData.isEmpty &&
          checkListController.userGeneratedChecklists.isEmpty) {
        return _buildEmptyState(
          'No checklists available',
          'No checklists found for this unit.\nPlease check with your administrator.',
          Icons.assignment_outlined,
        );
      }

      // Get user-generated checklists from BOTH sources:
      // 1. From checkListData where room_id is null
      final userGeneratedFromResults = checkListController.checkListData
          .where((result) => result.roomId == null)
          .expand((result) => result.assignedToMe ?? [])
          .toList();

      // 2. From the separate userGeneratedChecklists array
      // FILTER by status: only show not_started, created, or empty status
      final userGeneratedFromArray = checkListController.userGeneratedChecklists
          .where((item) {
            try {
              final map = Map<String, dynamic>.from(item as Map);
              final status = (map['status'] ?? '').toString().toLowerCase();
              // Only include checklists that need initialization
              return status.isEmpty ||
                  status == 'not_started' ||
                  status == 'created';
            } catch (e) {
              log('Error filtering user-generated checklist: $e');
              return false;
            }
          })
          .map((item) {
            try {
              final map = Map<String, dynamic>.from(item as Map);
              return regular.Checklist.fromJson(map);
            } catch (e) {
              log('Error parsing user-generated checklist: $e');
              return null;
            }
          })
          .whereType<regular.Checklist>() // Filter out nulls
          .toList();

      // Combine both sources and remove duplicates by ID
      final combinedUserGenerated = [
        ...userGeneratedFromResults,
        ...userGeneratedFromArray,
      ].fold<List<regular.Checklist>>([], (list, item) {
        if (!list.any((existing) => existing.id == item.id)) {
          list.add(item);
        }
        return list;
      });

      int? resolveRoomId(regular.Checklist checklist) {
        if (checklist.roomId != null && checklist.roomId! > 0) {
          return checklist.roomId;
        }
        if (checklist.items != null) {
          for (final item in checklist.items!) {
            if (item.roomId != null && item.roomId! > 0) {
              return item.roomId;
            }
          }
        }
        return null;
      }

      // Segregate checklists into room-wise buckets (roomId -> checklists)
      // and keep only roomless checklists in unassignedUserChecklists.
      final Map<int, List<regular.Checklist>> roomChecklistsMap = {};
      final List<regular.Checklist> unassignedUserChecklists = [];

      void addChecklistToRoom(int roomId, regular.Checklist checklist) {
        final list = roomChecklistsMap.putIfAbsent(roomId, () => []);
        if (!list.any((existing) => existing.id == checklist.id)) {
          list.add(checklist);
        }
      }

      for (final result in checkListController.checkListData) {
        if (result.roomId != null &&
            result.roomId! > 0 &&
            result.assignedToMe != null) {
          for (final checklist in result.assignedToMe!) {
            final effectiveRoomId = resolveRoomId(checklist) ?? result.roomId!;
            addChecklistToRoom(effectiveRoomId, checklist);
          }
        }
      }

      for (final checklist in combinedUserGenerated) {
        final rId = resolveRoomId(checklist);
        if (rId != null) {
          addChecklistToRoom(rId, checklist);
        } else {
          if (!unassignedUserChecklists
              .any((existing) => existing.id == checklist.id)) {
            unassignedUserChecklists.add(checklist);
          }
        }
      }

      // Match room IDs against roomTypeList to get proper room names
      final filteredRoomTypes =
          checkListController.roomTypeList.where((roomType) {
        if (roomType.id == null) return false;
        final list = roomChecklistsMap[roomType.id];
        return list != null && list.isNotEmpty;
      }).toList();

      // Any roomIds present in checklists but missing from roomTypeList
      final knownRoomIds =
          filteredRoomTypes.map((rt) => rt.id).whereType<int>().toSet();
      final unknownRoomIds = roomChecklistsMap.keys
          .where((id) => !knownRoomIds.contains(id))
          .toList();

      // Check if we have any data at all
      final hasUserGenerated = unassignedUserChecklists.isNotEmpty;
      final hasRoomBased =
          filteredRoomTypes.isNotEmpty || unknownRoomIds.isNotEmpty;

      if (!hasUserGenerated && !hasRoomBased) {
        return _buildEmptyState(
          'No checklists available',
          'No checklists are currently assigned to you.\nPlease check with your administrator.',
          Icons.assignment_outlined,
        );
      }

      // Create tab list: Roomless Checklists (if any) + Room Types
      final List<({int? id, String name})> tabDescriptors = [
        if (hasUserGenerated) (id: null, name: 'My Checklists'),
        ...filteredRoomTypes.map(
          (rt) => (id: rt.id, name: rt.rooms ?? 'Unknown'),
        ),
        ...unknownRoomIds.map((id) => (id: id, name: 'Room $id')),
      ];
      final tabNames = tabDescriptors.map((t) => t.name).toList();

      return DefaultTabController(
        length: tabNames.length,
        child: _AssignedRoomTabTracker(
          tabDescriptors: tabDescriptors,
          onActiveRoomChanged: (id, name) {
            checkListController.activeAssignedRoomId.value = id;
            checkListController.activeAssignedRoomName.value = name;
          },
          child: Scaffold(
            backgroundColor: const Color(0xFFF5F7FB),
            body: Column(
              children: [
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: ColorConstant.white,
                    border: Border(
                      bottom: BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: TabBar(
                    isScrollable: true,
                    dividerColor: Colors.transparent,
                    labelColor: ColorConstant.primary,
                    tabAlignment: TabAlignment.start,
                    unselectedLabelColor: const Color(0xFF64748B),
                    indicator: BoxDecoration(
                      color: ColorConstant.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: ColorConstant.primary.withValues(alpha: 0.35),
                      ),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                    labelStyle: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                    tabs: tabNames
                        .map((name) => Tab(
                              height: 36,
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                child: TText(name),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      // Roomless user-generated checklists tab (if exists)
                      if (hasUserGenerated)
                        _buildRoomTab(
                            'My Checklists', unassignedUserChecklists),
                      // Room-based tabs
                      ...filteredRoomTypes.map((roomType) {
                        final roomChecklists =
                            roomChecklistsMap[roomType.id] ?? [];
                        return _buildRoomTab(
                          roomType.rooms ?? 'Unknown',
                          roomChecklists,
                        );
                      }),
                      ...unknownRoomIds.map((roomId) {
                        final roomChecklists = roomChecklistsMap[roomId] ?? [];
                        return _buildRoomTab('Room $roomId', roomChecklists);
                      }),
                    ],
                  ),
                ),
              ],
            ),
            floatingActionButton: checkListController.isIntializerUser
                ? FloatingActionButton.extended(
                    onPressed: _confirmAndInitializeAll,
                    backgroundColor: ColorConstant.primary,
                    icon: const Icon(Icons.playlist_add_check,
                        color: Colors.white),
                    label: const TText(
                      'Initialize All',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : null,
          ),
        ),
      );
    });
  }
}

class _AssignedRoomTabTracker extends StatefulWidget {
  const _AssignedRoomTabTracker({
    required this.tabDescriptors,
    required this.onActiveRoomChanged,
    required this.child,
  });

  final List<({int? id, String name})> tabDescriptors;
  final void Function(int? id, String? name) onActiveRoomChanged;
  final Widget child;

  @override
  State<_AssignedRoomTabTracker> createState() =>
      _AssignedRoomTabTrackerState();
}

class _AssignedRoomTabTrackerState extends State<_AssignedRoomTabTracker> {
  TabController? _tabController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ctrl = DefaultTabController.maybeOf(context);
    if (ctrl != _tabController) {
      _tabController?.removeListener(_syncActiveTab);
      _tabController = ctrl;
      _tabController?.addListener(_syncActiveTab);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncActiveTab();
    });
  }

  @override
  void didUpdateWidget(covariant _AssignedRoomTabTracker oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncActiveTab();
    });
  }

  void _syncActiveTab() {
    final ctrl = _tabController;
    if (ctrl == null || widget.tabDescriptors.isEmpty) return;
    final idx = ctrl.index.clamp(0, widget.tabDescriptors.length - 1);
    final selected = widget.tabDescriptors[idx];
    widget.onActiveRoomChanged(
      selected.id,
      selected.id == null ? null : selected.name,
    );
  }

  @override
  void dispose() {
    _tabController?.removeListener(_syncActiveTab);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
