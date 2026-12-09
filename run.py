#!/usr/bin/env python3
"""
Batch conformance recorder, verifier, and micro-benchmark runner for numkit/conformance.

Usage:
    python run.py --record                          # record all snapshots via MATLAB R2025b
    python run.py --record --suite 01_syntax        # record a single suite
    python run.py --verify                          # verify numkit against committed snapshots
    python run.py --verify --engine matlab          # self-check snapshots against MATLAB
    python run.py --verify --bench                  # include kernel timing summary
"""

from __future__ import annotations

import argparse
import json
import math
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any

if sys.stdout.encoding and sys.stdout.encoding.lower() != "utf-8":
    try:
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
        sys.stderr.reconfigure(encoding="utf-8", errors="replace")
    except Exception:
        pass

ROOT = Path(__file__).resolve().parent
SUITE_ROOT = ROOT / "suite"
SNAPSHOTS_ROOT = ROOT / "snapshots"
HARNESS_ROOT = ROOT / "harness"

DEFAULT_TOL = 1e-11


@dataclass
class CaseSpec:
    case_id: str          # e.g. "01_syntax/matrix_whitespace"
    suite: str            # e.g. "01_syntax"
    name: str             # e.g. "matrix_whitespace"
    entry: Path           # path to .m or folder/main.m
    case_dir: Path | None # non-None for multi-file folder cases
    expect: str = "ok"    # "ok" | "parse-error" | "runtime-error"
    tol: float = DEFAULT_TOL
    bench: bool = False
    tags: list[str] = field(default_factory=list)


@dataclass
class CaseRun:
    status: str           # "ok" | "parse-error" | "runtime-error" | "crash"
    elapsed_ms: float = 0.0
    error: str = ""
    vars: dict[str, dict[str, Any]] = field(default_factory=dict)


def parse_directives(path: Path) -> dict[str, str]:
    info: dict[str, str] = {}
    text = path.read_text(encoding="utf-8")
    for line in text.splitlines():
        s = line.strip()
        if not s:
            continue
        if not s.startswith("%"):
            break
        m = re.match(r"^%\s*@([a-zA-Z0-9_-]+)\s*:\s*(.+)$", s)
        if m:
            info[m.group(1).lower()] = m.group(2).strip()
    return info


def discover_cases(suite_filter: str | None = None, name_filter: str | None = None) -> list[CaseSpec]:
    cases: list[CaseSpec] = []
    if not SUITE_ROOT.exists():
        return cases

    for suite_dir in sorted(p for p in SUITE_ROOT.iterdir() if p.is_dir()):
        suite_name = suite_dir.name
        if suite_filter and suite_filter not in suite_name:
            continue

        # 1. Direct .m files in suite_dir and suite_dir/negative/
        entries: list[tuple[str, Path, Path | None]] = []
        for item in sorted(suite_dir.iterdir()):
            if item.is_file() and item.suffix == ".m":
                entries.append((item.stem, item, None))
            elif item.is_dir() and item.name == "negative":
                for neg in sorted(item.glob("*.m")):
                    entries.append((f"negative/{neg.stem}", neg, None))
            elif item.is_dir() and (item / "main.m").is_file():
                entries.append((item.name, item / "main.m", item))

        for rel_name, entry_path, folder_dir in entries:
            case_id = f"{suite_name}/{rel_name}"
            if name_filter and name_filter.lower() not in case_id.lower():
                continue
            meta = parse_directives(entry_path)
            default_expect = "parse-error" if rel_name.startswith("negative/") else "ok"
            expect = meta.get("expect", default_expect).lower()
            if expect not in ("ok", "parse-error", "runtime-error"):
                raise ValueError(f"{entry_path}: unsupported @expect '{expect}'")
            tol = float(meta.get("tol", str(DEFAULT_TOL)))
            bench = meta.get("bench", "false").lower() in ("true", "1", "yes")
            tags = [t.strip() for t in meta.get("tags", "").split(",") if t.strip()]
            cases.append(
                CaseSpec(
                    case_id=case_id,
                    suite=suite_name,
                    name=rel_name,
                    entry=entry_path,
                    case_dir=folder_dir,
                    expect=expect,
                    tol=tol,
                    bench=bench,
                    tags=tags,
                )
            )
    return cases


def find_matlab_exe(explicit: str | None = None) -> str:
    if explicit:
        return explicit
    env = os.environ.get("MATLAB_EXE")
    if env:
        return env
    which = shutil.which("matlab")
    if which:
        return which
    if sys.platform == "win32":
        prog = Path(os.environ.get("ProgramFiles", r"C:\Program Files")) / "MATLAB"
        if prog.exists():
            bins = sorted(prog.glob("R*/bin/matlab.exe"), reverse=True)
            if bins:
                return str(bins[0])
    raise FileNotFoundError("MATLAB executable not found (set MATLAB_EXE or --exe)")


def find_numkit_exe(explicit: str | None = None) -> str:
    if explicit:
        return explicit
    env = os.environ.get("NUMKIT_EXE")
    if env:
        return env
    bundle = Path(os.environ.get("NUMKIT_BUNDLE_DIR", ROOT.parent / "bundle")).resolve()
    candidates = [
        bundle / "build" / "bin" / "Release" / "numkit.exe",
        bundle / "build" / "bin" / "numkit.exe",
        bundle / "build" / "bin" / "numkit",
        ROOT.parent / "numkit" / "build" / "Release" / "numkit.exe",
        ROOT.parent / "numkit" / "build" / "numkit",
    ]
    for c in candidates:
        if c.exists():
            return str(c)
    which = shutil.which("numkit")
    if which:
        return which
    raise FileNotFoundError("numkit executable not found (set NUMKIT_EXE or --exe)")


def m_quote(s: str) -> str:
    return "'" + s.replace("\\", "/").replace("'", "''") + "'"


def build_batch_driver(cases: list[CaseSpec], engine: str) -> str:
    lines: list[str] = []
    lines.append(f"addpath({m_quote(str(HARNESS_ROOT))});")
    lines.append("format long g;")

    for c in cases:
        ep = m_quote(str(c.entry))
        lines.append("clearvars;")
        lines.append(f"fprintf('__NKC_BEGIN__ %s\\n', {m_quote(c.case_id)});")

        if c.expect == "parse-error" and engine == "matlab":
            # In MATLAB, verify syntax rejection via mtree without executing side effects.
            lines.append("try")
            lines.append(f"    src__ = fileread({ep});")
            lines.append("    mt__ = mtree(src__);")
            lines.append("    if mt__.iskind('ERR')")
            lines.append("        fprintf('__NKC_PARSE_ERR__ %s\\n', 'mtree syntax error');")
            lines.append("    else")
            lines.append("        try")
            lines.append(f"            run({ep});")
            lines.append("            fprintf('__NKC_OK__\\n');")
            lines.append("        catch ME2__")
            lines.append("            msg2__ = strrep(strrep(ME2__.message, char(10), ' '), char(13), ' ');")
            lines.append("            fprintf('__NKC_ERR__ %s | %s\\n', ME2__.identifier, msg2__);")
            lines.append("        end")
            lines.append("    end")
            lines.append("catch ME__")
            lines.append("    msg__ = strrep(strrep(ME__.message, char(10), ' '), char(13), ' ');")
            lines.append("    fprintf('__NKC_PARSE_ERR__ %s\\n', msg__);")
            lines.append("end")
            lines.append(f"fprintf('__NKC_END__ %s\\n', {m_quote(c.case_id)});")
            continue

        if c.case_dir is not None:
            lines.append(f"addpath({m_quote(str(c.case_dir))});")

        lines.append("try")
        lines.append("    nk_conf_timer('start');")
        lines.append(f"    run({ep});")
        lines.append("    ms__ = nk_conf_timer('stop');")
        lines.append("    fprintf('__NKC_TIME__ %.6f\\n', ms__);")
        lines.append("    vars__ = sort(who('out_*'));")
        lines.append("    for k__ = 1:numel(vars__)")
        lines.append("        nk_conf_dump_var(vars__{k__}, eval(vars__{k__}), 0);")
        lines.append("    end")
        lines.append("    fprintf('__NKC_OK__\\n');")
        lines.append("catch ME__")
        lines.append("    msg__ = strrep(strrep(ME__.message, char(10), ' '), char(13), ' ');")
        lines.append("    fprintf('__NKC_ERR__ %s\\n', msg__);")
        lines.append("end")

        if c.case_dir is not None:
            lines.append(f"try; rmpath({m_quote(str(c.case_dir))}); catch; end")

        lines.append(f"fprintf('__NKC_END__ %s\\n', {m_quote(c.case_id)});")

    return "\n".join(lines) + "\n"


def parse_var_stream(lines: list[str], start: int) -> tuple[str, dict[str, Any], int]:
    header = lines[start].strip()
    var_name = header[len("__VAR_BEGIN__ "):].strip()
    i = start + 1
    v: dict[str, Any] = {}
    while i < len(lines):
        ln = lines[i].strip()
        if ln == "__VAR_END__":
            return var_name, v, i + 1
        if ln.startswith("CLASS "):
            v["class"] = ln[6:].strip()
            i += 1
        elif ln.startswith("SIZE "):
            parts = [int(x) for x in ln.split()[1:]]
            nd = parts[0]
            v["size"] = parts[1:1 + nd]
            i += 1
        elif ln.startswith("SPARSE "):
            v["sparse"] = bool(int(ln.split()[1]))
            i += 1
        elif ln.startswith("KIND "):
            tokens = ln.split()
            kind = tokens[1]
            v["kind"] = kind
            i += 1
            if kind == "logical":
                cnt = int(tokens[2])
                v["data"] = [bool(int(lines[i + k].strip())) for k in range(cnt)]
                i += cnt
            elif kind == "integer":
                cnt = int(tokens[2])
                # Store as string if outside 53-bit safe JS/float integer range, else int
                vals: list[int | str] = []
                for k in range(cnt):
                    iv = int(lines[i + k].strip())
                    vals.append(str(iv) if abs(iv) > (1 << 53) else iv)
                v["data"] = vals
                i += cnt
            elif kind == "float":
                cnt = int(tokens[2])
                isc = bool(int(tokens[3]))
                v["complex"] = isc
                if isc:
                    reals: list[Any] = []
                    imags: list[Any] = []
                    for k in range(cnt):
                        rp, ip = lines[i + k].strip().split()
                        reals.append(_encode_num_token(rp))
                        imags.append(_encode_num_token(ip))
                    v["real"] = reals
                    v["imag"] = imags
                else:
                    v["data"] = [_encode_num_token(lines[i + k].strip()) for k in range(cnt)]
                i += cnt
            elif kind == "char":
                cnt = int(tokens[2])
                cps = [int(lines[i + k].strip()) for k in range(cnt)]
                v["text"] = "".join(chr(c) for c in cps)
                i += cnt
            elif kind == "string":
                cnt = int(tokens[2])
                items: list[str | None] = []
                for k in range(cnt):
                    row = lines[i + k].strip()
                    if row == "MISSING":
                        items.append(None)
                    elif row.startswith("CP "):
                        parts = [int(x) for x in row.split()[1:]]
                        ncp = parts[0]
                        items.append("".join(chr(c) for c in parts[1:1 + ncp]))
                    else:
                        items.append(row)
                v["data"] = items
                i += cnt
            elif kind == "sparse_logical":
                nnz = int(tokens[2])
                trips = []
                for k in range(nnz):
                    r_s, c_s, val_s = lines[i + k].strip().split()
                    trips.append([int(r_s), int(c_s), bool(int(val_s))])
                v["triplets"] = trips
                i += nnz
            elif kind == "sparse_float":
                nnz = int(tokens[2])
                isc = bool(int(tokens[3]))
                v["complex"] = isc
                trips = []
                for k in range(nnz):
                    parts = lines[i + k].strip().split()
                    r_i, c_i = int(parts[0]), int(parts[1])
                    if isc:
                        trips.append([r_i, c_i, _encode_num_token(parts[2]), _encode_num_token(parts[3])])
                    else:
                        trips.append([r_i, c_i, _encode_num_token(parts[2])])
                v["triplets"] = trips
                i += nnz
            elif kind == "struct":
                nf = int(tokens[3])
                fields = []
                for k in range(nf):
                    fields.append(lines[i + k].strip()[len("FIELD "):])
                v["fields"] = fields
                i += nf
            elif kind in ("cell", "object", "opaque"):
                pass
        else:
            i += 1
    return var_name, v, i


def _encode_num_token(tok: str) -> float | str:
    if tok in ("NaN", "Inf", "-Inf", "-0.0"):
        return tok
    return float(tok)


def _decode_num(val: float | str) -> tuple[str, float]:
    if val == "NaN":
        return ("nan", math.nan)
    if val == "Inf":
        return ("inf", math.inf)
    if val == "-Inf":
        return ("-inf", -math.inf)
    if val == "-0.0":
        return ("-0.0", -0.0)
    return ("num", float(val))


def parse_batch_output(stdout: str) -> dict[str, CaseRun]:
    results: dict[str, CaseRun] = {}
    lines = stdout.splitlines()
    i = 0
    n = len(lines)
    while i < n:
        ln = lines[i].strip()
        if ln.startswith("__NKC_BEGIN__ "):
            cid = ln[len("__NKC_BEGIN__ "):].strip()
            run = CaseRun(status="crash")
            i += 1
            while i < n:
                cur = lines[i].strip()
                if cur == f"__NKC_END__ {cid}":
                    i += 1
                    break
                if cur.startswith("__NKC_TIME__ "):
                    run.elapsed_ms = float(cur.split()[1])
                    i += 1
                elif cur.startswith("__VAR_BEGIN__ "):
                    vname, vdict, next_i = parse_var_stream(lines, i)
                    run.vars[vname] = vdict
                    i = next_i
                elif cur == "__NKC_OK__":
                    run.status = "ok"
                    i += 1
                elif cur.startswith("__NKC_PARSE_ERR__ "):
                    run.status = "parse-error"
                    run.error = cur[len("__NKC_PARSE_ERR__ "):]
                    i += 1
                elif cur.startswith("__NKC_ERR__ "):
                    err = cur[len("__NKC_ERR__ "):]
                    # Heuristic classification for parse errors caught via run()
                    if any(k in err.lower() for k in ("parse", "syntax", "unexpected", "illegal use of reserved", "unterminated", "expected 'end'")):
                        run.status = "parse-error"
                    else:
                        run.status = "runtime-error"
                    run.error = err
                    i += 1
                else:
                    i += 1
            results[cid] = run
        else:
            i += 1
    return results


def execute_engine(cases: list[CaseSpec], engine: str, exe: str, timeout_s: int = 180) -> dict[str, CaseRun]:
    if not cases:
        return {}

    results: dict[str, CaseRun] = {}
    batch_cases: list[CaseSpec] = []
    isolated_parse_cases: list[CaseSpec] = []

    for c in cases:
        if engine == "nk" and c.expect == "parse-error":
            isolated_parse_cases.append(c)
        else:
            batch_cases.append(c)

    if batch_cases:
        driver_code = build_batch_driver(batch_cases, engine=engine)
        with tempfile.TemporaryDirectory(prefix="nk_conf_") as td:
            td_path = Path(td)
            driver_file = td_path / "nk_batch_driver.m"
            driver_file.write_text(driver_code, encoding="utf-8")

            if engine == "matlab":
                cmd = [exe, "-batch", f"run({m_quote(str(driver_file))})"]
            else:
                cmd = [exe, str(driver_file)]

            proc = subprocess.run(
                cmd,
                cwd=str(td_path),
                capture_output=True,
                text=True,
                encoding="utf-8",
                errors="replace",
                timeout=timeout_s,
            )
            parsed = parse_batch_output(proc.stdout)
            results.update(parsed)

            # Fallback one-by-one isolation if a crash killed the batch early
            missing = [c for c in batch_cases if c.case_id not in results]
            if missing and len(batch_cases) > 1:
                for mc in missing:
                    sub = execute_engine([mc], engine=engine, exe=exe, timeout_s=30)
                    if mc.case_id in sub:
                        results[mc.case_id] = sub[mc.case_id]
                    else:
                        results[mc.case_id] = CaseRun(
                            status="crash",
                            error=(proc.stderr or proc.stdout)[-400:].strip(),
                        )
            elif missing and len(batch_cases) == 1:
                mc = missing[0]
                err_tail = (proc.stderr or proc.stdout)[-400:].strip()
                results[mc.case_id] = CaseRun(status="crash", error=err_tail)

    for pc in isolated_parse_cases:
        t0 = time.perf_counter()
        proc = subprocess.run(
            [exe, str(pc.entry)],
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=15,
        )
        dt_ms = (time.perf_counter() - t0) * 1000.0
        if proc.returncode != 0:
            msg = (proc.stderr or proc.stdout).strip().splitlines()
            results[pc.case_id] = CaseRun(
                status="parse-error",
                elapsed_ms=dt_ms,
                error=msg[-1] if msg else "nonzero exit",
            )
        else:
            results[pc.case_id] = CaseRun(status="ok", elapsed_ms=dt_ms)

    return results


def compare_num(exp_val: float | str, act_val: float | str, tol: float) -> str | None:
    ek, ev = _decode_num(exp_val)
    ak, av = _decode_num(act_val)
    if ek == "nan":
        return None if ak == "nan" else f"expected NaN, got {act_val}"
    if ek in ("inf", "-inf"):
        return None if ak == ek else f"expected {exp_val}, got {act_val}"
    if ak in ("nan", "inf", "-inf"):
        return f"expected {exp_val}, got {act_val}"
    if ek == "-0.0" and tol == 0.0:
        return None if ak == "-0.0" else f"expected -0.0, got {act_val}"
    diff = abs(ev - av)
    scale = max(1.0, abs(ev), abs(av))
    if diff <= tol * scale:
        return None
    return f"expected {ev:.16g}, got {av:.16g} (diff={diff:.3e}, tol={tol:.1e})"


def compare_var(vname: str, exp: dict[str, Any], act: dict[str, Any], tol: float) -> list[str]:
    errs: list[str] = []
    if exp.get("class") != act.get("class"):
        return [f"{vname}: class mismatch (expected {exp.get('class')}, got {act.get('class')})"]
    if exp.get("size") != act.get("size"):
        return [f"{vname}: size mismatch (expected {exp.get('size')}, got {act.get('size')})"]
    if bool(exp.get("sparse", False)) != bool(act.get("sparse", False)):
        return [f"{vname}: sparse flag mismatch (expected {exp.get('sparse')}, got {act.get('sparse')})"]

    kind = exp.get("kind")
    if kind != act.get("kind"):
        return [f"{vname}: representation kind mismatch ({kind} vs {act.get('kind')})"]

    if kind in ("logical", "integer", "string"):
        if exp.get("data") != act.get("data"):
            for idx, (e_el, a_el) in enumerate(zip(exp.get("data", []), act.get("data", []))):
                if e_el != a_el:
                    errs.append(f"{vname}[{idx + 1}]: expected {e_el!r}, got {a_el!r}")
                    if len(errs) >= 3:
                        break
    elif kind == "char":
        if exp.get("text") != act.get("text"):
            errs.append(f"{vname}: char mismatch (expected {exp.get('text')!r}, got {act.get('text')!r})")
    elif kind == "float":
        if bool(exp.get("complex")) != bool(act.get("complex")):
            return [f"{vname}: complex flag mismatch (expected {exp.get('complex')}, got {act.get('complex')})"]
        if exp.get("complex"):
            for idx, (er, ei, ar, ai) in enumerate(
                zip(exp["real"], exp["imag"], act["real"], act["imag"])
            ):
                mr = compare_num(er, ar, tol)
                mi = compare_num(ei, ai, tol)
                if mr or mi:
                    errs.append(f"{vname}[{idx + 1}]: ({mr or 'real ok'}; {mi or 'imag ok'})")
                    if len(errs) >= 3:
                        break
        else:
            for idx, (ev, av) in enumerate(zip(exp["data"], act["data"])):
                m = compare_num(ev, av, tol)
                if m:
                    errs.append(f"{vname}[{idx + 1}]: {m}")
                    if len(errs) >= 3:
                        break
    elif kind == "sparse_logical":
        if exp.get("triplets") != act.get("triplets"):
            errs.append(f"{vname}: sparse logical triplets differ")
    elif kind == "sparse_float":
        if bool(exp.get("complex")) != bool(act.get("complex")):
            return [f"{vname}: sparse complex flag mismatch"]
        et = exp.get("triplets", [])
        at = act.get("triplets", [])
        if len(et) != len(at):
            return [f"{vname}: sparse nnz mismatch (expected {len(et)}, got {len(at)})"]
        isc = bool(exp.get("complex"))
        for idx, (erow, arow) in enumerate(zip(et, at)):
            if erow[:2] != arow[:2]:
                errs.append(f"{vname} nz#{idx + 1}: coords expected {erow[:2]}, got {arow[:2]}")
                break
            mr = compare_num(erow[2], arow[2], tol)
            mi = compare_num(erow[3], arow[3], tol) if isc else None
            if mr or mi:
                errs.append(f"{vname}({erow[0]},{erow[1]}): {mr or mi}")
                if len(errs) >= 3:
                    break
    elif kind == "struct":
        if exp.get("fields") != act.get("fields"):
            errs.append(f"{vname}: struct fieldnames mismatch (expected {exp.get('fields')}, got {act.get('fields')})")

    return errs


def snapshot_path_for(suite: str) -> Path:
    return SNAPSHOTS_ROOT / f"{suite}.json"


def load_snapshots() -> dict[str, dict[str, Any]]:
    merged: dict[str, dict[str, Any]] = {}
    if not SNAPSHOTS_ROOT.exists():
        return merged
    for p in sorted(SNAPSHOTS_ROOT.glob("*.json")):
        doc = json.loads(p.read_text(encoding="utf-8"))
        for cid, entry in doc.get("cases", {}).items():
            merged[cid] = entry
    return merged


def cmd_record(cases: list[CaseSpec], exe: str | None) -> int:
    matlab_exe = find_matlab_exe(exe)
    print(f"[record] Running {len(cases)} case(s) in MATLAB ({matlab_exe})...")
    t0 = time.perf_counter()
    runs = execute_engine(cases, engine="matlab", exe=matlab_exe)
    wall_s = time.perf_counter() - t0

    SNAPSHOTS_ROOT.mkdir(parents=True, exist_ok=True)
    by_suite: dict[str, dict[str, Any]] = {}
    for p in SNAPSHOTS_ROOT.glob("*.json"):
        by_suite[p.stem] = json.loads(p.read_text(encoding="utf-8")).get("cases", {})

    failures = 0
    for c in cases:
        r = runs.get(c.case_id)
        if r is None:
            print(f"  FAIL  {c.case_id}: no output from MATLAB")
            failures += 1
            continue

        if c.expect == "ok":
            if r.status != "ok":
                print(f"  FAIL  {c.case_id}: MATLAB errored ({r.status}): {r.error}")
                failures += 1
                continue
            if not r.vars:
                print(f"  FAIL  {c.case_id}: positive test produced no out_* variables")
                failures += 1
                continue
        elif c.expect == "parse-error":
            if r.status != "parse-error":
                print(f"  FAIL  {c.case_id}: expected parse-error in MATLAB, got {r.status}")
                failures += 1
                continue
        elif c.expect == "runtime-error":
            if r.status not in ("runtime-error", "parse-error"):
                print(f"  FAIL  {c.case_id}: expected runtime-error in MATLAB, got {r.status}")
                failures += 1
                continue

        by_suite.setdefault(c.suite, {})[c.case_id] = {
            "expect": c.expect,
            "tol": c.tol,
            "matlab_ms": round(r.elapsed_ms, 3),
            "vars": r.vars if c.expect == "ok" else {},
        }
        print(f"  REC   {c.case_id:<44} ({r.elapsed_ms:6.1f} ms, {len(r.vars)} var(s))")

    if failures == 0:
        for suite_name, suite_cases in sorted(by_suite.items()):
            out_file = snapshot_path_for(suite_name)
            payload = {
                "reference_engine": "MATLAB R2025b",
                "suite": suite_name,
                "cases": dict(sorted(suite_cases.items())),
            }
            out_file.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"\n[record] Recorded {len(cases)} case(s) in {wall_s:.2f}s -> {SNAPSHOTS_ROOT}")
        return 0

    print(f"\n[record] Aborted snapshot write due to {failures} MATLAB qualification failure(s).")
    return 1


def cmd_verify(cases: list[CaseSpec], engine: str, exe: str | None, show_bench: bool) -> int:
    snaps = load_snapshots()
    missing_snaps = [c.case_id for c in cases if c.case_id not in snaps]
    if missing_snaps:
        print(f"[verify] Missing snapshots for {len(missing_snaps)} case(s): {missing_snaps[:5]}")
        print("         Run `python run.py --record` first.")
        return 2

    resolved_exe = find_matlab_exe(exe) if engine == "matlab" else find_numkit_exe(exe)
    print(f"[verify] Running {len(cases)} case(s) on {engine} ({resolved_exe})...")
    t0 = time.perf_counter()
    runs = execute_engine(cases, engine=engine, exe=resolved_exe)
    wall_s = time.perf_counter() - t0

    passed = 0
    failed = 0
    bench_rows: list[tuple[str, float, float]] = []

    for c in cases:
        snap = snaps[c.case_id]
        r = runs.get(c.case_id)
        if r is None:
            print(f"  FAIL  {c.case_id}: no output produced")
            failed += 1
            continue

        exp_status = snap["expect"]
        if exp_status == "parse-error":
            if r.status in ("parse-error", "runtime-error", "crash") and r.status != "ok":
                passed += 1
                print(f"  PASS  {c.case_id:<44} (rejected as expected)")
            else:
                failed += 1
                print(f"  FAIL  {c.case_id:<44} (expected syntax rejection, but succeeded)")
            continue

        if exp_status == "runtime-error":
            if r.status == "runtime-error":
                passed += 1
                print(f"  PASS  {c.case_id:<44} (runtime-error as expected)")
            else:
                failed += 1
                print(f"  FAIL  {c.case_id:<44} (expected runtime-error, got {r.status}: {r.error})")
            continue

        # Positive case
        if r.status != "ok":
            failed += 1
            print(f"  FAIL  {c.case_id:<44} ({r.status}: {r.error})")
            continue

        exp_vars: dict[str, dict[str, Any]] = snap.get("vars", {})
        diffs: list[str] = []
        for vname, ev in exp_vars.items():
            if vname not in r.vars:
                diffs.append(f"missing variable '{vname}'")
                continue
            diffs.extend(compare_var(vname, ev, r.vars[vname], tol=c.tol))

        extra = sorted(set(r.vars.keys()) - set(exp_vars.keys()))
        if extra:
            diffs.append(f"unexpected extra out_* variables: {extra}")

        if diffs:
            failed += 1
            print(f"  FAIL  {c.case_id:<44} ({diffs[0]})")
            for extra_d in diffs[1:4]:
                print(f"        -> {extra_d}")
        else:
            passed += 1
            print(f"  PASS  {c.case_id:<44} ({r.elapsed_ms:6.2f} ms)")
            if c.bench:
                bench_rows.append((c.case_id, snap.get("matlab_ms", 0.0), r.elapsed_ms))

    print(f"\n[verify] {passed}/{len(cases)} passed, {failed} failed in {wall_s:.2f}s.")

    if show_bench and bench_rows:
        print("\nKernel Timing Summary (single-run in-process ms):")
        print(f"  {'Case':<42} {'MATLAB ms':>10} {engine + ' ms':>10}")
        print("  " + "-" * 64)
        for cid, m_ms, e_ms in bench_rows:
            print(f"  {cid:<42} {m_ms:10.2f} {e_ms:10.2f}")

    return 0 if failed == 0 else 1


def main() -> int:
    ap = argparse.ArgumentParser(description="NumKit Core Conformance Suite Runner")
    mode = ap.add_mutually_exclusive_group(required=True)
    mode.add_argument("--record", action="store_true", help="Record ground-truth snapshots with MATLAB")
    mode.add_argument("--verify", action="store_true", help="Verify engine against committed snapshots")
    mode.add_argument("--list", action="store_true", help="List discovered conformance test cases")
    ap.add_argument("--suite", help="Substring filter on suite folder (e.g. 01_syntax)")
    ap.add_argument("--filter", help="Substring filter on case id")
    ap.add_argument("--engine", choices=("nk", "matlab"), default="nk", help="Target engine for --verify")
    ap.add_argument("--exe", help="Explicit path to engine executable")
    ap.add_argument("--bench", action="store_true", help="Print timing table for @bench: true cases")
    args = ap.parse_args()

    cases = discover_cases(suite_filter=args.suite, name_filter=args.filter)
    if not cases:
        print("No conformance cases matched.")
        return 1

    if args.list:
        for c in cases:
            kind = "dir" if c.case_dir else "file"
            print(f"{c.case_id:<46} [{c.expect:<13}] ({kind}, tol={c.tol:.0e})")
        print(f"\nTotal: {len(cases)} case(s).")
        return 0

    if args.record:
        return cmd_record(cases, exe=args.exe)
    return cmd_verify(cases, engine=args.engine, exe=args.exe, show_bench=args.bench)


if __name__ == "__main__":
    sys.exit(main())
