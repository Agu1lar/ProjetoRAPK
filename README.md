# RAPK

Fluxo local para gerar documentos no app Flutter e enviar PDFs para um computador Windows que expõe o serviço por rede local ou por `ngrok`.

## Estrutura

- `ProjetoRAPK-main/`: app Flutter.
- `ProjetoRAPK-main/file_bridge_service/`: serviço Python que recebe `POST /upload` e salva no caminho de rede.
- `api-backend/`: API Node para certificados, separada do bridge de upload.
- `start_rapk.bat` / `start_rapk.ps1`: inicialização rápida do bridge + ngrok + `flutter run`.

## O que você precisa fazer em cada cenário

### 1. Só iniciar o servidor

Você precisa apenas iniciar o servidor quando:

- o APK já está instalado no celular;
- o app instalado continua sendo o mesmo;
- você não alterou o código Flutter e não precisa reinstalar o app.

Nesse caso, basta:

```powershell
cd C:\Users\User\Documents\ProjetoRAPK-main
.\start_rapk.bat
```

Ou, sem `ngrok`, apenas em rede local:

```powershell
.\start_rapk.bat -LocalOnly -SkipFlutter
```

### 2. Fazer nova depuração USB

Você precisa habilitar nova depuração USB quando:

- o celular perdeu a autorização ADB;
- você trocou de cabo/porta;
- ativou ou desativou opções de desenvolvedor;
- o dispositivo não aparece mais em `flutter devices`;
- você quer rodar pelo `flutter run` ou pelo Android Studio.

Se o APK já está instalado e funcionando, a depuração USB não é necessária só para usar o app.

### 3. Gerar APK

Você só precisa gerar um APK novo quando alterou o app e quer:

- instalar a nova versão no celular;
- distribuir o app sem usar Android Studio;
- congelar uma versão estável para uso em campo.

Comando:

```powershell
cd C:\Users\User\Documents\ProjetoRAPK-main\ProjetoRAPK-main
flutter build apk --release
```

Saída esperada:

`ProjetoRAPK-main\build\app\outputs\flutter-apk\app-release.apk`

Para instalar no celular por cabo:

```powershell
flutter install
```

## Fluxo recomendado

### Uso diário em aparelho já instalado

1. Conecte o computador à pasta de rede `Z:`.
2. Execute `.\start_rapk.bat`.
3. Use o app já instalado no celular.

### Quando alterar o Flutter

1. Conecte o celular por USB.
2. Confirme a autorização de depuração no Android.
3. Rode `.\start_rapk.bat`.
4. Ou gere um APK com `flutter build apk --release`.

## Configuração local e segredos

Os endpoints e caminhos locais não devem ficar fixos no código.

### Flutter

O app agora aceita configuração em runtime:

```powershell
flutter run --dart-define=PDF_SERVER_URL=https://seu-tunel.ngrok-free.app
flutter run --dart-define=API_BASE_URL=https://sua-api
flutter run --dart-define=API_KEY=seu_token
flutter run --dart-define=API_AUTH_TYPE=bearer
```

O `start_rapk.ps1` já injeta `PDF_SERVER_URL` automaticamente quando inicia o `ngrok`.

### File bridge

Crie um arquivo local ignorado pelo Git:

`ProjetoRAPK-main/file_bridge_service/.env`

Baseie-se em:

`ProjetoRAPK-main/file_bridge_service/.env.example`

Variáveis:

- `RAPK_BRIDGE_HOST`
- `RAPK_BRIDGE_PORT`
- `RAPK_BRIDGE_ROUTE`
- `RAPK_BRIDGE_UPLOAD_FIELD`
- `RAPK_NETWORK_DESTINATION`

Observação: atualmente o `config.py` lê variáveis de ambiente do sistema. Se quiser usar o `.env` automaticamente no boot, o próximo passo é adicionar carregamento via `python-dotenv`.

## Arquivos ignorados

Foi adicionada proteção em `.gitignore` para:

- `.env`, `.env.*`, `*.local`
- `node_modules`, `data`, `logs`, `tmp_uploads`
- `.venv`
- artefatos de build do Flutter/Android
- arquivos locais de configuração

## Pré-requisitos

- Flutter instalado e disponível no PATH.
- Python com virtualenv já criado em `ProjetoRAPK-main/file_bridge_service/.venv`.
- `ngrok` instalado e autenticado, se for usar acesso externo.
- Unidade `Z:` acessível no Windows, se o destino for rede corporativa.

## Inicialização rápida

```powershell
cd C:\Users\User\Documents\ProjetoRAPK-main
.\start_rapk.bat
```

## Inicialização sem abrir o Flutter

```powershell
.\start_rapk.bat -SkipFlutter
```

Isso sobe o bridge, sobe o `ngrok` e imprime o comando `flutter run` com a URL correta.
