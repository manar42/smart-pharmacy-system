import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'home_view.dart';
import 'sales_view.dart';
import 'inventory_view.dart';
import 'debts_view.dart';
import 'settings_view.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeView(),
    const SalesView(),
    const InventoryView(),
    const DebtsView(),
    const SettingsView(), // Settings back in bottom bar
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          labelTextStyle: MaterialStateProperty.all(
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          // backgroundColor: Colors.white, // REMOVED: Let theme handle it
          indicatorColor: AppTheme.primaryColor.withOpacity(0.2),
          elevation: 3,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard, color: AppTheme.primaryColor),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.point_of_sale_outlined),
              selectedIcon: Icon(Icons.point_of_sale, color: AppTheme.primaryColor),
              label: 'المبيعات',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2, color: AppTheme.primaryColor),
              label: 'المخزون',
            ),
            NavigationDestination(
              icon: Icon(Icons.request_quote_outlined), // Icon for Debts
              selectedIcon: Icon(Icons.request_quote, color: AppTheme.primaryColor),
              label: 'الديون',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings, color: AppTheme.primaryColor),
              label: 'إعدادات',
            ),
          ],
        ),
      ),
    );
  }
}
