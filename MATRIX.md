# NumKit Core Conformance Coverage Matrix (`MATRIX.md`)

Clean-room (`0BSD`) coverage blueprint for `numkit/conformance`.
Every test in `suite/` is written from scratch and verified against **MATLAB R2025b** ground-truth snapshots stored in `snapshots/`.

## Corpus Summary

| Suite | Cases | Focus |
|---|---:|---|
| `01_syntax` | 29 | Lexer, parser, grammar ambiguities (16 positive + 13 negative `@expect: parse-error`) |
| `02_types` | 15 | All numeric/integer/float/complex/sparse/char/string/cell/struct/table/datetime/categorical types |
| `03_indexing` | 15 | 1D/2D/N-D indexing, slicing, deletion, auto-growth, implicit expansion & CoW `LVAL_UNSHARE_*` |
| `04_functions_vm` | 22 | Closures, `arguments`, `onCleanup`, CSL, variadics, scoping, exceptions & VM fast/slow-path pairs |
| `05_oop_modules` | 21 | Multi-file `classdef` (value/`handle`, `delete`/`isvalid`, `Abstract`/`Sealed`, `events`), `@Class`, `+pkg`, `private/` |
| `06_linalg_num` | 21 | Higham ill-conditioned invariants, `ode45`/`ode23`/`ode15s` + Events, `fminsearch`, FFT, polynomials, quadrature |
| `07_kernels` | 12 | Self-contained pure-`.m` algorithmic VM kernels (`@bench: true`) |
| `08_io_text_data` | 15 | `sprintf`/`sscanf`/`textscan`, `regexp`/`regexprep`, binary/text/MAT I/O, sets, sorting & `accumarray` |
| **Total** | **150** | **Complete v1.0 core language, VM, object model, I/O, data ops, solvers & algorithmic kernels** |

---

## Four-Pillar Design Methodology

1. **MATLAB Language Specification (Top-Down):** Complete coverage of language constructs, operator precedence, data types, container rules, scoping, I/O, and object model.
2. **VM & Compiler Fast-Path / Slow-Path Boundaries (White-Box):** Paired assertions verifying that specialized bytecode paths produce bit-identical / semantically identical results to general fallback paths.
3. **Ecosystem Edge-Case Taxonomy (Clean-Room Black-Box):** Distilled categories of historical MATLAB compatibility traps (grammar ambiguities, block comment rules, integer saturation, empty N-D shapes, cyclic `sprintf`, ill-conditioned matrix residuals).
4. **Historical Bug Generalization:** Systemic tests generalized from real-world divergence classes (`nargout` sensitivity, `evalin`, object linear indexing, mid-file `classdef`, dynamic CSL splatting).

---

## Category Breakdown

### `01_syntax` — Lexer, Parser & Grammar Ambiguities (29 cases: 16 positive + 13 negative)
- [x] **Matrix literal whitespace & unary operators:** `matrix_whitespace_ops.m`
- [x] **Dot-operator & leading-dot numeric literals:** `dot_operator_disambig.m`, `numeric_literal_forms_and_leading_dot.m`
- [x] **Hex & binary typed integer literals (`0x...`, `0b...`, `s8..u64`):** `hex_and_binary_integer_literals.m`
- [x] **Block comments `%{ ... %}` nesting & single-line `%{ text` trap:** `block_comments_nesting_and_line_trap.m`
- [x] **Contextual keywords as identifiers & `Name=Value` call syntax:** `contextual_keywords_as_vars.m`, `name_Equals_value_call_syntax.m`
- [x] **Line continuations, command syntax & quote/transpose traps:** `line_continuations.m`, `command_vs_expr_syntax.m`, `transpose_and_quote_chains.m`, `quote_transpose_concat_traps.m`
- [x] **Imaginary literals vs shadowed `i`/`j`:** `complex_literals_vs_shadowed_ij.m`
- [x] **Operator precedence, anonymous functions & statement/block separators:** `operator_precedence_matrix.m`, `anonymous_fn_syntax_edges.m`, `semicolon_comma_statement_sep.m`, `block_keywords_and_switch_syntax.m`
- [x] **Negative syntax rejection (`@expect: parse-error`, 13 cases):** `chained_assignment.m`, `classdef_after_stmt.m`, `unclosed_if_block.m`, `extra_stray_end.m`, `unmatched_brackets.m`, `invalid_lhs_expr_assign.m`, `increment_operator_unsupported.m`, `brace_on_lhs_multi_assign.m`, `unclosed_block_comment.m`, `malformed_hex_literal.m`, `arguments_after_executable_stmt.m`, `unclosed_double_quote_string.m`, `case_after_otherwise_in_switch.m`

### `02_types` — Fundamental Data Types, Promotions & Edge Shapes (15 cases)
- [x] **Integer saturation, rounding & all 8 widths (`int8..uint64`):** `integer_saturation_rounding.m`, `integer_all_widths_and_bitops.m`
- [x] **Empty N-D array geometry (`0x0`, `0x3`, `3x0`, `2x0x4`):** `empty_nd_geometry.m`
- [x] **`string` vs `char` semantics & methods:** `string_vs_char_semantics.m`, `string_arrays_and_methods.m`, `char_nd_and_coercions.m`
- [x] **`single` mixed precision, IEEE-754 & complex branch cuts:** `single_mixed_precision.m`, `ieee754_nan_inf_signed_zero.m`, `complex_branch_cuts_and_zeros.m`
- [x] **Logical semantics, sparse matrices & core containers/objects:** `logical_ops_and_shortcircuit_errors.m`, `sparse_creation_and_ops.m`, `cell_nesting_and_conversions.m`, `struct_arrays_and_operations.m`, `table_core_operations.m`, `datetime_duration_categorical_core.m`

### `03_indexing` — Indexing, Slicing, Mutation & Deletion (15 cases)
- [x] **1D / 2D / N-D, folded subscripts & nested `end`:** `end_and_linear_nd.m`, `end_in_nested_and_multi_dim.m`, `trailing_singleton_dims_and_sub2ind.m`, `linear_assignment_shape_preservation.m`
- [x] **CoW compound lvalues (`LVAL_UNSHARE_*`) & 2D slice binops (`SLICE2D_BINOP_SET`):** `cow_compound_lvalue_unshare.m`, `dynamic_fields_and_chained_indexing.m`, `slice2d_binop_aliasing.m`
- [x] **Deletion, auto-growth, cell `()` vs `{}`, colon ranges, masks, N-D transforms & concatenation:** `slice_deletion_orientation.m`, `auto_growth_and_fill_values.m`, `cell_paren_vs_brace_assign.m`, `colon_operator_edge_cases.m`, `logical_indexing_growth_and_errors.m`, `nd_reshape_permute_squeeze.m`, `concatenation_type_precedence.m`, `implicit_expansion_nd.m`

### `04_functions_vm` — Functions, `arguments`, RAII, Closures, CSL & VM Fast-Paths (22 cases)
- [x] **`arguments ... end` positional, coercion, `Repeating` & Name-Value validation:** `arguments_block_positional_defaults.m`, `arguments_block_repeating_and_namevalue.m`
- [x] **RAII deterministic unwind (`onCleanup`) & exceptions (`MException`/`rethrow`):** `oncleanup_raii_normal_and_throw.m`, `try_catch_mexception_unwind.m`
- [x] **Closures, loop capture & anonymous snapshots:** `closures_mutable_upvalues.m`, `anon_fn_workspace_snapshot.m`, `closures_in_loops_binding_semantics.m`
- [x] **CSL & VM fast-paths (`FOR_INIT_RANGE`, `FUSE_EWISE`, `CALL_TRANSPOSED_TRY`, `HORZCAT_APPEND`):** `csl_splat_and_collapse.m`, `for_range_fast_vs_slow.m`, `ewise_and_transpose_fusion_edges.m`, `horzcat_append_loop_growth.m`
- [x] **Arity, variadics, CoW aliasing, scoping, reflection & dynamic eval:** `nargin_nargout_and_tilde.m`, `varargin_varargout_forwarding.m`, `multi_assign_lhs_evaluation_order.m`, `cow_function_arg_aliasing.m`, `control_flow_switch_while_break.m`, `shortcircuit_if_vs_expr.m`, `persistent_and_global_scoping.m`, `eval_evalin_assignin_scopes.m`, `feval_str2func_func2str.m`, `recursion_and_mutual_local_fns.m`, `ans_and_inputname_reflection.m`

### `05_oop_modules` — `classdef`, Lifecycle, Events, `@Class`, `+pkg`, `private/` (21 folder cases)
- [x] **Value vs `handle`, destructors (`delete`/`isvalid`), `Abstract`/`Sealed` & `events`/`notify`:** `value_vs_handle_inherit/`, `multiple_inheritance_diamond/`, `handle_lifecycle_and_events_or_links/`, `handle_destructor_delete_isvalid/`, `abstract_and_sealed_classes/`, `events_listeners_and_notify/`
- [x] **Operator, single & chained `subsref`/`subsasgn`/`end` overloading & deep `isequaln`:** `operator_overloading_dual/`, `custom_subsref_subsasgn_end/`, `subsref_chained_dot_brace_paren/`, `isequal_isequaln_deep_containers/`
- [x] **Attributes, statics, enums, arity limits, arrays, introspection, `@Class`, `+pkg`, `private/` & shadowing:** `property_attributes_and_access/`, `static_methods_and_factories/`, `enumeration_class_methods/`, `method_arity_boundaries/`, `object_arrays_and_csl_props/`, `introspection_isa_metaclass/`, `legacy_at_folder_class/`, `pkg_and_multi_out_method/`, `package_scoped_class_and_import/`, `private_folder_scoping/`, `function_precedence_shadowing/`

### `06_linalg_num` — Numerical Invariants, Factorizations & Core ODE/Optim Solvers (21 cases)
- [x] **Higham gallery, Kronecker, subspaces & pivoted/partial factorizations:** `higham_ill_conditioned_residuals.m`, `pascal_spd_exact_identities.m`, `wilkinson_and_rosser_symmetric_eig.m`, `vandermonde_and_companion_roots.m`, `forsythe_defective_jordan_schur.m`, `kron_null_orth_and_norms.m`, `qr_pivoting_and_chol_two_output.m`
- [x] **Generalized/complex/sparse decompositions & matrix functions:** `complex_factorizations_backslash.m`, `generalized_eig_and_qz_invariants.m`, `gsvd_reconstruction_identities.m`, `matrix_expm_logm_sqrtm.m`, `backslash_special_structures.m`, `sparse_direct_solvers_and_lu_qr.m`
- [x] **Core ODE solvers (`ode45` Events, `ode23`, stiff `ode15s`) & multidimensional `fminsearch`:** `ode45_harmonic_and_events.m`, `ode23_and_ode15s_stiff_decay.m`, `fminsearch_nelder_mead_2d_3d.m`
- [x] **FFT, polynomials, interpolation, quadrature, 1D root/min & special functions:** `fft_1d_2d_parseval_and_primes.m`, `polynomial_calculus_conv_deconv.m`, `interpolation_and_quadrature_core.m`, `rootfinding_and_1d_min_core.m`, `special_functions_identities.m`

### `07_kernels` — Self-Contained Algorithmic VM Kernels (`@bench: true`, 12 cases)
- [x] **PDE stencils & physical simulations:** `fdtd_1d_wave_cavity.m`, `poisson_2d_gauss_seidel.m`, `nbody_symplectic_leapfrog.m`, `rk4_euler_rigid_body.m`
- [x] **Dense & sparse numerical linear algebra in pure `.m`:** `householder_qr_pure_m.m`, `lu_partial_pivot_pure_m.m`, `conjugate_gradient_poisson.m`, `pagerank_power_iter.m`
- [x] **Transforms, dynamic programming & clustering in pure `.m`:** `cooley_tukey_fft_pure_m.m`, `viterbi_hmm_decoder.m`, `edit_distance_dp_matrix.m`, `kmeans_lloyd_deterministic.m`

### `08_io_text_data` — Text Formatting, Regex, File/MAT I/O & Data Ops (15 cases)
- [x] **Formatted I/O & regex:** `sprintf_cyclic_and_formatting.m`, `sscanf_and_textscan_parsing.m`, `regexp_tokens_named_and_split.m`, `regexprep_backrefs_and_arrays.m`
- [x] **Binary, line-oriented text & `.mat` / `-ascii` round-trip I/O:** `binary_file_io_fseek_ftell.m`, `text_file_io_fgetl_vs_fgets.m`, `mat_save_load_roundtrip.m`, `ascii_save_load_roundtrip.m`
- [x] **Set algebra, complex/`NaN` sorting, grouping, binning, reductions & bit/base conversions:** `set_ops_unique_ismember_rows.m`, `sorting_complex_nan_and_sortrows.m`, `accumarray_and_group_splitapply.m`, `histcounts_and_discretize_edges.m`, `cumulative_ops_and_diff_gradient.m`, `find_k_first_last_and_nonzeros.m`, `base_conversions_swapbytes_typecast.m`
