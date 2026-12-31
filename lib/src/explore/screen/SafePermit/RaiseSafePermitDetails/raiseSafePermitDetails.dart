// Dart imports:
import 'dart:convert';
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:signature/signature.dart';

// Project imports:
import 'package:konstruct/widget/photoView/photo_view.dart';
import 'raiseSafePermitDetailsController.dart';

class RaiseSafePermitDetails extends StatefulWidget {
  final dynamic permitId;
  const RaiseSafePermitDetails({super.key, this.permitId});

  @override
  State<RaiseSafePermitDetails> createState() => _RaiseSafePermitDetailsState();
}

class _RaiseSafePermitDetailsState extends State<RaiseSafePermitDetails> {
  final RaiseSafePermitDetailsController controller =
      Get.put(RaiseSafePermitDetailsController());

  final Map<dynamic, TextEditingController> _questionRemarkControllers = {};
  final GlobalKey _checklistSectionKey = GlobalKey();
  final Map<dynamic, GlobalKey> _questionRemarkKeys = {};
  final TextEditingController _closureRemarksController =
      TextEditingController();
  final GlobalKey _closureDecisionKey = GlobalKey();
  final GlobalKey _closureRemarksFieldKey = GlobalKey();

  GlobalKey _getRemarkFieldKey(dynamic qId) {
    return _questionRemarkKeys.putIfAbsent(qId, () => GlobalKey());
  }

  TextEditingController _getRemarkController(dynamic qId) {
    if (!_questionRemarkControllers.containsKey(qId)) {
      final initial = controller.getQuestionRemark(qId);
      _questionRemarkControllers[qId] = TextEditingController(text: initial);
    }
    return _questionRemarkControllers[qId]!;
  }

  @override
  void dispose() {
    for (final c in _questionRemarkControllers.values) {
      c.dispose();
    }
    _closureRemarksController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final dynamic targetId = widget.permitId ?? Get.arguments;
    if (targetId != null) {
      controller.fetchPermitDetails(targetId);
    }
  }

  // ─── Status Colors ───────────────────────────────────────────
  Color _getStatusBg(String status) {
    final s = status.toLowerCase();
    if (s.contains('reject') || s.contains('cancel')) {
      return const Color(0xFFFEF2F2);
    }
    if (s.contains('closer') || s.contains('closure')) {
      return const Color(0xFFFFF7ED);
    }
    if (s.contains('approval') || s.contains('issue in progress')) {
      return const Color(0xFFFEFCE8);
    }
    if (s.contains('closed')) return const Color(0xFFEFF6FF);
    if (s.contains('issued')) return const Color(0xFFF0FDF4);
    return const Color(0xFFF1F5F9);
  }

  Color _getStatusBorder(String status) {
    final s = status.toLowerCase();
    if (s.contains('reject') || s.contains('cancel')) {
      return const Color(0xFFFECACA);
    }
    if (s.contains('closer') || s.contains('closure')) {
      return const Color(0xFFFED7AA);
    }
    if (s.contains('approval') || s.contains('issue in progress')) {
      return const Color(0xFFFEF08A);
    }
    if (s.contains('closed')) return const Color(0xFFBFDBFE);
    if (s.contains('issued')) return const Color(0xFFBBF7D0);
    return const Color(0xFFCBD5E1);
  }

  Color _getStatusText(String status) {
    final s = status.toLowerCase();
    if (s.contains('reject') || s.contains('cancel')) {
      return const Color(0xFFB91C1C);
    }
    if (s.contains('closer') || s.contains('closure')) {
      return const Color(0xFFC2410C);
    }
    if (s.contains('approval') || s.contains('issue in progress')) {
      return const Color(0xFFA16207);
    }
    if (s.contains('closed')) return const Color(0xFF1D4ED8);
    if (s.contains('issued')) return const Color(0xFF15803D);
    return const Color(0xFF475569);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          leadingWidth: 54,
          titleSpacing: 4,
          leading: Padding(
            padding: const EdgeInsets.only(left: 14),
            child: Center(
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Icon(
                    Icons.chevron_left_rounded,
                    color: Color(0xFF0F172A),
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
          title: Obx(() {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  controller.ptwNo,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (controller.templateName.isNotEmpty)
                  Text(
                    controller.templateName,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            );
          }),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Obx(() {
                final status = controller.currentStatus;
                return Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3.5),
                    decoration: BoxDecoration(
                      color: _getStatusBg(status),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: _getStatusBorder(status)),
                    ),
                    child: Text(
                      status.toUpperCase().replaceAll('_', ' '),
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: _getStatusText(status),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
      body: Obx(() {
        Widget content;
        if (controller.isLoading.value) {
          content = const Center(
            key: ValueKey('permit_detail_loading'),
            child: CircularProgressIndicator(
              color: Color(0xFFFF7A22),
              strokeWidth: 2.5,
            ),
          );
        } else if (controller.errorMessage.value.isNotEmpty) {
          content = Center(
            key: const ValueKey('permit_detail_error'),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline_rounded,
                      size: 48, color: Color(0xFFEF4444)),
                  const SizedBox(height: 12),
                  Text(
                    controller.errorMessage.value,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      if (controller.currentPermitId != null) {
                        controller
                            .fetchPermitDetails(controller.currentPermitId);
                      }
                    },
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Retry',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF7A22),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
            ),
          );
        } else {
          content = RefreshIndicator(
            key: ValueKey('permit_detail_loaded_${controller.currentPermitId}'),
            color: const Color(0xFFFF7A22),
            onRefresh: () async {
              if (controller.currentPermitId != null) {
                await controller.fetchPermitDetails(controller.currentPermitId);
              }
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (controller.canReact) ...[
                    _buildAnimatedSection(
                      _buildReactionBanner(),
                      id: 'reaction',
                      step: 0,
                    ),
                    const SizedBox(height: 14),
                  ],
                  _buildAnimatedSection(
                    _buildPermitDetailsCard(),
                    id: 'permit_details',
                    step: 1,
                  ),
                  const SizedBox(height: 14),
                  _buildAnimatedSection(
                    _buildOverviewCard(),
                    id: 'overview',
                    step: 2,
                  ),
                  const SizedBox(height: 14),
                  if (controller.gasTestRows.isNotEmpty) ...[
                    _buildAnimatedSection(
                      _buildGasTestSection(),
                      id: 'gas_test',
                      step: 2,
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (controller.isolationList.isNotEmpty) ...[
                    _buildAnimatedSection(
                      _buildIsolationSection(),
                      id: 'isolation',
                      step: 2,
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (controller.checklistResponses.isNotEmpty) ...[
                    _buildAnimatedSection(
                      _buildChecklistResponsesSection(),
                      id: 'checklist',
                      step: 3,
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (controller.generalAttachments.isNotEmpty) ...[
                    _buildGeneralAttachmentsSection(),
                    const SizedBox(height: 14),
                  ],
                  if (controller.canReact) ...[
                    if (controller.isClosureInProgress) ...[
                      _buildAnimatedSection(
                        _buildClosureDecisionSection(),
                        id: 'closure_decision',
                        step: 3,
                      ),
                      const SizedBox(height: 14),
                      if (controller.allWorkflowSignatures.isNotEmpty) ...[
                        _buildSignaturesAndWorkflowSection(),
                        const SizedBox(height: 14),
                      ],
                    ] else ...[
                      _buildSignOffAndReactionSection(),
                      const SizedBox(height: 14),
                      if (controller.allWorkflowSignatures.length > 1) ...[
                        _buildSignaturesAndWorkflowSection(),
                        const SizedBox(height: 14),
                      ],
                    ],
                  ] else ...[
                    _buildSignaturesAndWorkflowSection(),
                    const SizedBox(height: 14),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        }

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: content,
        );
      }),
      bottomNavigationBar: Obx(() {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: KeyedSubtree(
            key: ValueKey('bottom_bar_${controller.isLoading.value}_${controller.currentStatus}'),
            child: _buildDynamicBottomActionBar(context),
          ),
        );
      }),
    );
  }

  Widget _buildAnimatedSection(Widget child, {required String id, int step = 0}) {
    final int clampedStep = step.clamp(0, 3);
    final double begin = clampedStep * 0.08;
    return TweenAnimationBuilder<double>(
      key: ValueKey('sec_${controller.currentPermitId}_$id'),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300 + (clampedStep * 45)),
      curve: Interval(begin, 1.0, curve: Curves.easeOutCubic),
      builder: (context, value, widgetChild) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1.0 - value) * 12),
            child: widgetChild,
          ),
        );
      },
      child: child,
    );
  }

  // ─── Reaction Banner ─────────────────────────────────────────
  Widget _buildReactionBanner() {
    final role = controller.currentlyWith.isNotEmpty
        ? controller.currentlyWith
        : 'Reviewer';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFED7AA)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Color(0xFFFF7A22),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.edit_document,
              size: 18,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Action Required',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF9A3412),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEDD5),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFFFDBA74)),
                      ),
                      child: Text(
                        'Currently with $role',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFC2410C),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  controller.isClosureInProgress
                      ? 'Review Maker closure request, add closure remarks or photo if needed, and Approve or Reject below.'
                      : 'Review checklist questions, attach review photos or remarks, and complete Sign Off below.',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF7C2D12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── 0. Permit Details Card ──────────────────────────────────
  Widget _buildPermitDetailsCard() {
    final cfg = controller.headerConfig;
    bool showFlag(String key) => cfg[key] != false;

    final List<({String label, String value, IconData icon})> entries = [
      if (showFlag('show_format_no'))
        (
          label: 'FORMAT NO.',
          value: controller.permitFormatNo,
          icon: Icons.article_outlined,
        ),
      if (showFlag('show_revision'))
        (
          label: 'REVISION NO.',
          value: controller.permitRevisionNo,
          icon: Icons.history_rounded,
        ),
      if (showFlag('show_issued_date'))
        (
          label: 'ISSUED DATE',
          value: controller.permitIssuedDateText,
          icon: Icons.event_available_outlined,
        ),
      if (showFlag('show_ref_no'))
        (
          label: 'REF NO.',
          value: controller.permitRefNo,
          icon: Icons.tag_rounded,
        ),
      if (showFlag('show_project'))
        (
          label: 'PROJECT',
          value: controller.projectName.isNotEmpty
              ? controller.projectName
              : '-',
          icon: Icons.apartment_rounded,
        ),
      if (showFlag('show_ptw_no'))
        (
          label: 'PTW NO.',
          value: controller.ptwNo,
          icon: Icons.confirmation_number_outlined,
        ),
      (
        label: 'PERMIT DATE',
        value: _extractDetailDateDisplay(),
        icon: Icons.calendar_today_outlined,
      ),
    ];

    final List<Widget> rows = [];
    for (int i = 0; i < entries.length; i += 2) {
      final left = entries[i];
      final right = (i + 1 < entries.length) ? entries[i + 1] : null;
      if (rows.isNotEmpty) {
        rows.add(const SizedBox(height: 10));
      }
      if (right != null) {
        rows.add(
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildInfoItem(
                    left.label,
                    left.value,
                    left.icon,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildInfoItem(
                    right.label,
                    right.value,
                    right.icon,
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        rows.add(
          _buildInfoItem(
            left.label,
            left.value,
            left.icon,
          ),
        );
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: const Icon(Icons.verified_outlined,
                    size: 18, color: Color(0xFF2563EB)),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Permit Details',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 12),
          ...rows,
        ],
      ),
    );
  }

  // ─── 1. Overview Card ────────────────────────────────────────
  Widget _buildOverviewCard() {
    final loc = controller.location;
    final rawWing = (loc['wing'] ?? '-').toString().trim();
    final rawFloor = (loc['floor'] ?? '-').toString().trim();
    final rawFlat = (loc['flat'] ?? '-').toString().trim();
    final wing = rawWing.isEmpty ? '-' : rawWing;
    final floor = rawFloor.isEmpty ? '-' : rawFloor;
    final flat = rawFlat.isEmpty ? '-' : rawFlat;
    final ppes = controller.providedPpes;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: const Color(0xFFFED7AA)),
                ),
                child: const Icon(Icons.assignment_outlined,
                    size: 18, color: Color(0xFFFF7A22)),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Work & Location Details',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 12),

          // Applicant & Contractor
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildInfoItem(
                    'Applicant',
                    controller.applicantName,
                    Icons.person_outline_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildInfoItem(
                    'Contractor',
                    controller.contractorName,
                    Icons.business_outlined,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Structured Location Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.location_on_outlined,
                        size: 13.5, color: Color(0xFFFF7A22)),
                    SizedBox(width: 4),
                    Text(
                      'Location',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildLocationSubCell('Wing', wing),
                    ),
                    Container(
                      width: 1,
                      height: 26,
                      color: const Color(0xFFE2E8F0),
                    ),
                    Expanded(
                      child: _buildLocationSubCell('Floor', floor),
                    ),
                    Container(
                      width: 1,
                      height: 26,
                      color: const Color(0xFFE2E8F0),
                    ),
                    Expanded(
                      child: _buildLocationSubCell('Area / Flat', flat),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (controller.currentlyWith.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildInfoItem(
              'Currently With',
              controller.currentlyWith,
              Icons.how_to_reg_outlined,
              bgColor: const Color(0xFFEFF6FF),
              borderColor: const Color(0xFFBFDBFE),
              iconColor: const Color(0xFF2563EB),
              valueColor: const Color(0xFF1E40AF),
            ),
          ],
          const SizedBox(height: 10),

          // Date & Time
          Builder(builder: (_) {
            final dateText = _extractDetailDateDisplay();
            final timeText = _extractDetailTimeWindow();
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _buildInfoItem(
                      'Date',
                      dateText,
                      Icons.calendar_today_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildInfoItem(
                      'Time',
                      timeText,
                      Icons.access_time_rounded,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 10),

          // Scope of Work & Workmen Count
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 7,
                  child: _buildInfoItem(
                    'Scope of Work',
                    controller.scopeOfWork.isNotEmpty
                        ? controller.scopeOfWork
                        : 'General Scope of Work',
                    Icons.description_outlined,
                    maxLines: 3,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: _buildInfoItem(
                    'Workmen',
                    '${controller.workmenCount} Person(s)',
                    Icons.groups_outlined,
                  ),
                ),
              ],
            ),
          ),

          if ((controller.formData['equipment_machineries'] ?? '')
              .toString()
              .trim()
              .isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildInfoItem(
              'Equipment to be Used',
              controller.formData['equipment_machineries'].toString().trim(),
              Icons.precision_manufacturing_outlined,
              maxLines: 3,
            ),
          ],

          // PPEs
          if (ppes.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.health_and_safety_outlined,
                    size: 14, color: Color(0xFF16A34A)),
                const SizedBox(width: 5),
                Text(
                  'Provided PPEs (${ppes.length})',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF475569),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: ppes.map((ppe) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_rounded,
                          size: 13, color: Color(0xFF16A34A)),
                      const SizedBox(width: 5),
                      Text(
                        ppe,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF15803D),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLocationSubCell(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Color(0xFF94A3B8),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(
    String label,
    String value,
    IconData icon, {
    Color? bgColor,
    Color? borderColor,
    Color? iconColor,
    Color? valueColor,
    int maxLines = 2,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: bgColor ?? const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor ?? const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: iconColor ?? const Color(0xFF64748B)),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value.isEmpty ? '-' : value,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: valueColor ?? const Color(0xFF0F172A),
              height: 1.25,
            ),
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  String _extractDetailDateDisplay() {
    final detail = controller.permitDetail.value;
    final at = detail?['action_timestamps'] is Map
        ? detail!['action_timestamps'] as Map
        : null;
    final raw = (detail?['start_date_display'] ??
            at?['raised_at_display'] ??
            detail?['created_at_display'] ??
            controller.makerSignedDate)
        .toString()
        .trim();

    final parsed = DateTime.tryParse(raw);
    if (parsed != null) {
      final local = parsed.toLocal();
      final dd = local.day.toString().padLeft(2, '0');
      final mm = local.month.toString().padLeft(2, '0');
      final yyyy = local.year.toString();
      final period = local.hour >= 12 ? 'PM' : 'AM';
      final h12 =
          local.hour == 0 ? 12 : (local.hour > 12 ? local.hour - 12 : local.hour);
      final min = local.minute.toString().padLeft(2, '0');
      return '$dd/$mm/$yyyy ${h12.toString().padLeft(2, '0')}:$min $period';
    }
    return raw;
  }

  String _extractDetailTimeWindow() {
    final detail = controller.permitDetail.value;
    final fd = controller.formData;
    final direct = (detail?['time_display'] ??
            detail?['time_window_display'] ??
            '')
        .toString()
        .trim();
    if (direct.isNotEmpty) return direct;

    final rawStart = (detail?['start_time_display'] ??
            detail?['start_time'] ??
            fd['start_time'] ??
            '')
        .toString()
        .trim();
    final rawEnd = (detail?['end_time_display'] ??
            detail?['end_time'] ??
            fd['end_time'] ??
            '')
        .toString()
        .trim();
    final startStr = _formatTime12h(rawStart);
    final endStr = _formatTime12h(rawEnd);
    if (startStr.isNotEmpty && endStr.isNotEmpty) {
      return '$startStr - $endStr';
    }
    if (startStr.isNotEmpty) return startStr;
    if (endStr.isNotEmpty) return endStr;
    return '';
  }

  String _formatTime12h(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return '';
    if (RegExp(r'(AM|PM)$', caseSensitive: false).hasMatch(s)) return s;

    int? hour;
    int? minute;
    final parsedDt = DateTime.tryParse(s);
    if (parsedDt != null) {
      final local = parsedDt.toLocal();
      hour = local.hour;
      minute = local.minute;
    } else {
      final match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(s);
      if (match != null) {
        hour = int.tryParse(match.group(1) ?? '');
        minute = int.tryParse(match.group(2) ?? '');
      }
    }
    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return s;
    }
    final period = hour >= 12 ? 'PM' : 'AM';
    final h12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '$h12:${minute.toString().padLeft(2, '0')} $period';
  }

  // ─── 2. Gas Test Section ─────────────────────────────────────
  Widget _buildGasTestSection() {
    final rows = controller.gasTestRows;

    final standardGasLabels = {
      'explosivity': {'label': 'Explosivity', 'limit': '1% LEL'},
      'carbon_monoxide': {
        'label': 'Carbon Monoxide (CO)',
        'limit': '50ppm Max'
      },
      'oxygen': {'label': 'Oxygen (O2)', 'limit': '19.5 – 21%'},
      'carbon_dioxide': {'label': 'Carbon Dioxide', 'limit': '1200ppm Max'},
      'h2s': {'label': 'Others (H2S)', 'limit': '10ppm Max'},
      'temperature': {'label': 'Temperature', 'limit': '-'},
    };

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: const Icon(Icons.science_outlined,
                    size: 17, color: Color(0xFF2563EB)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Atmospheric & Gas Monitoring',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      'Gas test results before and during entry',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Text(
                  '${rows.length} Tests',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2563EB),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 10),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: rows.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, idx) {
              final key = rows.keys.elementAt(idx);
              final rowData = rows[key];
              final meta = standardGasLabels[key] ??
                  {
                    'label': key.toUpperCase().replaceAll('_', ' '),
                    'limit': '-'
                  };
              final label = meta['label'] ?? key;
              final limit = meta['limit'] ?? '-';
              final reading = rowData is Map ? rowData['reading'] ?? '-' : '-';
              final remark =
                  rowData is Map ? (rowData['remark'] ?? '').toString() : '';

              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF7A22),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${idx + 1}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          if (limit != '-')
                            Text(
                              'Limit: $limit',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF2563EB),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border:
                                  Border.all(color: const Color(0xFFCBD5E1)),
                            ),
                            child: Text(
                              'Reading: $reading',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          if (remark.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                remark,
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF64748B),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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
      ),
    );
  }

  // ─── 3. Isolation Controls Section ───────────────────────────
  Widget _buildIsolationSection() {
    final iso = controller.isolationList;
    final isReq =
        (iso['isolation_required'] ?? 'no').toString().toLowerCase() == 'yes';
    final energy = (iso['energy_to_be_isolated'] ?? '').toString().trim();
    final energyOther =
        (iso['energy_to_be_isolated_other'] ?? '').toString().trim();
    final method = (iso['method_of_isolation'] ?? '').toString().trim();
    final lotoNo = (iso['loto_device_type_no'] ?? '').toString().trim();
    final respPerson =
        (iso['isolation_responsible_person'] ?? '').toString().trim();
    final shiftPerson =
        (iso['shift_change_responsible_person'] ?? '').toString().trim();
    final comp = (iso['component_to_be_isolated'] ?? '').toString().trim();
    final type = (iso['type_of_isolation'] ?? '').toString().trim();
    final status = (iso['status_of_isolation'] ?? '').toString().trim();

    final bool hasStructuredFields = energy.isNotEmpty ||
        method.isNotEmpty ||
        lotoNo.isNotEmpty ||
        respPerson.isNotEmpty ||
        shiftPerson.isNotEmpty;

    final String energyDisplay = energyOther.isNotEmpty
        ? '$energy ($energyOther)'
        : (energy.isNotEmpty
            ? energy[0].toUpperCase() + energy.substring(1)
            : '-');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFED7AA)),
                ),
                child: const Icon(Icons.electric_bolt_outlined,
                    size: 17, color: Color(0xFFEA580C)),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Isolation Controls',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color:
                      isReq ? const Color(0xFFFEF2F2) : const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isReq
                        ? const Color(0xFFFECACA)
                        : const Color(0xFFBBF7D0),
                  ),
                ),
                child: Text(
                  isReq ? 'ISOLATION REQUIRED' : 'NO ISOLATION',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: isReq
                        ? const Color(0xFFB91C1C)
                        : const Color(0xFF15803D),
                  ),
                ),
              ),
            ],
          ),
          if (isReq) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 10),
            if (hasStructuredFields) ...[
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _buildInfoItem(
                        'Energy to be Isolated',
                        energyDisplay,
                        Icons.flash_on_outlined,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildInfoItem(
                        'Method of Isolation',
                        method.isEmpty ? '-' : method,
                        Icons.build_circle_outlined,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _buildInfoItem(
                        'Type & No. of LOTO Device',
                        lotoNo.isEmpty ? '-' : lotoNo,
                        Icons.lock_outline_rounded,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildInfoItem(
                        'Person Responsible',
                        respPerson.isEmpty ? '-' : respPerson,
                        Icons.person_outline_rounded,
                      ),
                    ),
                  ],
                ),
              ),
              if (shiftPerson.isNotEmpty) ...[
                const SizedBox(height: 8),
                _buildInfoItem(
                  'Shift Change Responsible',
                  shiftPerson,
                  Icons.switch_account_outlined,
                ),
              ],
            ] else ...[
              _buildInfoItem('Component to be Isolated',
                  comp.isEmpty ? '-' : comp, Icons.build_circle_outlined),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildInfoItem(
                        'Type of Isolation',
                        type.isEmpty ? '-' : type,
                        Icons.settings_input_component_outlined),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildInfoItem(
                        'Status of Isolation',
                        status.isEmpty ? '-' : status,
                        Icons.check_circle_outline_rounded),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  // ─── 4. Checklist Questions Section ──────────────────────────
  Widget _buildChecklistResponsesSection() {
    final list = controller.checklistResponses;

    return Container(
      key: _checklistSectionKey,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: const Icon(Icons.checklist_rounded,
                    size: 17, color: Color(0xFF16A34A)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Checklist Verification (${list.length})',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 10),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, idx) {
              final item = list[idx];
              final itemMap = item is Map
                  ? Map<String, dynamic>.from(item)
                  : <String, dynamic>{};
              final qText = controller.getQuestionText(itemMap, idx);
              final answer = (itemMap['answer'] ?? itemMap['response'] ?? 'N/A')
                  .toString()
                  .toUpperCase();
              final remarks = (itemMap['remarks'] ?? itemMap['remark'] ?? '')
                  .toString()
                  .trim();
              final qId = itemMap['question_id'] ?? itemMap['id'];
              final String checkerComment =
                  controller.getQuestionCheckerComment(qId, itemMap);
              final String makerResponseComment =
                  controller.getQuestionMakerComment(qId, itemMap);
              final bool isQuestionRejected =
                  controller.isRejected && checkerComment.isNotEmpty;
              final bool isQuestionResolved = !isQuestionRejected &&
                  controller.isQuestionResolvedForChecker(qId, itemMap);
              final List<Map<String, dynamic>> photoItems =
                  controller.getQuestionPhotoItems(qId, itemMap);

              Color ansBg = const Color(0xFFF8FAFC);
              Color ansText = const Color(0xFF475569);
              Color ansBorder = const Color(0xFFCBD5E1);

              if (answer == 'YES') {
                ansBg = const Color(0xFFF0FDF4);
                ansText = const Color(0xFF15803D);
                ansBorder = const Color(0xFFBBF7D0);
              } else if (answer == 'NO') {
                ansBg = const Color(0xFFFEF2F2);
                ansText = const Color(0xFFDC2626);
                ansBorder = const Color(0xFFFECACA);
              }

              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isQuestionRejected
                      ? const Color(0xFFFFF5F5)
                      : (isQuestionResolved
                          ? const Color(0xFFF0FDF4)
                          : Colors.white),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isQuestionRejected
                        ? const Color(0xFFEF4444)
                        : (isQuestionResolved
                            ? const Color(0xFF16A34A)
                            : const Color(0xFFE2E8F0)),
                    width:
                        (isQuestionRejected || isQuestionResolved) ? 1.5 : 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.015),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Question Number Circle Badge
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: isQuestionRejected
                            ? const Color(0xFFDC2626)
                            : (isQuestionResolved
                                ? const Color(0xFF16A34A)
                                : const Color(0xFFFF7A22)),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${idx + 1}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Question Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Question Text + TBT Attendance button on Question #1
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  qText,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F172A),
                                    height: 1.3,
                                  ),
                                ),
                              ),
                              if (idx == 0 ||
                                  qText.toLowerCase().contains('tbt')) ...[
                                const SizedBox(width: 8),
                                Builder(builder: (_) {
                                  final bool allowEditTbt =
                                      isQuestionRejected &&
                                          controller.canResubmit;
                                  return InkWell(
                                    onTap: () => _showTbtAttendanceDialog(
                                      context,
                                      canEdit: allowEditTbt,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: allowEditTbt
                                            ? const Color(0xFFFFF7ED)
                                            : const Color(0xFFEFF6FF),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: allowEditTbt
                                              ? const Color(0xFFFED7AA)
                                              : const Color(0xFFBFDBFE),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (allowEditTbt) ...[
                                            const Icon(
                                              Icons.edit_outlined,
                                              size: 13,
                                              color: Color(0xFFEA580C),
                                            ),
                                            const SizedBox(width: 4),
                                          ],
                                          Text(
                                            allowEditTbt
                                                ? 'Edit TBT'
                                                : 'TBT Attendance',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: allowEditTbt
                                                  ? const Color(0xFFEA580C)
                                                  : const Color(0xFF2563EB),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ],
                          ),
                          const SizedBox(height: 6),

                          // Answer: [ Pill Badge ] or Editable Options on Resubmit
                          Builder(builder: (_) {
                            final String rawAnswer =
                                (itemMap['answer'] ?? itemMap['response'] ?? 'N/A')
                                    .toString();
                            final String qInputType =
                                controller.getQuestionInputType(itemMap, idx);
                            final bool isTextQuestion =
                                qInputType == 'text' || qInputType == 'textarea';
                            final List<String> qOptions =
                                controller.getQuestionOptions(itemMap, idx);

                            Widget? statusBadge;
                            if (isQuestionRejected) {
                              statusBadge = Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF2F2),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: const Color(0xFFFCA5A5)),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.error_outline_rounded,
                                        size: 11, color: Color(0xFFDC2626)),
                                    SizedBox(width: 3),
                                    Text(
                                      'Rejected by Checker',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFFDC2626),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            } else if (isQuestionResolved) {
                              statusBadge = Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCFCE7),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: const Color(0xFF86EFAC)),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.check_circle_outline_rounded,
                                        size: 11, color: Color(0xFF15803D)),
                                    SizedBox(width: 3),
                                    Text(
                                      'Resolved by Maker',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF15803D),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            if (!controller.canResubmit || qId == null) {
                              return Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  const Text(
                                    'Answer:',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: ansBg,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                          color: ansBorder, width: 1.1),
                                    ),
                                    child: Text(
                                      answer.isEmpty ? '-' : answer,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: ansText,
                                      ),
                                    ),
                                  ),
                                  if (statusBadge != null) statusBadge,
                                ],
                              );
                            }

                            if (isTextQuestion) {
                              final initialText = controller
                                  .getResubmissionAnswer(qId, rawAnswer);
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      const Text(
                                        'Answer:',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                      if (statusBadge != null) statusBadge,
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  TextFormField(
                                    key: ValueKey('resubmit_answer_$qId'),
                                    initialValue:
                                        initialText == 'N/A' ? '' : initialText,
                                    onChanged: (val) => controller
                                        .setResubmissionAnswer(qId, val),
                                    minLines: 1,
                                    maxLines: 3,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF0F172A)),
                                    decoration: InputDecoration(
                                      isDense: true,
                                      hintText: 'Enter your answer...',
                                      hintStyle: const TextStyle(
                                          fontSize: 11.5,
                                          color: Color(0xFF94A3B8)),
                                      filled: true,
                                      fillColor: const Color(0xFFF8FAFC),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: const BorderSide(
                                            color: Color(0xFFCBD5E1)),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: const BorderSide(
                                            color: Color(0xFFCBD5E1)),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: const BorderSide(
                                            color: Color(0xFFFF7A22)),
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 8),
                                    ),
                                  ),
                                ],
                              );
                            }

                            return Obx(() {
                              final currentAns = controller
                                  .getResubmissionAnswer(qId, rawAnswer)
                                  .trim()
                                  .toUpperCase();

                              return Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  const Text(
                                    'Answer:',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  ...qOptions.map((opt) {
                                    final optUpper = opt.trim().toUpperCase();
                                    final isSelected = currentAns == optUpper ||
                                        (currentAns == 'NA' &&
                                            optUpper == 'N/A');

                                    Color activeColor =
                                        const Color(0xFF10B981);
                                    Color unselectedBg =
                                        const Color(0xFFF0FDF4);
                                    Color unselectedBorder =
                                        const Color(0xFFBBF7D0);
                                    Color unselectedText =
                                        const Color(0xFF15803D);

                                    if (optUpper == 'NO') {
                                      activeColor = const Color(0xFFEF4444);
                                      unselectedBg = const Color(0xFFFEF2F2);
                                      unselectedBorder =
                                          const Color(0xFFFECACA);
                                      unselectedText =
                                          const Color(0xFFDC2626);
                                    } else if (optUpper == 'N/A' ||
                                        optUpper == 'NA') {
                                      activeColor = const Color(0xFFF59E0B);
                                      unselectedBg = const Color(0xFFFFFBEB);
                                      unselectedBorder =
                                          const Color(0xFFFDE68A);
                                      unselectedText =
                                          const Color(0xFFD97706);
                                    }

                                    return InkWell(
                                      borderRadius: BorderRadius.circular(7),
                                      onTap: () => controller
                                          .setResubmissionAnswer(qId, opt),
                                      child: AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 140),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 11, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? activeColor
                                              : unselectedBg,
                                          borderRadius:
                                              BorderRadius.circular(7),
                                          border: Border.all(
                                            color: isSelected
                                                ? activeColor
                                                : unselectedBorder,
                                            width: 1.2,
                                          ),
                                        ),
                                        child: Text(
                                          opt,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: isSelected
                                                ? Colors.white
                                                : unselectedText,
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                  if (statusBadge != null) statusBadge,
                                ],
                              );
                            });
                          }),

                          // Uploaded Images (matching web portal design)
                          if (photoItems.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Icon(
                                  Icons.image_outlined,
                                  size: 14,
                                  color: Color(0xFF64748B),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Uploaded Images (${photoItems.length})',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF475569),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: photoItems.map((photo) {
                                final url = photo['url'] as String;
                                final roleTag = photo['role_tag'] as String;
                                final uploader =
                                    photo['uploader_name'] as String;
                                final date = photo['date'] as String;

                                return InkWell(
                                  onTap: () => _openImageViewer(
                                    context,
                                    url,
                                    title: 'Checklist Photo',
                                    subtitle: '$uploader ($roleTag)',
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    width: 110,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                          color: const Color(0xFFE2E8F0)),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.03),
                                          blurRadius: 4,
                                          offset: const Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // Image thumbnail with zoom badge
                                        Container(
                                          width: 110,
                                          height: 80,
                                          color: const Color(0xFFF1F5F9),
                                          child: Stack(
                                            children: [
                                              Positioned.fill(
                                                child: _buildImageWidget(
                                                  url,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                              Positioned(
                                                right: 4,
                                                bottom: 4,
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.all(3),
                                                  decoration: BoxDecoration(
                                                    color: Colors.black
                                                        .withValues(alpha: 0.6),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const Icon(
                                                    Icons.zoom_in_rounded,
                                                    size: 11,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        // Meta info (Role badge, Uploader name, Timestamp)
                                        Padding(
                                          padding: const EdgeInsets.all(7),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 5,
                                                        vertical: 1.5),
                                                decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFFFEF3C7),
                                                  borderRadius:
                                                      BorderRadius.circular(3),
                                                ),
                                                child: Text(
                                                  roleTag,
                                                  style: const TextStyle(
                                                    fontSize: 8.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: Color(0xFFD97706),
                                                    letterSpacing: 0.3,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                uploader,
                                                style: const TextStyle(
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF0F172A),
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              if (date.isNotEmpty) ...[
                                                const SizedBox(height: 1),
                                                Text(
                                                  date,
                                                  style: const TextStyle(
                                                    fontSize: 9,
                                                    fontWeight: FontWeight.w500,
                                                    color: Color(0xFF94A3B8),
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],

                          // Reaction Mode: Attach Review Photo Buttons
                          if (controller.canReact &&
                              !controller.isClosureInProgress) ...[
                            const SizedBox(height: 10),
                            const Text(
                              'Attach review photo (Optional)',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () => controller.pickReviewPhoto(
                                      qId, ImageSource.gallery),
                                  icon: const Icon(Icons.cloud_upload_outlined,
                                      size: 15, color: Color(0xFFFF7A22)),
                                  label: const Text(
                                    'Select from Gallery',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFFFF7A22),
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    side: const BorderSide(
                                        color: Color(0xFFFF7A22), width: 1.2),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8)),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 6),
                                    minimumSize: const Size(0, 32),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton.icon(
                                  onPressed: () => controller.pickReviewPhoto(
                                      qId, ImageSource.camera),
                                  icon: const Icon(Icons.camera_alt_rounded,
                                      size: 14, color: Colors.white),
                                  label: const Text(
                                    'Take Photo',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFF7A22),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8)),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 6),
                                    minimumSize: const Size(0, 32),
                                  ),
                                ),
                              ],
                            ),

                            // Picked review photos preview
                            Obx(() {
                              final picked =
                                  controller.questionPhotos[qId] ?? [];
                              if (picked.isEmpty) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children:
                                      List.generate(picked.length, (photoIdx) {
                                    final file = picked[photoIdx];
                                    return Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Container(
                                          width: 52,
                                          height: 52,
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border: Border.all(
                                                color: const Color(0xFFCBD5E1)),
                                          ),
                                          clipBehavior: Clip.antiAlias,
                                          child: Image.file(file,
                                              fit: BoxFit.cover),
                                        ),
                                        Positioned(
                                          top: -4,
                                          right: -4,
                                          child: InkWell(
                                            onTap: () =>
                                                controller.removeReviewPhoto(
                                                    qId, photoIdx),
                                            child: Container(
                                              padding: const EdgeInsets.all(2),
                                              decoration: const BoxDecoration(
                                                color: Color(0xFFEF4444),
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(
                                                  Icons.close_rounded,
                                                  size: 10,
                                                  color: Colors.white),
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  }),
                                ),
                              );
                            }),
                          ],
                          const SizedBox(height: 8),

                          // Discussion & Logs Container
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(6),
                              border:
                                  Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: const [
                                    Icon(
                                      Icons.outlined_flag_rounded,
                                      size: 13,
                                      color: Color(0xFFFF7A22),
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'Discussion & Logs',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF475569),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Builder(builder: (_) {
                                  final List<String> logsLines = [];
                                  if (remarks.isNotEmpty) {
                                    logsLines.add(remarks);
                                  }
                                  if (!isQuestionRejected &&
                                      !isQuestionResolved &&
                                      checkerComment.isNotEmpty &&
                                      checkerComment != remarks) {
                                    logsLines.add('Checker: $checkerComment');
                                  }
                                  if (!isQuestionResolved &&
                                      makerResponseComment.isNotEmpty &&
                                      makerResponseComment != remarks) {
                                    logsLines
                                        .add('Maker: $makerResponseComment');
                                  }
                                  final hasLogs = logsLines.isNotEmpty;
                                  return Text(
                                    hasLogs
                                        ? logsLines.join('\n')
                                        : 'No discussion yet.',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontStyle: hasLogs
                                          ? FontStyle.normal
                                          : FontStyle.italic,
                                      fontWeight: hasLogs
                                          ? FontWeight.w500
                                          : FontWeight.w400,
                                      color: hasLogs
                                          ? const Color(0xFF334155)
                                          : const Color(0xFF94A3B8),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),

                          // Display Rejected Comment by Checker ONLY when BOTH:
                          // 1) Permit status is Rejected AND 2) Question has a Checker Comment
                          if (isQuestionRejected)
                            Container(
                              margin: const EdgeInsets.only(top: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(8),
                                border:
                                    Border.all(color: const Color(0xFFFECACA)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: const [
                                      Icon(Icons.cancel_rounded,
                                          size: 14, color: Color(0xFFDC2626)),
                                      SizedBox(width: 6),
                                      Text(
                                        'Rejected by Checker',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFFDC2626),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    checkerComment,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF991B1B),
                                    ),
                                  ),
                                  if (controller.canResubmit) ...[
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Maker Corrective Action / Response: *',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF7F1D1D),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    TextFormField(
                                      key: ValueKey('resubmit_comment_$qId'),
                                      initialValue: controller
                                          .getResubmissionComment(qId),
                                      onChanged: (val) => controller
                                          .setResubmissionComment(qId, val),
                                      style: const TextStyle(
                                          fontSize: 11.5,
                                          color: Color(0xFF0F172A)),
                                      decoration: InputDecoration(
                                        isDense: true,
                                        hintText:
                                            'Explain corrective action taken at site...',
                                        hintStyle: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF94A3B8)),
                                        filled: true,
                                        fillColor: Colors.white,
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          borderSide: const BorderSide(
                                              color: Color(0xFFFCA5A5)),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          borderSide: const BorderSide(
                                              color: Color(0xFFFCA5A5)),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          borderSide: const BorderSide(
                                              color: Color(0xFFDC2626)),
                                        ),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 8),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),

                          // Display Resolved / Resubmitted status box on Checker side in GREEN
                          if (isQuestionResolved)
                            Container(
                              margin: const EdgeInsets.only(top: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCFCE7)
                                    .withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(8),
                                border:
                                    Border.all(color: const Color(0xFF86EFAC)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(Icons.check_circle_rounded,
                                          size: 14, color: Color(0xFF15803D)),
                                      SizedBox(width: 6),
                                      Text(
                                        'Resolved & Resubmitted by Maker',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF15803D),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (checkerComment.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Previous Checker Remark: $checkerComment',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF166534),
                                      ),
                                    ),
                                  ],
                                  if (makerResponseComment.isNotEmpty) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      'Maker Response: $makerResponseComment',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF14532D),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),

                          // Checker Remark input when canReact is true
                          if (controller.canReact &&
                              !controller.isClosureInProgress) ...[
                            const SizedBox(height: 8),
                            Obx(() {
                              final highlight =
                                  controller.showRejectRemarkHighlight.value;
                              return Column(
                                key: _getRemarkFieldKey(qId),
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Checker Remark',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: highlight
                                              ? const Color(0xFFDC2626)
                                              : const Color(0xFF475569),
                                        ),
                                      ),
                                      if (highlight) ...[
                                        const SizedBox(width: 6),
                                        const Text(
                                          '(Comment on at least 1 question to reject)',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFFDC2626),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  TextFormField(
                                    controller: _getRemarkController(qId),
                                    onChanged: (val) =>
                                        controller.setQuestionRemark(qId, val),
                                    minLines: 2,
                                    maxLines: 4,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF0F172A),
                                    ),
                                    decoration: InputDecoration(
                                      hintText:
                                          'Add your remark for this checklist point (Required to Reject)...',
                                      hintStyle: const TextStyle(
                                        fontSize: 11.5,
                                        color: Color(0xFF94A3B8),
                                      ),
                                      filled: true,
                                      fillColor: highlight
                                          ? const Color(0xFFFFF5F5)
                                          : Colors.white,
                                      contentPadding: const EdgeInsets.all(10),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: BorderSide(
                                          color: highlight
                                              ? const Color(0xFFEF4444)
                                              : const Color(0xFFE2E8F0),
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: BorderSide(
                                          color: highlight
                                              ? const Color(0xFFEF4444)
                                              : const Color(0xFFE2E8F0),
                                          width: highlight ? 1.4 : 1.0,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: const BorderSide(
                                            color: Color(0xFFFF7A22)),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showTbtAttendanceDialog(
    BuildContext context, {
    bool canEdit = false,
  }) {
    final sheet = controller.tbtSheet;
    final rows = controller.tbtRows;

    final formatNo =
        (sheet['format_no'] ?? 'ADL-OH&S-F003').toString().trim();
    final revisionNo =
        (sheet['revision_no'] ?? 'R0').toString().trim();
    final issuedDate = (sheet['issued_date_text'] ??
            sheet['issued_date'] ??
            '1st September 25')
        .toString()
        .trim();
    final trainingDateRaw = (sheet['date_of_training'] ??
            sheet['training_date'] ??
            controller.makerSignedDate)
        .toString()
        .trim();
    final projectName = (sheet['project_name'] ??
            (controller.projectName.isNotEmpty ? controller.projectName : '-'))
        .toString()
        .trim();
    final topicDiscussed =
        (sheet['topic'] ?? sheet['topic_discussed'] ?? '').toString().trim();

    final trainerName = (sheet['trainer_name'] ??
            sheet['conducted_by_name'] ??
            sheet['conducted_by'] ??
            controller.applicantName)
        .toString()
        .trim();
    final trainerRole =
        (sheet['trainer_role'] ?? 'Maker').toString().trim();
    final signedOn = (sheet['signed_at_display'] ??
            sheet['trainer_signed_at'] ??
            controller.makerSignedDate)
        .toString()
        .trim();
    final trainerSigUrl = (sheet['trainer_signature_url'] ??
            sheet['trainer_signature'] ??
            sheet['signature_url'] ??
            controller.makerSignatureUrl ??
            '')
        .toString()
        .trim();

    final bool allowSwitchToEdit =
        controller.isFirstQuestionRejected && controller.canResubmit;

    // Editable state copies (used when editing TBT on a rejected first question)
    bool isEditing = canEdit;
    String editDateOfTraining =
        controller.formatTbtDateDdMmYyyy(trainingDateRaw);
    final TextEditingController topicCtrl =
        TextEditingController(text: topicDiscussed);

    final List<Map<String, dynamic>> editableRows = [];
    final List<TextEditingController> disposableCtrls = [topicCtrl];

    Map<String, dynamic> buildEditableRow({
      dynamic id,
      String personName = '',
      String contractorName = '',
      String designation = 'Workman',
      String signatureUrl = '',
    }) {
      final nameC = TextEditingController(text: personName);
      final contrC = TextEditingController(
          text: contractorName.isNotEmpty
              ? contractorName
              : controller.contractorName);
      final desigC = TextEditingController(
          text: designation.isNotEmpty ? designation : 'Workman');
      disposableCtrls.addAll([nameC, contrC, desigC]);
      return {
        'id': id,
        'name_ctrl': nameC,
        'contractor_ctrl': contrC,
        'designation_ctrl': desigC,
        'signature_url': signatureUrl,
        'signature_bytes': null,
      };
    }

    if (rows.isNotEmpty) {
      for (final r in rows) {
        final rMap =
            r is Map ? Map<String, dynamic>.from(r) : <String, dynamic>{};
        editableRows.add(buildEditableRow(
          id: rMap['id'],
          personName: (rMap['person_name'] ?? rMap['name'] ?? '').toString(),
          contractorName:
              (rMap['contractor_name'] ?? rMap['contractor'] ?? '').toString(),
          designation: (rMap['designation'] ?? 'Workman').toString(),
          signatureUrl: (rMap['signature_url'] ??
                  rMap['signature'] ??
                  rMap['signature_path'] ??
                  '')
              .toString()
              .trim(),
        ));
      }
    } else {
      editableRows.add(buildEditableRow(
        contractorName: controller.contractorName,
        designation: 'Workman',
      ));
    }

    Widget buildReadOnlyField(String label, String value,
        {String placeholder = '-', bool isRequired = false}) {
      final hasVal = value.isNotEmpty && value != 'null';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF334155),
              ),
              children: [
                if (isRequired)
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(
                      color: Color(0xFFEF4444),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Text(
              hasVal ? value : placeholder,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: hasVal
                    ? const Color(0xFF0F172A)
                    : const Color(0xFF94A3B8),
              ),
            ),
          ),
        ],
      );
    }

    void popTbtDialog(BuildContext dialogCtx) {
      FocusManager.instance.primaryFocus?.unfocus();
      if (dialogCtx.mounted) {
        Navigator.pop(dialogCtx);
      }
    }

    showDialog(
      context: context,
      barrierDismissible: !canEdit,
      builder: (outerDlgContext) {
        return _DialogDisposeWrapper(
          onDispose: () {
            for (final c in disposableCtrls) {
              c.dispose();
            }
          },
          child: StatefulBuilder(
            builder: (dlgContext, setDlgState) {
              return Dialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                insetPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 640,
                    maxHeight: MediaQuery.sizeOf(dlgContext).height * 0.85,
                  ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              isEditing
                                  ? 'Edit TBT Attendance'
                                  : 'TBT Header Details',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => popTbtDialog(outerDlgContext),
                            borderRadius: BorderRadius.circular(20),
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(Icons.close_rounded,
                                  size: 20, color: Color(0xFF64748B)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFE2E8F0)),

                    // Scrollable Content
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Details Card
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: buildReadOnlyField(
                                            'Format No.', formatNo),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: buildReadOnlyField(
                                            'Revision No.', revisionNo),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: buildReadOnlyField(
                                            'Issued Date', issuedDate),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: isEditing
                                            ? Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  RichText(
                                                    text: const TextSpan(
                                                      text: 'Date of Training',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color:
                                                            Color(0xFF334155),
                                                      ),
                                                      children: [
                                                        TextSpan(
                                                          text: ' *',
                                                          style: TextStyle(
                                                            color: Color(
                                                                0xFFEF4444),
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  const SizedBox(height: 5),
                                                  InkWell(
                                                    onTap: () async {
                                                      FocusManager
                                                          .instance
                                                          .primaryFocus
                                                          ?.unfocus();
                                                      final picked =
                                                          await showDatePicker(
                                                        context: context,
                                                        initialDate:
                                                            DateTime.now(),
                                                        firstDate:
                                                            DateTime(2020),
                                                        lastDate:
                                                            DateTime(2030),
                                                      );
                                                      if (picked != null) {
                                                        setDlgState(() {
                                                          editDateOfTraining =
                                                              '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
                                                        });
                                                      }
                                                    },
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                    child: Container(
                                                      width: double.infinity,
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 11,
                                                          vertical: 10),
                                                      decoration: BoxDecoration(
                                                        color: Colors.white,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                        border: Border.all(
                                                            color: const Color(
                                                                0xFFCBD5E1)),
                                                      ),
                                                      child: Row(
                                                        children: [
                                                          Expanded(
                                                            child: Text(
                                                              editDateOfTraining,
                                                              style:
                                                                  const TextStyle(
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: Color(
                                                                    0xFF0F172A),
                                                              ),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                              width: 6),
                                                          const Icon(
                                                            Icons
                                                                .calendar_today_rounded,
                                                            size: 14,
                                                            color: Color(
                                                                0xFFFF7A22),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              )
                                            : buildReadOnlyField(
                                                'Date of Training',
                                                trainingDateRaw,
                                                isRequired: true,
                                              ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  buildReadOnlyField('Project', projectName),
                                  const SizedBox(height: 10),
                                  if (isEditing) ...[
                                    RichText(
                                      text: const TextSpan(
                                        text: 'Topic Discussed',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF334155),
                                        ),
                                        children: [
                                          TextSpan(
                                            text: ' *',
                                            style: TextStyle(
                                              color: Color(0xFFEF4444),
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    TextField(
                                      controller: topicCtrl,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF0F172A),
                                      ),
                                      decoration: InputDecoration(
                                        isDense: true,
                                        hintText: 'e.g. Height Safety',
                                        hintStyle: const TextStyle(
                                            fontSize: 11.5,
                                            color: Color(0xFF94A3B8)),
                                        filled: true,
                                        fillColor: Colors.white,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 11, vertical: 10),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          borderSide: const BorderSide(
                                              color: Color(0xFFCBD5E1)),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          borderSide: const BorderSide(
                                              color: Color(0xFFCBD5E1)),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          borderSide: const BorderSide(
                                              color: Color(0xFFFF7A22)),
                                        ),
                                      ),
                                    ),
                                  ] else
                                    buildReadOnlyField(
                                      'Topic Discussed',
                                      topicDiscussed,
                                      placeholder: 'e.g. Height Safety',
                                      isRequired: true,
                                    ),
                                  const SizedBox(height: 14),
                                  const Divider(
                                      height: 1, color: Color(0xFFE2E8F0)),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'TRAINING CONDUCTED BY',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF475569),
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFAFAFA),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                          color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 36,
                                          height: 36,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFFFF7ED),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.person_outline_rounded,
                                            size: 18,
                                            color: Color(0xFFEA580C),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'TRAINING CONDUCTED BY',
                                                style: TextStyle(
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF64748B),
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                trainerName.isNotEmpty
                                                    ? trainerName
                                                    : 'Safety Maker',
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF0F172A),
                                                ),
                                              ),
                                              Text(
                                                trainerRole,
                                                style: const TextStyle(
                                                  fontSize: 10.5,
                                                  color: Color(0xFF64748B),
                                                ),
                                              ),
                                              if (signedOn.isNotEmpty)
                                                Text(
                                                  'Signed on $signedOn',
                                                  style: const TextStyle(
                                                    fontSize: 10,
                                                    color: Color(0xFF94A3B8),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        if (trainerSigUrl.isNotEmpty)
                                          InkWell(
                                            onTap: () => _openImageViewer(
                                              dlgContext,
                                              trainerSigUrl,
                                              title:
                                                  'Training Conducted By Signature',
                                              subtitle: trainerName,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 6),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFEFF6FF),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                    color: const Color(
                                                        0xFFBFDBFE)),
                                              ),
                                              child: const Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                      Icons.visibility_outlined,
                                                      size: 14,
                                                      color: Color(0xFF2563EB)),
                                                  SizedBox(width: 4),
                                                  Text(
                                                    'View',
                                                    style: TextStyle(
                                                      fontSize: 11.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Color(0xFF2563EB),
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
                            ),

                            const SizedBox(height: 16),

                            // Attendance List Section
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Attendance List',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                if (isEditing)
                                  Text(
                                    '${editableRows.length} Person(s)',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            if (isEditing) ...[
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: editableRows.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (_, rIdx) {
                                  final r = editableRows[rIdx];
                                  final nameC =
                                      r['name_ctrl'] as TextEditingController;
                                  final contrC = r['contractor_ctrl']
                                      as TextEditingController;
                                  final desigC = r['designation_ctrl']
                                      as TextEditingController;
                                  final existingUrl =
                                      (r['signature_url'] ?? '').toString();
                                  final Uint8List? newBytes =
                                      r['signature_bytes'] as Uint8List?;

                                  return Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8FAFC),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                          color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFFFF7ED),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                border: Border.all(
                                                    color: const Color(
                                                        0xFFFED7AA)),
                                              ),
                                              child: Text(
                                                'Workman #${rIdx + 1}',
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFFFF7A22),
                                                ),
                                              ),
                                            ),
                                            if (editableRows.length > 1)
                                              InkWell(
                                                onTap: () {
                                                  setDlgState(() {
                                                    editableRows.removeAt(rIdx);
                                                  });
                                                },
                                                child: const Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                        Icons
                                                            .delete_outline_rounded,
                                                        size: 14,
                                                        color:
                                                            Color(0xFFEF4444)),
                                                    SizedBox(width: 3),
                                                    Text(
                                                      'Remove',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color:
                                                            Color(0xFFEF4444),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Expanded(
                                              flex: 6,
                                              child: TextField(
                                                controller: nameC,
                                                style: const TextStyle(
                                                    fontSize: 12),
                                                decoration: InputDecoration(
                                                  isDense: true,
                                                  labelText: 'Name of Person *',
                                                  labelStyle: const TextStyle(
                                                      fontSize: 11),
                                                  filled: true,
                                                  fillColor: Colors.white,
                                                  contentPadding:
                                                      const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 10,
                                                          vertical: 9),
                                                  border: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                    borderSide: const BorderSide(
                                                        color:
                                                            Color(0xFFCBD5E1)),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              flex: 4,
                                              child: TextField(
                                                controller: desigC,
                                                style: const TextStyle(
                                                    fontSize: 12),
                                                decoration: InputDecoration(
                                                  isDense: true,
                                                  labelText: 'Designation',
                                                  labelStyle: const TextStyle(
                                                      fontSize: 11),
                                                  filled: true,
                                                  fillColor: Colors.white,
                                                  contentPadding:
                                                      const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 10,
                                                          vertical: 9),
                                                  border: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                    borderSide: const BorderSide(
                                                        color:
                                                            Color(0xFFCBD5E1)),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        TextField(
                                          controller: contrC,
                                          style: const TextStyle(fontSize: 12),
                                          decoration: InputDecoration(
                                            isDense: true,
                                            labelText: 'Name of Contractor',
                                            labelStyle:
                                                const TextStyle(fontSize: 11),
                                            filled: true,
                                            fillColor: Colors.white,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 9),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              borderSide: const BorderSide(
                                                  color: Color(0xFFCBD5E1)),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            if (newBytes != null) ...[
                                              Container(
                                                width: 66,
                                                height: 34,
                                                padding:
                                                    const EdgeInsets.all(2),
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                  border: Border.all(
                                                      color: const Color(
                                                          0xFF86EFAC)),
                                                ),
                                                child: Image.memory(newBytes,
                                                    fit: BoxFit.contain),
                                              ),
                                              const SizedBox(width: 8),
                                            ] else if (existingUrl
                                                .isNotEmpty) ...[
                                              InkWell(
                                                onTap: () => _openImageViewer(
                                                  dlgContext,
                                                  existingUrl,
                                                  title: 'Attendee Signature',
                                                  subtitle: nameC.text,
                                                ),
                                                child: Container(
                                                  width: 66,
                                                  height: 34,
                                                  padding:
                                                      const EdgeInsets.all(2),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                    border: Border.all(
                                                        color: const Color(
                                                            0xFFCBD5E1)),
                                                  ),
                                                  child: _buildImageWidget(
                                                      existingUrl,
                                                      fit: BoxFit.contain),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                            ],
                                            Expanded(
                                              child: OutlinedButton.icon(
                                                onPressed: () {
                                                  FocusManager.instance
                                                      .primaryFocus
                                                      ?.unfocus();
                                                  _showTbtRowSignatureDialog(
                                                    context,
                                                    onSaved: (bytes) {
                                                      setDlgState(() {
                                                        r['signature_bytes'] =
                                                            bytes;
                                                      });
                                                    },
                                                  );
                                                },
                                                icon: const Icon(
                                                    Icons.draw_rounded,
                                                    size: 14),
                                                label: Text(
                                                  (newBytes != null ||
                                                          existingUrl
                                                              .isNotEmpty)
                                                      ? 'Edit Signature'
                                                      : 'Add Signature',
                                                  style: const TextStyle(
                                                      fontSize: 11.5,
                                                      fontWeight:
                                                          FontWeight.w600),
                                                ),
                                                style: OutlinedButton.styleFrom(
                                                  foregroundColor:
                                                      const Color(0xFFEA580C),
                                                  side: const BorderSide(
                                                      color: Color(0xFFFED7AA)),
                                                  backgroundColor: Colors.white,
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 8),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 10),
                              InkWell(
                                onTap: () {
                                  setDlgState(() {
                                    editableRows.add(buildEditableRow(
                                      contractorName: controller.contractorName,
                                      designation: 'Workman',
                                    ));
                                  });
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  width: double.infinity,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF7ED),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: const Color(0xFFFED7AA)),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.person_add_alt_1_rounded,
                                          size: 15, color: Color(0xFFFF7A22)),
                                      SizedBox(width: 6),
                                      Text(
                                        '+ Add Workman Row',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFFFF7A22),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ] else
                              Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color: const Color(0xFFE2E8F0)),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: rows.isEmpty
                                    ? const Padding(
                                        padding: EdgeInsets.all(16),
                                        child: Center(
                                          child: Text(
                                            'No attendees recorded.',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF94A3B8),
                                            ),
                                          ),
                                        ),
                                      )
                                    : SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: DataTable(
                                          headingRowColor:
                                              WidgetStateProperty.all(
                                                  const Color(0xFFF8FAFC)),
                                          headingRowHeight: 38,
                                          dataRowMinHeight: 44,
                                          dataRowMaxHeight: 54,
                                          columnSpacing: 18,
                                          horizontalMargin: 12,
                                          dividerThickness: 0.8,
                                          columns: const [
                                            DataColumn(
                                              label: Text('SN.',
                                                  style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          Color(0xFF0F172A))),
                                            ),
                                            DataColumn(
                                              label: Text('Name of Person',
                                                  style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          Color(0xFF0F172A))),
                                            ),
                                            DataColumn(
                                              label: Text('Name of Contractor',
                                                  style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          Color(0xFF0F172A))),
                                            ),
                                            DataColumn(
                                              label: Text('Designation',
                                                  style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          Color(0xFF0F172A))),
                                            ),
                                            DataColumn(
                                              label: Text('Signature',
                                                  style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          Color(0xFF0F172A))),
                                            ),
                                          ],
                                          rows: List<DataRow>.generate(
                                              rows.length, (idx) {
                                            final r = rows[idx];
                                            final rMap = r is Map
                                                ? Map<String, dynamic>.from(r)
                                                : <String, dynamic>{};
                                            final pName = (rMap['person_name'] ??
                                                    rMap['name'] ??
                                                    '')
                                                .toString()
                                                .trim();
                                            final pContractor =
                                                (rMap['contractor_name'] ??
                                                        rMap['contractor'] ??
                                                        '')
                                                    .toString()
                                                    .trim();
                                            final pDesig =
                                                (rMap['designation'] ?? '')
                                                    .toString()
                                                    .trim();
                                            final sigUrl =
                                                (rMap['signature_url'] ??
                                                        rMap['signature'] ??
                                                        rMap['signature_path'] ??
                                                        '')
                                                    .toString()
                                                    .trim();

                                            return DataRow(
                                              cells: [
                                                DataCell(Text('${idx + 1}',
                                                    style: const TextStyle(
                                                        fontSize: 11.5,
                                                        color: Color(
                                                            0xFF334155)))),
                                                DataCell(Text(
                                                    pName.isNotEmpty
                                                        ? pName
                                                        : 'Name of person',
                                                    style: TextStyle(
                                                        fontSize: 11.5,
                                                        color: pName.isNotEmpty
                                                            ? const Color(
                                                                0xFF0F172A)
                                                            : const Color(
                                                                0xFF94A3B8)))),
                                                DataCell(Text(
                                                    pContractor.isNotEmpty
                                                        ? pContractor
                                                        : 'Name of contractor',
                                                    style: TextStyle(
                                                        fontSize: 11.5,
                                                        color: pContractor
                                                                .isNotEmpty
                                                            ? const Color(
                                                                0xFF0F172A)
                                                            : const Color(
                                                                0xFF94A3B8)))),
                                                DataCell(Text(
                                                    pDesig.isNotEmpty
                                                        ? pDesig
                                                        : 'Designation',
                                                    style: TextStyle(
                                                        fontSize: 11.5,
                                                        color: pDesig.isNotEmpty
                                                            ? const Color(
                                                                0xFF0F172A)
                                                            : const Color(
                                                                0xFF94A3B8)))),
                                                DataCell(
                                                  sigUrl.isNotEmpty
                                                      ? InkWell(
                                                          onTap: () =>
                                                              _openImageViewer(
                                                            dlgContext,
                                                            sigUrl,
                                                            title:
                                                                'Attendee Signature',
                                                            subtitle: pName
                                                                    .isNotEmpty
                                                                ? pName
                                                                : 'Attendee #${idx + 1}',
                                                          ),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(6),
                                                          child: Container(
                                                            width: 64,
                                                            height: 32,
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(2),
                                                            decoration:
                                                                BoxDecoration(
                                                              color:
                                                                  Colors.white,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          6),
                                                              border: Border.all(
                                                                  color: const Color(
                                                                      0xFFCBD5E1)),
                                                            ),
                                                            child:
                                                                _buildImageWidget(
                                                                    sigUrl,
                                                                    fit: BoxFit
                                                                        .contain),
                                                          ),
                                                        )
                                                      : const Text(
                                                          'No signature',
                                                          style: TextStyle(
                                                            fontSize: 11,
                                                            color: Color(
                                                                0xFF94A3B8),
                                                          ),
                                                        ),
                                                ),
                                              ],
                                            );
                                          }),
                                        ),
                                      ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    // Footer Buttons
                    const Divider(height: 1, color: Color(0xFFE2E8F0)),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      child: isEditing
                          ? Obx(() {
                              final saving = controller.isSavingTbt.value;
                              return Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  OutlinedButton(
                                    onPressed: saving
                                        ? null
                                        : () => popTbtDialog(outerDlgContext),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFF334155),
                                      side: const BorderSide(
                                          color: Color(0xFFCBD5E1)),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: const Text('Cancel'),
                                  ),
                                  const SizedBox(width: 10),
                                  ElevatedButton.icon(
                                    onPressed: saving
                                        ? null
                                        : () async {
                                            if (topicCtrl.text.trim().isEmpty) {
                                              Get.snackbar(
                                                'Required Field',
                                                'Please enter Topic Discussed.',
                                                snackPosition:
                                                    SnackPosition.BOTTOM,
                                                backgroundColor:
                                                    const Color(0xFFFEF2F2),
                                                colorText:
                                                    const Color(0xFFDC2626),
                                              );
                                              return;
                                            }
                                            final payloadRows = editableRows
                                                .map((r) => {
                                                      if (r['id'] != null)
                                                        'id': r['id'],
                                                      'person_name':
                                                          (r['name_ctrl']
                                                                  as TextEditingController)
                                                              .text
                                                              .trim(),
                                                      'contractor_name':
                                                          (r['contractor_ctrl']
                                                                  as TextEditingController)
                                                              .text
                                                              .trim(),
                                                      'designation':
                                                          (r['designation_ctrl']
                                                                  as TextEditingController)
                                                              .text
                                                              .trim(),
                                                      'signature_url':
                                                          r['signature_url'],
                                                      'signature_bytes':
                                                          r['signature_bytes'],
                                                    })
                                                .toList();

                                            final ok = await controller
                                                .saveTbtAttendance(
                                              dateOfTraining:
                                                  editDateOfTraining,
                                              topic: topicCtrl.text.trim(),
                                              rows: payloadRows,
                                              formatNo: formatNo,
                                              revisionNo: revisionNo,
                                              issuedDateText: issuedDate,
                                            );
                                            if (ok) {
                                              if (outerDlgContext.mounted) {
                                                popTbtDialog(outerDlgContext);
                                              }
                                              Get.snackbar(
                                                'TBT Updated',
                                                'TBT attendance updated successfully.',
                                                snackPosition:
                                                    SnackPosition.BOTTOM,
                                                backgroundColor:
                                                    const Color(0xFFF0FDF4),
                                                colorText:
                                                    const Color(0xFF15803D),
                                              );
                                            } else {
                                              Get.snackbar(
                                                'Error',
                                                controller.lastTbtError.value
                                                        .isNotEmpty
                                                    ? controller
                                                        .lastTbtError.value
                                                    : 'Failed to update TBT attendance.',
                                                snackPosition:
                                                    SnackPosition.BOTTOM,
                                                backgroundColor:
                                                    const Color(0xFFFEF2F2),
                                                colorText:
                                                    const Color(0xFFDC2626),
                                              );
                                            }
                                          },
                                    icon: saving
                                        ? const SizedBox(
                                            width: 14,
                                            height: 14,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.check_circle_outline_rounded,
                                            size: 16),
                                    label: Text(saving ? 'Saving...' : 'Save TBT'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFF7A22),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            })
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (allowSwitchToEdit) ...[
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      setDlgState(() {
                                        isEditing = true;
                                      });
                                    },
                                    icon: const Icon(Icons.edit_outlined,
                                        size: 15),
                                    label: const Text('Edit TBT'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFF7A22),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                OutlinedButton(
                                  onPressed: () =>
                                      popTbtDialog(outerDlgContext),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF334155),
                                    side: const BorderSide(
                                        color: Color(0xFFCBD5E1)),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: const Text(
                                    'Close',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        );
      },
    );
  }

  void _showTbtRowSignatureDialog(
    BuildContext context, {
    required ValueChanged<Uint8List> onSaved,
  }) {
    final SignatureController sigCtrl = SignatureController(
      penStrokeWidth: 3.0,
      penColor: const Color(0xFF0F172A),
      exportBackgroundColor: Colors.transparent,
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dlgCtx) {
        return _DialogDisposeWrapper(
          onDispose: () => sigCtrl.dispose(),
          child: Dialog(
            backgroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 460),
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Workman Signature',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded,
                          size: 20, color: Color(0xFF64748B)),
                      onPressed: () => Navigator.pop(dlgCtx),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  height: 170,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Signature(controller: sigCtrl),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OutlinedButton(
                      onPressed: () => sigCtrl.clear(),
                      child: const Text('Clear'),
                    ),
                    Row(
                      children: [
                        OutlinedButton(
                          onPressed: () => Navigator.pop(dlgCtx),
                          child: const Text('Cancel'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () async {
                            if (sigCtrl.isEmpty) {
                              Get.snackbar(
                                'Signature Required',
                                'Please draw a signature before saving.',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: const Color(0xFFFEF2F2),
                                colorText: const Color(0xFFDC2626),
                              );
                              return;
                            }
                            final bytes = await sigCtrl.toPngBytes();
                            if (bytes != null && bytes.isNotEmpty) {
                              onSaved(bytes);
                              if (dlgCtx.mounted) Navigator.pop(dlgCtx);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF7A22),
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Save'),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        );
      },
    );
  }

  // ─── 6. General Attachments Section ──────────────────────────
  Widget _buildGeneralAttachmentsSection() {
    final attachments = controller.generalAttachments;
    if (attachments.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDF4FF),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFF0ABFC)),
                ),
                child: const Icon(Icons.attach_file_rounded,
                    size: 17, color: Color(0xFFC026D3)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Permit Attachments & Evidence (${attachments.length})',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: attachments.asMap().entries.map((entry) {
              final idx = entry.key;
              final url = entry.value;
              return InkWell(
                onTap: () => _openImageViewer(
                  context,
                  url,
                  title: 'Permit Attachment #${idx + 1}',
                  subtitle: controller.ptwNo,
                ),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 3,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: _buildImageWidget(url, fit: BoxFit.cover),
                      ),
                      Positioned(
                        right: 3,
                        bottom: 3,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.6),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.zoom_in_rounded,
                            size: 11,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ─── 6. Sign Off & Reaction Section (When It's Your Turn) ───────
  Widget _buildSignOffAndReactionSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Text(
            'Sign Off',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'ISSUE SIGNATURES',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF64748B),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 12),

          // Issued By Maker Card
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.015),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFF7ED),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.person_rounded,
                      size: 22,
                      color: Color(0xFFFF7A22),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ISSUED BY',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF94A3B8),
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        controller.applicantName,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Text(
                        'Maker',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      if (controller.makerSignedDate.isNotEmpty)
                        Text(
                          'Signed on ${controller.makerSignedDate}',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF94A3B8),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                Builder(builder: (_) {
                  final sigUrl = controller.makerSignatureUrl;
                  final bool hasSig =
                      sigUrl != null && sigUrl.trim().isNotEmpty;

                  if (hasSig) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () => _openImageViewer(
                            context,
                            sigUrl,
                            title: 'Issued By Signature',
                            subtitle: controller.applicantName,
                          ),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 90,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border:
                                  Border.all(color: const Color(0xFFCBD5E1)),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 3,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Padding(
                                    padding: const EdgeInsets.all(3),
                                    child: _buildImageWidget(sigUrl,
                                        fit: BoxFit.contain),
                                  ),
                                ),
                                Positioned(
                                  right: 3,
                                  bottom: 3,
                                  child: Container(
                                    padding: const EdgeInsets.all(2.5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFF7A22)
                                          .withValues(alpha: 0.9),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.zoom_in_rounded,
                                      size: 11,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () {
                          Get.snackbar(
                            'Signature',
                            'Maker signature image not available.',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: const Color(0xFFF1F5F9),
                            colorText: const Color(0xFF475569),
                            margin: const EdgeInsets.all(16),
                            borderRadius: 8,
                          );
                        },
                        icon: const Icon(Icons.remove_red_eye_outlined,
                            size: 14, color: Color(0xFF94A3B8)),
                        label: const Text(
                          'No Sig',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: const Color(0xFFF8FAFC),
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          minimumSize: const Size(0, 30),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Applicant / Maker Declaration & Disclaimer Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF5),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFED7AA)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: const Color(0xFFFF7A22), width: 1.5),
                      ),
                      child: const Icon(
                        Icons.check,
                        size: 11,
                        color: Color(0xFFFF7A22),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'APPLICANT / MAKER DECLARATION & DISCLAIMER',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                          letterSpacing: 0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEDD5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        '✓ Confirmed & Accepted by Maker',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFC2410C),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'I confirm that I have been given charge of the above mentioned work and I will take all necessary precaution to avoid danger to the workers engaged at the above site as well as property. I will abide by the recommendations of the safety engineer and implement them and will assign jobs to only trained personel',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF475569),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── 6b. Closure Decision Section (closure_in_progress) ────────
  Widget _buildClosureDecisionSection() {
    final priorRemarks = controller.closurePriorRemarks;

    return Container(
      key: _closureDecisionKey,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: const Color(0xFFFED7AA)),
                ),
                child: const Icon(
                  Icons.assignment_turned_in_outlined,
                  size: 18,
                  color: Color(0xFFFF7A22),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Closure Decision',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFFED7AA)),
                ),
                child: const Text(
                  'Closure Review',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFC2410C),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 14),

          // MAKER CLOSURE REQUEST & PRIOR REMARKS
          if (priorRemarks.isNotEmpty) ...[
            const Text(
              'MAKER CLOSURE REQUEST & PRIOR REMARKS',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF475569),
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 8),
            ...priorRemarks.map((entry) {
              final actor = entry['actor'] ?? 'Maker';
              final badge = entry['badge'] ?? 'Closure Requested By / Maker';
              final time = entry['time'] ?? '';
              final remark = entry['remark'] ?? '';

              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F7FF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              Text(
                                actor,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2.5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDBEAFE),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  badge,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1D4ED8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (time.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Text(
                            time,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      remark,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1E3A8A),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 4),
          ],

          // Overall Remarks (Required for Rejection)
          Obx(() {
            final highlight = controller.showClosureRejectHighlight.value;
            return Column(
              key: _closureRemarksFieldKey,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  children: [
                    Text(
                      'Overall Remarks',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: highlight
                            ? const Color(0xFFDC2626)
                            : const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      '(Required for Rejection)',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: highlight
                            ? const Color(0xFFDC2626)
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                TextField(
                  controller: _closureRemarksController,
                  minLines: 3,
                  maxLines: 5,
                  onChanged: controller.setClosureOverallRemarks,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF0F172A),
                  ),
                  decoration: InputDecoration(
                    hintText:
                        'Enter overall closure remarks (required when rejecting)...',
                    hintStyle: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF94A3B8),
                    ),
                    filled: true,
                    fillColor:
                        highlight ? const Color(0xFFFFF5F5) : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: highlight
                            ? const Color(0xFFDC2626)
                            : const Color(0xFFCBD5E1),
                        width: highlight ? 1.5 : 1.0,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: highlight
                            ? const Color(0xFFDC2626)
                            : const Color(0xFFCBD5E1),
                        width: highlight ? 1.5 : 1.0,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: highlight
                            ? const Color(0xFFDC2626)
                            : const Color(0xFFFF7A22),
                        width: 1.6,
                      ),
                    ),
                  ),
                ),
                if (highlight) ...[
                  const SizedBox(height: 5),
                  const Row(
                    children: [
                      Icon(Icons.error_outline_rounded,
                          size: 13, color: Color(0xFFDC2626)),
                      SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          'Please enter overall remarks before rejecting closure.',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            );
          }),
          const SizedBox(height: 14),

          // Attach Photo (Optional)
          const Row(
            children: [
              Text(
                'Attach Photo',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              SizedBox(width: 4),
              Text(
                '(Optional)',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: () =>
                    controller.pickClosurePhoto(ImageSource.gallery),
                icon: const Icon(Icons.cloud_upload_outlined,
                    size: 16, color: Color(0xFFFF7A22)),
                label: const Text(
                  'Select from Gallery',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFFF7A22),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFF7ED),
                  side: const BorderSide(color: Color(0xFFFDBA74), width: 1.1),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: const Size(0, 36),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: () =>
                    controller.pickClosurePhoto(ImageSource.camera),
                icon: const Icon(Icons.camera_alt_rounded,
                    size: 15, color: Colors.white),
                label: const Text(
                  'Take Photo',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF7A22),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: const Size(0, 36),
                ),
              ),
            ],
          ),
          Obx(() {
            final files = controller.closureReviewPhotos;
            if (files.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(files.length, (photoIdx) {
                  final file = files[photoIdx];
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.file(file, fit: BoxFit.cover),
                      ),
                      Positioned(
                        top: -5,
                        right: -5,
                        child: InkWell(
                          onTap: () => controller.removeClosurePhoto(photoIdx),
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              color: Color(0xFFEF4444),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 11,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            );
          }),
          const SizedBox(height: 16),

          // Applicant / Maker Declaration & Disclaimer Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF5),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFED7AA)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: const Color(0xFFFF7A22), width: 1.5),
                      ),
                      child: const Icon(
                        Icons.check,
                        size: 11,
                        color: Color(0xFFFF7A22),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'APPLICANT / MAKER DECLARATION & DISCLAIMER',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                          letterSpacing: 0.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEDD5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        '✓ Confirmed & Accepted by Maker',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFC2410C),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'I confirm that I have been given charge of the above mentioned work and I will take all necessary precaution to avoid danger to the workers engaged at the above site as well as property. I will abide by the recommendations of the safety engineer and implement them and will assign jobs to only trained personel',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF475569),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleRejectClick(BuildContext context) {
    if (controller.isClosureInProgress) {
      final remarksText = _closureRemarksController.text.trim();
      controller.setClosureOverallRemarks(remarksText);

      if (remarksText.isEmpty) {
        controller.showClosureRejectHighlight.value = true;
        final BuildContext? targetCtx =
            _closureRemarksFieldKey.currentContext ??
                _closureDecisionKey.currentContext;
        if (targetCtx != null) {
          Scrollable.ensureVisible(
            targetCtx,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            alignment: 0.25,
          );
        }

        final messenger = ScaffoldMessenger.of(context);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFFDC2626),
            margin: const EdgeInsets.all(14),
            duration: const Duration(seconds: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            content: const Row(
              children: [
                Icon(Icons.warning_amber_rounded,
                    color: Colors.white, size: 19),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Please enter overall closure remarks before rejecting.',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        return;
      }

      controller.showClosureRejectHighlight.value = false;
      _showReactionSignatureDialog(
        context,
        action: 'reject',
        overallRemarks: remarksText,
      );
      return;
    }

    // Sync all remark controllers accurately (including cleared remarks)
    _questionRemarkControllers.forEach((qId, c) {
      controller.setQuestionRemark(qId, c.text.trim());
    });

    // Ensure at least one question belonging to this permit has a non-empty remark
    bool hasRemark = false;
    for (final item in controller.checklistResponses) {
      if (item is Map) {
        final qId = item['question_id'] ?? item['id'];
        if (controller.getQuestionRemark(qId).trim().isNotEmpty) {
          hasRemark = true;
          break;
        }
      }
    }
    if (!hasRemark && controller.checklistResponses.isEmpty) {
      hasRemark =
          controller.questionRemarks.values.any((r) => r.trim().isNotEmpty);
    }

    if (!hasRemark) {
      controller.showRejectRemarkHighlight.value = true;

      // Scroll smoothly to the first Checker Remark box if rendered
      final BuildContext? targetCtx = _questionRemarkKeys.values.isNotEmpty
          ? _questionRemarkKeys.values.first.currentContext
          : _checklistSectionKey.currentContext;
      if (targetCtx != null) {
        Scrollable.ensureVisible(
          targetCtx,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          alignment: 0.25,
        );
      }

      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFDC2626),
          margin: const EdgeInsets.all(14),
          duration: const Duration(seconds: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          content: const Row(
            children: [
              Icon(Icons.warning_amber_rounded,
                  color: Colors.white, size: 19),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Please comment on at least one checklist question before rejecting.',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      return;
    }

    controller.showRejectRemarkHighlight.value = false;
    _showReactionSignatureDialog(context, action: 'reject');
  }

  void _handleApproveClick(BuildContext context) {
    if (controller.isClosureInProgress) {
      final remarksText = _closureRemarksController.text.trim();
      controller.setClosureOverallRemarks(remarksText);
      _showReactionSignatureDialog(
        context,
        action: 'approve',
        overallRemarks: remarksText.isNotEmpty ? remarksText : null,
      );
      return;
    }

    // Sync text from controllers
    _questionRemarkControllers.forEach((qId, c) {
      if (c.text.trim().isNotEmpty) {
        controller.setQuestionRemark(qId, c.text.trim());
      }
    });

    _showReactionSignatureDialog(context, action: 'approve');
  }

  Future<void> _showActionSuccessAndNavigateBack({
    required String title,
    required String message,
    Color accentColor = const Color(0xFF16A34A),
    Color iconBgColor = const Color(0xFFF0FDF4),
    IconData icon = Icons.check_circle_rounded,
  }) async {
    if (!mounted) return;
    if (Get.isSnackbarOpen) {
      Get.closeAllSnackbars();
    }
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dlgContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: accentColor,
                  size: 38,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF64748B),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(dlgContext).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7A22),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'OK',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).pop(true);
    } else if (Get.key.currentState?.canPop() ?? false) {
      Get.back(result: true);
    }
  }

  void _showReactionSignatureDialog(BuildContext context,
      {required String action, String? overallRemarks}) {
    final SignatureController sigController = SignatureController(
      penStrokeWidth: 3.0,
      penColor: const Color(0xFF0F172A),
      exportBackgroundColor: Colors.transparent,
    );

    final isApprove = action.toLowerCase() == 'approve';
    final titleText = isApprove
        ? 'Provide Signature for Approve'
        : 'Provide Signature for Reject';
    final confirmButtonText = isApprove ? 'Confirm Approve' : 'Confirm Reject';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return _DialogDisposeWrapper(
          onDispose: () => sigController.dispose(),
          child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 520),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              titleText,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Draw your signature below and submit to complete this action.',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.of(dialogCtx).pop();
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF1F5F9),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close_rounded,
                              size: 18, color: Color(0xFF475569)),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(
                    height: 1, thickness: 1, color: Color(0xFFF1F5F9)),

                // Signature Canvas
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: const Color(0xFFCBD5E1), width: 1.2),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Signature(
                      controller: sigController,
                      backgroundColor: Colors.white,
                    ),
                  ),
                ),

                // Footer Action Row
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8FAFC),
                    border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Clear button
                      OutlinedButton.icon(
                        onPressed: () => sigController.clear(),
                        icon: const Icon(Icons.refresh_rounded,
                            size: 15, color: Color(0xFF475569)),
                        label: const Text(
                          'Clear',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF475569),
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          minimumSize: const Size(0, 36),
                        ),
                      ),

                      // Cancel & Confirm Buttons
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          OutlinedButton(
                            onPressed: () {
                              Navigator.of(dialogCtx).pop();
                            },
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              side: const BorderSide(color: Color(0xFFCBD5E1)),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              minimumSize: const Size(0, 36),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Obx(() {
                            final isSubmitting =
                                controller.isSubmittingAction.value;
                            return ElevatedButton(
                              onPressed: isSubmitting
                                  ? null
                                  : () async {
                                      if (sigController.isEmpty) {
                                        Get.snackbar(
                                          'Signature Required',
                                          'Please draw your signature before submitting.',
                                          snackPosition: SnackPosition.BOTTOM,
                                          backgroundColor:
                                              const Color(0xFFFEF2F2),
                                          colorText: const Color(0xFFDC2626),
                                          margin: const EdgeInsets.all(16),
                                          borderRadius: 8,
                                          duration: const Duration(seconds: 3),
                                          icon: const Icon(
                                              Icons.warning_amber_rounded,
                                              color: Color(0xFFDC2626)),
                                        );
                                        return;
                                      }

                                      final bytes =
                                          await sigController.toPngBytes();
                                      if (bytes == null || bytes.isEmpty) {
                                        return;
                                      }

                                      final bool isClosureFlow =
                                          controller.isClosureInProgress;
                                      final success =
                                          await controller.submitPermitAction(
                                        action: action,
                                        signatureBytes: bytes,
                                        overallRemarks: overallRemarks,
                                      );

                                      if (dialogCtx.mounted) {
                                        Navigator.of(dialogCtx).pop();
                                      }

                                      if (success) {
                                        if (isClosureFlow) {
                                          _closureRemarksController.clear();
                                        }
                                        await _showActionSuccessAndNavigateBack(
                                          title: isClosureFlow
                                              ? (isApprove
                                                  ? 'Permit Closure Approved'
                                                  : 'Permit Closure Rejected')
                                              : (isApprove
                                                  ? 'Permit Approved Successfully'
                                                  : 'Permit Rejected'),
                                          message: isClosureFlow
                                              ? (isApprove
                                                  ? 'PTW No: ${controller.ptwNo}\nPermit closure has been approved successfully.'
                                                  : 'PTW No: ${controller.ptwNo}\nThe closure request has been rejected and returned.')
                                              : (isApprove
                                                  ? 'PTW No: ${controller.ptwNo}\nYour approval has been recorded successfully.'
                                                  : 'PTW No: ${controller.ptwNo}\nThe permit has been rejected and returned for action.'),
                                          accentColor: isApprove
                                              ? const Color(0xFF16A34A)
                                              : const Color(0xFFDC2626),
                                          iconBgColor: isApprove
                                              ? const Color(0xFFF0FDF4)
                                              : const Color(0xFFFEF2F2),
                                          icon: isApprove
                                              ? Icons.check_circle_rounded
                                              : Icons.cancel_rounded,
                                        );
                                      } else {
                                        final err = controller.lastActionError
                                                .value.isNotEmpty
                                            ? controller.lastActionError.value
                                            : 'Failed to submit action. Please try again.';
                                        Get.snackbar(
                                          'Error',
                                          err,
                                          snackPosition: SnackPosition.BOTTOM,
                                          backgroundColor:
                                              const Color(0xFFFEF2F2),
                                          colorText: const Color(0xFFDC2626),
                                          margin: const EdgeInsets.all(16),
                                          borderRadius: 8,
                                          duration: const Duration(seconds: 4),
                                          icon: const Icon(
                                              Icons.error_outline_rounded,
                                              color: Color(0xFFDC2626)),
                                        );
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFF7A22),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                minimumSize: const Size(0, 36),
                              ),
                              child: isSubmitting
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      confirmButtonText,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            );
                          }),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        );
      },
    );
  }

  // ─── 7. Signatures & Workflow Section ─────────────────────────
  Widget _buildSignaturesAndWorkflowSection() {
    final allSigs = controller.allWorkflowSignatures;
    final makerSigUrl = controller.makerSignatureUrl;
    final checkerSigUrl = controller.checkerSignatureUrl;
    final approverSigUrl = controller.approverSignatureUrl;

    bool isClosureSig(Map<String, dynamic> sigItem) {
      final title = (sigItem['title'] ?? '').toString().toLowerCase();
      final roleTag = (sigItem['role_tag'] ?? '').toString().toLowerCase();
      final subtitle = (sigItem['subtitle'] ?? '').toString().toLowerCase();
      return title.contains('closure') ||
          roleTag.contains('closure') ||
          subtitle.contains('requested by ');
    }

    final issueSigs = allSigs.where((s) => !isClosureSig(s)).toList();
    final closureSigs = allSigs.where((s) => isClosureSig(s)).toList();

    Widget buildSigGroupList(List<Map<String, dynamic>> sigs) {
      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: sigs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, idx) {
          final sigItem = sigs[idx];
          final title = (sigItem['title'] ?? 'Signature').toString();
          final subtitle = (sigItem['subtitle'] ?? 'Signed').toString();
          final sigUrl = sigItem['sig_url']?.toString();
          final roleTag = (sigItem['role_tag'] ?? 'Authorized').toString();
          final date = (sigItem['date'] ?? '').toString();

          return _buildSignatureCard(
            title: title,
            subtitle: (date.isNotEmpty && !subtitle.contains(date))
                ? '$subtitle  •  $date'
                : subtitle,
            sigUrl: sigUrl,
            roleTag: roleTag,
          );
        },
      );
    }

    Widget buildSectionLabel(String label) {
      return Text(
        label,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: Color(0xFF475569),
          letterSpacing: 0.5,
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: const Icon(Icons.draw_outlined,
                    size: 17, color: Color(0xFF2563EB)),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Authorization & Signatures',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              if (allSigs.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Text(
                    '${allSigs.length} Signature(s)',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF15803D),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 12),
          if (allSigs.isNotEmpty) ...[
            if (issueSigs.isNotEmpty) ...[
              buildSectionLabel('ISSUE SIGNATURES'),
              const SizedBox(height: 10),
              buildSigGroupList(issueSigs),
            ],
            if (issueSigs.isNotEmpty && closureSigs.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F0)),
              const SizedBox(height: 16),
            ],
            if (closureSigs.isNotEmpty) ...[
              buildSectionLabel('CLOSURE SIGNATURES'),
              const SizedBox(height: 10),
              buildSigGroupList(closureSigs),
            ],
          ] else ...[
            buildSectionLabel('ISSUE SIGNATURES'),
            const SizedBox(height: 10),
            // Fallback if allSigs is empty
            _buildSignatureCard(
              title: 'Maker Signature',
              subtitle: 'Signed by ${controller.applicantName}',
              sigUrl: makerSigUrl,
              roleTag: 'Maker',
            ),
            if (checkerSigUrl != null && checkerSigUrl.isNotEmpty) ...[
              const SizedBox(height: 10),
              _buildSignatureCard(
                title: 'Checker Signature',
                subtitle: 'Verified by Checker',
                sigUrl: checkerSigUrl,
                roleTag: 'Checker',
              ),
            ],
            if (approverSigUrl != null && approverSigUrl.isNotEmpty) ...[
              const SizedBox(height: 10),
              _buildSignatureCard(
                title: 'Approver / EHS Signature',
                subtitle: 'Approved by Safety Officer',
                sigUrl: approverSigUrl,
                roleTag: 'Approver',
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildSignatureCard({
    required String title,
    required String subtitle,
    required String? sigUrl,
    required String roleTag,
  }) {
    final bool hasSig = sigUrl != null && sigUrl.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: Text(
                        roleTag,
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2563EB),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF64748B),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (hasSig) ...[
            InkWell(
              onTap: () => _openImageViewer(
                context,
                sigUrl,
                title: title,
                subtitle: subtitle,
              ),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 90,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: _buildImageWidget(sigUrl, fit: BoxFit.contain),
                      ),
                    ),
                    Positioned(
                      right: 3,
                      bottom: 3,
                      child: Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF7A22).withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.zoom_in_rounded,
                          size: 11,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: const Text(
                'Not Signed',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ─── Image & Signature Helpers ───────────────────────────────
  String _formatFullUrl(String rawUrl) {
    if (rawUrl.trim().isEmpty) return '';
    String url = rawUrl.trim();

    // Strip wrapping quotes if present
    if ((url.startsWith('"') && url.endsWith('"')) ||
        (url.startsWith("'") && url.endsWith("'"))) {
      url = url.substring(1, url.length - 1).trim();
    }

    // 1. If it has full http(s) URL
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url.replaceFirst('http://', 'https://');
    }

    // 2. Relative paths
    final cleanPath = url.startsWith('/') ? url.substring(1) : url;

    if (cleanPath.startsWith('checklists/') ||
        cleanPath.startsWith('media/') ||
        cleanPath.startsWith('users/')) {
      return 'https://konstruct.world/$cleanPath';
    }

    return 'https://konstruct.world/media/$cleanPath';
  }

  Uint8List? _decodeBase64(String str) {
    try {
      String clean = str.trim();
      if (clean.contains(',')) {
        clean = clean.split(',').last;
      }
      return base64Decode(clean);
    } catch (_) {
      return null;
    }
  }

  Widget _buildImageWidget(
    String url, {
    BoxFit fit = BoxFit.cover,
    double? width,
    double? height,
  }) {
    final trimmed = url.trim();
    if (trimmed.startsWith('data:image')) {
      final bytes = _decodeBase64(trimmed);
      if (bytes != null) {
        return Image.memory(
          bytes,
          fit: fit,
          width: width,
          height: height,
        );
      }
    }
    final fullUrl = _formatFullUrl(trimmed);
    return _SafePermitImage(
      url: fullUrl,
      fit: fit,
      width: width,
      height: height,
      authToken: controller.authToken.value,
    );
  }

  void _openImageViewer(
    BuildContext context,
    String rawUrl, {
    String? title,
    String? subtitle,
  }) {
    final trimmed = rawUrl.trim();
    final bool isBase64 = trimmed.startsWith('data:image');
    final fullUrl = isBase64 ? trimmed : _formatFullUrl(trimmed);

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.85),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 620),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Bar
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  color: Color(0xFFF8FAFC),
                  border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title ?? 'Image Viewer',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (subtitle != null && subtitle.isNotEmpty)
                            Text(
                              subtitle,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF64748B),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    if (!isBase64)
                      IconButton(
                        icon: const Icon(Icons.fullscreen_rounded,
                            color: Color(0xFFFF7A22), size: 24),
                        tooltip: 'Full Screen',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  PhotoViewScreen(imageUrl: fullUrl),
                            ),
                          );
                        },
                      ),
                    InkWell(
                      onTap: () => Navigator.of(ctx).pop(),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: Color(0xFFE2E8F0),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close_rounded,
                            size: 16, color: Color(0xFF475569)),
                      ),
                    ),
                  ],
                ),
              ),

              // Interactive viewer with pinch to zoom & pan
              Flexible(
                child: Container(
                  color: const Color(0xFFF8FAFC),
                  width: double.infinity,
                  constraints:
                      const BoxConstraints(minHeight: 260, maxHeight: 440),
                  child: InteractiveViewer(
                    panEnabled: true,
                    minScale: 0.8,
                    maxScale: 4.5,
                    child: Center(
                      child: Container(
                        width: double.infinity,
                        height: 380,
                        margin: const EdgeInsets.all(12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: _buildImageWidget(trimmed, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                ),
              ),

              // Footer Bar
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: const BoxDecoration(
                  color: Color(0xFFF8FAFC),
                  border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.pinch_rounded,
                            size: 14, color: Color(0xFF64748B)),
                        SizedBox(width: 4),
                        Text(
                          'Pinch to zoom / Pan image',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: const Color(0xFFFF7A22),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        minimumSize: const Size(0, 32),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6)),
                      ),
                      child: const Text(
                        'Close',
                        style: TextStyle(
                            fontSize: 11.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Dynamic Action Bar ──────────────────────────────────────
  Widget _buildDynamicBottomActionBar(BuildContext context) {
    final bool canApprove = controller.canApprove;
    final bool canReject = controller.canReject;
    final bool canCancel = controller.canCancel;
    final bool canRequestClosure = controller.canRequestClosure;
    final bool canResubmit = controller.canResubmit;
    final bool isClosed = controller.isClosed;

    if (!canApprove &&
        !canReject &&
        !canCancel &&
        !canRequestClosure &&
        !canResubmit &&
        !isClosed) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (isClosed) ...[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => controller.downloadTbtReport(context),
                  icon: const Icon(Icons.people_outline_rounded, size: 16),
                  label: const Text('TBT Report'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF475569),
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () => controller.downloadPermitReport(context),
                  icon: const Icon(Icons.verified_outlined, size: 16),
                  label: const Text('Download Certificate'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1D4ED8),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
            if (canCancel && !isClosed) ...[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showCancelDialog(context),
                  icon: const Icon(Icons.cancel_outlined, size: 16),
                  label: const Text('Cancel Permit'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFDC2626),
                    side: const BorderSide(color: Color(0xFFFCA5A5)),
                    backgroundColor: const Color(0xFFFEF2F2),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              if (canRequestClosure) const SizedBox(width: 10),
            ],
            if (canRequestClosure && !isClosed) ...[
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showRequestClosureDialog(context),
                  icon: const Icon(Icons.task_alt_rounded, size: 16),
                  label: const Text('Request Closure'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7A22),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
            if (canResubmit && !isClosed) ...[
              Expanded(
                child: Obx(() {
                  final isSubmitting = controller.isSubmittingAction.value;
                  return ElevatedButton.icon(
                    onPressed:
                        isSubmitting ? null : () => _showResubmitDialog(context),
                    icon: isSubmitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.replay_rounded, size: 16),
                    label: Text(isSubmitting ? 'Resubmitting...' : 'Resubmit Permit'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF7A22),
                      disabledBackgroundColor:
                          const Color(0xFFFF7A22).withValues(alpha: 0.7),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  );
                }),
              ),
            ],
            if (canReject && !isClosed) ...[
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _handleRejectClick(context),
                  icon: const Icon(Icons.close_rounded, size: 16),
                  label: const Text('Reject'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ],
            if (canApprove && !isClosed) ...[
              Expanded(
                flex: canReject ? 1 : 2,
                child: ElevatedButton.icon(
                  onPressed: () => _handleApproveClick(context),
                  icon: const Icon(Icons.check_rounded, size: 16),
                  label: const Text('Approve'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ─── Request Closure Dialog ──────────────────────────────────
  void _showRequestClosureDialog(BuildContext context) {
    final TextEditingController remarksCtrl = TextEditingController();
    final SignatureController sigCtrl = SignatureController(
      penStrokeWidth: 3.0,
      penColor: const Color(0xFF0F172A),
      exportBackgroundColor: Colors.transparent,
    );
    bool consentAccepted = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dlgCtx) {
        return _DialogDisposeWrapper(
          onDispose: () {
            remarksCtrl.dispose();
            sigCtrl.dispose();
          },
          child: StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 520),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7ED),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.assignment_turned_in_rounded,
                                color: Color(0xFFFF7A22),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Request Closure',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Route the permit into the closure review workflow.',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                Navigator.of(dlgCtx).pop();
                              },
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF1F5F9),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close_rounded,
                                    size: 18, color: Color(0xFF475569)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(
                          height: 1, thickness: 1, color: Color(0xFFF1F5F9)),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: const Text(
                          'Are you sure all permit work has finished on site? This will route the permit into the closure review workflow.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF475569),
                            height: 1.4,
                          ),
                        ),
                      ),

                      // Closure remarks (optional)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                        child: TextField(
                          controller: remarksCtrl,
                          maxLines: 2,
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF0F172A)),
                          decoration: InputDecoration(
                            hintText: 'Closure remarks (optional)...',
                            hintStyle: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF94A3B8),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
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
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide:
                                  const BorderSide(color: Color(0xFFFF7A22)),
                            ),
                          ),
                        ),
                      ),

                      // Declaration / Consent Checkbox
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: InkWell(
                          onTap: () {
                            setDialogState(() {
                              consentAccepted = !consentAccepted;
                            });
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 22,
                                height: 22,
                                child: Checkbox(
                                  value: consentAccepted,
                                  activeColor: const Color(0xFFFF7A22),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setDialogState(() {
                                        consentAccepted = val;
                                      });
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'I confirm all permit work has finished on site and request closure.',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1E293B),
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Signature Canvas
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Signature *',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF334155),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              height: 180,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: const Color(0xFFCBD5E1), width: 1.2),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Signature(
                                controller: sigCtrl,
                                backgroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Footer Action Row
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF8FAFC),
                          border:
                              Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Clear button
                            OutlinedButton.icon(
                              onPressed: () => sigCtrl.clear(),
                              icon: const Icon(Icons.refresh_rounded,
                                  size: 15, color: Color(0xFF475569)),
                              label: const Text(
                                'Clear',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF475569),
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                side:
                                    const BorderSide(color: Color(0xFFCBD5E1)),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                minimumSize: const Size(0, 36),
                              ),
                            ),

                            // Cancel & Confirm Buttons
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                OutlinedButton(
                                  onPressed: () {
                                    Navigator.of(dlgCtx).pop();
                                  },
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    side: const BorderSide(
                                        color: Color(0xFFCBD5E1)),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8)),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    minimumSize: const Size(0, 36),
                                  ),
                                  child: const Text(
                                    'Cancel',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Obx(() {
                                  final isSubmitting =
                                      controller.isSubmittingAction.value;
                                  return ElevatedButton(
                                    onPressed: isSubmitting
                                        ? null
                                        : () async {
                                            if (sigCtrl.isEmpty) {
                                              Get.snackbar(
                                                'Signature Required',
                                                'Please draw your signature before requesting closure.',
                                                snackPosition:
                                                    SnackPosition.BOTTOM,
                                                backgroundColor:
                                                    const Color(0xFFFEF2F2),
                                                colorText:
                                                    const Color(0xFFDC2626),
                                                margin:
                                                    const EdgeInsets.all(16),
                                                borderRadius: 8,
                                                duration:
                                                    const Duration(seconds: 3),
                                                icon: const Icon(
                                                    Icons.warning_amber_rounded,
                                                    color: Color(0xFFDC2626)),
                                              );
                                              return;
                                            }

                                            if (!consentAccepted) {
                                              Get.snackbar(
                                                'Consent Required',
                                                'Please accept the declaration checkbox to request closure.',
                                                snackPosition:
                                                    SnackPosition.BOTTOM,
                                                backgroundColor:
                                                    const Color(0xFFFEF2F2),
                                                colorText:
                                                    const Color(0xFFDC2626),
                                                margin:
                                                    const EdgeInsets.all(16),
                                                borderRadius: 8,
                                                duration:
                                                    const Duration(seconds: 3),
                                                icon: const Icon(
                                                    Icons.warning_amber_rounded,
                                                    color: Color(0xFFDC2626)),
                                              );
                                              return;
                                            }

                                            final bytes =
                                                await sigCtrl.toPngBytes();
                                            if (bytes == null ||
                                                bytes.isEmpty) {
                                              return;
                                            }

                                            final success =
                                                await controller.requestClosure(
                                              signatureBytes: bytes,
                                              remarks: remarksCtrl.text.trim(),
                                              consentAccepted: consentAccepted,
                                            );

                                            if (dlgCtx.mounted) {
                                              Navigator.of(dlgCtx).pop();
                                            }

                                            if (success) {
                                              await _showActionSuccessAndNavigateBack(
                                                title:
                                                    'Closure Requested Successfully',
                                                message:
                                                    'PTW No: ${controller.ptwNo}\nPermit has been routed to the closure review workflow.',
                                              );
                                            } else {
                                              final errorMsg = controller
                                                      .lastActionError
                                                      .value
                                                      .isNotEmpty
                                                  ? controller
                                                      .lastActionError.value
                                                  : 'Failed to request closure. Please try again.';
                                              Get.snackbar(
                                                'Action Failed',
                                                errorMsg,
                                                snackPosition:
                                                    SnackPosition.BOTTOM,
                                                backgroundColor:
                                                    const Color(0xFFFEF2F2),
                                                colorText:
                                                    const Color(0xFFDC2626),
                                                margin:
                                                    const EdgeInsets.all(16),
                                                borderRadius: 8,
                                                duration:
                                                    const Duration(seconds: 4),
                                                icon: const Icon(
                                                    Icons.error_outline_rounded,
                                                    color: Color(0xFFDC2626)),
                                              );
                                            }
                                          },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFF7A22),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 8),
                                      minimumSize: const Size(0, 36),
                                    ),
                                    child: isSubmitting
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                      Colors.white),
                                            ),
                                          )
                                        : const Text(
                                            'Request Closure',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                  );
                                }),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        );
      },
    );
  }

  // ─── Cancel Permit Dialog ────────────────────────────────────
  void _showCancelDialog(BuildContext context) {
    final TextEditingController remarksCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (dlgCtx) {
        return _DialogDisposeWrapper(
          onDispose: () => remarksCtrl.dispose(),
          child: AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: const [
              Icon(Icons.warning_amber_rounded,
                  color: Color(0xFFDC2626), size: 22),
              SizedBox(width: 8),
              Text(
                'Cancel Active Permit',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Please specify the safety breach or justification for cancelling this issued permit. *',
                style: TextStyle(fontSize: 12.5, color: Color(0xFF475569)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: remarksCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Cancellation reason (Mandatory)...',
                  hintStyle:
                      const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                  contentPadding: const EdgeInsets.all(10),
                ),
              ),
            ],
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(dlgCtx),
              child: const Text('Back'),
            ),
            ElevatedButton(
              onPressed: () async {
                final reason = remarksCtrl.text.trim();
                if (reason.isEmpty) {
                  Get.snackbar(
                    'Reason Required',
                    'Please enter a cancellation justification.',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: const Color(0xFFFEF2F2),
                    colorText: const Color(0xFFDC2626),
                  );
                  return;
                }
                Navigator.pop(dlgCtx);
                final success = await controller.cancelPermit(remarks: reason);
                if (success) {
                  await _showActionSuccessAndNavigateBack(
                    title: 'Permit Cancelled',
                    message:
                        'PTW No: ${controller.ptwNo}\nPermit has been cancelled successfully.',
                    accentColor: const Color(0xFFDC2626),
                    iconBgColor: const Color(0xFFFEF2F2),
                    icon: Icons.cancel_rounded,
                  );
                } else {
                  Get.snackbar(
                    'Error',
                    controller.lastActionError.value.isNotEmpty
                        ? controller.lastActionError.value
                        : 'Failed to cancel permit.',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: const Color(0xFFFEF2F2),
                    colorText: const Color(0xFFDC2626),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
              ),
              child: const Text('Confirm Cancel'),
            ),
          ],
        ),
        );
      },
    );
  }

  // ─── Resubmit Permit Dialog ──────────────────────────────────
  void _showResubmitDialog(BuildContext context) {
    // Check if any rejected questions (only when permit status is Rejected) still need comments
    if (controller.isRejected) {
      bool missingResponse = false;
      for (final item in controller.checklistResponses) {
        if (item is Map) {
          final itemMap = Map<String, dynamic>.from(item);
          final qId = itemMap['question_id'] ?? itemMap['id'];
          if (controller.getQuestionCheckerComment(qId, itemMap).isNotEmpty) {
            if (controller.getResubmissionComment(qId).trim().isEmpty) {
              missingResponse = true;
              break;
            }
          }
        }
      }
      if (!missingResponse) {
        for (final qId in controller.rejectedQuestionComments.keys) {
          if (controller.checklistResponses.any((e) =>
              e is Map &&
              ((e['question_id'] ?? e['id'])?.toString().trim() == qId ||
                  e['id']?.toString().trim() == qId))) {
            continue;
          }
          if (controller.getResubmissionComment(qId).trim().isEmpty) {
            missingResponse = true;
            break;
          }
        }
      }
      if (missingResponse) {
        Get.snackbar(
          'Response Required',
          'Please enter a corrective action response for all rejected questions before resubmitting.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFFEF2F2),
          colorText: const Color(0xFFDC2626),
          duration: const Duration(seconds: 4),
        );
        return;
      }
    }

    final SignatureController sigCtrl = SignatureController(
      penStrokeWidth: 3.0,
      penColor: const Color(0xFF0F172A),
      exportBackgroundColor: Colors.transparent,
    );
    final TextEditingController remarksCtrl = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dlgCtx) {
        return _DialogDisposeWrapper(
          onDispose: () {
            sigCtrl.dispose();
            remarksCtrl.dispose();
          },
          child: Dialog(
            backgroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 520),
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Resubmit Permit',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded,
                          size: 20, color: Color(0xFF64748B)),
                      onPressed: () {
                        Navigator.pop(dlgCtx);
                      },
                    ),
                  ],
                ),
                const Text(
                  'Draw your signature to confirm corrective actions and resubmit to the review group.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: remarksCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'Overall resubmission remarks (optional)...',
                    hintStyle: const TextStyle(
                        fontSize: 11.5, color: Color(0xFF94A3B8)),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                    contentPadding: const EdgeInsets.all(10),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 180,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Signature(controller: sigCtrl),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OutlinedButton(
                      onPressed: () => sigCtrl.clear(),
                      child: const Text('Clear'),
                    ),
                    Row(
                      children: [
                        OutlinedButton(
                          onPressed: () {
                            Navigator.pop(dlgCtx);
                          },
                          child: const Text('Cancel'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () async {
                            if (sigCtrl.isEmpty) {
                              Get.snackbar(
                                'Signature Required',
                                'Please draw your signature before resubmitting.',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: const Color(0xFFFEF2F2),
                                colorText: const Color(0xFFDC2626),
                              );
                              return;
                            }
                            final bytes = await sigCtrl.toPngBytes();
                            if (bytes == null || bytes.isEmpty) return;
                            if (dlgCtx.mounted) {
                              Navigator.pop(dlgCtx);
                            }
                            final success = await controller.resubmitPermit(
                              signatureBytes: bytes,
                              remarks: remarksCtrl.text.trim(),
                            );
                            if (success) {
                              await _showActionSuccessAndNavigateBack(
                                title: 'Permit Resubmitted Successfully',
                                message:
                                    'PTW No: ${controller.ptwNo}\nPermit has been resubmitted and routed back to the review group.',
                              );
                            } else {
                              Get.snackbar(
                                'Error',
                                controller.lastActionError.value.isNotEmpty
                                    ? controller.lastActionError.value
                                    : 'Failed to resubmit permit.',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: const Color(0xFFFEF2F2),
                                colorText: const Color(0xFFDC2626),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF7A22),
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Resubmit'),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        );
      },
    );
  }
}

// ─── Self-Recovering Safe Permit Image Widget ───────────────────
class _SafePermitImage extends StatefulWidget {
  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final String? authToken;

  const _SafePermitImage({
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.authToken,
  });

  @override
  State<_SafePermitImage> createState() => _SafePermitImageState();
}

class _SafePermitImageState extends State<_SafePermitImage> {
  late String _currentUrl;
  bool _useAuth = true;
  bool _hasTriedAlternate = false;

  @override
  void initState() {
    super.initState();
    _currentUrl = widget.url;
  }

  @override
  void didUpdateWidget(covariant _SafePermitImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _currentUrl = widget.url;
      _useAuth = true;
      _hasTriedAlternate = false;
    }
  }

  void _onError() {
    if (!mounted) return;
    // Step 1: Retry without Authorization header if auth was used
    if (_useAuth && widget.authToken != null && widget.authToken!.isNotEmpty) {
      setState(() {
        _useAuth = false;
      });
      return;
    }
    // Step 2: Swap between /checklists/media/ and /media/
    if (!_hasTriedAlternate) {
      _hasTriedAlternate = true;
      String alt = _currentUrl;
      if (_currentUrl.contains('/checklists/media/')) {
        alt = _currentUrl.replaceAll('/checklists/media/', '/media/');
      } else if (_currentUrl.contains('/media/')) {
        alt = _currentUrl.replaceAll('/media/', '/checklists/media/');
      }
      if (alt != _currentUrl) {
        setState(() {
          _currentUrl = alt;
          _useAuth = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final headers = <String, String>{};
    if (_useAuth && widget.authToken != null && widget.authToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer ${widget.authToken}';
    }

    return CachedNetworkImage(
      key: ValueKey("$_currentUrl-$_useAuth"),
      imageUrl: _currentUrl,
      fit: widget.fit,
      width: widget.width,
      height: widget.height,
      httpHeaders: headers.isNotEmpty ? headers : null,
      placeholder: (_, __) => const Center(
        child: SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(
            color: Color(0xFFFF7A22),
            strokeWidth: 1.5,
          ),
        ),
      ),
      errorWidget: (_, __, ___) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _onError());
        return const Center(
          child: Icon(
            Icons.broken_image_outlined,
            size: 20,
            color: Color(0xFF94A3B8),
          ),
        );
      },
    );
  }
}

class _DialogDisposeWrapper extends StatefulWidget {
  final VoidCallback onDispose;
  final Widget child;

  const _DialogDisposeWrapper({
    required this.onDispose,
    required this.child,
  });

  @override
  State<_DialogDisposeWrapper> createState() => _DialogDisposeWrapperState();
}

class _DialogDisposeWrapperState extends State<_DialogDisposeWrapper> {
  @override
  void dispose() {
    widget.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
