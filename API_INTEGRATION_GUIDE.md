# Integração com API de Certificados - Documentação

## 📋 Informações Necessárias do TI

Peça ao Ti da sua empresa que forneça os seguintes dados:

### 1. **URL Base da API**
```
Exemplo: https://api.empresa.com.br
ou: https://certificados.empresa.com.br
```

### 2. **Autenticação**
- **Tipo**: Bearer Token, API Key, Basic Auth, ou sem autenticação?
- **Token/Chave**: Qual é a chave/token para usar?
- **Header esperado**: Como deve ser enviado? (Ex: `Authorization: Bearer {token}`)

### 3. **Endpoints Disponíveis**
Confirme quais destes endpoints já estão implementados no backend:

| Método | Endpoint | Descrição |
|--------|----------|-----------|
| POST | `/api/certificates` | Criar novo certificado |
| GET | `/api/certificates/search?q={query}` | Pesquisar certificados |
| GET | `/api/certificates/company/{companyName}` | Listar certificados por empresa |
| GET | `/api/certificates/{id}` | Obter certificado específico |
| GET | `/api/companies` | Listar todas as empresas |
| GET | `/api/companies/{companyName}/stats` | Estatísticas da empresa |
| GET | `/health` | Verificar saúde da API |

---

## 🔧 Configuração no App

### 1. Atualizar `lib/config/api_config.dart`

```dart
class ApiConfig {
  // Dados fornecidos pelo TI
  static const String BASE_URL = 'https://api.empresa.com.br';
  static const String API_KEY = 'token_fornecido_pelo_ti';
  static const String AUTH_TYPE = 'bearer'; // 'bearer', 'basic', 'apikey', 'none'

  // Confirme os endpoints com o TI
  static const String ENDPOINT_CREATE_CERT = '/api/certificates';
  // ... outros endpoints
}
```

### 2. Usar o serviço na app

```dart
import 'package:rapk/services/certificate_api_service.dart';

// Testar conexão
bool isConnected = await CertificateApiService.testConnection();

// Enviar certificado
var result = await CertificateApiService.uploadCertificate(
  id: 'cert_001',
  nome: 'JOÃO SILVA',
  cpf: '123.456.789-00',
  empresa: 'Empresa ABC', // será convertido para EMPRESA_ABC
  treinamento: 'PEMT',
  cargaHoraria: '40 HORAS',
  instrutor: 'Marco Trainer',
  data: '2026-04-13',
  endereco: 'Rua Principal, 100 - Centro, Belo Horizonte - MG',
);

if (result['success']) {
  print('Certificado enviado com sucesso!');
} else {
  print('Erro: ${result['message']}');
}
```

---

## 📤 Formato de Envio

Quando um certificado é gerado, os dados enviados para a API têm este formato:

```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "nome": "JOÃO SILVA",
  "cpf": "123.456.789-00",
  "empresa": "EMPRESA_ABC",
  "treinamento": "PEMT - PLATAFORMA ELEVATÓRIA MOTORIZADA",
  "cargaHoraria": "40 HORAS",
  "instrutor": "MARCO TRAINER",
  "data": "2026-04-13",
  "endereco": "Rua Principal, 100 - Centro, Belo Horizonte - MG",
  "criadoEm": "2026-04-13T14:30:00.000Z",
  "pdf": "base64_encoded_pdf_bytes_here" // opcional
}
```

### 📝 Observações Importantes:

1. **Nome da empresa** é automaticamente normalizado para:
   - UPPERCASE (maiúscula)
   - Caracteres especiais removidos
   - Múltiplos underscores consolidados
   - Exemplo: "Empresa ABC & Cia" → "EMPRESA_ABC_CIA"

2. **Isso evita duplicação** de pastas no servidor

3. **Todos os nomes** são convertidos para UPPERCASE no envio

---

## 🔍 Pesquisas Disponíveis

### 1. Pesquisar por termo genérico
```dart
var result = await CertificateApiService.searchCertificates('João');
// Retorna: certificados com "João" no nome, CPF, empresa ou treinamento
```

### 2. Listar por empresa
```dart
var result = await CertificateApiService.getCertificatesByCompany('Empresa ABC');
// Retorna: todos os certificados da empresa
```

### 3. Obter certificado específico
```dart
var result = await CertificateApiService.getCertificateById('550e8400-e29b-41d4-a716-446655440000');
```

### 4. Listar todas as empresas
```dart
var result = await CertificateApiService.listCompanies();
// Retorna: lista de todas as empresas cadastradas
```

### 5. Estatísticas da empresa
```dart
var result = await CertificateApiService.getCompanyStats('Empresa ABC');
// Retorna: total de certificados, horas, treinamentos, etc.
```

---

## ✅ Checklist de Implementação

- [ ] Obter URL base da API com o TI
- [ ] Confirmar tipo de autenticação
- [ ] Receber token/chave de autenticação
- [ ] Confirmar endpoints disponíveis
- [ ] Atualizar `lib/config/api_config.dart` com dados reais
- [ ] Testar conexão com `CertificateApiService.testConnection()`
- [ ] Integrar envio de certificados no app
- [ ] Testar envio de primeiro certificado
- [ ] Testar pesquisa de certificados
- [ ] Treinar usuários sobre funcionalidade

---

## 🐛 Troubleshooting

### "Erro de conexão"
- Verificar se URL base está correta
- Verificar se servidor está ativo
- Testar conexão manualmente com Postman

### "401 Unauthorized"
- Verificar token/API key
- Verificar formato do header de autenticação
- Confirmar com TI se credenciais estão corretas

### "400 Bad Request"
- Verificar formato dos dados enviados
- Confirmar nomes dos campos com TI
- Verificar se empresa está normalizada corretamente

### "Certificado não aparece depois de enviar"
- Confirmar que resposta foi 200 ou 201
- Verificar se pasta de empresa foi criada no servidor
- Confirmar com TI que API está salvando arquivos corretamente

---

## 📞 Contato

Para dúvidas sobre integração da API, contate o TI da empresa com os detalhes acima.
