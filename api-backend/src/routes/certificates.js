const express = require('express');
const { v4: uuidv4 } = require('uuid');
const {
  saveCertificateFile,
  savePdfFile,
  listCertificatesByCompany,
  readCertificateFile,
  searchCertificates,
  normalizeCompanyName
} = require('../utils/fileSystem');

const router = express.Router();

/**
 * POST /api/certificates
 * Criar novo certificado
 *
 * Body esperado:
 * {
 *   "nome": "João Silva",
 *   "cpf": "123.456.789-00",
 *   "empresa": "Empresa XYZ",
 *   "treinamento": "Operação de PEMT",
 *   "data": "13/04/2026",
 *   "endereco": "Rua X, 100",
 *   "cargaHoraria": "08 HORAS",
 *   "nomeInstrutor": "Instrutor",
 *   "cargoInstrutor": "Instrutor de Treinamento",
 *   "nomeCoordenador": "Flaviano Queiroz",
 *   "cargoCoordenador": "Coordenador de Manutenção",
 *   "pdfBase64": "JVBERi0xLjQK..." // PDF em base64
 * }
 */
router.post('/', (req, res) => {
  try {
    const {
      nome,
      cpf,
      empresa,
      treinamento,
      data,
      endereco,
      cargaHoraria,
      nomeInstrutor,
      cargoInstrutor,
      nomeCoordenador,
      cargoCoordenador,
      pdfBase64
    } = req.body;

    // Validações
    if (!nome || !cpf || !empresa || !treinamento) {
      return res.status(400).json({
        error: 'Campos obrigatórios faltando: nome, cpf, empresa, treinamento'
      });
    }

    // Criar ID único
    const id = uuidv4();
    const timestamp = new Date().toISOString();

    // Preparar dados do certificado
    const certificateData = {
      id,
      nome: nome.trim(),
      cpf: cpf.trim(),
      empresa: empresa.trim(),
      treinamento: treinamento.trim(),
      data: data?.trim() || '',
      endereco: endereco?.trim() || '',
      cargaHoraria: cargaHoraria?.trim() || '08 HORAS',
      nomeInstrutor: nomeInstrutor?.trim() || 'Instrutor',
      cargoInstrutor: cargoInstrutor?.trim() || 'Instrutor de Treinamento',
      nomeCoordenador: nomeCoordenador?.trim() || 'Flaviano Queiroz',
      cargoCoordenador: cargoCoordenador?.trim() || 'Coordenador de Manutenção',
      criadoEm: timestamp,
      atualizado: timestamp
    };

    // Salvar dados JSON
    const jsonResult = saveCertificateFile(req.baseDataDir, empresa, certificateData);

    // Salvar PDF se fornecido
    let pdfResult = null;
    if (pdfBase64) {
      pdfResult = savePdfFile(req.baseDataDir, empresa, pdfBase64, id);
    }

    res.status(201).json({
      success: true,
      message: 'Certificado criado com sucesso',
      certificateId: id,
      company: jsonResult.company,
      files: {
        data: jsonResult.fullPath,
        pdf: pdfResult?.fullPath || null
      },
      data: certificateData,
      timestamp: timestamp
    });
  } catch (error) {
    console.error('Erro ao criar certificado:', error);
    res.status(500).json({
      error: 'Erro ao criar certificado',
      details: error.message
    });
  }
});

/**
 * GET /api/certificates/search
 * Pesquisar certificados
 *
 * Query params:
 * - q: termo de busca (nome, cpf, treinamento, empresa)
 * - limit: número máximo de resultados (padrão: 50)
 */
router.get('/search', (req, res) => {
  try {
    const { q, limit = 50 } = req.query;

    if (!q || q.trim().length < 2) {
      return res.status(400).json({
        error: 'Parâmetro "q" obrigatório (mínimo 2 caracteres)'
      });
    }

    const results = searchCertificates(req.baseDataDir, q);
    const limitedResults = results.slice(0, Math.min(parseInt(limit), 1000));

    res.json({
      query: q,
      total: results.length,
      limit: limitedResults.length,
      results: limitedResults
    });
  } catch (error) {
    console.error('Erro ao pesquisar certificados:', error);
    res.status(500).json({
      error: 'Erro ao pesquisar certificados',
      details: error.message
    });
  }
});

/**
 * GET /api/certificates/company/:companyName
 * Listar certificados de uma empresa
 *
 * Params:
 * - companyName: nome da empresa (será normalizado)
 */
router.get('/company/:companyName', (req, res) => {
  try {
    const { companyName } = req.params;
    const { skip = 0, limit = 100 } = req.query;

    const files = listCertificatesByCompany(req.baseDataDir, companyName);
    const normalized = normalizeCompanyName(companyName);

    // Ler todos os certificados
    const certificates = files.map(file => {
      try {
        return readCertificateFile(file.filepath);
      } catch (error) {
        return null;
      }
    }).filter(Boolean);

    // Aplicar paginação
    const paginatedCerts = certificates.slice(
      parseInt(skip),
      parseInt(skip) + parseInt(limit)
    );

    res.json({
      empresa: normalized,
      total: certificates.length,
      skip: parseInt(skip),
      limit: parseInt(limit),
      resultados: paginatedCerts
    });
  } catch (error) {
    console.error('Erro ao listar certificados:', error);
    res.status(500).json({
      error: 'Erro ao listar certificados',
      details: error.message
    });
  }
});

/**
 * GET /api/certificates/:id
 * Obter certificado específico
 */
router.get('/:id', (req, res) => {
  try {
    const { id } = req.params;
    const fs = require('fs');
    const path = require('path');

    // Procurar o certificado em todas as empresas
    const companies = require('../utils/fileSystem').listCompanies(req.baseDataDir);

    for (const company of companies) {
      const files = listCertificatesByCompany(req.baseDataDir, company);

      for (const file of files) {
        const cert = readCertificateFile(file.filepath);
        if (cert.id === id) {
          // Encontrado!
          return res.json({
            success: true,
            empresa: normalizeCompanyName(company),
            dados: cert,
            arquivo: file.filename
          });
        }
      }
    }

    res.status(404).json({
      error: 'Certificado não encontrado'
    });
  } catch (error) {
    console.error('Erro ao obter certificado:', error);
    res.status(500).json({
      error: 'Erro ao obter certificado',
      details: error.message
    });
  }
});

module.exports = router;
