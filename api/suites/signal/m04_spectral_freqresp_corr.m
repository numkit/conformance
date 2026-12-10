% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Signal 04 — Frequency Response, Spectral Estimation, Time-Frequency & Correlation.
% NOTE: Every probe uses nout >= 1 to guarantee zero MATLAB figure plots open.

F = nk_api_fixtures();

% Compact deterministic signals and LTI filter fixtures
N        = 64;
fs       = 1000;
t        = (0:N-1)' / fs;
sig      = sin(2 * pi * 50 * t) + 0.5 * cos(2 * pi * 180 * t);
sig2     = 0.8 * sin(2 * pi * 50 * t - 0.3) + 0.4 * cos(2 * pi * 240 * t);
sig_cplx = sig + 0.3i * cos(2 * pi * 120 * t);

% Subspace & envelope/time-frequency signals
sig_sub    = sin(2 * pi * 90 * t) + 0.7 * cos(2 * pi * 220 * t) + 0.02 * sin(2 * pi * (1:N)' .* (1:N)' / N);
R_sub      = toeplitz([3.0, 1.2 * exp(1i * 0.6), 0.7 * exp(1i * 1.2), 0.3 * exp(1i * 1.8)]);
t256       = (0:255)' / fs;
sig_env256 = (1 + 0.4 * sin(2 * pi * 25 * t256)) .* sin(2 * pi * 250 * t256);

b_fir = fir1(8, 0.35);
[b_iir, a_iir]   = butter(4, 0.25);
[ba_an, aa_an]   = butter(3, 50, 's');
[sos_mat, ~]     = tf2sos(b_iir, a_iir);
B_ctf = sos_mat(:, 1:3);
A_ctf = sos_mat(:, 4:6);

S_stft = stft(sig(1:32), fs, 'Window', hann(16, 'periodic'), 'OverlapLength', 8, 'FFTLength', 16);
[~, F_sp, T_sp, P_sp] = spectrogram(sig_env256, hann(32), 16, 32, fs);

s_ref = [0; 0; 1; 3; 2; -1; 0; 0];
s_del = [0; 0; 0; 0; 1; 3; 2; -1];

%% ========================================================================
%% freqz & freqs
%% ========================================================================
nk_probe('freqz', 'A', 'tf_n16',             2, @() freqz(b_iir, a_iir, 16), 1e-8);
nk_probe('freqz', 'A', 'fir_1arg_n16',       2, @() freqz(b_fir, 1, 16), 1e-8);
nk_probe('freqz', 'A', 'w_vec',              1, @() freqz(b_iir, a_iir, [0, pi/4, pi/2, pi]), 1e-8);
nk_probe('freqz', 'A', 'f_vec_fs',           1, @() freqz(b_iir, a_iir, [0, 100, 250, 500], fs), 1e-8);
nk_probe('freqz', 'A', 'sos_n16_fs',         2, @() freqz(sos_mat, 16, fs), 1e-8);
nk_probe('freqz', 'B', 'whole_chr',          2, @() freqz(b_iir, a_iir, 16, 'whole'), 1e-8);
nk_probe('freqz', 'B', 'whole_fs',           2, @() freqz(b_iir, a_iir, 16, 'whole', fs), 1e-8);
nk_probe('freqz', 'B', 'ctf_chr',            2, @() freqz(B_ctf, A_ctf, 16, 'ctf'), 1e-8);
nk_probe_err('freqz', 'E', 'arg0_err',       2, @() freqz());

nk_probe('freqs', 'A', 'w_vec_out1',         1, @() freqs(ba_an, aa_an, [1, 10, 50, 100, 500]), 1e-8);
nk_probe('freqs', 'A', 'n16_out2',           2, @() freqs(ba_an, aa_an, 16), 1e-8);
nk_probe('freqs', 'C', 'def_out2',           2, @() freqs([1, 2], [1, 3, 5]), 1e-8);
nk_probe('freqs', 'D', 'cplx_poly',          1, @() freqs([1, 1i], [1, 2 + 1i, 3], [1, 5, 20]), 1e-8);
nk_probe_err('freqs', 'E', 'arg1_err',       2, @() freqs(ba_an));

%% ========================================================================
%% impz, impzlength & stepz
%% ========================================================================
nk_probe('impz', 'A', 'tf_n12',              2, @() impz(b_iir, a_iir, 12), 1e-8);
nk_probe('impz', 'A', 'tf_n12_fs',           2, @() impz(b_iir, a_iir, 12, fs), 1e-8);
nk_probe('impz', 'A', 'sos_n12',             2, @() impz(sos_mat, 12), 1e-8);
nk_probe('impz', 'B', 'ctf_chr',             2, @() impz(B_ctf, A_ctf, 12, 'ctf'), 1e-8);
nk_probe('impz', 'C', 'out1_h',              1, @() impz(b_fir, 1, 10), 1e-8);
nk_probe_err('impz', 'E', 'arg0_err',        1, @() impz());

nk_probe('impzlength', 'A', 'fir_1arg',      1, @() impzlength(b_fir));
nk_probe('impzlength', 'A', 'tf_2arg',       1, @() impzlength(b_iir, a_iir));
nk_probe('impzlength', 'A', 'tf_tol',        1, @() impzlength(b_iir, a_iir, 1e-5));
nk_probe('impzlength', 'A', 'sos_1arg',      1, @() impzlength(sos_mat));
nk_probe('impzlength', 'B', 'ctf_chr',       1, @() impzlength(B_ctf, A_ctf, 'ctf'));
nk_probe_err('impzlength', 'E', 'arg0_err',  1, @() impzlength());

nk_probe('stepz', 'A', 'tf_n12',             2, @() stepz(b_iir, a_iir, 12), 1e-8);
nk_probe('stepz', 'A', 'tf_n12_fs',          2, @() stepz(b_iir, a_iir, 12, fs), 1e-8);
nk_probe('stepz', 'A', 'sos_n12',            2, @() stepz(sos_mat, 12), 1e-8);
nk_probe('stepz', 'B', 'ctf_chr',            2, @() stepz(B_ctf, A_ctf, 12, 'ctf'), 1e-8);
nk_probe('stepz', 'C', 'out1_s',             1, @() stepz(b_fir, 1, 10), 1e-8);
nk_probe_err('stepz', 'E', 'arg0_err',       1, @() stepz());

%% ========================================================================
%% grpdelay, phasedelay, phasez & zerophase
%% ========================================================================
nk_probe('grpdelay', 'A', 'tf_n16',          2, @() grpdelay(b_iir, a_iir, 16), 1e-7);
nk_probe('grpdelay', 'A', 'w_vec',           1, @() grpdelay(b_fir, 1, [0.1, 0.5, 1.0, 2.0]), 1e-7);
nk_probe('grpdelay', 'A', 'sos_fs',          2, @() grpdelay(sos_mat, 16, fs), 1e-7);
nk_probe('grpdelay', 'B', 'whole_chr',       2, @() grpdelay(b_iir, a_iir, 16, 'whole'), 1e-7);
nk_probe('grpdelay', 'B', 'ctf_chr',         2, @() grpdelay(B_ctf, A_ctf, 16, 'ctf'), 1e-7);
nk_probe_err('grpdelay', 'E', 'arg0_err',    2, @() grpdelay());

nk_probe('phasedelay', 'A', 'tf_n16',        2, @() phasedelay(b_iir, a_iir, 16), 1e-7);
nk_probe('phasedelay', 'A', 'w_vec',         1, @() phasedelay(b_fir, 1, [0.2, 0.8, 1.5]), 1e-7);
nk_probe('phasedelay', 'A', 'sos_fs',        2, @() phasedelay(sos_mat, 16, fs), 1e-7);
nk_probe('phasedelay', 'B', 'whole_chr',     2, @() phasedelay(b_iir, a_iir, 16, 'whole'), 1e-7);
nk_probe('phasedelay', 'B', 'ctf_chr',       2, @() phasedelay(B_ctf, A_ctf, 16, 'ctf'), 1e-7);
nk_probe_err('phasedelay', 'E', 'arg0_err',  2, @() phasedelay());

nk_probe('phasez', 'A', 'tf_n16',            2, @() phasez(b_iir, a_iir, 16), 1e-7);
nk_probe('phasez', 'A', 'sos_fs',            2, @() phasez(sos_mat, 16, fs), 1e-7);
nk_probe('phasez', 'B', 'whole_chr',         2, @() phasez(b_iir, a_iir, 16, 'whole'), 1e-7);
nk_probe('phasez', 'B', 'ctf_chr',           2, @() phasez(B_ctf, A_ctf, 16, 'ctf'), 1e-7);
nk_probe('phasez', 'C', 'out1_phi',          1, @() phasez(b_fir, 1, 16), 1e-7);
nk_probe_err('phasez', 'E', 'arg0_err',      2, @() phasez());

nk_probe('zerophase', 'A', 'fir_n16',        2, @() zerophase(b_fir, 1, 16), 1e-7);
nk_probe('zerophase', 'A', 'iir_n16',        2, @() zerophase(b_iir, a_iir, 16), 1e-7);
nk_probe('zerophase', 'B', 'whole_chr',      2, @() zerophase(b_fir, 1, 16, 'whole'), 1e-7);
nk_probe('zerophase', 'B', 'ctf_chr',        2, @() zerophase(B_ctf, A_ctf, 16, 'ctf'), 1e-7);
nk_probe('zerophase', 'C', 'out3_hr_w_phi',  3, @() zerophase(b_fir, 1, 16), 1e-7);
nk_probe_err('zerophase', 'E', 'arg0_err',   2, @() zerophase());

%% ========================================================================
%% pwelch, periodogram, cpsd, mscohere & tfestimate
%% ========================================================================
nk_probe('pwelch', 'A', 'win16_n32_fs',      2, @() pwelch(sig, 16, 8, 32, fs), 1e-7);
nk_probe('pwelch', 'A', 'def_1arg',          1, @() pwelch(sig), 1e-7);
nk_probe('pwelch', 'A', 'fvec_eval',         2, @() pwelch(sig, hamming(16), 8, [50, 100, 180, 300], fs), 1e-7);
nk_probe('pwelch', 'B', 'twosided_chr',      2, @() pwelch(sig, 16, 8, 32, fs, 'twosided'), 1e-7);
nk_probe('pwelch', 'B', 'centered_power',    2, @() pwelch(sig, 16, 8, 32, fs, 'centered', 'power'), 1e-7);
nk_probe('pwelch', 'B', 'maxhold_str',       2, @() pwelch(sig, 16, 8, 32, fs, "maxhold"), 1e-7);
nk_probe('pwelch', 'B', 'minhold_chr',       2, @() pwelch(sig, 16, 8, 32, fs, 'minhold'), 1e-7);
nk_probe('pwelch', 'C', 'conf_out3',         3, @() pwelch(sig, 16, 8, 32, fs, 'ConfidenceLevel', 0.95), 1e-6);
nk_probe('pwelch', 'D', 'cplx_mat',          2, @() pwelch([sig_cplx, 0.5 * sig_cplx], 16, 8, 32, fs), 1e-7);
nk_probe_err('pwelch', 'E', 'ovlp_ge_win',   2, @() pwelch(sig, 16, 16, 32, fs));

nk_probe('periodogram', 'A', 'hamm_n64_fs',  2, @() periodogram(sig, hamming(64), 64, fs), 1e-7);
nk_probe('periodogram', 'A', 'def_1arg',     1, @() periodogram(sig(1:32)), 1e-7);
nk_probe('periodogram', 'B', 'two_power',    2, @() periodogram(sig, [], 64, fs, 'twosided', 'power'), 1e-7);
nk_probe('periodogram', 'B', 'cent_psd_str', 2, @() periodogram(sig, hann(64), 64, fs, "centered", "psd"), 1e-7);
nk_probe('periodogram', 'C', 'reassign_o3',  3, @() periodogram(sig(1:32), hann(32), 32, fs, 'reassigned'), 1e-6);
nk_probe_err('periodogram', 'E', 'bad_wlen', 2, @() periodogram(sig, hamming(10), 64, fs));

nk_probe('cpsd', 'A', 'basic_xy',            2, @() cpsd(sig, sig2, 16, 8, 32, fs), 1e-7);
nk_probe('cpsd', 'A', 'mat_mimo',            2, @() cpsd([sig, sig2], [sig2, sig], 16, 8, 32, fs, 'mimo'), 1e-7);
nk_probe('cpsd', 'B', 'twosided_chr',        2, @() cpsd(sig, sig2, 16, 8, 32, fs, 'twosided'), 1e-7);
nk_probe('cpsd', 'B', 'centered_str',        2, @() cpsd(sig, sig2, 16, 8, 32, fs, "centered"), 1e-7);
nk_probe_err('cpsd', 'E', 'ovlp_ge_win',     2, @() cpsd(sig, sig2, 16, 20, 32, fs));

nk_probe('mscohere', 'A', 'basic_xy',        2, @() mscohere(sig, sig2, 16, 8, 32, fs), 1e-7);
nk_probe('mscohere', 'B', 'twosided_chr',    2, @() mscohere(sig, sig2, 16, 8, 32, fs, 'twosided'), 1e-7);
nk_probe('mscohere', 'B', 'cent_mimo',       2, @() mscohere([sig, sig2], [sig2, 0.5 * sig], 16, 8, 32, fs, 'mimo', 'centered'), 1e-7);
nk_probe('mscohere', 'C', 'out1_cxy',        1, @() mscohere(sig, sig2, 16, 8, 32), 1e-7);
nk_probe_err('mscohere', 'E', 'ovlp_ge_win', 2, @() mscohere(sig, sig2, 16, 16, 32, fs));

nk_probe('tfestimate', 'A', 'basic_xy',      2, @() tfestimate(sig, sig2, 16, 8, 32, fs), 1e-7);
nk_probe('tfestimate', 'B', 'est_h2_nv',     2, @() tfestimate(sig, sig2, 16, 8, 32, fs, 'Estimator', 'H2'), 1e-7);
nk_probe('tfestimate', 'B', 'twosided_str',  2, @() tfestimate(sig, sig2, 16, 8, 32, fs, "twosided"), 1e-7);
nk_probe('tfestimate', 'C', 'out1_txy',      1, @() tfestimate(sig, sig2, 16, 8, 32), 1e-7);
nk_probe_err('tfestimate', 'E', 'bad_est',   2, @() tfestimate(sig, sig2, 16, 8, 32, fs, 'Estimator', '__bad__'));

%% ========================================================================
%% spectrogram, stft, istft & iscola
%% ========================================================================
nk_probe('spectrogram', 'A', 'out1_s',       1, @() spectrogram(sig, 16, 8, 32, fs), 1e-7);
nk_probe('spectrogram', 'A', 'fvec_out3',    3, @() spectrogram(sig, hamming(16), 8, [50, 150, 250], fs), 1e-7);
nk_probe('spectrogram', 'B', 'two_psd',      4, @() spectrogram(sig, 16, 8, 32, fs, 'twosided', 'psd'), 1e-7);
nk_probe('spectrogram', 'B', 'cent_pow_str', 4, @() spectrogram(sig, 16, 8, 32, fs, "centered", "power"), 1e-7);
nk_probe('spectrogram', 'B', 'minthresh_nv', 4, @() spectrogram(sig, 16, 8, 32, fs, 'MinThreshold', -40), 1e-7);
nk_probe('spectrogram', 'B', 'downrows_nv',  3, @() spectrogram(sig, 16, 8, 32, fs, 'OutputTimeDimension', 'downrows'), 1e-7);
nk_probe('spectrogram', 'C', 'out4_sftp',    4, @() spectrogram(sig, 16, 8, 32, fs), 1e-7);
nk_probe('spectrogram', 'D', 'cplx_in',      3, @() spectrogram(sig_cplx, 16, 8, 32, fs), 1e-7);
nk_probe_err('spectrogram', 'E', 'bad_ovlp', 1, @() spectrogram(sig, 16, 16, 32, fs));

nk_probe('stft', 'A', 'out1_s',              1, @() stft(sig(1:32), fs, 'Window', hann(16, 'periodic'), 'OverlapLength', 8, 'FFTLength', 16), 1e-7);
nk_probe('stft', 'B', 'onesided_chr',        3, @() stft(sig, fs, 'Window', hamming(16), 'OverlapLength', 8, 'FFTLength', 32, 'FrequencyRange', 'onesided'), 1e-7);
nk_probe('stft', 'B', 'twosided_str',        3, @() stft(sig, fs, "Window", hann(16), "OverlapLength", 8, "FFTLength", 16, "FrequencyRange", "twosided"), 1e-7);
nk_probe('stft', 'B', 'downrows_nv',         3, @() stft(sig(1:32), fs, 'Window', hann(16), 'OverlapLength', 8, 'OutputTimeDimension', 'downrows'), 1e-7);
nk_probe('stft', 'C', 'out3_s_f_t',          3, @() stft(sig, fs, 'Window', hann(16, 'periodic'), 'OverlapLength', 8, 'FFTLength', 16), 1e-7);
nk_probe('stft', 'D', 'multi_chan',          1, @() stft([sig(1:32), 0.5 * sig(1:32)], fs, 'Window', hann(16), 'OverlapLength', 8, 'FFTLength', 16), 1e-7);
nk_probe('stft', 'D', 'cplx_in',             1, @() stft(sig_cplx(1:32), fs, 'Window', hann(16), 'OverlapLength', 8, 'FFTLength', 16), 1e-7);
nk_probe_err('stft', 'E', 'ovlp_ge_win',     1, @() stft(sig, fs, 'Window', hann(16), 'OverlapLength', 16));

nk_probe('istft', 'A', 'out1_x',             1, @() istft(S_stft, fs, 'Window', hann(16, 'periodic'), 'OverlapLength', 8, 'FFTLength', 16), 1e-7);
nk_probe('istft', 'B', 'ola_conjsym',        2, @() istft(S_stft, fs, 'Window', hann(16, 'periodic'), 'OverlapLength', 8, 'FFTLength', 16, 'Method', 'ola', 'ConjugateSymmetric', true), 1e-7);
nk_probe('istft', 'B', 'wola_str',           1, @() istft(S_stft, fs, "Window", hann(16, "periodic"), "OverlapLength", 8, "FFTLength", 16, "Method", "wola"), 1e-7);
nk_probe('istft', 'C', 'out2_x_t',           2, @() istft(S_stft, fs, 'Window', hann(16, 'periodic'), 'OverlapLength', 8, 'FFTLength', 16), 1e-7);
nk_probe_err('istft', 'E', 'bad_meth',       1, @() istft(S_stft, fs, 'Method', '__bad__'));

nk_probe('iscola', 'A', 'true_hann_half',    1, @() iscola(hann(16, 'periodic'), 8));
nk_probe('iscola', 'A', 'false_ovlp0',       1, @() iscola(hann(16, 'periodic'), 0));
nk_probe('iscola', 'B', 'ola_chr',           1, @() iscola(bartlett(16), 8, 'ola'));
nk_probe('iscola', 'B', 'wola_str',          1, @() iscola(hann(16, 'periodic'), 12, "wola"));
nk_probe('iscola', 'C', 'out3_tf_m_d',       3, @() iscola(hann(16, 'periodic'), 8), 1e-8);
nk_probe_err('iscola', 'E', 'ovlp_ge_win',   1, @() iscola(hann(16), 16));

%% ========================================================================
%% Parametric & Subspace Spectral Estimation (pburg, pyulear, pmusic, peig)
%% ========================================================================
nk_probe('pburg', 'A', 'ord4_n32',           2, @() pburg(sig, 4, 32, fs), 1e-6);
nk_probe('pburg', 'B', 'twosided_chr',       2, @() pburg(sig, 4, 32, fs, 'twosided'), 1e-6);
nk_probe('pburg', 'B', 'centered_cplx',      2, @() pburg(sig_cplx, 4, 32, fs, "centered"), 1e-6);
nk_probe('pburg', 'C', 'conf_out3',          3, @() pburg(sig, 4, 32, fs, 'ConfidenceLevel', 0.95), 1e-5);
nk_probe_err('pburg', 'E', 'ord_ge_len',     2, @() pburg(sig(1:8), 12, 32, fs));

nk_probe('pyulear', 'A', 'ord4_n32',         2, @() pyulear(sig, 4, 32, fs), 1e-6);
nk_probe('pyulear', 'B', 'twosided_chr',     2, @() pyulear(sig, 4, 32, fs, 'twosided'), 1e-6);
nk_probe('pyulear', 'B', 'centered_cplx',    2, @() pyulear(sig_cplx, 4, 32, fs, "centered"), 1e-6);
nk_probe('pyulear', 'C', 'conf_out3',        3, @() pyulear(sig, 4, 32, fs, 'ConfidenceLevel', 0.95), 1e-5);
nk_probe_err('pyulear', 'E', 'neg_ord',      2, @() pyulear(sig, -2, 32, fs));

nk_probe('pmusic', 'A', 'vec_p4',            2, @() pmusic(sig_sub, 4, 32, fs), 1e-5);
nk_probe('pmusic', 'B', 'corr_chr',          2, @() pmusic(R_sub, 2, 32, fs, 'corr'), 1e-5);
nk_probe('pmusic', 'B', 'whole_chr',         2, @() pmusic(sig_sub, 4, 32, 'whole'), 1e-5);
nk_probe('pmusic', 'B', 'centered_str',      2, @() pmusic(sig_sub, 4, 32, fs, "centered"), 1e-5);
nk_probe_err('pmusic', 'E', 'zero_p_err',    2, @() pmusic(sig_sub, 0, 32, fs));

nk_probe('peig', 'A', 'vec_p4',              2, @() peig(sig_sub, 4, 32, fs), 1e-5);
nk_probe('peig', 'B', 'corr_chr',            2, @() peig(R_sub, 2, 32, fs, 'corr'), 1e-5);
nk_probe('peig', 'B', 'whole_chr',           2, @() peig(sig_sub, 4, 32, 'whole'), 1e-5);
nk_probe('peig', 'B', 'centered_str',        2, @() peig(sig_sub, 4, 32, fs, "centered"), 1e-5);
nk_probe_err('peig', 'E', 'zero_p_err',      2, @() peig(sig_sub, 0, 32, fs));

%% ========================================================================
%% Envelope Spectrum & Instantaneous Frequency / Bandwidth
%% ========================================================================
nk_probe('envspectrum', 'A', 'def_out2',     2, @() envspectrum(sig_env256, fs), 1e-6);
nk_probe('envspectrum', 'B', 'hilb_band',    2, @() envspectrum(sig_env256, fs, 'Method', 'hilbert', 'Band', [150, 350], 'FilterOrder', 20), 1e-6);
nk_probe('envspectrum', 'B', 'demod_str',    2, @() envspectrum(sig_env256, fs, "Method", "demod", "Band", [150, 350], "FilterOrder", 20), 1e-6);
nk_probe('envspectrum', 'C', 'out4_all',     4, @() envspectrum(sig_env256, fs, 'FilterOrder', 16), 1e-6);
nk_probe_err('envspectrum', 'E', 'gt_nyq',   1, @() envspectrum(sig_env256, fs, 'Band', [300, 600]));

nk_probe('instfreq', 'A', 'sig_fs_out1',     1, @() instfreq(sig_env256, fs), 1e-6);
nk_probe('instfreq', 'A', 'tfd_3arg',        1, @() instfreq(P_sp, F_sp, T_sp), 1e-6);
nk_probe('instfreq', 'B', 'hilbert_nv',      2, @() instfreq(sig_env256, fs, 'Method', 'hilbert'), 1e-6);
nk_probe('instfreq', 'B', 'freqlim_str',     2, @() instfreq(sig_env256, fs, "FrequencyLimits", [50, 400]), 1e-6);
nk_probe_err('instfreq', 'E', 'bad_meth',    1, @() instfreq(sig_env256, fs, 'Method', '__bad__'));

nk_probe('instbw', 'A', 'sig_fs_out1',       1, @() instbw(sig_env256, fs), 1e-6);
nk_probe('instbw', 'A', 'tfd_3arg',          1, @() instbw(P_sp, F_sp, T_sp), 1e-6);
nk_probe('instbw', 'B', 'freqlim_nv',        2, @() instbw(sig_env256, fs, 'FrequencyLimits', [50, 400]), 1e-6);
nk_probe('instbw', 'B', 'scalefac_str',      2, @() instbw(sig_env256, fs, "ScaleFactor", 2.0), 1e-6);
nk_probe_err('instbw', 'E', 'bad_lim',       1, @() instbw(sig_env256, fs, 'FrequencyLimits', [400, 100]));

%% ========================================================================
%% Correlation & Delay Alignment (xcorr, xcorr2, xcov, finddelay, alignsignals)
%% ========================================================================
nk_probe('xcorr', 'A', 'auto_1arg',          1, @() xcorr(sig(1:16)), 1e-9);
nk_probe('xcorr', 'A', 'cross_2arg',         1, @() xcorr(sig(1:16), sig2(1:16)), 1e-9);
nk_probe('xcorr', 'A', 'auto_maxlag',        2, @() xcorr(sig(1:16), 5), 1e-9);
nk_probe('xcorr', 'A', 'mat_auto',           1, @() xcorr([sig(1:12), sig2(1:12)], 4), 1e-9);
nk_probe('xcorr', 'B', 'biased_chr',         2, @() xcorr(sig(1:16), 5, 'biased'), 1e-9);
nk_probe('xcorr', 'B', 'unbiased_chr',       2, @() xcorr(sig(1:16), 5, 'unbiased'), 1e-9);
nk_probe('xcorr', 'B', 'coeff_str',          2, @() xcorr(sig(1:16), sig2(1:16), 5, "coeff"), 1e-9);
nk_probe('xcorr', 'B', 'none_chr',           1, @() xcorr(sig(1:16), 4, 'none'), 1e-9);
nk_probe('xcorr', 'D', 'row_cplx',           2, @() xcorr(F.cplx_row, 2), 1e-9);
nk_probe_err('xcorr', 'E', 'mat_cross',      1, @() xcorr(F.mat, F.mat2));
nk_probe_err('xcorr', 'E', 'bad_scale',      1, @() xcorr(sig(1:16), 4, '__bad__'));

nk_probe('xcorr2', 'A', 'auto_1arg',         1, @() xcorr2(F.mat), 1e-9);
nk_probe('xcorr2', 'A', 'cross_2arg',        1, @() xcorr2(F.mat, F.mat2), 1e-9);
nk_probe('xcorr2', 'D', 'cplx_mat',          1, @() xcorr2(F.cplx), 1e-9);
nk_probe('xcorr2', 'D', 'single_mat',        1, @() xcorr2(F.sng), 1e-5);
nk_probe_err('xcorr2', 'E', 'nd3_err',       1, @() xcorr2(F.nd3));

nk_probe('xcov', 'A', 'auto_1arg',           1, @() xcov(sig(1:16)), 1e-9);
nk_probe('xcov', 'A', 'cross_maxlag',        2, @() xcov(sig(1:16), sig2(1:16), 5), 1e-9);
nk_probe('xcov', 'B', 'biased_chr',          2, @() xcov(sig(1:16), 5, 'biased'), 1e-9);
nk_probe('xcov', 'B', 'coeff_str',           2, @() xcov(sig(1:16), sig2(1:16), 5, "coeff"), 1e-9);
nk_probe('xcov', 'B', 'unbiased_chr',        1, @() xcov(sig(1:16), 4, 'unbiased'), 1e-9);
nk_probe_err('xcov', 'E', 'bad_scale',       1, @() xcov(sig(1:16), 4, '__bad__'));

nk_probe('finddelay', 'A', 'vec_2arg',       1, @() finddelay(s_ref, s_del));
nk_probe('finddelay', 'A', 'with_maxlag',    1, @() finddelay(s_ref, s_del, 5));
nk_probe('finddelay', 'A', 'mat_cols',       1, @() finddelay([s_ref, s_del], [s_del, s_ref]));
nk_probe('finddelay', 'D', 'row_vecs',       1, @() finddelay(s_ref.', s_del.'));
nk_probe_err('finddelay', 'E', 'arg0_err',   1, @() finddelay());

nk_probe('alignsignals', 'A', 'out2_def',    2, @() alignsignals(s_ref, s_del));
nk_probe('alignsignals', 'B', 'trunc_chr',   3, @() alignsignals(s_ref, s_del, 5, 'truncate'));
nk_probe('alignsignals', 'C', 'out3_xyd',    3, @() alignsignals(s_ref, s_del));
nk_probe('alignsignals', 'D', 'row_vecs',    3, @() alignsignals(s_ref.', s_del.'));
nk_probe_err('alignsignals', 'E', 'arg0_err', 2, @() alignsignals());
