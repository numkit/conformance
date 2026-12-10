% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance suite:
% Audio 01 — Psychoacoustic Scales, Spectral Descriptors, Time-Frequency/Cepstral Features & Audio/MIDI I/O (30 functions).
% Every positive nk_probe uses nout >= 1 to guarantee zero plotting side-effects.

F = nk_api_fixtures();

% Deterministic 16 kHz harmonic + FM-textured test waveforms (4096 samples = 0.256 s)
fs = 16000;
t_sig = (0:4095)' / fs;
x_mono = 0.55 * sin(2 * pi * 220 * t_sig) + 0.25 * sin(2 * pi * 440 * t_sig + 0.3) + 0.12 * cos(2 * pi * 660 * t_sig) + 0.05 * sin(2 * pi * 1760 * t_sig .* (1 + 0.08 * sin(2 * pi * 5 * t_sig)));
x_ch2  = 0.48 * sin(2 * pi * 330 * t_sig + 0.2) + 0.22 * cos(2 * pi * 660 * t_sig) + 0.10 * sin(2 * pi * 990 * t_sig) + 0.06 * cos(2 * pi * 2200 * t_sig);
x_stereo = [x_mono, x_ch2];
x_sng = single(x_mono);

% Deterministic periodic analysis windows (pure core math, no toolbox side-deps)
w256 = 0.54 - 0.46 * cos(2 * pi * (0:255)' / 256);
w512 = 0.50 - 0.50 * cos(2 * pi * (0:511)' / 512);

% Deterministic strictly positive power/magnitude spectrogram fixtures (129 bins x 12 frames)
f_spec = linspace(0, fs / 2, 129)';
b_idx = (1:129)';
fr_idx = 1:12;
S_spec = 0.02 + exp(-((b_idx - (25 + 3 * fr_idx)) .^ 2) / 90) + 0.35 * exp(-((b_idx - 80) .^ 2) / 160);
S_spec_ch2 = 0.03 + 0.8 * exp(-((b_idx - (40 + 2 * fr_idx)) .^ 2) / 110) + 0.25 * exp(-((b_idx - 95) .^ 2) / 140);
S_spec3 = cat(3, S_spec, S_spec_ch2);
S_spec_sng = single(S_spec);
ic_flux = 0.02 + exp(-((b_idx - 22) .^ 2) / 90);

% Deterministic auditory spectrogram & temporal feature matrices for cepstral/delta probes
ab_idx = (1:32)';
af_idx = 1:15;
S_aud = 0.05 + 1.2 * exp(-((ab_idx - (8 + 0.7 * af_idx)) .^ 2) / 18) + 0.4 * exp(-((ab_idx - 22) .^ 2) / 25);
S_aud3 = cat(3, S_aud, 0.04 + 0.9 * exp(-((ab_idx - (12 + 0.5 * af_idx)) .^ 2) / 20));
X_feat = sin((1:20)' * (1:6) * 0.23) + 0.35 * cos((1:20)' * (1:6) * 0.41);
X_feat3 = cat(3, X_feat, 0.7 * cos((1:20)' * (1:6) * 0.19));
ic_delta5 = 0.15 * ones(4, 6);

% Scale conversion fixtures (strictly physical non-negative / ISO-valid domains)
hz_vec = [0, 100, 440, 1000, 4000, 8000];
hz_mat = [50, 250, 1000; 500, 2500, 10000];
hz_nd3 = reshape([60, 120, 250, 500, 1000, 2000, 4000, 8000], 2, 2, 2);
mel_vec = [0, 150, 549.64, 1000, 2146.1, 2840];
mel_mat = [80, 350, 1000; 600, 1700, 3050];
bark_vec = [0, 1.0, 4.5, 8.5, 13.5, 19.5];
bark_mat = [0.5, 2.5, 7.0; 11.0, 16.0, 22.0];
erb_vec = [0, 3.3, 10.0, 15.6, 24.5, 33.0];
erb_mat = [1.5, 6.0, 12.0; 18.0, 26.0, 35.0];
phon_vec = [10, 25, 40, 55, 70, 85];
phon_mat = [15, 35, 40; 50, 65, 80];
sone_vec = [0.15, 0.5, 1.0, 2.5, 8.0, 16.0];
sone_mat = [0.25, 0.75, 1.0; 2.0, 4.0, 12.0];

%% ========================================================================
%% 1. hz2mel & 2. mel2hz
%% ========================================================================
nk_probe('hz2mel', 'A', 'scalar_1000',     1, @() hz2mel(1000), 1e-9);
nk_probe('hz2mel', 'A', 'row_vec',         1, @() hz2mel(hz_vec), 1e-9);
nk_probe('hz2mel', 'A', 'col_vec',         1, @() hz2mel(hz_vec'), 1e-9);
nk_probe('hz2mel', 'A', 'mat_2d',          1, @() hz2mel(hz_mat), 1e-9);
nk_probe('hz2mel', 'B', 'oshaughnessy',    1, @() hz2mel(hz_vec, 'MelStyle', 'oshaughnessy'), 1e-9);
nk_probe('hz2mel', 'B', 'slaney_char',     1, @() hz2mel(hz_vec, 'MelStyle', 'slaney'), 1e-9);
nk_probe('hz2mel', 'B', 'slaney_str',      1, @() hz2mel(hz_mat, "MelStyle", "slaney"), 1e-9);
nk_probe('hz2mel', 'D', 'nd3_shape',       1, @() hz2mel(hz_nd3), 1e-9);
nk_probe('hz2mel', 'D', 'single_in',       1, @() hz2mel(single(hz_vec)), 1e-4);
nk_probe('hz2mel', 'D', 'single_slaney',   1, @() hz2mel(single(hz_vec), 'MelStyle', 'slaney'), 1e-4);
nk_probe_err('hz2mel', 'E', 'no_args',     1, @() hz2mel());
nk_probe_err('hz2mel', 'E', 'bad_style',   1, @() hz2mel(440, 'MelStyle', '__bad__'));
nk_probe_err('hz2mel', 'E', 'cplx_in',     1, @() hz2mel(440 + 10i));
nk_probe_err('hz2mel', 'E', 'too_many_out', 2, @() hz2mel(1000));

nk_probe('mel2hz', 'A', 'scalar_1000',     1, @() mel2hz(1000), 1e-9);
nk_probe('mel2hz', 'A', 'row_vec',         1, @() mel2hz(mel_vec), 1e-9);
nk_probe('mel2hz', 'A', 'col_vec',         1, @() mel2hz(mel_vec'), 1e-9);
nk_probe('mel2hz', 'A', 'mat_2d',          1, @() mel2hz(mel_mat), 1e-9);
nk_probe('mel2hz', 'B', 'oshaughnessy',    1, @() mel2hz(mel_vec, 'MelStyle', 'oshaughnessy'), 1e-9);
nk_probe('mel2hz', 'B', 'slaney_char',     1, @() mel2hz(mel_vec, 'MelStyle', 'slaney'), 1e-9);
nk_probe('mel2hz', 'B', 'slaney_roundtrip', 1, @() mel2hz(hz2mel(hz_vec, 'MelStyle', 'slaney'), "MelStyle", "slaney"), 1e-8);
nk_probe('mel2hz', 'D', 'nd3_shape',       1, @() mel2hz(hz2mel(hz_nd3)), 1e-8);
nk_probe('mel2hz', 'D', 'single_in',       1, @() mel2hz(single(mel_vec)), 1e-3);
nk_probe_err('mel2hz', 'E', 'no_args',     1, @() mel2hz());
nk_probe_err('mel2hz', 'E', 'bad_style',   1, @() mel2hz(1000, 'MelStyle', '__bad__'));
nk_probe_err('mel2hz', 'E', 'cplx_in',     1, @() mel2hz(500 + 5i));
nk_probe_err('mel2hz', 'E', 'too_many_out', 2, @() mel2hz(1000));

%% ========================================================================
%% 3. hz2bark & 4. bark2hz
%% ========================================================================
nk_probe('hz2bark', 'A', 'scalar_440',     1, @() hz2bark(440), 1e-9);
nk_probe('hz2bark', 'A', 'row_vec',        1, @() hz2bark(hz_vec), 1e-9);
nk_probe('hz2bark', 'A', 'col_vec',        1, @() hz2bark(hz_vec'), 1e-9);
nk_probe('hz2bark', 'A', 'mat_2d',         1, @() hz2bark(hz_mat), 1e-9);
nk_probe('hz2bark', 'D', 'nd3_shape',      1, @() hz2bark(hz_nd3), 1e-9);
nk_probe('hz2bark', 'D', 'single_in',      1, @() hz2bark(single(hz_vec)), 1e-4);
nk_probe_err('hz2bark', 'E', 'no_args',    1, @() hz2bark());
nk_probe_err('hz2bark', 'E', 'cplx_in',    1, @() hz2bark(100 + 2i));
nk_probe_err('hz2bark', 'E', 'too_many_in', 1, @() hz2bark(440, 2));
nk_probe_err('hz2bark', 'E', 'too_many_out', 2, @() hz2bark(440));

nk_probe('bark2hz', 'A', 'scalar_5',       1, @() bark2hz(5.0), 1e-9);
nk_probe('bark2hz', 'A', 'row_vec',        1, @() bark2hz(bark_vec), 1e-9);
nk_probe('bark2hz', 'A', 'col_vec',        1, @() bark2hz(bark_vec'), 1e-9);
nk_probe('bark2hz', 'A', 'mat_2d',         1, @() bark2hz(bark_mat), 1e-9);
nk_probe('bark2hz', 'D', 'nd3_roundtrip',  1, @() bark2hz(hz2bark(hz_nd3)), 1e-7);
nk_probe('bark2hz', 'D', 'single_in',      1, @() bark2hz(single(bark_vec)), 1e-3);
nk_probe_err('bark2hz', 'E', 'no_args',    1, @() bark2hz());
nk_probe_err('bark2hz', 'E', 'cplx_in',    1, @() bark2hz(3 + 1i));
nk_probe_err('bark2hz', 'E', 'too_many_in', 1, @() bark2hz(5.0, 2));
nk_probe_err('bark2hz', 'E', 'too_many_out', 2, @() bark2hz(5.0));

%% ========================================================================
%% 5. hz2erb & 6. erb2hz
%% ========================================================================
nk_probe('hz2erb', 'A', 'scalar_1000',     1, @() hz2erb(1000), 1e-9);
nk_probe('hz2erb', 'A', 'row_vec',         1, @() hz2erb(hz_vec), 1e-9);
nk_probe('hz2erb', 'A', 'col_vec',         1, @() hz2erb(hz_vec'), 1e-9);
nk_probe('hz2erb', 'A', 'mat_2d',          1, @() hz2erb(hz_mat), 1e-9);
nk_probe('hz2erb', 'D', 'nd3_shape',       1, @() hz2erb(hz_nd3), 1e-9);
nk_probe('hz2erb', 'D', 'single_in',       1, @() hz2erb(single(hz_vec)), 1e-4);
nk_probe_err('hz2erb', 'E', 'no_args',     1, @() hz2erb());
nk_probe_err('hz2erb', 'E', 'cplx_in',     1, @() hz2erb(200 + 3i));
nk_probe_err('hz2erb', 'E', 'too_many_in', 1, @() hz2erb(1000, 1));
nk_probe_err('hz2erb', 'E', 'too_many_out', 2, @() hz2erb(1000));

nk_probe('erb2hz', 'A', 'scalar_15',       1, @() erb2hz(15.0), 1e-9);
nk_probe('erb2hz', 'A', 'row_vec',         1, @() erb2hz(erb_vec), 1e-9);
nk_probe('erb2hz', 'A', 'col_vec',         1, @() erb2hz(erb_vec'), 1e-9);
nk_probe('erb2hz', 'A', 'mat_2d',          1, @() erb2hz(erb_mat), 1e-9);
nk_probe('erb2hz', 'D', 'nd3_roundtrip',   1, @() erb2hz(hz2erb(hz_nd3)), 1e-8);
nk_probe('erb2hz', 'D', 'single_in',       1, @() erb2hz(single(erb_vec)), 1e-3);
nk_probe_err('erb2hz', 'E', 'no_args',     1, @() erb2hz());
nk_probe_err('erb2hz', 'E', 'cplx_in',     1, @() erb2hz(10 + 1i));
nk_probe_err('erb2hz', 'E', 'too_many_in', 1, @() erb2hz(15.0, 1));
nk_probe_err('erb2hz', 'E', 'too_many_out', 2, @() erb2hz(15.0));

%% ========================================================================
%% 7. phon2sone & 8. sone2phon
%% ========================================================================
nk_probe('phon2sone', 'A', 'scalar_40',    1, @() phon2sone(40), 1e-9);
nk_probe('phon2sone', 'A', 'row_knee',     1, @() phon2sone(phon_vec), 1e-9);
nk_probe('phon2sone', 'A', 'col_vec',      1, @() phon2sone(phon_vec'), 1e-9);
nk_probe('phon2sone', 'A', 'mat_2d',       1, @() phon2sone(phon_mat), 1e-9);
nk_probe('phon2sone', 'B', 'iso_532_1',    1, @() phon2sone(phon_vec, 'ISO 532-1'), 1e-9);
nk_probe('phon2sone', 'B', 'iso_532_2',    1, @() phon2sone(phon_vec, 'ISO 532-2'), 1e-9);
nk_probe('phon2sone', 'B', 'iso_532_2_str', 1, @() phon2sone(phon_mat, "ISO 532-2"), 1e-9);
nk_probe('phon2sone', 'D', 'single_in',    1, @() phon2sone(single(phon_vec)), 1e-4);
nk_probe_err('phon2sone', 'E', 'no_args',  1, @() phon2sone());
nk_probe_err('phon2sone', 'E', 'bad_std',  1, @() phon2sone(40, 'ISO 999'));
nk_probe_err('phon2sone', 'E', 'cplx_in',  1, @() phon2sone(40 + 2i));
nk_probe_err('phon2sone', 'E', 'too_many_out', 2, @() phon2sone(40));

nk_probe('sone2phon', 'A', 'scalar_1',     1, @() sone2phon(1.0), 1e-9);
nk_probe('sone2phon', 'A', 'row_knee',     1, @() sone2phon(sone_vec), 1e-9);
nk_probe('sone2phon', 'A', 'col_vec',      1, @() sone2phon(sone_vec'), 1e-9);
nk_probe('sone2phon', 'A', 'mat_2d',       1, @() sone2phon(sone_mat), 1e-9);
nk_probe('sone2phon', 'B', 'iso_532_1',    1, @() sone2phon(sone_vec, 'ISO 532-1'), 1e-9);
nk_probe('sone2phon', 'B', 'iso_532_2',    1, @() sone2phon(sone_vec, 'ISO 532-2'), 1e-9);
nk_probe('sone2phon', 'B', 'iso_roundtrip', 1, @() sone2phon(phon2sone(phon_vec, 'ISO 532-2'), "ISO 532-2"), 1e-7);
nk_probe('sone2phon', 'D', 'single_in',    1, @() sone2phon(single(sone_vec)), 1e-4);
nk_probe_err('sone2phon', 'E', 'no_args',  1, @() sone2phon());
nk_probe_err('sone2phon', 'E', 'bad_std',  1, @() sone2phon(1.0, 'ISO 999'));
nk_probe_err('sone2phon', 'E', 'neg_sone', 1, @() sone2phon(-2.0));
nk_probe_err('sone2phon', 'E', 'too_many_out', 2, @() sone2phon(1.0));

%% ========================================================================
%% 9. spectralCentroid
%% ========================================================================
nk_probe('spectralCentroid', 'A', 'time_mono',     1, @() spectralCentroid(x_mono, fs), 1e-7);
nk_probe('spectralCentroid', 'A', 'time_stereo',   1, @() spectralCentroid(x_stereo, fs), 1e-7);
nk_probe('spectralCentroid', 'A', 'freq_2d',       1, @() spectralCentroid(S_spec, f_spec), 1e-9);
nk_probe('spectralCentroid', 'B', 'win_ovl_fft',   1, @() spectralCentroid(x_mono, fs, 'Window', w512, 'OverlapLength', 256, 'FFTLength', 512), 1e-7);
nk_probe('spectralCentroid', 'B', 'range_mag_str', 1, @() spectralCentroid(x_mono, fs, 'Range', [100, 6000], "SpectrumType", "magnitude"), 1e-7);
nk_probe('spectralCentroid', 'B', 'power_explicit', 1, @() spectralCentroid(x_mono, fs, 'Window', w256, 'OverlapLength', 128, 'SpectrumType', 'power'), 1e-7);
nk_probe('spectralCentroid', 'D', 'freq_3d_mchan', 1, @() spectralCentroid(S_spec3, f_spec), 1e-9);
nk_probe('spectralCentroid', 'D', 'single_time',   1, @() spectralCentroid(x_sng, fs), 1e-2);
nk_probe_err('spectralCentroid', 'E', 'no_args',   1, @() spectralCentroid());
nk_probe_err('spectralCentroid', 'E', 'bad_ovl',   1, @() spectralCentroid(x_mono, fs, 'Window', w256, 'OverlapLength', 300));
nk_probe_err('spectralCentroid', 'E', 'bad_fvec',  1, @() spectralCentroid(S_spec, [0; 100; 200]));
nk_probe_err('spectralCentroid', 'E', 'too_many_out', 2, @() spectralCentroid(x_mono, fs));

%% ========================================================================
%% 10. spectralSpread
%% ========================================================================
nk_probe('spectralSpread', 'A', 'time_mono',       1, @() spectralSpread(x_mono, fs), 1e-7);
nk_probe('spectralSpread', 'A', 'time_stereo',     1, @() spectralSpread(x_stereo, fs), 1e-7);
nk_probe('spectralSpread', 'A', 'freq_2d',         1, @() spectralSpread(S_spec, f_spec), 1e-9);
nk_probe('spectralSpread', 'B', 'win_ovl_fft',     1, @() spectralSpread(x_mono, fs, 'Window', w512, 'OverlapLength', 256, 'FFTLength', 512), 1e-7);
nk_probe('spectralSpread', 'B', 'range_mag_str',   1, @() spectralSpread(x_mono, fs, 'Range', [150, 5000], "SpectrumType", "magnitude"), 1e-7);
nk_probe('spectralSpread', 'D', 'freq_3d_mchan',   1, @() spectralSpread(S_spec3, f_spec), 1e-9);
nk_probe('spectralSpread', 'D', 'single_freq',     1, @() spectralSpread(S_spec_sng, f_spec), 1e-2);
nk_probe_err('spectralSpread', 'E', 'no_args',     1, @() spectralSpread());
nk_probe_err('spectralSpread', 'E', 'bad_fftlen',  1, @() spectralSpread(x_mono, fs, 'Window', w256, 'OverlapLength', 128, 'FFTLength', 128));
nk_probe_err('spectralSpread', 'E', 'bad_range',   1, @() spectralSpread(x_mono, fs, 'Range', [5000, 1000]));
nk_probe_err('spectralSpread', 'E', 'too_many_out', 3, @() spectralSpread(x_mono, fs));

%% ========================================================================
%% 11. spectralSkewness
%% ========================================================================
nk_probe('spectralSkewness', 'A', 'time_mono',     1, @() spectralSkewness(x_mono, fs), 1e-7);
nk_probe('spectralSkewness', 'A', 'time_stereo',   1, @() spectralSkewness(x_stereo, fs), 1e-7);
nk_probe('spectralSkewness', 'A', 'freq_2d',       1, @() spectralSkewness(S_spec, f_spec), 1e-9);
nk_probe('spectralSkewness', 'B', 'win_ovl_fft',   1, @() spectralSkewness(x_mono, fs, 'Window', w512, 'OverlapLength', 256, 'FFTLength', 512), 1e-7);
nk_probe('spectralSkewness', 'B', 'range_mag_str', 1, @() spectralSkewness(x_mono, fs, 'Range', [100, 6000], "SpectrumType", "magnitude"), 1e-7);
nk_probe('spectralSkewness', 'D', 'freq_3d_mchan', 1, @() spectralSkewness(S_spec3, f_spec), 1e-9);
nk_probe('spectralSkewness', 'D', 'single_freq',   1, @() spectralSkewness(S_spec_sng, f_spec), 1e-3);
nk_probe_err('spectralSkewness', 'E', 'no_args',   1, @() spectralSkewness());
nk_probe_err('spectralSkewness', 'E', 'bad_ovl',   1, @() spectralSkewness(x_mono, fs, 'Window', w256, 'OverlapLength', 260));
nk_probe_err('spectralSkewness', 'E', 'bad_fvec',  1, @() spectralSkewness(S_spec, [0; 500]));
nk_probe_err('spectralSkewness', 'E', 'bad_nv',    1, @() spectralSkewness(x_mono, fs, 'BadOptionXYZ', 1));

%% ========================================================================
%% 12. spectralKurtosis
%% ========================================================================
nk_probe('spectralKurtosis', 'A', 'time_mono',     1, @() spectralKurtosis(x_mono, fs), 1e-7);
nk_probe('spectralKurtosis', 'A', 'time_stereo',   1, @() spectralKurtosis(x_stereo, fs), 1e-7);
nk_probe('spectralKurtosis', 'A', 'freq_2d',       1, @() spectralKurtosis(S_spec, f_spec), 1e-8);
nk_probe('spectralKurtosis', 'B', 'win_ovl_fft',   1, @() spectralKurtosis(x_mono, fs, 'Window', w512, 'OverlapLength', 256, 'FFTLength', 512), 1e-7);
nk_probe('spectralKurtosis', 'B', 'range_mag_str', 1, @() spectralKurtosis(x_mono, fs, 'Range', [100, 6000], "SpectrumType", "magnitude"), 1e-7);
nk_probe('spectralKurtosis', 'D', 'freq_3d_mchan', 1, @() spectralKurtosis(S_spec3, f_spec), 1e-8);
nk_probe('spectralKurtosis', 'D', 'single_freq',   1, @() spectralKurtosis(S_spec_sng, f_spec), 1e-3);
nk_probe_err('spectralKurtosis', 'E', 'no_args',   1, @() spectralKurtosis());
nk_probe_err('spectralKurtosis', 'E', 'bad_ovl',   1, @() spectralKurtosis(x_mono, fs, 'Window', w256, 'OverlapLength', 256));
nk_probe_err('spectralKurtosis', 'E', 'bad_fvec',  1, @() spectralKurtosis(S_spec, [0; 500]));
nk_probe_err('spectralKurtosis', 'E', 'bad_nv',    1, @() spectralKurtosis(x_mono, fs, 'BadOptionXYZ', 1));

%% ========================================================================
%% 13. spectralFlatness
%% ========================================================================
nk_probe('spectralFlatness', 'A', 'time_mono',     1, @() spectralFlatness(x_mono, fs), 1e-8);
nk_probe('spectralFlatness', 'A', 'time_stereo',   1, @() spectralFlatness(x_stereo, fs), 1e-8);
nk_probe('spectralFlatness', 'A', 'freq_2d',       1, @() spectralFlatness(S_spec, f_spec), 1e-9);
nk_probe('spectralFlatness', 'B', 'win_ovl_fft',   1, @() spectralFlatness(x_mono, fs, 'Window', w512, 'OverlapLength', 256, 'FFTLength', 512), 1e-8);
nk_probe('spectralFlatness', 'B', 'range_mag_str', 1, @() spectralFlatness(x_mono, fs, 'Range', [100, 6000], "SpectrumType", "magnitude"), 1e-8);
nk_probe('spectralFlatness', 'D', 'freq_3d_mchan', 1, @() spectralFlatness(S_spec3, f_spec), 1e-9);
nk_probe('spectralFlatness', 'D', 'single_freq',   1, @() spectralFlatness(S_spec_sng, f_spec), 1e-4);
nk_probe_err('spectralFlatness', 'E', 'no_args',   1, @() spectralFlatness());
nk_probe_err('spectralFlatness', 'E', 'bad_ovl',   1, @() spectralFlatness(x_mono, fs, 'Window', w256, 'OverlapLength', 300));
nk_probe_err('spectralFlatness', 'E', 'bad_fvec',  1, @() spectralFlatness(S_spec, [0; 100]));
nk_probe_err('spectralFlatness', 'E', 'bad_nv',    1, @() spectralFlatness(x_mono, fs, 'BadOptionXYZ', 1));

%% ========================================================================
%% 14. spectralCrest
%% ========================================================================
nk_probe('spectralCrest', 'A', 'time_mono',        1, @() spectralCrest(x_mono, fs), 1e-7);
nk_probe('spectralCrest', 'A', 'time_stereo',      1, @() spectralCrest(x_stereo, fs), 1e-7);
nk_probe('spectralCrest', 'A', 'freq_2d',          1, @() spectralCrest(S_spec, f_spec), 1e-9);
nk_probe('spectralCrest', 'B', 'win_ovl_fft',      1, @() spectralCrest(x_mono, fs, 'Window', w512, 'OverlapLength', 256, 'FFTLength', 512), 1e-7);
nk_probe('spectralCrest', 'B', 'range_mag_str',    1, @() spectralCrest(x_mono, fs, 'Range', [100, 6000], "SpectrumType", "magnitude"), 1e-7);
nk_probe('spectralCrest', 'D', 'freq_3d_mchan',    1, @() spectralCrest(S_spec3, f_spec), 1e-9);
nk_probe('spectralCrest', 'D', 'single_freq',      1, @() spectralCrest(S_spec_sng, f_spec), 1e-4);
nk_probe_err('spectralCrest', 'E', 'no_args',      1, @() spectralCrest());
nk_probe_err('spectralCrest', 'E', 'bad_ovl',      1, @() spectralCrest(x_mono, fs, 'Window', w256, 'OverlapLength', 300));
nk_probe_err('spectralCrest', 'E', 'bad_fvec',     1, @() spectralCrest(S_spec, [0; 100]));
nk_probe_err('spectralCrest', 'E', 'bad_nv',       1, @() spectralCrest(x_mono, fs, 'BadOptionXYZ', 1));

%% ========================================================================
%% 15. spectralDecrease
%% ========================================================================
nk_probe('spectralDecrease', 'A', 'time_mono',     1, @() spectralDecrease(x_mono, fs), 1e-8);
nk_probe('spectralDecrease', 'A', 'time_stereo',   1, @() spectralDecrease(x_stereo, fs), 1e-8);
nk_probe('spectralDecrease', 'A', 'freq_2d',       1, @() spectralDecrease(S_spec, f_spec), 1e-9);
nk_probe('spectralDecrease', 'B', 'win_ovl_fft',   1, @() spectralDecrease(x_mono, fs, 'Window', w512, 'OverlapLength', 256, 'FFTLength', 512), 1e-8);
nk_probe('spectralDecrease', 'B', 'range_mag_str', 1, @() spectralDecrease(x_mono, fs, 'Range', [100, 6000], "SpectrumType", "magnitude"), 1e-8);
nk_probe('spectralDecrease', 'D', 'freq_3d_mchan', 1, @() spectralDecrease(S_spec3, f_spec), 1e-9);
nk_probe('spectralDecrease', 'D', 'single_freq',   1, @() spectralDecrease(S_spec_sng, f_spec), 1e-4);
nk_probe_err('spectralDecrease', 'E', 'no_args',   1, @() spectralDecrease());
nk_probe_err('spectralDecrease', 'E', 'bad_ovl',   1, @() spectralDecrease(x_mono, fs, 'Window', w256, 'OverlapLength', 300));
nk_probe_err('spectralDecrease', 'E', 'bad_fvec',  1, @() spectralDecrease(S_spec, [0; 100]));
nk_probe_err('spectralDecrease', 'E', 'too_many_out', 2, @() spectralDecrease(x_mono, fs));

%% ========================================================================
%% 16. spectralSlope
%% ========================================================================
nk_probe('spectralSlope', 'A', 'time_mono',        1, @() spectralSlope(x_mono, fs), 1e-9);
nk_probe('spectralSlope', 'A', 'time_stereo',      1, @() spectralSlope(x_stereo, fs), 1e-9);
nk_probe('spectralSlope', 'A', 'freq_2d',          1, @() spectralSlope(S_spec, f_spec), 1e-10);
nk_probe('spectralSlope', 'B', 'win_ovl_fft',      1, @() spectralSlope(x_mono, fs, 'Window', w512, 'OverlapLength', 256, 'FFTLength', 512), 1e-9);
nk_probe('spectralSlope', 'B', 'range_mag_str',    1, @() spectralSlope(x_mono, fs, 'Range', [100, 6000], "SpectrumType", "magnitude"), 1e-9);
nk_probe('spectralSlope', 'D', 'freq_3d_mchan',    1, @() spectralSlope(S_spec3, f_spec), 1e-10);
nk_probe('spectralSlope', 'D', 'single_freq',      1, @() spectralSlope(S_spec_sng, f_spec), 1e-5);
nk_probe_err('spectralSlope', 'E', 'no_args',      1, @() spectralSlope());
nk_probe_err('spectralSlope', 'E', 'bad_fftlen',   1, @() spectralSlope(x_mono, fs, 'Window', w256, 'OverlapLength', 128, 'FFTLength', 64));
nk_probe_err('spectralSlope', 'E', 'bad_range',    1, @() spectralSlope(x_mono, fs, 'Range', [6000, 200]));
nk_probe_err('spectralSlope', 'E', 'too_many_out', 2, @() spectralSlope(x_mono, fs));

%% ========================================================================
%% 17. spectralRolloffPoint
%% ========================================================================
nk_probe('spectralRolloffPoint', 'A', 'time_mono',     1, @() spectralRolloffPoint(x_mono, fs), 1e-7);
nk_probe('spectralRolloffPoint', 'A', 'time_stereo',   1, @() spectralRolloffPoint(x_stereo, fs), 1e-7);
nk_probe('spectralRolloffPoint', 'A', 'freq_2d',       1, @() spectralRolloffPoint(S_spec, f_spec), 1e-9);
nk_probe('spectralRolloffPoint', 'B', 'thresh_085',    1, @() spectralRolloffPoint(x_mono, fs, 'Threshold', 0.85), 1e-7);
nk_probe('spectralRolloffPoint', 'B', 'thresh_050_freq', 1, @() spectralRolloffPoint(S_spec, f_spec, 'Threshold', 0.50), 1e-9);
nk_probe('spectralRolloffPoint', 'B', 'win_range_mag', 1, @() spectralRolloffPoint(x_mono, fs, 'Window', w512, 'OverlapLength', 256, 'FFTLength', 512, 'Range', [100, 6000], "SpectrumType", "magnitude"), 1e-7);
nk_probe('spectralRolloffPoint', 'D', 'freq_3d_mchan', 1, @() spectralRolloffPoint(S_spec3, f_spec, 'Threshold', 0.90), 1e-9);
nk_probe('spectralRolloffPoint', 'D', 'single_freq',   1, @() spectralRolloffPoint(S_spec_sng, f_spec), 1e-2);
nk_probe_err('spectralRolloffPoint', 'E', 'no_args',   1, @() spectralRolloffPoint());
nk_probe_err('spectralRolloffPoint', 'E', 'bad_thresh', 1, @() spectralRolloffPoint(x_mono, fs, 'Threshold', 1.5));
nk_probe_err('spectralRolloffPoint', 'E', 'bad_ovl',   1, @() spectralRolloffPoint(x_mono, fs, 'Window', w256, 'OverlapLength', 300));
nk_probe_err('spectralRolloffPoint', 'E', 'too_many_out', 2, @() spectralRolloffPoint(x_mono, fs));

%% ========================================================================
%% 18. spectralFlux
%% ========================================================================
nk_probe('spectralFlux', 'A', 'time_mono',         1, @() spectralFlux(x_mono, fs), 1e-8);
nk_probe('spectralFlux', 'A', 'time_stereo',       1, @() spectralFlux(x_stereo, fs), 1e-8);
nk_probe('spectralFlux', 'A', 'freq_2d',           1, @() spectralFlux(S_spec, f_spec), 1e-9);
nk_probe('spectralFlux', 'A', 'freq_with_ic',      1, @() spectralFlux(S_spec, f_spec, ic_flux), 1e-9);
nk_probe('spectralFlux', 'B', 'norm_l1',           1, @() spectralFlux(x_mono, fs, 'NormType', 1), 1e-8);
nk_probe('spectralFlux', 'B', 'win_range_mag',     1, @() spectralFlux(x_mono, fs, 'Window', w512, 'OverlapLength', 256, 'FFTLength', 512, 'Range', [100, 6000], "SpectrumType", "magnitude", "NormType", 2), 1e-8);
nk_probe('spectralFlux', 'C', 'freq_2out_state',   2, @() spectralFlux(S_spec, f_spec), 1e-9);
nk_probe('spectralFlux', 'C', 'freq_2out_ic_l1',   2, @() spectralFlux(S_spec, f_spec, ic_flux, 'NormType', 1), 1e-9);
nk_probe('spectralFlux', 'D', 'freq_3d_mchan',     1, @() spectralFlux(S_spec3, f_spec), 1e-9);
nk_probe('spectralFlux', 'D', 'single_freq',       1, @() spectralFlux(S_spec_sng, f_spec), 1e-4);
nk_probe_err('spectralFlux', 'E', 'no_args',       1, @() spectralFlux());
nk_probe_err('spectralFlux', 'E', 'bad_norm',      1, @() spectralFlux(x_mono, fs, 'NormType', 3));
nk_probe_err('spectralFlux', 'E', 'ic_on_time_err', 1, @() spectralFlux(x_mono, fs, ic_flux));
nk_probe_err('spectralFlux', 'E', 'time_2out_err', 2, @() spectralFlux(x_mono, fs));

%% ========================================================================
%% 19. spectralEntropy
%% ========================================================================
nk_probe('spectralEntropy', 'A', 'time_mono',      1, @() spectralEntropy(x_mono, fs), 1e-8);
nk_probe('spectralEntropy', 'A', 'time_stereo',    1, @() spectralEntropy(x_stereo, fs), 1e-8);
nk_probe('spectralEntropy', 'A', 'freq_2d',        1, @() spectralEntropy(S_spec, f_spec), 1e-9);
nk_probe('spectralEntropy', 'B', 'win_ovl_fft',    1, @() spectralEntropy(x_mono, fs, 'Window', w512, 'OverlapLength', 256, 'FFTLength', 512), 1e-8);
nk_probe('spectralEntropy', 'B', 'range_mag_str',  1, @() spectralEntropy(x_mono, fs, 'Range', [100, 6000], "SpectrumType", "magnitude"), 1e-8);
nk_probe('spectralEntropy', 'D', 'freq_3d_mchan',  1, @() spectralEntropy(S_spec3, f_spec), 1e-9);
nk_probe('spectralEntropy', 'D', 'single_freq',    1, @() spectralEntropy(S_spec_sng, f_spec), 1e-4);
nk_probe_err('spectralEntropy', 'E', 'no_args',    1, @() spectralEntropy());
nk_probe_err('spectralEntropy', 'E', 'bad_ovl',    1, @() spectralEntropy(x_mono, fs, 'Window', w256, 'OverlapLength', 300));
nk_probe_err('spectralEntropy', 'E', 'bad_fvec',   1, @() spectralEntropy(S_spec, [0; 100]));
nk_probe_err('spectralEntropy', 'E', 'bad_nv',     1, @() spectralEntropy(x_mono, fs, 'BadOptionXYZ', 1));

%% ========================================================================
%% 20. melSpectrogram
%% ========================================================================
nk_probe('melSpectrogram', 'A', 'default_mono',    1, @() melSpectrogram(x_mono, fs), 1e-7);
nk_probe('melSpectrogram', 'A', 'stereo_3d_out',   1, @() melSpectrogram(x_stereo, fs), 1e-7);
nk_probe('melSpectrogram', 'B', 'bands16_win512',  1, @() melSpectrogram(x_mono, fs, 'NumBands', 16, 'Window', w512, 'OverlapLength', 256, 'FFTLength', 512), 1e-7);
nk_probe('melSpectrogram', 'B', 'oshaugh_mag_log', 1, @() melSpectrogram(x_mono, fs, 'NumBands', 20, 'MelStyle', 'oshaughnessy', 'SpectrumType', 'magnitude', 'ApplyLog', true), 1e-7);
nk_probe('melSpectrogram', 'B', 'slaney_area_warp', 1, @() melSpectrogram(x_mono, fs, "NumBands", 12, "MelStyle", "slaney", "FilterBankNormalization", "area", "FilterBankDesignDomain", "warped", "FrequencyRange", [80, 6500]), 1e-7);
nk_probe('melSpectrogram', 'B', 'norm_none_winf',  1, @() melSpectrogram(x_mono, fs, 'NumBands', 12, 'FilterBankNormalization', 'none', 'WindowNormalization', false), 1e-7);
nk_probe('melSpectrogram', 'C', 'two_out_sf',      2, @() melSpectrogram(x_mono, fs, 'NumBands', 16), 1e-7);
nk_probe('melSpectrogram', 'C', 'three_out_sft',   3, @() melSpectrogram(x_mono, fs, 'NumBands', 16), 1e-7);
nk_probe('melSpectrogram', 'D', 'single_in',       1, @() melSpectrogram(x_sng, fs, 'NumBands', 16), 1e-3);
nk_probe_err('melSpectrogram', 'E', 'no_args',     1, @() melSpectrogram());
nk_probe_err('melSpectrogram', 'E', 'neg_fs',      1, @() melSpectrogram(x_mono, -16000));
nk_probe_err('melSpectrogram', 'E', 'bad_style',   1, @() melSpectrogram(x_mono, fs, 'MelStyle', '__bad__'));
nk_probe_err('melSpectrogram', 'E', 'too_many_out', 4, @() melSpectrogram(x_mono, fs));

%% ========================================================================
%% 21. cepstralCoefficients
%% ========================================================================
nk_probe('cepstralCoefficients', 'A', 'default_13',    1, @() cepstralCoefficients(S_aud), 1e-8);
nk_probe('cepstralCoefficients', 'B', 'numcoeffs_8',   1, @() cepstralCoefficients(S_aud, 'NumCoeffs', 8), 1e-8);
nk_probe('cepstralCoefficients', 'B', 'rect_cubicroot', 1, @() cepstralCoefficients(S_aud, 'NumCoeffs', 10, 'Rectification', 'cubic-root'), 1e-8);
nk_probe('cepstralCoefficients', 'B', 'rect_none_str', 1, @() cepstralCoefficients(S_aud - 0.5, "NumCoeffs", 6, "Rectification", "none"), 1e-8);
nk_probe('cepstralCoefficients', 'D', 'nd3_mchan',     1, @() cepstralCoefficients(S_aud3, 'NumCoeffs', 8), 1e-8);
nk_probe('cepstralCoefficients', 'D', 'single_in',     1, @() cepstralCoefficients(single(S_aud), 'NumCoeffs', 8), 1e-4);
nk_probe_err('cepstralCoefficients', 'E', 'no_args',   1, @() cepstralCoefficients());
nk_probe_err('cepstralCoefficients', 'E', 'bad_rect',  1, @() cepstralCoefficients(S_aud, 'Rectification', '__bad__'));
nk_probe_err('cepstralCoefficients', 'E', 'too_many_out_3', 3, @() cepstralCoefficients(S_aud));
nk_probe_err('cepstralCoefficients', 'E', 'too_many_out', 2, @() cepstralCoefficients(S_aud));

%% ========================================================================
%% 22. mfcc
%% ========================================================================
nk_probe('mfcc', 'A', 'default_mono',      1, @() mfcc(x_mono, fs), 1e-7);
nk_probe('mfcc', 'A', 'stereo_3d',         1, @() mfcc(x_stereo, fs), 1e-7);
nk_probe('mfcc', 'B', 'logenergy_replace', 1, @() mfcc(x_mono, fs, 'LogEnergy', 'Replace', 'NumCoeffs', 13), 1e-7);
nk_probe('mfcc', 'B', 'logenergy_ignore',  1, @() mfcc(x_mono, fs, 'LogEnergy', 'Ignore', 'NumCoeffs', 10), 1e-7);
nk_probe('mfcc', 'B', 'cubicroot_win512',  1, @() mfcc(x_mono, fs, "LogEnergy", "Append", "Rectification", "cubic-root", "Window", w512, "OverlapLength", 256, "FFTLength", 512, "DeltaWindowLength", 5), 1e-7);
nk_probe('mfcc', 'C', 'two_out_delta',     2, @() mfcc(x_mono, fs, 'NumCoeffs', 8), 1e-7);
nk_probe('mfcc', 'C', 'three_out_dd',      3, @() mfcc(x_mono, fs, 'NumCoeffs', 8), 1e-7);
nk_probe('mfcc', 'C', 'four_out_loc',      4, @() mfcc(x_mono, fs, 'NumCoeffs', 8, 'DeltaWindowLength', 5), 1e-7);
nk_probe('mfcc', 'D', 'single_in',         1, @() mfcc(x_sng, fs, 'NumCoeffs', 8), 1e-3);
nk_probe_err('mfcc', 'E', 'no_args',       1, @() mfcc());
nk_probe_err('mfcc', 'E', 'bad_logenergy', 1, @() mfcc(x_mono, fs, 'LogEnergy', '__bad__'));
nk_probe_err('mfcc', 'E', 'bad_ovl',       1, @() mfcc(x_mono, fs, 'Window', w256, 'OverlapLength', 300));
nk_probe_err('mfcc', 'E', 'too_many_out',  5, @() mfcc(x_mono, fs));

%% ========================================================================
%% 23. gtcc
%% ========================================================================
nk_probe('gtcc', 'A', 'default_mono',      1, @() gtcc(x_mono, fs), 1e-7);
nk_probe('gtcc', 'A', 'stereo_3d',         1, @() gtcc(x_stereo, fs), 1e-7);
nk_probe('gtcc', 'B', 'logenergy_replace', 1, @() gtcc(x_mono, fs, 'LogEnergy', 'Replace', 'NumCoeffs', 13), 1e-7);
nk_probe('gtcc', 'B', 'logenergy_ignore',  1, @() gtcc(x_mono, fs, 'LogEnergy', 'Ignore', 'NumCoeffs', 10), 1e-7);
nk_probe('gtcc', 'B', 'time_dom_cubicroot', 1, @() gtcc(x_mono, fs, "FilterDomain", "time", "Rectification", "cubic-root", "FrequencyRange", [100, 6000], "Window", w512, "OverlapLength", 256, "DeltaWindowLength", 5), 1e-6);
nk_probe('gtcc', 'B', 'freq_dom_win512',   1, @() gtcc(x_mono, fs, 'FilterDomain', 'frequency', 'Window', w512, 'OverlapLength', 256, 'FFTLength', 512), 1e-7);
nk_probe('gtcc', 'C', 'two_out_delta',     2, @() gtcc(x_mono, fs, 'NumCoeffs', 8), 1e-7);
nk_probe('gtcc', 'C', 'four_out_loc',      4, @() gtcc(x_mono, fs, 'NumCoeffs', 8, 'DeltaWindowLength', 5), 1e-7);
nk_probe('gtcc', 'D', 'single_in',         1, @() gtcc(x_sng, fs, 'NumCoeffs', 8), 1e-3);
nk_probe_err('gtcc', 'E', 'no_args',       1, @() gtcc());
nk_probe_err('gtcc', 'E', 'bad_domain',    1, @() gtcc(x_mono, fs, 'FilterDomain', '__bad__'));
nk_probe_err('gtcc', 'E', 'bad_ovl',       1, @() gtcc(x_mono, fs, 'Window', w256, 'OverlapLength', 300));
nk_probe_err('gtcc', 'E', 'too_many_out',  5, @() gtcc(x_mono, fs));

%% ========================================================================
%% 24. audioDelta
%% ========================================================================
nk_probe('audioDelta', 'A', 'default_win9',    1, @() audioDelta(X_feat), 1e-9);
nk_probe('audioDelta', 'A', 'win5',            1, @() audioDelta(X_feat, 5), 1e-9);
nk_probe('audioDelta', 'A', 'win3',            1, @() audioDelta(X_feat, 3), 1e-9);
nk_probe('audioDelta', 'A', 'win5_with_ic',    1, @() audioDelta(X_feat, 5, ic_delta5), 1e-9);
nk_probe('audioDelta', 'C', 'two_out_state',   2, @() audioDelta(X_feat, 5), 1e-9);
nk_probe('audioDelta', 'C', 'stream_2chunks',  2, @() h_audio_delta_stream(X_feat, 5), 1e-9);
nk_probe('audioDelta', 'D', 'nd3_features',    1, @() audioDelta(X_feat3, 5), 1e-9);
nk_probe('audioDelta', 'D', 'single_in',       1, @() audioDelta(single(X_feat), 5), 1e-5);
nk_probe_err('audioDelta', 'E', 'no_args',     1, @() audioDelta());
nk_probe_err('audioDelta', 'E', 'even_win',    1, @() audioDelta(X_feat, 4));
nk_probe_err('audioDelta', 'E', 'win_lt3',     1, @() audioDelta(X_feat, 1));
nk_probe_err('audioDelta', 'E', 'bad_ic_rows', 1, @() audioDelta(X_feat, 5, ones(2, 6)));
nk_probe_err('audioDelta', 'E', 'too_many_out', 3, @() audioDelta(X_feat, 5));

%% ========================================================================
%% 25. pitch
%% ========================================================================
nk_probe('pitch', 'A', 'default_ncf_mono', 1, @() pitch(x_mono, fs), 1e-4);
nk_probe('pitch', 'A', 'stereo_2col',      1, @() pitch(x_stereo, fs), 1e-4);
nk_probe('pitch', 'B', 'method_ncf',       1, @() pitch(x_mono, fs, 'Method', 'NCF', 'Range', [80, 500]), 1e-4);
nk_probe('pitch', 'B', 'method_pef',       1, @() pitch(x_mono, fs, 'Method', 'PEF', 'Range', [80, 500]), 1e-3);
nk_probe('pitch', 'B', 'method_cep',       1, @() pitch(x_mono, fs, 'Method', 'CEP', 'Range', [80, 500]), 1e-3);
nk_probe('pitch', 'B', 'method_lhs',       1, @() pitch(x_mono, fs, 'Method', 'LHS', 'Range', [80, 500]), 1e-3);
nk_probe('pitch', 'B', 'method_srh_med3',  1, @() pitch(x_mono, fs, "Method", "SRH", "Range", [80, 500], "WindowLength", 800, "OverlapLength", 600, "MedianFilterLength", 3), 1e-3);
nk_probe('pitch', 'C', 'two_out_f0_loc',   2, @() pitch(x_mono, fs, 'Method', 'NCF'), 1e-4);
nk_probe('pitch', 'D', 'single_in',        1, @() pitch(x_sng, fs, 'Method', 'NCF'), 1e-1);
nk_probe_err('pitch', 'E', 'no_args',      1, @() pitch());
nk_probe_err('pitch', 'E', 'bad_method',   1, @() pitch(x_mono, fs, 'Method', '__bad__'));
nk_probe_err('pitch', 'E', 'bad_ovl',      1, @() pitch(x_mono, fs, 'WindowLength', 400, 'OverlapLength', 500));
nk_probe_err('pitch', 'E', 'too_many_out', 3, @() pitch(x_mono, fs));

%% ========================================================================
%% 26. harmonicRatio
%% ========================================================================
nk_probe('harmonicRatio', 'A', 'default_mono',   1, @() harmonicRatio(x_mono, fs), 1e-6);
nk_probe('harmonicRatio', 'A', 'stereo_2col',    1, @() harmonicRatio(x_stereo, fs), 1e-6);
nk_probe('harmonicRatio', 'B', 'win512_ovl256',  1, @() harmonicRatio(x_mono, fs, 'Window', w512, 'OverlapLength', 256), 1e-6);
nk_probe('harmonicRatio', 'B', 'win256_str_nv',  1, @() harmonicRatio(x_mono, fs, "Window", w256, "OverlapLength", 128), 1e-6);
nk_probe('harmonicRatio', 'D', 'single_in',      1, @() harmonicRatio(x_sng, fs), 1e-3);
nk_probe_err('harmonicRatio', 'E', 'no_args',    1, @() harmonicRatio());
nk_probe_err('harmonicRatio', 'E', 'neg_fs',     1, @() harmonicRatio(x_mono, -16000));
nk_probe_err('harmonicRatio', 'E', 'bad_ovl',    1, @() harmonicRatio(x_mono, fs, 'Window', w256, 'OverlapLength', 300));
nk_probe_err('harmonicRatio', 'E', 'too_many_out', 2, @() harmonicRatio(x_mono, fs));

%% ========================================================================
%% 27. audiowrite, 28. audioread & 29. audioinfo
%% ========================================================================
nk_probe('audiowrite', 'A', 'wav_mono_16bit',    2, @() h_audiowrite_probe('mono16'), 1e-4);
nk_probe('audiowrite', 'A', 'wav_stereo_16bit',  2, @() h_audiowrite_probe('stereo16'), 1e-4);
nk_probe('audiowrite', 'B', 'wav_bits24_meta',   2, @() h_audiowrite_probe('bits24_meta'), 1e-6);
nk_probe('audiowrite', 'B', 'wav_bits32_str',    2, @() h_audiowrite_probe('bits32_str'), 1e-6);
nk_probe('audiowrite', 'D', 'int16_input_wav',   2, @() h_audiowrite_probe('int16_in'), 1e-6);
nk_probe_err('audiowrite', 'E', 'no_args',       0, @() audiowrite());
nk_probe_err('audiowrite', 'E', 'neg_fs',        0, @() h_audiowrite_bad_fs());
nk_probe_err('audiowrite', 'E', 'too_many_out',  1, @() h_audiowrite_too_many_out());

nk_probe('audioread', 'A', 'full_1out',          1, @() h_audioread_probe('full_1out'), 1e-4);
nk_probe('audioread', 'A', 'range_subslice',     2, @() h_audioread_probe('range_sub'), 1e-4);
nk_probe('audioread', 'A', 'range_to_inf',       2, @() h_audioread_probe('range_inf'), 1e-4);
nk_probe('audioread', 'B', 'datatype_double',    2, @() h_audioread_probe('dt_double'), 1e-4);
nk_probe('audioread', 'B', 'datatype_native_i16', 2, @() h_audioread_probe('dt_native'), 1e-11);
nk_probe('audioread', 'B', 'range_and_native',   2, @() h_audioread_probe('range_native'), 1e-11);
nk_probe('audioread', 'C', 'two_out_y_fs',       2, @() h_audioread_probe('two_out'), 1e-4);
nk_probe('audioread', 'D', 'stereo_string_path', 2, @() h_audioread_probe('stereo_str'), 1e-4);
nk_probe_err('audioread', 'E', 'no_args',        1, @() audioread());
nk_probe_err('audioread', 'E', 'missing_file',   1, @() audioread('__nk_nonexistent_audio_99999__.wav'));
nk_probe_err('audioread', 'E', 'bad_range',      1, @() h_audioread_bad_range());
nk_probe_err('audioread', 'E', 'too_many_out',   3, @() h_audioread_too_many_out());

nk_probe('audioinfo', 'A', 'mono16_fields',      1, @() h_audioinfo_probe('mono16'), 1e-11);
nk_probe('audioinfo', 'B', 'stereo24_meta',      1, @() h_audioinfo_probe('stereo24_meta'), 1e-11);
nk_probe('audioinfo', 'D', 'string_path_in',     1, @() h_audioinfo_probe('str_path'), 1e-11);
nk_probe_err('audioinfo', 'E', 'no_args',        1, @() audioinfo());
nk_probe_err('audioinfo', 'E', 'missing_file',   1, @() audioinfo('__nk_nonexistent_audio_99999__.wav'));
nk_probe_err('audioinfo', 'E', 'too_many_out',   2, @() h_audioinfo_too_many_out());

%% ========================================================================
%% 30. midiread
%% ========================================================================
nk_probe('midiread', 'A', 'default_any_ctrl',    1, @() h_midiread_probe('default'), 1e-11);
nk_probe('midiread', 'A', 'scalar_init_val',     1, @() h_midiread_probe('scalar_init'), 1e-11);
nk_probe('midiread', 'A', 'vec_controls_init',   1, @() h_midiread_probe('vec_init'), 1e-11);
nk_probe('midiread', 'B', 'mode_normalized',     1, @() h_midiread_probe('normalized'), 1e-11);
nk_probe('midiread', 'B', 'mode_rawmidi',        1, @() h_midiread_probe('rawmidi'), 1e-11);
nk_probe_err('midiread', 'E', 'no_args',         1, @() midiread());
nk_probe_err('midiread', 'E', 'bad_type_char',   1, @() midiread('__nk_not_a_midicontrols_obj__.mid'));
nk_probe_err('midiread', 'E', 'bad_type_num',    1, @() midiread(42));
nk_probe_err('midiread', 'E', 'too_many_out',    2, @() h_midiread_2out());

%% ========================================================================
%% Local Helpers (self-cleaning temp files & warning-isolated MIDI controls)
%% ========================================================================
function [d_full, d_cat] = h_audio_delta_stream(X, winLen)
    [d1, st1] = audioDelta(X(1:10, :), winLen);
    [d2, ~]   = audioDelta(X(11:20, :), winLen, st1);
    d_full = audioDelta(X, winLen);
    d_cat  = [d1; d2];
end

function [y_out, meta] = h_audiowrite_probe(mode)
    tmp = [tempname(), '.wav'];
    cleaner = onCleanup(@() h_rm_if_exists(tmp));
    t = (0:127)' / 8000;
    y1 = 0.5 * sin(2 * pi * 250 * t);
    y2 = 0.25 * cos(2 * pi * 500 * t);
    switch mode
        case 'mono16'
            audiowrite(tmp, y1, 8000);
            [y_out, fs_r] = audioread(tmp);
            inf_s = audioinfo(tmp);
            meta = [fs_r, inf_s.NumChannels, inf_s.TotalSamples, inf_s.BitsPerSample];
        case 'stereo16'
            audiowrite(tmp, [y1, y2], 8000, 'BitsPerSample', 16);
            [y_out, fs_r] = audioread(tmp);
            inf_s = audioinfo(tmp);
            meta = [fs_r, inf_s.NumChannels, inf_s.TotalSamples, inf_s.BitsPerSample];
        case 'bits24_meta'
            audiowrite(tmp, [y1, y2], 16000, 'BitsPerSample', 24, 'Title', 'NKTitle', 'Artist', 'NKArtist', 'Comment', 'NKComment');
            [y_out, fs_r] = audioread(tmp);
            inf_s = audioinfo(tmp);
            meta = {fs_r, inf_s.NumChannels, inf_s.TotalSamples, inf_s.BitsPerSample};
        case 'bits32_str'
            audiowrite(string(tmp), y1, 16000, "BitsPerSample", 32);
            [y_out, fs_r] = audioread(tmp);
            inf_s = audioinfo(tmp);
            meta = [fs_r, inf_s.NumChannels, inf_s.TotalSamples, inf_s.BitsPerSample];
        case 'int16_in'
            yi16 = int16([0; 8192; -8192; 16384; -16384; 4096; -4096; 0]);
            audiowrite(tmp, yi16, 8000, 'BitsPerSample', 16);
            [y_out, fs_r] = audioread(tmp, 'native');
            meta = fs_r;
        otherwise
            error('unknown mode');
    end
    clear cleaner;
end

function h_audiowrite_bad_fs()
    tmp = [tempname(), '.wav'];
    cleaner = onCleanup(@() h_rm_if_exists(tmp));
    audiowrite(tmp, [0.1; -0.1; 0.2], -8000);
    clear cleaner;
end

function y = h_audiowrite_too_many_out()
    tmp = [tempname(), '.wav'];
    cleaner = onCleanup(@() h_rm_if_exists(tmp));
    y = audiowrite(tmp, [0.1; -0.1; 0.2], 8000);
    clear cleaner;
end

function [o1, o2] = h_audioread_probe(mode)
    tmp = [tempname(), '.wav'];
    cleaner = onCleanup(@() h_rm_if_exists(tmp));
    yi16 = int16(round(12000 * sin(2 * pi * (0:99)' / 20)));
    yi16_st = [yi16, int16(round(8000 * cos(2 * pi * (0:99)' / 25)))];
    switch mode
        case 'full_1out'
            audiowrite(tmp, yi16, 8000, 'BitsPerSample', 16);
            o1 = audioread(tmp);
            o2 = [];
        case 'two_out'
            audiowrite(tmp, yi16, 8000, 'BitsPerSample', 16);
            [o1, o2] = audioread(tmp);
        case 'range_sub'
            audiowrite(tmp, yi16, 8000, 'BitsPerSample', 16);
            [o1, o2] = audioread(tmp, [11, 35]);
        case 'range_inf'
            audiowrite(tmp, yi16, 8000, 'BitsPerSample', 16);
            [o1, o2] = audioread(tmp, [75, Inf]);
        case 'dt_double'
            audiowrite(tmp, yi16, 8000, 'BitsPerSample', 16);
            [o1, o2] = audioread(tmp, 'double');
        case 'dt_native'
            audiowrite(tmp, yi16, 8000, 'BitsPerSample', 16);
            [o1, o2] = audioread(tmp, 'native');
        case 'range_native'
            audiowrite(tmp, yi16, 8000, 'BitsPerSample', 16);
            [o1, o2] = audioread(tmp, [5, 24], "native");
        case 'stereo_str'
            audiowrite(tmp, yi16_st, 16000, 'BitsPerSample', 16);
            [o1, o2] = audioread(string(tmp));
        otherwise
            error('unknown mode');
    end
    clear cleaner;
end

function y = h_audioread_bad_range()
    tmp = [tempname(), '.wav'];
    cleaner = onCleanup(@() h_rm_if_exists(tmp));
    audiowrite(tmp, [0.1; -0.1; 0.2; -0.2], 8000);
    y = audioread(tmp, [0, 3]);
    clear cleaner;
end

function [a, b, c] = h_audioread_too_many_out()
    tmp = [tempname(), '.wav'];
    cleaner = onCleanup(@() h_rm_if_exists(tmp));
    audiowrite(tmp, [0.1; -0.1; 0.2; -0.2], 8000);
    [a, b, c] = audioread(tmp);
    clear cleaner;
end

function out = h_audioinfo_probe(mode)
    tmp = [tempname(), '.wav'];
    cleaner = onCleanup(@() h_rm_if_exists(tmp));
    t = (0:159)' / 8000;
    y1 = 0.4 * sin(2 * pi * 200 * t);
    y2 = 0.3 * cos(2 * pi * 400 * t);
    switch mode
        case 'mono16'
            audiowrite(tmp, y1, 8000, 'BitsPerSample', 16);
            inf_s = audioinfo(tmp);
            out = {inf_s.CompressionMethod, inf_s.NumChannels, inf_s.SampleRate, inf_s.TotalSamples, inf_s.Duration, inf_s.BitsPerSample};
        case 'stereo24_meta'
            audiowrite(tmp, [y1, y2], 16000, 'BitsPerSample', 24);
            inf_s = audioinfo(tmp);
            out = {inf_s.CompressionMethod, inf_s.NumChannels, inf_s.SampleRate, inf_s.TotalSamples, inf_s.Duration, inf_s.BitsPerSample};
        case 'str_path'
            audiowrite(tmp, y1, 16000, 'BitsPerSample', 16);
            inf_s = audioinfo(string(tmp));
            out = {inf_s.CompressionMethod, inf_s.NumChannels, inf_s.SampleRate, inf_s.TotalSamples, inf_s.BitsPerSample};
        otherwise
            error('unknown mode');
    end
    clear cleaner;
end

function [a, b] = h_audioinfo_too_many_out()
    tmp = [tempname(), '.wav'];
    cleaner = onCleanup(@() h_rm_if_exists(tmp));
    audiowrite(tmp, [0.1; -0.1; 0.2; -0.2], 8000);
    [a, b] = audioinfo(tmp);
    clear cleaner;
end

function val = h_midiread_probe(mode)
    ws = warning('off', 'all');
    cleaner = onCleanup(@() warning(ws));
    switch mode
        case 'default'
            mc = midicontrols();
            val = midiread(mc);
        case 'scalar_init'
            mc = midicontrols(1, 0.5);
            val = midiread(mc);
        case 'vec_init'
            mc = midicontrols([1, 7, 10], [0.25, 0.5, 0.75]);
            val = midiread(mc);
        case 'normalized'
            mc = midicontrols([2, 8], [0.2, 0.8], 'OutputMode', 'normalized');
            val = midiread(mc);
        case 'rawmidi'
            mc = midicontrols([1, 7], [32, 96], 'OutputMode', 'rawmidi');
            val = midiread(mc);
        otherwise
            error('unknown mode');
    end
    clear mc cleaner;
end

function [a, b] = h_midiread_2out()
    ws = warning('off', 'all');
    cleaner = onCleanup(@() warning(ws));
    mc = midicontrols(1, 0.5);
    [a, b] = midiread(mc);
    clear mc cleaner;
end

function h_rm_if_exists(p)
    if isfile(p)
        delete(p);
    end
end
