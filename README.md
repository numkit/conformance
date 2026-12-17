# NumKit Conformance Suite (`numkit/conformance`)

Clean-room (`0BSD`) MATLAB language, VM, type-system, OOP, linear-algebra, algorithmic-kernel, and **9-toolbox** (`signal`, `stats`, `image`, `comm`, `control`, `wavelet`, `audio`, `optim`, `cas`) conformance, 5-axis API coverage, and multi-size performance benchmark repository with committed **MATLAB R2025b** ground-truth snapshots.

Designed to run **offline in seconds** against `numkit` (without requiring MATLAB or external repositories at verification time), while allowing ground-truth snapshots and baselines to be recorded/refreshed against live MATLAB R2025b in batch mode.

See [`MATRIX.md`](MATRIX.md) for the four-pillar design methodology and full Core + 9-Toolbox coverage breakdown.

## Repository Layout

```text
conformance/
├── LICENSE                 # BSD Zero Clause (0BSD)
├── README.md               # Test contract & runner CLI guide
├── MATRIX.md               # Full Core + 9-Toolbox coverage matrix & design pillars
├── run.py                  # Batch language/VM & workflow conformance runner (174 cases)
├── api.py                  # Multi-domain 5-Axis API Conformance runner & Ledger scorecard (10,404 probes)
├── bench.py                # Multi-size (S / M / L) Core + Toolbox performance benchmark (207 size points)
├── tools/                  # Multi-source R2025b docs/schema + corpus API reconnaissance (`api_recon.py`)
├── api/                    # Isolated 5-axis API probe modules, fixture bank, ledgers & R2025b snapshots
│   ├── harness/            # `nk_api_fixtures.m`, `nk_probe.m`, `nk_probe_err.m`
│   ├── ledger/             # Canonical R2025b function & signature denominators (`core.json` + 9 toolboxes)
│   ├── suites/             # 50 modular pure-.m API probe suites across 10 domains (`core` + 9 toolboxes)
│   └── snapshots/          # Committed R2025b ground-truth snapshots for 10,404 isolated API probes
├── bench/                  # Single-process multi-size benchmark superscripts (`core_perf.m`, `toolbox_perf.m`)
├── benchmarks/             # Reference MATLAB R2025b multi-size baselines (`matlab_r2025b*.json`)
├── harness/                # Engine-neutral .m serialization helpers
├── snapshots/              # Committed MATLAB R2025b ground-truth JSON snapshots (`01_syntax` .. `09_workflows`)
└── suite/                  # Clean-room .m conformance & engineering workflow cases (174 cases)
    ├── 01_syntax/          # Lexer, parser, grammar ambiguities & negative syntax tests
    ├── 02_types/           # Fundamental data types, promotions, saturation & empty shapes
    ├── 03_indexing/        # Indexing, slicing, deletion & CoW compound-lvalue mutation
    ├── 04_functions_vm/    # Closures, CSL, varargin/varargout & VM fast/slow-path pairs
    ├── 05_oop_modules/     # Multi-file cases: classdef, value/handle, +pkg, @Class
    ├── 06_linalg_num/      # Ill-conditioned matrix invariants, ODE/optim solvers & numerical identities
    ├── 07_kernels/         # Self-contained algorithmic kernels (correctness + VM benchmarks)
    ├── 08_io_text_data/    # sprintf/sscanf/textscan, regex, binary/text/MAT I/O, sets, sorting & grouping
    ├── 09_workflows/       # 18 end-to-end multi-step engineering workflows across all 9 toolboxes
    └── 10_core_workflows/  # 6 pure Core MATLAB R2025b engineering workflows (zero toolboxes)
```

## Test Case Contract (`run.py`)

Every test is pure standard MATLAB code with **zero custom assertion framework dependencies**:

1. **Single-file case:** `suite/<category>/<case_name>.m`
2. **Multi-file folder case:** `suite/<category>/<case_name>/main.m` (alongside helper `.m` files, `classdef` files, `+pkg/` namespaces, `@Class/` or `private/` directories; the folder is automatically added to `path` for that case and removed afterwards).
3. **Output convention (`out_*`):**
   - Only workspace variables prefixed with `out_` (e.g. `out_sum`, `out_shape`, `out_caught`, `out_residual`) are captured into the ground-truth snapshot and compared during verification.
   - Temporary variables (`i`, `A`, `tmp`, large scratch arrays) are ignored.
   - Positive tests must produce at least one `out_*` variable.
4. **Optional metadata directives** (in leading `%` comments of `.m` / `main.m`):
   - `% @expect: ok` *(default)* | `% @expect: parse-error` | `% @expect: runtime-error`
   - `% @tol: 1e-11` *(default relative/absolute float tolerance; integers, logicals, chars, strings, and array shapes are always checked strictly)*
   - `% @bench: true` *(marks algorithmic kernels & workflows for `--bench` timing summaries)*
   - `% @tags: csl, cow, sparse, workflow`

## Usage

### 1. Language, VM, Numerical & Engineering Workflow Conformance (`run.py` — 174 cases)

```bash
# Record / refresh ground-truth snapshots using MATLAB R2025b
python run.py --record
python run.py --record --suite 09_workflows

# Verify numkit against committed snapshots (no MATLAB needed)
python run.py --verify
python run.py --verify --suite 09_workflows
python run.py --verify --exe ../bundle/build/bin/Release/numkit.exe

# Self-check committed snapshots against MATLAB R2025b
python run.py --verify --engine matlab
```

### 2. Multi-Domain 5-Axis API Conformance & Ledger Scorecard (`api.py` — 10 domains, 10,404 probes)

Verifies **1,755 domain functions** (**1,531 / 1,532 = 99.9%** of all active R2025b-verified NumKit functions across Core + 9 Toolboxes, including **100.0%** across all 9 toolbox domains and **100.0%** of corpus-active functions) across **10,404 isolated API call probes** in **50 modules**, without aborting on individual unsupported overloads (including automatic per-probe chunked fallback when a module hits a parse error):

| Domain | Scope | Modules | Functions Probed | NumKit Ledger Coverage | Isolated 5-Axis Probes |
|---|---|---:|---:|---:|---:|
| `core` | MATLAB Core Language, Math, Linalg, ODE, Data & I/O | 21 | 695 | 471 / 472 (**99.8%**) | 4,486 |
| `signal` | Signal Processing & DSP System | 6 | 237 | 237 / 237 (**100.0%**) | 1,196 |
| `stats` | Statistics, Machine Learning & Curve Fitting / Splines | 7 | 304 | 304 / 304 (**100.0%**) | 1,951 |
| `image` | Image Processing | 6 | 243 | 243 / 243 (**100.0%**) | 867 |
| `comm` | Communications | 2 | 74 | 74 / 74 (**100.0%**) | 689 |
| `control` | Control System | 2 | 52 | 52 / 52 (**100.0%**) | 308 |
| `wavelet` | Wavelet | 2 | 54 | 54 / 54 (**100.0%**) | 289 |
| `audio` | Audio | 1 | 30 | 30 / 30 (**100.0%**) | 336 |
| `optim` | Optimization | 1 | 9 | 9 / 9 (**100.0%**) | 56 |
| `cas` | Symbolic Math | 2 | 57 | 57 / 57 (**100.0%**) | 226 |
| **Total (`all`)** | **Core + All 9 Computational Toolboxes** | **50** | **1,755** | **1,531 / 1,532 (99.9%)** | **10,404** |

- **Axis `A` (Overloads & Dims — 3,228 probes):** positional overloads, `[]` placeholders, `dim`, `dim > ndims`, `vecdim`, `'all'`
- **Axis `B` (Flags, `"string"` & Name-Value — 1,712 probes):** documented flags, `"string"` scalar & mixed-case flags, `'Name', val` & `Name=val`
- **Axis `C` (Output Arities `nargout` — 649 probes):** documented `[y1, ..., yk] = fn(...)` multi-output forms (`nout = 0..6`)
- **Axis `D` (Type & Shape Polymorphism — 1,813 probes):** `1xN` vs `Nx1`, `0x0`/`0x3` empties, `single`, `complex`, `sparse`, `int*`, `logical`, `NaN`
- **Axis `E` (Negative Error Parity — 3,002 probes):** too few/many inputs, `nout > max_out`, invalid `dim`/parameters, unknown flags

```bash
# Refresh API reconnaissance ledgers from local MATLAB R2025b + corpus
python tools/api_recon.py --domain all

# Record API ground-truth snapshots in MATLAB R2025b (single domain, toolboxes, or all)
python api.py --record --domain core
python api.py --record --domain toolboxes
python api.py --record --domain all

# Verify numkit API conformance across core, a specific toolbox, all toolboxes, or all 10 domains
python api.py --verify --domain core --markdown API_CORE.md
python api.py --verify --domain signal
python api.py --verify --domain toolboxes
python api.py --verify --domain all --markdown API_REPORT.md

# Filter by module or single function, or inspect offline 10-domain Ledger coverage
python api.py --verify --domain stats --module m04_hypothesis
python api.py --verify --domain signal --fn pwelch
python api.py --coverage --domain all
```

### 3. Multi-Size (`S` / `M` / `L`) Core & Toolbox Performance Superscripts (`bench.py` — 69 ops, 207 points)

Evaluates **69 isolated atomic operations** at **Small**, **Medium**, and **Large** matrix/problem sizes (**207 size points total**: **42 core ops = 126 points** in `bench/core_perf.m` + **27 toolbox ops across all 9 domains = 81 points** in `bench/toolbox_perf.m`), with auto-calibrated iteration windows, 5-trial median/min statistics, trial spread `%` noise flags (`~`), and anti-DCE checksums (`!`):

```bash
# Record / refresh MATLAB R2025b baselines (core, toolboxes, or both)
python bench.py --suite core --record-baseline
python bench.py --suite toolboxes --record-baseline
python bench.py --suite all --record-baseline

# Benchmark numkit against MATLAB R2025b baselines across S, M, L
python bench.py --suite core --markdown PERF_CORE.md
python bench.py --suite toolboxes --markdown PERF_TOOLBOXES.md
python bench.py --suite all --markdown PERF_ALL.md

# Filter by domain/subsystem/operation or size tiers
python bench.py --suite toolboxes --filter signal
python bench.py --suite core --filter svd_values --tiers S,L

# Save A/B snapshots and compare before vs after refactoring offline
python bench.py --suite all --save before.json
python bench.py --suite all --save after.json
python bench.py --compare before.json after.json --markdown AB_DIFF.md
```

## Environment Variables

| Variable | Default | Description |
|---|---|---|
| `NUMKIT_BUNDLE_DIR` | `../bundle` | Path to sibling `numkit/bundle` checkout |
| `NUMKIT_EXE` | Auto-detected in `../bundle` or `../numkit` | Explicit path to `numkit` CLI executable |
| `MATLAB_EXE` | Auto-detected (`matlab` in `PATH` or `C:\Program Files\MATLAB\*\bin\matlab.exe`) | Reference MATLAB executable for `--record` |
