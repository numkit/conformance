function toolbox_perf(filter_sub, tier_mask)
% TOOLBOX_PERF  Clean-room (0BSD) multi-size atomic toolbox performance superscript.
%
% Evaluates 27 isolated toolbox operations across all 9 computational domains
% (signal, stats, image, comm, control, wavelet, audio, optim, cas) and 3 problem
% size tiers (S / M / L -> 81 size points), using the exact same auto-calibrated
% inner-loop timing and anti-DCE checksum protocol as `core_perf.m`.

    if nargin < 1
        filter_sub = '';
    end
    if nargin < 2
        tier_mask = [true, true, true];
    end

    tier_names = {'S', 'M', 'L'};

    % One-time allocator & FFT/BLAS thread-pool warmup:
    w_a__ = make_det_mat(128, 128);
    w_b__ = fft2(w_a__);
    if isnan(real(w_b__(1, 1)))
        error('warmup NaN');
    end

    fprintf('__NKP_SUITE_BEGIN__\n');

    % =====================================================================
    % 1. signal (4 atomic ops)
    % =====================================================================
    if should_run('signal/filtfilt_sos', filter_sub)
        [z_e, p_e, k_e] = ellip(6, 0.5, 50, 0.25);
        [sos_e, g_e] = zp2sos(z_e, p_e, k_e);
        ns = [256, 8192, 131072];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            x = make_sig_1d(n);
            run_point('signal', 'filtfilt_sos', tier_names{t}, sprintf('N=%d', n), ...
                @(it) k_filtfilt_sos(it, sos_e, g_e, x));
        end
    end

    if should_run('signal/pwelch_psd', filter_sub)
        ns = [512, 16384, 262144];
        ws = [64, 256, 1024];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            wlen = ws(t);
            x = make_sig_1d(n);
            win = hamming(wlen);
            run_point('signal', 'pwelch_psd', tier_names{t}, sprintf('N=%d,W=%d', n, wlen), ...
                @(it) k_pwelch(it, x, win, wlen / 2, wlen));
        end
    end

    if should_run('signal/resample_polyphase', filter_sub)
        ns = [256, 8192, 131072];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            x = make_sig_1d(n);
            run_point('signal', 'resample_polyphase', tier_names{t}, sprintf('N=%d,3/4', n), ...
                @(it) k_resample(it, x));
        end
    end

    if should_run('signal/xcorr_1d', filter_sub)
        ns = [256, 4096, 65536];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            x = make_sig_1d(n);
            y = make_sig_1d(n) * 0.8 + 0.1;
            run_point('signal', 'xcorr_1d', tier_names{t}, sprintf('N=%d', n), ...
                @(it) k_xcorr(it, x, y));
        end
    end

    % =====================================================================
    % 2. stats (4 atomic ops)
    % =====================================================================
    if should_run('stats/normcdf_eval', filter_sub)
        ns = [256, 16384, 524288];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            x = linspace(-3.5, 3.5, n)';
            run_point('stats', 'normcdf_eval', tier_names{t}, sprintf('N=%d', n), ...
                @(it) k_normcdf(it, x));
        end
    end

    if should_run('stats/prctile_quantiles', filter_sub)
        rs = [32, 256, 2048];
        cs = [16, 64, 128];
        qs = [10, 25, 50, 75, 90];
        for t = 1:3
            if ~tier_mask(t), continue; end
            M = make_det_mat(rs(t), cs(t));
            run_point('stats', 'prctile_quantiles', tier_names{t}, sprintf('%dx%d', rs(t), cs(t)), ...
                @(it) k_prctile(it, M, qs));
        end
    end

    if should_run('stats/pca_svd', filter_sub)
        rs = [32, 256, 2048];
        cs = [8, 24, 48];
        for t = 1:3
            if ~tier_mask(t), continue; end
            X = make_det_mat(rs(t), cs(t));
            run_point('stats', 'pca_svd', tier_names{t}, sprintf('%dx%d', rs(t), cs(t)), ...
                @(it) k_pca(it, X));
        end
    end

    if should_run('stats/pdist_euclidean', filter_sub)
        rs = [32, 192, 768];
        cs = [8, 16, 24];
        for t = 1:3
            if ~tier_mask(t), continue; end
            X = make_det_mat(rs(t), cs(t));
            run_point('stats', 'pdist_euclidean', tier_names{t}, sprintf('%dx%d', rs(t), cs(t)), ...
                @(it) k_pdist(it, X));
        end
    end

    % =====================================================================
    % 3. image (4 atomic ops)
    % =====================================================================
    if should_run('image/imfilter_2d_conv', filter_sub)
        ns = [32, 256, 1024];
        h_kern = fspecial('gaussian', [5, 5], 1.1);
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            I = abs(make_det_mat(n, n));
            run_point('image', 'imfilter_2d_conv', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_imfilter(it, I, h_kern));
        end
    end

    if should_run('image/medfilt2_3x3', filter_sub)
        ns = [32, 192, 768];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            I = abs(make_det_mat(n, n));
            run_point('image', 'medfilt2_3x3', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_medfilt2(it, I));
        end
    end

    if should_run('image/imdilate_disk', filter_sub)
        ns = [32, 256, 1024];
        se = strel('disk', 3, 0);
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            I = abs(make_det_mat(n, n));
            run_point('image', 'imdilate_disk', tier_names{t}, sprintf('%dx%d', n, n), ...
                @(it) k_imdilate(it, I, se));
        end
    end

    if should_run('image/imresize_bicubic', filter_sub)
        ns = [32, 192, 640];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            I = abs(make_det_mat(n, n));
            run_point('image', 'imresize_bicubic', tier_names{t}, sprintf('%dx%d->1.5x', n, n), ...
                @(it) k_imresize(it, I));
        end
    end

    % =====================================================================
    % 4. comm (3 atomic ops)
    % =====================================================================
    if should_run('comm/qam16_mod_demod', filter_sub)
        nbits = [256, 16384, 262144];
        for t = 1:3
            if ~tier_mask(t), continue; end
            nb = nbits(t);
            bits = double(mod((1:nb)' * 7 + floor((1:nb)' / 3), 2));
            run_point('comm', 'qam16_mod_demod', tier_names{t}, sprintf('bits=%d', nb), ...
                @(it) k_qam16(it, bits));
        end
    end

    if should_run('comm/conv_viterbi_k7', filter_sub)
        nbits = [64, 1024, 8192];
        trel = poly2trellis(7, [171, 133]);
        for t = 1:3
            if ~tier_mask(t), continue; end
            nb = nbits(t);
            bits = [double(mod((1:(nb-6))' * 5, 2)); zeros(6, 1)];
            run_point('comm', 'conv_viterbi_k7', tier_names{t}, sprintf('bits=%d', nb), ...
                @(it) k_viterbi(it, bits, trel));
        end
    end

    if should_run('comm/ofdm_mod_demod', filter_sub)
        nsyms = [4, 64, 512];
        for t = 1:3
            if ~tier_mask(t), continue; end
            ns = nsyms(t);
            G = make_det_mat(52, ns) + 1i * make_det_mat(52, ns) * 0.5;
            nulls = [1:6, 33, 60:64]';
            run_point('comm', 'ofdm_mod_demod', tier_names{t}, sprintf('64fft,%dsym', ns), ...
                @(it) k_ofdm(it, G, nulls));
        end
    end

    % =====================================================================
    % 5. control (3 atomic ops)
    % =====================================================================
    if should_run('control/care_lqr_solve', filter_sub)
        ns = [4, 16, 48];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            M = make_det_mat(n, n);
            A = -0.5 * (M' * M) - 0.5 * eye(n) + 0.2 * (M - M');
            B = make_det_mat(n, 2);
            Q = eye(n);
            R = 0.5 * eye(2);
            run_point('control', 'care_lqr_solve', tier_names{t}, sprintf('n=%d,m=2', n), ...
                @(it) k_lqr(it, A, B, Q, R));
        end
    end

    if should_run('control/lsim_state_space', filter_sub)
        nsteps = [128, 2048, 32768];
        sys_ct = ss([-0.8, 1.5, 0.0, 0.0; -1.5, -0.4, 0.5, 0.0; 0.0, 0.0, -1.2, 2.0; 0.0, 0.0, -2.0, -0.6], ...
                    [1; 0; 0.5; 0], [1, 0, 1, 0], 0);
        for t = 1:3
            if ~tier_mask(t), continue; end
            nt = nsteps(t);
            tv = ((0:nt-1)' * 0.01);
            uv = sin(2.0 * tv) + 0.5 * cos(5.0 * tv);
            run_point('control', 'lsim_state_space', tier_names{t}, sprintf('steps=%d', nt), ...
                @(it) k_lsim(it, sys_ct, uv, tv));
        end
    end

    if should_run('control/freqresp_mimo', filter_sub)
        nws = [16, 128, 1024];
        A6 = -eye(6) + 0.25 * make_det_mat(6, 6);
        B6 = make_det_mat(6, 2);
        C6 = make_det_mat(2, 6);
        sys_mimo = ss(A6, B6, C6, zeros(2, 2));
        for t = 1:3
            if ~tier_mask(t), continue; end
            nw = nws(t);
            wv = logspace(-2, 2, nw);
            run_point('control', 'freqresp_mimo', tier_names{t}, sprintf('6st,Nw=%d', nw), ...
                @(it) k_freqresp(it, sys_mimo, wv));
        end
    end

    % =====================================================================
    % 6. wavelet (3 atomic ops)
    % =====================================================================
    if should_run('wavelet/wavedec_waverec_1d', filter_sub)
        ns = [256, 8192, 131072];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            x = make_sig_1d(n);
            run_point('wavelet', 'wavedec_waverec_1d', tier_names{t}, sprintf('N=%d,L=4', n), ...
                @(it) k_wavedec1(it, x));
        end
    end

    if should_run('wavelet/wavedec2_2d', filter_sub)
        ns = [32, 256, 1024];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            I = make_det_mat(n, n);
            run_point('wavelet', 'wavedec2_2d', tier_names{t}, sprintf('%dx%d,L=3', n, n), ...
                @(it) k_wavedec2(it, I));
        end
    end

    if should_run('wavelet/modwt_1d', filter_sub)
        ns = [256, 4096, 65536];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            x = make_sig_1d(n);
            run_point('wavelet', 'modwt_1d', tier_names{t}, sprintf('N=%d,L=4', n), ...
                @(it) k_modwt(it, x));
        end
    end

    % =====================================================================
    % 7. audio (2 atomic ops)
    % =====================================================================
    if should_run('audio/mel_spectrogram', filter_sub)
        ns = [2048, 16384, 131072];
        fs = 16000;
        win = hamming(512, 'periodic');
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            x = make_sig_1d(n);
            run_point('audio', 'mel_spectrogram', tier_names{t}, sprintf('N=%d', n), ...
                @(it) k_melspec(it, x, fs, win));
        end
    end

    if should_run('audio/mfcc_extract', filter_sub)
        ns = [2048, 16384, 131072];
        fs = 16000;
        win = hamming(512, 'periodic');
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            x = make_sig_1d(n);
            run_point('audio', 'mfcc_extract', tier_names{t}, sprintf('N=%d', n), ...
                @(it) k_mfcc(it, x, fs, win));
        end
    end

    % =====================================================================
    % 8. optim (2 atomic ops)
    % =====================================================================
    if should_run('optim/quadprog_convex', filter_sub)
        ns = [8, 32, 96];
        opts_qp = optimoptions('quadprog', 'Display', 'off');
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            M = make_det_mat(n, n);
            H = M' * M + 1.5 * eye(n);
            f = sin((1:n)' * 0.7);
            Aeq = ones(1, n);
            lb = zeros(n, 1);
            ub = ones(n, 1);
            run_point('optim', 'quadprog_convex', tier_names{t}, sprintf('n=%d', n), ...
                @(it) k_quadprog(it, H, f, Aeq, lb, ub, opts_qp));
        end
    end

    if should_run('optim/lsqnonlin_gauss', filter_sub)
        ms = [32, 256, 2048];
        opts_nl = optimoptions('lsqnonlin', 'Display', 'off', 'FunctionTolerance', 1e-8);
        for t = 1:3
            if ~tier_mask(t), continue; end
            m = ms(t);
            td = linspace(0, 4, m)';
            yd = 2.2 * exp(-1.3 * td) + 0.6;
            run_point('optim', 'lsqnonlin_gauss', tier_names{t}, sprintf('m=%d,p=3', m), ...
                @(it) k_lsqnonlin(it, td, yd, opts_nl));
        end
    end

    % =====================================================================
    % 9. cas (2 atomic ops)
    % =====================================================================
    if should_run('cas/sym_poly_expand_diff', filter_sub)
        degs = [4, 10, 20];
        x_s = sym('x');
        for t = 1:3
            if ~tier_mask(t), continue; end
            d = degs(t);
            run_point('cas', 'sym_poly_expand_diff', tier_names{t}, sprintf('deg=%d', d), ...
                @(it) k_sym_poly(it, x_s, d));
        end
    end

    if should_run('cas/sym_jacobian_eval', filter_sub)
        ns = [3, 6, 12];
        for t = 1:3
            if ~tier_mask(t), continue; end
            n = ns(t);
            qv = sym('q', [n, 1]);
            run_point('cas', 'sym_jacobian_eval', tier_names{t}, sprintf('dim=%d', n), ...
                @(it) k_sym_jacobian(it, qv));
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
    [chk, ~] = batch_fn(1);
    [~, ~] = batch_fn(2);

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

    ss_v = sort(samples);
    if trials == 5
        med_ms = ss_v(3);
        spread_pct = ((ss_v(4) - ss_v(2)) / max(med_ms, 1e-9)) * 100.0;
    else
        med_ms = ss_v(2);
        spread_pct = ((ss_v(3) - ss_v(1)) / max(med_ms, 1e-9)) * 100.0;
    end
    min_ms = ss_v(1);

    fprintf('__NKP_ROW__ %s %s %s %s %d %.6f %.6f %.2f %.12g\n', ...
        cat_name, op_name, tier_name, shape_desc, iters, med_ms, min_ms, spread_pct, chk);
end

function M = make_det_mat(r, c)
    ii = (1:r)';
    jj = (1:c);
    M = 0.55 * sin(ii * 0.71 + jj * 1.13) + 0.35 * cos(ii * 1.29 - jj * 0.53);
end

function x = make_sig_1d(n)
    k = (0:n-1)';
    x = 0.75 * sin(0.11 * k) + 0.45 * cos(0.37 * k + 0.2) + 0.25 * sin(0.83 * k);
end

% =========================================================================
% 27 Atomic Toolbox Benchmark Kernels
% =========================================================================
function [chk, sink] = k_filtfilt_sos(iters, sos, g, x)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        y = filtfilt(sos, g, x);
        res = y(10) + y(end - 10) + sum(y(1:min(64, numel(y))));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_pwelch(iters, x, win, nov, nfft)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        p = pwelch(x, win, nov, nfft);
        res = sum(p) + p(2);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_resample(iters, x)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        y = resample(x, 3, 4);
        res = y(5) + y(end - 5) + sum(y(1:min(32, numel(y))));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_xcorr(iters, x, y)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        c = xcorr(x, y);
        res = c(1) + c(end) + max(c);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_normcdf(iters, x)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        p = normcdf(x, 0.25, 1.2);
        res = sum(p) + p(1) + p(end);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_prctile(iters, M, qs)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        Q = prctile(M, qs, 1);
        res = sum(Q(:));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_pca(iters, X)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        [~, ~, latent] = pca(X);
        res = sum(latent);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_pdist(iters, X)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        d = pdist(X, 'euclidean');
        res = sum(d) + d(1);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_imfilter(iters, I, h)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        J = imfilter(I, h, 'replicate');
        res = J(2, 2) + J(end-1, end-1) + sum(J(:, 1));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_medfilt2(iters, I)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        J = medfilt2(I, [3, 3], 'symmetric');
        res = J(2, 2) + J(end-1, end-1) + sum(J(:, 2));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_imdilate(iters, I, se)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        J = imdilate(I, se);
        res = J(3, 3) + J(end-2, end-2) + sum(J(:, 3));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_imresize(iters, I)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        J = imresize(I, 1.5, 'bicubic');
        res = J(2, 2) + J(end-1, end-1) + sum(J(:, 1));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_qam16(iters, bits)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        s = qammod(bits, 16, 'gray', 'InputType', 'bit', 'UnitAveragePower', true);
        llr = qamdemod(s, 16, 'gray', 'OutputType', 'approxllr', 'UnitAveragePower', true, 'NoiseVariance', 0.1);
        res = sum(abs(s)) + sum(llr(1:min(64, numel(llr))));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_viterbi(iters, bits, trel)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        c = convenc(bits, trel);
        d = vitdec(c, trel, 32, 'term', 'hard');
        res = double(sum(d));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_ofdm(iters, G, nulls)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        w = ofdmmod(G, 64, 16, nulls);
        R = ofdmdemod(w, 64, 16, 0, nulls);
        res = real(R(1, 1)) + abs(R(end, end)) + sum(abs(w(1:64)));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_lqr(iters, A, B, Q, R)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        [K, S] = lqr(A, B, Q, R);
        res = trace(S) + sum(K(:));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_lsim(iters, sys_ct, uv, tv)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        y = lsim(sys_ct, uv, tv);
        res = y(end) + sum(y(1:min(64, numel(y))));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_freqresp(iters, sys_mimo, wv)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        H = freqresp(sys_mimo, wv);
        res = sum(abs(H(:)));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_wavedec1(iters, x)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        [c, l] = wavedec(x, 4, 'sym4');
        xr = waverec(c, l, 'sym4');
        res = xr(3) + xr(end-2) + norm(c(1:min(64, numel(c))));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_wavedec2(iters, I)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        [c, s] = wavedec2(I, 3, 'db2');
        res = c(1) + c(end) + double(s(1, 1)) + sum(abs(c(1:min(128, numel(c)))));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_modwt(iters, x)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        W = modwt(x, 'sym4', 4);
        res = sum(W(:, 1)) + sum(W(:, end)) + W(2, 5);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_melspec(iters, x, fs, win)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        S = melSpectrogram(x, fs, 'Window', win, 'OverlapLength', 256, 'NumBands', 32);
        res = sum(S(:));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_mfcc(iters, x, fs, win)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        c = mfcc(x, fs, 'Window', win, 'OverlapLength', 256, 'NumCoeffs', 13);
        res = sum(c(:));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_quadprog(iters, H, f, Aeq, lb, ub, opts)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        [x, fval] = quadprog(H, f, [], [], Aeq, 1.0, lb, ub, [], opts);
        res = fval + x(1) + x(end);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_lsqnonlin(iters, td, yd, opts)
    sink = 0.0; chk = 0.0;
    p0 = [1.0; 0.5; 0.2];
    for it = 1:iters
        p = lsqnonlin(@(q) q(1) * exp(-q(2) * td) + q(3) - yd, p0, [0; 0; 0], [10; 10; 10], opts);
        res = sum(p);
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_sym_poly(iters, x_s, d)
    sink = 0.0; chk = 0.0;
    for it = 1:iters
        p = expand((x_s + 1)^d - (x_s - 1)^d);
        dp = diff(p, x_s);
        res = double(subs(dp, x_s, 0.5));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end

function [chk, sink] = k_sym_jacobian(iters, qv)
    sink = 0.0; chk = 0.0;
    n = numel(qv);
    pts = (1:n)' * 0.1;
    for it = 1:iters
        f = sin(qv) + 0.5 * (qv .^ 2) - circshift(qv, 1);
        J = jacobian(f, qv);
        Jn = double(subs(J, qv, pts));
        res = trace(Jn) + sum(Jn(:));
        if it == 1, chk = res; end
        sink = sink + res;
    end
end
