const fs = require('fs');
const path = require('path');

/**
 * Normalizar nome da empresa (UPPERCASE, sem caracteres especiais)
 */
function normalizeCompanyName(name) {
  return name
    .trim()
    .toUpperCase()
    .replace(/[^A-Z0-9]/g, '_')
    .replace(/_+/g, '_'); // Remove múltiplos underscores
}

/**
 * Garantir que o diretório de dados existe
 */
function ensureDataDir(baseDir) {
  if (!fs.existsSync(baseDir)) {
    fs.mkdirSync(baseDir, { recursive: true });
  }
}

/**
 * Garantir que o diretório de empresa existe
 */
function ensureCompanyDir(baseDir, companyName) {
  const normalized = normalizeCompanyName(companyName);
  const companyDir = path.join(baseDir, normalized);

  if (!fs.existsSync(companyDir)) {
    fs.mkdirSync(companyDir, { recursive: true });
  }

  return companyDir;
}

/**
 * Salvar certificado em arquivo JSON
 */
function saveCertificateFile(baseDir, companyName, certificateData) {
  const companyDir = ensureCompanyDir(baseDir, companyName);
  const normalizedCompany = normalizeCompanyName(companyName);

  // Nome do arquivo com timestamp e ID
  const timestamp = new Date().toISOString().split('T')[0]; // YYYY-MM-DD
  const filename = `${certificateData.id}_${timestamp}.json`;
  const filepath = path.join(companyDir, filename);

  // Salvar arquivo JSON
  fs.writeFileSync(filepath, JSON.stringify(certificateData, null, 2), 'utf8');

  return {
    company: normalizedCompany,
    filename: filename,
    filepath: filepath,
    fullPath: path.relative(baseDir, filepath)
  };
}

/**
 * Salvar PDF em arquivo binário
 */
function savePdfFile(baseDir, companyName, pdfBytes, certificateId) {
  const companyDir = ensureCompanyDir(baseDir, companyName);
  const normalizedCompany = normalizeCompanyName(companyName);

  // Nome do arquivo
  const timestamp = new Date().toISOString().split('T')[0];
  const filename = `${certificateId}_${timestamp}.pdf`;
  const filepath = path.join(companyDir, filename);

  // Converter base64 para buffer se necessário
  const buffer = Buffer.isBuffer(pdfBytes) ? pdfBytes : Buffer.from(pdfBytes, 'base64');

  // Salvar arquivo binário
  fs.writeFileSync(filepath, buffer);

  return {
    company: normalizedCompany,
    filename: filename,
    filepath: filepath,
    fullPath: path.relative(baseDir, filepath),
    size: buffer.length
  };
}

/**
 * Listar todas as empresas
 */
function listCompanies(baseDir) {
  ensureDataDir(baseDir);

  const dirs = fs.readdirSync(baseDir, { withFileTypes: true })
    .filter(dirent => dirent.isDirectory())
    .map(dirent => dirent.name);

  return dirs;
}

/**
 * Listar certificados de uma empresa
 */
function listCertificatesByCompany(baseDir, companyName) {
  const normalized = normalizeCompanyName(companyName);
  const companyDir = path.join(baseDir, normalized);

  if (!fs.existsSync(companyDir)) {
    return [];
  }

  const files = fs.readdirSync(companyDir)
    .filter(file => file.endsWith('.json'))
    .map(file => ({
      filename: file,
      filepath: path.join(companyDir, file)
    }));

  return files;
}

/**
 * Ler certificado de arquivo JSON
 */
function readCertificateFile(filepath) {
  const content = fs.readFileSync(filepath, 'utf8');
  return JSON.parse(content);
}

/**
 * Pesquisar certificados por critério
 */
function searchCertificates(baseDir, query) {
  const companies = listCompanies(baseDir);
  const results = [];

  companies.forEach(company => {
    const files = listCertificatesByCompany(baseDir, company);

    files.forEach(file => {
      const cert = readCertificateFile(file.filepath);

      // Normalizar query para comparação
      const queryUpper = query.toUpperCase();

      // Pesquisar em múltiplos campos
      if (
        cert.nome.toUpperCase().includes(queryUpper) ||
        cert.cpf.includes(query) ||
        cert.treinamento.toUpperCase().includes(queryUpper) ||
        company.toUpperCase().includes(queryUpper)
      ) {
        results.push({
          id: cert.id,
          nome: cert.nome,
          cpf: cert.cpf,
          empresa: company,
          treinamento: cert.treinamento,
          data: cert.data,
          criadoEm: cert.criadoEm,
          arquivo: file.filename
        });
      }
    });
  });

  return results;
}

/**
 * Obter estatísticas de empresa
 */
function getCompanyStats(baseDir, companyName) {
  const normalized = normalizeCompanyName(companyName);
  const files = listCertificatesByCompany(baseDir, companyName);

  let totalCerificados = 0;
  let totalHoras = 0;
  const treinamentos = {};

  files.forEach(file => {
    const cert = readCertificateFile(file.filepath);
    totalCerificados++;

    // Extrair horas do formato "XX HORAS"
    const match = cert.cargaHoraria.match(/(\d+)/);
    if (match) {
      totalHoras += parseInt(match[1]);
    }

    // Contar treinamentos
    if (!treinamentos[cert.treinamento]) {
      treinamentos[cert.treinamento] = 0;
    }
    treinamentos[cert.treinamento]++;
  });

  return {
    empresa: normalized,
    totalCerificados,
    totalHoras,
    treinamentos,
    dataAtualixacao: new Date().toISOString()
  };
}

module.exports = {
  normalizeCompanyName,
  ensureDataDir,
  ensureCompanyDir,
  saveCertificateFile,
  savePdfFile,
  listCompanies,
  listCertificatesByCompany,
  readCertificateFile,
  searchCertificates,
  getCompanyStats
};
