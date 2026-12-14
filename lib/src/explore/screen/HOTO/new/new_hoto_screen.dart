// new_hoto_screen.dart

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/src/explore/screen/HOTO/new/hoto_questions_screen.dart';
import 'package:konstruct/src/explore/screen/HOTO/new/new_hoto_controller.dart';
import 'package:konstruct/widget/custom_app_bar.dart';
import '../../../../../sessions/local_preference.dart';
import '../../../../../widget/custom_text_t.dart';
import '../../../../checklist/model/check_list_model_csm.dart';

class NewHotoScreen extends StatefulWidget {
  const NewHotoScreen({super.key, required this.mode});
  final String mode;

  @override
  State<NewHotoScreen> createState() => _NewHotoScreenState();
}

class _NewHotoScreenState extends State<NewHotoScreen> {
  late NewHotoController controller;

  // ── Make these observable so Obx can track them ──────────────────
  final RxnString selectedTowerId = RxnString();
  final RxnString selectedPhaseId = RxnString();

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<NewHotoController>()) {
      controller = Get.find<NewHotoController>();
    } else {
      controller = Get.put(NewHotoController());
    }

    Future.delayed(Duration.zero, () async {
      await controller.fetchTower();
      final project = await LocalPreference.getSelectedProject();
      await controller.fetchPhase(
        project?.projectId.toString() ?? "",
      );
    });
  }

  Future<void> _loadChecklists() async {
    final tId = selectedTowerId.value;
    final pId = selectedPhaseId.value;
    if (tId == null || pId == null) return;
    await controller.fetchTowerChecklistData(
      towerId: tId,
      buildingId: tId,
      phaseId: pId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5FA),
      appBar: CustomAppBar(title: "Forms"),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Dropdowns card ───────────────────────────────────────
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // TOWER
                const _SectionLabel(label: "TOWER"),
                const SizedBox(height: 8),
                // ✅ Obx directly reads controller.towerList (observable)
                // AND selectedTowerId (observable) — both in same lambda
                Obx(() => _StyledDropdown<String>(
                      value: selectedTowerId.value,
                      hint: "Select Tower",
                      items: controller.towerList
                          .map((t) => DropdownMenuItem<String>(
                                value: t.id.toString(),
                                child: TText(t.name ?? ""),
                              ))
                          .toList(),
                      onChanged: (val) {
                        selectedTowerId.value = val;
                        selectedPhaseId.value = null;
                      },
                    )),

                const SizedBox(height: 16),

                // PHASE
                const _SectionLabel(label: "PHASE"),
                const SizedBox(height: 8),
                // ✅ Obx directly reads controller.towerChecklistPhase AND selectedPhaseId
                Obx(() => _StyledDropdown<String>(
                      value: selectedPhaseId.value,
                      hint: "Select Phase",
                      items: controller.towerChecklistPhase
                          .map((p) => DropdownMenuItem<String>(
                                value: p.id.toString(),
                                child: TText(p.name ?? ""),
                              ))
                          .toList(),
                      onChanged: (val) async {
                        selectedPhaseId.value = val;
                        await _loadChecklists();
                      },
                    )),
              ],
            ),
          ),

          // ── Section label ────────────────────────────────────────
          // ✅ Obx reads selectedTowerId & selectedPhaseId directly
          Obx(() {
            if (selectedTowerId.value == null ||
                selectedPhaseId.value == null) {
              return const SizedBox.shrink();
            }
            return const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: _SectionLabel(label: "WORK CATEGORIES"),
            );
          }),

          const SizedBox(height: 8),

          // ── Checklist list ───────────────────────────────────────
          Expanded(
            // ✅ Single Obx reads ALL observables it needs directly
            child: Obx(() {
              final tId = selectedTowerId.value;
              final pId = selectedPhaseId.value;

              // Nothing selected yet
              if (tId == null || pId == null) {
                return const Center(
                  child: TText(
                    "Please select Tower and Phase",
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }

              // Loading state — reads towerNotificationLoading directly
              final isLoading =
                  controller.towerNotificationLoading[tId] ?? false;
              if (isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              // Data — reads towerChecklistResponse directly
              final model = controller.towerChecklistResponse[tId];
              if (model == null) {
                return const Center(child: TText("No checklists found"));
              }

              final checklists = _getAllChecklists(model);
              if (checklists.isEmpty) {
                return const Center(child: TText("No checklists found"));
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                itemCount: checklists.length,
                itemBuilder: (context, index) {
                  return _ChecklistCard(
                    checklist: checklists[index],
                    onTap: () => Get.to(
                      () => HotoQuestionsScreen(
                        checklist: checklists[index],
                        mode: widget.mode,
                        towerID: int.parse(tId),
                        phaseID: int.parse(pId),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  List<Checklist> _getAllChecklists(CheckListModelCSM model) {
    final List<Checklist> all = [];
    if (model.results == null) return all;

    final mode = widget.mode.trim().toLowerCase();

    if (mode == "maker" || mode == "intializer") {
      all.addAll(controller.initializerList);
      return all;
    }

    for (final result in model.results!) {
      if (result.assignedToMe != null) all.addAll(result.assignedToMe!);
      if (result.availableForMe != null) all.addAll(result.availableForMe!);
    }
    return all;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Checklist Card
// ─────────────────────────────────────────────────────────────────────────────
class _ChecklistCard extends StatelessWidget {
  final Checklist checklist;
  final VoidCallback onTap;

  const _ChecklistCard({required this.checklist, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final status = _deriveStatus(checklist);
    final statusColor = _statusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title + badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TText(
                    checklist.name ?? "Checklist",
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor.withOpacity(0.4)),
                  ),
                  child: TText(
                    status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: statusColor,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 4),

            TText(
              "${checklist.items?.length ?? 0} questions",
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF8A8FA8),
              ),
            ),

            const SizedBox(height: 12),

            // View Details button
            GestureDetector(
              onTap: onTap,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F5FA),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: TText(
                    "View Details",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF5B6BF8),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _deriveStatus(Checklist c) {
    final items = c.items ?? [];
    if (items.isEmpty) return "pending";
    final allDone = items.every((i) => i.status?.toLowerCase() == "completed");
    if (allDone) return "completed";
    final anyDone = items.any((i) => i.status?.toLowerCase() == "completed");
    if (anyDone) return "in progress";
    return "ready";
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case "completed":
        return const Color(0xFF22C55E);
      case "in progress":
        return const Color(0xFFF59E0B);
      case "ready":
        return const Color(0xFF22C55E);
      default:
        return const Color(0xFFF59E0B);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared widgets
// ─────────────────────────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return TText(
      label,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: Color(0xFF8A8FA8),
        letterSpacing: 0.8,
      ),
    );
  }
}

class _StyledDropdown<T> extends StatelessWidget {
  final T? value;
  final String hint;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  const _StyledDropdown({
    required this.value,
    required this.hint,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F5FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Color(0xFF8A8FA8),
          ),
          hint: TText(
            hint,
            style: const TextStyle(color: Color(0xFF8A8FA8), fontSize: 14),
          ),
          items: items,
          onChanged: onChanged,
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
