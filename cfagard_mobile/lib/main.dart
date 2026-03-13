// File: cfagard_mobile/lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'navigation/app_router.dart';

const Map<String, Map<String, String>> kTranslations = {
  'fr': {
    'app_title': 'CFA-GARD',
    'home_title': 'Détection de faux billets CFA',
    'analyze_note': 'Analyser un billet',
    'history': 'Historique',
    'settings': 'Paramètres',
    'home': 'Accueil',
    'camera': 'Caméra',
    'gallery': 'Galerie',
    'analyze': 'Analyser',
    'new_analysis': 'Nouvelle analyse',
    'view_history': 'Voir l\'historique',
    'guide': 'Guide',
    'language': 'Langue',
    'appearance': 'Apparence',
    'dark_mode': 'Mode sombre',
    'no_history': 'Aucune analyse pour le moment',
    'delete_confirm': 'Supprimer cette analyse ? Cette action est irréversible.',
    'cancel': 'Annuler',
    'delete': 'Supprimer',
    'processing': 'Analyse en cours...',
    'invalid_image': 'Image invalide',
    'result': 'Résultat',
    'confidence': 'Confiance',
    'anomalies': 'Anomalies détectées',
    'processing_time': 'Temps de traitement',
    'no_image_selected': 'Aucune image sélectionnée',
    'thumbnail_unavailable': 'Miniature indisponible',
    'permission_denied': 'Permission refusée',
    'selection_error': 'Erreur de sélection',
    'save_history_failed': 'Impossible de sauvegarder l\'historique',
    'retry': 'Réessayer',
    'server_unreachable': 'Backend injoignable',
    'ok': 'OK',
  },
  'en': {
    'app_title': 'CFA-GARD',
    'home_title': 'CFA counterfeit detection',
    'analyze_note': 'Analyze a banknote',
    'history': 'History',
    'settings': 'Settings',
    'home': 'Home',
    'camera': 'Camera',
    'gallery': 'Gallery',
    'analyze': 'Analyze',
    'new_analysis': 'New analysis',
    'view_history': 'View history',
    'guide': 'Guide',
    'language': 'Language',
    'appearance': 'Appearance',
    'dark_mode': 'Dark mode',
    'no_history': 'No analyses yet',
    'delete_confirm': 'Delete this analysis? This action is irreversible.',
    'cancel': 'Cancel',
    'delete': 'Delete',
    'processing': 'Processing...',
    'invalid_image': 'Invalid image',
    'result': 'Result',
    'confidence': 'Confidence',
    'anomalies': 'Detected anomalies',
    'processing_time': 'Processing time',
    'no_image_selected': 'No image selected',
    'thumbnail_unavailable': 'Thumbnail unavailable',
    'permission_denied': 'Permission denied',
    'selection_error': 'Selection error',
    'save_history_failed': 'Unable to save history',
    'retry': 'Retry',
    'server_unreachable': 'Backend unreachable',
    'ok': 'OK',
  }
};

String tr(BuildContext context, String key) {
  final state = context.read<AppSettings>();
  return kTranslations[state.languageCode]?[key] ?? kTranslations['fr']![key] ?? key;
}

class AppSettings extends ChangeNotifier {
  static const _langKey = 'app_language';
  static const _darkKey = 'dark_mode';

  String _languageCode = 'fr';
  bool _isDarkMode = false;

  String get languageCode => _languageCode;
  bool get isDarkMode => _isDarkMode;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _languageCode = prefs.getString(_langKey) ?? 'fr';
    _isDarkMode = prefs.getBool(_darkKey) ?? false;
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    _languageCode = code;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langKey, code);
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkKey, value);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appSettings = AppSettings();
  await appSettings.load();

  runApp(
    ChangeNotifierProvider.value(
      value: appSettings,
      child: const CfagardApp(),
    ),
  );
}

class CfagardApp extends StatelessWidget {
  const CfagardApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();

    return MaterialApp.router(
      title: 'CFA-GARD',
      debugShowCheckedModeBanner: false,
      themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD26F0F)),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD26F0F),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      routerConfig: appRouter,
    );
  }
}
