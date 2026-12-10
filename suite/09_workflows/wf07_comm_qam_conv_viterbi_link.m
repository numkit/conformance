% SPDX-License-Identifier: 0BSD
% @bench: true
% @tol: 1e-7
% @tags: workflow, comm, signal, poly2trellis, convenc, qammod, rcosdesign, upfirdn, vitdec, biterr
% Complete digital baseband transceiver link: rate-1/2 K=7 convolutional FEC,
% Gray-coded 16-QAM unit-power mapping, SRRC pulse shaping + matched filtering,
% deterministic noise perturbation, soft/hard demodulation, and Viterbi decoding.

% 1. Deterministic 128-bit payload + 6 zero tail bits for trellis termination
n_info = 122;
idx = (1:n_info)';
msg_bits = [double(mod(idx * 7 + floor(idx / 3), 2)); zeros(6, 1)]; % 128 bits

trellis = poly2trellis(7, [171, 133]);
out_trellis_ok = istrellis(trellis);

coded_bits = convenc(msg_bits, trellis); % 256 coded bits -> 64 16-QAM symbols

% 2. 16-QAM Gray bit-input modulation (UnitAveragePower = true)
M = 16;
tx_sym = qammod(coded_bits, M, 'gray', 'InputType', 'bit', 'UnitAveragePower', true);
out_avg_sym_pwr = mean(abs(tx_sym).^2);

% 3. Root-raised-cosine pulse shaping (sps = 4, span = 6) & matched filter
sps = 4;
span = 6;
rrc = rcosdesign(0.35, span, sps, 'sqrt');
tx_wave = upfirdn(tx_sym, rrc, sps, 1);

% Deterministic channel impairment (small complex ripple ~22 dB SNR)
k_w = (0:length(tx_wave)-1)';
ch_noise = 0.035 * (sin(1.37 * k_w) + 1i * cos(2.11 * k_w)) / sqrt(sps);
rx_wave = upfirdn(tx_wave + ch_noise, rrc, 1, sps);

% Strip filter group delay (span * sps samples total -> span symbols)
rx_sym = rx_wave(span + 1 : span + length(tx_sym));
out_evm_rms = norm(rx_sym - tx_sym) / norm(tx_sym);

% 4. Hard-decision demodulation + burst error injection (correctable by K=7 FEC!)
rx_hard = qamdemod(rx_sym, M, 'gray', 'OutputType', 'bit', 'UnitAveragePower', true);
rx_corrupted = rx_hard;
err_pos = [15, 48, 93, 140, 199, 231];
rx_corrupted(err_pos) = 1 - rx_corrupted(err_pos);
[raw_errs, ~] = biterr(coded_bits, rx_corrupted);

dec_hard = vitdec(rx_corrupted, trellis, 32, 'term', 'hard');
[post_fec_errs, post_ber] = biterr(msg_bits, dec_hard);

% 5. Soft approximate-LLR demodulation + unquantized Viterbi
rx_llr = qamdemod(rx_sym, M, 'gray', 'OutputType', 'approxllr', ...
    'UnitAveragePower', true, 'NoiseVariance', 0.01);
dec_soft = vitdec(rx_llr, trellis, 32, 'term', 'unquant');
[soft_errs, ~] = biterr(msg_bits, dec_soft);

out_raw_coded_errs = raw_errs;
out_post_fec_errs  = post_fec_errs;
out_post_ber       = post_ber;
out_soft_errs      = soft_errs;
