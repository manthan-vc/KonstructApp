// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/checklist/controller/check_list_controller.dart';
import '../../../../widget/custom_text_t.dart';

import 'package:konstruct/src/checklist/model/check_list_model_csm.dart'
    as regular;

class AvailableToMeScreen extends StatefulWidget {
  const AvailableToMeScreen({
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
  State<AvailableToMeScreen> createState() => _AvailableToMeScreenState();
}

class _AvailableToMeScreenState extends State<AvailableToMeScreen>
    with
        TickerProviderStateMixin,
        AutomaticKeepAliveClientMixin<AvailableToMeScreen> {
  final CheckListController checkListController =
      Get.find<CheckListController>();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkListController.init(
          projectId: widget.projectId,
          flatID: widget.flatID,
          levelID: widget.levelID,
          phaseID: widget.phaseID,
          towerID: widget.towerID);
    });
    super.initState();
  }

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
            checkListController.errorMessageAvailable.value,
            textAlign: TextAlign.center,
            style: TextStyle(color: ColorConstant.grey),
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
    String? checklistDescription;
    int? itemCount;

    if (checklist is regular.Checklist) {
      checklistId = checklist.id;
      checklistName = checklist.name;
      checklistStatus = checklist.status;
      checklistDescription = checklist.description;
      itemCount = checklist.items?.length ?? 0;
    } else if (checklist is Map) {
      checklistId = checklist['id'];
      checklistName = checklist['name'];
      checklistStatus = checklist['status'];
      checklistDescription = checklist['description'];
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
                        Icons.fact_check_outlined,
                        color: statusColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TText(
                            checklistName ?? 'N/A',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15.5,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          if (checklistDescription != null &&
                              checklistDescription.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            TText(
                              checklistDescription,
                              style: const TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ],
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
                                    ?.toString()
                                    .replaceAll('_', ' ')
                                    .toUpperCase() ??
                                'N/A',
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
              ],
            ),
          ),
        ),
      ),
    );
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

  Widget _buildRoomTab(String roomName, List<dynamic> checklists) {
    if (checklists.isEmpty) {
      return _buildEmptyState(
        'No available checklists for $roomName',
        'No checklists found for this room type.',
        Icons.room_outlined,
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - 200 &&
            !checkListController.isLoadingMoreAvailable.value) {
          checkListController.loadMoreAvailable();
        }
        return false;
      },
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: checklists.length +
            (checkListController.isLoadingMoreAvailable.value ? 1 : 0),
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

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Obx(() {
      if (checkListController.isLoadingAvailable.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (checkListController.errorMessageAvailable.isNotEmpty) {
        return _buildErrorState();
      }

      // Get user-generated checklists from BOTH sources:
      // 1. From availableToMeData where room_id is null
      final userGeneratedFromResults = checkListController.availableToMeData
          .where((result) => result.roomId == null)
          .expand((result) => result.availableForMe ?? [])
          .toList();

      // 2. From the separate userGeneratedChecklists array
      // FILTER by status: exclude not_started, created, completed
      final userGeneratedFromArray = checkListController.userGeneratedChecklists
          .where((item) {
            try {
              final map = Map<String, dynamic>.from(item as Map);
              final status = (map['status'] ?? '').toString().toLowerCase();
              // Include active and completed user-generated checklists
              // Exclude: not_started, created
              return status != 'not_started' &&
                  status != 'created' &&
                  status.isNotEmpty;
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

      // 3. From tracked_checklists (submitted checklists that should remain visible in this list)
      final trackedFromArray = checkListController.trackedChecklists
          .map((item) {
            try {
              if (item is regular.Checklist) return item;
              final map = Map<String, dynamic>.from(item as Map);
              return regular.Checklist.fromJson(map);
            } catch (e) {
              log('Error parsing tracked checklist: $e');
              return null;
            }
          })
          .whereType<regular.Checklist>()
          .toList();

      // Combine all sources and remove duplicates by ID
      final combinedUserGenerated = [
        ...userGeneratedFromResults,
        ...userGeneratedFromArray,
        ...trackedFromArray,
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

      for (final result in checkListController.availableToMeData) {
        if (result.roomId != null &&
            result.roomId! > 0 &&
            result.availableForMe != null) {
          for (final checklist in result.availableForMe!) {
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
          'No available checklists',
          'No checklists are currently available for you.\nPlease check back later.',
          Icons.assignment_outlined,
        );
      }

      // Create tab list: Roomless Checklists (if any) + Room Types
      final List<({int? id, String name})> tabDescriptors = [
        if (hasUserGenerated) (id: null, name: 'Checklists'),
        ...filteredRoomTypes.map(
          (rt) => (id: rt.id, name: rt.rooms ?? 'Unknown'),
        ),
        ...unknownRoomIds.map((id) => (id: id, name: 'Room $id')),
      ];
      final tabNames = tabDescriptors.map((t) => t.name).toList();

      return DefaultTabController(
        length: tabNames.length,
        child: _AvailableRoomTabTracker(
          tabDescriptors: tabDescriptors,
          onActiveRoomChanged: (id, name) {
            checkListController.activeAvailableRoomId.value = id;
            checkListController.activeAvailableRoomName.value = name;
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
                            roomType.rooms ?? 'Unknown', roomChecklists);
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
          ),
        ),
      );
    });
  }
}

class _AvailableRoomTabTracker extends StatefulWidget {
  const _AvailableRoomTabTracker({
    required this.tabDescriptors,
    required this.onActiveRoomChanged,
    required this.child,
  });

  final List<({int? id, String name})> tabDescriptors;
  final void Function(int? id, String? name) onActiveRoomChanged;
  final Widget child;

  @override
  State<_AvailableRoomTabTracker> createState() =>
      _AvailableRoomTabTrackerState();
}

class _AvailableRoomTabTrackerState extends State<_AvailableRoomTabTracker> {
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
  void didUpdateWidget(covariant _AvailableRoomTabTracker oldWidget) {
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
