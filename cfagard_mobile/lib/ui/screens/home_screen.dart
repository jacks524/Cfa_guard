// File: cfagard_mobile/lib/ui/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../main.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _onNavTap(BuildContext context, int index) {
    if (index == 1) {
      context.go('/history');
      return;
    }
    if (index == 2) {
      context.go('/settings');
      return;
    }
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'app_title')),
        actions: [
          IconButton(
            onPressed: () => context.push('/guide'),
            icon: const Icon(Icons.help_outline),
            tooltip: tr(context, 'guide'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: const Color(0xFFD26F0F),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(Icons.shield, size: 72, color: Colors.white),
              ),
              const SizedBox(height: 20),
              Text(
                tr(context, 'home_title'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => context.push('/scanner'),
                  icon: const Icon(Icons.document_scanner_outlined),
                  label: Text(tr(context, 'analyze_note')),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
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
