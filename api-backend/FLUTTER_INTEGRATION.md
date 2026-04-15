// Referência de integração para o app Flutter
// Adicionar isso em um novo arquivo: lib/services/api_service.dart

/* EXEMPLO DE CÓDIGO PARA O APP FLUTTER:

import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  static const String baseUrl = 'http://localhost:3000'; // Alterar para URL do servidor

  /// Enviar certificado para o servidor
  static Future<Map<String, dynamic>> sendCertificate({
    required String nome,
    required String cpf,
    required String empresa,
    required String treinamento,
    required String data,
    required String endereco,
    required String cargaHoraria,
    required String nomeInstrutor,
    required String cargoInstrutor,
    required String nomeCoordenador,
    required String cargoCoordenador,
    required Uint8List pdfBytes,
  }) async {
    try {
      final pdfBase64 = base64Encode(pdfBytes);

      final response = await http.post(
        Uri.parse('$baseUrl/api/certificates'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'nome': nome,
          'cpf': cpf,
          'empresa': empresa,
          'treinamento': treinamento,
          'data': data,
          'endereco': endereco,
          'cargaHoraria': cargaHoraria,
          'nomeInstrutor': nomeInstrutor,
          'cargoInstrutor': cargoInstrutor,
          'nomeCoordenador': nomeCoordenador,
          'cargoCoordenador': cargoCoordenador,
          'pdfBase64': pdfBase64,
        }),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () => throw Exception('Timeout ao enviar certificado'),
      );

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Erro ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Pesquisar certificados no servidor
  static Future<List<dynamic>> searchCertificates(
    String query, {
    int limit = 50,
  }) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/api/certificates/search?q=${Uri.encodeComponent(query)}&limit=$limit'
        ),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['results'] ?? [];
      } else {
        throw Exception('Erro ao pesquisar: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Listar certificados de uma empresa
  static Future<List<dynamic>> getCertificatesByCompany(
    String companyName, {
    int skip = 0,
    int limit = 100,
  }) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/api/certificates/company/${Uri.encodeComponent(companyName)}?skip=$skip&limit=$limit'
        ),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['resultados'] ?? [];
      } else {
        throw Exception('Erro ao listar certificados: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Obter certificado específico por ID
  static Future<Map<String, dynamic>> getCertificateById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/certificates/$id'),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 404) {
        throw Exception('Certificado não encontrado');
      } else {
        throw Exception('Erro ao obter certificado: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Listar todas as empresas
  static Future<List<Map<String, dynamic>>> listCompanies({
    String sort = 'name',
    String order = 'asc',
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/companies?sort=$sort&order=$order'),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['empresas'] ?? []);
      } else {
        throw Exception('Erro ao listar empresas: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Obter informações e certif da empresa
  static Future<Map<String, dynamic>> getCompanyInfo(
    String companyName, {
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/api/companies/${Uri.encodeComponent(companyName)}?skip=$skip&limit=$limit'
        ),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 404) {
        throw Exception('Empresa não encontrada');
      } else {
        throw Exception('Erro ao obter informações: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Obter estatísticas de uma empresa
  static Future<Map<String, dynamic>> getCompanyStats(String companyName) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/companies/${Uri.encodeComponent(companyName)}/stats'),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 404) {
        throw Exception('Empresa não encontrada');
      } else {
        throw Exception('Erro ao obter estatísticas: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }
}

*/
