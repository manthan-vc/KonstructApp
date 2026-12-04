import 'package:flutter/material.dart';
import 'package:konstruct/widget/custom_app_bar.dart';

class ChecklistDetailPage extends StatelessWidget {
  const ChecklistDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      ChecklistDetailItem(
        title: 'Wire Insulation Check',
        description:
        'Verify all wiring insulation meets IS 7671 standards for electrical environments.',
        checked: true,
        trailingDone: true,
        showImagePreview: false,
        actionRightText: 'Raise Issue',
        actionRightColor: const Color(0xFFF7F8FC),
        actionRightTextColor: const Color(0xFF8E97A8),
      ),
      ChecklistDetailItem(
        title: 'Socket Fitting',
        description:
        'Ensure all sockets are flush with the panel surface and mounting screws are torqued correctly.',
        checked: false,
        trailingDone: false,
        showImagePreview: false,
        actionRightText: 'Raise Issue',
        actionRightColor: const Color(0xFFF7F8FC),
        actionRightTextColor: const Color(0xFF8E97A8),
      ),
      ChecklistDetailItem(
        title: 'Grounding Continuity',
        description: '',
        checked: true,
        trailingDone: true,
        showImagePreview: true,
        actionRightText: 'Raise Issue',
        actionRightColor: const Color(0xFFF7F8FC),
        actionRightTextColor: const Color(0xFF8E97A8),
      ),
      ChecklistDetailItem(
        title: 'Busbar Alignment',
        description:
        'Busbar misalignment detected in main panel section. Requires immediate rectification before energizing.',
        checked: false,
        trailingDone: false,
        showImagePreview: false,
        statusTag: 'CRITICAL',
        statusTagColor: const Color(0xFFD94141),
        actionRightText: '1 Active Snag',
        actionRightColor: const Color(0xFFD94141),
        actionRightTextColor: Colors.white,
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF3F5FA),
      appBar: CustomAppBar(title: "Checklist"),
      body: SafeArea(
        child: Column(
          children: [
            // const _PageTopTitle(title: 'Checklist Detail'),
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      children: [
                        // const _HeaderUserBar(
                        //   name: 'Field Ops',
                        //   subtitle: 'LV Panel Installation',
                        //   showAvatarBadge: true,
                        // ),
                        const SizedBox(height: 14),
                        const _ProjectProgressHeader(),
                        const SizedBox(height: 14),
                        const _StageTabs(),
                        const SizedBox(height: 14),
                        ...items.map(
                              (e) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _ChecklistDetailCard(item: e),
                          ),
                        ),
                        const SizedBox(height: 90),
                      ],
                    ),
                  ),
                  const _BottomSubmitBar(),
                  // const _BottomNav(selected: 'Checklist'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChecklistDetailItem {
  final String title;
  final String description;
  final bool checked;
  final bool trailingDone;
  final bool showImagePreview;
  final String? statusTag;
  final Color? statusTagColor;
  final String actionRightText;
  final Color actionRightColor;
  final Color actionRightTextColor;

  ChecklistDetailItem({
    required this.title,
    required this.description,
    required this.checked,
    required this.trailingDone,
    required this.showImagePreview,
    this.statusTag,
    this.statusTagColor,
    required this.actionRightText,
    required this.actionRightColor,
    required this.actionRightTextColor,
  });
}

class _PageTopTitle extends StatelessWidget {
  final String title;
  const _PageTopTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      child: Row(
        children: [
          const Icon(
            Icons.dashboard_customize_outlined,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderUserBar extends StatelessWidget {
  final String name;
  final String subtitle;
  final bool showAvatarBadge;

  const _HeaderUserBar({
    required this.name,
    required this.subtitle,
    required this.showAvatarBadge,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFFE9EEF7),
            child: Icon(
              showAvatarBadge ? Icons.arrow_back : Icons.person,
              size: 18,
              color: const Color(0xFF5D6B82),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2B3140),
                  ),
                ),
                if (subtitle.isNotEmpty)
                  const SizedBox(height: 2),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF99A3B3),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          const Icon(
            Icons.notifications_none_rounded,
            size: 22,
            color: Color(0xFF8590A3),
          ),
          if (showAvatarBadge) ...[
            const SizedBox(width: 10),
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: Color(0xFF0B5ED7),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Text(
                'JS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProjectProgressHeader extends StatelessWidget {
  const _ProjectProgressHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6EAF1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Expanded(
                child: Text(
                  'Electrical Installation',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF3D5E9C),
                  ),
                ),
              ),
              _MiniStatusChip(text: '85% Complete'),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Asset ID: PNL-00452 • Zone 4B',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF99A3B3),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: const LinearProgressIndicator(
              value: 0.85,
              minHeight: 6,
              backgroundColor: Color(0xFFD9DEEA),
              valueColor: AlwaysStoppedAnimation(Color(0xFF0B5ED7)),
            ),
          ),
        ],
      ),
    );
  }
}

class _StageTabs extends StatelessWidget {
  const _StageTabs();

  @override
  Widget build(BuildContext context) {
    final tabs = ['PRE', 'DURING', 'POST'];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: tabs.map((tab) {
          final selected = tab == 'DURING';
          return Column(
            children: [
              Text(
                tab,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? const Color(0xFF6A7285)
                      : const Color(0xFFB3BAC7),
                ),
              ),
              const SizedBox(height: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 60,
                height: 3,
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF0B5ED7)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _ChecklistDetailCard extends StatelessWidget {
  final ChecklistDetailItem item;
  const _ChecklistDetailCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final isCritical = item.statusTag != null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isCritical
              ? const Color(0xFFF0D6D6)
              : const Color(0xFFE7EAF1),
        ),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SquareCheck(checked: item.checked),
              const SizedBox(width: 12),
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
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2B3140),
                            ),
                          ),
                        ),
                        if (isCritical)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: item.statusTagColor!.withOpacity(0.10),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              item.statusTag!,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: item.statusTagColor,
                              ),
                            ),
                          )
                        else
                          Icon(
                            item.trailingDone
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            size: 20,
                            color: item.trailingDone
                                ? const Color(0xFF0B5ED7)
                                : const Color(0xFFD1D8E3),
                          ),
                      ],
                    ),
                    if (item.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        item.description,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.45,
                          color: isCritical
                              ? const Color(0xFFC06F6F)
                              : const Color(0xFF98A1B2),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (item.showImagePreview) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F121A),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.electrical_services_outlined,
                    color: Colors.white70,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F3F8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.add,
                    color: Color(0xFFBDC4D0),
                    size: 30,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _SoftButton(
                  icon: item.showImagePreview
                      ? Icons.photo_camera_outlined
                      : Icons.note_add_outlined,
                  label: item.showImagePreview ? '1 Image' : 'Add Evidence',
                  background: Colors.white,
                  textColor: const Color(0xFF6F7C94),
                  borderColor: const Color(0xFFDCE3EE),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SoftButton(
                  icon: isCritical
                      ? Icons.error
                      : Icons.warning_amber_rounded,
                  label: item.actionRightText,
                  background: item.actionRightColor,
                  textColor: item.actionRightTextColor,
                  borderColor: item.actionRightText == '1 Active Snag'
                      ? item.actionRightColor
                      : const Color(0xFFDCE3EE),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BottomSubmitBar extends StatelessWidget {
  const _BottomSubmitBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: const Color(0xFF0B5ED7),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: const Icon(Icons.play_arrow_rounded, size: 18),
          label: const Text(
            'Submit Checklist',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniStatusChip extends StatelessWidget {
  final String text;
  const _MiniStatusChip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF0FF),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: Color(0xFF5E7BB3),
        ),
      ),
    );
  }
}

class _SquareCheck extends StatelessWidget {
  final bool checked;
  const _SquareCheck({required this.checked});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: checked ? const Color(0xFF0B5ED7) : Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: checked ? const Color(0xFF0B5ED7) : const Color(0xFFD7DDE8),
        ),
      ),
      child: checked
          ? const Icon(Icons.check, size: 14, color: Colors.white)
          : null,
    );
  }
}

class _SoftButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color textColor;
  final Color borderColor;

  const _SoftButton({
    required this.icon,
    required this.label,
    required this.background,
    required this.textColor,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 15, color: textColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final String selected;
  const _BottomNav({required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE8ECF3))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavTile(
            icon: Icons.dashboard_outlined,
            label: 'Dashboard',
            selected: selected == 'Dashboard',
          ),
          _NavTile(
            icon: Icons.local_offer_outlined,
            label: 'HOTO',
            selected: selected == 'HOTO',
          ),
          _NavTile(
            icon: Icons.fact_check_outlined,
            label: 'Checklist',
            selected: selected == 'Checklist',
          ),
          _NavTile(
            icon: Icons.change_history_outlined,
            label: 'Snags',
            selected: selected == 'Snags',
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;

  const _NavTile({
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
        Icon(icon, size: 22, color: color),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}