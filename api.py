#!/usr/bin/env python3
"""
Multi-domain 5-Axis API Conformance Recorder, Verifier & Ledger Scorecard (`api.py`).

Executes isolated per-signature API probe scripts under `api/suites/<domain>/*.m`,
records ground-truth snapshots from MATLAB R2025b into `api/snapshots/<domain>/<module>.json`,
verifies `numkit` (without stopping on individual unsupported overloads), and computes
coverage against the canonical R2025b API ledger (`api/ledger/<domain>.json`).

Axes:
  A : Positional overloads, placeholders (`[]`), `dim`, `dim > ndims`, `vecdim`, `'all'`
  B : String/char flags, `"string"` scalar & mixed-case flags, `Name-Value` & `Name=Value`
  C : Multi-output arity forms (`nargout = 0, 1, 2, ..., K`)
  D : Input shape & type polymorphism (`1xN` vs `Nx1`, `0x0`/`0x3`, `single`, `complex`, `sparse`, `int*`, `logical`, `NaN`)
  E : Negative API contract / error parity (too few/many inputs, too many outputs, bad dim/flag)

Usage:
    python api.py --record                          # record all core API snapshots via MATLAB R2025b
    python api.py --record --module datafun         # record matching module(s)
    python api.py --verify                          # verify numkit against API snapshots + scorecard
    python api.py --verify --engine matlab          # self-verify snapshots on MATLAB R2025b
    python api.py --coverage                        # print Ledger coverage scorecard offline
    python api.py --verify --markdown API_REPORT.md # write detailed Markdown scorecard
"""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
import tempfile
import time
from collections import Counter
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any

from run import (
    HARNESS_ROOT,
    compare_var,
    find_matlab_exe,
    find_numkit_exe,
    m_quote,
    parse_var_stream,
)

if sys.stdout.encoding and sys.stdout.encoding.lower() != "utf-8":
    try:
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
        sys.stderr.reconfigure(encoding="utf-8", errors="replace")
    except Exception:
        pass

ROOT = Path(__file__).resolve().parent
API_ROOT = ROOT / "api"
API_HARNESS = API_ROOT / "harness"
API_SUITES = API_ROOT / "suites"
API_SNAPSHOTS = API_ROOT / "snapshots"
API_LEDGER = API_ROOT / "ledger"

ALL_DOMAINS = (
    "core",
    "signal",
    "stats",
    "image",
    "comm",
    "control",
    "wavelet",
    "audio",
    "optim",
    "cas",
)
TOOLBOX_DOMAINS = ALL_DOMAINS[1:]

AXIS_NAMES = {
    "A": "Overloads & Dims",
    "B": "Flags, String & NV",
    "C": "Output Arities (nargout)",
    "D": "Type & Shape Polymorphism",
    "E": "Negative Error Parity",
}


def resolve_domains(domain_arg: str) -> list[str]:
    if domain_arg == "all":
        return list(ALL_DOMAINS)
    if domain_arg == "toolboxes":
        return list(TOOLBOX_DOMAINS)
    return [domain_arg]


@dataclass
class ProbeOutcome:
    key: str            # "fn|axis|probe_id"
    fn: str
    axis: str
    probe_id: str
    nout: int
    tol: float
    expect: str         # "ok" | "error"
    status: str         # "ok" | "error" | "unexpected_ok" | "expected_error" | "crash"
    error_msg: str = ""
    vars: dict[str, dict[str, Any]] = field(default_factory=dict)


def discover_modules(domain: str, mod_filter: str | None = None) -> list[Path]:
    dom_dir = API_SUITES / domain
    if not dom_dir.exists():
        return []
    mods = sorted(dom_dir.glob("*.m"))
    if mod_filter:
        mods = [m for m in mods if mod_filter.lower() in m.stem.lower()]
    return mods


def build_api_driver(modules: list[Path]) -> str:
    lines = [
        f"addpath({m_quote(str(HARNESS_ROOT))});",
        f"addpath({m_quote(str(API_HARNESS))});",
        "format long g;",
    ]
    for mod in modules:
        lines.append("clearvars;")
        lines.append(f"fprintf('__NKAMOD_BEGIN__ %s\\n', {m_quote(mod.stem)});")
        lines.append("try")
        lines.append(f"    run({m_quote(str(mod))});")
        lines.append("    fprintf('__NKAMOD_OK__\\n');")
        lines.append("catch ME_MOD__")
        lines.append("    msg__ = strrep(strrep(ME_MOD__.message, char(10), ' '), char(13), ' ');")
        lines.append("    fprintf('__NKAMOD_ERR__ %s\\n', msg__);")
        lines.append("end")
        lines.append(f"fprintf('__NKAMOD_END__ %s\\n', {m_quote(mod.stem)});")
    return "\n".join(lines) + "\n"


def parse_api_output(stdout: str) -> tuple[dict[str, list[ProbeOutcome]], dict[str, str]]:
    by_mod: dict[str, list[ProbeOutcome]] = {}
    mod_errors: dict[str, str] = {}
    lines = stdout.splitlines()
    i = 0
    n = len(lines)
    cur_mod = "_unknown"

    while i < n:
        ln = lines[i].strip()
        if ln.startswith("__NKAMOD_BEGIN__ "):
            cur_mod = ln[len("__NKAMOD_BEGIN__ "):].strip()
            by_mod.setdefault(cur_mod, [])
            i += 1
        elif ln.startswith("__NKAMOD_ERR__ "):
            mod_errors[cur_mod] = ln[len("__NKAMOD_ERR__ "):].strip()
            i += 1
        elif ln.startswith("__NKA_BEGIN__ "):
            parts = ln.split()
            key = parts[1]
            nout = int(parts[2])
            tol = float(parts[3])
            fn, axis, pid = (key.split("|", 2) + ["?", "?"])[:3]
            out = ProbeOutcome(
                key=key,
                fn=fn,
                axis=axis,
                probe_id=pid,
                nout=nout,
                tol=tol,
                expect="error" if axis == "E" else "ok",
                status="crash",
            )
            i += 1
            while i < n:
                cur = lines[i].strip()
                if cur == "__NKA_END__":
                    i += 1
                    break
                if cur.startswith("__VAR_BEGIN__ "):
                    vname, vdict, next_i = parse_var_stream(lines, i)
                    out.vars[vname] = vdict
                    i = next_i
                elif cur == "__NKA_OK__":
                    out.expect = "ok"
                    out.status = "ok"
                    i += 1
                elif cur.startswith("__NKA_ERR__ "):
                    out.expect = "ok"
                    out.status = "error"
                    out.error_msg = cur[len("__NKA_ERR__ "):]
                    i += 1
                elif cur.startswith("__NKA_EXPECTED_ERR__ "):
                    out.expect = "error"
                    out.status = "expected_error"
                    out.error_msg = cur[len("__NKA_EXPECTED_ERR__ "):]
                    i += 1
                elif cur == "__NKA_UNEXPECTED_OK__":
                    out.expect = "error"
                    out.status = "unexpected_ok"
                    i += 1
                else:
                    i += 1
            by_mod.setdefault(cur_mod, []).append(out)
        else:
            i += 1
    return by_mod, mod_errors


def split_module_for_fallback(mod: Path) -> tuple[list[str], list[str], list[str]]:
    """Split an API module into (setup_lines, individual_probe_stmts, local_fn_lines)
    so a single unparseable probe line cannot take down the other ~200 probes."""
    setup: list[str] = []
    probes: list[str] = []
    local_fns: list[str] = []

    lines = mod.read_text(encoding="utf-8").splitlines()
    in_local_fns = False
    i = 0
    while i < len(lines):
        s = lines[i].strip()
        if not in_local_fns and (s.startswith("function ") or s.startswith("function[")):
            in_local_fns = True
        if in_local_fns:
            local_fns.append(lines[i])
            i += 1
            continue
        if s.startswith("nk_probe(") or s.startswith("nk_probe_err("):
            stmt_lines = [lines[i]]
            while stmt_lines[-1].rstrip().endswith("...") and (i + 1) < len(lines):
                i += 1
                stmt_lines.append(lines[i])
            probes.append("\n".join(stmt_lines))
        elif s and not s.startswith("%"):
            setup.append(lines[i])
        i += 1
    return setup, probes, local_fns


def isolate_failed_module(mod: Path, engine: str, exe: str) -> list[ProbeOutcome]:
    """Recover maximum probe results from a module that failed whole-file parse/run."""
    setup, probes, local_fns = split_module_for_fallback(mod)
    if not probes:
        return []

    recovered: dict[str, ProbeOutcome] = {}
    chunk_size = 16
    chunks = [probes[i:i + chunk_size] for i in range(0, len(probes), chunk_size)]

    with tempfile.TemporaryDirectory(prefix="nk_api_iso_") as td:
        td_p = Path(td)

        def run_slice(sub_probes: list[str], tag: str) -> tuple[list[ProbeOutcome], bool]:
            script_path = td_p / f"iso_{tag}.m"
            body = "\n".join(setup + sub_probes + ([""] + local_fns if local_fns else [])) + "\n"
            script_path.write_text(body, encoding="utf-8")
            drv = td_p / f"drv_{tag}.m"
            drv.write_text(build_api_driver([script_path]), encoding="utf-8")
            cmd = [exe, "-batch", f"run({m_quote(str(drv))})"] if engine == "matlab" else [exe, str(drv)]
            proc = subprocess.run(cmd, cwd=td, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=45)
            bm, me = parse_api_output(proc.stdout)
            got = bm.get(script_path.stem, [])
            ok = (script_path.stem not in me) and (len(got) == len(sub_probes))
            return got, ok

        for ci, ch in enumerate(chunks):
            got, ok = run_slice(ch, f"c{ci}")
            for p in got:
                recovered[p.key] = p
            if not ok and len(ch) > 1:
                for pi, single_p in enumerate(ch):
                    sgot, _ = run_slice([single_p], f"c{ci}_p{pi}")
                    for p in sgot:
                        recovered[p.key] = p

    return list(recovered.values())


def run_api_modules(modules: list[Path], engine: str, exe: str, timeout_s: int = 300) -> tuple[dict[str, list[ProbeOutcome]], dict[str, str], float]:
    driver = build_api_driver(modules)
    with tempfile.TemporaryDirectory(prefix="nk_api_") as td:
        driver_file = Path(td) / "nk_api_batch.m"
        driver_file.write_text(driver, encoding="utf-8")
        if engine == "matlab":
            cmd = [exe, "-batch", f"run({m_quote(str(driver_file))})"]
        else:
            cmd = [exe, str(driver_file)]
        t0 = time.perf_counter()
        proc = subprocess.run(
            cmd,
            cwd=td,
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=timeout_s,
        )
        wall_s = time.perf_counter() - t0

    by_mod, mod_errors = parse_api_output(proc.stdout)
    # Isolate any module that crashed the process before completing
    missing = [m for m in modules if m.stem not in by_mod]
    if missing and len(modules) > 1:
        for mm in missing:
            sub_mod, sub_err, _ = run_api_modules([mm], engine=engine, exe=exe, timeout_s=60)
            by_mod.update(sub_mod)
            mod_errors.update(sub_err)
    elif missing and len(modules) == 1:
        tail = (proc.stderr or proc.stdout)[-400:].strip()
        mod_errors[missing[0].stem] = f"process crash: {tail}"
        by_mod.setdefault(missing[0].stem, [])

    # Per-probe chunked fallback when a whole module failed to parse/compile in target engine
    if engine != "matlab" and mod_errors:
        mod_by_stem = {m.stem: m for m in modules}
        for mstem in list(mod_errors.keys()):
            if mstem in mod_by_stem:
                rec = isolate_failed_module(mod_by_stem[mstem], engine=engine, exe=exe)
                if rec:
                    existing = {p.key: p for p in by_mod.get(mstem, [])}
                    for p in rec:
                        existing[p.key] = p
                    by_mod[mstem] = list(existing.values())

    return by_mod, mod_errors, wall_s


def load_domain_snapshots(domain: str, mod_filter: str | None = None) -> dict[str, dict[str, Any]]:
    snap_dir = API_SNAPSHOTS / domain
    out: dict[str, dict[str, Any]] = {}
    if not snap_dir.exists():
        return out
    for p in sorted(snap_dir.glob("*.json")):
        if mod_filter and mod_filter.lower() not in p.stem.lower():
            continue
        out[p.stem] = json.loads(p.read_text(encoding="utf-8"))
    return out


def load_ledger(domain: str) -> dict[str, Any]:
    p = API_LEDGER / f"{domain}.json"
    if not p.exists():
        return {"summary": {}, "functions": {}}
    return json.loads(p.read_text(encoding="utf-8"))


def print_ledger_coverage(domain: str, snaps: dict[str, dict[str, Any]]) -> dict[str, int]:
    ledger = load_ledger(domain)
    lfns: dict[str, Any] = ledger.get("functions", {})
    tested_fns: Counter[str] = Counter()
    axis_counts: Counter[str] = Counter()
    multi_out_fns: set[str] = set()

    for doc in snaps.values():
        for key, item in doc.get("probes", {}).items():
            fn = item["fn"]
            ax = item["axis"]
            tested_fns[fn] += 1
            axis_counts[ax] += 1
            if item.get("nout", 1) >= 2:
                multi_out_fns.add(fn)

    nk_core_fns = {fn for fn, info in lfns.items() if info.get("in_numkit")}
    high_freq_fns = {fn for fn, info in lfns.items() if info.get("corpus_calls", 0) >= 5 and info.get("in_numkit")}
    covered_nk = len(set(tested_fns.keys()) & nk_core_fns)
    covered_hf = len(set(tested_fns.keys()) & high_freq_fns)

    total_probes = sum(tested_fns.values())
    print(f"\n=== API Conformance Suite Ledger Coverage ({domain}) ===")
    print(f"  Modules snapshotted          : {len(snaps)}")
    print(f"  Distinct functions probed    : {len(tested_fns)}")
    print(f"  Total isolated API probes    : {total_probes}")
    print(f"  Functions w/ multi-nargout   : {len(multi_out_fns)}")
    if nk_core_fns:
        print(f"  NumKit registered coverage   : {covered_nk}/{len(nk_core_fns)} ({100.0 * covered_nk / len(nk_core_fns):.1f}%)")
    if high_freq_fns:
        print(f"  Corpus-active fn coverage    : {covered_hf}/{len(high_freq_fns)} ({100.0 * covered_hf / len(high_freq_fns):.1f}%)")
    print("  Probes by 5-Axis Dimension:")
    for ax in ("A", "B", "C", "D", "E"):
        print(f"    Axis {ax} ({AXIS_NAMES[ax]:<25}): {axis_counts[ax]:5d}")
    return {
        "modules": len(snaps),
        "distinct_fns": len(tested_fns),
        "probes": total_probes,
        "multi_out_fns": len(multi_out_fns),
        "covered_nk": covered_nk,
        "total_nk": len(nk_core_fns),
        **{f"ax_{ax}": axis_counts[ax] for ax in ("A", "B", "C", "D", "E")},
    }


def cmd_record(domain: str, mod_filter: str | None, exe: str | None) -> int:
    modules = discover_modules(domain, mod_filter)
    if not modules:
        print(f"[api:record] No probe modules found under {API_SUITES / domain}")
        return 1

    matlab_exe = find_matlab_exe(exe)
    print(f"[api:record] Running {len(modules)} API module(s) in MATLAB ({matlab_exe})...")
    by_mod, mod_errors, wall_s = run_api_modules(modules, engine="matlab", exe=matlab_exe)

    snap_dir = API_SNAPSHOTS / domain
    snap_dir.mkdir(parents=True, exist_ok=True)

    failures = 0
    total_probes = 0

    for mod in modules:
        mname = mod.stem
        if mname in mod_errors:
            print(f"  FAIL  [{mname}] module runtime error: {mod_errors[mname]}")
            failures += 1
            continue

        probes = by_mod.get(mname, [])
        if not probes:
            print(f"  FAIL  [{mname}] produced 0 probes")
            failures += 1
            continue

        seen_keys: set[str] = set()
        mod_bad = 0
        serialized_probes: dict[str, Any] = {}

        for p in probes:
            if p.key in seen_keys:
                print(f"  FAIL  [{mname}] duplicate probe key '{p.key}'")
                mod_bad += 1
                continue
            seen_keys.add(p.key)

            if p.expect == "ok" and p.status != "ok":
                print(f"  FAIL  [{mname}] {p.key}: MATLAB errored: {p.error_msg}")
                mod_bad += 1
                continue
            if p.expect == "error" and p.status != "expected_error":
                print(f"  FAIL  [{mname}] {p.key}: expected MATLAB to throw error, but it succeeded!")
                mod_bad += 1
                continue

            serialized_probes[p.key] = {
                "fn": p.fn,
                "axis": p.axis,
                "probe_id": p.probe_id,
                "nout": p.nout,
                "tol": p.tol,
                "expect": p.expect,
                "vars": p.vars if p.expect == "ok" else {},
            }

        if mod_bad > 0:
            failures += mod_bad
            continue

        total_probes += len(serialized_probes)
        fn_cnt = len({v["fn"] for v in serialized_probes.values()})
        out_path = snap_dir / f"{mname}.json"
        doc = {
            "schema_version": 1,
            "reference_engine": "MATLAB R2025b",
            "domain": domain,
            "module": mname,
            "probes": serialized_probes,
        }
        out_path.write_text(json.dumps(doc, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"  REC   {mname:<34} ({fn_cnt:3d} fn(s), {len(serialized_probes):4d} probe(s))")

    if failures:
        print(f"\n[api:record] Completed with {failures} qualification failure(s) in {wall_s:.2f}s.")
        return 1

    print(f"\n[api:record] Recorded {total_probes} isolated API probe(s) across {len(modules)} module(s) in {wall_s:.2f}s.")
    all_snaps = load_domain_snapshots(domain)
    print_ledger_coverage(domain, all_snaps)
    return 0


def cmd_verify(
    domain: str,
    mod_filter: str | None,
    fn_filter: str | None,
    engine: str,
    exe: str | None,
    markdown_out: str | None,
) -> int:
    modules = discover_modules(domain, mod_filter)
    snaps = load_domain_snapshots(domain, mod_filter)
    if not modules or not snaps:
        print(f"[api:verify] Missing modules or snapshots for domain '{domain}'. Run `--record` first.")
        return 2

    resolved_exe = find_matlab_exe(exe) if engine == "matlab" else find_numkit_exe(exe)
    print(f"[api:verify] Running {len(modules)} API module(s) on {engine} ({resolved_exe})...")
    by_mod, mod_errors, wall_s = run_api_modules(modules, engine=engine, exe=resolved_exe)

    axis_pass: Counter[str] = Counter()
    axis_tot: Counter[str] = Counter()
    fn_pass: Counter[str] = Counter()
    fn_tot: Counter[str] = Counter()
    failures_detail: list[tuple[str, str, str]] = []

    print(f"\n  {'Module':<34} {'Probes':>10} {'Rate':>8}  {'Functions':>10}")
    print("  " + "-" * 68)

    md_mod_rows: list[str] = []

    for mod in modules:
        mname = mod.stem
        snap_doc = snaps.get(mname)
        if not snap_doc:
            continue
        exp_probes: dict[str, Any] = snap_doc.get("probes", {})
        act_map = {p.key: p for p in by_mod.get(mname, [])}

        m_pass = 0
        m_tot = 0
        m_fns: set[str] = set()
        m_fns_ok: set[str] = set()

        for key, exp in exp_probes.items():
            fn = exp["fn"]
            if fn_filter and fn_filter.lower() != fn.lower():
                continue
            ax = exp["axis"]
            m_tot += 1
            axis_tot[ax] += 1
            fn_tot[fn] += 1
            m_fns.add(fn)

            act = act_map.get(key)
            if act is None:
                reason = mod_errors.get(mname, "probe did not execute")
                failures_detail.append((mname, key, reason))
                continue

            if exp["expect"] == "error":
                if act.status in ("expected_error", "error"):
                    m_pass += 1
                    axis_pass[ax] += 1
                    fn_pass[fn] += 1
                else:
                    failures_detail.append((mname, key, "expected error throw, but call succeeded"))
                continue

            # Positive probe
            if act.status != "ok":
                failures_detail.append((mname, key, f"threw error: {act.error_msg[:120]}"))
                continue

            diffs: list[str] = []
            for vname, ev in exp.get("vars", {}).items():
                if vname not in act.vars:
                    diffs.append(f"missing output {vname}")
                else:
                    diffs.extend(compare_var(vname, ev, act.vars[vname], tol=float(exp.get("tol", 1e-11))))

            if diffs:
                failures_detail.append((mname, key, diffs[0]))
            else:
                m_pass += 1
                axis_pass[ax] += 1
                fn_pass[fn] += 1

        if m_tot == 0:
            continue
        for fn in m_fns:
            if fn_pass[fn] == fn_tot[fn]:
                m_fns_ok.add(fn)
        rate = 100.0 * m_pass / m_tot
        print(f"  {mname:<34} {f'{m_pass}/{m_tot}':>10} {rate:7.1f}%  {f'{len(m_fns_ok)}/{len(m_fns)}':>10}")
        md_mod_rows.append(f"| `{mname}` | {m_pass}/{m_tot} | **{rate:.1f}%** | {len(m_fns_ok)}/{len(m_fns)} |")

    tot_p = sum(axis_pass.values())
    tot_n = sum(axis_tot.values())
    full_fns = sum(1 for fn, tot in fn_tot.items() if fn_pass[fn] == tot)
    tot_fns = len(fn_tot)
    overall_pct = (100.0 * tot_p / tot_n) if tot_n else 0.0

    print("  " + "-" * 68)
    print(f"  {'TOTAL':<34} {f'{tot_p}/{tot_n}':>10} {overall_pct:7.1f}%  {f'{full_fns}/{tot_fns}':>10}  ({wall_s:.2f}s)")

    print("\n  5-Axis API Conformance Breakdown:")
    for ax in ("A", "B", "C", "D", "E"):
        ap_c, at_c = axis_pass[ax], axis_tot[ax]
        pct = (100.0 * ap_c / at_c) if at_c else 0.0
        print(f"    Axis {ax} ({AXIS_NAMES[ax]:<25}): {ap_c:4d}/{at_c:<4d} ({pct:5.1f}%)")

    if failures_detail:
        print(f"\n  First {min(25, len(failures_detail))} Divergent API Probe(s) (of {len(failures_detail)}):")
        for mname, key, reason in failures_detail[:25]:
            print(f"    FAIL [{mname}] {key:<42} -> {reason}")

    if markdown_out:
        md = [
            f"# 5-Axis API Conformance Report (`{engine}` vs `MATLAB R2025b`, domain=`{domain}`)",
            "",
            f"- **Overall Probe Conformance:** **{tot_p}/{tot_n} ({overall_pct:.1f}%)**",
            f"- **100%-Conformant Functions:** **{full_fns}/{tot_fns}**",
            f"- **Execution Time:** `{wall_s:.2f}s`",
            "",
            "## 5-Axis Breakdown",
            "",
            "| Axis | Dimension | Passed / Total | Rate |",
            "|---|---|---:|---:|",
        ]
        for ax in ("A", "B", "C", "D", "E"):
            ap_c, at_c = axis_pass[ax], axis_tot[ax]
            pct = (100.0 * ap_c / at_c) if at_c else 0.0
            md.append(f"| `{ax}` | {AXIS_NAMES[ax]} | {ap_c}/{at_c} | **{pct:.1f}%** |")
        md.extend([
            "",
            "## Module Breakdown",
            "",
            "| Module | Probes | Conformance | 100%-OK Functions |",
            "|---|---:|---:|---:|",
            *md_mod_rows,
        ])
        if failures_detail:
            md.extend(["", "## Divergent Probes (Top 100)", "", "| Module | Probe (`fn|axis|id`) | Divergence |", "|---|---|---|"])
            for mname, key, reason in failures_detail[:100]:
                safe_r = reason.replace("|", "\\|")
                safe_k = key.replace("|", " · ")
                md.append(f"| `{mname}` | `{safe_k}` | {safe_r} |")
        Path(markdown_out).write_text("\n".join(md) + "\n", encoding="utf-8")
        print(f"\n[api:verify] Wrote Markdown report -> {markdown_out}")

    return 0 if tot_p == tot_n else 1


def main() -> int:
    ap = argparse.ArgumentParser(description="NumKit 5-Axis API Conformance Runner")
    mode = ap.add_mutually_exclusive_group(required=True)
    mode.add_argument("--record", action="store_true", help="Record ground-truth API snapshots in MATLAB R2025b")
    mode.add_argument("--verify", action="store_true", help="Verify engine against recorded API snapshots")
    mode.add_argument("--coverage", action="store_true", help="Show Ledger coverage scorecard offline")
    ap.add_argument(
        "--domain",
        default="core",
        help="API domain: core, signal, stats, image, comm, control, wavelet, audio, optim, cas, toolboxes, or all (default: core)",
    )
    ap.add_argument("--module", help="Substring filter on API module name")
    ap.add_argument("--fn", help="Exact function name filter during --verify")
    ap.add_argument("--engine", choices=("nk", "matlab"), default="nk", help="Target engine for --verify")
    ap.add_argument("--exe", help="Explicit engine executable path")
    ap.add_argument("--markdown", help="Export detailed API conformance report to Markdown")
    args = ap.parse_args()

    domains = resolve_domains(args.domain)

    if args.coverage:
        agg: Counter[str] = Counter()
        for dom in domains:
            snaps = load_domain_snapshots(dom, args.module)
            if not snaps and len(domains) > 1:
                continue
            stats = print_ledger_coverage(dom, snaps)
            for k, v in stats.items():
                agg[k] += v
        if len(domains) > 1:
            print(f"\n=== AGGREGATE API Ledger Coverage ({args.domain}: {len(domains)} domains) ===")
            print(f"  Total modules snapshotted    : {agg['modules']}")
            print(f"  Sum of domain functions      : {agg['distinct_fns']}")
            print(f"  Total isolated API probes    : {agg['probes']}")
            if agg["total_nk"]:
                print(
                    f"  Aggregate NumKit coverage    : {agg['covered_nk']}/{agg['total_nk']} "
                    f"({100.0 * agg['covered_nk'] / agg['total_nk']:.1f}%)"
                )
            for ax in ("A", "B", "C", "D", "E"):
                print(f"    Axis {ax} ({AXIS_NAMES[ax]:<25}): {agg[f'ax_{ax}']:5d}")
        return 0

    rc = 0
    for dom in domains:
        if len(domains) > 1:
            print(f"\n{'=' * 74}\n  DOMAIN: {dom}\n{'=' * 74}")
        if args.record:
            sub_rc = cmd_record(dom, args.module, args.exe)
        else:
            md_out = None
            if args.markdown:
                if len(domains) == 1:
                    md_out = args.markdown
                else:
                    p = Path(args.markdown)
                    md_out = str(p.with_name(f"{p.stem}_{dom}{p.suffix}"))
            sub_rc = cmd_verify(dom, args.module, args.fn, args.engine, args.exe, md_out)
        if sub_rc != 0:
            rc = sub_rc
    return rc


if __name__ == "__main__":
    sys.exit(main())
