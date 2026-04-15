import os
from pathlib import Path

HOST = os.getenv("RAPK_BRIDGE_HOST", "0.0.0.0")
PORT = int(os.getenv("RAPK_BRIDGE_PORT", "3000"))
UPLOAD_ROUTE = os.getenv("RAPK_BRIDGE_ROUTE", "/upload")
UPLOAD_FIELD = os.getenv("RAPK_BRIDGE_UPLOAD_FIELD", "file")

BASE_DIR = Path(__file__).resolve().parent
TEMP_DIR = BASE_DIR / "tmp_uploads"
LOG_DIR = BASE_DIR / "logs"
LOG_FILE = LOG_DIR / "service.log"

NETWORK_DESTINATION = Path(
    os.getenv("RAPK_NETWORK_DESTINATION", r"Z:\Certificados e Carteirinhas")
)
