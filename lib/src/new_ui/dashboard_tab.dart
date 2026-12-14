// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../notification/screen/notification_screen.dart';
import 'checklist_main_page.dart';
import 'handover_selection_page.dart';
import 'snagging_selection_page.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildMainCard(),
        ],
      ),
    );
  }

  Widget _buildMainCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        // borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xffe5e3ea)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProfileHeader(),
          const SizedBox(height: 18),
          // const Text(
          //   "Welcome, Alex",
          //   style: TextStyle(
          //     fontSize: 16,
          //     fontWeight: FontWeight.w800,
          //     color: Color(0xff2e2e36),
          //   ),
          // ),
          // const SizedBox(height: 4),
          // const Text(
          //   "Project Skyview Residential Phase 2",
          //   style: TextStyle(
          //     fontSize: 11.5,
          //     fontWeight: FontWeight.w500,
          //     color: Color(0xff9a98a2),
          //   ),
          // ),
          // const SizedBox(height: 16),
          _buildActiveWorkflowCard(),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildSmallInfoCard(
                  iconBg: const Color(0xffe8edff),
                  icon: Icons.assignment_outlined,
                  title: "Checklist",
                  subtitle: "12 items pending",
                  iconColor: const Color(0xff7b89c8),
                  onTap: () {
                    Get.to(() => ChecklistMainPage());
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildSmallInfoCard(
                  iconBg: const Color(0xffffece3),
                  icon: Icons.change_history_outlined,
                  title: "Snags",
                  subtitle: "4 high priority",
                  iconColor: const Color(0xffd38b67),
                  onTap: () {
                    Get.to(() => SnaggingSelectionPage());
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildProgressCard(),
          const SizedBox(height: 16),
          Row(
            children: const [
              Text(
                "Priority Tasks",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xff2f2f39),
                ),
              ),
              Spacer(),
              Text(
                "View all",
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xff8c89a0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildTaskCard(
            danger: true,
            title: "Water leakage in duct",
            subTitle: "Plumbing • Shaft 04",
            tag: "Urgent",
            assigneeText: "Assigned to Sarah M.",
          ),
          const SizedBox(height: 10),
          _buildTaskCard(
            danger: false,
            title: "Panel DB Wiring",
            subTitle: "Electrical • Room 402",
            tag: "High",
            assigneeText: "+2 Assigned",
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard({
    required bool danger,
    required String title,
    required String subTitle,
    required String tag,
    required String assigneeText,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xfffcfcfd),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xffe7e5eb)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              color: danger ? const Color(0xffffefef) : const Color(0xffe8eefc),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              danger ? Icons.priority_high : Icons.bolt,
              size: 18,
              color: danger ? const Color(0xffe06464) : const Color(0xff6f83b7),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xff34343c),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: danger
                            ? const Color(0xffffeeee)
                            : const Color(0xfff0edf7),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: danger
                              ? const Color(0xffdf7878)
                              : const Color(0xff7c7590),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  subTitle,
                  style: const TextStyle(
                    fontSize: 11.2,
                    fontWeight: FontWeight.w500,
                    color: Color(0xff8c8996),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildMiniAvatar(const Color(0xff0f1a2f)),
                    Transform.translate(
                      offset: const Offset(-6, 0),
                      child: _buildMiniAvatar(const Color(0xff1e7b76)),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      assigneeText,
                      style: const TextStyle(
                        fontSize: 11.2,
                        fontWeight: FontWeight.w600,
                        color: Color(0xff7c7887),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniAvatar(Color color) {
    return Container(
      height: 18,
      width: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Row(
      children: [
        Container(
          height: 34,
          width: 34,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [Color(0xff0d1a2b), Color(0xff2d7ac7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Icon(Icons.person, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Text(
            "Field Ops",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xff3d5ea8),
            ),
          ),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Get.to(() => const NotificationScreen());
          },
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Icon(Icons.notifications_none_outlined,
                color: Colors.grey.shade600, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildActiveWorkflowCard() {
    return GestureDetector(
      onTap: () {
        Get.to(() => HandoverSelectionPage());
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            colors: [Color(0xff114fb8), Color(0xff0a67d1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "ACTIVE WORKFLOW",
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xff9cc0ff),
                      letterSpacing: .5,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    "HOTO",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    "Handover and Takeover records",
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Color(0xffdce9ff),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 52,
              width: 52,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.handshake_outlined,
                  color: Colors.white, size: 26),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallInfoCard({
    required Color iconBg,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required void Function()? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
        decoration: BoxDecoration(
          color: const Color(0xfffcfcfd),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xffe6e4eb)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 30,
              width: 30,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 17, color: iconColor),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Color(0xff35353d),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11.2,
                fontWeight: FontWeight.w500,
                color: Color(0xff8e8b97),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: const Color(0xfffcfcfd),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xffe6e4eb)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Expanded(
                child: Text(
                  "Daily Progress",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xff32323a),
                  ),
                ),
              ),
              Text(
                "68%",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xff34579d),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          const Text(
            "Floor 4 - Block A",
            style: TextStyle(
              fontSize: 11.2,
              fontWeight: FontWeight.w500,
              color: Color(0xff8f8b98),
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              children: [
                Container(
                  height: 8,
                  width: double.infinity,
                  color: const Color(0xffe7e7ec),
                ),
                Container(
                  height: 8,
                  width: 140,
                  color: const Color(0xff114fb8),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _LegendItem(label: "CIV", value: "85%", color: Color(0xff114fb8)),
              _LegendItem(label: "ELE", value: "42%", color: Color(0xff4b4b4b)),
              _LegendItem(label: "PLU", value: "77%", color: Color(0xffd58f45)),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _LegendItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              height: 6,
              width: 6,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: Color(0xff6d6976),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xff34343c),
          ),
        ),
      ],
    );
  }
}
