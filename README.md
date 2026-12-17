# RAPK — Relatórios e certificados em campo

Aplicativo Flutter para equipes de manutenção e treinamento. No celular, o técnico preenche o atendimento ou o treinamento, coleta assinaturas e gera PDF. Os arquivos ficam no aparelho e podem ser enviados a um computador Windows na rede local (ou exposto com túnel).

## O que o app faz

- **Relatório técnico de manutenção:** cliente, endereço, equipamento, detalhes do atendimento, assinatura do cliente e PDF.
- **Certificado e carteirinha de treinamento:** aluno, empresa, instrutor, coordenador, dados do curso e assinaturas.
- **Histórico no dispositivo** dos documentos já gerados.
- **Envio do PDF** para um serviço local que grava o arquivo em pasta de rede.

## Stack

| Parte | Tecnologia |
|-------|------------|
| App | Flutter / Dart (Android e iOS) |
| PDF e assinatura | pacotes `pdf`, `printing` e `signature` |
| Ponte de upload | Python em `ProjetoRAPK-main/file_bridge_service` (`POST /upload`) |
| API de certificados | Node.js em `api-backend` (separada da ponte de arquivos) |

## Como executar o app

Pré-requisito: [Flutter SDK](https://docs.flutter.dev/get-started/install) no PATH e um emulador ou aparelho Android/iOS.

```bash
cd ProjetoRAPK-main
flutter pub get
flutter run
```

URL do servidor de PDF, da API e a chave podem ser passadas na execução, sem gravar segredo no código:

```bash
flutter run --dart-define=PDF_SERVER_URL=http://SEU_HOST:PORTA
flutter run --dart-define=API_BASE_URL=http://SEU_HOST:PORTA
flutter run --dart-define=API_KEY=seu_token
flutter run --dart-define=API_AUTH_TYPE=bearer
```

APK de release:

```bash
cd ProjetoRAPK-main
flutter build apk --release
```

O arquivo sai em `ProjetoRAPK-main/build/app/outputs/flutter-apk/app-release.apk`.

## Ponte de arquivos (Windows)

Recebe o PDF do app e salva na pasta configurada.

```bash
cd ProjetoRAPK-main/file_bridge_service
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
python server.py
```

Copie `.env.example` para `.env` (arquivo local, ignorado pelo Git) e ajuste host, porta e pasta de destino. Detalhes em `ProjetoRAPK-main/file_bridge_service/README.md`.

No Windows, `start_rapk.bat` sobe a ponte e, se quiser, o túnel e o `flutter run`. Use `-LocalOnly -SkipFlutter` quando o app já estiver instalado e o acesso for só na rede local.

## API de certificados

```bash
cd api-backend
npm install
cp .env.example .env
npm run dev
```

A API organiza certificados e carteirinhas por empresa. Contrato e rotas estão em `api-backend/README.md`.
