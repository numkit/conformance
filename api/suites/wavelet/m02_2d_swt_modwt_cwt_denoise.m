% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Wavelet 02 — 2-D DWT, SWT, MODWT, CWT & Wavelet Denoising/Thresholding (16 fns).

% Deterministic 1-D and 2-D signal fixtures (NEVER call cwt/wdenoise with nout == 0!)
[rr, cc] = ndgrid(1:16, 1:16);
X2d = sin(2 * pi * rr / 8) .* cos(2 * pi * cc / 12) + 0.2 * ((rr - cc) / 16);
X2d_odd = X2d(1:13, 1:15);
try; [LoD2, HiD2, LoR2, HiR2] = wfilters('db2'); catch; end
try; [C2, S2] = wavedec2(X2d, 2, 'db2'); catch; end

t64  = (0:63)';
x64  = sin(2 * pi * t64 / 16) + 0.4 * cos(2 * pi * t64 / 5);
t128 = (0:127)';
x128_clean = sin(2 * pi * t128 / 32) + 0.5 * sin(2 * pi * t128 / 12);
x128_noisy = x128_clean + 0.12 * cos(19.0 * t128) + 0.08 * sin(31.0 * t128);

%% ========================================================================
%% dwt2, idwt2, wavedec2, waverec2, appcoef2, detcoef2
%% ========================================================================
nk_probe('dwt2', 'A', 'wname_db2_nout4',  4, @() dwt2(X2d, 'db2'));
nk_probe('dwt2', 'A', 'explicit_filters', 4, @() dwt2(X2d, LoD2, HiD2));
nk_probe('dwt2', 'B', 'mode_per',         4, @() dwt2(X2d, 'haar', 'mode', 'per'));
nk_probe('dwt2', 'D', 'odd_rect_sym2',    4, @() dwt2(X2d_odd, 'sym2'));
nk_probe_err('dwt2', 'E', 'bad_wname',    4, @() dwt2(X2d, '__bad__'));
nk_probe_err('dwt2', 'E', 'bad_mode',     4, @() dwt2(X2d, 'db2', 'mode', '__bad__'));

try; [cA2, cH2, cV2, cD2] = dwt2(X2d, 'db2'); catch; end
try; [cAo, cHo, cVo, cDo] = dwt2(X2d_odd, 'db2'); catch; end
nk_probe('idwt2', 'A', 'wname_roundtrip',  1, @() idwt2(cA2, cH2, cV2, cD2, 'db2'));
nk_probe('idwt2', 'A', 'explicit_sz_odd',  1, @() idwt2(cAo, cHo, cVo, cDo, 'db2', size(X2d_odd)));
nk_probe('idwt2', 'A', 'explicit_filters', 1, @() idwt2(cA2, cH2, cV2, cD2, LoR2, HiR2, size(X2d)));
nk_probe('idwt2', 'B', 'mode_per_rec',     1, @() h_idwt2_per_rec(X2d));
nk_probe('idwt2', 'D', 'approx_only_empty', 1, @() idwt2(cA2, [], [], [], 'db2', size(X2d)));
nk_probe_err('idwt2', 'E', 'sz_mismatch',  1, @() idwt2(cA2, cH2(1:end-1, :), cV2, cD2, 'db2'));

nk_probe('wavedec2', 'A', 'lev2_db2',     2, @() wavedec2(X2d, 2, 'db2'));
nk_probe('wavedec2', 'A', 'explicit_flt', 2, @() wavedec2(X2d, 2, LoD2, HiD2));
nk_probe('wavedec2', 'D', 'odd_rect_lev2', 2, @() wavedec2(X2d_odd, 2, 'haar'));
nk_probe_err('wavedec2', 'E', 'arg1_err', 2, @() wavedec2(X2d));
nk_probe_err('wavedec2', 'E', 'bad_wname', 2, @() wavedec2(X2d, 2, '__bad__'));

nk_probe('waverec2', 'A', 'wname_rec',    1, @() waverec2(C2, S2, 'db2'));
nk_probe('waverec2', 'A', 'explicit_flt', 1, @() waverec2(C2, S2, LoR2, HiR2));
nk_probe('waverec2', 'D', 'odd_rect_rec', 1, @() h_wavedec2_roundtrip(X2d_odd, 2, 'sym2'));
nk_probe_err('waverec2', 'E', 'bad_s_mat', 1, @() waverec2(C2, [1, 2], 'db2'));

nk_probe('appcoef2', 'A', 'deepest_def',  1, @() appcoef2(C2, S2, 'db2'));
nk_probe('appcoef2', 'A', 'level_1',      1, @() appcoef2(C2, S2, 'db2', 1));
nk_probe('appcoef2', 'A', 'level_0_full', 1, @() appcoef2(C2, S2, 'db2', 0));
nk_probe('appcoef2', 'A', 'explicit_flt', 1, @() appcoef2(C2, S2, LoR2, HiR2, 1));
nk_probe_err('appcoef2', 'E', 'lev_gt_max', 1, @() appcoef2(C2, S2, 'db2', 5));

nk_probe('detcoef2', 'A', 'horiz_lev1',   1, @() detcoef2('h', C2, S2, 1));
nk_probe('detcoef2', 'B', 'vert_lev2',    1, @() detcoef2('v', C2, S2, 2));
nk_probe('detcoef2', 'B', 'diag_lev1',    1, @() detcoef2('d', C2, S2, 1));
nk_probe('detcoef2', 'B', 'compact_c',    1, @() detcoef2('c', C2, S2, 2));
nk_probe('detcoef2', 'C', 'all_nout3',    3, @() detcoef2('all', C2, S2, 1));
nk_probe_err('detcoef2', 'E', 'bad_dir',  1, @() detcoef2('z', C2, S2, 1));
nk_probe_err('detcoef2', 'E', 'lev_gt_max', 1, @() detcoef2('h', C2, S2, 5));

%% ========================================================================
%% swt, iswt, modwt, imodwt
%% ========================================================================
nk_probe('swt', 'A', 'swc_1out_lev3',    1, @() swt(x64, 3, 'db2'));
nk_probe('swt', 'A', 'explicit_filters', 1, @() swt(x64, 2, LoD2, HiD2));
nk_probe('swt', 'C', 'swa_swd_nout2',    2, @() swt(x64, 3, 'sym2'));
nk_probe('swt', 'D', 'row_vec_in',       1, @() swt(x64', 2, 'haar'));
nk_probe_err('swt', 'E', 'non_pow2_div', 1, @() swt(x64(1:30), 3, 'db2'));
nk_probe_err('swt', 'E', 'bad_wname',    1, @() swt(x64, 2, '__bad__'));

try; swc_db2 = swt(x64, 3, 'db2'); catch; end
try; [swa_s2, swd_s2] = swt(x64, 3, 'sym2'); catch; end
nk_probe('iswt', 'A', 'from_swc_1arg',   1, @() iswt(swc_db2, 'db2'));
nk_probe('iswt', 'A', 'from_swa_swd',    1, @() iswt(swa_s2, swd_s2, 'sym2'));
nk_probe('iswt', 'A', 'explicit_filters', 1, @() iswt(swc_db2, LoR2, HiR2));
nk_probe('iswt', 'D', 'exact_rec_check', 1, @() max(abs(iswt(swc_db2, 'db2') - x64')) < 1e-10);
nk_probe_err('iswt', 'E', 'bad_wname',   1, @() iswt(swc_db2, '__bad__'));

nk_probe('modwt', 'A', 'default_sym4',   1, @() modwt(x64));
nk_probe('modwt', 'A', 'wname_lev3',     1, @() modwt(x64, 'db2', 3));
nk_probe('modwt', 'B', 'reflection_bnd', 1, @() modwt(x64, 'sym4', 2, 'reflection'));
nk_probe('modwt', 'D', 'prime_len_sig',  1, @() modwt(x64(1:37), 'haar', 3));
nk_probe_err('modwt', 'E', 'lev_too_big', 1, @() modwt(x64(1:16), 'db2', 10));

try; w_mod_def = modwt(x64); catch; end
try; w_mod_db2 = modwt(x64, 'db2', 3); catch; end
try; w_mod_ref = modwt(x64, 'sym4', 2, 'reflection'); catch; end
nk_probe('imodwt', 'A', 'default_rec',    1, @() imodwt(w_mod_def));
nk_probe('imodwt', 'A', 'wname_db2_rec',  1, @() imodwt(w_mod_db2, 'db2'));
nk_probe('imodwt', 'B', 'reflection_rec', 1, @() imodwt(w_mod_ref, 'sym4', 'reflection'));
nk_probe('imodwt', 'D', 'exact_rec_err',  1, @() max(abs(imodwt(w_mod_db2, 'db2')' - x64)) < 1e-11);
nk_probe_err('imodwt', 'E', 'arg0_err',   1, @() imodwt());

%% ========================================================================
%% cwt (NEVER call with nout == 0!)
%% ========================================================================
nk_probe('cwt', 'A', 'default_morse',    1, @() cwt(x128_clean), 1e-7);
nk_probe('cwt', 'A', 'with_fs_nout2',    2, @() cwt(x128_clean, 100), 1e-7);
nk_probe('cwt', 'B', 'amor_wavelet',     2, @() cwt(x128_clean, 'amor', 100), 1e-7);
nk_probe('cwt', 'B', 'bump_wavelet',     2, @() cwt(x128_clean, 'bump', 100), 1e-7);
nk_probe('cwt', 'B', 'nv_voices_per_oct', 2, @() cwt(x128_clean, 100, 'VoicesPerOctave', 12), 1e-7);
nk_probe('cwt', 'C', 'nout3_wt_f_coi',   3, @() cwt(x128_clean, 'morse', 100), 1e-7);
nk_probe_err('cwt', 'E', 'bad_wname',    1, @() cwt(x128_clean, '__bad_wavelet__'));
nk_probe_err('cwt', 'E', 'neg_fs_err',   2, @() cwt(x128_clean, -50));

%% ========================================================================
%% wthresh, wentropy, wnoisest, ddencmp, wdenoise
%% ========================================================================
v_thr = [-3.0, -1.0, -0.4, 0.0, 0.4, 1.0, 2.5];
nk_probe('wthresh', 'A', 'soft_s',       1, @() wthresh(v_thr, 's', 1.0));
nk_probe('wthresh', 'B', 'hard_h',       1, @() wthresh(v_thr, 'h', 1.0));
nk_probe('wthresh', 'D', 'mat_2d_soft',  1, @() wthresh([-2.0, 0.3; 0.5, 3.0], 's', 0.5));
nk_probe('wthresh', 'D', 'zero_thresh',  1, @() wthresh(v_thr, 'h', 0.0));
nk_probe_err('wthresh', 'E', 'bad_sorh', 1, @() wthresh(v_thr, 'z', 1.0));

nk_probe('wentropy', 'A', 'modern_default',   1, @() wentropy(x64), 1e-8);
nk_probe('wentropy', 'B', 'nv_renyi_exp2',    1, @() wentropy(x64, 'Entropy', 'Renyi', 'Exponent', 2), 1e-8);
nk_probe('wentropy', 'B', 'nv_tsallis_lev3',  1, @() wentropy(x64, 'Entropy', 'Tsallis', 'Level', 3), 1e-8);
nk_probe('wentropy', 'B', 'legacy_shannon',   1, @() wentropy([0.5, -1.2, 2.0, 0.0, -0.8], 'shannon'));
nk_probe('wentropy', 'B', 'legacy_logenergy', 1, @() wentropy([0.5, -1.2, 2.0, 0.8], 'log energy'));
nk_probe('wentropy', 'B', 'legacy_threshold', 1, @() wentropy([0.5, -1.2, 2.0, 0.1], 'threshold', 0.6));
nk_probe('wentropy', 'B', 'legacy_norm_p',    1, @() wentropy([0.5, -1.2, 2.0, 0.1], 'norm', 1.5));
nk_probe_err('wentropy', 'E', 'bad_nv_ent',   1, @() wentropy(x64, 'Entropy', '__BadEntropy__'));

try; [c_n, l_n] = wavedec(x128_noisy, 3, 'db2'); catch; end
nk_probe('wnoisest', 'A', 'cl_all_levs',  1, @() wnoisest(c_n, l_n, [1, 2, 3]));
nk_probe('wnoisest', 'A', 'cl_single_l1', 1, @() wnoisest(c_n, l_n, 1));
nk_probe('wnoisest', 'D', 'cell_coeffs',  1, @() wnoisest(detcoef(c_n, l_n, [1, 2], 'cells')));
nk_probe('wnoisest', 'D', 'vec_direct',   1, @() wnoisest(detcoef(c_n, l_n, 1)));
nk_probe_err('wnoisest', 'E', 'arg0_err', 1, @() wnoisest());

nk_probe('ddencmp', 'A', 'den_wv_1d',     3, @() ddencmp('den', 'wv', x128_noisy));
nk_probe('ddencmp', 'B', 'cmp_wv_1d',     3, @() ddencmp('cmp', 'wv', x128_noisy));
nk_probe('ddencmp', 'C', 'den_wp_nout4',  4, @() ddencmp('den', 'wp', x128_noisy));
nk_probe('ddencmp', 'D', 'cmp_wv_2d',     3, @() ddencmp('cmp', 'wv', X2d));
nk_probe_err('ddencmp', 'E', 'bad_opt1',  3, @() ddencmp('__bad__', 'wv', x128_noisy));
nk_probe_err('ddencmp', 'E', 'bad_opt2',  3, @() ddencmp('den', '__bad__', x128_noisy));

nk_probe('wdenoise', 'A', 'default_1arg',     1, @() wdenoise(x128_noisy), 1e-5);
nk_probe('wdenoise', 'A', 'explicit_lev3',    1, @() wdenoise(x128_noisy, 3), 1e-5);
nk_probe('wdenoise', 'B', 'univ_soft_db2',    1, @() wdenoise(x128_noisy, 3, 'Wavelet', 'db2', 'DenoisingMethod', 'UniversalThreshold', 'ThresholdRule', 'Soft'), 1e-8);
nk_probe('wdenoise', 'B', 'sure_hard_sym4',   1, @() wdenoise(x128_noisy, 3, 'Wavelet', 'sym4', 'DenoisingMethod', 'SURE', 'ThresholdRule', 'Hard'), 1e-8);
nk_probe('wdenoise', 'B', 'noise_lev_dep',    1, @() wdenoise(x128_noisy, 2, 'DenoisingMethod', 'UniversalThreshold', 'NoiseEstimate', 'LevelDependent'), 1e-8);
nk_probe('wdenoise', 'D', 'matrix_cols_2ch',  1, @() wdenoise([x128_noisy, 0.5 * x128_noisy], 2, 'DenoisingMethod', 'UniversalThreshold'), 1e-8);
nk_probe_err('wdenoise', 'E', 'bad_method',   1, @() wdenoise(x128_noisy, 2, 'DenoisingMethod', '__BadMethod__'));

%% ========================================================================
%% Local Canonical Helpers
%% ========================================================================
function Y = h_wavedec2_roundtrip(X, lev, wname)
    [c, s] = wavedec2(X, lev, wname);
    Y = waverec2(c, s, wname);
end

function Y = h_idwt2_per_rec(X)
    [cAp, cHp, cVp, cDp] = dwt2(X, 'haar', 'mode', 'per');
    Y = idwt2(cAp, cHp, cVp, cDp, 'haar', size(X), 'mode', 'per');
end
