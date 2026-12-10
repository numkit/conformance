% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Signal 06 — Signal Measurements, dB Conversions, Peak Analysis, Vibration & Signal ROI Utilities.
% NOTE: Every probe uses nout >= 1 to guarantee zero MATLAB figure plots open.

F = nk_api_fixtures();

% Harmonic + spurious + deterministic non-harmonic floor signal (N = 128, fs = 1000 Hz)
fs       = 1000;
t128     = (0:127)' / fs;
sig_harm = 1.00 * sin(2 * pi * 100 * t128) ...
         + 0.08 * sin(2 * pi * 200 * t128 + 0.2) ...
         + 0.04 * sin(2 * pi * 300 * t128 - 0.1) ...
         + 0.05 * cos(2 * pi * 370 * t128) ...
         + 0.005 * sin(2 * pi * 137 * t128) ...
         + 0.004 * cos(2 * pi * 263 * t128) ...
         + 0.003 * sin(2 * pi * 431 * t128);

[pxx_h, f_h]  = periodogram(sig_harm, kaiser(128, 10), 128, fs, 'psd');
[sxx_h, fs_h] = periodogram(sig_harm, kaiser(128, 10), 128, fs, 'power');
[sxx_r, fs_r] = periodogram(sig_harm, rectwin(128), 128, fs, 'power');
rbw_r         = enbw(rectwin(128), fs);

% Multi-peak, change-detection, fatigue, tachometer & ROI fixtures
x_pk    = [0, 2, 5, 1, 0, 3, 8, 3, 0, 1, 6, 2, 0, 4, 1].';
x_cs    = [zeros(20, 1); 3.0 * ones(20, 1)] + 0.1 * sin((1:40).');
x_rf    = [0; 4; -2; 6; -3; 5; -1; 3; 0];
x_tacho = double(mod(0:499, 50).' < 5) * 5.0;
t500    = (0:499).' / fs;
x_vib   = sin(2 * pi * 20 * t500) + 0.5 * cos(2 * pi * 40 * t500);
tp_tsa  = (0:0.05:0.45).';

roi_mat = [3, 6; 9, 11; 15, 20];
bmask   = logical([0, 0, 1, 1, 1, 1, 0, 0, 1, 1, 1, 0, 0, 0, 1, 1, 1, 1, 1, 1]);

%% ========================================================================
%% dB Conversions (db, db2mag, mag2db, db2pow, pow2db)
%% ========================================================================
nk_probe('db', 'A', 'volt_def',                 1, @() db([1, 10, 100]), 1e-9);
nk_probe('db', 'B', 'power_chr',                1, @() db([1, 10, 100], 'power'), 1e-9);
nk_probe('db', 'B', 'volt_r50_str',             1, @() db([1, 2, 4], "voltage", 50), 1e-9);
nk_probe('db', 'D', 'cplx_row',                 1, @() db(F.cplx_row), 1e-9);
nk_probe_err('db', 'E', 'neg_pow_err',          1, @() db(-5, 'power'));

nk_probe('db2mag', 'A', 'vec_vals',             1, @() db2mag([-20, 0, 6, 20]), 1e-9);
nk_probe('db2mag', 'D', 'mat_in',               1, @() db2mag(F.mat), 1e-9);
nk_probe('db2mag', 'D', 'single_in',            1, @() db2mag(single([0, 20])), 1e-6);
nk_probe_err('db2mag', 'E', 'arg0_err',         1, @() db2mag());

nk_probe('mag2db', 'A', 'vec_vals',             1, @() mag2db([0.1, 1, 2, 10]), 1e-9);
nk_probe('mag2db', 'D', 'mat_pos',              1, @() mag2db(abs(F.mat) + 1), 1e-9);
nk_probe('mag2db', 'D', 'single_in',            1, @() mag2db(single([1, 10])), 1e-6);
nk_probe_err('mag2db', 'E', 'arg0_err',         1, @() mag2db());

nk_probe('db2pow', 'A', 'vec_vals',             1, @() db2pow([-10, 0, 3, 10]), 1e-9);
nk_probe('db2pow', 'D', 'mat_in',               1, @() db2pow(F.mat), 1e-9);
nk_probe('db2pow', 'D', 'single_in',            1, @() db2pow(single([0, 10])), 1e-6);
nk_probe_err('db2pow', 'E', 'arg0_err',         1, @() db2pow());

nk_probe('pow2db', 'A', 'vec_vals',             1, @() pow2db([0.1, 1, 2, 10]), 1e-9);
nk_probe('pow2db', 'D', 'mat_pos',              1, @() pow2db(abs(F.mat) + 1), 1e-9);
nk_probe('pow2db', 'D', 'single_in',            1, @() pow2db(single([1, 10])), 1e-6);
nk_probe_err('pow2db', 'E', 'neg_err',          1, @() pow2db(-2));

%% ========================================================================
%% Level Statistics (rms, rssq, peak2peak, peak2rms)
%% ========================================================================
nk_probe('rms', 'A', 'row_vec',                 1, @() rms(F.row), 1e-9);
nk_probe('rms', 'A', 'mat_dim2',                1, @() rms(F.mat, 2), 1e-9);
nk_probe('rms', 'B', 'omitnan_chr',             1, @() rms(F.nan_row, 'omitnan'), 1e-9);
nk_probe('rms', 'D', 'cplx_row',                1, @() rms(F.cplx_row), 1e-9);
nk_probe_err('rms', 'E', 'bad_dim',             1, @() rms(F.row, -1));

nk_probe('rssq', 'A', 'row_vec',                1, @() rssq(F.row), 1e-9);
nk_probe('rssq', 'A', 'mat_dim1',               1, @() rssq(F.mat, 1), 1e-9);
nk_probe('rssq', 'A', 'mat_dim2',               1, @() rssq(F.mat, 2), 1e-9);
nk_probe('rssq', 'D', 'cplx_row',               1, @() rssq(F.cplx_row), 1e-9);
nk_probe_err('rssq', 'E', 'bad_dim',            1, @() rssq(F.row, 0));

nk_probe('peak2peak', 'A', 'row_vec',           1, @() peak2peak(F.row), 1e-9);
nk_probe('peak2peak', 'A', 'mat_dim1',          1, @() peak2peak(F.mat, 1), 1e-9);
nk_probe('peak2peak', 'A', 'mat_dim2',          1, @() peak2peak(F.mat, 2), 1e-9);
nk_probe('peak2peak', 'D', 'single_row',        1, @() peak2peak(F.sng_row), 1e-6);
nk_probe_err('peak2peak', 'E', 'bad_dim',       1, @() peak2peak(F.row, 0));

nk_probe('peak2rms', 'A', 'row_vec',            1, @() peak2rms(F.row), 1e-9);
nk_probe('peak2rms', 'A', 'mat_dim1',           1, @() peak2rms(F.mat, 1), 1e-9);
nk_probe('peak2rms', 'A', 'mat_dim2',           1, @() peak2rms(F.mat, 2), 1e-9);
nk_probe('peak2rms', 'D', 'cplx_row',           1, @() peak2rms(F.cplx_row), 1e-9);
nk_probe_err('peak2rms', 'E', 'bad_dim',        1, @() peak2rms(F.row, 0));

%% ========================================================================
%% Distortion & Spectral Measurements (snr, thd, sinad, sfdr, bandpower, meanfreq, medfreq, obw, powerbw)
%% ========================================================================
nk_probe('snr', 'A', 'time_fs',                 1, @() snr(sig_harm, fs), 1e-6);
nk_probe('snr', 'B', 'psd_chr',                 2, @() snr(pxx_h, f_h, 'psd'), 1e-6);
nk_probe('snr', 'B', 'power_str',               2, @() snr(sxx_r, fs_r, rbw_r, "power"), 1e-6);
nk_probe('snr', 'B', 'aliased_chr',             2, @() snr(sig_harm, fs, 3, 'aliased'), 1e-6);
nk_probe('snr', 'C', 'out2_r_npow',             2, @() snr(sig_harm, fs, 4), 1e-6);
nk_probe_err('snr', 'E', 'neg_fs',              1, @() snr(sig_harm, -fs));

nk_probe('thd', 'A', 'time_fs',                 1, @() thd(sig_harm, fs), 1e-6);
nk_probe('thd', 'B', 'psd_chr',                 2, @() thd(pxx_h, f_h, 3, 'psd'), 1e-6);
nk_probe('thd', 'B', 'power_str',               2, @() thd(sxx_r, fs_r, rbw_r, 3, "power"), 1e-6);
nk_probe('thd', 'B', 'aliased_chr',             2, @() thd(sig_harm, fs, 3, 'aliased'), 1e-6);
nk_probe('thd', 'C', 'out3_r_hp_hf',            3, @() thd(sig_harm, fs, 4), 1e-6);
nk_probe_err('thd', 'E', 'neg_fs',              1, @() thd(sig_harm, -fs));

nk_probe('sinad', 'A', 'time_fs',               1, @() sinad(sig_harm, fs), 1e-6);
nk_probe('sinad', 'B', 'psd_chr',               2, @() sinad(pxx_h, f_h, 'psd'), 1e-6);
nk_probe('sinad', 'B', 'power_str',             2, @() sinad(sxx_r, fs_r, rbw_r, "power"), 1e-6);
nk_probe('sinad', 'C', 'out2_r_dist',           2, @() sinad(sig_harm, fs), 1e-6);
nk_probe_err('sinad', 'E', 'neg_fs',            1, @() sinad(sig_harm, -fs));

nk_probe('sfdr', 'A', 'time_fs',                1, @() sfdr(sig_harm, fs), 1e-6);
nk_probe('sfdr', 'A', 'minspurdist',            2, @() sfdr(sig_harm, fs, 20), 1e-6);
nk_probe('sfdr', 'B', 'power_chr',              2, @() sfdr(sxx_h, fs_h, 'power'), 1e-6);
nk_probe('sfdr', 'C', 'out3_r_sp_sf',           3, @() sfdr(sig_harm, fs), 1e-6);
nk_probe_err('sfdr', 'E', 'neg_fs',             1, @() sfdr(sig_harm, -fs));

nk_probe('bandpower', 'A', 'time_total',        1, @() bandpower(sig_harm), 1e-7);
nk_probe('bandpower', 'A', 'time_band',         1, @() bandpower(sig_harm, fs, [50, 150]), 1e-7);
nk_probe('bandpower', 'B', 'psd_total_chr',     1, @() bandpower(pxx_h, f_h, 'psd'), 1e-7);
nk_probe('bandpower', 'B', 'psd_band_str',      1, @() bandpower(pxx_h, f_h, [80, 220], "psd"), 1e-7);
nk_probe('bandpower', 'D', 'mat_cols',          1, @() bandpower([sig_harm, 0.5 * sig_harm]), 1e-7);
nk_probe_err('bandpower', 'E', 'gt_nyq',        1, @() bandpower(sig_harm, fs, [100, 600]));

nk_probe('meanfreq', 'A', 'time_fs',            1, @() meanfreq(sig_harm, fs), 1e-6);
nk_probe('meanfreq', 'A', 'psd_f',              1, @() meanfreq(pxx_h, f_h), 1e-6);
nk_probe('meanfreq', 'A', 'psd_band',           1, @() meanfreq(pxx_h, f_h, [50, 250]), 1e-6);
nk_probe('meanfreq', 'C', 'out2_f_pow',         2, @() meanfreq(sig_harm, fs, [50, 350]), 1e-6);
nk_probe_err('meanfreq', 'E', 'bad_range',      1, @() meanfreq(sig_harm, fs, [300, 100]));

nk_probe('medfreq', 'A', 'time_fs',             1, @() medfreq(sig_harm, fs), 1e-6);
nk_probe('medfreq', 'A', 'psd_f',               1, @() medfreq(pxx_h, f_h), 1e-6);
nk_probe('medfreq', 'A', 'psd_band',            1, @() medfreq(pxx_h, f_h, [50, 250]), 1e-6);
nk_probe('medfreq', 'C', 'out2_f_pow',          2, @() medfreq(sig_harm, fs, [50, 350]), 1e-6);
nk_probe_err('medfreq', 'E', 'bad_range',       1, @() medfreq(sig_harm, fs, [300, 100]));

nk_probe('obw', 'A', 'time_fs',                 1, @() obw(sig_harm, fs), 1e-6);
nk_probe('obw', 'A', 'psd_f_pct90',             1, @() obw(pxx_h, f_h, [20, 450], 90), 1e-6);
nk_probe('obw', 'C', 'out4_all',                4, @() obw(sig_harm, fs, [20, 450], 95), 1e-6);
nk_probe_err('obw', 'E', 'pct_gt100',           1, @() obw(sig_harm, fs, [], 105));

nk_probe('powerbw', 'A', 'time_fs',             1, @() powerbw(sig_harm, fs), 1e-6);
nk_probe('powerbw', 'A', 'psd_f_3db',           1, @() powerbw(pxx_h, f_h, [50, 150], 3), 1e-6);
nk_probe('powerbw', 'C', 'out4_6db',            4, @() powerbw(sig_harm, fs, [], 6), 1e-6);
nk_probe_err('powerbw', 'E', 'bad_flim',        1, @() powerbw(sig_harm, fs, [400, 100]));

%% ========================================================================
%% Peak Analysis, Envelope, Unwrap, Periodicity, ZCR, CUSUM, Rainflow & Vibration
%% ========================================================================
nk_probe('findpeaks', 'A', 'out1_pks',          1, @() findpeaks(x_pk));
nk_probe('findpeaks', 'A', 'with_fs',           2, @() findpeaks(x_pk, 100));
nk_probe('findpeaks', 'A', 'with_xvec',         2, @() findpeaks(x_pk, (0:14) * 0.1));
nk_probe('findpeaks', 'B', 'minht_mindist',     2, @() findpeaks(x_pk, 'MinPeakHeight', 4.5, 'MinPeakDistance', 3));
nk_probe('findpeaks', 'B', 'prom_sort_str',     2, @() findpeaks(x_pk, "MinPeakProminence", 3.0, "SortStr", "descend"));
nk_probe('findpeaks', 'B', 'npeaks_thresh',     2, @() findpeaks(x_pk, 'NPeaks', 2, 'Threshold', 0.5));
nk_probe('findpeaks', 'B', 'widthref_hh',       4, @() findpeaks(x_pk, 'WidthReference', 'halfheight'), 1e-7);
nk_probe('findpeaks', 'C', 'out4_all',          4, @() findpeaks(x_pk), 1e-7);
nk_probe('findpeaks', 'D', 'single_row',        2, @() findpeaks(single(x_pk.')), 1e-5);
nk_probe_err('findpeaks', 'E', 'bad_sort',      1, @() findpeaks(x_pk, 'SortStr', '__bad__'));
nk_probe_err('findpeaks', 'E', 'mat_err',       1, @() findpeaks(F.mat));

nk_probe('envelope', 'A', 'def_analytic',       2, @() envelope(sig_harm(1:64)), 1e-7);
nk_probe('envelope', 'B', 'analytic_fl',        2, @() envelope(sig_harm(1:64), 16, 'analytic'), 1e-7);
nk_probe('envelope', 'B', 'rms_chr',            2, @() envelope(sig_harm(1:64), 10, 'rms'), 1e-7);
nk_probe('envelope', 'B', 'peak_str',           2, @() envelope(sig_harm(1:64), 8, "peak"), 1e-7);
nk_probe('envelope', 'C', 'out1_upper',         1, @() envelope(sig_harm(1:64)), 1e-7);
nk_probe_err('envelope', 'E', 'bad_meth',       2, @() envelope(sig_harm(1:64), 8, '__bad__'));

nk_probe('unwrap', 'A', 'vec_def',              1, @() unwrap([0, 2.5, -3.5, -3.2, 2.8, 3.0]), 1e-9);
nk_probe('unwrap', 'A', 'custom_tol',           1, @() unwrap([0, 2.5, -3.5, -3.2], 2.0), 1e-9);
nk_probe('unwrap', 'A', 'mat_dim2',             1, @() unwrap([0, 2.5, -3.5; 0, -2.6, 3.4], [], 2), 1e-9);
nk_probe('unwrap', 'D', 'single_col',           1, @() unwrap(single([0; 2.8; -3.1; -2.9])), 1e-5);
nk_probe_err('unwrap', 'E', 'arg0_err',         1, @() unwrap());

nk_probe('seqperiod', 'A', 'exact_per3',        1, @() seqperiod([1, 2, 3, 1, 2, 3, 1, 2]));
nk_probe('seqperiod', 'A', 'mat_cols',          1, @() seqperiod([1, 5; 2, 6; 1, 5; 2, 6]));
nk_probe('seqperiod', 'C', 'out2_p_num',        2, @() seqperiod([4, 7, 4, 7, 4, 7, 4]));
nk_probe('seqperiod', 'D', 'aperiodic',         2, @() seqperiod([1, 2, 4, 8, 16]));
nk_probe_err('seqperiod', 'E', 'arg0_err',      1, @() seqperiod());

nk_probe('zerocrossrate', 'A', 'def_1arg',      1, @() zerocrossrate(sig_harm(1:64)), 1e-8);
nk_probe('zerocrossrate', 'A', 'mat_cols',      1, @() zerocrossrate([sig_harm(1:64), -sig_harm(1:64)]), 1e-8);
nk_probe('zerocrossrate', 'B', 'win_ovlp_nv',   1, @() zerocrossrate(sig_harm(1:64), 'WindowLength', 16, 'OverlapLength', 8), 1e-8);
nk_probe('zerocrossrate', 'B', 'rising_comp',   1, @() zerocrossrate(sig_harm(1:64), 'TransitionEdge', 'rising', 'Method', 'comparison'), 1e-8);
nk_probe('zerocrossrate', 'B', 'diff_lvl_str',  2, @() zerocrossrate(sig_harm(1:64), "Method", "difference", "Level", 0.1, "Threshold", 0.05), 1e-8);
nk_probe_err('zerocrossrate', 'E', 'bad_ovlp',  1, @() zerocrossrate(sig_harm(1:64), 'WindowLength', 16, 'OverlapLength', 16));

nk_probe('cusum', 'A', 'def_out2',              2, @() cusum(x_cs), 1e-7);
nk_probe('cusum', 'A', 'params_out4',           4, @() cusum(x_cs, 4, 1, 0, 0.2), 1e-7);
nk_probe('cusum', 'B', 'all_chr',               2, @() cusum(x_cs, 3, 1, 0, 0.2, 'all'), 1e-7);
nk_probe('cusum', 'C', 'out1_iup',              1, @() cusum(x_cs), 1e-7);
nk_probe_err('cusum', 'E', 'neg_tdev',          1, @() cusum(x_cs, 5, 1, 0, -1));

nk_probe('rainflow', 'A', 'vec_out1',           1, @() rainflow(x_rf), 1e-8);
nk_probe('rainflow', 'A', 'vec_fs',             1, @() rainflow(x_rf, 100), 1e-8);
nk_probe('rainflow', 'B', 'ext_chr',            1, @() rainflow([-2; 3; -1; 5; -3; 4], 'ext'), 1e-8);
nk_probe('rainflow', 'C', 'out5_hist',          5, @() rainflow(x_rf), 1e-8);
nk_probe_err('rainflow', 'E', 'too_short',      1, @() rainflow([1; 2]));

nk_probe('tachorpm', 'A', 'basic_fs',           1, @() tachorpm(x_tacho, fs), 1e-5);
nk_probe('tachorpm', 'B', 'lin_ppr_nv',         2, @() tachorpm(x_tacho, fs, 'FitType', 'linear', 'PulsesPerRev', 2), 1e-5);
nk_probe('tachorpm', 'B', 'outfs_stlvl_str',    3, @() tachorpm(x_tacho, fs, "OutputFs", 100, "StateLevels", [0, 5]), 1e-5);
nk_probe('tachorpm', 'C', 'out3_rpm_t_tp',      3, @() tachorpm(x_tacho, fs, 'FitType', 'linear'), 1e-5);
nk_probe_err('tachorpm', 'E', 'neg_fs',         1, @() tachorpm(x_tacho, -100));

nk_probe('tsa', 'A', 'tpulse_out1',             1, @() tsa(x_vib, fs, tp_tsa), 1e-6);
nk_probe('tsa', 'A', 'tvec_tpulse',             1, @() tsa(x_vib, t500, tp_tsa), 1e-6);
nk_probe('tsa', 'B', 'lin_nrot_nv',             2, @() tsa(x_vib, fs, tp_tsa, 'Method', 'linear', 'NumRotations', 2), 1e-6);
nk_probe('tsa', 'B', 'pchip_ppr_str',           1, @() tsa(x_vib, fs, (0:0.025:0.475).', "Method", "pchip", "PulsesPerRotation", 2), 1e-6);
nk_probe('tsa', 'C', 'out4_all',                4, @() tsa(x_vib, fs, tp_tsa), 1e-6);
nk_probe_err('tsa', 'E', 'neg_fs',              1, @() tsa(x_vib, -fs, tp_tsa));

%% ========================================================================
%% Signal ROI & Binary Mask Utilities (8 functions)
%% ========================================================================
nk_probe('sigrangebinmask', 'A', 'col_range',   1, @() sigrangebinmask(sig_harm(1:32), [-0.3, 0.5]));
nk_probe('sigrangebinmask', 'A', 'multi_bound', 1, @() sigrangebinmask((1:12).', [2, 4; 8, 10]));
nk_probe('sigrangebinmask', 'D', 'row_in',      1, @() sigrangebinmask(1:12, [3, 7]));
nk_probe('sigrangebinmask', 'D', 'mat_in',      1, @() sigrangebinmask(F.mat, [0, 3]));
nk_probe_err('sigrangebinmask', 'E', 'inv_bnd', 1, @() sigrangebinmask(1:10, [5, 2]));

nk_probe('binmask2sigroi', 'A', 'log_row',      1, @() binmask2sigroi(bmask));
nk_probe('binmask2sigroi', 'A', 'num_col',      1, @() binmask2sigroi([0; 1; 1; 0; 2; 0]));
nk_probe('binmask2sigroi', 'D', 'all_false',    1, @() binmask2sigroi(false(1, 6)));
nk_probe_err('binmask2sigroi', 'E', 'mat_err',  1, @() binmask2sigroi(F.log_mat));

nk_probe('sigroi2binmask', 'A', 'def_len',      1, @() sigroi2binmask(roi_mat));
nk_probe('sigroi2binmask', 'A', 'pad_len25',    1, @() sigroi2binmask(roi_mat, 25));
nk_probe('sigroi2binmask', 'D', 'single_roi',   1, @() sigroi2binmask([2, 5]));
nk_probe_err('sigroi2binmask', 'E', 'neg_roi',  1, @() sigroi2binmask([-1, 4]));

nk_probe('extendsigroi', 'A', 'ext_1_2',        1, @() extendsigroi(roi_mat, 1, 2));
nk_probe('extendsigroi', 'A', 'clamp_left1',    1, @() extendsigroi(roi_mat, 5, 1));
nk_probe('extendsigroi', 'D', 'ext_0_0',        1, @() extendsigroi(roi_mat, 0, 0));
nk_probe_err('extendsigroi', 'E', 'neg_sl',     1, @() extendsigroi(roi_mat, -1, 2));

nk_probe('shortensigroi', 'A', 'keep_all',      1, @() shortensigroi([2, 8; 12, 20], 1, 1));
nk_probe('shortensigroi', 'A', 'drop_short',    1, @() shortensigroi(roi_mat, 2, 2));
nk_probe('shortensigroi', 'D', 'short_0_0',     1, @() shortensigroi(roi_mat, 0, 0));
nk_probe_err('shortensigroi', 'E', 'neg_sl',    1, @() shortensigroi(roi_mat, -1, 1));

nk_probe('mergesigroi', 'A', 'gap2_merge',      1, @() mergesigroi(roi_mat, 2));
nk_probe('mergesigroi', 'A', 'gap0_ovlp',       1, @() mergesigroi([2, 6; 5, 9; 12, 15], 0));
nk_probe('mergesigroi', 'A', 'gap5_all',        1, @() mergesigroi(roi_mat, 5));
nk_probe_err('mergesigroi', 'E', 'neg_gap',     1, @() mergesigroi(roi_mat, -1));

nk_probe('removesigroi', 'A', 'rem_le3',        1, @() removesigroi(roi_mat, 3));
nk_probe('removesigroi', 'A', 'rem_len1',       1, @() removesigroi([2, 2; 5, 8], 1));
nk_probe('removesigroi', 'D', 'rem_0_keep',     1, @() removesigroi(roi_mat, 0));
nk_probe_err('removesigroi', 'E', 'neg_s',      1, @() removesigroi(roi_mat, -2));

nk_probe('extractsigroi', 'A', 'cell_def',      1, @() extractsigroi((1:25).', roi_mat));
nk_probe('extractsigroi', 'B', 'concat_true',   1, @() extractsigroi((1:25).', roi_mat, true));
nk_probe('extractsigroi', 'B', 'concat_false',  1, @() extractsigroi((1:25).', roi_mat, false));
nk_probe('extractsigroi', 'D', 'row_concat',    1, @() extractsigroi(1:25, roi_mat, true));
nk_probe_err('extractsigroi', 'E', 'bad_cols',  1, @() extractsigroi((1:25).', [1, 2, 3]));
