// File: cfagard_mobile/lib/services/api_service.dart
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/analyse.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8000';

  String _normalizeDetails(dynamic details) {
    if (details == null) return '';
    if (details is String) return details;
    if (details is List) return details.map((e) => e.toString()).join(', ');
    if (details is Map) {
      return details.entries.map((e) => '${e.key}: ${e.value}').join(' | ');
    }
    return details.toString();
  }

  Future<ResultatAnalyse> analyserBillet(File imageFile) async {
    final uri = Uri.parse('$baseUrl/api/analyser/');

    try {
      final request = http.MultipartRequest('POST', uri)
        ..files.add(await http.MultipartFile.fromPath('image', imageFile.path));

      final streamedResponse = await request.send().timeout(const Duration(seconds: 30));
      final responseBody = await streamedResponse.stream.bytesToString();

      Map<String, dynamic> jsonResponse = {};
      if (responseBody.isNotEmpty) {
        final decoded = jsonDecode(responseBody);
        if (decoded is Map<String, dynamic>) {
          jsonResponse = decoded;
        }
      }

      if (streamedResponse.statusCode >= 200 && streamedResponse.statusCode < 300) {
        return ResultatAnalyse.fromJson(jsonResponse);
      }

      final error = jsonResponse['error']?.toString() ?? 'Erreur API';
      final detailsText = _normalizeDetails(jsonResponse['details']);
      throw ApiException(detailsText.isEmpty ? error : '$error ($detailsText)');
    } on SocketException {
      throw ApiException('Impossible de joindre le serveur local');
    } on HttpException {
      throw ApiException('Erreur HTTP pendant l\'analyse');
    } on FormatException {
      throw ApiException('Réponse serveur invalide');
    } on ApiException {
      rethrow;
    } on Exception catch (e) {
      throw ApiException('Erreur inattendue: $e');
    }
  }
}
