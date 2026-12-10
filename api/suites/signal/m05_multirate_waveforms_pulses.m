% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Signal 05 — Multirate Resampling, Convenience Filters, Waveforms, Modulation & Pulse Metrics.
% NOTE: Every probe uses nout >= 1 to guarantee zero MATLAB figure plots open.

F = nk_api_fixtures();

% Compact deterministic signals
fs     = 1000;
t64    = (0:63)' / fs;
sig64  = sin(2 * pi * 50 * t64) + 0.5 * cos(2 * pi * 210 * t64);
t256   = (0:255)' / fs;
sig256 = sin(2 * pi * 50 * t256) + 0.5 * cos(2 * pi * 210 * t256);
sig32  = sig64(1:32);
sig16  = sig64(1:16);
t32    = t64(1:32);

% Waveform & modulation grids
tw     = (0:31)' / 100;
tp     = (-1:0.25:1)';
tg     = (-0.01:0.002:0.01)';
t_pt   = (0:0.05:1)';
x_mod  = 0.4 * sin(2 * pi * 20 * t64);
y_am   = modulate(x_mod, 200, fs, 'amdsb-sc');

% shiftdata / unshiftdata roundtrip fixture
[x_sh, perm_sh, nsh] = shiftdata(F.mat, 2);

% Crisp 3-pulse trapezoidal waveform (198 samples at 1000 Hz, levels 0 and 5)
ramp_up    = (1:4)' * 1.0;
ramp_dn    = (4:-1:1)' * 1.0;
sig_pulses = [zeros(15, 1); ramp_up; 5 * ones(25, 1); ramp_dn; ...
              zeros(25, 1); ramp_up; 5 * ones(25, 1); ramp_dn; ...
              zeros(25, 1); ramp_up; 5 * ones(25, 1); ramp_dn; zeros(34, 1)];
tp200      = (0:numel(sig_pulses)-1)' / fs;

% Underdamped step + pulse waveform for overshoot, undershoot & settlingtime
t_ring    = (0:99)' / fs;
k35       = (1:35)';
sig_ring  = [zeros(20, 1); [1.0; 2.5; 4.0; 5.6; 5.3]; ...
             5.0 + 0.4 * exp(-0.25 * k35) .* cos(0.9 * k35); ...
             [4.0; 2.5; 1.0; -0.5; -0.2]; ...
             -0.3 * exp(-0.25 * k35) .* cos(0.9 * k35)];
sig_step1 = sig_ring(1:60);
t_step1   = t_ring(1:60);

%% ========================================================================
%% Multirate, Resampling, Buffering & Dimension Shifting
%% ========================================================================
nk_probe('resample', 'A', 'up3_dn2',         1, @() resample(sig32, 3, 2), 1e-7);
nk_probe('resample', 'A', 'n_beta',          1, @() resample(sig32, 2, 3, 5, 6.0), 1e-7);
nk_probe('resample', 'B', 'dim2_nv',         1, @() resample([sig16.'; -sig16.'], 3, 2, 'Dimension', 2), 1e-7);
nk_probe('resample', 'B', 'tx_pchip_chr',    2, @() resample(sig32, t32, 500, 'pchip'), 1e-7);
nk_probe('resample', 'B', 'tx_spline_str',   2, @() resample(sig32, t32, 500, "spline"), 1e-7);
nk_probe('resample', 'C', 'out2_y_b',        2, @() resample(sig32, 3, 2), 1e-7);
nk_probe('resample', 'D', 'row_vec',         1, @() resample(sig16.', 3, 2), 1e-7);
nk_probe_err('resample', 'E', 'neg_p_err',   1, @() resample(sig32, -2, 3));

nk_probe('decimate', 'A', 'iir_def',         1, @() decimate(sig64, 4), 1e-7);
nk_probe('decimate', 'A', 'iir_ord4',        1, @() decimate(sig64, 4, 4), 1e-7);
nk_probe('decimate', 'B', 'fir_def_chr',     1, @() decimate(sig64, 4, 'fir'), 1e-7);
nk_probe('decimate', 'B', 'fir_ord16_str',   1, @() decimate(sig64, 4, 16, "fir"), 1e-7);
nk_probe('decimate', 'D', 'row_vec',         1, @() decimate(sig64.', 4, 'fir'), 1e-7);
nk_probe_err('decimate', 'E', 'neg_r_err',   1, @() decimate(sig64, -2));

nk_probe('interp', 'A', 'r3_def',            1, @() interp(sig16, 3), 1e-7);
nk_probe('interp', 'A', 'r3_l3_a05',         1, @() interp(sig16, 3, 3, 0.5), 1e-7);
nk_probe('interp', 'C', 'out2_y_b',          2, @() interp(sig16, 2), 1e-7);
nk_probe('interp', 'D', 'row_vec',           1, @() interp(sig16.', 2), 1e-7);
nk_probe_err('interp', 'E', 'zero_r_err',    1, @() interp(sig16, 0));

nk_probe('interpft', 'A', 'up_24',           1, @() interpft(sig16, 24), 1e-8);
nk_probe('interpft', 'A', 'dn_12',           1, @() interpft(sig16, 12), 1e-8);
nk_probe('interpft', 'A', 'mat_dim2',        1, @() interpft(F.mat, 6, 2), 1e-8);
nk_probe('interpft', 'D', 'cplx_row',        1, @() interpft(F.cplx_row, 8), 1e-8);
nk_probe_err('interpft', 'E', 'bad_dim',     1, @() interpft(sig16, 8, 0));

nk_probe('downsample', 'A', 'vec_n3',        1, @() downsample(1:10, 3));
nk_probe('downsample', 'A', 'vec_phase1',    1, @() downsample(1:10, 3, 1));
nk_probe('downsample', 'D', 'mat_rows',      1, @() downsample(F.mat, 2));
nk_probe('downsample', 'D', 'cplx_row',      1, @() downsample(F.cplx_row, 2, 1));
nk_probe_err('downsample', 'E', 'bad_ph',    1, @() downsample(1:10, 3, 3));

nk_probe('upsample', 'A', 'vec_n3',          1, @() upsample(1:5, 3));
nk_probe('upsample', 'A', 'vec_phase2',      1, @() upsample(1:5, 3, 2));
nk_probe('upsample', 'D', 'mat_rows',        1, @() upsample(F.mat, 2));
nk_probe('upsample', 'D', 'cplx_row',        1, @() upsample(F.cplx_row, 2, 1));
nk_probe_err('upsample', 'E', 'bad_ph',      1, @() upsample(1:5, 3, 3));

nk_probe('buffer', 'A', 'no_ovlp',           1, @() buffer(1:10, 4));
nk_probe('buffer', 'A', 'ovlp2',             1, @() buffer(1:10, 4, 2));
nk_probe('buffer', 'B', 'nodelay_chr',       1, @() buffer(1:10, 4, 2, 'nodelay'));
nk_probe('buffer', 'B', 'init_vec',          1, @() buffer(1:10, 4, 1, 99));
nk_probe('buffer', 'C', 'out2_y_z',          2, @() buffer(1:9, 4, 1));
nk_probe_err('buffer', 'E', 'p_ge_n',        1, @() buffer(1:10, 4, 4));

nk_probe('shiftdata', 'A', 'auto_row',       3, @() shiftdata(F.row));
nk_probe('shiftdata', 'A', 'mat_dim2',       3, @() shiftdata(F.mat, 2));
nk_probe('shiftdata', 'A', 'nd3_dim3',       3, @() shiftdata(F.nd3, 3));
nk_probe_err('shiftdata', 'E', 'arg0_err',   1, @() shiftdata());

nk_probe('unshiftdata', 'A', 'restore_mat',  1, @() unshiftdata(x_sh, perm_sh, nsh));
nk_probe('unshiftdata', 'A', 'restore_col',  1, @() unshiftdata(F.col, [], 0));
nk_probe('unshiftdata', 'D', 'restore_row',  1, @() unshiftdata(F.row.', [], 1));
nk_probe_err('unshiftdata', 'E', 'arg0_err', 1, @() unshiftdata());

%% ========================================================================
%% Convenience Digital Filters (lowpass, highpass, bandpass, bandstop)
%% ========================================================================
nk_probe('lowpass', 'A', 'norm_iir',         1, @() lowpass(sig64, 0.3, 'ImpulseResponse', 'iir'), 1e-6);
nk_probe('lowpass', 'B', 'fs_iir_steep',     1, @() lowpass(sig64, 120, fs, 'ImpulseResponse', 'iir', 'Steepness', 0.8), 1e-6);
nk_probe('lowpass', 'B', 'fs_fir_str',       1, @() lowpass(sig64, 120, fs, "ImpulseResponse", "fir", "Steepness", 0.5, "StopbandAttenuation", 40), 1e-6);
nk_probe('lowpass', 'D', 'mat_cols',         1, @() lowpass([sig64, 0.5 * sig64], 0.3, 'ImpulseResponse', 'iir'), 1e-6);
nk_probe_err('lowpass', 'E', 'wpass_ge1',    1, @() lowpass(sig64, 1.2, 'ImpulseResponse', 'iir'));

nk_probe('highpass', 'A', 'norm_iir',        1, @() highpass(sig64, 0.35, 'ImpulseResponse', 'iir'), 1e-6);
nk_probe('highpass', 'B', 'fs_iir_steep',    1, @() highpass(sig64, 150, fs, 'ImpulseResponse', 'iir', 'Steepness', 0.8), 1e-6);
nk_probe('highpass', 'B', 'fs_fir_str',      1, @() highpass(sig256, 150, fs, "ImpulseResponse", "fir", "Steepness", 0.5, "StopbandAttenuation", 30), 1e-6);
nk_probe_err('highpass', 'E', 'wpass_ge1',   1, @() highpass(sig64, 1.5));

nk_probe('bandpass', 'A', 'norm_iir',        1, @() bandpass(sig64, [0.2, 0.5], 'ImpulseResponse', 'iir'), 1e-6);
nk_probe('bandpass', 'B', 'fs_iir_steep',    1, @() bandpass(sig64, [80, 220], fs, 'ImpulseResponse', 'iir', 'Steepness', 0.8), 1e-6);
nk_probe('bandpass', 'B', 'fs_fir_str',      1, @() bandpass(sig256, [80, 220], fs, "ImpulseResponse", "fir", "Steepness", 0.5, "StopbandAttenuation", 30), 1e-6);
nk_probe_err('bandpass', 'E', 'bad_band',    1, @() bandpass(sig64, [0.6, 0.2], 'ImpulseResponse', 'iir'));

nk_probe('bandstop', 'A', 'norm_iir',        1, @() bandstop(sig64, [0.2, 0.5], 'ImpulseResponse', 'iir'), 1e-6);
nk_probe('bandstop', 'B', 'fs_iir_steep',    1, @() bandstop(sig64, [100, 250], fs, 'ImpulseResponse', 'iir', 'Steepness', 0.8), 1e-6);
nk_probe('bandstop', 'B', 'fs_fir_str',      1, @() bandstop(sig256, [100, 250], fs, "ImpulseResponse", "fir", "Steepness", 0.5, "StopbandAttenuation", 30), 1e-6);
nk_probe_err('bandstop', 'E', 'bad_band',    1, @() bandstop(sig64, [0.6, 0.2], 'ImpulseResponse', 'iir'));

%% ========================================================================
%% Waveform Generation, Modulation & Uniform Quantization
%% ========================================================================
nk_probe('chirp', 'A', 'linear_def',         1, @() chirp(tw, 10, 0.3, 40));
nk_probe('chirp', 'B', 'quad_phi',           1, @() chirp(tw, 10, 0.3, 40, 'quadratic', 45));
nk_probe('chirp', 'B', 'quad_concave',       1, @() chirp(tw, 5, 0.3, 40, 'quadratic', 0, 'concave'));
nk_probe('chirp', 'B', 'log_str',            1, @() chirp(tw, 5, 0.3, 40, "logarithmic"));
nk_probe_err('chirp', 'E', 'bad_method',     1, @() chirp(tw, 10, 0.3, 40, '__bad__'));

nk_probe('sawtooth', 'A', 'def_ramp',        1, @() sawtooth(2 * pi * 5 * tw), 1e-9);
nk_probe('sawtooth', 'A', 'sym_tri',         1, @() sawtooth(2 * pi * 5 * tw, 0.5), 1e-9);
nk_probe('sawtooth', 'D', 'row_asym',        1, @() sawtooth(2 * pi * 5 * tw.', 0.2), 1e-9);
nk_probe_err('sawtooth', 'E', 'xmax_gt1',    1, @() sawtooth(2 * pi * 5 * tw, 1.5));

nk_probe('square', 'A', 'def_duty50',        1, @() square(2 * pi * 5 * tw));
nk_probe('square', 'A', 'duty25',            1, @() square(2 * pi * 5 * tw, 25));
nk_probe('square', 'D', 'row_duty75',        1, @() square(2 * pi * 5 * tw.', 75));
nk_probe_err('square', 'E', 'arg0_err',      1, @() square());

nk_probe('diric', 'A', 'odd_n5',             1, @() diric([-1, -0.5, 0, 0.5, 1], 5), 1e-9);
nk_probe('diric', 'A', 'even_n6',            1, @() diric([-1; 0; 1], 6), 1e-9);
nk_probe('diric', 'D', 'mat_n4',             1, @() diric(F.mat, 4), 1e-9);
nk_probe_err('diric', 'E', 'zero_n_err',     1, @() diric([0, 1], 0));

nk_probe('sinc', 'A', 'vec_zeros',           1, @() sinc([-2, -1, -0.5, 0, 0.5, 1, 2]), 1e-9);
nk_probe('sinc', 'D', 'mat_in',              1, @() sinc(F.mat), 1e-9);
nk_probe('sinc', 'D', 'single_in',           1, @() sinc(single([-1, 0, 0.5])), 1e-6);
nk_probe('sinc', 'D', 'cplx_in',             1, @() sinc(F.cplx_row), 1e-9);
nk_probe_err('sinc', 'E', 'arg0_err',        1, @() sinc());

nk_probe('rectpuls', 'A', 'def_w1',          1, @() rectpuls(tp));
nk_probe('rectpuls', 'A', 'w06',             1, @() rectpuls(tp, 0.6));
nk_probe('rectpuls', 'D', 'row_w12',         1, @() rectpuls(tp.', 1.2));
nk_probe_err('rectpuls', 'E', 'arg0_err',    1, @() rectpuls());

nk_probe('tripuls', 'A', 'def_w1_s0',        1, @() tripuls(tp));
nk_probe('tripuls', 'A', 'w12',              1, @() tripuls(tp, 1.2));
nk_probe('tripuls', 'A', 'w12_skew',         1, @() tripuls(tp, 1.2, -0.5));
nk_probe_err('tripuls', 'E', 'bad_skew',     1, @() tripuls(tp, 1.0, 2.0));

nk_probe('gauspuls', 'A', 'fc_bw',           1, @() gauspuls(tg, 500, 0.6), 1e-9);
nk_probe('gauspuls', 'B', 'cutoff_chr',      1, @() gauspuls('cutoff', 500, 0.6, -6, -40), 1e-9);
nk_probe('gauspuls', 'C', 'out3_iqe',        3, @() gauspuls(tg, 500, 0.6, -6), 1e-9);
nk_probe_err('gauspuls', 'E', 'neg_fc',      1, @() gauspuls(tg, -500, 0.6));

nk_probe('gmonopuls', 'A', 'col_fc500',      1, @() gmonopuls(tg, 500), 1e-9);
nk_probe('gmonopuls', 'B', 'cutoff_chr',     1, @() gmonopuls('cutoff', 500), 1e-9);
nk_probe('gmonopuls', 'D', 'row_fc250',      1, @() gmonopuls(tg.', 250), 1e-9);
nk_probe_err('gmonopuls', 'E', 'neg_fc',     1, @() gmonopuls(tg, -100));

nk_probe('pulstran', 'A', 'rect_chr',        1, @() pulstran(t_pt, [0.2, 0.6], 'rectpuls', 0.15), 1e-9);
nk_probe('pulstran', 'A', 'tri_amp_mat',     1, @() pulstran(t_pt, [0.2, 0.8; 0.6, 0.5], 'tripuls', 0.2), 1e-9);
nk_probe('pulstran', 'B', 'gaus_chr',        1, @() pulstran(t_pt, [0.2, 0.6], 'gauspuls', 20, 0.5), 1e-9);
nk_probe('pulstran', 'D', 'fn_handle',       1, @() pulstran(t_pt, [0.25, 0.75], @rectpuls, 0.12), 1e-9);
nk_probe_err('pulstran', 'E', 'arg2_err',    1, @() pulstran(t_pt, [0.2, 0.6]));

nk_probe('vco', 'A', 'def_1arg',             1, @() vco(0.5 * sin(2 * pi * 20 * t32)), 1e-8);
nk_probe('vco', 'A', 'fc_fs',                1, @() vco(0.5 * sin(2 * pi * 20 * t32), 200, fs), 1e-8);
nk_probe('vco', 'A', 'frange_fs',            1, @() vco(0.5 * sin(2 * pi * 20 * t32), [100, 300], fs), 1e-8);
nk_probe_err('vco', 'E', 'out_of_range',     1, @() vco([0, 2.5], 200, fs));

nk_probe('modulate', 'A', 'amdsb_sc',        1, @() modulate(x_mod, 200, fs, 'amdsb-sc'), 1e-8);
nk_probe('modulate', 'B', 'amdsb_tc',        1, @() modulate(x_mod, 200, fs, 'amdsb-tc', 0.5), 1e-8);
nk_probe('modulate', 'B', 'fm_opt',          1, @() modulate(x_mod, 200, fs, 'fm', 0.1), 1e-8);
nk_probe('modulate', 'C', 'pm_out2',         2, @() modulate(x_mod, 200, fs, 'pm', 0.5), 1e-8);
nk_probe_err('modulate', 'E', 'bad_meth',    1, @() modulate(x_mod, 200, fs, '__bad__'));

nk_probe('demod', 'A', 'amdsb_sc',           1, @() demod(y_am, 200, fs, 'amdsb-sc'), 1e-7);
nk_probe('demod', 'B', 'fm_opt',             1, @() demod(modulate(x_mod, 200, fs, 'fm', 0.1), 200, fs, 'fm', 0.1), 1e-7);
nk_probe('demod', 'B', 'pm_opt',             1, @() demod(modulate(x_mod, 200, fs, 'pm', 0.5), 200, fs, 'pm', 0.5), 1e-7);
nk_probe('demod', 'C', 'qam_out2',           2, @() demod(modulate(x_mod, 200, fs, 'qam', -x_mod), 200, fs, 'qam'), 1e-7);
nk_probe_err('demod', 'E', 'bad_meth',       1, @() demod(y_am, 200, fs, '__bad__'));

nk_probe('uencode', 'A', 'nb4_def',          1, @() uencode([-1.2, -0.5, 0.0, 0.5, 1.2], 4));
nk_probe('uencode', 'A', 'nb8_v15',          1, @() uencode([-1.2, -0.5, 0.0, 0.5, 1.2], 8, 1.5));
nk_probe('uencode', 'B', 'signed_chr',       1, @() uencode([-0.8, 0.0, 0.8], 8, 1.0, 'signed'));
nk_probe('uencode', 'B', 'unsigned_str',     1, @() uencode([-0.8, 0.0, 0.8], 16, 1.0, "unsigned"));
nk_probe_err('uencode', 'E', 'nb1_err',      1, @() uencode([0.1, 0.5], 1));

nk_probe('udecode', 'A', 'u8_nb4',           1, @() udecode(uint8([0, 4, 8, 12, 15]), 4));
nk_probe('udecode', 'A', 'i8_nb4_v2',        1, @() udecode(int8([-8, -4, 0, 4, 7]), 4, 2.0));
nk_probe('udecode', 'B', 'saturate_chr',     1, @() udecode(uint8([0, 10, 20]), 4, 1.0, 'saturate'));
nk_probe('udecode', 'B', 'wrap_str',         1, @() udecode(uint8([0, 10, 20]), 4, 1.0, "wrap"));
nk_probe_err('udecode', 'E', 'float_err',    1, @() udecode(1.5, 4));

%% ========================================================================
%% Pulse & Transition Metrics (11 functions, always nout >= 1)
%% ========================================================================
nk_probe('statelevels', 'A', 'def_mean',     1, @() statelevels(sig_pulses), 1e-6);
nk_probe('statelevels', 'B', 'nbins_mode',   2, @() statelevels(sig_pulses, 50, 'mode'), 1e-6);
nk_probe('statelevels', 'C', 'out3_l_h_b',   3, @() statelevels(sig_pulses, 32, 'mean'), 1e-6);
nk_probe_err('statelevels', 'E', 'bad_m',    1, @() statelevels(sig_pulses, 32, '__bad__'));

nk_probe('midcross', 'A', 'def_1arg',        1, @() midcross(sig_pulses), 1e-6);
nk_probe('midcross', 'A', 'with_fs',         2, @() midcross(sig_pulses, fs), 1e-6);
nk_probe('midcross', 'B', 'stlvl_tol_nv',    2, @() midcross(sig_pulses, tp200, 'StateLevels', [0, 5], 'Tolerance', 5, 'MidPercentReferenceLevel', 50), 1e-6);
nk_probe_err('midcross', 'E', 'bad_tol',     1, @() midcross(sig_pulses, 'Tolerance', 60));

nk_probe('risetime', 'A', 'def_1arg',        1, @() risetime(sig_pulses), 1e-6);
nk_probe('risetime', 'A', 'with_fs',         1, @() risetime(sig_pulses, fs), 1e-6);
nk_probe('risetime', 'B', 'pctref_nv',       3, @() risetime(sig_pulses, tp200, 'StateLevels', [0, 5], 'PercentReferenceLevels', [20, 80]), 1e-6);
nk_probe('risetime', 'C', 'out5_all',        5, @() risetime(sig_pulses, fs), 1e-6);
nk_probe_err('risetime', 'E', 'bad_pct',     1, @() risetime(sig_pulses, 'PercentReferenceLevels', [80, 20]));

nk_probe('falltime', 'A', 'def_1arg',        1, @() falltime(sig_pulses), 1e-6);
nk_probe('falltime', 'A', 'with_fs',         1, @() falltime(sig_pulses, fs), 1e-6);
nk_probe('falltime', 'B', 'pctref_nv',       3, @() falltime(sig_pulses, tp200, 'StateLevels', [0, 5], 'PercentReferenceLevels', [20, 80]), 1e-6);
nk_probe('falltime', 'C', 'out5_all',        5, @() falltime(sig_pulses, fs), 1e-6);
nk_probe_err('falltime', 'E', 'bad_pct',     1, @() falltime(sig_pulses, 'PercentReferenceLevels', [80, 20]));

nk_probe('slewrate', 'A', 'def_1arg',        1, @() slewrate(sig_pulses), 1e-6);
nk_probe('slewrate', 'A', 'with_fs',         1, @() slewrate(sig_pulses, fs), 1e-6);
nk_probe('slewrate', 'B', 'pctref_nv',       3, @() slewrate(sig_pulses, tp200, 'StateLevels', [0, 5], 'PercentReferenceLevels', [20, 80]), 1e-6);
nk_probe('slewrate', 'C', 'out5_all',        5, @() slewrate(sig_pulses, fs), 1e-6);
nk_probe_err('slewrate', 'E', 'bad_pct',     1, @() slewrate(sig_pulses, 'PercentReferenceLevels', [90, 10]));

nk_probe('settlingtime', 'A', 'd_short8',    1, @() settlingtime(sig_step1, 8), 1e-6);
nk_probe('settlingtime', 'A', 'd_samples',   1, @() settlingtime(sig_step1, 15), 1e-6);
nk_probe('settlingtime', 'A', 'fs_d_sec',    3, @() settlingtime(sig_step1, fs, 0.015), 1e-6);
nk_probe('settlingtime', 'B', 'tvec_nv',     3, @() settlingtime(sig_step1, t_step1, 0.015, 'StateLevels', [0, 5], 'Tolerance', 2), 1e-6);
nk_probe_err('settlingtime', 'E', 'neg_d',   1, @() settlingtime(sig_step1, -5));

nk_probe('overshoot', 'A', 'def_1arg',       1, @() overshoot(sig_ring), 1e-6);
nk_probe('overshoot', 'A', 'with_fs',        1, @() overshoot(sig_ring, fs), 1e-6);
nk_probe('overshoot', 'B', 'post_stlvl',     3, @() overshoot(sig_ring, t_ring, 'StateLevels', [0, 5], 'Region', 'Postshoot'), 1e-6);
nk_probe('overshoot', 'B', 'pre_str',        1, @() overshoot(sig_ring, fs, "StateLevels", [0, 5], "Region", "Preshoot"), 1e-6);
nk_probe_err('overshoot', 'E', 'bad_reg',    1, @() overshoot(sig_ring, 'Region', '__bad__'));

nk_probe('undershoot', 'A', 'def_1arg',      1, @() undershoot(sig_ring), 1e-6);
nk_probe('undershoot', 'A', 'with_fs',       1, @() undershoot(sig_ring, fs), 1e-6);
nk_probe('undershoot', 'B', 'post_stlvl',    3, @() undershoot(sig_ring, t_ring, 'StateLevels', [0, 5], 'Region', 'Postshoot'), 1e-6);
nk_probe('undershoot', 'B', 'pre_str',       1, @() undershoot(sig_ring, fs, "StateLevels", [0, 5], "Region", "Preshoot"), 1e-6);
nk_probe_err('undershoot', 'E', 'bad_reg',   1, @() undershoot(sig_ring, 'Region', '__bad__'));

nk_probe('dutycycle', 'A', 'def_1arg',       1, @() dutycycle(sig_pulses), 1e-6);
nk_probe('dutycycle', 'A', 'with_fs',        1, @() dutycycle(sig_pulses, fs), 1e-6);
nk_probe('dutycycle', 'B', 'neg_pol_nv',     3, @() dutycycle(sig_pulses, tp200, 'Polarity', 'negative', 'StateLevels', [0, 5]), 1e-6);
nk_probe_err('dutycycle', 'E', 'bad_pol',    1, @() dutycycle(sig_pulses, 'Polarity', '__bad__'));

nk_probe('pulsewidth', 'A', 'def_1arg',      1, @() pulsewidth(sig_pulses), 1e-6);
nk_probe('pulsewidth', 'A', 'with_fs',       1, @() pulsewidth(sig_pulses, fs), 1e-6);
nk_probe('pulsewidth', 'B', 'neg_pol_nv',    3, @() pulsewidth(sig_pulses, tp200, 'Polarity', 'negative', 'StateLevels', [0, 5]), 1e-6);
nk_probe_err('pulsewidth', 'E', 'bad_pol',   1, @() pulsewidth(sig_pulses, 'Polarity', '__bad__'));

nk_probe('pulseperiod', 'A', 'def_1arg',     1, @() pulseperiod(sig_pulses), 1e-6);
nk_probe('pulseperiod', 'A', 'with_fs',      1, @() pulseperiod(sig_pulses, fs), 1e-6);
nk_probe('pulseperiod', 'B', 'neg_pol_nv',   3, @() pulseperiod(sig_pulses, tp200, 'Polarity', 'negative', 'StateLevels', [0, 5]), 1e-6);
nk_probe_err('pulseperiod', 'E', 'bad_pol',  1, @() pulseperiod(sig_pulses, 'Polarity', '__bad__'));

nk_probe('pulsesep', 'A', 'def_1arg',        1, @() pulsesep(sig_pulses), 1e-6);
nk_probe('pulsesep', 'A', 'with_fs',         1, @() pulsesep(sig_pulses, fs), 1e-6);
nk_probe('pulsesep', 'B', 'neg_pol_nv',      3, @() pulsesep(sig_pulses, tp200, 'Polarity', 'negative', 'StateLevels', [0, 5]), 1e-6);
nk_probe_err('pulsesep', 'E', 'bad_pol',     1, @() pulsesep(sig_pulses, 'Polarity', '__bad__'));
