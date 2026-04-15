# API RAPK - Documentação

## Visão Geral

API REST para gerenciar certificados e carteirinhas de treinamento. Os certificados são organizados por empresa com normalização automática de nomes para evitar duplicação.

## Instalação e Setup

### Pré-requisitos
- Node.js >= 14.0
- npm ou yarn

### Instalação

```bash
cd api-backend
npm install
```

### Configuração

1. Copiar arquivo `.env.example` para `.env`:
```bash
cp .env.example .env
```

2. Configurar variáveis necessárias em `.env`:
```
PORT=3000
DATA_DIR=./data
NODE_ENV=development
```

### Executar

**Desenvolvimento:**
```bash
npm run dev
```

**Produção:**
```bash
npm start
```

## Estrutura de Dados

### Organização no Servidor

```
data/
├── EMPRESA_A/
│   ├── uuid_2026-04-13.json
│   ├── uuid_2026-04-13.pdf
│   ├── uuid_2026-04-14.json
│   └── uuid_2026-04-14.pdf
├── EMPRESA_B/
│   ├── uuid_2026-04-13.json
│   └── uuid_2026-04-13.pdf
└── EMPRESA_C/
    └── ...
```

**Nota:** Nomes de empresas são automaticamente normalizados:
- Convertidos para MAIÚSCULA
- Caracteres especiais substituídos por underscore
- Múltiplos underscores colapsados

Exemplo: "Empresa XYZ S.A." → "EMPRESA_XYZ_S_A"

## Endpoints da API

### 1. Health Check

```
GET /health
```

**Resposta (200):**
```json
{
  "status": "ok",
  "timestamp": "2026-04-13T10:30:00Z",
  "dataDir": "/path/to/data"
}
```

---

### 2. Criar Certificado

```
POST /api/certificates
Content-Type: application/json
```

**Body:**
```json
{
  "nome": "João Silva",
  "cpf": "123.456.789-00",
  "empresa": "Empresa XYZ",
  "treinamento": "Operação de PEMT",
  "data": "13/04/2026",
  "endereco": "Rua X, 100 - Belo Horizonte",
  "cargaHoraria": "08 HORAS",
  "nomeInstrutor": "Instrutor de Treinamento",
  "cargoInstrutor": "Instrutor",
  "nomeCoordenador": "Flaviano Queiroz",
  "cargoCoordenador": "Coordenador de Manutenção",
  "pdfBase64": "JVBERi0xLjQK..." // PDF completo em base64
}
```

**Resposta (201):**
```json
{
  "success": true,
  "message": "Certificado criado com sucesso",
  "certificateId": "550e8400-e29b-41d4-a716-446655440000",
  "company": "EMPRESA_XYZ",
  "files": {
    "data": "EMPRESA_XYZ/550e8400-e29b-41d4-a716-446655440000_2026-04-13.json",
    "pdf": "EMPRESA_XYZ/550e8400-e29b-41d4-a716-446655440000_2026-04-13.pdf"
  },
  "data": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "nome": "João Silva",
    "cpf": "123.456.789-00",
    ...
  },
  "timestamp": "2026-04-13T10:30:00Z"
}
```

---

### 3. Pesquisar Certificados

```
GET /api/certificates/search?q=joão&limit=50
```

**Query Parameters:**
- `q` (obrigatório): termo de busca (mínimo 2 caracteres)
  - Busca por: nome, CPF, treinamento, empresa
  - Normaliza maiúscula automaticamente
- `limit` (opcional, padrão: 50): máximo de resultados

**Resposta (200):**
```json
{
  "query": "joão",
  "total": 3,
  "limit": 3,
  "results": [
    {
      "id": "550e8400-e29b-41d4-a716-446655440000",
      "nome": "João Silva",
      "cpf": "123.456.789-00",
      "empresa": "EMPRESA_XYZ",
      "treinamento": "Operação de PEMT",
      "data": "13/04/2026",
      "criadoEm": "2026-04-13T10:30:00Z",
      "arquivo": "550e8400-e29b-41d4-a716-446655440000_2026-04-13.json"
    },
    ...
  ]
}
```

---

### 4. Listar Certificados por Empresa

```
GET /api/certificates/company/EMPRESA_XYZ?skip=0&limit=100
```

**Path Parameters:**
- `companyName`: nome da empresa (será normalizado)

**Query Parameters:**
- `skip` (opcional, padrão: 0): saltar N registros
- `limit` (opcional, padrão: 100): máximo de resultados

**Resposta (200):**
```json
{
  "empresa": "EMPRESA_XYZ",
  "total": 15,
  "skip": 0,
  "limit": 100,
  "resultados": [
    {
      "id": "550e8400-e29b-41d4-a716-446655440000",
      "nome": "João Silva",
      "cpf": "123.456.789-00",
      "treinamento": "Operação de PEMT",
      "data": "13/04/2026",
      "criadoEm": "2026-04-13T10:30:00Z"
    },
    ...
  ]
}
```

---

### 5. Obter Certificado por ID

```
GET /api/certificates/550e8400-e29b-41d4-a716-446655440000
```

**Resposta (200):**
```json
{
  "success": true,
  "empresa": "EMPRESA_XYZ",
  "dados": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "nome": "João Silva",
    "cpf": "123.456.789-00",
    "empresa": "Empresa XYZ",
    "treinamento": "Operação de PEMT",
    "data": "13/04/2026",
    "endereco": "Rua X, 100",
    "cargaHoraria": "08 HORAS",
    "nomeInstrutor": "Instrutor",
    "cargoInstrutor": "Instrutor de Treinamento",
    "nomeCoordenador": "Flaviano Queiroz",
    "cargoCoordenador": "Coordenador de Manutenção",
    "criadoEm": "2026-04-13T10:30:00Z",
    "atualizado": "2026-04-13T10:30:00Z"
  },
  "arquivo": "550e8400-e29b-41d4-a716-446655440000_2026-04-13.json"
}
```

---

### 6. Listar Empresas

```
GET /api/companies?sort=name&order=asc
```

**Query Parameters:**
- `sort` (opcional, padrão: 'name'):
  - `name`: ordenar por nome da empresa
  - `certificates`: ordenar por número de certificados
- `order` (opcional, padrão: 'asc'):
  - `asc`: crescente
  - `desc`: decrescente

**Resposta (200):**
```json
{
  "total": 3,
  "empresas": [
    {
      "name": "EMPRESA_A",
      "certificados": 5
    },
    {
      "name": "EMPRESA_B",
      "certificados": 12
    },
    {
      "name": "EMPRESA_C",
      "certificados": 8
    }
  ]
}
```

---

### 7. Informações de Empresa

```
GET /api/companies/EMPRESA_XYZ?skip=0&limit=20
```

**Path Parameters:**
- `companyName`: nome da empresa (será normalizado)

**Query Parameters:**
- `skip` (opcional, padrão: 0)
- `limit` (opcional, padrão: 20)

**Resposta (200):**
```json
{
  "empresa": "EMPRESA_XYZ",
  "total": 15,
  "skip": 0,
  "limit": 20,
  "certificados": [
    {
      "id": "550e8400-e29b-41d4-a716-446655440000",
      "nome": "João Silva",
      "cpf": "123.456.789-00",
      "treinamento": "Operação de PEMT",
      "data": "13/04/2026",
      "criadoEm": "2026-04-13T10:30:00Z"
    },
    ...
  ],
  "stats": {
    "totalCertificados": 15,
    "trainingsUnicos": 3,
    "ultimoRegistro": "2026-04-13T10:30:00Z"
  }
}
```

---

### 8. Estatísticas de Empresa

```
GET /api/companies/EMPRESA_XYZ/stats
```

**Resposta (200):**
```json
{
  "success": true,
  "stats": {
    "empresa": "EMPRESA_XYZ",
    "totalCerificados": 15,
    "totalHoras": 120,
    "treinamentos": {
      "Operação de PEMT": 10,
      "Manutenção": 5
    },
    "dataAtualixacao": "2026-04-13T10:30:00Z"
  }
}
```

---

## Integração com App Flutter

### Exemplo de Envio de Certificado

```dart
Future<void> _enviarParaServidor(Uint8List pdfBytes) async {
  try {
    final pdfBase64 = base64Encode(pdfBytes);

    final response = await http.post(
      Uri.parse('http://localhost:3000/api/certificates'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nome': _nome.text.trim(),
        'cpf': _cpf.text.trim(),
        'empresa': _empresa.text.trim(),
        'treinamento': _treinamento.text.trim(),
        'data': _data.text.trim(),
        'endereco': _endereco.text.trim(),
        'cargaHoraria': _cargaHoraria.text.trim(),
        'nomeInstrutor': _nomeInstrutor.text.trim(),
        'cargoInstrutor': _cargoInstrutor.text.trim(),
        'nomeCoordenador': _nomeCoordenador.text.trim(),
        'cargoCoordenador': _cargoCoordenador.text.trim(),
        'pdfBase64': pdfBase64,
      }),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      print('Certificado enviado: ${data['certificateId']}');
    }
  } catch (e) {
    print('Erro: $e');
  }
}
```

### Exemplo de Pesquisa

```dart
Future<void> _pesquisarCertificados(String termo) async {
  try {
    final response = await http.get(
      Uri.parse(
        'http://localhost:3000/api/certificates/search?q=$termo&limit=50'
      ),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print('Resultados encontrados: ${data['total']}');
      print(data['results']);
    }
  } catch (e) {
    print('Erro: $e');
  }
}
```

---

## Estrutura de Arquivo Certificado (JSON)

```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "nome": "João Silva",
  "cpf": "123.456.789-00",
  "empresa": "Empresa XYZ",
  "treinamento": "Operação de PEMT",
  "data": "13/04/2026",
  "endereco": "Rua X, 100 - Belo Horizonte",
  "cargaHoraria": "08 HORAS",
  "nomeInstrutor": "Instrutor Qualificado",
  "cargoInstrutor": "Instrutor de Treinamento",
  "nomeCoordenador": "Flaviano Queiroz",
  "cargoCoordenador": "Coordenador de Manutenção",
  "criadoEm": "2026-04-13T10:30:00Z",
  "atualizado": "2026-04-13T10:30:00Z"
}
```

---

## Padrão de Normalização de Empresas

A API normaliza todos os nomes de empresas para UPPERCASE e substitui caracteres especiais por underscores:

| Original | Normalizado |
|----------|-------------|
| "Empresa XYZ" | "EMPRESA_XYZ" |
| "Empresa XYZ S.A." | "EMPRESA_XYZ_S_A" |
| "empresa@xyz_com" | "EMPRESA_XYZ_COM" |
| "EMPRESA_123" | "EMPRESA_123" |

Isso garante que:
- ✅ Não há duplicação de empresas
- ✅ Pesquisa é case-insensitive
- ✅ Organização consistente de pastas

---

## Tratamento de Erros

Todos os erros retornam um objeto JSON com mensagem descritiva:

```json
{
  "error": "Descrição do erro",
  "details": "Detalhes técnicos (em desenvolvimento)"
}
```

### Códigos HTTP Utilizados

| Código | Significado |
|--------|-------------|
| `200` | Sucesso (GET) |
| `201` | Criado com sucesso (POST) |
| `400` | Requisição inválida |
| `404` | Não encontrado |
| `500` | Erro interno do servidor |

---

## Deploy em Produção

### Usando PM2

```bash
npm install -g pm2

# Iniciar
pm2 start src/index.js --name "rapk-api"

# Monitorar
pm2 monit

# Logs
pm2 logs rapk-api
```

### Usando Docker

Criar `Dockerfile`:

```dockerfile
FROM node:18-alpine

WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production

COPY src ./src

ENV PORT=3000
ENV DATA_DIR=/data

EXPOSE 3000

CMD ["node", "src/index.js"]
```

Build e run:

```bash
docker build -t rapk-api .
docker run -p 3000:3000 -v rapk-data:/data rapk-api
```

---

## Performance e Escalabilidade

- ✅ Sem banco de dados (sistema de arquivos)
- ✅ Rápido para até 100k+ certificados
- ✅ Pesquisa full-text em tempo linear
- ⚠️ Para grande escala, considere adicionar MongoDB/PostgreSQL

## Licença

MIT
