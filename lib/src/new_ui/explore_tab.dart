// Flutter imports:
import 'package:flutter/material.dart';

class ExploreTab extends StatelessWidget {
  const ExploreTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        // borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xffe5e3ea)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(
              height: 16.0,
            ),
            _buildProfileHeader(),
            const SizedBox(
              height: 16.0,
            ),
            Row(
              children: [
                Expanded(
                  child: _buildSmallInfoCard(
                    iconBg: const Color(0xffe8edff),
                    icon: Icons.remove_red_eye,
                    title: "Observation",
                    subtitle: "Monitor and track",
                    iconColor: const Color(0xff7b89c8),
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildSmallInfoCard(
                    iconBg: const Color(0xffffece3),
                    icon: Icons.safety_check,
                    title: "Safety",
                    subtitle: "Safety Protocols",
                    iconColor: const Color(0xffd38b67),
                    onTap: () {},
                  ),
                ),
              ],
            ),
            const SizedBox(
              height: 16.0,
            ),
            Row(
              children: [
                Expanded(
                  child: _buildSmallInfoCard(
                    iconBg: const Color(0xffe8edff),
                    icon: Icons.work,
                    title: "Work Permit",
                    subtitle: "Create and approve",
                    iconColor: const Color(0xff7b89c8),
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildSmallInfoCard(
                    iconBg: const Color(0xffffece3),
                    icon: Icons.warning_rounded,
                    title: "Incident Report",
                    subtitle: "Report safety",
                    iconColor: const Color(0xffd38b67),
                    onTap: () {},
                  ),
                ),
              ],
            ),
            const SizedBox(
              height: 16.0,
            ),
            Row(
              children: [
                Expanded(
                  child: _buildSmallInfoCard(
                    iconBg: const Color(0xffe8edff),
                    icon: Icons.assignment_outlined,
                    title: "MIR",
                    subtitle: "Material Inspection",
                    iconColor: const Color(0xff7b89c8),
                    onTap: () {},
                  ),
                ),
                // const SizedBox(width: 10),
                // Expanded(
                //   child: _buildSmallInfoCard(
                //     iconBg: const Color(0xffffece3),
                //     icon: Icons.sticky_note_2,
                //     title: "Snags",
                //     subtitle: "4 high priority",
                //     iconColor: const Color(0xffd38b67),
                //     onTap: () {
                //
                //     },
                //   ),
                // ),
              ],
            ),
            const SizedBox(height: 14),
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

  Widget _buildProfileHeader() {
    return Row(
      children: [
        const SizedBox(width: 10),
        const Expanded(
          child: Text(
            "Explore",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xff3d5ea8),
            ),
          ),
        ),
      ],
    );
  }
}
