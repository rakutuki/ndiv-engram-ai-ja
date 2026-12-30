#!/usr/bin/env python3
"""Package `dist/NDIV_Engram_MuvLuv_JA_Pack_v0.1.0-beta.2.zip` with strict Zero-PII & Pure-Data Audit."""

from __future__ import annotations

import getpass
import json
import re
import sys
import zipfile
from pathlib import Path
from typing import Any

for _sn in ("stdout", "stderr"):
    _s = getattr(sys, _sn, None)
    if _s is not None and hasattr(_s, "reconfigure"):
        try:
            _s.reconfigure(encoding="utf-8", errors="replace")
        except Exception:
            pass

SCRIPT_DIR = Path(__file__).resolve().parent
PACK_ROOT = SCRIPT_DIR.parent
ENGRAM_ROOT = PACK_ROOT.parents[1] / "engram-kernel-ai"
POC_ROOT = ENGRAM_ROOT / "poc"
if str(POC_ROOT) not in sys.path:
    sys.path.insert(0, str(POC_ROOT))

from ek_core.aimod_loader import AimodLoader

PACK_VERSION = "v0.1.0-beta.2"
ZIP_NAME = f"NDIV_Engram_MuvLuv_JA_Pack_{PACK_VERSION}.zip"


def build_dist_zip() -> dict[str, Any]:
    aimod_dir = (PACK_ROOT / "build" / "ndiv_muvluv_ja.aimod").resolve()
    bat_src = (PACK_ROOT / "templates" / "START-ENGRAM-NDIV.bat").resolve()
    guide_src = (PACK_ROOT / "templates" / "INSTALL_NDIV_JA.md").resolve()
    lic_src = (PACK_ROOT / "LICENSE").resolve()

    if not (aimod_dir / "manifest.json").is_file():
        raise FileNotFoundError(f"Built .aimod missing at '{aimod_dir}'; run build_ndiv_muvluv_aimod.py first.")
    if not lic_src.is_file():
        raise FileNotFoundError(f"LICENSE missing at '{lic_src}'.")
    AimodLoader.verify_pure_data_safety(aimod_dir)

    dist_dir = (PACK_ROOT / "dist").resolve()
    dist_dir.mkdir(parents=True, exist_ok=True)
    zip_path = dist_dir / ZIP_NAME

    user = getpass.getuser()
    user_re = re.compile(rf"(?:C:\\Users\\{re.escape(user)}|\b{re.escape(user)}\b)", re.IGNORECASE)
    rfc1918_re = re.compile(
        r"\b(?:192\.168\.\d{1,3}\.\d{1,3}|10\.\d{1,3}\.\d{1,3}\.\d{1,3}|172\.(?:1[6-9]|2\d|3[01])\.\d{1,3}\.\d{1,3})\b"
    )

    entries: list[tuple[Path, str]] = [
        (bat_src, "START-ENGRAM-NDIV.bat"),
        (guide_src, "INSTALL_NDIV_JA.md"),
        (lic_src, "LICENSE.txt"),
    ]
    for p in sorted(aimod_dir.rglob("*")):
        if p.is_file():
            rel = p.relative_to(aimod_dir).as_posix()
            entries.append((p, f"mods_shelf/ndiv_muvluv_ja.aimod/{rel}"))

    # Ensure launcher_ui.json is bundled inside .aimod
    if not (aimod_dir / "launcher_ui.json").is_file():
        raise FileNotFoundError(f"Missing launcher_ui.json inside '{aimod_dir}'; rebuild .aimod first.")

    # Audit every payload file for Zero-PII & Zero-RFC1918 before zipping
    for src_p, arcname in entries:
        raw_txt = src_p.read_bytes().decode("utf-8", errors="ignore")
        assert not user_re.search(raw_txt), f"OS username leak detected in {arcname}!"
        assert not rfc1918_re.search(raw_txt), f"RFC1918 LAN IP leak detected in {arcname}!"

    with zipfile.ZipFile(zip_path, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as zf:
        for src_p, arcname in entries:
            zf.write(src_p, arcname=arcname)

    # Remove superseded pre-beta/older ZIPs if present so dist/ holds the authoritative beta ZIP
    for old_name in ("NDIV_Engram_MuvLuv_JA_Pack_v0.1.0.zip", "NDIV_Engram_MuvLuv_JA_Pack_v0.1.0-beta.1.zip"):
        old_zip = dist_dir / old_name
        if old_zip.is_file() and old_zip != zip_path:
            old_zip.unlink()

    bad_exec_exts = {".exe", ".dll", ".pyd", ".ps1", ".bat", ".cmd", ".py", ".sh", ".vbs"}
    with zipfile.ZipFile(zip_path, "r") as zf:
        assert zf.testzip() is None, "ZIP CRC integrity check failed"
        names = zf.namelist()
        for nm in names:
            if nm.startswith("mods_shelf/ndiv_muvluv_ja.aimod/"):
                ext = Path(nm).suffix.lower()
                assert ext not in bad_exec_exts, f"Forbidden executable inside .aimod in ZIP: {nm}"

    return {
        "status": "ok",
        "version": PACK_VERSION,
        "zip_name": ZIP_NAME,
        "zip_bytes": zip_path.stat().st_size,
        "zip_kb": round(zip_path.stat().st_size / 1024, 1),
        "file_count": len(names),
        "files": names,
        "pii_hits": 0,
        "rfc1918_hits": 0,
        "pure_data_aimod_verified": True,
    }


if __name__ == "__main__":
    print(json.dumps(build_dist_zip(), ensure_ascii=False, indent=2))
