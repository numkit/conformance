% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance suite:
% Comm 01 — Digital & Analog Modulation/Demodulation, OFDM, Constellation Normalization & Pulse Shaping (33 functions).
% Every positive nk_probe uses nout >= 1 (PlotConstellation always omitted/false).

F = nk_api_fixtures();

% Deterministic symbol & bit fixtures
sym_m2  = [0; 1; 1; 0; 1; 0; 0; 1];
sym_m4  = [0; 1; 3; 2; 1; 0; 2; 3];
sym_m4_2d = [0, 3, 1; 2, 1, 0; 3, 2, 2; 1, 0, 3];
sym_m8  = (0:7)';
sym_m16 = mod((0:19)' * 5 + 3, 16);
sym_m16_2d = reshape(0:15, 4, 4);
sym_m32 = (0:31)';
sym_m64 = mod((0:31)' * 11 + 7, 64);

% Bit matrices whose row counts divide log2(M) = 2, 3, 4, 5, 6
bits_12x1 = [1; 0; 1; 1; 0; 0; 0; 1; 1; 1; 0; 1];
bits_12x2 = [bits_12x1, 1 - bits_12x1];
bits_16x2 = [bits_12x2; 1, 0; 0, 1; 1, 1; 0, 0];
bits_20x1 = [bits_12x1; 0; 1; 1; 0; 1; 0; 0; 1];

% Deterministic baseband complex perturbation for soft/LLR/demod probes
dv_small = 0.08 * exp(1i * (1:8)' * 0.7);
dv_16    = 0.06 * exp(1i * (1:20)' * 0.5);

% Arbitrary 8-ary complex constellation for genqammod/genqamdemod & modnorm
const_8 = [1+1i, 1-1i, -1+1i, -1-1i, 2.2+0i, -2.2+0i, 0+2.2i, 0-2.2i];

% OFDM resource grid fixtures (nfft = 16, cplen = 4, 3 symbols)
X_ofdm_16 = exp(1i * pi / 4 * (1 + 2 * mod(bsxfun(@plus, (0:15)', [0, 3, 5]), 4)));
null_ofdm = [1; 9; 16];
pil_idx   = [4; 13];
X_ofdm_13 = X_ofdm_16(1:13, :);
X_ofdm_11 = X_ofdm_16(1:11, :);
P_ofdm_2  = [1+0i, -1+0i, 1+0i; 0+1i, 0-1i, 0+1i];
X_ofdm_mimo = cat(3, X_ofdm_16, conj(X_ofdm_16));

% Analog modulation message waveform (Fs = 1000 Hz, Fc = 120 Hz => Fs > 2*Fc)
fs_an = 1000;
fc_an = 120;
t_an  = (0:199)' / fs_an;
x_an  = 0.55 * sin(2 * pi * 12 * t_an) + 0.25 * cos(2 * pi * 25 * t_an);
x_an2 = [x_an, 0.45 * cos(2 * pi * 15 * t_an)];
lp_num = [0.25, 0.50, 0.25];
lp_den = [1.0, 0.0, 0.0];

%% ========================================================================
%% 1. pskmod & 2. pskdemod
%% ========================================================================
nk_probe('pskmod', 'A', 'bpsk_m2',          1, @() pskmod(sym_m2, 2), 1e-11);
nk_probe('pskmod', 'A', 'qpsk_m4_default',  1, @() pskmod(sym_m4, 4), 1e-11);
nk_probe('pskmod', 'A', 'psk8_iniphase',    1, @() pskmod(sym_m8, 8, pi / 8), 1e-11);
nk_probe('pskmod', 'A', 'mat_2d_qpsk',      1, @() pskmod(sym_m4_2d, 4, pi / 4), 1e-11);
nk_probe('pskmod', 'B', 'symorder_gray',    1, @() pskmod(sym_m8, 8, 0, 'gray'), 1e-11);
nk_probe('pskmod', 'B', 'symorder_bin_str', 1, @() pskmod(sym_m8, 8, pi / 8, "bin"), 1e-11);
nk_probe('pskmod', 'B', 'input_bit_qpsk',   1, @() pskmod(bits_12x2, 4, pi / 4, 'gray', 'InputType', 'bit'), 1e-11);
nk_probe('pskmod', 'B', 'input_bit_8psk',   1, @() pskmod(bits_12x1, 8, 0, 'bin', 'InputType', 'bit'), 1e-11);
nk_probe('pskmod', 'B', 'out_dt_single',    1, @() pskmod(sym_m4, 4, pi / 4, 'gray', 'OutputDataType', 'single'), 1e-6);
nk_probe('pskmod', 'D', 'uint8_row_in',     1, @() pskmod(uint8(sym_m4'), 4), 1e-11);
nk_probe('pskmod', 'D', 'single_in',        1, @() pskmod(single(sym_m4), 4, pi / 4), 1e-6);
nk_probe_err('pskmod', 'E', 'no_args',      1, @() pskmod());
nk_probe_err('pskmod', 'E', 'sym_oob',      1, @() pskmod([0, 4], 4));
nk_probe_err('pskmod', 'E', 'bad_bit_rows', 1, @() pskmod([1; 0; 1], 4, 0, 'gray', 'InputType', 'bit'));
nk_probe_err('pskmod', 'E', 'too_many_out', 2, @() pskmod(sym_m4, 4));

nk_probe('pskdemod', 'A', 'qpsk_roundtrip',   1, @() pskdemod(pskmod(sym_m4, 4) + dv_small, 4), 1e-11);
nk_probe('pskdemod', 'A', 'psk8_iniphase',    1, @() pskdemod(pskmod(sym_m8, 8, pi / 8) + 0.02 * dv_small, 8, pi / 8), 1e-11);
nk_probe('pskdemod', 'A', 'mat_2d_qpsk',      1, @() pskdemod(pskmod(sym_m4_2d, 4, pi / 4), 4, pi / 4), 1e-11);
nk_probe('pskdemod', 'B', 'symorder_bin_str', 1, @() pskdemod(pskmod(sym_m8, 8, 0, 'bin'), 8, 0, "bin"), 1e-11);
nk_probe('pskdemod', 'B', 'out_bit_roundtrip', 1, @() pskdemod(pskmod(bits_12x2, 4, pi / 4, 'gray', 'InputType', 'bit'), 4, pi / 4, 'gray', 'OutputType', 'bit'), 1e-11);
nk_probe('pskdemod', 'B', 'out_llr_nvar',     1, @() pskdemod(pskmod(sym_m4, 4, pi / 4) + dv_small, 4, pi / 4, 'gray', 'OutputType', 'llr', 'NoiseVariance', 0.25), 1e-8);
nk_probe('pskdemod', 'B', 'out_approxllr',    1, @() pskdemod(pskmod(sym_m4, 4, pi / 4) + dv_small, 4, pi / 4, 'gray', 'OutputType', 'approxllr', 'NoiseVariance', 0.25), 1e-8);
nk_probe('pskdemod', 'B', 'out_dt_uint8',     1, @() pskdemod(pskmod(sym_m4, 4), 4, 0, 'gray', 'OutputDataType', 'uint8'), 1e-11);
nk_probe('pskdemod', 'B', 'out_bit_logical',  1, @() pskdemod(pskmod(sym_m4, 4), 4, 0, 'gray', 'OutputType', 'bit', 'OutputDataType', 'logical'), 1e-11);
nk_probe('pskdemod', 'D', 'single_cplx_in',   1, @() pskdemod(single(pskmod(sym_m4, 4) + dv_small), 4), 1e-6);
nk_probe_err('pskdemod', 'E', 'no_args',      1, @() pskdemod());
nk_probe_err('pskdemod', 'E', 'bad_symorder', 1, @() pskdemod(pskmod(sym_m4, 4), 4, 0, '__bad__'));
nk_probe_err('pskdemod', 'E', 'neg_nvar',     1, @() pskdemod(pskmod(sym_m4, 4), 4, 0, 'gray', 'OutputType', 'llr', 'NoiseVariance', -0.5));
nk_probe_err('pskdemod', 'E', 'too_many_out', 2, @() pskdemod(pskmod(sym_m4, 4), 4));

%% ========================================================================
%% 3. dpskmod & 4. dpskdemod
%% ========================================================================
nk_probe('dpskmod', 'A', 'dbpsk_m2',        1, @() dpskmod(sym_m2, 2), 1e-11);
nk_probe('dpskmod', 'A', 'dqpsk_m4',        1, @() dpskmod(sym_m4, 4), 1e-11);
nk_probe('dpskmod', 'A', 'phaserot_pi4',    1, @() dpskmod(sym_m4, 4, pi / 4), 1e-11);
nk_probe('dpskmod', 'A', 'mat_2d_mchan',    1, @() dpskmod(sym_m4_2d, 4, pi / 4), 1e-11);
nk_probe('dpskmod', 'B', 'order_gray',      1, @() dpskmod(sym_m8, 8, 0, 'gray'), 1e-11);
nk_probe('dpskmod', 'B', 'order_bin_str',   1, @() dpskmod(sym_m8, 8, pi / 8, "bin"), 1e-11);
nk_probe('dpskmod', 'D', 'row_vec_in',      1, @() dpskmod(sym_m4', 4), 1e-11);
nk_probe('dpskmod', 'D', 'single_in',       1, @() dpskmod(single(sym_m4), 4, pi / 4), 1e-6);
nk_probe_err('dpskmod', 'E', 'no_args',     1, @() dpskmod());
nk_probe_err('dpskmod', 'E', 'sym_oob',     1, @() dpskmod([0; 1; 4], 4));
nk_probe_err('dpskmod', 'E', 'neg_sym_oob', 1, @() dpskmod([-1; 0; 1], 4));
nk_probe_err('dpskmod', 'E', 'too_many_out', 2, @() dpskmod(sym_m4, 4));

nk_probe('dpskdemod', 'A', 'dbpsk_rt',      1, @() dpskdemod(dpskmod(sym_m2, 2), 2), 1e-11);
nk_probe('dpskdemod', 'A', 'dqpsk_rt',      1, @() dpskdemod(dpskmod(sym_m4, 4), 4), 1e-11);
nk_probe('dpskdemod', 'A', 'phaserot_pi4',  1, @() dpskdemod(dpskmod(sym_m4, 4, pi / 4), 4, pi / 4), 1e-11);
nk_probe('dpskdemod', 'A', 'mat_2d_mchan',  1, @() dpskdemod(dpskmod(sym_m4_2d, 4, pi / 4), 4, pi / 4), 1e-11);
nk_probe('dpskdemod', 'B', 'order_gray_rt', 1, @() dpskdemod(dpskmod(sym_m8, 8, 0, 'gray'), 8, 0, 'gray'), 1e-11);
nk_probe('dpskdemod', 'B', 'order_bin_str', 1, @() dpskdemod(dpskmod(sym_m8, 8, pi / 8, 'bin'), 8, pi / 8, "bin"), 1e-11);
nk_probe('dpskdemod', 'D', 'single_in',     1, @() dpskdemod(single(dpskmod(sym_m4, 4)), 4), 1e-6);
nk_probe_err('dpskdemod', 'E', 'no_args',   1, @() dpskdemod());
nk_probe_err('dpskdemod', 'E', 'bad_order', 1, @() dpskdemod(dpskmod(sym_m4, 4), 4, 0, '__bad__'));
nk_probe_err('dpskdemod', 'E', 'too_many_out', 2, @() dpskdemod(dpskmod(sym_m4, 4), 4));

%% ========================================================================
%% 5. qammod & 6. qamdemod
%% ========================================================================
nk_probe('qammod', 'A', 'qam4_default',     1, @() qammod(sym_m4, 4), 1e-11);
nk_probe('qammod', 'A', 'qam16_default',    1, @() qammod(sym_m16, 16), 1e-11);
nk_probe('qammod', 'A', 'qam32_cross',      1, @() qammod(sym_m32, 32), 1e-11);
nk_probe('qammod', 'A', 'qam64_col',        1, @() qammod(sym_m64, 64), 1e-11);
nk_probe('qammod', 'A', 'custom_map4',      1, @() qammod(sym_m4, 4, [0, 2, 3, 1]), 1e-11);
nk_probe('qammod', 'B', 'order_bin',        1, @() qammod(sym_m16, 16, 'bin'), 1e-11);
nk_probe('qammod', 'B', 'unit_avg_pow',     1, @() qammod(sym_m16, 16, 'gray', 'UnitAveragePower', true), 1e-11);
nk_probe('qammod', 'B', 'bit_in_uap_str',   1, @() qammod(bits_16x2, 16, "gray", "InputType", "bit", "UnitAveragePower", true), 1e-11);
nk_probe('qammod', 'B', 'out_dt_single',    1, @() qammod(sym_m16, 16, 'UnitAveragePower', true, 'OutputDataType', 'single'), 1e-6);
nk_probe('qammod', 'D', 'mat_2d_16qam',     1, @() qammod(sym_m16_2d, 16), 1e-11);
nk_probe('qammod', 'D', 'uint8_in',         1, @() qammod(uint8(sym_m16), 16, 'UnitAveragePower', true), 1e-11);
nk_probe_err('qammod', 'E', 'no_args',      1, @() qammod());
nk_probe_err('qammod', 'E', 'sym_oob',      1, @() qammod([0, 16], 16));
nk_probe_err('qammod', 'E', 'bad_bit_rows', 1, @() qammod([1; 0; 1], 16, 'InputType', 'bit'));
nk_probe_err('qammod', 'E', 'too_many_out', 2, @() qammod(sym_m16, 16));

nk_probe('qamdemod', 'A', 'qam16_rt',       1, @() qamdemod(qammod(sym_m16, 16) + dv_16, 16), 1e-11);
nk_probe('qamdemod', 'A', 'qam32_cross_rt', 1, @() qamdemod(qammod(sym_m32, 32), 32), 1e-11);
nk_probe('qamdemod', 'A', 'qam64_rt',       1, @() qamdemod(qammod(sym_m64, 64), 64), 1e-11);
nk_probe('qamdemod', 'A', 'custom_map4_rt', 1, @() qamdemod(qammod(sym_m4, 4, [0, 2, 3, 1]), 4, [0, 2, 3, 1]), 1e-11);
nk_probe('qamdemod', 'B', 'order_bin_rt',   1, @() qamdemod(qammod(sym_m16, 16, 'bin'), 16, 'bin'), 1e-11);
nk_probe('qamdemod', 'B', 'uap_true_rt',    1, @() qamdemod(qammod(sym_m16, 16, 'UnitAveragePower', true) + 0.02 * dv_16, 16, 'UnitAveragePower', true), 1e-11);
nk_probe('qamdemod', 'B', 'bit_out_uap',    1, @() qamdemod(qammod(bits_16x2, 16, 'InputType', 'bit', 'UnitAveragePower', true), 16, "OutputType", "bit", "UnitAveragePower", true), 1e-11);
nk_probe('qamdemod', 'B', 'llr_out_uap',    1, @() qamdemod(qammod(sym_m16, 16, 'UnitAveragePower', true) + dv_16, 16, 'OutputType', 'llr', 'UnitAveragePower', true, 'NoiseVariance', 0.1), 1e-7);
nk_probe('qamdemod', 'B', 'approxllr_out',  1, @() qamdemod(qammod(sym_m16, 16, 'UnitAveragePower', true) + dv_16, 16, 'OutputType', 'approxllr', 'UnitAveragePower', true, 'NoiseVariance', 0.1), 1e-7);
nk_probe('qamdemod', 'B', 'out_dt_uint8',   1, @() qamdemod(qammod(sym_m16, 16), 16, 'OutputDataType', 'uint8'), 1e-11);
nk_probe('qamdemod', 'D', 'mat_2d_single',  1, @() qamdemod(single(qammod(sym_m16_2d, 16)), 16), 1e-6);
nk_probe_err('qamdemod', 'E', 'no_args',    1, @() qamdemod());
nk_probe_err('qamdemod', 'E', 'm_not_pow2', 1, @() qamdemod(qammod(sym_m4, 4), 12));
nk_probe_err('qamdemod', 'E', 'neg_nvar',   1, @() qamdemod(qammod(sym_m16, 16), 16, 'OutputType', 'llr', 'NoiseVariance', -1));
nk_probe_err('qamdemod', 'E', 'too_many_out', 2, @() qamdemod(qammod(sym_m16, 16), 16));

%% ========================================================================
%% 7. pammod & 8. pamdemod
%% ========================================================================
nk_probe('pammod', 'A', 'pam4_default',     1, @() pammod(sym_m4, 4), 1e-11);
nk_probe('pammod', 'A', 'pam8_iniphase',    1, @() pammod(sym_m8, 8, pi / 6), 1e-11);
nk_probe('pammod', 'A', 'mat_2d_pam4',      1, @() pammod(sym_m4_2d, 4), 1e-11);
nk_probe('pammod', 'B', 'order_gray',       1, @() pammod(sym_m8, 8, 0, 'gray'), 1e-11);
nk_probe('pammod', 'B', 'order_bin_str',    1, @() pammod(sym_m8, 8, pi / 4, "bin"), 1e-11);
nk_probe('pammod', 'D', 'single_row_in',    1, @() pammod(single(sym_m4'), 4), 1e-6);
nk_probe_err('pammod', 'E', 'no_args',      1, @() pammod());
nk_probe_err('pammod', 'E', 'sym_oob',      1, @() pammod([0, 4], 4));
nk_probe_err('pammod', 'E', 'bad_order',    1, @() pammod(sym_m4, 4, 0, '__bad__'));
nk_probe_err('pammod', 'E', 'too_many_out', 2, @() pammod(sym_m4, 4));

nk_probe('pamdemod', 'A', 'pam4_rt',        1, @() pamdemod(pammod(sym_m4, 4) + 0.1 * real(dv_small), 4), 1e-11);
nk_probe('pamdemod', 'A', 'pam8_iniphase',  1, @() pamdemod(pammod(sym_m8, 8, pi / 6), 8, pi / 6), 1e-11);
nk_probe('pamdemod', 'A', 'mat_2d_rt',      1, @() pamdemod(pammod(sym_m4_2d, 4), 4), 1e-11);
nk_probe('pamdemod', 'B', 'order_gray_rt',  1, @() pamdemod(pammod(sym_m8, 8, 0, 'gray'), 8, 0, 'gray'), 1e-11);
nk_probe('pamdemod', 'B', 'order_bin_str',  1, @() pamdemod(pammod(sym_m8, 8, pi / 4, 'bin'), 8, pi / 4, "bin"), 1e-11);
nk_probe('pamdemod', 'D', 'single_in',      1, @() pamdemod(single(pammod(sym_m4, 4)), 4), 1e-6);
nk_probe_err('pamdemod', 'E', 'no_args',    1, @() pamdemod());
nk_probe_err('pamdemod', 'E', 'bad_order',  1, @() pamdemod(pammod(sym_m4, 4), 4, 0, '__bad__'));
nk_probe_err('pamdemod', 'E', 'too_many_out', 2, @() pamdemod(pammod(sym_m4, 4), 4));

%% ========================================================================
%% 9. fskmod & 10. fskdemod
%% ========================================================================
nk_probe('fskmod', 'A', 'arg4_norm_fs',     1, @() fskmod(sym_m4, 4, 0.1, 8), 1e-10);
nk_probe('fskmod', 'A', 'arg5_explicit_fs', 1, @() fskmod(sym_m4, 4, 50, 16, 1000), 1e-10);
nk_probe('fskmod', 'A', 'mat_2d_mchan',     1, @() fskmod(sym_m4_2d, 4, 50, 16, 1000), 1e-10);
nk_probe('fskmod', 'B', 'phase_cont_bin',   1, @() fskmod(sym_m4, 4, 50, 16, 1000, 'cont', 'bin'), 1e-10);
nk_probe('fskmod', 'B', 'discont_gray_str', 1, @() fskmod(sym_m4, 4, 50, 16, 1000, "discont", "gray"), 1e-10);
nk_probe('fskmod', 'D', 'single_in',        1, @() fskmod(single(sym_m4), 4, 50, 16, 1000), 1e-5);
nk_probe_err('fskmod', 'E', 'too_few_in',   1, @() fskmod(sym_m4, 4, 50));
nk_probe_err('fskmod', 'E', 'max_freq_gt_nyq', 1, @() fskmod(sym_m4, 4, 400, 16, 1000));
nk_probe_err('fskmod', 'E', 'sym_oob',      1, @() fskmod([0; 4], 4, 50, 16, 1000));
nk_probe_err('fskmod', 'E', 'too_many_out', 2, @() fskmod(sym_m4, 4, 50, 16, 1000));

nk_probe('fskdemod', 'A', 'arg4_norm_rt',   1, @() fskdemod(fskmod(sym_m4, 4, 0.125, 16), 4, 0.125, 16), 1e-11);
nk_probe('fskdemod', 'A', 'arg5_fs_rt',     1, @() fskdemod(fskmod(sym_m4, 4, 50, 16, 1000), 4, 50, 16, 1000), 1e-11);
nk_probe('fskdemod', 'A', 'mat_2d_rt',      1, @() fskdemod(fskmod(sym_m4_2d, 4, 50, 16, 1000), 4, 50, 16, 1000), 1e-11);
nk_probe('fskdemod', 'B', 'gray_discont_rt', 1, @() fskdemod(fskmod(sym_m4, 4, 50, 16, 1000, 'discont', 'gray'), 4, 50, 16, 1000, "gray"), 1e-11);
nk_probe('fskdemod', 'D', 'single_in',      1, @() fskdemod(single(fskmod(sym_m4, 4, 50, 16, 1000)), 4, 50, 16, 1000), 1e-6);
nk_probe_err('fskdemod', 'E', 'too_few_in', 1, @() fskdemod(sym_m4, 4, 50));
nk_probe_err('fskdemod', 'E', 'max_freq_err', 1, @() fskdemod(fskmod(sym_m4, 4, 50, 16, 1000), 4, 400, 16, 1000));
nk_probe_err('fskdemod', 'E', 'too_many_out', 2, @() fskdemod(fskmod(sym_m4, 4, 50, 16, 1000), 4, 50, 16, 1000));

%% ========================================================================
%% 11. mskmod & 12. mskdemod
%% ========================================================================
nk_probe('mskmod', 'A', 'default_diff',     1, @() mskmod(bits_12x1, 4), 1e-10);
nk_probe('mskmod', 'A', 'mat_2chan',        1, @() mskmod(bits_12x2, 4), 1e-10);
nk_probe('mskmod', 'B', 'nondiff_phase_pi2', 1, @() mskmod(bits_12x1, 4, 'nondiff', pi / 2), 1e-10);
nk_probe('mskmod', 'B', 'diff_2chan_phase', 1, @() mskmod(bits_12x2, 4, "diff", [0, pi / 2]), 1e-10);
nk_probe('mskmod', 'C', 'two_out_phaseout', 2, @() mskmod(bits_12x1, 4, 'diff', 0), 1e-10);
nk_probe('mskmod', 'D', 'single_in',        1, @() mskmod(single(bits_12x1), 4), 1e-5);
nk_probe_err('mskmod', 'E', 'no_args',      1, @() mskmod());
nk_probe_err('mskmod', 'E', 'bad_dataenc',  1, @() mskmod(bits_12x1, 4, '__bad__'));
nk_probe_err('mskmod', 'E', 'bad_iniphase', 1, @() mskmod(bits_12x1, 4, 'diff', pi / 3));
nk_probe_err('mskmod', 'E', 'too_many_out', 3, @() mskmod(bits_12x1, 4));

nk_probe('mskdemod', 'A', 'default_diff_rt', 1, @() mskdemod(mskmod(bits_12x1, 4), 4), 1e-11);
nk_probe('mskdemod', 'A', 'mat_2chan_rt',    1, @() mskdemod(mskmod(bits_12x2, 4), 4), 1e-11);
nk_probe('mskdemod', 'B', 'nondiff_rt',      1, @() mskdemod(mskmod(bits_12x1, 4, 'nondiff', pi / 2), 4, "nondiff", pi / 2), 1e-11);
nk_probe('mskdemod', 'C', 'two_out_phase',   2, @() mskdemod(mskmod(bits_12x1, 4), 4), 1e-10);
nk_probe('mskdemod', 'C', 'three_out_state', 3, @() h_msk_stream_2chunks(bits_12x1, 4), 1e-10);
nk_probe('mskdemod', 'D', 'single_cplx_in',  1, @() mskdemod(single(mskmod(bits_12x1, 4)), 4), 1e-6);
nk_probe_err('mskdemod', 'E', 'no_args',     1, @() mskdemod());
nk_probe_err('mskdemod', 'E', 'real_in_err', 1, @() mskdemod(ones(16, 1), 4));
nk_probe_err('mskdemod', 'E', 'bad_dataenc', 1, @() mskdemod(mskmod(bits_12x1, 4), 4, '__bad__'));
nk_probe_err('mskdemod', 'E', 'too_many_out', 4, @() mskdemod(mskmod(bits_12x1, 4), 4));

%% ========================================================================
%% 13. apskmod & 14. apskdemod
%% ========================================================================
nk_probe('apskmod', 'A', 'apsk16_4_12',     1, @() apskmod(sym_m16, [4, 12], [1.0, 2.5]), 1e-11);
nk_probe('apskmod', 'A', 'apsk16_phaseoff', 1, @() apskmod(sym_m16, [4, 12], [1.0, 2.5], [pi / 4, pi / 12]), 1e-11);
nk_probe('apskmod', 'A', 'apsk32_3rings',   1, @() apskmod(sym_m32, [4, 12, 16], [1.0, 2.5, 4.2]), 1e-11);
nk_probe('apskmod', 'B', 'contourwise_gray', 1, @() apskmod(sym_m16, [4, 12], [1.0, 2.5], 'SymbolMapping', 'contourwise-gray'), 1e-11);
nk_probe('apskmod', 'B', 'equal_ring_gray', 1, @() apskmod(sym_m16, [8, 8], [1.0, 2.2], 'SymbolMapping', 'gray'), 1e-11);
nk_probe('apskmod', 'B', 'bit_in_str',      1, @() apskmod(bits_16x2, [4, 12], [1.0, 2.5], "InputType", "bit"), 1e-11);
nk_probe('apskmod', 'B', 'custom_map_sng',  1, @() apskmod(sym_m16, [4, 12], [1.0, 2.5], 'SymbolMapping', (15:-1:0), 'OutputDataType', 'single'), 1e-6);
nk_probe('apskmod', 'D', 'mat_2d_apsk16',   1, @() apskmod(sym_m16_2d, [4, 12], [1.0, 2.5]), 1e-11);
nk_probe_err('apskmod', 'E', 'too_few_in',  1, @() apskmod(sym_m16, [4, 12]));
nk_probe_err('apskmod', 'E', 'one_ring_err', 1, @() apskmod(sym_m4, 4, 1.0));
nk_probe_err('apskmod', 'E', 'gray_uneq_err', 1, @() apskmod(sym_m16, [4, 12], [1.0, 2.5], 'SymbolMapping', 'gray'));
nk_probe_err('apskmod', 'E', 'too_many_out', 2, @() apskmod(sym_m16, [4, 12], [1.0, 2.5]));

nk_probe('apskdemod', 'A', 'apsk16_rt',     1, @() apskdemod(apskmod(sym_m16, [4, 12], [1.0, 2.5]) + dv_16, [4, 12], [1.0, 2.5]), 1e-11);
nk_probe('apskdemod', 'A', 'phaseoff_rt',   1, @() apskdemod(apskmod(sym_m16, [4, 12], [1.0, 2.5], [pi / 4, pi / 12]), [4, 12], [1.0, 2.5], [pi / 4, pi / 12]), 1e-11);
nk_probe('apskdemod', 'B', 'equal_ring_gray', 1, @() apskdemod(apskmod(sym_m16, [8, 8], [1.0, 2.2], 'SymbolMapping', 'gray'), [8, 8], [1.0, 2.2], 'SymbolMapping', 'gray'), 1e-11);
nk_probe('apskdemod', 'B', 'bit_out_rt',    1, @() apskdemod(apskmod(bits_16x2, [4, 12], [1.0, 2.5], 'InputType', 'bit'), [4, 12], [1.0, 2.5], "OutputType", "bit"), 1e-11);
nk_probe('apskdemod', 'B', 'llr_out',       1, @() apskdemod(apskmod(sym_m16, [4, 12], [1.0, 2.5]) + dv_16, [4, 12], [1.0, 2.5], 'OutputType', 'llr', 'NoiseVariance', 0.15), 1e-7);
nk_probe('apskdemod', 'B', 'approxllr_out', 1, @() apskdemod(apskmod(sym_m16, [4, 12], [1.0, 2.5]) + dv_16, [4, 12], [1.0, 2.5], 'OutputType', 'approxllr', 'NoiseVariance', 0.15), 1e-7);
nk_probe('apskdemod', 'B', 'out_dt_uint8',  1, @() apskdemod(apskmod(sym_m16, [4, 12], [1.0, 2.5]), [4, 12], [1.0, 2.5], 'OutputDataType', 'uint8'), 1e-11);
nk_probe('apskdemod', 'D', 'single_2d_in',  1, @() apskdemod(single(apskmod(sym_m16_2d, [4, 12], [1.0, 2.5])), [4, 12], [1.0, 2.5]), 1e-6);
nk_probe_err('apskdemod', 'E', 'too_few_in', 1, @() apskdemod(sym_m16, [4, 12]));
nk_probe_err('apskdemod', 'E', 'radii_mismatch', 1, @() apskdemod(apskmod(sym_m16, [4, 12], [1.0, 2.5]), [4, 12], [1.0, 2.5, 4.0]));
nk_probe_err('apskdemod', 'E', 'too_many_out', 2, @() apskdemod(apskmod(sym_m16, [4, 12], [1.0, 2.5]), [4, 12], [1.0, 2.5]));

%% ========================================================================
%% 15. genqammod & 16. genqamdemod
%% ========================================================================
nk_probe('genqammod', 'A', 'arb_8ary_col',  1, @() genqammod(sym_m8, const_8), 1e-11);
nk_probe('genqammod', 'A', 'arb_8ary_2d',   1, @() genqammod([0, 3, 7; 1, 5, 2], const_8), 1e-11);
nk_probe('genqammod', 'B', 'input_bit_str', 1, @() genqammod(bits_12x2, const_8, "InputType", "bit"), 1e-11);
nk_probe('genqammod', 'B', 'input_int_char', 1, @() genqammod(sym_m8, const_8, 'InputType', 'integer'), 1e-11);
nk_probe('genqammod', 'D', 'single_const',  1, @() genqammod(sym_m8, single(const_8)), 1e-6);
nk_probe_err('genqammod', 'E', 'no_args',   1, @() genqammod());
nk_probe_err('genqammod', 'E', 'sym_oob',   1, @() genqammod([0, 8], const_8));
nk_probe_err('genqammod', 'E', 'bad_intype', 1, @() genqammod(sym_m8, const_8, 'InputType', '__bad__'));
nk_probe_err('genqammod', 'E', 'too_many_out', 2, @() genqammod(sym_m8, const_8));

nk_probe('genqamdemod', 'A', 'arb_8ary_rt',  1, @() genqamdemod(genqammod(sym_m8, const_8) + dv_small, const_8), 1e-11);
nk_probe('genqamdemod', 'B', 'bit_out_rt',   1, @() genqamdemod(genqammod(bits_12x2, const_8, 'InputType', 'bit'), const_8, "OutputType", "bit"), 1e-11);
nk_probe('genqamdemod', 'B', 'approxllr_out', 1, @() genqamdemod(genqammod(sym_m8, const_8) + dv_small, const_8, 'OutputType', 'approxllr', 'NoiseVariance', 0.2), 1e-7);
nk_probe('genqamdemod', 'B', 'out_dt_uint8', 1, @() genqamdemod(genqammod(sym_m8, const_8), const_8, 'OutputDataType', 'uint8'), 1e-11);
nk_probe('genqamdemod', 'D', 'single_in',    1, @() genqamdemod(single(genqammod(sym_m8, const_8)), single(const_8)), 1e-6);
nk_probe_err('genqamdemod', 'E', 'no_args',  1, @() genqamdemod());
nk_probe_err('genqamdemod', 'E', 'bad_outtype', 1, @() genqamdemod(genqammod(sym_m8, const_8), const_8, 'OutputType', '__bad__'));
nk_probe_err('genqamdemod', 'E', 'too_many_out', 2, @() genqamdemod(genqammod(sym_m8, const_8), const_8));

%% ========================================================================
%% 17. mil188qammod & 18. mil188qamdemod
%% ========================================================================
nk_probe('mil188qammod', 'A', 'm16_default',  1, @() mil188qammod(sym_m16, 16), 1e-10);
nk_probe('mil188qammod', 'A', 'm32_default',  1, @() mil188qammod(sym_m32, 32), 1e-10);
nk_probe('mil188qammod', 'A', 'm64_default',  1, @() mil188qammod(sym_m64, 64), 1e-10);
nk_probe('mil188qammod', 'B', 'uap_true_m16', 1, @() mil188qammod(sym_m16, 16, 'UnitAveragePower', true), 1e-10);
nk_probe('mil188qammod', 'B', 'bit_in_m16',   1, @() mil188qammod(bits_16x2, 16, "InputType", "bit", "UnitAveragePower", true), 1e-10);
nk_probe('mil188qammod', 'B', 'bit_in_m32',   1, @() mil188qammod(bits_20x1, 32, 'InputType', 'bit'), 1e-10);
nk_probe('mil188qammod', 'B', 'out_dt_single', 1, @() mil188qammod(sym_m16, 16, 'OutputDataType', 'single'), 1e-6);
nk_probe('mil188qammod', 'D', 'mat_2d_uint8', 1, @() mil188qammod(uint8(sym_m16_2d), 16), 1e-10);
nk_probe_err('mil188qammod', 'E', 'no_args',  1, @() mil188qammod());
nk_probe_err('mil188qammod', 'E', 'unsupp_m8', 1, @() mil188qammod(sym_m8, 8));
nk_probe_err('mil188qammod', 'E', 'sym_oob',  1, @() mil188qammod([0; 16], 16));
nk_probe_err('mil188qammod', 'E', 'too_many_out', 2, @() mil188qammod(sym_m16, 16));

nk_probe('mil188qamdemod', 'A', 'm16_rt',      1, @() mil188qamdemod(mil188qammod(sym_m16, 16) + 0.02 * dv_16, 16), 1e-11);
nk_probe('mil188qamdemod', 'A', 'm32_rt',      1, @() mil188qamdemod(mil188qammod(sym_m32, 32), 32), 1e-11);
nk_probe('mil188qamdemod', 'A', 'm64_rt',      1, @() mil188qamdemod(mil188qammod(sym_m64, 64), 64), 1e-11);
nk_probe('mil188qamdemod', 'B', 'uap_true_rt', 1, @() mil188qamdemod(mil188qammod(sym_m16, 16, 'UnitAveragePower', true), 16, 'UnitAveragePower', true), 1e-11);
nk_probe('mil188qamdemod', 'B', 'bit_out_rt',  1, @() mil188qamdemod(mil188qammod(bits_16x2, 16, 'InputType', 'bit'), 16, "OutputType", "bit"), 1e-11);
nk_probe('mil188qamdemod', 'B', 'llr_out',     1, @() mil188qamdemod(mil188qammod(sym_m16, 16, 'UnitAveragePower', true) + dv_16, 16, 'UnitAveragePower', true, 'OutputType', 'llr', 'NoiseVariance', 0.15), 1e-7);
nk_probe('mil188qamdemod', 'B', 'approxllr',   1, @() mil188qamdemod(mil188qammod(sym_m16, 16, 'UnitAveragePower', true) + dv_16, 16, 'UnitAveragePower', true, 'OutputType', 'approxllr', 'NoiseVariance', 0.15), 1e-7);
nk_probe('mil188qamdemod', 'B', 'out_dt_uint8', 1, @() mil188qamdemod(mil188qammod(sym_m16, 16), 16, 'OutputDataType', 'uint8'), 1e-11);
nk_probe('mil188qamdemod', 'D', 'single_2d',   1, @() mil188qamdemod(single(mil188qammod(sym_m16_2d, 16)), 16), 1e-6);
nk_probe_err('mil188qamdemod', 'E', 'no_args', 1, @() mil188qamdemod());
nk_probe_err('mil188qamdemod', 'E', 'unsupp_m8', 1, @() mil188qamdemod(pskmod(sym_m8, 8), 8));
nk_probe_err('mil188qamdemod', 'E', 'too_many_out', 2, @() mil188qamdemod(mil188qammod(sym_m16, 16), 16));

%% ========================================================================
%% 19. ofdmmod & 20. ofdmdemod
%% ========================================================================
nk_probe('ofdmmod', 'A', 'basic_16_cp4',     1, @() ofdmmod(X_ofdm_16, 16, 4), 1e-11);
nk_probe('ofdmmod', 'A', 'vec_cplen',        1, @() ofdmmod(X_ofdm_16, 16, [4, 2, 4]), 1e-11);
nk_probe('ofdmmod', 'A', 'with_nullidx',     1, @() ofdmmod(X_ofdm_13, 16, 4, null_ofdm), 1e-11);
nk_probe('ofdmmod', 'A', 'null_and_pilots',  1, @() ofdmmod(X_ofdm_11, 16, 4, null_ofdm, pil_idx, P_ofdm_2), 1e-11);
nk_probe('ofdmmod', 'B', 'oversamp_2',       1, @() ofdmmod(X_ofdm_16, 16, 4, 'OversamplingFactor', 2), 1e-11);
nk_probe('ofdmmod', 'B', 'oversamp_str',     1, @() ofdmmod(X_ofdm_13, 16, 4, null_ofdm, "OversamplingFactor", 2), 1e-11);
nk_probe('ofdmmod', 'D', 'mimo_3d_2tx',      1, @() ofdmmod(X_ofdm_mimo, 16, 4), 1e-11);
nk_probe('ofdmmod', 'D', 'single_in',        1, @() ofdmmod(single(X_ofdm_16), 16, 4), 1e-6);
nk_probe_err('ofdmmod', 'E', 'too_few_in',   1, @() ofdmmod(X_ofdm_16, 16));
nk_probe_err('ofdmmod', 'E', 'cp_gt_nfft',   1, @() ofdmmod(X_ofdm_16, 16, 20));
nk_probe_err('ofdmmod', 'E', 'pilot_at_dc',  1, @() ofdmmod(X_ofdm_13, 16, 4, [1; 16], 9, ones(1, 3)));
nk_probe_err('ofdmmod', 'E', 'too_many_out', 2, @() ofdmmod(X_ofdm_16, 16, 4));

nk_probe('ofdmdemod', 'A', 'basic_rt',       1, @() ofdmdemod(ofdmmod(X_ofdm_16, 16, 4), 16, 4), 1e-11);
nk_probe('ofdmdemod', 'A', 'vec_cplen_rt',   1, @() ofdmdemod(ofdmmod(X_ofdm_16, 16, [4, 2, 4]), 16, [4, 2, 4]), 1e-11);
nk_probe('ofdmdemod', 'A', 'symoffset_2',    1, @() ofdmdemod(ofdmmod(X_ofdm_16, 16, 4), 16, 4, 2), 1e-11);
nk_probe('ofdmdemod', 'A', 'with_nullidx',   1, @() ofdmdemod(ofdmmod(X_ofdm_13, 16, 4, null_ofdm), 16, 4, 4, null_ofdm), 1e-11);
nk_probe('ofdmdemod', 'B', 'oversamp_2_rt',  1, @() ofdmdemod(ofdmmod(X_ofdm_16, 16, 4, 'OversamplingFactor', 2), 16, 4, "OversamplingFactor", 2), 1e-10);
nk_probe('ofdmdemod', 'C', 'two_out_pilots', 2, @() ofdmdemod(ofdmmod(X_ofdm_11, 16, 4, null_ofdm, pil_idx, P_ofdm_2), 16, 4, 4, null_ofdm, pil_idx), 1e-11);
nk_probe('ofdmdemod', 'D', 'mimo_3d_2rx',    1, @() ofdmdemod(ofdmmod(X_ofdm_mimo, 16, 4), 16, 4), 1e-11);
nk_probe('ofdmdemod', 'D', 'single_in',      1, @() ofdmdemod(single(ofdmmod(X_ofdm_16, 16, 4)), 16, 4), 1e-5);
nk_probe_err('ofdmdemod', 'E', 'too_few_in', 1, @() ofdmdemod(ones(20, 1), 16));
nk_probe_err('ofdmdemod', 'E', 'bad_len',    1, @() ofdmdemod(ones(23, 1), 16, 4));
nk_probe_err('ofdmdemod', 'E', 'bad_symoff', 1, @() ofdmdemod(ofdmmod(X_ofdm_16, 16, 4), 16, 4, 6));
nk_probe_err('ofdmdemod', 'E', 'too_many_out', 3, @() ofdmdemod(ofdmmod(X_ofdm_16, 16, 4), 16, 4));

%% ========================================================================
%% 21. ammod & 22. amdemod
%% ========================================================================
nk_probe('ammod', 'A', 'dsbsc_3arg',         1, @() ammod(x_an, fc_an, fs_an), 1e-10);
nk_probe('ammod', 'A', 'iniphase_4arg',      1, @() ammod(x_an, fc_an, fs_an, pi / 6), 1e-10);
nk_probe('ammod', 'A', 'dsbtc_carramp_5arg', 1, @() ammod(x_an, fc_an, fs_an, 0, 1.2), 1e-10);
nk_probe('ammod', 'D', 'mat_2chan',          1, @() ammod(x_an2, fc_an, fs_an, 0, 1.0), 1e-10);
nk_probe('ammod', 'D', 'single_row',         1, @() ammod(single(x_an'), fc_an, fs_an), 1e-5);
nk_probe_err('ammod', 'E', 'too_few_in',     1, @() ammod(x_an, fc_an));
nk_probe_err('ammod', 'E', 'fs_lt_2fc',      1, @() ammod(x_an, 600, 1000));
nk_probe_err('ammod', 'E', 'cplx_in',        1, @() ammod(x_an + 1i * x_an, fc_an, fs_an));
nk_probe_err('ammod', 'E', 'too_many_out',   2, @() ammod(x_an, fc_an, fs_an));

nk_probe('amdemod', 'A', 'dsbsc_3arg',       1, @() amdemod(ammod(x_an, fc_an, fs_an), fc_an, fs_an), 1e-8);
nk_probe('amdemod', 'A', 'iniphase_carramp', 1, @() amdemod(ammod(x_an, fc_an, fs_an, pi / 6, 1.0), fc_an, fs_an, pi / 6, 1.0), 1e-8);
nk_probe('amdemod', 'A', 'custom_lpf_7arg',  1, @() amdemod(ammod(x_an, fc_an, fs_an, 0, 0.5), fc_an, fs_an, 0, 0.5, lp_num, lp_den), 1e-10);
nk_probe('amdemod', 'D', 'mat_2chan',        1, @() amdemod(ammod(x_an2, fc_an, fs_an), fc_an, fs_an), 1e-8);
nk_probe('amdemod', 'D', 'single_in',        1, @() amdemod(single(ammod(x_an, fc_an, fs_an, 0, 0)), fc_an, fs_an, 0, 0, lp_num, lp_den), 1e-5);
nk_probe_err('amdemod', 'E', 'too_few_in',   1, @() amdemod(x_an, fc_an));
nk_probe_err('amdemod', 'E', 'fs_lt_2fc',    1, @() amdemod(x_an, 600, 1000));
nk_probe_err('amdemod', 'E', 'unpaired_num', 1, @() amdemod(x_an, fc_an, fs_an, 0, 0, lp_num));
nk_probe_err('amdemod', 'E', 'too_many_out', 2, @() amdemod(x_an, fc_an, fs_an));

%% ========================================================================
%% 23. fmmod & 24. fmdemod
%% ========================================================================
nk_probe('fmmod', 'A', 'arg4_freqdev',       1, @() fmmod(x_an, fc_an, fs_an, 40), 1e-10);
nk_probe('fmmod', 'A', 'arg5_iniphase',      1, @() fmmod(x_an, fc_an, fs_an, 40, pi / 4), 1e-10);
nk_probe('fmmod', 'D', 'mat_2chan',          1, @() fmmod(x_an2, fc_an, fs_an, 35), 1e-10);
nk_probe('fmmod', 'D', 'single_row',         1, @() fmmod(single(x_an'), fc_an, fs_an, 30), 1e-5);
nk_probe_err('fmmod', 'E', 'too_few_in',     1, @() fmmod(x_an, fc_an, fs_an));
nk_probe_err('fmmod', 'E', 'fs_lt_2fc',      1, @() fmmod(x_an, 600, 1000, 40));
nk_probe_err('fmmod', 'E', 'cplx_in',        1, @() fmmod(x_an + 1i, fc_an, fs_an, 40));
nk_probe_err('fmmod', 'E', 'too_many_out',   2, @() fmmod(x_an, fc_an, fs_an, 40));

nk_probe('fmdemod', 'A', 'arg4_rt',          1, @() fmdemod(fmmod(x_an, fc_an, fs_an, 40), fc_an, fs_an, 40), 1e-7);
nk_probe('fmdemod', 'A', 'arg5_iniphase',    1, @() fmdemod(fmmod(x_an, fc_an, fs_an, 40, pi / 4), fc_an, fs_an, 40, pi / 4), 1e-7);
nk_probe('fmdemod', 'D', 'mat_2chan',        1, @() fmdemod(fmmod(x_an2, fc_an, fs_an, 35), fc_an, fs_an, 35), 1e-7);
nk_probe('fmdemod', 'D', 'single_in',        1, @() fmdemod(single(fmmod(x_an, fc_an, fs_an, 40)), fc_an, fs_an, 40), 1e-3);
nk_probe_err('fmdemod', 'E', 'too_few_in',   1, @() fmdemod(x_an, fc_an, fs_an));
nk_probe_err('fmdemod', 'E', 'fs_lt_2fc',    1, @() fmdemod(x_an, 600, 1000, 40));
nk_probe_err('fmdemod', 'E', 'too_many_out', 2, @() fmdemod(x_an, fc_an, fs_an, 40));

%% ========================================================================
%% 25. pmmod & 26. pmdemod
%% ========================================================================
nk_probe('pmmod', 'A', 'arg4_phasedev',      1, @() pmmod(x_an, fc_an, fs_an, pi / 3), 1e-10);
nk_probe('pmmod', 'A', 'arg5_iniphase',      1, @() pmmod(x_an, fc_an, fs_an, pi / 3, pi / 6), 1e-10);
nk_probe('pmmod', 'D', 'mat_2chan',          1, @() pmmod(x_an2, fc_an, fs_an, pi / 4), 1e-10);
nk_probe('pmmod', 'D', 'single_row',         1, @() pmmod(single(x_an'), fc_an, fs_an, pi / 4), 1e-5);
nk_probe_err('pmmod', 'E', 'too_few_in',     1, @() pmmod(x_an, fc_an, fs_an));
nk_probe_err('pmmod', 'E', 'fs_lt_2fc',      1, @() pmmod(x_an, 600, 1000, pi / 3));
nk_probe_err('pmmod', 'E', 'cplx_in',        1, @() pmmod(x_an + 1i, fc_an, fs_an, pi / 3));
nk_probe_err('pmmod', 'E', 'too_many_out',   2, @() pmmod(x_an, fc_an, fs_an, pi / 3));

nk_probe('pmdemod', 'A', 'arg4_rt',          1, @() pmdemod(pmmod(x_an, fc_an, fs_an, pi / 3), fc_an, fs_an, pi / 3), 1e-7);
nk_probe('pmdemod', 'A', 'arg5_iniphase',    1, @() pmdemod(pmmod(x_an, fc_an, fs_an, pi / 3, pi / 6), fc_an, fs_an, pi / 3, pi / 6), 1e-7);
nk_probe('pmdemod', 'D', 'mat_2chan',        1, @() pmdemod(pmmod(x_an2, fc_an, fs_an, pi / 4), fc_an, fs_an, pi / 4), 1e-7);
nk_probe('pmdemod', 'D', 'single_in',        1, @() pmdemod(single(pmmod(x_an, fc_an, fs_an, pi / 3)), fc_an, fs_an, pi / 3), 1e-3);
nk_probe_err('pmdemod', 'E', 'too_few_in',   1, @() pmdemod(x_an, fc_an, fs_an));
nk_probe_err('pmdemod', 'E', 'fs_lt_2fc',    1, @() pmdemod(x_an, 600, 1000, pi / 3));
nk_probe_err('pmdemod', 'E', 'too_many_out', 2, @() pmdemod(x_an, fc_an, fs_an, pi / 3));

%% ========================================================================
%% 27. ssbmod & 28. ssbdemod
%% ========================================================================
nk_probe('ssbmod', 'A', 'lsb_default_3arg',  1, @() ssbmod(x_an, fc_an, fs_an), 1e-9);
nk_probe('ssbmod', 'A', 'lsb_iniphase_4arg', 1, @() ssbmod(x_an, fc_an, fs_an, pi / 5), 1e-9);
nk_probe('ssbmod', 'B', 'usb_upper_char',    1, @() ssbmod(x_an, fc_an, fs_an, 0, 'upper'), 1e-9);
nk_probe('ssbmod', 'B', 'usb_upper_str',     1, @() ssbmod(x_an, fc_an, fs_an, pi / 4, "upper"), 1e-9);
nk_probe('ssbmod', 'D', 'mat_2chan',         1, @() ssbmod(x_an2, fc_an, fs_an), 1e-9);
nk_probe('ssbmod', 'D', 'single_in',         1, @() ssbmod(single(x_an), fc_an, fs_an), 1e-5);
nk_probe_err('ssbmod', 'E', 'too_few_in',    1, @() ssbmod(x_an, fc_an));
nk_probe_err('ssbmod', 'E', 'fs_lt_2fc',     1, @() ssbmod(x_an, 600, 1000));
nk_probe_err('ssbmod', 'E', 'bad_side_str',  1, @() ssbmod(x_an, fc_an, fs_an, 0, 'lower'));
nk_probe_err('ssbmod', 'E', 'too_many_out',  2, @() ssbmod(x_an, fc_an, fs_an));

nk_probe('ssbdemod', 'A', 'lsb_3arg',        1, @() ssbdemod(ssbmod(x_an, fc_an, fs_an), fc_an, fs_an), 1e-8);
nk_probe('ssbdemod', 'A', 'iniphase_4arg',   1, @() ssbdemod(ssbmod(x_an, fc_an, fs_an, pi / 5), fc_an, fs_an, pi / 5), 1e-8);
nk_probe('ssbdemod', 'A', 'custom_lpf_6arg', 1, @() ssbdemod(ssbmod(x_an, fc_an, fs_an), fc_an, fs_an, 0, lp_num, lp_den), 1e-10);
nk_probe('ssbdemod', 'D', 'mat_2chan',       1, @() ssbdemod(ssbmod(x_an2, fc_an, fs_an), fc_an, fs_an), 1e-8);
nk_probe('ssbdemod', 'D', 'single_in',       1, @() ssbdemod(single(ssbmod(x_an, fc_an, fs_an)), fc_an, fs_an, 0, lp_num, lp_den), 1e-5);
nk_probe_err('ssbdemod', 'E', 'too_few_in',  1, @() ssbdemod(x_an, fc_an));
nk_probe_err('ssbdemod', 'E', 'fs_lt_2fc',   1, @() ssbdemod(x_an, 600, 1000));
nk_probe_err('ssbdemod', 'E', 'unpaired_num', 1, @() ssbdemod(x_an, fc_an, fs_an, 0, lp_num));
nk_probe_err('ssbdemod', 'E', 'too_many_out', 2, @() ssbdemod(x_an, fc_an, fs_an));

%% ========================================================================
%% 29. modnorm
%% ========================================================================
nk_probe('modnorm', 'A', 'qam16_avpow_1',    1, @() modnorm(qammod(0:15, 16), 'avpow', 1), 1e-11);
nk_probe('modnorm', 'A', 'const8_avpow_2p5', 1, @() modnorm(const_8, 'avpow', 2.5), 1e-11);
nk_probe('modnorm', 'B', 'qam16_peakpow_1',  1, @() modnorm(qammod(0:15, 16), 'peakpow', 1), 1e-11);
nk_probe('modnorm', 'B', 'peakpow_str',      1, @() modnorm(const_8.', "peakpow", 4.0), 1e-11);
nk_probe('modnorm', 'D', 'single_const',     1, @() modnorm(single(const_8), 'avpow', 1), 1e-6);
nk_probe_err('modnorm', 'E', 'too_few_in',   1, @() modnorm(const_8, 'avpow'));
nk_probe_err('modnorm', 'E', 'mat_2d_err',   1, @() modnorm(F.cplx, 'avpow', 1));
nk_probe_err('modnorm', 'E', 'bad_powtype',  1, @() modnorm(const_8, '__bad__', 1));
nk_probe_err('modnorm', 'E', 'neg_pow',      1, @() modnorm(const_8, 'avpow', -1));
nk_probe_err('modnorm', 'E', 'too_many_out', 2, @() modnorm(const_8, 'avpow', 1));

%% ========================================================================
%% 30. rcosdesign & 31. gaussdesign
%% ========================================================================
nk_probe('rcosdesign', 'A', 'sqrt_default',  1, @() rcosdesign(0.25, 6, 4), 1e-11);
nk_probe('rcosdesign', 'A', 'beta_zero',     1, @() rcosdesign(0, 6, 4), 1e-11);
nk_probe('rcosdesign', 'A', 'beta_one',      1, @() rcosdesign(1, 8, 4), 1e-11);
nk_probe('rcosdesign', 'B', 'shape_sqrt',    1, @() rcosdesign(0.35, 6, 8, 'sqrt'), 1e-11);
nk_probe('rcosdesign', 'B', 'shape_normal',  1, @() rcosdesign(0.35, 6, 8, 'normal'), 1e-11);
nk_probe('rcosdesign', 'B', 'normal_str',    1, @() rcosdesign(0.50, 4, 4, "normal"), 1e-11);
nk_probe_err('rcosdesign', 'E', 'too_few_in', 1, @() rcosdesign(0.25, 6));
nk_probe_err('rcosdesign', 'E', 'beta_gt1',  1, @() rcosdesign(1.5, 6, 4));
nk_probe_err('rcosdesign', 'E', 'bad_shape', 1, @() rcosdesign(0.25, 6, 4, '__bad__'));
nk_probe_err('rcosdesign', 'E', 'too_many_out', 2, @() rcosdesign(0.25, 6, 4));

nk_probe('gaussdesign', 'A', 'bt_only_1arg', 1, @() gaussdesign(0.3), 1e-11);
nk_probe('gaussdesign', 'A', 'bt_span_2arg', 1, @() gaussdesign(0.3, 4), 1e-11);
nk_probe('gaussdesign', 'A', 'bt_span_sps',  1, @() gaussdesign(0.3, 4, 8), 1e-11);
nk_probe('gaussdesign', 'D', 'high_bt_0p7',  1, @() gaussdesign(0.7, 3, 4), 1e-11);
nk_probe_err('gaussdesign', 'E', 'no_args',  1, @() gaussdesign());
nk_probe_err('gaussdesign', 'E', 'neg_bt',   1, @() gaussdesign(-0.3));
nk_probe_err('gaussdesign', 'E', 'too_many_out', 2, @() gaussdesign(0.3));

%% ========================================================================
%% 32. rectpulse & 33. intdump
%% ========================================================================
nk_probe('rectpulse', 'A', 'col_vec_ns4',    1, @() rectpulse(F.col, 4), 1e-11);
nk_probe('rectpulse', 'A', 'row_vec_ns3',    1, @() rectpulse(F.row, 3), 1e-11);
nk_probe('rectpulse', 'A', 'mat_2d_ns2',     1, @() rectpulse(F.mat, 2), 1e-11);
nk_probe('rectpulse', 'D', 'cplx_mat',       1, @() rectpulse(F.cplx, 3), 1e-11);
nk_probe('rectpulse', 'D', 'single_in',      1, @() rectpulse(F.sng, 2), 1e-6);
nk_probe_err('rectpulse', 'E', 'no_args',    1, @() rectpulse());
nk_probe_err('rectpulse', 'E', 'neg_nsamp',  1, @() rectpulse(F.col, -2));
nk_probe_err('rectpulse', 'E', 'too_many_out', 2, @() rectpulse(F.col, 4));

nk_probe('intdump', 'A', 'col_roundtrip',    1, @() intdump(rectpulse(F.col, 4), 4), 1e-11);
nk_probe('intdump', 'A', 'row_roundtrip',    1, @() intdump(rectpulse(F.row, 3), 3), 1e-11);
nk_probe('intdump', 'A', 'mat_2d_avg',       1, @() intdump([1, 10; 3, 20; 5, 30; 7, 40], 2), 1e-11);
nk_probe('intdump', 'D', 'cplx_roundtrip',   1, @() intdump(rectpulse(F.cplx, 3), 3), 1e-11);
nk_probe('intdump', 'D', 'single_in',        1, @() intdump(rectpulse(F.sng, 2), 2), 1e-6);
nk_probe_err('intdump', 'E', 'no_args',      1, @() intdump());
nk_probe_err('intdump', 'E', 'not_multiple', 1, @() intdump((1:7)', 4));
nk_probe_err('intdump', 'E', 'neg_nsamp',    1, @() intdump((1:8)', -2));
nk_probe_err('intdump', 'E', 'too_many_out', 2, @() intdump((1:8)', 4));

%% ========================================================================
%% Local Helpers
%% ========================================================================
function [z_cat, ph2, st1] = h_msk_stream_2chunks(bits, nsamp)
    [y1, mp1] = mskmod(bits(1:6), nsamp, 'diff', 0);
    [y2, ~]   = mskmod(bits(7:12), nsamp, 'diff', mp1);
    [z1, dp1, st1] = mskdemod(y1, nsamp, 'diff', 0);
    [z2, ph2, ~]   = mskdemod(y2, nsamp, 'diff', dp1, st1);
    z_cat = [z1; z2];
end
