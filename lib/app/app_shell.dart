import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/ui/calculator/calculator_screen.dart';
import 'package:c_metric/ui/dashboard/dashboard_screen.dart';
import 'package:c_metric/ui/profile/profile_screen.dart';
import 'package:c_metric/ui/recommendations/recommendations_screen.dart';
import 'package:flutter/material.dart';

class AppShell extends StatefulWidget {
  final Dependencies dependencies;

  const AppShell({
    super.key,
    required this.dependencies,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;
  int? _pendingCategoryId;
  int _dataVersion = 0;

  void _openRecommendations() {
    setState(() => _currentIndex = 2);
  }

  void _openCalculator({int? categoryId}) {
    setState(() {
      _pendingCategoryId = categoryId;
      _currentIndex = 1;
    });
  }

  void _clearPendingCategory() {
    if (_pendingCategoryId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pendingCategoryId != null) {
          setState(() => _pendingCategoryId = null);
        }
      });
    }
  }

  void _notifyEmissionsChanged() {
    setState(() => _dataVersion += 1);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        dependencies: widget.dependencies,
        dataVersion: _dataVersion,
        onOpenRecommendations: _openRecommendations,
        onOpenCalculator: _openCalculator,
      ),
      CalculatorScreen(
        dependencies: widget.dependencies,
        initialCategoryId: _pendingCategoryId,
        onInitialCategoryHandled: _clearPendingCategory,
        onEmissionsChanged: _notifyEmissionsChanged,
      ),
      RecommendationsScreen(
        dependencies: widget.dependencies,
        dataVersion: _dataVersion,
      ),
      ProfileScreen(
        dependencies: widget.dependencies,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppTheme.border),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() => _currentIndex = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'Dasbor',
            ),
            NavigationDestination(
              icon: Icon(Icons.calculate_outlined),
              selectedIcon: Icon(Icons.calculate_rounded),
              label: 'Kalkulator',
            ),
            NavigationDestination(
              icon: Icon(Icons.eco_outlined),
              selectedIcon: Icon(Icons.eco_rounded),
              label: 'Rencana',
            ),
            NavigationDestination(
              icon: Icon(Icons.business_outlined),
              selectedIcon: Icon(Icons.business_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
