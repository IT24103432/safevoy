import 'package:flutter/material.dart';
import '../widgets/bottom_nav.dart';
import 'translation_screen.dart';
import 'map_screen.dart';
import 'vendor_profile_screen.dart';
import 'alerts_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  void _onNavTap(int index) {
    setState(() => _currentIndex = index);
  }

  void _navigateToVendor() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const VendorProfileScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      TranslationScreen(onNavTap: _onNavTap),
      MapScreen(onNavTap: _onNavTap, onVendorTap: _navigateToVendor),
      const _PlaceholderScreen(label: 'Learning'),
      const ProfileScreen(),
      const AlertsScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0D110D),
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: SafeVoyBottomNav(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
      ),
    );
  }
}

class _PlaceholderScreen extends StatelessWidget {
  final String label;
  const _PlaceholderScreen({required this.label});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D110D),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.construction,
                color: Color(0xFFFBBF24), size: 48),
            const SizedBox(height: 16),
            Text(
              '$label — Coming Soon',
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}