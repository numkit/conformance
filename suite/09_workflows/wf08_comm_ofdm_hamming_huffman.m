% SPDX-License-Identifier: 0BSD
% @bench: true
% @tol: 1e-8
% @tags: workflow, comm, huffmandict, encode, decode, pskmod, ofdmmod, ofdmdemod, berawgn
% Source-to-OFDM communication chain: Huffman lossless compression, (7,4)
% Hamming block FEC, QPSK mapping, cyclic-prefix OFDM modulation over a 3-tap
% dispersive multipath channel with 1-tap ZF frequency-domain equalization,
% syndrome error correction, and lossless source recovery.

% 1. Skewed 4-symbol source -> Huffman dictionary & bitstream encoding
p_sym = [0.50, 0.25, 0.15, 0.10];
[dict, avglen] = huffmandict(1:4, p_sym);
src_seq = [1 1 2 1 3 1 2 4 1 1 2 3 1 1 4 2 1 2 1 1];
huff_bits = huffmanenco(src_seq, dict)';

% Pad to a multiple of 4 bits for (7,4) Hamming block code
n_raw = length(huff_bits);
pad_len = mod(4 - mod(n_raw, 4), 4);
info_padded = [huff_bits; zeros(pad_len, 1)];

% 2. (7,4) Hamming encoding -> pad to multiple of 2*48 for QPSK over 48 active OFDM subcarriers
ham_bits = encode(info_padded, 7, 4, 'hamming/binary');
n_fft = 64;
cp_len = 16;
null_idx = [1:6, 33, 60:64]'; % 12 null/DC guard subcarriers -> 52 active subcarriers
n_active = n_fft - length(null_idx);
bits_per_ofdm = 2 * n_active;

n_sym_ofdm = ceil(length(ham_bits) / bits_per_ofdm);
tx_bits = [ham_bits; zeros(n_sym_ofdm * bits_per_ofdm - length(ham_bits), 1)];

% 3. QPSK modulation & OFDM modulation
qpsk_grid = reshape(pskmod(tx_bits, 4, pi/4, 'gray', 'InputType', 'bit'), n_active, n_sym_ofdm);
tx_ofdm = ofdmmod(qpsk_grid, n_fft, cp_len, null_idx);

% 4. 3-tap multipath channel (length 3 <= cp_len + 1 => zero ISI after CP removal!)
h_ch = [0.85; 0.28 + 0.15i; -0.12 + 0.06i];
rx_full = conv(tx_ofdm, h_ch);
rx_ofdm = rx_full(1:length(tx_ofdm));

% Demodulate & apply exact 1-tap ZF channel frequency response equalization
rx_grid_raw = ofdmdemod(rx_ofdm, n_fft, cp_len, 0, null_idx);
H_full = fftshift(fft(h_ch, n_fft));
active_mask = true(n_fft, 1);
active_mask(null_idx) = false;
H_act = H_full(active_mask);
rx_grid_eq = rx_grid_raw ./ H_act;

out_eq_grid_err = norm(rx_grid_eq - qpsk_grid, 'fro') / norm(qpsk_grid, 'fro');

% 5. QPSK demodulation + inject 1 bit error per 7-bit Hamming codeword + decode + Huffman decode
rx_bits = pskdemod(rx_grid_eq(:), 4, pi/4, 'gray', 'OutputType', 'bit');
rx_ham = rx_bits(1:length(ham_bits));
for blk = 1:(length(rx_ham) / 7)
    pos = (blk - 1) * 7 + mod(blk, 7) + 1;
    rx_ham(pos) = 1 - rx_ham(pos);
end

dec_info = decode(rx_ham, 7, 4, 'hamming/binary');
dec_huff = dec_info(1:n_raw)';
src_rec  = huffmandeco(dec_huff, dict);

out_avglen      = avglen;
out_hamming_ber = biterr(info_padded, dec_info) / length(info_padded);
out_src_exact   = isequal(src_rec, src_seq);
out_qpsk_ber10  = berawgn(10, 'psk', 4, 'nondiff');
