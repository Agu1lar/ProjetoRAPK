from pathlib import Path

from flask import Flask, jsonify, request
from werkzeug.utils import secure_filename

from config import HOST, NETWORK_DESTINATION, PORT, UPLOAD_FIELD, UPLOAD_ROUTE
from utils import (
    build_unique_filename,
    configure_logging,
    ensure_temp_directory,
    move_file_to_network,
    resolve_destination_paths,
)

app = Flask(__name__)
logger = configure_logging()
ensure_temp_directory()


@app.get("/health")
def health():
    return jsonify(
        {
            "status": "ok",
            "destination": str(NETWORK_DESTINATION),
        }
    )


@app.post(UPLOAD_ROUTE)
def upload():
    if UPLOAD_FIELD not in request.files:
        logger.warning("Requisicao sem arquivo no campo '%s'.", UPLOAD_FIELD)
        return jsonify({"success": False, "message": "Arquivo nao enviado no campo 'file'."}), 400

    uploaded_file = request.files[UPLOAD_FIELD]
    if not uploaded_file or not uploaded_file.filename:
        logger.warning("Arquivo vazio recebido.")
        return jsonify({"success": False, "message": "Nenhum arquivo PDF valido foi recebido."}), 400

    empresa = request.form.get("empresa", "SEM_EMPRESA")
    colaborador = request.form.get("colaborador", "SEM_COLABORADOR")

    original_name = secure_filename(uploaded_file.filename) or "documento.pdf"
    unique_name = build_unique_filename(original_name)
    _, employee_folder, final_file = resolve_destination_paths(empresa, colaborador, unique_name)

    temp_dir = ensure_temp_directory()
    temp_file = temp_dir / unique_name

    try:
        uploaded_file.save(temp_file)
        final_path = move_file_to_network(temp_file, final_file)

        logger.info(
            "Upload concluido | empresa=%s | colaborador=%s | arquivo=%s",
            empresa,
            colaborador,
            final_path,
        )

        return (
            jsonify(
                {
                    "success": True,
                    "message": "Arquivo salvo com sucesso no servidor.",
                    "empresa": empresa,
                    "colaborador": colaborador,
                    "folder": str(employee_folder),
                    "saved_as": str(final_path),
                }
            ),
            201,
        )
    except Exception as exc:
        logger.exception("Erro ao processar upload: %s", exc)
        if temp_file.exists():
            temp_file.unlink(missing_ok=True)
        return (
            jsonify(
                {
                    "success": False,
                    "message": f"Falha ao salvar arquivo: {exc}",
                }
            ),
            500,
        )


if __name__ == "__main__":
    Path(NETWORK_DESTINATION).mkdir(parents=True, exist_ok=True)
    logger.info("Inicializando file bridge em %s:%s", HOST, PORT)
    app.run(host=HOST, port=PORT)
