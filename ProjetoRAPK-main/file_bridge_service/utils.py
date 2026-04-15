import logging
import re
import shutil
from datetime import datetime
from pathlib import Path
from typing import Tuple

from config import LOG_FILE, LOG_DIR, NETWORK_DESTINATION, TEMP_DIR


def configure_logging() -> logging.Logger:
    LOG_DIR.mkdir(parents=True, exist_ok=True)

    logger = logging.getLogger("file_bridge_service")
    logger.setLevel(logging.INFO)

    if not logger.handlers:
        formatter = logging.Formatter("%(asctime)s | %(levelname)s | %(message)s")

        file_handler = logging.FileHandler(LOG_FILE, encoding="utf-8")
        file_handler.setFormatter(formatter)
        logger.addHandler(file_handler)

        stream_handler = logging.StreamHandler()
        stream_handler.setFormatter(formatter)
        logger.addHandler(stream_handler)

    return logger


def ensure_temp_directory() -> Path:
    TEMP_DIR.mkdir(parents=True, exist_ok=True)
    return TEMP_DIR


def sanitize_path_part(value: str, fallback: str) -> str:
    clean = (value or "").strip()
    clean = re.sub(r'[<>:"/\\|?*]+', "_", clean)
    clean = re.sub(r"\s+", " ", clean).strip(" .")
    return clean or fallback


def build_unique_filename(original_name: str) -> str:
    source = Path(original_name)
    stem = sanitize_path_part(source.stem, "documento")
    suffix = source.suffix.lower() or ".pdf"
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S_%f")
    return f"{timestamp}_{stem}{suffix}"


def resolve_destination_paths(empresa: str, colaborador: str, filename: str) -> Tuple[Path, Path, Path]:
    company_folder = NETWORK_DESTINATION / sanitize_path_part(empresa, "SEM_EMPRESA")
    employee_folder = company_folder / sanitize_path_part(colaborador, "SEM_COLABORADOR")
    final_file = employee_folder / filename
    return company_folder, employee_folder, final_file


def move_file_to_network(temp_file: Path, destination_file: Path) -> Path:
    destination_file.parent.mkdir(parents=True, exist_ok=True)
    shutil.move(str(temp_file), str(destination_file))
    return destination_file
