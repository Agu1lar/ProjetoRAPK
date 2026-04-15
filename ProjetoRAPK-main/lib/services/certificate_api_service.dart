import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:rapk/config/api_config.dart';

class CertificateApiService {
  static Map<String, String> get _headers {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    final apiKey = ApiConfig.apiKey.trim();
    final authType = ApiConfig.authType.trim().toLowerCase();

    if (apiKey.isNotEmpty && authType == 'bearer') {
      headers['Authorization'] = 'Bearer $apiKey';
    } else if (apiKey.isNotEmpty && authType == 'apikey') {
      headers['x-api-key'] = apiKey;
    }

    return headers;
  }

  static String get _baseUrl {
    final baseUrl = ApiConfig.baseUrl.trim();
    if (baseUrl.isEmpty) {
      throw StateError(
        'API_BASE_URL nao configurada. Use --dart-define=API_BASE_URL=https://seu-endpoint',
      );
    }
    return baseUrl;
  }

  static Duration get _timeout => Duration(seconds: ApiConfig.requestTimeout);

  static String _normalizeCompanyName(String name) {
    return name
        .trim()
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]'), '_')
        .replaceAll(RegExp(r'_+'), '_');
  }

  static Future<Map<String, dynamic>> uploadCertificate({
    required String id,
    required String nome,
    required String cpf,
    required String empresa,
    required String treinamento,
    required String cargaHoraria,
    required String instrutor,
    required String data,
    required String endereco,
    required String? pdfBase64,
  }) async {
    try {
      final normalizedEmpresa = _normalizeCompanyName(empresa);

      final body = {
        'id': id,
        'nome': nome.toUpperCase(),
        'cpf': cpf,
        'empresa': normalizedEmpresa,
        'treinamento': treinamento,
        'cargaHoraria': cargaHoraria,
        'instrutor': instrutor,
        'data': data,
        'endereco': endereco,
        'criadoEm': DateTime.now().toIso8601String(),
        if (pdfBase64 != null) 'pdf': pdfBase64,
      };

      final response = await http
          .post(
            Uri.parse('$_baseUrl${ApiConfig.endpointCreateCert}'),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(_timeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': 'Certificado enviado com sucesso',
          'data': jsonDecode(response.body),
        };
      }

      return {
        'success': false,
        'message': 'Erro ao enviar certificado: ${response.statusCode}',
        'error': response.body,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erro de conexao: $e',
        'error': e.toString(),
      };
    }
  }

  static Future<Map<String, dynamic>> searchCertificates(String query) async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl${ApiConfig.endpointSearch}?q=$query'),
            headers: _headers,
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': jsonDecode(response.body),
        };
      }

      return {
        'success': false,
        'message': 'Erro ao pesquisar: ${response.statusCode}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erro de conexao: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> getCertificatesByCompany(
    String companyName,
  ) async {
    try {
      final normalizedName = _normalizeCompanyName(companyName);

      final response = await http
          .get(
            Uri.parse('$_baseUrl${ApiConfig.endpointByCompany}/$normalizedName'),
            headers: _headers,
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': jsonDecode(response.body),
        };
      }

      return {
        'success': false,
        'message': 'Erro ao buscar certificados: ${response.statusCode}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erro de conexao: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> getCertificateById(String id) async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl${ApiConfig.endpointGetCert}/$id'),
            headers: _headers,
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': jsonDecode(response.body),
        };
      }

      return {
        'success': false,
        'message': 'Erro ao buscar certificado: ${response.statusCode}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erro de conexao: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> listCompanies() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl${ApiConfig.endpointCompanies}'),
            headers: _headers,
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': jsonDecode(response.body),
        };
      }

      return {
        'success': false,
        'message': 'Erro ao listar empresas: ${response.statusCode}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erro de conexao: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> getCompanyStats(String companyName) async {
    try {
      final normalizedName = _normalizeCompanyName(companyName);

      final response = await http
          .get(
            Uri.parse('$_baseUrl${ApiConfig.endpointCompanies}/$normalizedName/stats'),
            headers: _headers,
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': jsonDecode(response.body),
        };
      }

      return {
        'success': false,
        'message': 'Erro ao buscar estatisticas: ${response.statusCode}',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erro de conexao: $e',
      };
    }
  }

  static Future<bool> testConnection() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl${ApiConfig.endpointHealth}'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
