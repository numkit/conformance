# NumKit Conformance Suite (`numkit/conformance`)

Clean-room (`0BSD`) MATLAB language, VM, type-system, OOP, linear-algebra, and algorithmic-kernel conformance test suite with committed **MATLAB R2025b** ground-truth snapshots.

Designed to run **offline in seconds** against `numkit` (without requiring MATLAB or external repositories at verification time), while allowing ground-truth snapshots to be recorded/refreshed against live MATLAB R2025b in a single batch process.

See [`MATRIX.md`](MATRIX.md) for the four-pillar design methodology and full core coverage roadmap.

## Repository Layout

```text
conformance/
├── LICENSE                 # BSD Zero Clause (0BSD)
├── README.md               # Test contract & runner CLI guide
├── MATRIX.md               # Core coverage roadmap & design pillars
├── run.py                  # Batch language/VM conformance recorder & verifier (150 cases)
├── api.py                  # 5-Axis API Conformance recorder, verifier & Ledger scorecard (4,486 probes)
├── bench.py                # Multi-size (S / M / L) core performance benchmark & A/B comparator
├── tools/                  # Multi-source R2025b docs/schema + corpus API reconnaissance (`api_recon.py`)
├── api/                    # Isolated 5-axis API probe modules, fixture bank, ledger & R2025b snapshots
│   ├── harness/            # `nk_api_fixtures.m`, `nk_probe.m`, `nk_probe_err.m`
│   ├── ledger/             # Canonical R2025b function & signature denominator (`core.json`)
│   ├── suites/core/        # 21 modular pure-.m API probe suites (`m01_*.m` .. `m21_*.m`, 695 functions)
│   └── snapshots/core/     # Committed R2025b ground-truth snapshots for 4,486 isolated API probes
├── bench/                  # Single-process multi-size benchmark superscript (`core_perf.m`)
├── benchmarks/             # Reference MATLAB R2025b multi-size timing & checksum baseline
├── harness/                # Engine-neutral .m serialization helpers
├── snapshots/              # Committed MATLAB R2025b ground-truth JSON snapshots (per suite)
└── suite/                  # Clean-room .m conformance cases
    ├── 01_syntax/          # Lexer, parser, grammar ambiguities & negative syntax tests
    ├── 02_types/           # Fundamental data types, promotions, saturation & empty shapes
    ├── 03_indexing/        # Indexing, slicing, deletion & CoW compound-lvalue mutation
    ├── 04_functions_vm/    # Closures, CSL, varargin/varargout & VM fast/slow-path pairs
    ├── 05_oop_modules/     # Multi-file cases: classdef, value/handle, +pkg, @Class
    ├── 06_linalg_num/      # Ill-conditioned matrix invariants, ODE/optim solvers & numerical identities
    ├── 07_kernels/         # Self-contained algorithmic kernels (correctness + VM benchmarks)
    └── 08_io_text_data/    # sprintf/sscanf/textscan, regex, binary/text/MAT I/O, sets, sorting & grouping
```

## Test Case Contract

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
   - `% @bench: true` *(marks algorithmic kernels for `--bench` timing summaries)*
   - `% @tags: csl, cow, sparse`

## Usage

### Record / refresh ground-truth snapshots using MATLAB R2025b
```bash
python run.py --record
python run.py --record --suite 01_syntax
python run.py --record --filter closure
```

### Verify `numkit` against committed snapshots (no MATLAB needed)
```bash
python run.py --verify
python run.py --verify --suite 04_functions_vm
python run.py --verify --exe ../bundle/build/bin/Release/numkit.exe
```

### Verify snapshots against MATLAB itself (self-check)
```bash
python run.py --verify --engine matlab
```

### 5-Axis API Conformance & Ledger Scorecard (`api.py`)
Verifies **695 core MATLAB functions** across **4,486 isolated API call probes** in 21 modules (`api/suites/core/m01_*.m` .. `m21_*.m`) without aborting on individual unsupported overloads (including automatic per-probe chunked fallback if a module hits a parse error), scored against the MATLAB-verified R2025b ledger (`api/ledger/core.json` — **100.0%** of corpus-active core functions and **99.8%** of NumKit-registered core functions):
- **Axis `A` (Overloads & Dims):** positional overloads, `[]` placeholders, `dim`, `dim > ndims`, `vecdim`, `'all'`
- **Axis `B` (Flags, `"string"` & Name-Value):** all documented flags, `"string"` scalar & mixed-case flags (`"OmitNaN"`), `'Name', val` & `Name=val`
- **Axis `C` (Output Arities `nargout`):** every documented `[y1, ..., yk] = fn(...)` output form (`nout = 0..6`)
- **Axis `D` (Type & Shape Polymorphism):** `1xN` row vs `Nx1` col, `0x0`/`0x3` empties, `single`, `complex`, `sparse`, `int*`, `logical`, `NaN`
- **Axis `E` (Negative Error Parity):** too few/many inputs, `nout > max_out`, invalid `dim`, unknown flags

```bash
# Refresh API reconnaissance ledger from local MATLAB R2025b + corpus
python tools/api_recon.py --domain core

# Record API ground-truth snapshots in MATLAB R2025b (~13s for all 3,720 probes)
python api.py --record

# Verify numkit API conformance and export detailed Markdown scorecard
python api.py --verify --markdown API_REPORT.md

# Filter by module or single function, or inspect offline Ledger coverage
python api.py --verify --module m05_datafun
python api.py --verify --fn unique
python api.py --coverage
```

### Multi-Size (`S` / `M` / `L`) Core Performance Superscript (`bench.py`)
Evaluates **42 isolated atomic operations** across **7 subsystems** (`vm_loops`, `oop_containers`, `indexing_mem`, `ewise_math`, `data_text`, `linalg_dense`, `sparse_fft_ode_str`) at **Small**, **Medium**, and **Large** matrix/problem sizes (**126 points total**, auto-calibrated iteration windows, 5-trial median, trial spread `%` noise flags, and anti-DCE checksums) inside a single warmed-up process:

```bash
# Record / refresh MATLAB R2025b baseline
python bench.py --record-baseline

# Benchmark numkit against MATLAB R2025b baseline across S, M, L (and export Markdown)
python bench.py --markdown PERF_REPORT.md

# Filter by subsystem/operation or size tiers
python bench.py --filter linalg_dense
python bench.py --filter svd_values --tiers S,L

# Save A/B snapshots and compare before vs after refactoring offline
python bench.py --save before.json
python bench.py --save after.json
python bench.py --compare before.json after.json --markdown AB_DIFF.md
```

## Environment Variables

| Variable | Default | Description |
|---|---|---|
| `NUMKIT_BUNDLE_DIR` | `../bundle` | Path to sibling `numkit/bundle` checkout |
| `NUMKIT_EXE` | Auto-detected in `../bundle` or `../numkit` | Explicit path to `numkit` CLI executable |
| `MATLAB_EXE` | Auto-detected (`matlab` in `PATH` or `C:\Program Files\MATLAB\*\bin\matlab.exe`) | Reference MATLAB executable for `--record` |
