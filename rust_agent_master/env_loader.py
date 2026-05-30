import os
from pathlib import Path

try:
    from dotenv import load_dotenv
except ImportError:  # pragma: no cover - fallback for environments without python-dotenv
    load_dotenv = None


PROJECT_ROOT = Path(__file__).resolve().parent
ROOT_ENV_PATH = PROJECT_ROOT / ".env"
LEGACY_ENV_PATH = PROJECT_ROOT / "memory_mentor" / ".env"


def load_project_env() -> str | None:
    """Load the root .env first and keep memory_mentor/.env as a compatibility fallback."""
    if load_dotenv is None:
        return None

    loaded_paths = []
    if ROOT_ENV_PATH.exists():
        load_dotenv(ROOT_ENV_PATH, override=False)
        loaded_paths.append(str(ROOT_ENV_PATH))

    if LEGACY_ENV_PATH.exists():
        load_dotenv(LEGACY_ENV_PATH, override=False)
        loaded_paths.append(str(LEGACY_ENV_PATH))

    return ", ".join(loaded_paths) if loaded_paths else None
