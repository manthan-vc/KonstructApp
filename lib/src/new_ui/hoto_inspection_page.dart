import 'package:flutter/material.dart';
import 'package:konstruct/widget/custom_app_bar.dart';

class HotoInspectionPage extends StatelessWidget {
  const HotoInspectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final inspections = [
      InspectionItem(
        title: 'Wire Insulation Check',
        description:
        'Verify dielectric strength of insulation\nfor all main lines.',
        status: 'VERIFIED',
        statusColor: const Color(0xFF35B56A),
        leadingType: InspectionLeadingType.success,
        highlightLeft: true,
        primaryButton: ActionButtonData(
          label: 'Add Evidence',
          icon: Icons.note_add_outlined,
          backgroundColor: Colors.white,
          textColor: const Color(0xFF8E97A8),
          borderColor: const Color(0xFFE7EAF1),
        ),
        secondaryButton: ActionButtonData(
          label: 'Raise Issue',
          icon: Icons.error_outline,
          backgroundColor: Colors.white,
          textColor: const Color(0xFF8E97A8),
          borderColor: const Color(0xFFE7EAF1),
        ),
      ),
      InspectionItem(
        title: 'Socket Fitting',
        description:
        'Confirm all terminal screws are torqued\nto spec in kitchen area.',
        status: 'ACTIVE',
        statusColor: const Color(0xFF4F78C9),
        leadingType: InspectionLeadingType.active,
        primaryButton: ActionButtonData(
          label: 'Add Evidence',
          icon: Icons.note_add_outlined,
          backgroundColor: const Color(0xFF0B5ED7),
          textColor: Colors.white,
          borderColor: const Color(0xFF0B5ED7),
        ),
        secondaryButton: ActionButtonData(
          label: 'Raise Issue',
          icon: Icons.warning_amber_rounded,
          backgroundColor: Colors.white,
          textColor: const Color(0xFFD97757),
          borderColor: const Color(0xFFF1D6CA),
        ),
      ),
      InspectionItem(
        title: 'Earthing Continuity',
        description:
        'Test continuity between main earth terminal and\nall exposed metal parts.',
        status: '',
        statusColor: const Color(0xFF98A1B2),
        leadingType: InspectionLeadingType.pending,
        primaryButton: ActionButtonData(
          label: 'Add Evidence',
          icon: Icons.note_add_outlined,
          backgroundColor: const Color(0xFFF8F9FC),
          textColor: const Color(0xFFC0C6D2),
          borderColor: const Color(0xFFE7EAF1),
        ),
        secondaryButton: ActionButtonData(
          label: 'Raise Issue',
          icon: Icons.error_outline,
          backgroundColor: const Color(0xFFF8F9FC),
          textColor: const Color(0xFFC0C6D2),
          borderColor: const Color(0xFFE7EAF1),
        ),
      ),
    ];

    return Scaffold(
      appBar: CustomAppBar(title: "HOTO"),
      body: SafeArea(
        child: Column(
          children: [
            // const _ScreenTitle(),
            const SizedBox(height: 10),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F8FC),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.16),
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
                            const _ProgressCard(),
                            const SizedBox(height: 14),
                            const _CategoryTabs(),
                            const SizedBox(height: 14),
                            ...inspections.map(
                                  (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _InspectionCard(item: item),
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  elevation: 6,
                                  shadowColor: const Color(0xFF0B5ED7)
                                      .withValues(alpha: 0.28),
                                  backgroundColor: const Color(0xFF0B5ED7),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.center,
                                  children: const [
                                    Text(
                                      'Submit Batch',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(width: 6),
                                    Icon(
                                      Icons.play_arrow_rounded,
                                      size: 18,
                                    ),
                                  ],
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

class _ScreenTitle extends StatelessWidget {
  const _ScreenTitle();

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
          'HOTO Inspection',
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
            color: const Color(0xFF283142).withValues(alpha: 0.05),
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

class _ProgressCard extends StatelessWidget {
  const _ProgressCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F4FB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE6E9F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'OVERALL PROGRESS',
            style: TextStyle(
              fontSize: 10.5,
              letterSpacing: 0.7,
              fontWeight: FontWeight.w800,
              color: Color(0xFF9AA3B2),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: const [
              Expanded(
                child: Text(
                  'Inspection Phase',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2B3140),
                  ),
                ),
              ),
              Text(
                '2 / 3 Tasks',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF596377),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: 0.66,
              minHeight: 6,
              backgroundColor: const Color(0xFFD9DEEA),
              valueColor: const AlwaysStoppedAnimation(Color(0xFF0B5ED7)),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTabs extends StatelessWidget {
  const _CategoryTabs();

  @override
  Widget build(BuildContext context) {
    final tabs = ['Civil', 'Elec', 'Plumb', 'HVAC'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: tabs.map((tab) {
          final selected = tab == 'Elec';
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFF0B5ED7)
                    : const Color(0xFFF0F2F7),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: selected
                      ? const Color(0xFF0B5ED7)
                      : const Color(0xFFE6E9F0),
                ),
              ),
              child: Text(
                tab,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? Colors.white
                      : const Color(0xFF7C8596),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _InspectionCard extends StatelessWidget {
  final InspectionItem item;

  const _InspectionCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.highlightLeft
              ? const Color(0xFF87D7A6)
              : const Color(0xFFE7EAF1),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF283142).withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.highlightLeft)
            Container(
              width: 4,
              height: 132,
              decoration: const BoxDecoration(
                color: Color(0xFF2BC46D),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                item.highlightLeft ? 10 : 12,
                12,
                12,
                12,
              ),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _LeadingStatus(type: item.leadingType),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: const TextStyle(
                                      fontSize: 14.2,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF2B3140),
                                    ),
                                  ),
                                ),
                                if (item.status.isNotEmpty)
                                  Text(
                                    item.status,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: item.statusColor,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.description,
                              style: const TextStyle(
                                fontSize: 11.5,
                                height: 1.45,
                                color: Color(0xFF8F98A9),
                                fontWeight: FontWeight.w600,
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
                      Expanded(
                        child: _ActionButton(data: item.primaryButton),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ActionButton(data: item.secondaryButton),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeadingStatus extends StatelessWidget {
  final InspectionLeadingType type;

  const _LeadingStatus({required this.type});

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case InspectionLeadingType.success:
        return const Icon(
          Icons.check_circle,
          color: Color(0xFF29B765),
          size: 20,
        );
      case InspectionLeadingType.active:
        return Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFF7B8AA4),
              width: 2,
            ),
          ),
        );
      case InspectionLeadingType.pending:
        return Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFD2D7E2),
              width: 2,
            ),
          ),
        );
    }
  }
}

class _ActionButton extends StatelessWidget {
  final ActionButtonData data;

  const _ActionButton({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: data.backgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: data.borderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(data.icon, size: 15, color: data.textColor),
          const SizedBox(width: 6),
          Text(
            data.label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: data.textColor,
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
    final color =
    selected ? const Color(0xFF0B5ED7) : const Color(0xFF99A2B2);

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

enum InspectionLeadingType {
  success,
  active,
  pending,
}

class InspectionItem {
  final String title;
  final String description;
  final String status;
  final Color statusColor;
  final InspectionLeadingType leadingType;
  final bool highlightLeft;
  final ActionButtonData primaryButton;
  final ActionButtonData secondaryButton;

  InspectionItem({
    required this.title,
    required this.description,
    required this.status,
    required this.statusColor,
    required this.leadingType,
    this.highlightLeft = false,
    required this.primaryButton,
    required this.secondaryButton,
  });
}

class ActionButtonData {
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color textColor;
  final Color borderColor;

  ActionButtonData({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.textColor,
    required this.borderColor,
  });
}