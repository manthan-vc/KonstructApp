// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'dashboard_tab.dart';
import 'explore_tab.dart';
import 'profile_tab.dart';

class NewUiScreen extends StatefulWidget {
  const NewUiScreen({super.key});

  @override
  State<NewUiScreen> createState() => _NewUiScreenState();
}

class _NewUiScreenState extends State<NewUiScreen> {
  int currentIndex = 0;

  final List<Widget> pages = [
    const DashboardTab(),
    const ExploreTab(),
    const ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xfff5f3f8);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: IndexedStack(
          index: currentIndex,
          children: pages,
        ),
      ),
      floatingActionButton: Container(
        height: 56,
        width: 56,
        decoration: const BoxDecoration(
          color: Color(0xff0c4db3),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    final items = [
      {'icon': Icons.grid_view_rounded, 'label': 'Dashboard'},
      // {'icon': Icons.handshake_outlined, 'label': 'HOTO'},
      // {'icon': Icons.assignment_outlined, 'label': 'Checklist'},
      // {'icon': Icons.change_history_outlined, 'label': 'Snags'},
      {'icon': Icons.explore, 'label': 'Explore'},
      {'icon': Icons.person, 'label': 'Profile'},
    ];

    return Container(
      height: 74,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final isSelected = currentIndex == index;
          return InkWell(
            onTap: () {
              setState(() {
                currentIndex = index;
              });
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  items[index]['icon'] as IconData,
                  size: 22,
                  color: isSelected
                      ? const Color(0xff2456b3)
                      : const Color(0xff8e93a3),
                ),
                const SizedBox(height: 4),
                Text(
                  items[index]['label'] as String,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? const Color(0xff2456b3)
                        : const Color(0xff8e93a3),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
