// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/src/new_ui/checklist_detail_page.dart';
import 'package:konstruct/widget/custom_app_bar.dart';

class ChecklistMainPage extends StatelessWidget {
  const ChecklistMainPage({super.key});

  @override
  Widget build(BuildContext context) {
    final checklist = [
      ChecklistItemData(
        title: 'Civil Foundations',
        subtitle: 'Verified on 24 Oct',
        icon: Icons.check_circle,
        iconBg: const Color(0xFFE7F8EF),
        iconColor: const Color(0xFF22B573),
      ),
      ChecklistItemData(
        title: 'Electrical Wiring',
        subtitle: '2 issues flagged',
        icon: Icons.warning_amber_rounded,
        iconBg: const Color(0xFFFFF1E8),
        iconColor: const Color(0xFFFF7A2F),
      ),
      ChecklistItemData(
        title: 'HVAC Ducting',
        subtitle: 'Not started',
        icon: Icons.remove_circle_outline,
        iconBg: const Color(0xFFF1F3F8),
        iconColor: const Color(0xFF9AA3B2),
      ),
      ChecklistItemData(
        title: 'Plumbing & Sanity',
        subtitle: 'Verified on 25 Oct',
        icon: Icons.check_circle,
        iconBg: const Color(0xFFE7F8EF),
        iconColor: const Color(0xFF22B573),
      ),
    ];

    return Scaffold(
      appBar: CustomAppBar(title: "Checklist"),
      body: SafeArea(
        child: Column(
          children: [
            // const _AppTopBar(),
            // const SizedBox(height: 10),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F8FC),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // const _UserHeaderCard(),
                            // const SizedBox(height: 14),
                            // const _InfoCard(
                            //   icon: Icons.account_tree_outlined,
                            //   label: 'Current Project',
                            //   title: 'Skyline Tower A',
                            //   subtitle:
                            //   'Central Business District - Sector 4',
                            // ),
                            // const SizedBox(height: 12),
                            // const _InfoCard(
                            //   icon: Icons.construction_outlined,
                            //   label: 'Asset Identification',
                            //   title: 'LV Panel #082',
                            //   subtitle: 'Electrical Room - Level 12',
                            //   trailingBox: true,
                            // ),
                            // const SizedBox(height: 18),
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
                            Row(
                              children: const [
                                Expanded(
                                  child: Text(
                                    'INSPECTION CHECKLIST',
                                    style: TextStyle(
                                      fontSize: 12,
                                      letterSpacing: 0.7,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF7E8798),
                                    ),
                                  ),
                                ),
                                Text(
                                  '68% Complete',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF7E8798),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ...checklist.map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _ChecklistTile(item: item),
                              ),
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: () {
                                  Get.to(() => ChecklistDetailPage());
                                },
                                style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  backgroundColor: const Color(0xFF0B5ED7),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Text(
                                      'Confirm Selection',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Icon(Icons.arrow_forward, size: 18),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                'Ensure all asset details are correct before proceeding\nto final submission.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  height: 1.45,
                                  color: Color(0xFF9AA3B2),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // const _BottomNavBar(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppTopBar extends StatelessWidget {
  const _AppTopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Icon(
          Icons.dashboard_customize_outlined,
          color: Colors.white,
          size: 18,
        ),
        SizedBox(width: 8),
        Text(
          'Checklist Main',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _UserHeaderCard extends StatelessWidget {
  const _UserHeaderCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF263042).withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 16,
            backgroundColor: Color(0xFFE9EEF7),
            child: Icon(
              Icons.person,
              size: 16,
              color: Color(0xFF35507A),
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
            color: const Color(0xFF7C8596).withValues(alpha: 0.95),
            size: 20,
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String title;
  final String subtitle;
  final bool trailingBox;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.title,
    required this.subtitle,
    this.trailingBox = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE9ECF3)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF263042).withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          if (!trailingBox) ...[
            Padding(
              padding: const EdgeInsets.only(right: 10, top: 2),
              child: Icon(
                icon,
                size: 18,
                color: const Color(0xFF9AA3B2),
              ),
            ),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF98A1B2),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF314056),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF9AA3B2),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (trailingBox)
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF0FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.autorenew_rounded,
                size: 18,
                color: Color(0xFF6E7CB6),
              ),
            ),
        ],
      ),
    );
  }
}

class _ChecklistTile extends StatelessWidget {
  final ChecklistItemData item;

  const _ChecklistTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE9ECF3)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF263042).withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: item.iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              item.icon,
              size: 18,
              color: item.iconColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2B3140),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.subtitle,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: item.subtitle == '2 issues flagged'
                        ? const Color(0xFFFF7A2F)
                        : const Color(0xFF98A1B2),
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: Color(0xFFA3ABBA),
            size: 20,
          ),
        ],
      ),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(18),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: const [
          _NavItem(
            icon: Icons.dashboard_outlined,
            label: 'Dashboard',
            selected: false,
          ),
          _NavItem(
            icon: Icons.local_offer_outlined,
            label: 'HOTO',
            selected: false,
          ),
          _NavItem(
            icon: Icons.fact_check_outlined,
            label: 'Checklist',
            selected: true,
          ),
          _NavItem(
            icon: Icons.change_history_outlined,
            label: 'Snags',
            selected: false,
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? const Color(0xFF0B5ED7) : const Color(0xFF99A2B2);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

class ChecklistItemData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;

  ChecklistItemData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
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
