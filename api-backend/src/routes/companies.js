const express = require('express');
const {
  listCompanies,
  getCompanyStats,
  listCertificatesByCompany,
  readCertificateFile,
  normalizeCompanyName
} = require('../utils/fileSystem');

const router = express.Router();

/**
 * GET /api/companies
 * Listar todas as empresas
 *
 * Query params:
 * - sort: 'name' ou 'certificates' (padrão: 'name')
 * - order: 'asc' ou 'desc' (padrão: 'asc')
 */
router.get('/', (req, res) => {
  try {
    const { sort = 'name', order = 'asc' } = req.query;

    const companies = listCompanies(req.baseDataDir);

    // Obter estatísticas para cada empresa
    const companiesWithStats = companies.map(company => {
      try {
        const files = listCertificatesByCompany(req.baseDataDir, company);
        return {
          name: company,
          certificados: files.length
        };
      } catch (error) {
        return {
          name: company,
          certificados: 0
        };
      }
    });

    // Ordenar
    let sorted = [...companiesWithStats];
    if (sort === 'certificates') {
      sorted.sort((a, b) => b.certificados - a.certificados);
    } else {
      sorted.sort((a, b) => a.name.localeCompare(b.name));
    }

    if (order === 'desc') {
      sorted.reverse();
    }

    res.json({
      total: sorted.length,
      empresas: sorted
    });
  } catch (error) {
    console.error('Erro ao listar empresas:', error);
    res.status(500).json({
      error: 'Erro ao listar empresas',
      details: error.message
    });
  }
});

/**
 * GET /api/companies/:companyName/stats
 * Obter estatísticas de uma empresa
 *
 * Params:
 * - companyName: nome da empresa (será normalizado)
 */
router.get('/:companyName/stats', (req, res) => {
  try {
    const { companyName } = req.params;

    const stats = getCompanyStats(req.baseDataDir, companyName);

    if (stats.totalCerificados === 0) {
      return res.status(404).json({
        error: 'Empresa não encontrada ou sem certificados'
      });
    }

    res.json({
      success: true,
      stats: stats
    });
  } catch (error) {
    console.error('Erro ao obter estatísticas:', error);
    res.status(500).json({
      error: 'Erro ao obter estatísticas',
      details: error.message
    });
  }
});

/**
 * GET /api/companies/:companyName
 * Obter informações detalhadas de uma empresa
 */
router.get('/:companyName', (req, res) => {
  try {
    const { companyName } = req.params;
    const { skip = 0, limit = 20 } = req.query;

    const files = listCertificatesByCompany(req.baseDataDir, companyName);
    const normalized = normalizeCompanyName(companyName);

    if (files.length === 0) {
      return res.status(404).json({
        error: 'Empresa não encontrada'
      });
    }

    // Ler certificados
    const certificates = files.map(file => {
      try {
        return readCertificateFile(file.filepath);
      } catch (error) {
        return null;
      }
    }).filter(Boolean);

    // Paginação
    const paginatedCerts = certificates
      .sort((a, b) => new Date(b.criadoEm) - new Date(a.criadoEm))
      .slice(parseInt(skip), parseInt(skip) + parseInt(limit));

    res.json({
      empresa: normalized,
      total: certificates.length,
      skip: parseInt(skip),
      limit: parseInt(limit),
      certificados: paginatedCerts,
      stats: {
        totalCertificados: certificates.length,
        trainingsUnicos: [...new Set(certificates.map(c => c.treinamento))].length,
        ultimoRegistro: certificates.length > 0 ? new Date(certificates[0].criadoEm) : null
      }
    });
  } catch (error) {
    console.error('Erro ao obter informações da empresa:', error);
    res.status(500).json({
      error: 'Erro ao obter informações da empresa',
      details: error.message
    });
  }
});

module.exports = router;
