import 'package:flutter/material.dart';

class SafeVoyBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const SafeVoyBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const List<Map<String, dynamic>> _items = [
    {'icon': Icons.translate, 'label': 'Translate'},
    {'icon': Icons.map_outlined, 'label': 'Map'},
    {'icon': Icons.school_outlined, 'label': 'Learning'},
    {'icon': Icons.person_outline, 'label': 'Profile'},
    {'icon': Icons.warning_amber_outlined, 'label': 'Alerts'},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFF0A0E0A),
        border: Border(
          top: BorderSide(color: Color(0xFF252A25), width: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: _items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final isActive = index == currentIndex;

          return GestureDetector(
            onTap: () => onTap(index),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  isActive
                      ? Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFBBF24),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            item['icon'] as IconData,
                            color: Colors.black,
                            size: 22,
                          ),
                        )
                      : Icon(
                          item['icon'] as IconData,
                          color: const Color(0xFF6A7A70),
                          size: 22,
                        ),
                  const SizedBox(height: 4),
                  Text(
                    item['label'] as String,
                    style: TextStyle(
                      color: isActive
                          ? const Color(0xFFFBBF24)
                          : const Color(0xFF6A7A70),
                      fontSize: 10,
                      fontWeight: isActive
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}