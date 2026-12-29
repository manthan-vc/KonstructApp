// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/src/new_ui/snagging_questions_page.dart';
import 'package:konstruct/widget/custom_app_bar.dart';
import 'handover_selection_page.dart';

class SnaggingSelectionPage extends StatelessWidget {
  const SnaggingSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final units = [
      '1001',
      '1002',
      '1003',
      '1004',
      '0901',
      '0902',
      '0903',
      '0904',
      '0101',
      '0102',
      '0103',
      '0104',
    ];

    return Scaffold(
      appBar: CustomAppBar(title: "Snagging"),
      body: SafeArea(
        child: Column(
          children: [
            // const _TopTitleBar(),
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
                            // const SizedBox(height: 16),
                            const Text(
                              'Snagging Flow',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF3B5E9B),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Select tower and unit to begin inspection',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF99A3B3),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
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
                            _UnitSelectorCard(units: units),
                            const SizedBox(height: 14),
                            const _SelectedUnitCard(),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: () {
                                  // Get.to(() => SnaggingQuestionsPage());
                                  Get.to(() => HandoverSelectionPage());
                                },
                                style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  backgroundColor: const Color(0xFF0B5ED7),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Text(
                                      'View Work',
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
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              height: 44,
                              child: OutlinedButton.icon(
                                onPressed: () {},
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(
                                    color: Color(0xFFE1E6F0),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.history,
                                  size: 18,
                                  color: Color(0xFF728099),
                                ),
                                label: const Text(
                                  'Audit Trail',
                                  style: TextStyle(
                                    color: Color(0xFF728099),
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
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

class _TopTitleBar extends StatelessWidget {
  const _TopTitleBar();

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
          'Snagging Selection',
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

class _UnitSelectorCard extends StatelessWidget {
  final List<String> units;

  const _UnitSelectorCard({required this.units});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE6EAF2)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF263042).withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Expanded(
                child: Text(
                  'KT-3 Structure',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF4A5568),
                  ),
                ),
              ),
              _LegendDot(
                color: Color(0xFF0B5ED7),
                text: 'SELECTED',
              ),
              SizedBox(width: 10),
              _LegendDot(
                color: Color(0xFFE8ECF4),
                text: 'AVAILABLE',
                filled: false,
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Click a unit to select for\nsnagging',
            style: TextStyle(
              fontSize: 11.5,
              height: 1.4,
              color: Color(0xFF9AA3B2),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          const _FloorPill(label: 'PENTHOUSE LEVEL 11'),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            itemCount: 8,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.05,
            ),
            itemBuilder: (context, index) {
              final unit = units[index];
              final isSelected = unit == '1001';
              return _UnitTile(
                label: unit,
                selected: isSelected,
              );
            },
          ),
          const SizedBox(height: 10),
          const Center(
            child: Text(
              '⋮',
              style: TextStyle(
                color: Color(0xFFD0D5DF),
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Center(
            child: Text(
              'Floor 10 - 02',
              style: TextStyle(
                fontSize: 10.5,
                color: Color(0xFFD0D5DF),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            itemCount: 4,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.05,
            ),
            itemBuilder: (context, index) {
              final unit = units[index + 8];
              return _UnitTile(
                label: unit,
                selected: false,
              );
            },
          ),
          const SizedBox(height: 12),
          const _FloorPill(label: 'PODIUM & LOBBY'),
        ],
      ),
    );
  }
}

class _UnitTile extends StatelessWidget {
  final String label;
  final bool selected;

  const _UnitTile({
    required this.label,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: selected ? const Color(0xFF0B5ED7) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: selected ? const Color(0xFF0B5ED7) : const Color(0xFFE6EAF2),
          width: 1.2,
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: const Color(0xFF0B5ED7).withValues(alpha: 0.22),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : const Color(0xFF6C778A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            selected ? 'SELECTED' : '',
            style: TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              color: selected
                  ? Colors.white.withValues(alpha: 0.82)
                  : Colors.transparent,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String text;
  final bool filled;

  const _LegendDot({
    required this.color,
    required this.text,
    this.filled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: filled ? color : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: color),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 9,
            color: Color(0xFFA0A8B8),
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _FloorPill extends StatelessWidget {
  final String label;

  const _FloorPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6FB),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            letterSpacing: 1.1,
            color: Color(0xFFB0B7C7),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _SelectedUnitCard extends StatelessWidget {
  const _SelectedUnitCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE6EAF2)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF263042).withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF0FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.apartment_rounded,
                  color: Color(0xFF4E6FB4),
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Unit 1001',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF46546A),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '3 Bedroom + Study • Type B-32 • 1450\nsq.ft',
                      style: TextStyle(
                        fontSize: 10.8,
                        height: 1.4,
                        color: Color(0xFF9AA3B2),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: const [
              Expanded(
                child: _StatMiniCard(
                  title: 'LAST\nINSPECTION',
                  value: '12 Oct 2023',
                  valueColor: Color(0xFF46546A),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _StatMiniCard(
                  title: 'OPEN SNAGS',
                  value: '14 Pending',
                  valueColor: Color(0xFFD97757),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatMiniCard extends StatelessWidget {
  final String title;
  final String value;
  final Color valueColor;

  const _StatMiniCard({
    required this.title,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFD),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8ECF4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              height: 1.3,
              color: Color(0xFF6B7689),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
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
            selected: false,
          ),
          _NavItem(
            icon: Icons.change_history_outlined,
            label: 'Snags',
            selected: true,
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
