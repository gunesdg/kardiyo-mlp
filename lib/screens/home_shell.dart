import 'package:flutter/material.dart';

import '../app_state.dart';
import '../l10n.dart';
import '../theme.dart';
import 'diagnosis_screen.dart';
import 'model_lab_screen.dart';
import 'network_screen.dart';
import 'settings_screen.dart';

/// Alt menülü ana iskelet: Teşhis, Sinir Ağı, Model Lab, Ayarlar.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final l = L.of(context);
    final p = Palette.of(context);
    return ValueListenableBuilder<int>(
      valueListenable: scope.tab,
      builder: (context, tab, _) => Scaffold(
        backgroundColor: p.bg,
        body: IndexedStack(
          index: tab,
          children: const [
            DiagnosisScreen(),
            NetworkScreen(),
            ModelLabScreen(),
            SettingsScreen(),
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(border: Border(top: BorderSide(color: p.border))),
          child: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (i) => scope.tab.value = i,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.monitor_heart_outlined),
                selectedIcon: const Icon(Icons.monitor_heart),
                label: l.t('Teşhis', 'Diagnosis'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.hub_outlined),
                selectedIcon: const Icon(Icons.hub),
                label: l.t('Sinir Ağı', 'Network'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.bar_chart_outlined),
                selectedIcon: const Icon(Icons.bar_chart),
                label: 'Model Lab',
              ),
              NavigationDestination(
                icon: const Icon(Icons.tune_outlined),
                selectedIcon: const Icon(Icons.tune),
                label: l.t('Ayarlar', 'Settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
