#!/usr/bin/env python3
"""
Multi-source API reconnaissance & canonical ledger generator for numkit/conformance.

Combines three local sources (read-only):
  1. MATLAB R2025b category tree (`help/<domain>/helpfuncbycat.xml`), HTML syntax
     synopses (`[y1..yk] = fn(...)` output arities), and `functionSignatures.json`
     (preserving duplicate-key overloads via custom `object_pairs_hook`).
  2. Real-world `.m` corpus call-site scanner (`../qa/fieldtest/corpus/work`),
     extracting empirical call frequency, observed `nargout` forms, and string flags.
  3. NumKit core function inventory (`../qa/audits/baselines/arity_reference.json`
     and `manifest.json` / `registerFunction*` / `entry*` under `../bundle/modules/*`
     or `NUMKIT_BUNDLE_DIR/modules/*`).

Writes:
  - `.cache/api_recon_<domain>.json` (detailed local recon cache, gitignored)
  - `api/ledger/<domain>.json`       (clean factual API denominator ledger, committed)
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
import xml.etree.ElementTree as ET
from collections import Counter
from pathlib import Path
from typing import Any

if sys.stdout.encoding and sys.stdout.encoding.lower() != "utf-8":
    try:
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
        sys.stderr.reconfigure(encoding="utf-8", errors="replace")
    except Exception:
        pass

ROOT = Path(__file__).resolve().parent.parent
CACHE_DIR = ROOT / ".cache"
LEDGER_DIR = ROOT / "api" / "ledger"

DOMAIN_MAP = {
    "core": (
        ["matlab"],
        ["matlab"],
        ["numkit", "math", "linalg", "ode", "optim", "dsp", "io", "hdf5", "str", "time", "table"],
    ),
    "signal": (["signal", "dsp"], ["signal", "dsp"], ["signal", "dsp"]),
    "stats": (["stats", "curvefit"], ["stats", "curvefit"], ["stats"]),
    "image": (["images"], ["images"], ["image"]),
    "comm": (["comm"], ["comm"], ["comm"]),
    "control": (["control"], ["control"], ["control"]),
    "wavelet": (["wavelet"], ["wavelet"], ["wavelet"]),
    "audio": (["audio"], ["audio"], ["audio"]),
    "optim": (["optim"], ["optim"], ["optim"]),
    "cas": (["symbolic"], ["symbolic"], ["cas"]),
}

OPTIM_TOOLBOX_FNS = frozenset({
    "fmincon", "fminunc", "linprog", "quadprog",
    "lsqnonlin", "lsqcurvefit", "lsqlin", "fsolve", "optimoptions",
})

# Sections in `help/matlab/helpfuncbycat.xml` that belong to GUI / desktop / external
# language bridges rather than the computational & language core.
CORE_OUT_OF_SCOPE_TOP = {
    "App Building",
    "Software Development Tools",
    "External Language Interfaces",
    "Hardware Support",
    "Graphics",
}

CORE_OUT_OF_SCOPE_SUB = {
    "Entering Commands",
    "Projects",
    "Addon Management",
    "Web Access and Streaming",
    "Serial and USB Communication",
    "TCP/IP Communication",
    "Bluetooth Communication",
    "Cloud Storage",
    " Parquet",
    "Spreadsheets",
    "XML Documents",
    "JSON Format",
    "Scientific Data",
    "Audio and Video",
    "Images",
    "Workspace Browser",
    "Help and Support",
}

IDENT_RE = re.compile(r"^[a-zA-Z][a-zA-Z0-9_]*$")
CHOICES_RE = re.compile(r"choices=\{([^}]+)\}")


def find_matlab_root() -> Path:
    env = os.environ.get("MATLAB_ROOT")
    if env:
        return Path(env)
    prog = Path(os.environ.get("ProgramFiles", r"C:\Program Files")) / "MATLAB"
    if prog.exists():
        dirs = sorted(prog.glob("R*"), reverse=True)
        if dirs:
            return dirs[0]
    raise FileNotFoundError("MATLAB installation root not found")


def parse_toc_xml(help_dir: Path) -> dict[str, dict[str, Any]]:
    toc_path = help_dir / "helpfuncbycat.xml"
    if not toc_path.exists():
        return {}
    tree = ET.parse(toc_path)
    funcs: dict[str, dict[str, Any]] = {}

    def label_of(elem: ET.Element) -> str:
        raw = (elem.text or "").strip()
        if raw:
            return raw
        t = elem.attrib.get("target", "")
        base = t.replace(".html", "").split("/")[-1]
        return base.replace("-", " ").title()

    def walk(elem: ET.Element, crumbs: list[str]) -> None:
        if elem.tag != "tocitem":
            return
        name_node = elem.find("name")
        if name_node is not None and name_node.text:
            fn = name_node.text.strip()
            if IDENT_RE.match(fn) and fn not in funcs:
                funcs[fn] = {
                    "section_path": crumbs,
                    "target": elem.attrib.get("target", ""),
                }
            return
        lbl = label_of(elem)
        next_crumbs = crumbs + ([lbl] if lbl and lbl != "Functions" else [])
        for child in elem:
            walk(child, next_crumbs)

    for child in tree.getroot():
        walk(child, [])
    return funcs


def extract_html_output_arities(help_dir: Path, target: str, fn: str) -> dict[str, Any]:
    """Extract factual syntax arities (observed output counts & syntax count) from local ref HTML."""
    if not target:
        return {"syntax_count": 0, "nargout_forms": []}
    html_path = help_dir / target
    if not html_path.exists():
        return {"syntax_count": 0, "nargout_forms": []}

    text = html_path.read_text(encoding="utf-8", errors="ignore")
    # Extract code blocks inside syntax_signature / synopsis sections
    blocks = re.findall(r'<div class="syntax_signature">(.*?)</div>', text, re.S)
    blob = "\n".join(blocks) if blocks else ""
    clean = re.sub(r"<[^>]+>", " ", blob)
    clean = clean.replace("&nbsp;", " ").replace("&lt;", "<").replace("&gt;", ">").replace("&amp;", "&")

    nargouts: set[int] = set()
    syn_count = 0
    for raw_ln in clean.splitlines():
        ln = " ".join(raw_ln.split())
        if not ln or fn not in ln:
            continue
        # Match `[a, b, c] = fn(...)` or `y = fn(...)` or `fn(...)`
        m_multi = re.match(r"^\[([^\]]+)\]\s*=\s*" + re.escape(fn) + r"\b", ln)
        m_single = re.match(r"^[a-zA-Z]\w*\s*=\s*" + re.escape(fn) + r"\b", ln)
        m_void = re.match(r"^" + re.escape(fn) + r"\s*(\(|$)", ln)
        if m_multi:
            syn_count += 1
            items = [x.strip() for x in m_multi.group(1).split(",") if x.strip() and x.strip() != "___"]
            if items:
                nargouts.add(len(items))
        elif m_single:
            syn_count += 1
            nargouts.add(1)
        elif m_void:
            syn_count += 1
            nargouts.add(0)

    return {
        "syntax_count": syn_count,
        "nargout_forms": sorted(nargouts),
    }


def load_function_signatures(toolbox_dir: Path) -> dict[str, dict[str, Any]]:
    """Parse all functionSignatures.json under toolbox_dir preserving duplicate keys."""
    agg: dict[str, dict[str, Any]] = {}
    if not toolbox_dir.exists():
        return agg

    def unwrap(x: Any) -> Any:
        if isinstance(x, list) and len(x) == 1:
            return x[0]
        return x

    def pairs_hook(pairs: list[tuple[str, Any]]) -> dict[str, Any]:
        grouped: dict[str, list[Any]] = {}
        for k, v in pairs:
            grouped.setdefault(k, []).append(v)
        # Collapse singletons for normal inner dict keys, keep lists where duplicate keys occurred
        return {k: (vals[0] if len(vals) == 1 else vals) for k, vals in grouped.items()}

    for sig_file in sorted(toolbox_dir.rglob("functionSignatures.json")):
        # Skip internal appdesigner / buildtool / codeanalysis UI helpers for core
        rel_parts = set(sig_file.relative_to(toolbox_dir).parts)
        if rel_parts & {"appdesigner", "buildtool", "codeanalysis", "addons", "bluetooth", "bigdata", "hardware"}:
            continue
        try:
            raw = json.loads(sig_file.read_text(encoding="utf-8", errors="ignore"), object_pairs_hook=pairs_hook)
        except Exception:
            continue

        for fn_key, entries in raw.items():
            if fn_key.startswith("_") or "." in fn_key or not IDENT_RE.match(fn_key):
                continue
            rec = agg.setdefault(
                fn_key,
                {
                    "overload_schemas": 0,
                    "flags": set(),
                    "namevalues": set(),
                    "has_repeating": False,
                    "min_required": None,
                },
            )
            overloads = entries if isinstance(entries, list) else [entries]
            for obj in overloads:
                if not isinstance(obj, dict):
                    continue
                rec["overload_schemas"] += 1
                inputs = obj.get("inputs", [])
                if not isinstance(inputs, list):
                    continue
                req_cnt = 0
                for inp in inputs:
                    if not isinstance(inp, dict):
                        continue
                    kind = unwrap(inp.get("kind", "ordered"))
                    name = unwrap(inp.get("name", ""))
                    type_v = inp.get("type", [])

                    if kind == "required":
                        req_cnt += 1
                    elif kind == "repeating":
                        rec["has_repeating"] = True
                    elif kind == "namevalue" and isinstance(name, str) and name:
                        rec["namevalues"].add(name)

                    type_blob = json.dumps(type_v)
                    for cm in CHOICES_RE.finditer(type_blob):
                        for tok in re.findall(r"'([^']+)'", cm.group(1)):
                            if len(tok) <= 32:
                                rec["flags"].add(tok)

                if rec["min_required"] is None or req_cnt < rec["min_required"]:
                    rec["min_required"] = req_cnt

    # Convert sets to sorted lists
    out: dict[str, dict[str, Any]] = {}
    for k, v in agg.items():
        out[k] = {
            "overload_schemas": v["overload_schemas"],
            "min_required": v["min_required"] if v["min_required"] is not None else 0,
            "has_repeating": v["has_repeating"],
            "flags": sorted(v["flags"]),
            "namevalues": sorted(v["namevalues"]),
        }
    return out


def load_numkit_inventory(domain: str) -> dict[str, dict[str, Any]]:
    inv: dict[str, dict[str, Any]] = {}
    arity_file = ROOT.parent / "qa" / "audits" / "baselines" / "arity_reference.json"
    key = "builtin" if domain == "core" else domain
    if arity_file.exists():
        doc = json.loads(arity_file.read_text(encoding="utf-8"))
        for fn, bounds in doc.get(key, {}).items():
            if IDENT_RE.match(fn):
                inv[fn] = {"min": bounds.get("min"), "max": bounds.get("max")}

    bundle_mods = Path(os.environ.get("NUMKIT_BUNDLE_DIR", ROOT.parent / "bundle")).resolve() / "modules"
    _, _, nk_mods = DOMAIN_MAP[domain]
    patterns = [
        re.compile(r'registerFunction(?:IfAbsent)?\(\s*"([a-zA-Z][a-zA-Z0-9_]*)"\s*,'),
        re.compile(r'registerFunction(?:IfAbsent)?\(\s*"[^"]*"\s*,\s*"([a-zA-Z][a-zA-Z0-9_]*)"'),
        re.compile(r'\breg\(\s*"[^"]*"\s*,\s*"([a-zA-Z][a-zA-Z0-9_]*)"'),
        re.compile(r'\bentry\w*\s*<\s*"([a-zA-Z][a-zA-Z0-9_]*)"'),
        re.compile(r'\{\s*"([a-zA-Z][a-zA-Z0-9_]*)"\s*,\s*&?[a-zA-Z0-9_:]+_reg\b'),
        re.compile(r'registerMethod\(\s*"[a-zA-Z0-9_]+"\s*,\s*"([a-zA-Z][a-zA-Z0-9_]*)"'),
    ]

    def _accept_fn(mod_name: str, fn: str) -> bool:
        if not IDENT_RE.match(fn) or fn in ("cas", "name"):
            return False
        if mod_name == "optim":
            if domain == "core" and fn in OPTIM_TOOLBOX_FNS:
                return False
            if domain == "optim" and fn not in OPTIM_TOOLBOX_FNS:
                return False
        return True

    for mod_name in nk_mods:
        cand_bundle = bundle_mods / mod_name
        mod_dir = cand_bundle if cand_bundle.is_dir() else (ROOT.parent / mod_name)
        manifest = mod_dir / "manifest.json"
        if manifest.is_file():
            try:
                man_doc = json.loads(manifest.read_text(encoding="utf-8"))
                for exp in (man_doc.get("exports") or man_doc.get("functions") or []):
                    fn = str(exp).split(".")[-1]
                    if _accept_fn(mod_name, fn):
                        inv.setdefault(fn, {"min": None, "max": None})
            except Exception:
                pass
        mod_src = mod_dir / "src"
        if mod_src.exists():
            for cpp in mod_src.rglob("*.*pp"):
                txt = cpp.read_text(encoding="utf-8", errors="ignore")
                for pat in patterns:
                    for m in pat.finditer(txt):
                        fn = m.group(1)
                        if _accept_fn(mod_name, fn):
                            inv.setdefault(fn, {"min": None, "max": None})

    if domain == "cas":
        for extra_cas in ("sym", "syms", "symfun"):
            inv.setdefault(extra_cas, {"min": None, "max": None})
    elif domain == "optim":
        for extra_opt in OPTIM_TOOLBOX_FNS:
            inv.setdefault(extra_opt, {"min": None, "max": None})
    return inv


CORE_INTERACTIVE_OR_UI = {
    "clc", "home", "more", "diary", "input", "keyboard", "pause", "echo",
    "commandwindow", "commandhistory", "workspace", "filebrowser", " lookfor",
    "doc", "docsearch", "help", "demo", "ver", "version", "license", "verLessThan",
    "disp", "display", "type", "dbstop", "dbclear", "dbcont", "dbstep", "dbquit",
    "dbup", "dbdown", "dbstatus", "dbtype", "open", "edit", "uiopen", "uisave",
    "savepath", "system",
}

CORE_UI_TOOLBOX_SUBDIRS = {
    "graphics", "graph2d", "graph3d", "specgraph", "scribe", "uitools",
    "uicomponents", "appdesigner", "guide", "imagesci", "audiovideo",
    "hardware", "serial", "bluetooth", "webcam", "addons", "buildtool",
    "codeanalysis", "codetools", "project", "testframework", "bigdata",
    "mapreduceio", "datastoreio", "parquetio",
}


def probe_matlab_which(ml_root: Path, fns: list[str]) -> dict[str, str]:
    """Query `which(fn)` in one MATLAB R2025b batch to determine exact toolbox ownership."""
    import subprocess
    import tempfile

    matlab_exe = ml_root / "bin" / ("matlab.exe" if sys.platform == "win32" else "matlab")
    if not matlab_exe.exists():
        return {}

    lines = []
    for fn in fns:
        lines.append(
            f"try; w__ = which('{fn}'); "
            f"fprintf('__W__ {fn} | %s\\n', strrep(strrep(w__, char(10), ' '), char(13), ' ')); "
            f"catch; fprintf('__W__ {fn} | \\n'); end"
        )
    with tempfile.TemporaryDirectory(prefix="nk_which_") as td:
        drv = Path(td) / "probe_which.m"
        drv.write_text("\n".join(lines) + "\n", encoding="utf-8")
        drv_posix = str(drv).replace("\\", "/")
        proc = subprocess.run(
            [str(matlab_exe), "-batch", f"run('{drv_posix}')"],
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=120,
        )
    out: dict[str, str] = {}
    for ln in proc.stdout.splitlines():
        s = ln.strip()
        if s.startswith("__W__ "):
            rest = s[6:]
            fn_part, _, w_part = rest.partition("|")
            out[fn_part.strip()] = w_part.strip()
    return out


def scan_corpus_calls(known_fns: set[str], max_files: int = 3500) -> dict[str, dict[str, Any]]:
    corpus_dir = ROOT.parent / "qa" / "fieldtest" / "corpus" / "work"
    counts: Counter[str] = Counter()
    nargouts_seen: dict[str, set[int]] = {}
    flags_seen: dict[str, Counter[str]] = {}

    if not corpus_dir.exists():
        return {}

    call_re = re.compile(r"\b([a-zA-Z][a-zA-Z0-9_]*)\s*\(")
    multi_lhs_re = re.compile(r"\[\s*([^\]]+)\]\s*=\s*([a-zA-Z][a-zA-Z0-9_]*)\s*\(")
    flag_call_re = re.compile(r"\b([a-zA-Z][a-zA-Z0-9_]*)\s*\([^()\n]{0,120}?'([a-zA-Z][a-zA-Z0-9_-]{1,20})'")

    files = sorted(corpus_dir.rglob("*.m"))[:max_files]
    for f in files:
        txt = f.read_text(encoding="utf-8", errors="ignore")
        # Strip full-line comments quickly
        lines = [ln for ln in txt.splitlines() if not ln.lstrip().startswith("%")]
        body = "\n".join(lines)
        for m in call_re.finditer(body):
            fn = m.group(1)
            if fn in known_fns:
                counts[fn] += 1
        for m in multi_lhs_re.finditer(body):
            fn = m.group(2)
            if fn in known_fns:
                outs = [x.strip() for x in m.group(1).split(",") if x.strip()]
                if 1 <= len(outs) <= 8:
                    nargouts_seen.setdefault(fn, set()).add(len(outs))
        for m in flag_call_re.finditer(body):
            fn, flg = m.group(1), m.group(2)
            if fn in known_fns:
                flags_seen.setdefault(fn, Counter())[flg] += 1

    result: dict[str, dict[str, Any]] = {}
    for fn in known_fns:
        if counts[fn] > 0:
            top_flags = [k for k, _ in flags_seen.get(fn, Counter()).most_common(8)]
            result[fn] = {
                "corpus_calls": counts[fn],
                "observed_multi_nargout": sorted(nargouts_seen.get(fn, set())),
                "observed_flags": top_flags,
            }
    return result


MATLAB_KEYWORDS = {
    "break", "case", "catch", "classdef", "continue", "else", "elseif",
    "end", "for", "function", "global", "if", "otherwise", "parfor",
    "persistent", "return", "spmd", "switch", "try", "while",
}


def classify_scope(domain: str, fn: str, toc_info: dict[str, Any] | None, which_str: str | None = None) -> str:
    if fn in MATLAB_KEYWORDS or fn in CORE_INTERACTIVE_OR_UI:
        return "out_of_scope"
    if which_str is not None:
        raw_w = which_str.strip().replace("\\", "/")
        wl = raw_w.lower()
        if not wl or "not found" in wl or "is a variable" in wl:
            return "out_of_scope"
        # Enforce case-exact function name on Windows case-insensitive NTFS
        m_file = re.search(r"/([A-Za-z0-9_]+)\.(m|p|mex\w*)\b", raw_w)
        if m_file and m_file.group(1) != fn:
            return "out_of_scope"
        m_bi = re.search(r"\(([A-Za-z0-9_:/\\.-]+)\)", raw_w)
        if m_bi:
            bi_base = m_bi.group(1).replace("\\", "/").split("/")[-1].split(".")[0]
            if bi_base and bi_base != fn:
                return "out_of_scope"
        if domain == "core":
            if "/toolbox/" in wl and "/toolbox/matlab/" not in wl:
                return "out_of_scope"
            for ui_sub in CORE_UI_TOOLBOX_SUBDIRS:
                if f"/toolbox/matlab/{ui_sub}/" in wl:
                    return "out_of_scope"
    if domain == "core" and toc_info:
        crumbs = toc_info.get("section_path", [])
        if crumbs and crumbs[0] in CORE_OUT_OF_SCOPE_TOP:
            return "out_of_scope"
        if any(c in CORE_OUT_OF_SCOPE_SUB for c in crumbs):
            return "out_of_scope"
    return "in_scope"


def build_ledger(domain: str, shared_which: dict[str, str] | None = None) -> int:
    if domain not in DOMAIN_MAP:
        raise ValueError(f"Unsupported domain '{domain}'")
    help_subs, tbx_subs, _ = DOMAIN_MAP[domain]
    ml_root = find_matlab_root()

    toc_funcs: dict[str, dict[str, Any]] = {}
    help_dirs: dict[str, Path] = {}
    for hs in help_subs:
        hd = ml_root / "help" / hs
        print(f"[recon:{domain}] Parsing MATLAB R2025b TOC ({hd})...")
        sub_toc = parse_toc_xml(hd)
        for fn, info in sub_toc.items():
            if fn not in toc_funcs:
                toc_funcs[fn] = info
                help_dirs[fn] = hd

    sig_funcs: dict[str, dict[str, Any]] = {}
    for ts in tbx_subs:
        td = ml_root / "toolbox" / ts
        print(f"[recon:{domain}] Parsing functionSignatures.json ({td})...")
        sub_sig = load_function_signatures(td)
        for fn, info in sub_sig.items():
            if fn not in sig_funcs:
                sig_funcs[fn] = info

    print(f"[recon:{domain}] Loading NumKit registered inventory ({domain})...")
    nk_funcs = load_numkit_inventory(domain)

    candidate_fns = sorted(set(toc_funcs.keys()) | set(nk_funcs.keys()))
    which_map: dict[str, str] = {}
    if nk_funcs:
        if shared_which is not None:
            which_map = {fn: shared_which.get(fn, "") for fn in nk_funcs}
        else:
            print(f"[recon:{domain}] Verifying {len(nk_funcs)} NumKit-registered names via MATLAB `which()`...")
            which_map = probe_matlab_which(ml_root, sorted(nk_funcs.keys()))

    print(f"[recon:{domain}] Scanning real-world corpus call patterns across {len(candidate_fns)} candidate functions...")
    corpus_stats = scan_corpus_calls(set(candidate_fns))

    entries: dict[str, dict[str, Any]] = {}
    in_scope_cnt = 0
    in_nk_cnt = 0

    for fn in candidate_fns:
        toc = toc_funcs.get(fn)
        sig = sig_funcs.get(fn, {})
        nk = nk_funcs.get(fn)
        corp = corpus_stats.get(fn, {})
        in_nk = nk is not None

        w_info = which_map.get(fn, "") if in_nk else None
        scope = classify_scope(domain, fn, toc, which_str=w_info)
        hd_for_fn = help_dirs.get(fn, ml_root / "help" / help_subs[0])
        html_ar = extract_html_output_arities(hd_for_fn, toc["target"], fn) if toc else {"syntax_count": 0, "nargout_forms": []}

        if scope == "in_scope":
            in_scope_cnt += 1
        if in_nk:
            in_nk_cnt += 1

        nargouts = sorted(
            set(html_ar.get("nargout_forms", []))
            | set(corp.get("observed_multi_nargout", []))
            | ({1} if scope == "in_scope" else set())
        )

        entries[fn] = {
            "scope": scope,
            "in_numkit": in_nk,
            "section": " > ".join(toc["section_path"]) if toc and toc["section_path"] else "Core / Builtin",
            "arity_min": nk["min"] if (nk and nk["min"] is not None) else sig.get("min_required", 0),
            "arity_max": nk["max"] if nk else None,
            "syntax_count": max(html_ar.get("syntax_count", 0), sig.get("overload_schemas", 0), 1),
            "nargout_forms": nargouts,
            "doc_flags": sig.get("flags", []),
            "doc_namevalues": sig.get("namevalues", []),
            "corpus_calls": corp.get("corpus_calls", 0),
            "corpus_flags": corp.get("observed_flags", []),
        }

    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    LEDGER_DIR.mkdir(parents=True, exist_ok=True)

    ledger_doc = {
        "schema_version": 1,
        "domain": domain,
        "reference": "MATLAB R2025b",
        "summary": {
            "total_cataloged": len(entries),
            "in_scope": in_scope_cnt,
            "out_of_scope": len(entries) - in_scope_cnt,
            "registered_in_numkit": in_nk_cnt,
            "in_scope_and_in_numkit": sum(1 for e in entries.values() if e["scope"] == "in_scope" and e["in_numkit"]),
        },
        "functions": entries,
    }

    cache_path = CACHE_DIR / f"api_recon_{domain}.json"
    cache_path.write_text(json.dumps(ledger_doc, indent=2) + "\n", encoding="utf-8")

    # Keep committed ledger compact & strictly factual (only in_scope functions + summary)
    committed_fns = {
        fn: {
            "in_numkit": e["in_numkit"],
            "section": e["section"],
            "arity": [e["arity_min"], e["arity_max"]],
            "syntax_count": e["syntax_count"],
            "nargout_forms": e["nargout_forms"],
            "flags": e["doc_flags"][:16],
            "namevalues": e["doc_namevalues"][:16],
            "corpus_calls": e["corpus_calls"],
        }
        for fn, e in entries.items()
        if e["scope"] == "in_scope"
    }
    committed_doc = {
        "schema_version": 1,
        "domain": domain,
        "reference": "MATLAB R2025b",
        "summary": ledger_doc["summary"],
        "functions": committed_fns,
    }
    ledger_path = LEDGER_DIR / f"{domain}.json"
    ledger_path.write_text(json.dumps(committed_doc, indent=2) + "\n", encoding="utf-8")

    print(f"[recon] Summary for '{domain}': {json.dumps(ledger_doc['summary'])}")
    print(f"[recon] Wrote ledger -> {ledger_path}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description="MATLAB R2025b + Corpus API Reconnaissance")
    ap.add_argument("--domain", default="core", choices=sorted(list(DOMAIN_MAP.keys()) + ["all", "toolboxes"]))
    args = ap.parse_args()
    if args.domain in ("all", "toolboxes"):
        doms = sorted(DOMAIN_MAP.keys()) if args.domain == "all" else [d for d in DOMAIN_MAP if d != "core"]
        ml_root = find_matlab_root()
        union_nk: set[str] = set()
        for d in doms:
            union_nk.update(load_numkit_inventory(d).keys())
        print(f"[recon] Batch-verifying {len(union_nk)} unique NumKit names via single MATLAB `which()` run...")
        shared_w = probe_matlab_which(ml_root, sorted(union_nk))
        for d in doms:
            build_ledger(d, shared_which=shared_w)
        return 0
    return build_ledger(args.domain)


if __name__ == "__main__":
    sys.exit(main())
