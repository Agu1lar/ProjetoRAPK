#!/bin/bash

# Script para testar a API RAPK
# Uso: bash test-api.sh

API_URL="http://localhost:3000"

echo "🧪 Testando RAPK API em $API_URL"
echo "======================================"

# 1. Health check
echo ""
echo "1️⃣  Health Check..."
curl -s "$API_URL/health" | jq '.'

# 2. Raiz
echo ""
echo "2️⃣  Listando Endpoints..."
curl -s "$API_URL/" | jq '.endpoints'

# 3. Listar empresas
echo ""
echo "3️⃣  Listando Empresas..."
curl -s "$API_URL/api/companies" | jq '.'

# 4. Pesquisar (exemplo)
echo ""
echo "4️⃣  Pesquisando Certificados (q=joão)..."
curl -s "$API_URL/api/certificates/search?q=jo%C3%A3o" | jq '.'

# 5. Criar certificado de teste (sem PDF)
echo ""
echo "5️⃣  Criando Certificado de Teste..."
curl -s -X POST "$API_URL/api/certificates" \
  -H "Content-Type: application/json" \
  -d '{
    "nome": "João Silva",
    "cpf": "123.456.789-00",
    "empresa": "Empresa Teste",
    "treinamento": "Operação de PEMT",
    "data": "13/04/2026",
    "endereco": "Rua Teste, 100",
    "cargaHoraria": "08 HORAS",
    "nomeInstrutor": "Instrutor Teste",
    "cargoInstrutor": "Instrutor de Treinamento",
    "nomeCoordenador": "Coordenador Teste",
    "cargoCoordenador": "Coordenador de Manutenção"
  }' | jq '.'

echo ""
echo "======================================"
echo "✅ Testes concluídos!"
