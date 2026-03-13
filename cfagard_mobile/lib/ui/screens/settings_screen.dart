// File: cfagard_mobile/lib/ui/screens/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../main.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _onNavTap(BuildContext context, int index) {
    if (index == 0) {
      context.go('/');
      return;
    }
    if (index == 1) {
      context.go('/history');
      return;
    }
    context.go('/settings');
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();

    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'settings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(tr(context, 'language'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          RadioListTile<String>(
            value: 'fr',
            groupValue: settings.languageCode,
            title: const Text('Français'),
            onChanged: (v) {
              if (v != null) settings.setLanguage(v);
            },
          ),
          RadioListTile<String>(
            value: 'en',
            groupValue: settings.languageCode,
            title: const Text('English'),
            onChanged: (v) {
              if (v != null) settings.setLanguage(v);
            },
          ),
          const SizedBox(height: 16),
          Text(tr(context, 'appearance'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SwitchListTile(
            title: Text(tr(context, 'dark_mode')),
            value: settings.isDarkMode,
            onChanged: (v) => settings.setDarkMode(v),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        onTap: (value) => _onNavTap(context, value),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            label: tr(context, 'home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.history),
            label: tr(context, 'history'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: tr(context, 'settings'),
          ),
        ],
      ),
    );
  }
}
