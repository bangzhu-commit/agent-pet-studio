from __future__ import annotations

import platform
import sys
from pathlib import Path
from typing import Any


def _result(name: str, status: str, detail: str) -> dict[str, str]:
    return {"name": name, "status": status, "detail": detail}


def run_doctor() -> dict[str, Any]:
    checks: list[dict[str, str]] = []

    is_macos = platform.system() == "Darwin"
    checks.append(
        _result(
            "macOS",
            "ok" if is_macos else "error",
            platform.platform(),
        )
    )

    app_candidates = (
        Path("/Applications/Codex.app"),
        Path("/Applications/ChatGPT.app"),
    )
    installed_apps = [path for path in app_candidates if path.exists()]
    checks.append(
        _result(
            "Codex desktop app",
            "ok" if installed_apps else "error",
            ", ".join(str(path) for path in installed_apps)
            if installed_apps
            else "Codex.app or ChatGPT.app was not found in /Applications.",
        )
    )

    hatch_candidates = tuple(
        app
        / "Contents"
        / "Resources"
        / "skills"
        / "skills"
        / ".curated"
        / "hatch-pet"
        / "SKILL.md"
        for app in app_candidates
    )
    hatch_paths = [path for path in hatch_candidates if path.exists()]
    checks.append(
        _result(
            "hatch-pet",
            "ok" if hatch_paths else "error",
            str(hatch_paths[0])
            if hatch_paths
            else "The bundled hatch-pet skill was not found.",
        )
    )

    checks.append(
        _result(
            "Python",
            "ok" if sys.version_info >= (3, 10) else "error",
            sys.version.split()[0],
        )
    )

    try:
        import PIL

        pillow_status = "ok"
        pillow_detail = PIL.__version__
    except ImportError:
        pillow_status = "error"
        pillow_detail = "Pillow is not installed."
    checks.append(_result("Pillow", pillow_status, pillow_detail))

    pets_dir = Path.home() / ".codex" / "pets"
    checks.append(
        _result(
            "Local pets directory",
            "ok" if pets_dir.is_dir() else "warning",
            str(pets_dir)
            if pets_dir.is_dir()
            else f"{pets_dir} does not exist yet; hatch your first pet in Codex.",
        )
    )

    return {
        "ok": not any(check["status"] == "error" for check in checks),
        "checks": checks,
        "note": "Read-only diagnostics; no files were changed.",
    }
