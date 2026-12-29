// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/src/new_ui/hoto_inspection_page.dart';
import 'package:konstruct/widget/custom_app_bar.dart';
import 'snagging_questions_page.dart';

class HandoverSelectionPage extends StatelessWidget {
  const HandoverSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      HandoverItem(
        title: 'Concrete Structure',
        subtitle: 'Tower Alpha-1 • Level 02',
        fromTeam: 'RCC Team',
        toTeam: 'MEP Team',
        status: 'READY',
        statusColor: const Color(0xFF34C759),
        buttonText: 'View Details',
      ),
      HandoverItem(
        title: 'HVAC Ducting',
        subtitle: 'Substation Beta-2 • Level 01',
        fromTeam: 'MEP Team',
        toTeam: 'Finishing Team',
        status: 'PENDING',
        statusColor: const Color(0xFFF5A623),
        buttonText: 'View Details',
      ),
      HandoverItem(
        title: 'Electrical Fit-out',
        subtitle: 'Tower Alpha-1 • Sector B',
        fromTeam: 'Electrical Sub',
        toTeam: 'Operations',
        status: 'COMPLETED',
        statusColor: const Color(0xFF4A90E2),
        buttonText: 'View Report',
      ),
    ];

    return Scaffold(
      appBar: CustomAppBar(title: "Checklist"),
      body: SafeArea(
        child: Column(
          children: [
            // const _TopHeader(),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFF7F7FB),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(26),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // const _UserInfoTile(),
                      // const SizedBox(height: 20),
                      // const Text(
                      //   'Contractor Handover (HOTO)',
                      //   style: TextStyle(
                      //     fontSize: 18,
                      //     fontWeight: FontWeight.w800,
                      //     color: Color(0xFF22252B),
                      //   ),
                      // ),
                      // const SizedBox(height: 6),
                      // const Text(
                      //   'Review and manage work category handovers\nbetween teams.',
                      //   style: TextStyle(
                      //     fontSize: 13,
                      //     height: 1.45,
                      //     color: Color(0xFF7C8190),
                      //   ),
                      // ),
                      // const SizedBox(height: 18),
                      // const _ScanQrCard(),
                      // const SizedBox(height: 20),
                      const SizedBox(height: 16),
                      const _SectionLabel('TOWER'),
                      const SizedBox(height: 6),
                      const _DropdownCard(label: 'Tower KT-3'),
                      const SizedBox(height: 14),
                      const _SectionLabel('SNAGGING STEP PHASE'),
                      const SizedBox(height: 6),
                      const _DropdownCard(
                        label: 'Phase 01 - Pre-Handover',
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'WORK CATEGORIES',
                        style: TextStyle(
                          fontSize: 12,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF9AA0AE),
                        ),
                      ),
                      const SizedBox(height: 14),
                      ...items.map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _HandoverCard(item: e),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Center(
                        child: Text(
                          'Showing 3 active handovers for your teams.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF7C8190),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopHeader extends StatelessWidget {
  const _TopHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 92,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: Color(0xFF1F2025),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: const Icon(
              Icons.dashboard_customize_outlined,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'HOTO Handover Selection',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserInfoTile extends StatelessWidget {
  const _UserInfoTile();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D2433).withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: Color(0xFFE9EEF7),
            child: Icon(
              Icons.person,
              color: Color(0xFF36507A),
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Field Ops',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2B3140),
              ),
            ),
          ),
          Icon(
            Icons.notifications_none_rounded,
            color: const Color(0xFF677085).withValues(alpha: 0.9),
            size: 20,
          ),
        ],
      ),
    );
  }
}

class _ScanQrCard extends StatelessWidget {
  const _ScanQrCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [Color(0xFF0E63E8), Color(0xFF0B56CC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0E63E8).withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.qr_code_scanner_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Scan QR Code',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Quick category lookup',
                  style: TextStyle(
                    color: Color(0xFFDCE8FF),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: Colors.white,
            size: 24,
          ),
        ],
      ),
    );
  }
}

class _HandoverCard extends StatelessWidget {
  final HandoverItem item;

  const _HandoverCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEAEAF2)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D2433).withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2B3140),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.subtitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF8B92A3),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              _StatusChip(
                text: item.status,
                color: item.statusColor,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _TeamInfoBlock(
                  label: 'FROM',
                  value: item.fromTeam,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _TeamInfoBlock(
                  label: 'TO',
                  value: item.toTeam,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton(
              onPressed: () {
                // Get.to(() => HotoInspectionPage());
                Get.to(() => SnaggingQuestionsPage());
              },
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: const Color(0xFFF1F3FA),
                foregroundColor: const Color(0xFF6E7690),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                item.buttonText,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String text;
  final Color color;

  const _StatusChip({
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _TeamInfoBlock extends StatelessWidget {
  final String label;
  final String value;

  const _TeamInfoBlock({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF9AA0AE),
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13.5,
            color: Color(0xFF2B3140),
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}

class HandoverItem {
  final String title;
  final String subtitle;
  final String fromTeam;
  final String toTeam;
  final String status;
  final Color statusColor;
  final String buttonText;

  HandoverItem({
    required this.title,
    required this.subtitle,
    required this.fromTeam,
    required this.toTeam,
    required this.status,
    required this.statusColor,
    required this.buttonText,
  });
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 10.5,
        letterSpacing: 0.7,
        fontWeight: FontWeight.w800,
        color: Color(0xFF9AA3B2),
      ),
    );
  }
}

class _DropdownCard extends StatelessWidget {
  final String label;

  const _DropdownCard({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E9F1)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF263042).withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13.5,
                color: Color(0xFF4C5A70),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Color(0xFFA3ABBA),
          ),
        ],
      ),
    );
  }
}
