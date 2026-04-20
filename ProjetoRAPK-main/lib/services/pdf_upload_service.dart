import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PdfUploadResult {
  const PdfUploadResult({
    required this.success,
    required this.message,
    this.statusCode,
    this.serverUrl,
    this.payload,
  });

  final bool success;
  final String message;
  final int? statusCode;
  final String? serverUrl;
  final Map<String, dynamic>? payload;
}

abstract final class PdfUploadConfig {
  // Exemplo:
  // flutter run --dart-define=PDF_SERVER_URL=https://xxxx.ngrok-free.app
  // flutter run --dart-define=PDF_SERVER_URL=http://192.168.0.10:3000
  static const String defaultServerHostOverride = String.fromEnvironment(
    'PDF_SERVER_URL',
    defaultValue: '',
  );

  static String serverHostOverride = defaultServerHostOverride;
  static const String preferencesKey = 'pdf_server_url';
  static const int port = 3000;
  static const String route = '/upload';
  static const String fieldName = 'file';
  static const Duration timeout = Duration(seconds: 45);
}

class PdfUploadService {
  static String _empresa = 'SEM_EMPRESA';
  static String _colaborador = 'SEM_COLABORADOR';

  static void configure({
    required String empresa,
    required String colaborador,
  }) {
    _empresa = empresa.trim().isEmpty ? 'SEM_EMPRESA' : empresa.trim();
    _colaborador = colaborador.trim().isEmpty
        ? 'SEM_COLABORADOR'
        : colaborador.trim();
  }

  static Future<void> loadSavedServerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(PdfUploadConfig.preferencesKey)?.trim() ?? '';
    if (saved.isNotEmpty) {
      PdfUploadConfig.serverHostOverride = saved;
    }
  }

  static Future<void> saveServerUrl(String value) async {
    final prefs = await SharedPreferences.getInstance();
    final normalized = value.trim();
    if (normalized.isEmpty) {
      await prefs.remove(PdfUploadConfig.preferencesKey);
      PdfUploadConfig.serverHostOverride =
          PdfUploadConfig.defaultServerHostOverride;
      return;
    }

    await prefs.setString(PdfUploadConfig.preferencesKey, normalized);
    PdfUploadConfig.serverHostOverride = normalized;
  }

  static String currentServerUrl() {
    return PdfUploadConfig.serverHostOverride.trim();
  }

  static Future<String> _resolveFullUrl() async {
    var host = PdfUploadConfig.serverHostOverride.trim();

    if (host.isEmpty) {
      host = await _fallbackHost();
    }

    if (host.startsWith('http://') || host.startsWith('https://')) {
      if (host.endsWith('/')) {
        host = host.substring(0, host.length - 1);
      }

      if (host.endsWith(PdfUploadConfig.route)) {
        return host;
      }

      return '$host${PdfUploadConfig.route}';
    }

    return 'http://$host:${PdfUploadConfig.port}${PdfUploadConfig.route}';
  }

  static Future<String> resolveServerBaseUrl() async {
    final uploadUrl = await _resolveFullUrl();
    final uri = Uri.parse(uploadUrl);
    return uri
        .replace(path: '', query: null, fragment: null)
        .toString()
        .replaceAll(RegExp(r'/$'), '');
  }

  static Future<String> _fallbackHost() async {
    if (!Platform.isAndroid) {
      return '127.0.0.1';
    }

    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLinkLocal: false,
      );

      final hasEmulatorAddress = interfaces.any(
        (network) => network.addresses.any(
          (address) => address.address.startsWith('10.0.2.'),
        ),
      );

      if (hasEmulatorAddress) {
        return '10.0.2.2';
      }
    } catch (e) {
      debugPrint('[PdfUpload] Erro ao inspecionar interfaces: $e');
    }

    throw StateError(
      'Servidor nao configurado. Em aparelho fisico, use '
      '--dart-define=PDF_SERVER_URL=http://IP_DO_PC:3000 '
      'ou inicie pelo start_rapk.bat.',
    );
  }

  static Future<PdfUploadResult> uploadPdf(
    String filePath, {
    String? empresa,
    String? colaborador,
  }) async {
    final file = File(filePath);

    if (!await file.exists()) {
      return const PdfUploadResult(
        success: false,
        message: 'Arquivo PDF nao encontrado.',
      );
    }

    late final String url;
    try {
      url = await _resolveFullUrl();
    } catch (e) {
      return PdfUploadResult(success: false, message: e.toString());
    }

    final companyName = (empresa ?? _empresa).trim();
    final employeeName = (colaborador ?? _colaborador).trim();

    debugPrint('[PdfUpload] Enviando para: $url');

    try {
      final request = http.MultipartRequest('POST', Uri.parse(url))
        ..fields['empresa'] = companyName
        ..fields['colaborador'] = employeeName
        ..files.add(
          await http.MultipartFile.fromPath(
            PdfUploadConfig.fieldName,
            file.path,
          ),
        );

      final streamedResponse = await request.send().timeout(
        PdfUploadConfig.timeout,
      );
      final responseBody = await streamedResponse.stream.bytesToString();
      Map<String, dynamic> payload;

      try {
        payload = jsonDecode(responseBody) as Map<String, dynamic>;
      } catch (_) {
        payload = {'raw': responseBody};
      }

      if (streamedResponse.statusCode >= 200 &&
          streamedResponse.statusCode < 300) {
        debugPrint('[PdfUpload] Sucesso: ${streamedResponse.statusCode}');
        return PdfUploadResult(
          success: true,
          message: payload['message']?.toString() ?? 'Upload com sucesso.',
          statusCode: streamedResponse.statusCode,
          serverUrl: url,
          payload: payload,
        );
      }

      debugPrint(
        '[PdfUpload] Erro: ${streamedResponse.statusCode} | $responseBody',
      );
      return PdfUploadResult(
        success: false,
        message:
            payload['message']?.toString() ??
            'Erro no servidor: ${streamedResponse.statusCode}',
        statusCode: streamedResponse.statusCode,
        serverUrl: url,
        payload: payload,
      );
    } on TimeoutException {
      return PdfUploadResult(
        success: false,
        message: 'Tempo limite esgotado. Verifique a internet.',
        serverUrl: url,
      );
    } catch (e) {
      return PdfUploadResult(
        success: false,
        message: 'Falha de conexao: $e',
        serverUrl: url,
      );
    }
  }
}

Future<PdfUploadResult> uploadPdf(String filePath) {
  return PdfUploadService.uploadPdf(filePath);
}
