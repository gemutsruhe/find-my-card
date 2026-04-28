import 'package:flutter/material.dart';

import '../alerts/alerts_page.dart';
import '../cards/cards_page.dart';
import '../report/report_lost_card_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  int _reportRefreshKey = 0;
  int _alertsRefreshKey = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          const CardsPage(),
          ReportLostCardPage(key: ValueKey('report-$_reportRefreshKey')),
          AlertsPage(key: ValueKey('alerts-$_alertsRefreshKey')),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
            if (index == 1) {
              _reportRefreshKey += 1;
            }
            if (index == 2) {
              _alertsRefreshKey += 1;
            }
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF315C54),
        unselectedItemColor: const Color(0xFF8B96A3),
        selectedFontSize: 12,
        unselectedFontSize: 12,
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.credit_card_outlined),
            activeIcon: Icon(Icons.credit_card),
            label: '내 카드',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.credit_card_off_outlined),
            activeIcon: Icon(Icons.credit_card_off),
            label: '습득 신고',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_none),
            activeIcon: Icon(Icons.notifications),
            label: '알림',
          ),
        ],
      ),
    );
  }
}
