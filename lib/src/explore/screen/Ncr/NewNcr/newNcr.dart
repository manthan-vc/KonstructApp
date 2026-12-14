// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:signature/signature.dart';

// Project imports:
import 'package:konstruct/src/explore/screen/Ncr/NewNcr/newNcrController.dart';
import 'package:konstruct/src/home/model/project_by_user_model.dart';
import 'package:konstruct/src/project/model/tower_model.dart';

class NewNcr extends StatefulWidget {
  const NewNcr({super.key});

  @override
  State<NewNcr> createState() => _NewNcrState();
}

class _NewNcrState extends State<NewNcr> {
  final NewNcrController controller = Get.put(NewNcrController());

  String _formatUserName(Map<String, dynamic> user) {
    final first = (user['first_name'] ?? '').toString().trim();
    final last = (user['last_name'] ?? '').toString().trim();
    if (first.isNotEmpty && last.isNotEmpty) {
      if (first.toLowerCase() == last.toLowerCase()) {
        return first;
      }
      return "$first $last";
    }
    if (first.isNotEmpty) return first;
    if (last.isNotEmpty) return last;
    final username = (user['username'] ?? user['name'] ?? '').toString().trim();
    return username.isNotEmpty ? username : 'Unknown';
  }

  String _formatUserRole(Map<String, dynamic> user) {
    if (user['role'] != null && user['role'].toString().trim().isNotEmpty) {
      return user['role'].toString();
    }
    if (user['roles'] is List && (user['roles'] as List).isNotEmpty) {
      return (user['roles'] as List).join(', ');
    }
    return '';
  }

  Future<void> pickTargetDate() async {
    final DateTime now = DateTime.now();
    final DateTime tomorrow = DateTime(now.year, now.month, now.day + 1);

    DateTime initial = tomorrow;
    if (controller.targetDateController.text.isNotEmpty) {
      try {
        final parts = controller.targetDateController.text.split('-');
        if (parts.length == 3) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          final parsed = DateTime(year, month, day);
          if (!parsed.isBefore(DateTime(now.year, now.month, now.day))) {
            initial = parsed;
          }
        }
      } catch (_) {}
    }

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      controller.targetDateController.text =
          "${pickedDate.day.toString().padLeft(2, '0')}-"
          "${pickedDate.month.toString().padLeft(2, '0')}-"
          "${pickedDate.year}";
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F5F9), // Faint grey background
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.black87),
          title: const Text(
            "NCR Form",
            style: TextStyle(
                color: Colors.black87,
                fontSize: 18,
                fontWeight: FontWeight.w600),
          ),
        ),
        body: Form(
          key: controller.formKey,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildSection(
                  "A",
                  "A. Basic Information",
                  [
                    responsiveRow(
                      inputField("Non-Conformity Related To",
                          "e.g. Concrete Work, Safety, Material Inspection",
                          controller: controller.nonConformityRelatedToCtrl,
                          isRequired: true),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          titleText("Classification", isRequired: true),
                          const SizedBox(height: 6),
                          Obx(() => Row(
                                children: [
                                  customRadioButton("Major", Colors.red),
                                  const SizedBox(width: 16),
                                  customRadioButton("Minor", Colors.green),
                                ],
                              )),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Obx(() {
                      return responsiveRow(
                        dropdownFieldCustom<ProjectByUserModel>(
                          "Project",
                          "Select project",
                          controller.projects,
                          controller.selectedProject.value,
                          (val) {
                            controller.selectedProject.value = val;
                            if (val != null && val.id != null) {
                              controller.fetchTowers(val.id.toString());
                              controller.fetchUsers(val.id.toString());
                            }
                          },
                          (item) => item.name ?? 'Unknown',
                          isRequired: true,
                        ),
                        dropdownFieldCustom<TowerModel>(
                          "Tower",
                          "Select project first",
                          controller.towers,
                          controller.selectedTower.value,
                          (val) {
                            controller.selectedTower.value = val;
                          },
                          (item) => item.name ?? 'Unknown',
                          isRequired: true,
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                    responsiveRow(
                      inputField(
                        "NCR No",
                        "e.g. NCR-001",
                        controller: controller.ncrNoCtrl,
                        isRequired: false,
                      ),
                      inputField(
                        "Location",
                        "e.g. Floor 3, Room 302",
                        controller: controller.locationCtrl,
                        isRequired: false,
                      ),
                    ),
                    const SizedBox(height: 16),
                    inputField(
                      "Identification of Non-Conformance",
                      "Describe the non-conformance in detail",
                      controller: controller.identificationCtrl,
                      maxLines: 3,
                      isRequired: true,
                    ),
                  ],
                ),
                buildSection(
                  "B",
                  "B. Root Cause Analysis",
                  [
                    inputField(
                      "Root Cause Analysis",
                      "Explain the root cause",
                      controller: controller.rootCauseCtrl,
                      maxLines: 3,
                      isRequired: true,
                    ),
                    const SizedBox(height: 16),
                    uploadPhotoBoxDash(),
                  ],
                ),
                buildSection(
                  "C",
                  "C. Correction Details",
                  [
                    inputField(
                      "Correction",
                      "Immediate correction taken",
                      controller: controller.correctionCtrl,
                      maxLines: 3,
                      isRequired: true,
                    ),
                    const SizedBox(height: 16),
                    inputField(
                      "Corrective Action",
                      "",
                      controller: controller.correctiveActionCtrl,
                      maxLines: 3,
                      isRequired: true,
                    ),
                    const SizedBox(height: 16),
                    inputField(
                      "Preventive Action",
                      "",
                      controller: controller.preventiveActionCtrl,
                      maxLines: 3,
                      isRequired: false,
                    ),
                  ],
                ),
                buildSection(
                  "D",
                  "D. Responsibility & Assignment",
                  [
                    responsiveRow(
                      inputField(
                        "Follow-up Responsibility",
                        "e.g. Site Engineer",
                        controller: controller.followUpCtrl,
                        isRequired: true,
                      ),
                      inputField(
                        "Verification Responsibility",
                        "e.g. QA/QC Engineer",
                        controller: controller.verificationCtrl,
                        isRequired: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    responsiveRow(
                      dropdownField(),
                      dateField("Target Date of Compliance", "07/22/2026"),
                    ),
                  ],
                ),
                // E. Submission (Kept as requested)
                buildSection(
                  "E",
                  "E. Submission",
                  [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        titleText("Digital Signature", isRequired: true),
                        InkWell(
                          onTap: () {
                            controller.signatureController.clear();
                          },
                          child: const Text(
                            "Clear Signature",
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    signatureBox(),
                  ],
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: Obx(() => ElevatedButton(
                    onPressed: controller.isSubmitting.value
                        ? null
                        : () {
                            controller.submitNcr();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade600,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: controller.isSubmitting.value
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "Submit",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  )),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildSection(String letter, String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    letter,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF1E293B),
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Color(0xFFE5E7EB), height: 1),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget responsiveRow(Widget child1, Widget child2) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              child1,
              const SizedBox(height: 16),
              child2,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: child1),
            const SizedBox(width: 16),
            Expanded(child: child2),
          ],
        );
      },
    );
  }

  Widget dropdownFieldCustom<T>(
      String title,
      String hint,
      List<T> items,
      T? selectedValue,
      ValueChanged<T?> onChanged,
      String Function(T) labelBuilder,
      {bool isRequired = false}) {
    final bool hasValidValue =
        selectedValue == null || items.contains(selectedValue);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        titleText(title, isRequired: isRequired),
        const SizedBox(height: 6),
        DropdownButtonFormField<T>(
          value: hasValidValue ? selectedValue : null,
          decoration: inputDecoration(hint),
          icon: const Icon(Icons.keyboard_arrow_down, size: 20),
          validator: isRequired
              ? (val) {
                  if (val == null) return "Required field";
                  return null;
                }
              : null,
          items: items.map((item) {
            return DropdownMenuItem<T>(
              value: item,
              child: Text(
                labelBuilder(item),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget customRadioButton(String value, Color textColor) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Radio<String>(
          value: value,
          groupValue: controller.ncrType.value,
          activeColor: Colors.blue.shade600,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
          onChanged: (val) {
            if (val != null) {
              controller.ncrType.value = val;
            }
          },
        ),
        const SizedBox(width: 6),
        Text(
          value,
          style: TextStyle(
            color: textColor,
            fontSize: 16, // matched to image roughly
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget dateField(String title, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        titleText(title, isRequired: true),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller.targetDateController,
          readOnly: true,
          onTap: pickTargetDate,
          validator: (val) {
            if (val == null || val.trim().isEmpty) return "Required field";
            return null;
          },
          decoration: inputDecoration(hint).copyWith(
            suffixIcon: IconButton(
              icon: const Icon(Icons.calendar_today_outlined, size: 18),
              onPressed: pickTargetDate,
            ),
          ),
        ),
      ],
    );
  }

  void _showMultiSelectMakersSheet(BuildContext context) {
    if (controller.selectedProject.value == null) {
      Get.snackbar("Notice", "Please select a project first",
          backgroundColor: Colors.orange.shade100, colorText: Colors.black87);
      return;
    }

    if (controller.usersList.isEmpty) {
      Get.snackbar("Notice", "No makers found for this project",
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
                            Obx(() => Text(
                                  "${controller.selectedUsers.length} user(s) selected",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                )),
                          ],
                        ),
                        Row(
                          children: [
                            TextButton(
                              onPressed: () {
                                if (controller.selectedUsers.length ==
                                    controller.usersList.length) {
                                  controller.clearSelectedUsers();
                                } else {
                                  controller.selectAllUsers();
                                }
                              },
                              child: Obx(() => Text(
                                    controller.selectedUsers.length ==
                                            controller.usersList.length
                                        ? "Deselect All"
                                        : "Select All",
                                    style: TextStyle(
                                      color: Colors.blue.shade700,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  )),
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
                        hintText: "Search users...",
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
                      final filtered = controller.usersList.where((u) {
                        final formatted = _formatUserName(u).toLowerCase();
                        final name = (u["username"] ?? u["name"] ?? "")
                            .toString()
                            .toLowerCase();
                        final role = _formatUserRole(u).toLowerCase();
                        final query = searchQuery.value;
                        return formatted.contains(query) ||
                            name.contains(query) ||
                            role.contains(query);
                      }).toList();

                      if (filtered.isEmpty) {
                        return Center(
                          child: Text(
                            "No users found",
                            style: TextStyle(color: Colors.grey.shade500),
                          ),
                        );
                      }

                      return ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, idx) {
                          final user = filtered[idx];
                          final name = _formatUserName(user);
                          final role = _formatUserRole(user);

                          return Obx(() {
                            final isSelected = controller.isUserSelected(user);
                            return CheckboxListTile(
                              value: isSelected,
                              activeColor: Colors.blue.shade600,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 0),
                              secondary: CircleAvatar(
                                radius: 18,
                                backgroundColor: isSelected
                                    ? Colors.blue.shade100
                                    : Colors.grey.shade200,
                                child: Text(
                                  name.isNotEmpty ? name[0].toUpperCase() : "U",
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
                                name,
                                style: TextStyle(
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: const Color(0xFF1E293B),
                                ),
                              ),
                              subtitle: role.isNotEmpty
                                  ? Text(
                                      role,
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade500),
                                    )
                                  : null,
                              onChanged: (_) {
                                controller.toggleUserSelection(user);
                              },
                            );
                          });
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

  Widget dropdownField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        titleText("Assign to (Maker & Checker)", isRequired: true),
        const SizedBox(height: 6),
        Obx(() {
          final selected = controller.selectedUsers;
          return InkWell(
            onTap: () => _showMultiSelectMakersSheet(context),
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: const Color(0xFFE5E7EB),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: selected.isEmpty
                        ? Text(
                            controller.selectedProject.value == null
                                ? "Select project first"
                                : "Select user(s)",
                            style: const TextStyle(
                              color: Color(0xFF9CA3AF),
                              fontSize: 14,
                            ),
                          )
                        : Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: selected.map((user) {
                              final name = _formatUserName(user);
                              return Container(
                                padding: const EdgeInsets.only(
                                    left: 8, right: 4, top: 4, bottom: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: const Color(0xFFBFDBFE),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      name,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF1D4ED8),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    InkWell(
                                      onTap: () =>
                                          controller.removeSelectedUser(user),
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
                    Icons.arrow_drop_down,
                    color: Color(0xFF6B7280),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget signatureBox() {
    return Container(
      height: 160,
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Signature(
        controller: controller.signatureController,
        backgroundColor: Colors.white,
      ),
    );
  }

  Widget titleText(String title, {bool isRequired = true}) {
    return RichText(
      text: TextSpan(
        text: title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
        children: [
          if (isRequired)
            const TextSpan(
              text: " *",
              style: TextStyle(color: Colors.red),
            ),
        ],
      ),
    );
  }

  Widget inputField(String title, String hint,
      {int maxLines = 1,
      bool isRequired = true,
      TextEditingController? controller}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        titleText(title, isRequired: isRequired),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          validator: isRequired
              ? (val) {
                  if (val == null || val.trim().isEmpty)
                    return "This field is required";
                  return null;
                }
              : null,
          decoration: inputDecoration(hint),
        ),
      ],
    );
  }

  InputDecoration inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Colors.blue),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  void _showImageSourceSheet(BuildContext context) {
    FocusScope.of(context).unfocus();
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
                controller.pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.photo_library_outlined, color: Colors.blue),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                controller.pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget uploadPhotoBoxDash() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            titleText("Attachments (Photos)", isRequired: false),
            Obx(() {
              if (controller.photoAttachments.isEmpty)
                return const SizedBox.shrink();
              return InkWell(
                onTap: () => _showImageSourceSheet(context),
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
          if (controller.photoAttachments.isEmpty) {
            return InkWell(
              onTap: () => _showImageSourceSheet(context),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(
                    color: const Color(0xFF94A3B8),
                    width: 1.2,
                    style: BorderStyle.solid,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Icon(Icons.upload_outlined,
                        size: 28, color: Colors.blueGrey.shade600),
                    const SizedBox(height: 12),
                    const Text(
                      "Click to upload & mark image",
                      style: TextStyle(
                          fontSize: 15,
                          color: Color(0xFF1E293B),
                          fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "JPG, PNG, WebP — up to 10MB",
                      style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.photoAttachments.length + 1,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.85,
                ),
                itemBuilder: (context, index) {
                  if (index == controller.photoAttachments.length) {
                    return InkWell(
                      onTap: () => _showImageSourceSheet(context),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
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

                  final file = controller.photoAttachments[index];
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
                                  onTap: () =>
                                      controller.removeAttachment(index),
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
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () => controller.editAttachment(index),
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
              ),
            ],
          );
        }),
      ],
    );
  }

  Widget submissionRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
