# File Bridge Service

Servico Python para receber PDFs do app Flutter e salvar automaticamente em:

`Z:\Certificados e Carteirinhas\<EMPRESA>\<COLABORADOR>\`

## Como instalar

```bash
cd file_bridge_service
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
```

## Como rodar

```bash
cd file_bridge_service
.venv\Scripts\activate
python server.py
```

O servidor inicia em `0.0.0.0:3000`.

## Fluxo

1. O app Flutter gera o certificado e a carteirinha.
2. Na tela do PDF, use `Enviar para servidor`.
3. O app envia o arquivo via `POST /upload` usando multipart no campo `file`.
4. O backend salva o PDF temporariamente.
5. O backend cria a pasta da empresa se nao existir.
6. O backend cria a pasta do colaborador dentro da empresa.
7. O arquivo e movido para a pasta final com nome unico baseado em timestamp.

## Estrutura de salvamento

Exemplo:

```text
Z:\Certificados e Carteirinhas\ACESSO\JOAO SILVA\20260414_153000_123456_certificado_joao.pdf
```

## Logs

- Arquivos temporarios: `file_bridge_service/tmp_uploads/`
- Logs: `file_bridge_service/logs/service.log`

## Observacao de rede

- O celular e o computador do servidor devem estar na mesma rede/Wi-Fi.
- O app Flutter tenta descobrir automaticamente o IP local para montar `http://<IP_LOCAL>:3000/upload`.
- Se voce estiver usando emulador ou precisar forcar outro host, pode definir `PdfUploadConfig.serverHostOverride` no Flutter.
