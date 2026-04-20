import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:rapk/services/pdf_upload_service.dart';

class ServerFileItem {
  const ServerFileItem({
    required this.name,
    required this.size,
    required this.modified,
    required this.url,
    required this.publicUrl,
    required this.empresa,
    required this.colaborador,
  });

  final String name;
  final int size;
  final DateTime modified;
  final String url;
  final String publicUrl;
  final String empresa;
  final String colaborador;

  factory ServerFileItem.fromJson(Map<String, dynamic> json) {
    return ServerFileItem(
      name: json['name']?.toString() ?? '',
      size: (json['size'] as num?)?.toInt() ?? 0,
      modified: DateTime.fromMillisecondsSinceEpoch(
        (((json['modified'] as num?) ?? 0) * 1000).round(),
      ),
      url: json['url']?.toString() ?? '',
      publicUrl: json['publicUrl']?.toString() ?? '',
      empresa: json['empresa']?.toString() ?? '',
      colaborador: json['colaborador']?.toString() ?? '',
    );
  }
}

class ServerFilesResult {
  const ServerFilesResult({
    required this.success,
    required this.files,
    this.message,
  });

  final bool success;
  final List<ServerFileItem> files;
  final String? message;
}

abstract final class ServerFileService {
  static Future<String> _serverBaseUrl() {
    return PdfUploadService.resolveServerBaseUrl();
  }

  static Future<ServerFilesResult> listFiles({String query = ''}) async {
    try {
      final baseUrl = await _serverBaseUrl();
      final uri = Uri.parse('$baseUrl/files').replace(
        queryParameters: query.trim().isEmpty ? null : {'q': query.trim()},
      );
      final response = await http.get(uri).timeout(PdfUploadConfig.timeout);

      if (response.statusCode != 200) {
        return ServerFilesResult(
          success: false,
          files: const [],
          message: 'Erro ao listar arquivos: ${response.statusCode}',
        );
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final rawFiles = (payload['files'] as List<dynamic>? ?? const []);
      final files = rawFiles
          .whereType<Map<String, dynamic>>()
          .map(ServerFileItem.fromJson)
          .toList();

      return ServerFilesResult(success: true, files: files);
    } catch (e) {
      return ServerFilesResult(
        success: false,
        files: const [],
        message: 'Erro de conexao: $e',
      );
    }
  }

  static Future<Uint8List> downloadFile(String filePath) async {
    final baseUrl = await _serverBaseUrl();
    final encodedSegments = filePath
        .split('/')
        .where((segment) => segment.isNotEmpty)
        .map(Uri.encodeComponent)
        .join('/');
    final response = await http
        .get(Uri.parse('$baseUrl/files/$encodedSegments'))
        .timeout(PdfUploadConfig.timeout);

    if (response.statusCode != 200) {
      throw StateError('Erro ao baixar arquivo: ${response.statusCode}');
    }

    return response.bodyBytes;
  }
}
