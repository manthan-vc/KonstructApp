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
          leadingWidth: 56,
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
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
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
              padding: const EdgeInsets.only(right: 14),
              child: Obx(() {
                final status = controller.currentStatus;
                return Center(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusBg(status),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: _getStatusBorder(status)),
                    ),
                    child: Text(
                      status.toUpperCase().replaceAll('_', ' '),
                      style: TextStyle(
                        fontSize: 10.5,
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
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFFFF7A22),
              strokeWidth: 2.5,
            ),
          );
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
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
        }

        return RefreshIndicator(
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
                  _buildReactionBanner(),
                  const SizedBox(height: 14),
                ],
                _buildOverviewCard(),
                const SizedBox(height: 14),
                if (controller.gasTestRows.isNotEmpty) ...[
                  _buildGasTestSection(),
                  const SizedBox(height: 14),
                ],
                if (controller.isolationList.isNotEmpty) ...[
                  _buildIsolationSection(),
                  const SizedBox(height: 14),
                ],
                if (controller.checklistResponses.isNotEmpty) ...[
                  _buildChecklistResponsesSection(),
                  const SizedBox(height: 14),
                ],
                if (controller.generalAttachments.isNotEmpty) ...[
                  _buildGeneralAttachmentsSection(),
                  const SizedBox(height: 14),
                ],
                if (controller.tbtRows.isNotEmpty ||
                    controller.tbtSheet.isNotEmpty) ...[
                  _buildTbtAttendanceSection(),
                  const SizedBox(height: 14),
                ],
                if (controller.canReact) ...[
                  _buildSignOffAndReactionSection(),
                  const SizedBox(height: 14),
                  if (controller.allWorkflowSignatures.length > 1) ...[
                    _buildSignaturesAndWorkflowSection(),
                    const SizedBox(height: 14),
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
      }),
      bottomNavigationBar: Obx(() {
        return _buildDynamicBottomActionBar(context);
      }),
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
                const Text(
                  'Review checklist questions, attach review photos or remarks, and complete Sign Off below.',
                  style: TextStyle(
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

  // ─── 1. Overview Card ────────────────────────────────────────
  Widget _buildOverviewCard() {
    final loc = controller.location;
    final wing = loc['wing']?.toString() ?? '-';
    final floor = loc['floor']?.toString() ?? '-';
    final flat = loc['flat']?.toString() ?? '-';
    final ppes = controller.providedPpes;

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
          // Title
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFED7AA)),
                ),
                child: const Icon(Icons.assignment_outlined,
                    size: 18, color: Color(0xFFFF7A22)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: const Text(
                  'Work & Location Details',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 12),

          // Applicant & Contractor
          Row(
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
          const SizedBox(height: 12),

          // Location Pills
          _buildInfoItem(
            'Location',
            'Wing: $wing  |  Floor: $floor  |  Flat: $flat',
            Icons.location_on_outlined,
          ),
          if (controller.currentlyWith.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildInfoItem(
              'Currently With',
              controller.currentlyWith,
              Icons.schedule_rounded,
            ),
          ],
          const SizedBox(height: 12),

          // Scope of Work & Workmen Count
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 7,
                child: _buildInfoItem(
                  'Scope of Work',
                  controller.scopeOfWork.isNotEmpty
                      ? controller.scopeOfWork
                      : 'General Scope of Work',
                  Icons.description_outlined,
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

          // PPEs
          if (ppes.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              'Provided PPEs',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: ppes.map((ppe) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(6),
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

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: const Color(0xFF94A3B8)),
            const SizedBox(width: 4),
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
        const SizedBox(height: 3),
        Text(
          value.isEmpty ? '-' : value,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0F172A),
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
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
    final comp = (iso['component_to_be_isolated'] ?? '').toString();
    final type = (iso['type_of_isolation'] ?? '').toString();
    final status = (iso['status_of_isolation'] ?? '').toString();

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
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFED7AA)),
                ),
                child: const Icon(Icons.electric_bolt_outlined,
                    size: 17, color: Color(0xFFEA580C)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: const Text(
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
            _buildInfoItem(
                'Component to be Isolated', comp, Icons.build_circle_outlined),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem('Type of Isolation', type,
                      Icons.settings_input_component_outlined),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildInfoItem('Status of Isolation', status,
                      Icons.check_circle_outline_rounded),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ─── 4. Checklist Questions Section ──────────────────────────
  Widget _buildChecklistResponsesSection() {
    final list = controller.checklistResponses;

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
              final qText = (itemMap['question_text'] ??
                      itemMap['question'] ??
                      itemMap['title'] ??
                      itemMap['text'] ??
                      'Question #${idx + 1}')
                  .toString();
              final answer = (itemMap['answer'] ?? itemMap['response'] ?? 'N/A')
                  .toString()
                  .toUpperCase();
              final remarks = (itemMap['remarks'] ?? itemMap['remark'] ?? '')
                  .toString()
                  .trim();
              final qId = itemMap['question_id'] ?? itemMap['id'];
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Orange Question Number Circle Badge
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
                          // Question Text
                          Text(
                            qText,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 6),

                          // Answer: [ Pill Badge ]
                          Row(
                            children: [
                              const Text(
                                'Answer:  ',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: ansBg,
                                  borderRadius: BorderRadius.circular(6),
                                  border:
                                      Border.all(color: ansBorder, width: 1.1),
                                ),
                                child: Text(
                                  answer,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: ansText,
                                  ),
                                ),
                              ),
                            ],
                          ),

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
                          if (controller.canReact) ...[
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
                                Text(
                                  remarks.isNotEmpty
                                      ? remarks
                                      : 'No discussion yet.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontStyle: remarks.isNotEmpty
                                        ? FontStyle.normal
                                        : FontStyle.italic,
                                    fontWeight: remarks.isNotEmpty
                                        ? FontWeight.w500
                                        : FontWeight.w400,
                                    color: remarks.isNotEmpty
                                        ? const Color(0xFF334155)
                                        : const Color(0xFF94A3B8),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Display Rejected Comment by Checker if this question was rejected
                          Builder(builder: (_) {
                            final rejComment =
                                controller.rejectedQuestionComments[qId];
                            if (rejComment == null ||
                                rejComment.trim().isEmpty) {
                              return const SizedBox.shrink();
                            }
                            return Container(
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
                                    rejComment,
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
                            );
                          }),

                          // Checker Remark input when canReact is true
                          if (controller.canReact) ...[
                            const SizedBox(height: 8),
                            const Text(
                              'Checker Remark',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF475569),
                              ),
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
                                    'Add your remark for this checklist point (Optional)...',
                                hintStyle: const TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF94A3B8),
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.all(10),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                      color: Color(0xFFE2E8F0)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                      color: Color(0xFFE2E8F0)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                      color: Color(0xFFFF7A22)),
                                ),
                              ),
                            ),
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

  // ─── 5. TBT Attendance Section ───────────────────────────────
  Widget _buildTbtAttendanceSection() {
    final sheet = controller.tbtSheet;
    final rows = controller.tbtRows;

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
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFED7AA)),
                ),
                child: const Icon(Icons.group_outlined,
                    size: 17, color: Color(0xFFFF7A22)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'TBT Attendance',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      'Tool Box Talk Training & Verification',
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
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFFED7AA)),
                ),
                child: Text(
                  '${rows.length} Person(s)',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFF7A22),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 10),

          // TBT Meta
          if (sheet.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 4,
                        child: _buildInfoItem(
                          'Format No.',
                          (sheet['format_no'] ?? '-').toString(),
                          Icons.tag_rounded,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 3,
                        child: _buildInfoItem(
                          'Revision',
                          (sheet['revision_no'] ?? '-').toString(),
                          Icons.replay_rounded,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 4,
                        child: _buildInfoItem(
                          'Training Date',
                          (sheet['date_of_training'] ?? '-').toString(),
                          Icons.calendar_today_rounded,
                        ),
                      ),
                    ],
                  ),
                  if (sheet['topic'] != null &&
                      sheet['topic'].toString().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _buildInfoItem(
                      'Topic Discussed',
                      sheet['topic'].toString(),
                      Icons.topic_outlined,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Attendee Rows
          if (rows.isNotEmpty)
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: rows.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, idx) {
                final r = rows[idx];
                final rMap = r is Map
                    ? Map<String, dynamic>.from(r)
                    : <String, dynamic>{};
                final name = (rMap['person_name'] ??
                        rMap['name'] ??
                        'Workman #${idx + 1}')
                    .toString();
                final desig = (rMap['designation'] ?? 'Workman').toString();
                final contractor =
                    (rMap['contractor_name'] ?? rMap['contractor'] ?? '-')
                        .toString();
                final sigUrl = (rMap['signature_url'] ??
                        rMap['signature'] ??
                        rMap['signature_path'])
                    ?.toString();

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
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: Center(
                          child: Text(
                            '${idx + 1}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '$desig  •  $contractor',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF64748B),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      if (sigUrl != null && sigUrl.isNotEmpty) ...[
                        InkWell(
                          onTap: () => _openImageViewer(
                            context,
                            sigUrl,
                            title: 'Attendee Signature',
                            subtitle: '$name ($desig)',
                          ),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            width: 60,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border:
                                  Border.all(color: const Color(0xFFCBD5E1)),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Padding(
                                    padding: const EdgeInsets.all(2),
                                    child: _buildImageWidget(sigUrl,
                                        fit: BoxFit.contain),
                                  ),
                                ),
                                Positioned(
                                  right: 2,
                                  bottom: 2,
                                  child: Container(
                                    padding: const EdgeInsets.all(1.5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFF7A22)
                                          .withValues(alpha: 0.85),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.zoom_in_rounded,
                                        size: 9, color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ] else ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0xFFBBF7D0)),
                          ),
                          child: const Text(
                            'Signed',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF16A34A),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
        ],
      ),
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

  void _handleRejectClick(BuildContext context) {
    // Sync text from controllers
    _questionRemarkControllers.forEach((qId, c) {
      if (c.text.trim().isNotEmpty) {
        controller.setQuestionRemark(qId, c.text.trim());
      }
    });

    bool hasRemark =
        controller.questionRemarks.values.any((r) => r.trim().isNotEmpty);
    if (!hasRemark) {
      Get.snackbar(
        'Remark Required',
        'Please add a remark on at least one checklist point before rejecting.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFEF2F2),
        colorText: const Color(0xFFDC2626),
        margin: const EdgeInsets.all(16),
        borderRadius: 8,
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.warning_amber_rounded, color: Color(0xFFDC2626)),
      );
      return;
    }

    _showReactionSignatureDialog(context, action: 'reject');
  }

  void _handleApproveClick(BuildContext context) {
    // Sync text from controllers
    _questionRemarkControllers.forEach((qId, c) {
      if (c.text.trim().isNotEmpty) {
        controller.setQuestionRemark(qId, c.text.trim());
      }
    });

    _showReactionSignatureDialog(context, action: 'approve');
  }

  void _showReactionSignatureDialog(BuildContext context,
      {required String action}) {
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

                                      final success =
                                          await controller.submitPermitAction(
                                        action: action,
                                        signatureBytes: bytes,
                                      );

                                      if (dialogCtx.mounted) {
                                        Navigator.of(dialogCtx).pop();
                                      }

                                      if (success) {
                                        Get.snackbar(
                                          'Success',
                                          isApprove
                                              ? 'Permit approved successfully!'
                                              : 'Permit rejected successfully!',
                                          snackPosition: SnackPosition.BOTTOM,
                                          backgroundColor:
                                              const Color(0xFFF0FDF4),
                                          colorText: const Color(0xFF15803D),
                                          margin: const EdgeInsets.all(16),
                                          borderRadius: 8,
                                          icon: const Icon(
                                              Icons.check_circle_rounded,
                                              color: Color(0xFF16A34A)),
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
        );
      },
    ).then((_) => sigController.dispose());
  }

  // ─── 7. Signatures & Workflow Section ─────────────────────────
  Widget _buildSignaturesAndWorkflowSection() {
    final allSigs = controller.allWorkflowSignatures;
    final makerSigUrl = controller.makerSignatureUrl;
    final checkerSigUrl = controller.checkerSignatureUrl;
    final approverSigUrl = controller.approverSignatureUrl;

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
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: allSigs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, idx) {
                final sigItem = allSigs[idx];
                final title = (sigItem['title'] ?? 'Signature').toString();
                final subtitle = (sigItem['subtitle'] ?? 'Signed').toString();
                final sigUrl = sigItem['sig_url']?.toString();
                final roleTag =
                    (sigItem['role_tag'] ?? 'Authorized').toString();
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
            ),
          ] else ...[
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
                child: ElevatedButton.icon(
                  onPressed: () => _showResubmitDialog(context),
                  icon: const Icon(Icons.replay_rounded, size: 16),
                  label: const Text('Resubmit Permit'),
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
        return StatefulBuilder(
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
                                              Get.snackbar(
                                                'Success',
                                                'Permit closure requested successfully!',
                                                snackPosition:
                                                    SnackPosition.BOTTOM,
                                                backgroundColor:
                                                    const Color(0xFFF0FDF4),
                                                colorText:
                                                    const Color(0xFF15803D),
                                                margin:
                                                    const EdgeInsets.all(16),
                                                borderRadius: 8,
                                                duration:
                                                    const Duration(seconds: 3),
                                                icon: const Icon(
                                                    Icons.check_circle_rounded,
                                                    color: Color(0xFF16A34A)),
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
        );
      },
    ).then((_) {
      remarksCtrl.dispose();
      sigCtrl.dispose();
    });
  }

  // ─── Cancel Permit Dialog ────────────────────────────────────
  void _showCancelDialog(BuildContext context) {
    final TextEditingController remarksCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (dlgCtx) {
        return AlertDialog(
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
                  Get.snackbar(
                    'Success',
                    'Permit cancelled successfully.',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: const Color(0xFFF0FDF4),
                    colorText: const Color(0xFF15803D),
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
        );
      },
    );
  }

  // ─── Resubmit Permit Dialog ──────────────────────────────────
  void _showResubmitDialog(BuildContext context) {
    // Check if any rejected questions still need comments
    final rejected = controller.rejectedQuestionComments;
    for (final qId in rejected.keys) {
      final comment = controller.getResubmissionComment(qId);
      if (comment.trim().isEmpty) {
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
        return Dialog(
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
                              Get.snackbar(
                                'Success',
                                'Permit resubmitted successfully! Routed back to review group.',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: const Color(0xFFF0FDF4),
                                colorText: const Color(0xFF15803D),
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
        );
      },
    ).then((_) {
      sigCtrl.dispose();
      remarksCtrl.dispose();
    });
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
