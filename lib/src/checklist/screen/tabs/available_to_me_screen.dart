import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/checklist/controller/check_list_controller.dart';
import 'package:konstruct/src/checklist/model/check_list_model_csm.dart' as regular;
import '../../../../widget/custom_text_t.dart';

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
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin<AvailableToMeScreen> {
  final CheckListController checkListController = Get.find<CheckListController>();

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
        towerID: widget.towerID
      );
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

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: ColorConstant.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: ColorConstant.grey.withValues(alpha: 0.1),
            blurRadius: 10,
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
                final converted = regular.Checklist.fromJson(Map<String, dynamic>.from(checklist as Map));
                checkListController.navigateToChecklistQuestion(converted);
              } catch (e) {
                log('Error navigating to checklist: $e');
              }
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TText(
                        checklistName ?? 'N/A',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _getStatusColor(checklistStatus),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TText(
                        checklistStatus?.toString().toUpperCase() ?? 'N/A',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                if (checklistDescription != null && checklistDescription.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  TText(
                    checklistDescription,
                    style: TextStyle(
                      color: ColorConstant.grey,
                      fontSize: 14,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.list_alt, size: 16, color: ColorConstant.grey),
                    const SizedBox(width: 4),
                    TText(
                      '$itemCount items',
                      style: TextStyle(
                        color: ColorConstant.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.arrow_forward_ios, size: 16, color: ColorConstant.grey),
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
        if (notification.metrics.pixels >= notification.metrics.maxScrollExtent - 200 &&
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
          // Only include checklists that are in progress (already initialized)
          // Exclude: not_started, created, completed
          return status != 'not_started' &&
              status != 'created' &&
              status != 'completed' &&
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

      // Combine both sources and remove duplicates by ID
      final userGeneratedChecklists = [
        ...userGeneratedFromResults,
        ...userGeneratedFromArray,
      ].fold<List<regular.Checklist>>([], (list, item) {
        if (!list.any((existing) => existing.id == item.id)) {
          list.add(item);
        }
        return list;
      });

      // Get room-based checklists (where room_id is not null)
      final roomBasedData = checkListController.availableToMeData
          .where((result) => result.roomId != null)
          .toList();

      // Filter room types with valid room IDs
      final filteredRoomTypes = checkListController.roomTypeList.where((roomType) {
        if (roomType.id == null) return false;

        return roomBasedData.any((result) {
          if (result.roomId == null) return false;

          return roomType.id == result.roomId &&
              result.availableForMe != null &&
              result.availableForMe!.isNotEmpty;
        });
      }).toList();

      // Check if we have any data at all
      final hasUserGenerated = userGeneratedChecklists.isNotEmpty;
      final hasRoomBased = filteredRoomTypes.isNotEmpty;

      if (!hasUserGenerated && !hasRoomBased) {
        return _buildEmptyState(
          'No available checklists',
          'No checklists are currently available for you.\nPlease check back later.',
          Icons.assignment_outlined,
        );
      }

      // Create tab list: User Generated + Room Types
      final List<String> tabNames = [];
      if (hasUserGenerated) {
        tabNames.add('Checklists');
      }
      tabNames.addAll(filteredRoomTypes.map((rt) => rt.rooms ?? 'Unknown'));

      return DefaultTabController(
        length: tabNames.length,
        child: Scaffold(
          body: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: ColorConstant.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: ColorConstant.grey.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TabBar(
                  isScrollable: true,
                  labelColor: ColorConstant.primary,
                  tabAlignment: TabAlignment.start,
                  unselectedLabelColor: ColorConstant.grey,
                  indicatorColor: ColorConstant.primary,
                  indicatorWeight: 3,
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                  tabs: tabNames.map((name) => Tab(child: TText(name),)).toList(),
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    // User-generated checklists tab (if exists)
                    if (hasUserGenerated)
                      _buildRoomTab('My Checklists', userGeneratedChecklists),
                    // Room-based tabs
                    ...filteredRoomTypes.map((roomType) {
                      List<dynamic> filteredChecklists = [];

                      for (var result in roomBasedData) {
                        if (result.availableForMe != null &&
                            result.roomId != null &&
                            roomType.id != null &&
                            result.roomId == roomType.id) {
                          filteredChecklists.addAll(result.availableForMe!);
                        }
                      }

                      return _buildRoomTab(
                          roomType.rooms ?? 'Unknown', filteredChecklists);
                    }).toList(),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}