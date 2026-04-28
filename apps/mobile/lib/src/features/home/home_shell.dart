import 'package:flutter/material.dart';

import '../alerts/alerts_page.dart';
import '../report/report_lost_card_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Card Finder'),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: const [
          ReportLostCardPage(),
          AlertsPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.credit_card_off_outlined),
            selectedIcon: Icon(Icons.credit_card_off),
            label: '분실 신고',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_none),
            selectedIcon: Icon(Icons.notifications),
            label: '알림',
          ),
        ],
      ),
    );
  }
}
