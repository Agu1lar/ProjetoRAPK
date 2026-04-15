require('dotenv').config();
const express = require('express');
const cors = require('cors');
const path = require('path');
const fs = require('fs');
const { v4: uuidv4 } = require('uuid');
const certificateRoutes = require('./routes/certificates');
const companyRoutes = require('./routes/companies');
const { ensureDataDir } = require('./utils/fileSystem');

const app = express();
const PORT = process.env.PORT || 3000;
const BASE_DATA_DIR = process.env.DATA_DIR || path.join(__dirname, '../data');

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ limit: '50mb', extended: true }));

// Inicializar diretório de dados
ensureDataDir(BASE_DATA_DIR);

// Middleware para adicionar caminho base às requisições
app.use((req, res, next) => {
  req.baseDataDir = BASE_DATA_DIR;
  next();
});

// Rotas
app.use('/api/certificates', certificateRoutes);
app.use('/api/companies', companyRoutes);

// Health check
app.get('/health', (req, res) => {
  res.json({
    status: 'ok',
    timestamp: new Date().toISOString(),
    dataDir: BASE_DATA_DIR
  });
});

// Rota raiz
app.get('/', (req, res) => {
  res.json({
    name: 'RAPK API',
    version: '1.0.0',
    description: 'API para gerenciar certificados e carteirinhas RAPK',
    endpoints: {
      health: 'GET /health',
      certificates: {
        create: 'POST /api/certificates',
        search: 'GET /api/certificates/search',
        getByCompany: 'GET /api/certificates/company/:companyName',
        getById: 'GET /api/certificates/:id'
      },
      companies: {
        list: 'GET /api/companies',
        getStats: 'GET /api/companies/:companyName/stats'
      }
    }
  });
});

// Tratamento de erros
app.use((err, req, res, next) => {
  console.error('Erro:', err);
  res.status(err.status || 500).json({
    error: err.message || 'Erro interno do servidor',
    timestamp: new Date().toISOString()
  });
});

// 404
app.use((req, res) => {
  res.status(404).json({ error: 'Rota não encontrada' });
});

app.listen(PORT, () => {
  console.log(`🚀 RAPK API rodando em http://localhost:${PORT}`);
  console.log(`📁 Diretório de dados: ${BASE_DATA_DIR}`);
});

module.exports = app;
