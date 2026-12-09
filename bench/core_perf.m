function core_perf(filter_sub, tier_mask)
% CORE_PERF  Clean-room (0BSD) multi-size atomic core performance superscript (v2).
%
% Evaluates 42 isolated core operations across 7 subsystems and 3 size tiers:
%   Tier 1 ('S'): Small   — VM dispatch, argcheck & small-buffer overhead
%   Tier 2 ('M'): Medium  — L2/L3 cache residency, SIMD & loop tiling
%   Tier 3 ('L'): Large   — Memory bandwidth, fusion & multithreaded BLAS/LAPACK/FFT
%
% Methodology:
%   - Inner iteration loop lives INSIDE each atomic kernel (zero closure-wrapper
%     overhead even on sub-microsecond Tier-S operations).
%   - Auto-calibrates `iters` per (operation, tier, engine) to hit a ~7 ms trial
%     window (capped at 65,536 iters; heavy calls >25 ms switch to 1 iter x 3 trials).
%   - Reports 5-trial median ms/op, min ms/op, relative spread %, and a deterministic
%     single-call anti-DCE checksum.

    if nargin < 1
        filter_sub = '';
    end
    if nargin < 2
        tier_mask = [true, true, true];
    end

    tier_names = {'S', 'M', 'L'};

    % Global one-time runtime, allocator & BLAS thread-pool wakeup so filtered
    % runs and early rows measure a warmed-up engine:
    w_mat__ = make_det_mat(128, 128);
    w_prod__ = w_mat__ * w_mat__;
    if isnan(w_prod__(1, 1))
        error('warmup NaN');
    end

    fprintf('__NKP_SUITE_BEGIN__\n');

    % =====================================================================
    % 1. vm_loops (6 atomic ops) — Loops, calls, dynamic append, CoW in-place
    % =====================================================================
    if should_run('vm_loops/scalar_loop', filter_sub)
        ns = [500, 10000, 200000];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            run_point('vm_loops', 'scalar_loop', tier_names{t}, sprintf('N=%d', n), ...
                @(it) k_scalar_loop(it, n));
        end
    end

    if should_run('vm_loops/stencil_2d', filter_sub)
        ns = [16, 64, 192];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            G = make_det_mat(n, n);
            run_point('vm_loops', 'stencil_2d', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_stencil_2d(it, G));
        end
    end

    if should_run('vm_loops/local_fn_call', filter_sub)
        ns = [200, 2000, 20000];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            run_point('vm_loops', 'local_fn_call', tier_names{t}, sprintf('calls=%d', n), ...
                @(it) k_local_calls(it, n));
        end
    end

    if should_run('vm_loops/anon_closure_call', filter_sub)
        ns = [200, 2000, 20000];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            run_point('vm_loops', 'anon_closure_call', tier_names{t}, sprintf('calls=%d', n), ...
                @(it) k_closure_calls(it, n));
        end
    end

    if should_run('vm_loops/horzcat_append', filter_sub)
        ns = [64, 512, 4096];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            run_point('vm_loops', 'horzcat_append', tier_names{t}, sprintf('len=%d', n), ...
                @(it) k_horzcat_append(it, n));
        end
    end

    if should_run('vm_loops/cow_inplace_mutation', filter_sub)
        arr_ns = [256, 32768, 524288];
        mut_ks = [64, 512, 2048];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = arr_ns(t);
            mk = mut_ks(t);
            base = sin((1:n) * 0.01);
            run_point('vm_loops', 'cow_inplace_mutation', tier_names{t}, sprintf('N=%d,K=%d', n, mk), ...
                @(it) k_cow_inplace(it, base, mk));
        end
    end

    % =====================================================================
    % 2. oop_containers (5 atomic ops) — struct, cell, value/handle classdef, feval
    % =====================================================================
    if should_run('oop_containers/struct_field_rw', filter_sub)
        ns = [64, 512, 4096];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            run_point('oop_containers', 'struct_field_rw', tier_names{t}, sprintf('ops=%d', n), ...
                @(it) k_struct_rw(it, n));
        end
    end

    if should_run('oop_containers/cell_brace_rw', filter_sub)
        ns = [64, 512, 4096];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            C0 = num2cell(1:64);
            run_point('oop_containers', 'cell_brace_rw', tier_names{t}, sprintf('ops=%d', n), ...
                @(it) k_cell_rw(it, C0, n));
        end
    end

    if should_run('oop_containers/classdef_value_method', filter_sub)
        ns = [100, 1000, 8000];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            run_point('oop_containers', 'classdef_value_method', tier_names{t}, sprintf('calls=%d', n), ...
                @(it) k_value_method(it, n));
        end
    end

    if should_run('oop_containers/classdef_handle_method', filter_sub)
        ns = [100, 1000, 8000];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            run_point('oop_containers', 'classdef_handle_method', tier_names{t}, sprintf('calls=%d', n), ...
                @(it) k_handle_method(it, n));
        end
    end

    if should_run('oop_containers/feval_indirect', filter_sub)
        ns = [200, 2000, 16000];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            fh = @local_step_fn;
            run_point('oop_containers', 'feval_indirect', tier_names{t}, sprintf('calls=%d', n), ...
                @(it) k_feval_indirect(it, fh, n));
        end
    end

    % =====================================================================
    % 3. indexing_mem (5 atomic ops) — Slices, gather/scatter, masks, transpose, permute
    % =====================================================================
    if should_run('indexing_mem/slice2d_axpy', filter_sub)
        ns = [24, 160, 640];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            A = make_det_mat(n, n);
            B = make_det_mat(n, n) * 0.5;
            run_point('indexing_mem', 'slice2d_axpy', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_slice2d_axpy(it, A, B));
        end
    end

    if should_run('indexing_mem/linear_gather_scatter', filter_sub)
        ns = [256, 16384, 524288];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            x = sin((1:n) * 0.013);
            idx = mod((0:n-1) * 7 + 3, n) + 1;
            run_point('indexing_mem', 'linear_gather_scatter', tier_names{t}, sprintf('N=%d', n), ...
                @(it) k_gather_scatter(it, x, idx));
        end
    end

    if should_run('indexing_mem/logical_mask_index', filter_sub)
        ns = [24, 192, 896];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            A = make_det_mat(n, n);
            run_point('indexing_mem', 'logical_mask_index', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_logical_mask(it, A));
        end
    end

    if should_run('indexing_mem/transpose_2d', filter_sub)
        ns = [32, 256, 1024];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            M2 = make_det_mat(n, n);
            run_point('indexing_mem', 'transpose_2d', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_transpose_2d(it, M2));
        end
    end

    if should_run('indexing_mem/permute_3d', filter_sub)
        ns = [16, 64, 160];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            T3 = reshape(make_det_mat(n, n * n), n, n, n);
            run_point('indexing_mem', 'permute_3d', tier_names{t}, sprintf('%dx%dx%d', n, n, n), ...
                @(it) k_permute_3d(it, T3));
        end
    end

    % =====================================================================
    % 4. ewise_math (6 atomic ops) — Real/Complex ewise, transcendentals, broadcast, reduce, conv
    % =====================================================================
    if should_run('ewise_math/ewise_real_fused', filter_sub)
        ns = [16, 160, 1024];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            A = make_det_mat(n, n);
            B = A * 0.7 - 0.2;
            C = A * (-0.3) + 0.5;
            run_point('ewise_math', 'ewise_real_fused', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_ewise_real(it, A, B, C));
        end
    end

    if should_run('ewise_math/ewise_complex_arith', filter_sub)
        ns = [16, 160, 896];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            Ar = make_det_mat(n, n);
            Z1 = complex(Ar, Ar * 0.5 - 0.1);
            Z2 = complex(Ar * (-0.4) + 0.3, Ar * 0.8);
            run_point('ewise_math', 'ewise_complex_arith', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_ewise_complex(it, Z1, Z2));
        end
    end

    if should_run('ewise_math/transcendental_sin_exp', filter_sub)
        ns = [16, 160, 896];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            A = make_det_mat(n, n);
            B = abs(A) + 0.25;
            run_point('ewise_math', 'transcendental_sin_exp', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_transcendental(it, A, B));
        end
    end

    if should_run('ewise_math/broadcast_2d', filter_sub)
        ns = [16, 192, 1024];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            A = make_det_mat(n, n);
            col = sin((1:n)' * 0.17);
            row = cos((1:n) * 0.23);
            run_point('ewise_math', 'broadcast_2d', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_broadcast_2d(it, A, col, row));
        end
    end

    if should_run('ewise_math/reduce_sum_max', filter_sub)
        ns = [16, 192, 1024];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            A = make_det_mat(n, n);
            run_point('ewise_math', 'reduce_sum_max', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_reductions(it, A));
        end
    end

    if should_run('ewise_math/conv_1d', filter_sub)
        ns = [128, 4096, 65536];
        ks = [16, 64, 128];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            kl = ks(t);
            u = sin((1:n) * 0.07);
            ker = cos((1:kl) * 0.19);
            run_point('ewise_math', 'conv_1d', tier_names{t}, sprintf('N=%d,K=%d', n, kl), ...
                @(it) k_conv_1d(it, u, ker));
        end
    end

    % =====================================================================
    % 5. data_text (6 atomic ops) — sort, sortrows, unique, ismember, accumarray, interp1
    % =====================================================================
    if should_run('data_text/sort_1d', filter_sub)
        ns = [128, 8192, 131072];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            v = sin((1:n)' * 12.9898);
            run_point('data_text', 'sort_1d', tier_names{t}, sprintf('N=%d', n), ...
                @(it) k_sort_1d(it, v));
        end
    end

    if should_run('data_text/sortrows_2d', filter_sub)
        ns = [128, 8192, 131072];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            v = sin((1:n)' * 12.9898);
            M = [round(v * 20), cos((1:n)' * 78.233)];
            run_point('data_text', 'sortrows_2d', tier_names{t}, sprintf('%dx2', n), ...
                @(it) k_sortrows_2d(it, M));
        end
    end

    if should_run('data_text/unique_1d', filter_sub)
        ns = [128, 8192, 131072];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            v = mod((1:n) * 73 + 19, round(n * 0.6) + 7);
            run_point('data_text', 'unique_1d', tier_names{t}, sprintf('N=%d', n), ...
                @(it) k_unique_1d(it, v));
        end
    end

    if should_run('data_text/ismember_1d', filter_sub)
        ns = [128, 8192, 131072];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            v = mod((1:n) * 73 + 19, round(n * 0.6) + 7);
            keys = mod((1:round(n/4 + 5)) * 31, round(n * 0.6) + 7);
            run_point('data_text', 'ismember_1d', tier_names{t}, sprintf('N=%d', n), ...
                @(it) k_ismember_1d(it, v, keys));
        end
    end

    if should_run('data_text/accumarray_sum', filter_sub)
        ns = [256, 16384, 262144];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            nbins = max(16, round(n / 16));
            subs = mod((0:n-1)' * 41 + 7, nbins) + 1;
            vals = sin((1:n)' * 0.03);
            run_point('data_text', 'accumarray_sum', tier_names{t}, sprintf('N=%d', n), ...
                @(it) k_accumarray(it, subs, vals, nbins));
        end
    end

    if should_run('data_text/interp1_linear', filter_sub)
        ngs = [64, 1024, 16384];
        nqs = [128, 4096, 65536];
        for t = 1:3
            if ~tier_mask(t), continue; end
            ng = ngs(t);
            nq = nqs(t);
            xg = linspace(0, 10, ng);
            yg = sin(xg) + 0.25 * cos(3 * xg);
            xq = linspace(0.01, 9.99, nq);
            run_point('data_text', 'interp1_linear', tier_names{t}, sprintf('Q=%d', nq), ...
                @(it) k_interp1(it, xg, yg, xq));
        end
    end

    % =====================================================================
    % 6. linalg_dense (8 isolated atomic ops) — Every BLAS/LAPACK kernel separate
    % =====================================================================
    if should_run('linalg_dense/gemm_real', filter_sub)
        ns = [16, 128, 512];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            A = make_det_mat(n, n);
            B = make_det_mat(n, n) * 0.8;
            run_point('linalg_dense', 'gemm_real', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_gemm_real(it, A, B));
        end
    end

    if should_run('linalg_dense/gemm_complex', filter_sub)
        ns = [16, 128, 384];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            Ar = make_det_mat(n, n);
            Z1 = complex(Ar, Ar * 0.4);
            Z2 = complex(Ar * 0.7, -Ar * 0.3);
            run_point('linalg_dense', 'gemm_complex', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_gemm_complex(it, Z1, Z2));
        end
    end

    if should_run('linalg_dense/backslash_dense', filter_sub)
        ns = [16, 128, 512];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            A = make_det_mat(n, n) + 3.0 * eye(n);
            b = sin((1:n)' * 0.37);
            run_point('linalg_dense', 'backslash_dense', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_backslash(it, A, b));
        end
    end

    if should_run('linalg_dense/lu_factor', filter_sub)
        ns = [16, 128, 384];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            A = make_det_mat(n, n) + 2.5 * eye(n);
            run_point('linalg_dense', 'lu_factor', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_lu(it, A));
        end
    end

    if should_run('linalg_dense/qr_factor', filter_sub)
        ns = [16, 112, 320];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            A = make_det_mat(n, n) + 2.0 * eye(n);
            run_point('linalg_dense', 'qr_factor', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_qr(it, A));
        end
    end

    if should_run('linalg_dense/chol_factor', filter_sub)
        ns = [16, 128, 512];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            A = make_det_mat(n, n);
            P = A' * A + n * eye(n);
            run_point('linalg_dense', 'chol_factor', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_chol(it, P));
        end
    end

    if should_run('linalg_dense/svd_values', filter_sub)
        ns = [16, 80, 224];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            A = make_det_mat(n, n) + 1.5 * eye(n);
            run_point('linalg_dense', 'svd_values', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_svd(it, A));
        end
    end

    if should_run('linalg_dense/eig_sym_values', filter_sub)
        ns = [16, 96, 256];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            A = make_det_mat(n, n);
            S = 0.5 * (A + A') + 2.0 * eye(n);
            run_point('linalg_dense', 'eig_sym_values', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_eig_sym(it, S));
        end
    end

    % =====================================================================
    % 7. sparse_fft_ode_str (6 isolated atomic ops)
    % =====================================================================
    if should_run('sparse_fft_ode_str/sparse_spmv', filter_sub)
        gs = [8, 32, 80]; % 64x64, 1024x1024, 6400x6400
        for t = 1:3
            if ~tier_mask(t), continue; end
            g = gs(t);
            [L, rhs] = make_laplacian_2d(g);
            n = g * g;
            run_point('sparse_fft_ode_str', 'sparse_spmv', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_spmv(it, L, rhs));
        end
    end

    if should_run('sparse_fft_ode_str/sparse_backslash', filter_sub)
        gs = [8, 24, 52]; % 64x64, 576x576, 2704x2704
        for t = 1:3
            if ~tier_mask(t), continue; end
            g = gs(t);
            [L, rhs] = make_laplacian_2d(g);
            n = g * g;
            run_point('sparse_fft_ode_str', 'sparse_backslash', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_sparse_solve(it, L, rhs));
        end
    end

    if should_run('sparse_fft_ode_str/fft_1d_complex', filter_sub)
        ns = [256, 16384, 262144];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            x1 = sin((0:n-1) * 0.05) + 0.5i * cos((0:n-1) * 0.03);
            run_point('sparse_fft_ode_str', 'fft_1d_complex', tier_names{t}, sprintf('N=%d', n), ...
                @(it) k_fft_1d(it, x1));
        end
    end

    if should_run('sparse_fft_ode_str/fft2_2d_real', filter_sub)
        ns = [16, 128, 512];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            X2 = make_det_mat(n, n);
            run_point('sparse_fft_ode_str', 'fft2_2d_real', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_fft2_2d(it, X2));
        end
    end

    if should_run('sparse_fft_ode_str/ode45_integrate', filter_sub)
        tspans = [2.0, 16.0, 80.0];
        opts = odeset('RelTol', 1e-6, 'AbsTol', 1e-8);
        for t = 1:3
            if ~tier_mask(t), continue; end
            tf = tspans(t);
            run_point('sparse_fft_ode_str', 'ode45_integrate', tier_names{t}, sprintf('T=%.0f', tf), ...
                @(it) k_ode45(it, tf, opts));
        end
    end

    if should_run('sparse_fft_ode_str/sprintf_and_regexp', filter_sub)
        ns = [16, 128, 1024];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            vals = (1:n) * 1.25;
            run_point('sparse_fft_ode_str', 'sprintf_and_regexp', tier_names{t}, sprintf('items=%d', n), ...
                @(it) k_sprintf_regexp(it, vals));
        end
    end

    fprintf('__NKP_SUITE_END__\n');
end

% =========================================================================
% Auto-calibrated timing harness
% =========================================================================
function tf = should_run(full_id, filter_sub)
    if isempty(filter_sub)
        tf = true;
    else
        tf = ~isempty(strfind(lower(full_id), lower(filter_sub))); %#ok<STREMP>
    end
end

function run_point(cat_name, op_name, tier_name, shape_desc, batch_fn)
    % 1) Warmup & reference single-call anti-DCE checksum:
    [chk, ~] = batch_fn(1);

    % 2) Auto-calibrate iteration count to reach >= 2.5 ms probe window,
    %    targeting ~8 ms per timed trial (capped at 65,536 iters):
    probe_it = 1;
    while true
        t_p = tic;
        [~, s_p] = batch_fn(probe_it);
        dt_ms = toc(t_p) * 1000.0;
        if isnan(s_p)
            chk = NaN;
        end
        if dt_ms >= 2.5 || probe_it >= 65536
            break;
        end
        if dt_ms <= 0.05
            probe_it = min(65536, probe_it * 16);
        else
            scale = ceil(3.5 / dt_ms);
            probe_it = min(65536, max(probe_it * 2, probe_it * scale));
        end
    end

    per_op_ms = dt_ms / probe_it;
    if per_op_ms >= 25.0
        iters = 1;
        trials = 3;
    else
        iters = max(1, min(65536, round(8.0 / max(per_op_ms, 1e-5))));
        trials = 5;
    end

    % 3) Timed trials:
    samples = zeros(1, trials);
    sink = 0.0;
    for tr = 1:trials
        t0 = tic;
        [~, s_tr] = batch_fn(iters);
        samples(tr) = (toc(t0) * 1000.0) / iters;
        sink = sink + s_tr;
    end
    if isnan(sink)
        chk = NaN;
    end

    ss = sort(samples);
    if trials == 5
        med_ms = ss(3);
        spread_pct = ((ss(4) - ss(2)) / max(med_ms, 1e-9)) * 100.0;
    else
        med_ms = ss(2);
        spread_pct = ((ss(3) - ss(1)) / max(med_ms, 1e-9)) * 100.0;
    end
    min_ms = ss(1);

    fprintf('__NKP_ROW__ %s %s %s %s %d %.6f %.6f %.2f %.12g\n', ...
        cat_name, op_name, tier_name, shape_desc, iters, med_ms, min_ms, spread_pct, chk);
end

function M = make_det_mat(r, c)
    ii = (1:r)';
    jj = (1:c);
    M = 0.55 * sin(ii * 0.71 + jj * 1.13) + 0.35 * cos(ii * 1.29 - jj * 0.53);
end

function [L, rhs] = make_laplacian_2d(g)
    n = g * g;
    e = ones(g, 1);
    T = spdiags([-e, 2 * e, -e], [-1, 0, 1], g, g);
    I = speye(g);
    L = kron(I, T) + kron(T, I) + 0.05 * speye(n);
    rhs = sin((1:n)' * 0.19);
end

function y = local_step_fn(x, k)
    y = 0.98 * x + 0.01 * (k - 3 * floor(k / 3));
end

% =========================================================================
% 42 Atomic Benchmark Kernels (inner loop inside each kernel)
% =========================================================================
function [chk, sink] = k_scalar_loop(iters, n)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        acc = 0.5 + 1e-9 * (it - 1);
        for k = 1:n
            acc = acc * 0.99999 + 0.0001 * mod(k, 17);
        end
        if it == 1, chk = acc; end
        sink = sink + acc;
    end
end

function [chk, sink] = k_stencil_2d(iters, G)
    [r, c] = size(G);
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        U = G;
        U(1, 1) = U(1, 1) + 1e-9 * (it - 1);
        for sweep = 1:2
            for j = 2:c-1
                for i = 2:r-1
                    U(i, j) = 0.25 * (U(i-1, j) + U(i+1, j) + U(i, j-1) + U(i, j+1));
                end
            end
        end
        v = U(ceil(r/2), ceil(c/2)) + sum(U(:, 2));
        if it == 1, chk = v; end
        sink = sink + v;
    end
end

function [chk, sink] = k_local_calls(iters, n)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        acc = 1.0 + 1e-9 * (it - 1);
        for k = 1:n
            acc = local_step_fn(acc, k);
        end
        if it == 1, chk = acc; end
        sink = sink + acc;
    end
end

function [chk, sink] = k_closure_calls(iters, n)
    alpha = 0.98;
    beta = 0.01;
    step_cl = @(x, k) alpha * x + beta * (k - 3 * floor(k / 3));
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        acc = 1.0 + 1e-9 * (it - 1);
        for k = 1:n
            acc = step_cl(acc, k);
        end
        if it == 1, chk = acc; end
        sink = sink + acc;
    end
end

function [chk, sink] = k_horzcat_append(iters, n)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        v = [];
        for k = 1:n
            v = [v, k * 0.25]; %#ok<AGROW>
        end
        res = v(1) + v(end) + numel(v);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_cow_inplace(iters, base, mk)
    n = numel(base);
    stride = max(1, floor(n / mk));
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        v = base;
        % Force unique private copy once, then perform `mk` in-place element writes:
        v(1) = v(1) + 0.125 + 1e-9 * (it - 1);
        pos = 1;
        for k = 1:mk
            v(pos) = v(pos) * 0.5 + 0.25;
            pos = pos + stride;
            if pos > n, pos = 1; end
        end
        res = v(1) + v(end) + v(ceil(n / 2));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_struct_rw(iters, n)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        s = struct('a', 1.0 + 1e-9 * (it - 1), 'b', 2.0, 'c', 0.5);
        for k = 1:n
            s.a = s.a * 0.99 + s.b * 0.01;
            s.b = s.a + s.c;
        end
        res = s.a + s.b;
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_cell_rw(iters, C0, n)
    m = numel(C0);
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        C = C0;
        C{1} = C{1} + 1e-9 * (it - 1);
        for k = 1:n
            idx = mod(k - 1, m) + 1;
            prev = mod(k - 2, m) + 1;
            C{idx} = C{idx} * 0.5 + C{prev} * 0.25;
        end
        res = C{1} + C{m};
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_value_method(iters, n)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        obj = PerfValCounter(1.0 + 1e-9 * (it - 1));
        for k = 1:n
            obj = obj.step(k);
        end
        if it == 1, chk = obj.Acc; end
        sink = sink + obj.Acc;
    end
end

function [chk, sink] = k_handle_method(iters, n)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        obj = PerfHandleCounter(1.0 + 1e-9 * (it - 1));
        for k = 1:n
            obj.step(k);
        end
        if it == 1, chk = obj.Acc; end
        sink = sink + obj.Acc;
    end
end

function [chk, sink] = k_feval_indirect(iters, fh, n)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        acc = 1.0 + 1e-9 * (it - 1);
        for k = 1:n
            acc = feval(fh, acc, k);
        end
        if it == 1, chk = acc; end
        sink = sink + acc;
    end
end

function [chk, sink] = k_slice2d_axpy(iters, A0, B)
    n = size(A0, 2);
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        A = A0;
        A(1, 1) = A(1, 1) + 1e-9 * (it - 1);
        for j = 2:n
            A(:, j) = A(:, j) - 0.15 * B(:, j - 1);
        end
        res = A(1, end) + A(end, end) + sum(A(:, ceil(n / 2)));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_gather_scatter(iters, x, idx)
    sink = 0.0;
    chk = 0.0;
    m = min(16, numel(x));
    for it = 1:iters
        y = x(idx);
        z = zeros(size(x));
        z(idx) = y * 1.5;
        res = z(1) + z(end) + sum(y(1:m));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_logical_mask(iters, A)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        thresh = 0.15 + 1e-12 * (it - 1);
        mask = A > thresh;
        picked = A(mask);
        B = A;
        B(mask) = -0.25;
        res = sum(picked) + B(1, 1) + B(end, end);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_transpose_2d(iters, M2)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        Mt = M2.';
        res = Mt(end, 1) + Mt(1, end) + Mt(ceil(end/2), 1);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_permute_3d(iters, T3)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        Tp = permute(T3, [2, 3, 1]);
        res = Tp(end, 1, end) + Tp(1, end, 1);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_ewise_real(iters, A, B, C)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        R = (A .* B + C) ./ (1.0 + abs(A));
        res = R(1, 1) + R(end, end) + R(1, end);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_ewise_complex(iters, Z1, Z2)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        R = (Z1 .* Z2) + conj(Z1);
        res = real(R(1, 1)) + imag(R(end, end)) + abs(R(1, end));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_transcendental(iters, A, B)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        R = sin(A) + exp(-0.2 * B) + sqrt(B);
        res = R(1, 1) + R(end, end) + R(1, end);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_broadcast_2d(iters, A, col, row)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        R = (col .* row) + A;
        res = R(1, end) + R(end, 1) + R(1, 1);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_reductions(iters, A)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        s1 = sum(A, 1);
        m2 = max(A, [], 2);
        res = sum(s1) + sum(m2);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_conv_1d(iters, u, ker)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        w = conv(u, ker);
        res = w(1) + w(end) + w(ceil(numel(w) / 2));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_sort_1d(iters, v)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        sv = sort(v);
        res = sv(1) + sv(end) + sv(ceil(numel(sv) / 2));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_sortrows_2d(iters, M)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        sm = sortrows(M, [1, -2]);
        res = sm(1, 2) + sm(end, 2) + sm(ceil(size(sm, 1) / 2), 1);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_unique_1d(iters, v)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        u = unique(v);
        res = double(u(1) + u(end) + numel(u));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_ismember_1d(iters, v, keys)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        tf = ismember(v, keys);
        res = double(sum(tf));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_accumarray(iters, subs, vals, nbins)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        acc = accumarray(subs, vals, [nbins, 1]);
        res = acc(1) + acc(end) + max(acc);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_interp1(iters, xg, yg, xq)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        vq = interp1(xg, yg, xq, 'linear');
        res = vq(1) + vq(end) + vq(ceil(numel(vq) / 2));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_gemm_real(iters, A, B)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        C = A * B;
        res = C(1, 1) + C(end, end) + C(1, end);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_gemm_complex(iters, Z1, Z2)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        C = Z1 * Z2;
        res = real(C(1, 1)) + imag(C(end, end)) + abs(C(1, end));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_backslash(iters, A, b)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        x = A \ b;
        res = x(1) + x(end) + sum(x);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_lu(iters, A)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        [L, U, p] = lu(A, 'vector');
        res = U(1, 1) + L(end, 1) + double(p(1));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_qr(iters, A)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        [~, R] = qr(A);
        res = abs(R(1, 1)) + abs(R(end, end));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_chol(iters, P)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        R = chol(P);
        res = R(1, 1) + R(end, end) + R(1, end);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_svd(iters, A)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        sv = svd(A);
        res = sv(1) + sv(end) + sum(sv);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_eig_sym(iters, S)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        ev = eig(S);
        res = ev(1) + ev(end) + sum(ev);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_spmv(iters, L, rhs)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        y = L * rhs;
        res = y(1) + y(end) + y(ceil(numel(y) / 2));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_sparse_solve(iters, L, rhs)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        x = L \ rhs;
        res = x(1) + x(end) + sum(x);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_fft_1d(iters, x1)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        f1 = fft(x1);
        res = abs(f1(2)) + real(f1(1)) + abs(f1(end));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_fft2_2d(iters, X2)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        F2 = fft2(X2);
        res = abs(F2(2, 2)) + real(F2(1, 1));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_ode45(iters, tf, opts)
    sink = 0.0;
    chk = 0.0;
    rhs_fn = @(t, y) [y(2); -y(1) - 0.05 * y(2)];
    for it = 1:iters
        [~, Y] = ode45(rhs_fn, [0.0, tf], [1.0; 0.0], opts);
        res = Y(end, 1) + Y(end, 2);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_sprintf_regexp(iters, vals)
    sink = 0.0;
    chk = 0.0;
    for it = 1:iters
        txt = sprintf('item=%.2f;', vals);
        hits = regexp(txt, 'item=[0-9]+\.[0-9]+;');
        res = double(numel(txt) + numel(hits));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end
