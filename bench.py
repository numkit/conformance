#!/usr/bin/env python3
"""
Multi-size atomic core performance benchmark runner & comparator for numkit/conformance.

Evaluates 42 isolated core operations across 7 subsystems and 3 problem/matrix
size tiers (S / M / L -> 126 data points) in a single warmed-up process via
`bench/core_perf.m`, with automatic per-point iteration calibration, noise
spread tracking, anti-DCE checksum verification, and Markdown report export.

Usage:
    python bench.py --record-baseline                    # record MATLAB R2025b baseline
    python bench.py                                      # benchmark numkit vs MATLAB baseline
    python bench.py --engine matlab                      # self-check MATLAB vs baseline
    python bench.py --filter linalg_dense                # run only dense linalg benchmarks
    python bench.py --filter svd --tiers S,L             # run only svd at Small & Large sizes
    python bench.py --markdown PERF_REPORT.md            # export comparison table to Markdown
    python bench.py --save nk_after.json                 # save run results to JSON
    python bench.py --compare before.json after.json     # offline A/B diff of two runs
"""

from __future__ import annotations

import argparse
import json
import math
import platform
import subprocess
import sys
import tempfile
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from run import find_matlab_exe, find_numkit_exe, m_quote

if sys.stdout.encoding and sys.stdout.encoding.lower() != "utf-8":
    try:
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
        sys.stderr.reconfigure(encoding="utf-8", errors="replace")
    except Exception:
        pass

ROOT = Path(__file__).resolve().parent
BENCH_DIR = ROOT / "bench"
BENCHMARKS_DIR = ROOT / "benchmarks"
DEFAULT_BASELINE_CORE = BENCHMARKS_DIR / "matlab_r2025b.json"
DEFAULT_BASELINE_TOOLBOXES = BENCHMARKS_DIR / "matlab_r2025b_toolboxes.json"

SUITE_SCRIPTS = {
    "core": ("core_perf", DEFAULT_BASELINE_CORE),
    "toolboxes": ("toolbox_perf", DEFAULT_BASELINE_TOOLBOXES),
}

TIERS = ("S", "M", "L")
CHK_TOL = 1e-6
NOISE_SPREAD_PCT = 15.0


def parse_tiers(spec: str) -> tuple[list[bool], list[str]]:
    wanted = [t.strip().upper() for t in spec.split(",") if t.strip()]
    for w in wanted:
        if w not in TIERS:
            raise ValueError(f"Unknown tier '{w}' (expected subset of S,M,L)")
    mask = [t in wanted for t in TIERS]
    return mask, [t for t in TIERS if t in wanted]


def run_perf_script(
    engine: str,
    exe: str,
    filter_sub: str,
    tier_mask: list[bool],
    suite: str = "core",
    timeout_s: int = 480,
) -> tuple[dict[str, dict[str, Any]], float]:
    mask_lit = "[" + ", ".join("true" if b else "false" for b in tier_mask) + "]"
    script_names = ["core_perf", "toolbox_perf"] if suite == "all" else [SUITE_SCRIPTS[suite][0]]
    driver_lines = [f"addpath({m_quote(str(BENCH_DIR))});"]
    for sname in script_names:
        driver_lines.append(f"{sname}({m_quote(filter_sub)}, {mask_lit});")
    driver_src = "\n".join(driver_lines) + "\n"

    with tempfile.TemporaryDirectory(prefix="nk_perf_") as td:
        driver_path = Path(td) / "nk_perf_driver.m"
        driver_path.write_text(driver_src, encoding="utf-8")

        if engine == "matlab":
            cmd = [exe, "-batch", f"run({m_quote(str(driver_path))})"]
        else:
            cmd = [exe, str(driver_path)]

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

    if proc.returncode != 0:
        tail = (proc.stderr or proc.stdout)[-800:].strip()
        raise RuntimeError(f"{engine} exited with code {proc.returncode}:\n{tail}")

    ops: dict[str, dict[str, Any]] = {}
    for raw in proc.stdout.splitlines():
        ln = raw.strip()
        if not ln.startswith("__NKP_ROW__ "):
            continue
        parts = ln.split()
        # __NKP_ROW__ <cat> <op> <tier> <shape> <iters> <med_ms> <min_ms> <spread_pct> <chk>
        _, cat, op, tier, shape_desc, iters_s, med_s, min_s, spread_s, chk_s = parts[:10]
        key = f"{cat}/{op}"
        entry = ops.setdefault(key, {"category": cat, "op": op, "tiers": {}})
        entry["tiers"][tier] = {
            "shape": shape_desc,
            "iters": int(iters_s),
            "median_ms": round(float(med_s), 6),
            "min_ms": round(float(min_s), 6),
            "spread_pct": round(float(spread_s), 2),
            "checksum": float("nan") if chk_s == "NaN" else float(chk_s),
        }

    if not ops:
        tail = (proc.stderr or proc.stdout)[-600:].strip()
        raise RuntimeError(f"No benchmark rows produced by {engine}. Output:\n{tail}")

    return ops, wall_s


def build_report_doc(engine_label: str, ops: dict[str, dict[str, Any]], wall_s: float) -> dict[str, Any]:
    return {
        "schema_version": 2,
        "engine": engine_label,
        "recorded_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "host": {
            "system": platform.system(),
            "release": platform.release(),
            "machine": platform.machine(),
            "processor": platform.processor(),
        },
        "wall_seconds": round(wall_s, 3),
        "operations": ops,
    }


def geomean(ratios: list[float]) -> float | None:
    valid = [r for r in ratios if r > 0 and math.isfinite(r)]
    if not valid:
        return None
    return math.exp(sum(math.log(r) for r in valid) / len(valid))


def fmt_ms(ms: float) -> str:
    if ms < 0.01:
        return f"{ms * 1000.0:5.2f}us"
    if ms < 1.0:
        return f"{ms:6.3f}ms"
    if ms < 100.0:
        return f"{ms:6.2f}ms"
    return f"{ms:6.1f}ms"


def check_chk(ref_c: float, cur_c: float) -> bool:
    if math.isnan(ref_c) and math.isnan(cur_c):
        return True
    if math.isnan(ref_c) or math.isnan(cur_c):
        return False
    return abs(ref_c - cur_c) <= CHK_TOL * max(1.0, abs(ref_c), abs(cur_c))


def render_comparison(
    ref_doc: dict[str, Any],
    cur_doc: dict[str, Any],
    active_tiers: list[str],
    metric: str = "median",
    markdown_out: str | None = None,
) -> int:
    ref_ops: dict[str, dict[str, Any]] = ref_doc.get("operations", {})
    cur_ops: dict[str, dict[str, Any]] = cur_doc.get("operations", {})
    ref_name = ref_doc.get("engine", "reference")
    cur_name = cur_doc.get("engine", "target")
    ms_field = "min_ms" if metric == "min" else "median_ms"

    print(
        f"\nPerformance Comparison ({metric}): {cur_name} vs {ref_name}  "
        f"(>1.00x = {cur_name} faster; '~' = trial spread >{NOISE_SPREAD_PCT:.0f}%; '!' = checksum mismatch)"
    )
    hdr = f"  {'Category / Operation':<38}"
    for t in active_tiers:
        hdr += f" | {f'Tier {t} ({cur_name} / ref)':<27}"
    print(hdr)
    print("  " + "-" * (len(hdr) - 2))

    tier_ratios: dict[str, list[float]] = {t: [] for t in active_tiers}
    cat_tier_ratios: dict[str, dict[str, list[float]]] = {}
    chk_mismatches: list[str] = []
    noisy_count = 0

    md_lines: list[str] = [
        f"# Core Performance Report: `{cur_name}` vs `{ref_name}`",
        "",
        f"- **Generated (UTC):** `{cur_doc.get('recorded_utc', '')}`",
        f"- **Metric:** 5-trial median time per operation (`> 1.00x` means `{cur_name}` is faster than `{ref_name}`)",
        f"- **Flags:** `~` = trial spread > {NOISE_SPREAD_PCT:.0f}% (OS jitter), `!` = anti-DCE checksum mismatch",
        "",
        "## Per-Operation Speedup Across Matrix / Problem Sizes",
        "",
        "| Category / Operation | " + " | ".join(f"Tier `{t}` (`{cur_name}` / ref)" for t in active_tiers) + " |",
        "|---|" + "|".join("---:" for _ in active_tiers) + "|",
    ]

    for key in sorted(cur_ops.keys()):
        cur_entry = cur_ops[key]
        ref_entry = ref_ops.get(key, {})
        cat = cur_entry["category"]
        cat_bucket = cat_tier_ratios.setdefault(cat, {t: [] for t in active_tiers})

        row = f"  {key:<38}"
        md_cells: list[str] = []
        for t in active_tiers:
            ct = cur_entry.get("tiers", {}).get(t)
            rt = ref_entry.get("tiers", {}).get(t) if ref_entry else None
            if not ct:
                row += f" | {'—':<27}"
                md_cells.append("—")
                continue
            cms = ct.get(ms_field, ct["median_ms"])
            noisy = ct.get("spread_pct", 0.0) > NOISE_SPREAD_PCT
            if noisy:
                noisy_count += 1

            if not rt:
                cell = f"{fmt_ms(cms)} [{ct['shape']}]"
                row += f" | {cell:<27}"
                md_cells.append(f"`{fmt_ms(cms).strip()}` ({ct['shape']})")
                continue

            rms = rt.get(ms_field, rt["median_ms"])
            ratio = (rms / cms) if cms > 0 else float("inf")
            tier_ratios[t].append(ratio)
            cat_bucket[t].append(ratio)

            ok = check_chk(rt["checksum"], ct["checksum"])
            flag = "!" if not ok else ("~" if noisy else " ")
            if not ok:
                chk_mismatches.append(
                    f"{key} [{t}]: ref chk={rt['checksum']:.10g}, got={ct['checksum']:.10g}"
                )
            cell = f"{ratio:5.2f}x{flag} ({fmt_ms(cms)}/{fmt_ms(rms)})"
            row += f" | {cell:<27}"
            md_flag = flag.strip()
            md_cells.append(
                f"**{ratio:.2f}x**{md_flag} (`{fmt_ms(cms).strip()}` / `{fmt_ms(rms).strip()}`, {ct['shape']})"
            )
        print(row)
        md_lines.append(f"| `{key}` | " + " | ".join(md_cells) + " |")

    print("  " + "-" * (len(hdr) - 2))
    print("\n  Category GeoMean Speedup (>1.00x = faster than reference):")

    md_lines.extend([
        "",
        "## Subsystem Geometric Mean Speedup",
        "",
        "| Subsystem | " + " | ".join(f"Tier `{t}`" for t in active_tiers) + " | Overall |",
        "|---|" + "|".join("---:" for _ in active_tiers) + "|---:|",
    ])

    for cat in sorted(cat_tier_ratios.keys()):
        line = f"    {cat:<22}"
        all_cat: list[float] = []
        md_cat_cells: list[str] = []
        for t in active_tiers:
            gm = geomean(cat_tier_ratios[cat][t])
            all_cat.extend(cat_tier_ratios[cat][t])
            s = f"{gm:5.2f}x" if gm is not None else "  —  "
            line += f"  {t}: {s:<7}"
            md_cat_cells.append(f"{gm:.2f}x" if gm is not None else "—")
        gm_all = geomean(all_cat)
        if gm_all is not None:
            line += f"  | Overall: {gm_all:5.2f}x"
        print(line)
        md_lines.append(
            f"| `{cat}` | " + " | ".join(md_cat_cells) + f" | **{gm_all:.2f}x** |"
            if gm_all is not None
            else f"| `{cat}` | " + " | ".join(md_cat_cells) + " | — |"
        )

    overall_all: list[float] = []
    summary = "  OVERALL GEOMEAN         "
    md_tot_cells: list[str] = []
    for t in active_tiers:
        gm = geomean(tier_ratios[t])
        overall_all.extend(tier_ratios[t])
        s = f"{gm:5.2f}x" if gm is not None else "  —  "
        summary += f"  {t}: {s:<7}"
        md_tot_cells.append(f"**{gm:.2f}x**" if gm is not None else "—")
    gm_tot = geomean(overall_all)
    if gm_tot is not None:
        summary += f"  | Total:   {gm_tot:5.2f}x"
    print("\n" + summary)
    if noisy_count:
        print(f"  (Note: {noisy_count} point(s) marked '~' had >{NOISE_SPREAD_PCT:.0f}% trial spread due to background CPU load.)")

    md_lines.append(
        "| **OVERALL GEOMEAN** | "
        + " | ".join(md_tot_cells)
        + (f" | **{gm_tot:.2f}x** |" if gm_tot is not None else " | — |")
    )

    if markdown_out:
        out_md = Path(markdown_out)
        out_md.parent.mkdir(parents=True, exist_ok=True)
        out_md.write_text("\n".join(md_lines) + "\n", encoding="utf-8")
        print(f"\n[bench] Wrote Markdown report -> {out_md}")

    if chk_mismatches:
        print(f"\n  [WARNING] {len(chk_mismatches)} anti-DCE checksum mismatch(es) detected:")
        for m in chk_mismatches[:10]:
            print(f"    - {m}")
        return 1
    return 0


def load_suite_baseline(suite: str, explicit_baseline: str | None) -> tuple[dict[str, Any] | None, Path]:
    if explicit_baseline:
        p = Path(explicit_baseline)
        return (json.loads(p.read_text(encoding="utf-8")) if p.exists() else None), p
    if suite in SUITE_SCRIPTS:
        p = SUITE_SCRIPTS[suite][1]
        return (json.loads(p.read_text(encoding="utf-8")) if p.exists() else None), p
    # suite == "all": merge core + toolboxes baselines
    merged_ops: dict[str, Any] = {}
    meta: dict[str, Any] | None = None
    for _, p in SUITE_SCRIPTS.values():
        if p.exists():
            d = json.loads(p.read_text(encoding="utf-8"))
            if meta is None:
                meta = dict(d)
            merged_ops.update(d.get("operations", {}))
    if meta is None:
        return None, DEFAULT_BASELINE_CORE
    meta["operations"] = merged_ops
    return meta, DEFAULT_BASELINE_CORE


def main() -> int:
    ap = argparse.ArgumentParser(description="NumKit Multi-Size Atomic Core & Toolbox Performance Benchmark")
    ap.add_argument("--suite", choices=("core", "toolboxes", "all"), default="core", help="Benchmark suite (default: core)")
    ap.add_argument("--record-baseline", action="store_true", help="Record MATLAB R2025b baseline JSON")
    ap.add_argument("--engine", choices=("nk", "matlab"), default="nk", help="Target engine to benchmark")
    ap.add_argument("--exe", help="Explicit engine executable path")
    ap.add_argument("--baseline", default=None, help="Explicit baseline JSON path override")
    ap.add_argument("--filter", default="", help="Substring filter on 'category/op'")
    ap.add_argument("--tiers", default="S,M,L", help="Comma-separated size tiers (S,M,L)")
    ap.add_argument("--metric", choices=("median", "min"), default="median", help="Statistic to compare (median or min)")
    ap.add_argument("--save", help="Save benchmark run output to a JSON file")
    ap.add_argument("--markdown", help="Export comparison table to a Markdown file")
    ap.add_argument("--compare", nargs=2, metavar=("BEFORE_JSON", "AFTER_JSON"), help="Compare two saved JSON runs offline")
    args = ap.parse_args()

    tier_mask, active_tiers = parse_tiers(args.tiers)

    if args.compare:
        b_doc = json.loads(Path(args.compare[0]).read_text(encoding="utf-8"))
        a_doc = json.loads(Path(args.compare[1]).read_text(encoding="utf-8"))
        return render_comparison(b_doc, a_doc, active_tiers, metric=args.metric, markdown_out=args.markdown)

    if args.record_baseline:
        matlab_exe = find_matlab_exe(args.exe)
        suites_to_rec = ["core", "toolboxes"] if (args.suite == "all" and not args.baseline) else [args.suite]
        BENCHMARKS_DIR.mkdir(parents=True, exist_ok=True)
        for st in suites_to_rec:
            print(f"[bench:{st}] Recording multi-size atomic baseline on MATLAB ({matlab_exe})...")
            ops, wall_s = run_perf_script("matlab", matlab_exe, args.filter, tier_mask, suite=st)
            out_path = Path(args.baseline) if args.baseline else SUITE_SCRIPTS[st][1]
            if out_path.exists() and (args.filter or len(active_tiers) < 3):
                doc = json.loads(out_path.read_text(encoding="utf-8"))
                for k, v in ops.items():
                    existing = doc.setdefault("operations", {}).setdefault(
                        k, {"category": v["category"], "op": v["op"], "tiers": {}}
                    )
                    existing["tiers"].update(v["tiers"])
                doc["recorded_utc"] = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
            else:
                doc = build_report_doc("MATLAB R2025b", ops, wall_s)
            out_path.write_text(json.dumps(doc, indent=2) + "\n", encoding="utf-8")
            n_pts = sum(len(v["tiers"]) for v in ops.values())
            print(f"[bench:{st}] Recorded {len(ops)} atomic operation(s) ({n_pts} size points) in {wall_s:.2f}s -> {out_path}")
        return 0

    exe = find_matlab_exe(args.exe) if args.engine == "matlab" else find_numkit_exe(args.exe)
    label = "MATLAB" if args.engine == "matlab" else "numkit"
    print(f"[bench:{args.suite}] Running multi-size atomic benchmark on {label} ({exe})...")
    ops, wall_s = run_perf_script(args.engine, exe, args.filter, tier_mask, suite=args.suite)
    cur_doc = build_report_doc(label, ops, wall_s)

    if args.save:
        save_path = Path(args.save)
        save_path.parent.mkdir(parents=True, exist_ok=True)
        save_path.write_text(json.dumps(cur_doc, indent=2) + "\n", encoding="utf-8")
        print(f"[bench] Saved run ({wall_s:.2f}s) -> {save_path}")

    ref_doc, base_path = load_suite_baseline(args.suite, args.baseline)
    if ref_doc is not None:
        return render_comparison(ref_doc, cur_doc, active_tiers, metric=args.metric, markdown_out=args.markdown)

    print(f"[bench] Completed in {wall_s:.2f}s (no baseline at {base_path}; run `--record-baseline` first).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
