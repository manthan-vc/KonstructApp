// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/src/home/model/project_by_user_model.dart';
import 'package:konstruct/widget/custom_dropdown.dart';
import 'package:konstruct/widget/mark_image_screen.dart';
import '../../../../checklist/model/add/checklist_category_model.dart';
import '../../new_forms/model/assign_user_role_model.dart';
import '../../new_forms/model/manual_floor_model.dart';
import '../../new_forms/model/manual_tower_model.dart';
import 'qcObservationController.dart';

// ── Design tokens ──────────────────────────────────────────────────────────
const _kBg = Color(0xFFEFF6FF); // blue-50
const _kCardBg = Colors.white;
const _kBorder = Color(0xFFBFDBFE); // blue-200
const _kLabelColor = Color(0xFF1E3A8A); // blue-900
const _kSubtitle = Color(0xFF64748B); // slate-500
const _kOrange = Color(0xFF2563EB); // blue-600  (accent — replaces orange)
const _kDark = Color(0xFF1E3A8A); // blue-900  (buttons / selected chips)

class QcObservation extends StatefulWidget {
  const QcObservation({super.key});

  @override
  State<QcObservation> createState() => _QcObservationState();
}

class _QcObservationState extends State<QcObservation> {
  late final QcObservationController controller;
  // Global assignees list (all items share the same maker pool)
  final _globalAssignees = <AssignUserRoleModel>[].obs;

  @override
  void initState() {
    super.initState();
    controller = Get.put(QcObservationController());
  }

  @override
  void dispose() {
    Get.delete<QcObservationController>();
    super.dispose();
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  String _formatUserName(String? firstName, String? lastName) {
    final first = (firstName ?? '').trim();
    final last = (lastName ?? '').trim();

    if (first.isEmpty && last.isEmpty) return '';
    if (first.isEmpty) return last;
    if (last.isEmpty) return first;
    if (first.toLowerCase() == last.toLowerCase()) return first;

    return '$first $last';
  }

  void _toggleGlobalAssignee(AssignUserRoleModel user) {
    final exists = _globalAssignees
        .any((e) => e.userId == user.userId && e.role == user.role);
    if (exists) {
      _globalAssignees
          .removeWhere((e) => e.userId == user.userId && e.role == user.role);
    } else {
      _globalAssignees.add(user);
    }
    // Sync to all items
    for (final item in controller.items) {
      item.selectedAssignees.value = List.from(_globalAssignees);
    }
  }

  bool _isValid() {
    if (controller.observationNameController.text.trim().isEmpty) return false;
    if (controller.selectedCategory.value == null) return false;
    if (_globalAssignees.isEmpty) return false;
    for (final item in controller.items) {
      if (item.gapTypeController.text.trim().isEmpty) return false;
      if (item.remarkController.text.trim().isEmpty) return false;
    }
    return true;
  }

  void _showMultiSelectAssigneesSheet(BuildContext context) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (controller.selectedProject.value == null) {
      Get.snackbar("Notice", "Please select a project first",
          backgroundColor: Colors.orange.shade100, colorText: Colors.black87);
      return;
    }

    final assignableUsers = controller.userList;

    if (assignableUsers.isEmpty) {
      Get.snackbar("Notice", "No assignees found for this project",
          backgroundColor: Colors.orange.shade100, colorText: Colors.black87);
      return;
    }

    final TextEditingController searchCtrl = TextEditingController();
    final RxString searchQuery = "".obs;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            return SafeArea(
              child: Column(
                children: [
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: 8, bottom: 8),
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Assign Users",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 2),
                            StatefulBuilder(
                              builder: (context, setSheetState) {
                                return Text(
                                  "${_globalAssignees.length} selected",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            StatefulBuilder(
                              builder: (context, setSheetState) {
                                final isAllSelected = _globalAssignees.length ==
                                    assignableUsers.length;
                                return TextButton(
                                  onPressed: () {
                                    setState(() {
                                      if (isAllSelected) {
                                        _globalAssignees.clear();
                                      } else {
                                        _globalAssignees.clear();
                                        _globalAssignees
                                            .addAll(assignableUsers);
                                      }
                                      for (final item in controller.items) {
                                        item.selectedAssignees.value =
                                            List.from(_globalAssignees);
                                      }
                                    });
                                    setSheetState(() {});
                                  },
                                  child: Text(
                                    isAllSelected
                                        ? "Deselect All"
                                        : "Select All",
                                    style: TextStyle(
                                      color: Colors.blue.shade700,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 20),
                              onPressed: () => Navigator.pop(ctx),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: TextField(
                      controller: searchCtrl,
                      onChanged: (val) =>
                          searchQuery.value = val.trim().toLowerCase(),
                      decoration: InputDecoration(
                        hintText: "Search assignees...",
                        prefixIcon: const Icon(Icons.search, size: 20),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide:
                              const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide:
                              const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Obx(() {
                      final filtered = assignableUsers.where((u) {
                        final name = _formatUserName(u.firstName, u.lastName)
                            .toLowerCase();
                        final role = (u.role ?? '').toLowerCase();
                        final q = searchQuery.value;
                        return name.contains(q) || role.contains(q);
                      }).toList();

                      if (filtered.isEmpty) {
                        return Center(
                          child: Text(
                            "No users found",
                            style: TextStyle(color: Colors.grey.shade500),
                          ),
                        );
                      }

                      return StatefulBuilder(
                        builder: (context, setSheetState) {
                          return ListView.separated(
                            controller: scrollController,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 4),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                            itemBuilder: (context, idx) {
                              final user = filtered[idx];
                              final formattedName = _formatUserName(
                                  user.firstName, user.lastName);
                              final displayName = formattedName.isNotEmpty
                                  ? formattedName
                                  : (user.role ?? 'User');
                              final isSelected = _globalAssignees.any((e) =>
                                  e.userId == user.userId &&
                                  e.role == user.role);

                              return CheckboxListTile(
                                value: isSelected,
                                activeColor: Colors.blue.shade600,
                                contentPadding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                secondary: CircleAvatar(
                                  radius: 18,
                                  backgroundColor: isSelected
                                      ? Colors.blue.shade100
                                      : Colors.grey.shade200,
                                  child: Text(
                                    displayName.isNotEmpty
                                        ? displayName[0].toUpperCase()
                                        : "M",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected
                                          ? Colors.blue.shade800
                                          : Colors.grey.shade700,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  displayName,
                                  style: TextStyle(
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: const Color(0xFF1E293B),
                                  ),
                                ),
                                subtitle: Text(
                                  user.role ?? "MAKER",
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade500),
                                ),
                                onChanged: (_) {
                                  _toggleGlobalAssignee(user);
                                  setState(() {});
                                  setSheetState(() {});
                                },
                              );
                            },
                          );
                        },
                      );
                    }),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text("Done",
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showImageSourceSheet(ObservationItemDraft item) {
    FocusManager.instance.primaryFocus?.unfocus();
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
                FocusManager.instance.primaryFocus?.unfocus();
                controller.pickImage(item, fromCamera: true);
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.photo_library_outlined, color: Colors.blue),
              title: const Text('Choose from Gallery (Multiple)'),
              onTap: () {
                Navigator.pop(context);
                FocusManager.instance.primaryFocus?.unfocus();
                controller.pickImage(item, fromCamera: false);
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Input decoration ──────────────────────────────────────────────────────
  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _kBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _kBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 1.5),
        ),
      );

  // ── Label widget ──────────────────────────────────────────────────────────
  Widget _label(String text, {bool required = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: RichText(
          text: TextSpan(
            text: text,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _kLabelColor,
              fontFamily: 'Inter',
            ),
            children: required
                ? const [
                    TextSpan(
                        text: ' *',
                        style: TextStyle(color: Colors.red, fontSize: 13))
                  ]
                : [],
          ),
        ),
      );

  // ── Section card wrapper ──────────────────────────────────────────────────
  Widget _card({required Widget child, EdgeInsets? padding}) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: _kCardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _kBorder),
        ),
        child: Padding(
          padding: padding ?? const EdgeInsets.all(20),
          child: child,
        ),
      );

  // ── Card header row ───────────────────────────────────────────────────────
  Widget _cardHeader(IconData icon, String title, {Widget? trailing}) => Row(
        children: [
          Icon(icon, size: 18, color: _kOrange),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _kDark,
                fontFamily: 'Inter',
              ),
            ),
          ),
          if (trailing != null) trailing,
        ],
      );

  Widget _loadingField(String text) => Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _kBorder),
        ),
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
            ),
          ],
        ),
      );

  Widget _disabledField(String hint) => Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        alignment: Alignment.centerLeft,
        child: Text(
          hint,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
          style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
        ),
      );

  // ── Dropdown wrapper ──────────────────────────────────────────────────────
  Widget _dropdownField<T>(
    String hint,
    RxList<T> items,
    Rxn<T> selected,
    String Function(T) label, {
    void Function(T?)? onChanged,
  }) =>
      CustomDropdown<T, QcObservationController>(
        hintText: hint,
        items: items,
        selectedItem: selected,
        getLabel: label,
        onChanged: onChanged,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: _kBg,
        elevation: 0,
        surfaceTintColor: _kBg,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, size: 22, color: _kDark),
        ),
      ),
      body: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        behavior: HitTestBehavior.opaque,
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Page header ────────────────────────────────────────
                Text(
                  'NEW REPORT',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _kOrange,
                    letterSpacing: 1.2,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Raise Observation',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: _kDark,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Log a site observation and assign it to the responsible maker.',
                  style: TextStyle(
                    fontSize: 13,
                    color: _kSubtitle,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 12),
                Obx(() {
                  final name = controller.selectedProject.value?.name ?? '';
                  if (name.isEmpty) return const SizedBox.shrink();
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _kBorder),
                    ),
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _kDark,
                        fontFamily: 'Inter',
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 20),

                // ── Section 1: Observation Location ────────────────────
                _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _cardHeader(
                          Icons.location_on_outlined, 'Observation location'),
                      const SizedBox(height: 20),

                      // 1. Project (Full Width)
                      _label('Project', required: true),
                      Obx(() {
                        if (controller.isLoadingProjects.value) {
                          return _loadingField('Loading Projects...');
                        }
                        if (controller.projects.isEmpty) {
                          return _disabledField('No data available');
                        }
                        return CustomDropdown<ProjectByUserModel,
                            QcObservationController>(
                          hintText: 'Select Project',
                          items: controller.projects,
                          selectedItem: controller.selectedProject,
                          getLabel: (p) => p.name ?? '',
                          onChanged: (p) {
                            if (p != null) {
                              controller.onProjectSelected(p);
                              setState(() {});
                            }
                          },
                        );
                      }),

                      const SizedBox(height: 16),

                      // 2. Observation Name (Full Width)
                      _label('Observation Name', required: true),
                      TextFormField(
                        controller: controller.observationNameController,
                        onChanged: (_) => setState(() {}),
                        decoration: _dec('Enter observation name'),
                      ),
                      const SizedBox(height: 16),

                      // 3. Category (Full Width)
                      _label('Category', required: true),
                      Obx(() {
                        if (controller.selectedProject.value == null) {
                          return _disabledField('Select Project first');
                        }
                        if (controller.isLoadingCategories.value) {
                          return _loadingField('Loading Categories...');
                        }
                        if (controller.categoryList.isEmpty) {
                          return _disabledField('No data available');
                        }
                        return _dropdownField<ChecklistCategoryModel>(
                          'Select Category',
                          controller.categoryList,
                          controller.selectedCategory,
                          (c) => c.name ?? '',
                          onChanged: (c) {
                            if (c != null) {
                              controller.onCategorySelected(c);
                              setState(() {});
                            }
                          },
                        );
                      }),
                      const SizedBox(height: 16),

                      // 4. Tower & Floor (Side-by-side)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _label('Tower'),
                                Obx(() {
                                  if (controller.selectedProject.value ==
                                      null) {
                                    return _disabledField(
                                        'Select Project first');
                                  }
                                  if (controller.isLoadingTowers.value) {
                                    return _loadingField('Loading Towers...');
                                  }
                                  if (controller.towerList.isEmpty) {
                                    return _disabledField('No data available');
                                  }
                                  return _dropdownField<ManualTowerModel>(
                                    'Select Tower',
                                    controller.towerList,
                                    controller.selectedTower,
                                    (t) => t.buildingName ?? '',
                                    onChanged: (t) {
                                      if (t != null) {
                                        controller.onTowerSelected(t);
                                        setState(() {});
                                      }
                                    },
                                  );
                                }),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _label('Floor'),
                                Obx(() {
                                  if (controller.selectedTower.value == null) {
                                    return _disabledField('Select Tower first');
                                  }
                                  if (controller.isLoadingFloors.value) {
                                    return _loadingField('Loading Floors...');
                                  }
                                  if (controller.floorList.isEmpty) {
                                    return _disabledField('No data available');
                                  }
                                  return _dropdownField<ManualFloorModel>(
                                    'Select Floor',
                                    controller.floorList,
                                    controller.selectedFloor,
                                    (f) => f.name ?? '',
                                    onChanged: (f) {
                                      if (f != null) {
                                        controller.selectedFloor.value = f;
                                        setState(() {});
                                      }
                                    },
                                  );
                                }),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ── Section 2: Observation Items ──────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.list_alt_outlined,
                            size: 18, color: _kOrange),
                        const SizedBox(width: 8),
                        const Text(
                          'Observation Items',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: _kDark,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () {
                        controller.addItem();
                        setState(() {});
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: _kDark,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.add, color: Colors.white, size: 16),
                            SizedBox(width: 4),
                            Text(
                              'Add Item',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Items list
                Obx(() => Column(
                      children: controller.items.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final item = entry.value;
                        return _observationItemCard(idx, item);
                      }).toList(),
                    )),

                // ── Section 3: Assign Observation(s) ─────────────────
                _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _cardHeader(Icons.person_add_alt_1_outlined,
                          'Assign Observation(s)'),
                      const SizedBox(height: 6),
                      const Text(
                        'Select one or more assignees to resolve these observations.',
                        style: TextStyle(
                          fontSize: 12,
                          color: _kSubtitle,
                          fontFamily: 'Inter',
                        ),
                      ),
                      const SizedBox(height: 14),
                      _label(
                        'Assign to',
                        required: true,
                      ),
                      InkWell(
                        onTap: () => _showMultiSelectAssigneesSheet(context),
                        child: Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _kBorder,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _globalAssignees.isEmpty
                                    ? Text(
                                        controller.selectedProject.value == null
                                            ? "Select project first"
                                            : "Select assignee(s)",
                                        style: TextStyle(
                                          color: Colors.grey.shade400,
                                          fontSize: 13,
                                        ),
                                      )
                                    : Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        children: _globalAssignees.map((user) {
                                          final formattedName = _formatUserName(
                                              user.firstName, user.lastName);
                                          final displayName =
                                              formattedName.isNotEmpty
                                                  ? formattedName
                                                  : (user.role ?? 'User');
                                          return Container(
                                            padding: const EdgeInsets.only(
                                                left: 8,
                                                right: 4,
                                                top: 4,
                                                bottom: 4),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFEFF6FF),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              border: Border.all(
                                                color: const Color(0xFFBFDBFE),
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  displayName,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w500,
                                                    color: Color(0xFF1D4ED8),
                                                  ),
                                                ),
                                                const SizedBox(width: 4),
                                                InkWell(
                                                  onTap: () =>
                                                      _toggleGlobalAssignee(
                                                          user),
                                                  child: const Icon(
                                                    Icons.close,
                                                    size: 14,
                                                    color: Color(0xFF1D4ED8),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                      ),
                              ),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Color(0xFF64748B),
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
        }),
      ),

      // ── Bottom submit bar ──────────────────────────────────────────
      bottomNavigationBar: Obx(() {
        if (controller.isLoading.value) return const SizedBox.shrink();
        final valid = _isValid();
        return SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: _kBorder)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(13),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: (!valid || controller.isSubmitting.value)
                        ? null
                        : () => controller.submitObservation(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kOrange,
                      disabledBackgroundColor:
                          const Color(0xFFBFDBFE), // blue-200
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                    child: controller.isSubmitting.value
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  controller.submitStatus.value.isNotEmpty
                                      ? controller.submitStatus.value
                                      : 'Submitting...',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'Inter',
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          )
                        : const Text(
                            'Submit Observation',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Inter',
                            ),
                          ),
                  ),
                ),
                if (!valid) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Complete the required location, item, and assignee fields.',
                      style: TextStyle(
                        fontSize: 11,
                        color: _kSubtitle,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      }),
    );
  }

  // ── Observation Item Card ─────────────────────────────────────────────────
  Widget _observationItemCard(int idx, ObservationItemDraft item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _kCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              children: [
                Text(
                  'Observation #${idx + 1}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _kDark,
                    fontFamily: 'Inter',
                  ),
                ),
                const Spacer(),
                if (controller.items.length > 1)
                  GestureDetector(
                    onTap: () {
                      controller.removeItem(idx);
                      setState(() {});
                    },
                    child: Icon(Icons.delete_outline,
                        color: Colors.red.shade400, size: 20),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: _kBorder),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Row: Repetition + Gap Type
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Repetition'),
                          TextFormField(
                            controller: item.repetitionController,
                            onChanged: (_) => setState(() {}),
                            decoration: _dec('Example: First occurrence'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Gap Type', required: true),
                          TextFormField(
                            controller: item.gapTypeController,
                            onChanged: (_) => setState(() {}),
                            decoration: _dec('Example: Unsafe Condition'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Description
                _label('Description', required: true),
                TextFormField(
                  controller: item.remarkController,
                  maxLines: 4,
                  onChanged: (_) => setState(() {}),
                  decoration: _dec('Describe the observation in detail.'),
                ),
                const SizedBox(height: 16),

                // Resolution Advised
                _label('Resolution Advised'),
                TextFormField(
                  controller: item.resolutionController,
                  maxLines: 3,
                  decoration:
                      _dec('Describe the recommended corrective action.'),
                ),
                const SizedBox(height: 16),

                // Observation Photos
                _label('Observation Photos'),
                Obx(() => Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...item.attachments
                            .asMap()
                            .entries
                            .map((e) => _photoThumb(item, e.key, e.value)),
                        _addPhotoButton(item),
                      ],
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _photoThumb(ObservationItemDraft item, int idx, File file) => Stack(
        children: [
          GestureDetector(
            onTap: () async {
              FocusManager.instance.primaryFocus?.unfocus();
              final markedFile = await Get.to<File?>(
                () => MarkImageScreen(imageFile: file),
              );
              FocusManager.instance.primaryFocus?.unfocus();
              if (markedFile != null) {
                final compressed =
                    await controller.compressImageIfNeeded(markedFile);
                item.attachments[idx] = compressed;
              }
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(file, width: 72, height: 72, fit: BoxFit.cover),
            ),
          ),
          Positioned(
            top: -2,
            right: -2,
            child: GestureDetector(
              onTap: () {
                FocusManager.instance.primaryFocus?.unfocus();
                controller.removeAttachment(item, idx);
              },
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 12, color: Colors.white),
              ),
            ),
          ),
        ],
      );

  Widget _addPhotoButton(ObservationItemDraft item) => GestureDetector(
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
          _showImageSourceSheet(item);
        },
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _kBorder, style: BorderStyle.solid),
          ),
          child: Icon(Icons.camera_alt_outlined,
              color: Colors.grey.shade400, size: 22),
        ),
      );
}
