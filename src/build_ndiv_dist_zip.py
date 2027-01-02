#!/usr/bin/env python3
"""Package `dist/NDIV_Engram_MuvLuv_JA_Pack_v0.2.0-beta.5.zip` with strict CRLF/ASCII, Zero-PII & Pure-Data Audit."""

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

PACK_VERSION = "v0.2.0-beta.5"
ZIP_NAME = f"NDIV_Engram_MuvLuv_JA_Pack_{PACK_VERSION}.zip"


def _normalize_crlf_bytes(raw: bytes, *, ascii_only: bool = False, utf8_bom: bool = False) -> bytes:
    if utf8_bom:
        text = raw.decode("utf-8-sig")
        norm = text.replace("\r\n", "\n").replace("\r", "\n").replace("\n", "\r\n")
        out = norm.encode("utf-8-sig")
        assert out.startswith(b"\xef\xbb\xbf"), "UTF-8 BOM missing after normalization"
    else:
        out = raw.replace(b"\r\n", b"\n").replace(b"\r", b"\n").replace(b"\n", b"\r\n")
    assert b"\n" not in out.replace(b"\r\n", b""), "Bare LF byte remained after CRLF normalization"
    assert out.count(b"\r\n") > 0, "Expected at least one CRLF line ending"
    if ascii_only:
        assert all(b < 128 for b in out), "Non-ASCII byte detected in Windows .bat payload"
    return out


def build_dist_zip() -> dict[str, Any]:
    aimod_dir = (PACK_ROOT / "build" / "ndiv_muvluv_ja.aimod").resolve()
    bat_src = (PACK_ROOT / "START-ENGRAM-NDIV.bat").resolve()
    ps1_src = (PACK_ROOT / "templates" / "bootstrap_ndiv.ps1").resolve()
    guide_src = (PACK_ROOT / "templates" / "INSTALL_NDIV_JA.md").resolve()
    lic_src = (PACK_ROOT / "LICENSE").resolve()

    if not (aimod_dir / "manifest.json").is_file():
        raise FileNotFoundError(f"Built .aimod missing at '{aimod_dir}'; run build_ndiv_muvluv_aimod.py first.")
    if not (aimod_dir / "launcher_ui.json").is_file():
        raise FileNotFoundError(f"Missing launcher_ui.json inside '{aimod_dir}'; rebuild .aimod first.")
    if not bat_src.is_file():
        raise FileNotFoundError(f"Root START-ENGRAM-NDIV.bat missing at '{bat_src}'.")
    if not ps1_src.is_file():
        raise FileNotFoundError(f"bootstrap_ndiv.ps1 missing at '{ps1_src}'.")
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
        (ps1_src, "templates/bootstrap_ndiv.ps1"),
        (guide_src, "INSTALL_NDIV_JA.md"),
        (lic_src, "LICENSE.txt"),
    ]
    _SQLITE_SIDECAR_SUFFIXES = (".db-shm", ".db-wal", ".db-journal")
    for p in sorted(aimod_dir.rglob("*")):
        if p.is_file() and not p.name.endswith(_SQLITE_SIDECAR_SUFFIXES):
            rel = p.relative_to(aimod_dir).as_posix()
            entries.append((p, f"mods_shelf/ndiv_muvluv_ja.aimod/{rel}"))

    # Audit every payload file for Zero-PII & Zero-RFC1918 before zipping
    for src_p, arcname in entries:
        raw_txt = src_p.read_bytes().decode("utf-8", errors="ignore")
        assert not user_re.search(raw_txt), f"OS username leak detected in {arcname}!"
        assert not rfc1918_re.search(raw_txt), f"RFC1918 LAN IP leak detected in {arcname}!"

    with zipfile.ZipFile(zip_path, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as zf:
        for src_p, arcname in entries:
            ext = Path(arcname).suffix.lower()
            if ext in (".bat", ".cmd"):
                payload = _normalize_crlf_bytes(src_p.read_bytes(), ascii_only=True, utf8_bom=False)
                zf.writestr(arcname, payload)
            elif ext == ".ps1":
                payload = _normalize_crlf_bytes(src_p.read_bytes(), ascii_only=False, utf8_bom=True)
                zf.writestr(arcname, payload)
            else:
                zf.write(src_p, arcname=arcname)

    # Remove superseded pre-beta/older ZIPs if present so dist/ holds the authoritative beta ZIP
    for old_name in (
        "NDIV_Engram_MuvLuv_JA_Pack_v0.1.0.zip",
        "NDIV_Engram_MuvLuv_JA_Pack_v0.1.0-beta.1.zip",
        "NDIV_Engram_MuvLuv_JA_Pack_v0.1.0-beta.2.zip",
        "NDIV_Engram_MuvLuv_JA_Pack_v0.1.0-beta.3.zip",
        "NDIV_Engram_MuvLuv_JA_Pack_v0.1.0-beta.4.zip",
        "NDIV_Engram_MuvLuv_JA_Pack_v0.1.0-beta.5.zip",
        "NDIV_Engram_MuvLuv_JA_Pack_v0.1.0-beta.6.zip",
        "NDIV_Engram_MuvLuv_JA_Pack_v0.1.0-beta.7.zip",
        "NDIV_Engram_MuvLuv_JA_Pack_v0.2.0-beta.1.zip",
        "NDIV_Engram_MuvLuv_JA_Pack_v0.2.0-beta.2.zip",
    ):
        old_zip = dist_dir / old_name
        if old_zip.is_file() and old_zip != zip_path:
            old_zip.unlink()

    bad_exec_exts = {".exe", ".dll", ".pyd", ".ps1", ".bat", ".cmd", ".py", ".sh", ".vbs"}
    with zipfile.ZipFile(zip_path, "r") as zf:
        assert zf.testzip() is None, "ZIP CRC integrity check failed"
        names = zf.namelist()
        for nm in names:
            ext = Path(nm).suffix.lower()
            if nm.startswith("mods_shelf/ndiv_muvluv_ja.aimod/"):
                assert ext not in bad_exec_exts, f"Forbidden executable inside .aimod in ZIP: {nm}"
                assert not nm.endswith(_SQLITE_SIDECAR_SUFFIXES), f"Forbidden SQLite sidecar inside .aimod in ZIP: {nm}"
            if ext in (".bat", ".cmd"):
                raw = zf.read(nm)
                assert raw.count(b"\r\n") > 0 and b"\n" not in raw.replace(b"\r\n", b""), f"Bare LF in ZIP {nm}"
                assert all(b < 128 for b in raw), f"Non-ASCII byte in ZIP {nm}"
            elif ext == ".ps1":
                raw = zf.read(nm)
                assert raw.startswith(b"\xef\xbb\xbf"), f"Missing UTF-8 BOM in ZIP {nm}"
                assert raw.count(b"\r\n") > 0 and b"\n" not in raw.replace(b"\r\n", b""), f"Bare LF in ZIP {nm}"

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
        "bat_crlf_ascii_verified": True,
        "pure_data_aimod_verified": True,
    }


if __name__ == "__main__":
    print(json.dumps(build_dist_zip(), ensure_ascii=False, indent=2))
