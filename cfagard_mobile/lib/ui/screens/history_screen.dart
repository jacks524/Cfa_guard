// File: cfagard_mobile/lib/ui/screens/history_screen.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../main.dart';
import '../../models/entree_historique.dart';
import '../../services/local_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final LocalService _localService = LocalService();
  List<EntreeHistorique> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final rows = await _localService.getAll();
      if (!mounted) return;
      setState(() => _items = rows);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _formatDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final yyyy = d.year.toString();
    final hh = d.hour.toString().padLeft(2, '0');
    final min = d.minute.toString().padLeft(2, '0');
    return '$dd/$mm/$yyyy $hh:$min';
  }

  Color _verdictColor(String verdict) {
    switch (verdict) {
      case 'AUTHENTIQUE':
        return const Color(0xFF388E3C);
      case 'FALSIFIE':
        return const Color(0xFFD32F2F);
      default:
        return const Color(0xFFF57C00);
    }
  }

  Future<void> _confirmDelete(EntreeHistorique item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          content: Text(tr(context, 'delete_confirm')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(tr(context, 'cancel')),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(tr(context, 'delete')),
            ),
          ],
        );
      },
    );

    if (confirm == true && item.id != null) {
      await _localService.supprimer(item.id!);
      await _load();
    }
  }

  void _showDetails(EntreeHistorique item) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(item.verdict),
          content: SizedBox(
            width: 300,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${tr(context, 'confidence')}: ${(item.scoreConfiance * 100).toStringAsFixed(1)} %'),
                  const SizedBox(height: 8),
                  Text(_formatDate(item.dateSauvegarde)),
                  const SizedBox(height: 8),
                  Text('${tr(context, 'anomalies')}: ${item.anomalies.join(' | ')}'),
                  const SizedBox(height: 12),
                  if (File(item.miniaturePath).existsSync())
                    Image.file(File(item.miniaturePath), height: 140, fit: BoxFit.cover),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(tr(context, 'ok')),
            ),
          ],
        );
      },
    );
  }

  void _onNavTap(int index) {
    if (index == 0) {
      context.go('/');
      return;
    }
    if (index == 2) {
      context.go('/settings');
      return;
    }
    context.go('/history');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'history'))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.inbox_outlined, size: 72, color: Colors.grey),
                      const SizedBox(height: 12),
                      Text(tr(context, 'no_history')),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    itemCount: _items.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      final imageFile = File(item.miniaturePath);

                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: imageFile.existsSync()
                              ? Image.file(imageFile, width: 56, height: 56, fit: BoxFit.cover)
                              : Container(
                                  width: 56,
                                  height: 56,
                                  color: Colors.grey.shade300,
                                  child: const Icon(Icons.image_not_supported),
                                ),
                        ),
                        title: Text(
                          item.verdict,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _verdictColor(item.verdict),
                          ),
                        ),
                        subtitle: Text(
                          '${(item.scoreConfiance * 100).toStringAsFixed(1)}% • ${_formatDate(item.dateSauvegarde)}',
                        ),
                        onTap: () => _showDetails(item),
                        onLongPress: () => _confirmDelete(item),
                      );
                    },
                  ),
                ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        onTap: _onNavTap,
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
