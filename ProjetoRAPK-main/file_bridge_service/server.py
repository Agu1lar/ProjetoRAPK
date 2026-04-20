from pathlib import Path

import os
from flask import Flask, jsonify, request, send_from_directory
from flask_cors import CORS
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
CORS(app)
logger = configure_logging()
ensure_temp_directory()


def _build_public_file_url(relative_path: Path) -> str:
    base_url = request.host_url.rstrip("/")
    return f"{base_url}/files/{relative_path.as_posix()}"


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


@app.get("/files")
def list_files():
    try:
        query = request.args.get("q", "").strip().lower()
        files = []
        for root, dirs, filenames in os.walk(NETWORK_DESTINATION):
            for name in filenames:
                full_path = Path(root) / name
                relative_path = full_path.relative_to(NETWORK_DESTINATION)
                relative_name = relative_path.as_posix()
                if query and query not in relative_name.lower():
                    continue
                stats = full_path.stat()
                files.append({
                    "name": relative_name,
                    "size": stats.st_size,
                    "modified": stats.st_mtime,
                    "url": f"/files/{relative_name}",
                    "publicUrl": _build_public_file_url(relative_path),
                    "empresa": relative_path.parts[0] if len(relative_path.parts) > 0 else "",
                    "colaborador": relative_path.parts[1] if len(relative_path.parts) > 1 else "",
                })
        files.sort(key=lambda item: item["modified"], reverse=True)
        return jsonify(
            {
                "success": True,
                "total": len(files),
                "query": query,
                "files": files,
            }
        ), 200
    except Exception as exc:
        logger.exception("Erro ao listar arquivos: %s", exc)
        return jsonify({"success": False, "message": f"Falha ao listar arquivos: {exc}"}), 500


@app.get("/files/<path:filename>")
def download_file(filename):
    try:
        # Removendo as_attachment=True para permitir que o app abra o arquivo diretamente
        return send_from_directory(NETWORK_DESTINATION, filename, as_attachment=False)
    except FileNotFoundError:
        logger.warning("Arquivo nao encontrado para download: %s", filename)
        return jsonify({"success": False, "message": "Arquivo nao encontrado."}), 404
    except Exception as exc:
        logger.exception("Erro ao servir arquivo: %s", exc)
        return jsonify({"success": False, "message": f"Falha ao servir arquivo: {exc}"}), 500


@app.put("/files/<path:filename>")
def update_file(filename):
    if UPLOAD_FIELD not in request.files:
        return jsonify({"success": False, "message": "Nenhum arquivo enviado para atualizacao."}), 400

    uploaded_file = request.files[UPLOAD_FIELD]
    target_path = Path(NETWORK_DESTINATION) / filename

    if not target_path.exists():
        return jsonify({"success": False, "message": "Arquivo original nao encontrado para atualizacao."}), 404

    try:
        # Salva a modificacao por cima do arquivo original
        uploaded_file.save(target_path)
        logger.info("Arquivo atualizado com sucesso: %s", filename)
        return jsonify({"success": True, "message": "Arquivo atualizado com sucesso."}), 200
    except Exception as exc:
        logger.exception("Erro ao atualizar arquivo: %s", exc)
        return jsonify({"success": False, "message": f"Falha ao atualizar arquivo: {exc}"}), 500


if __name__ == "__main__":
    Path(NETWORK_DESTINATION).mkdir(parents=True, exist_ok=True)
    logger.info("Inicializando file bridge em %s:%s", HOST, PORT)
    app.run(host=HOST, port=PORT)




