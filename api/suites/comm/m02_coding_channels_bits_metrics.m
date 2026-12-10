% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance suite:
% Comm 02 — Error-Control & Source Coding, Quantization, Bit/Symbol Utilities, Theoretical BER/Q & Stochastic Channels (41 functions).

F = nk_api_fixtures();

% Linear, Hamming & Cyclic block-code fixtures (n = 7, k = 4)
msg_k4_mat = [1, 0, 1, 1; 0, 1, 1, 0; 1, 1, 0, 0; 0, 0, 0, 1];
msg_k4_col = [1; 0; 1; 1; 0; 1; 1; 0];
msg_k4_pad = [1; 0; 1; 1; 0; 1];
msg_k4_dec = [3; 11; 6; 12];
cyc_p74    = [1, 0, 1, 1];
G_std74    = [1, 1, 0, 1, 0, 0, 0; 0, 1, 1, 0, 1, 0, 0; 1, 1, 1, 0, 0, 1, 0; 1, 0, 1, 0, 0, 0, 1];
H_std74    = [1, 0, 0, 1, 0, 1, 1; 0, 1, 0, 1, 1, 1, 0; 0, 0, 1, 0, 1, 1, 1];

% Convolutional coding & Viterbi fixtures
trel_12 = poly2trellis(3, [7, 5]);
trel_fb = poly2trellis(3, [7, 5], 7);
conv_msg = [1; 0; 1; 1; 0; 1; 0; 0; 1; 1; 0; 0];
conv_term = [1; 0; 1; 1; 0; 1; 0; 0; 0; 0];
punc_34  = [1; 1; 0; 1];

% Source coding & quantization fixtures
huff_sym  = [10, 20, 30, 40, 50];
huff_prob = [0.40, 0.25, 0.15, 0.12, 0.08];
huff_seq  = [1, 2, 1, 3, 5, 1, 4, 2, 1, 3];
arith_seq = [1, 3, 2, 1, 4, 1, 2, 3, 1, 1];
arith_cnt = [50, 25, 15, 10];
q_sig     = linspace(-2.4, 2.4, 25);
q_part    = [-1.5, 0.0, 1.5];
q_cb      = [-2.0, -0.75, 0.75, 2.0];
train_sig = sin(2 * pi * (0:199) / 25) + 0.35 * cos(2 * pi * (0:199) / 11);
dpcm_pred = [0, 0.85];

% Bit/integer & BER fixtures
u_col4   = [0; 5; 10; 15];
u_mat2x3 = [1, 6, 12; 3, 9, 15];
s_col4   = [-8; -1; 0; 7];
b_err_a  = [1, 0, 1, 1; 0, 1, 0, 1; 1, 1, 0, 0];
b_err_b  = [1, 1, 1, 0; 0, 1, 0, 1; 0, 1, 1, 0];
ebno_vec = [0, 2, 4, 6, 8, 10];

%% ========================================================================
%% 1. hammgen, 2. gen2par & 3. syndtable
%% ========================================================================
nk_probe('hammgen', 'A', 'm3_1out_h',        1, @() hammgen(3), 1e-11);
nk_probe('hammgen', 'A', 'm4_1out_h',        1, @() hammgen(4), 1e-11);
nk_probe('hammgen', 'A', 'm3_custom_poly',   2, @() hammgen(3, [1, 1, 0, 1]), 1e-11);
nk_probe('hammgen', 'C', 'm3_2out_hg',       2, @() hammgen(3), 1e-11);
nk_probe('hammgen', 'C', 'm3_4out_hgnk',     4, @() hammgen(3), 1e-11);
nk_probe_err('hammgen', 'E', 'no_args',      1, @() hammgen());
nk_probe_err('hammgen', 'E', 'm_lt_2',       1, @() hammgen(1));
nk_probe_err('hammgen', 'E', 'non_prim_poly', 1, @() hammgen(3, [1, 1, 1, 1]));
nk_probe_err('hammgen', 'E', 'too_many_out', 5, @() hammgen(3));

nk_probe('gen2par', 'A', 'g_to_h_74',        1, @() gen2par(G_std74), 1e-11);
nk_probe('gen2par', 'A', 'h_to_g_74',        1, @() gen2par(H_std74), 1e-11);
nk_probe('gen2par', 'D', 'roundtrip_hamm4',  1, @() gen2par(gen2par(hammgen(4))), 1e-11);
nk_probe_err('gen2par', 'E', 'no_args',      1, @() gen2par());
nk_probe_err('gen2par', 'E', 'not_std_form', 1, @() gen2par(ones(3, 7)));
nk_probe_err('gen2par', 'E', 'too_many_out', 2, @() gen2par(H_std74));

nk_probe('syndtable', 'A', 'hamm_m3',        1, @() syndtable(H_std74), 1e-11);
nk_probe('syndtable', 'D', 'hamm_m4',        1, @() syndtable(hammgen(4)), 1e-11);
nk_probe_err('syndtable', 'E', 'no_args',    1, @() syndtable());
nk_probe_err('syndtable', 'E', 'non_bin',    1, @() syndtable([1, 2, 0; 0, 1, 1]));
nk_probe_err('syndtable', 'E', 'too_many_out', 2, @() syndtable(H_std74));

%% ========================================================================
%% 4. cyclpoly & 5. cyclgen
%% ========================================================================
nk_probe('cyclpoly', 'A', 'n7_k4_default',   1, @() cyclpoly(7, 4), 1e-11);
nk_probe('cyclpoly', 'A', 'n15_k7_weight',   1, @() cyclpoly(15, 7, 5), 1e-11);
nk_probe('cyclpoly', 'B', 'opt_min',         1, @() cyclpoly(7, 4, 'min'), 1e-11);
nk_probe('cyclpoly', 'B', 'opt_max',         1, @() cyclpoly(7, 4, 'max'), 1e-11);
nk_probe('cyclpoly', 'B', 'opt_all_str',     1, @() cyclpoly(7, 4, "all"), 1e-11);
nk_probe_err('cyclpoly', 'E', 'too_few_in',  1, @() cyclpoly(7));
nk_probe_err('cyclpoly', 'E', 'k_ge_n',      1, @() cyclpoly(7, 8));
nk_probe_err('cyclpoly', 'E', 'no_args',       1, @() cyclpoly());
nk_probe_err('cyclpoly', 'E', 'too_many_out', 2, @() cyclpoly(7, 4));

nk_probe('cyclgen', 'A', 'n7_p74_1out',      1, @() cyclgen(7, cyc_p74), 1e-11);
nk_probe('cyclgen', 'B', 'opt_system',       2, @() cyclgen(7, cyc_p74, 'system'), 1e-11);
nk_probe('cyclgen', 'B', 'opt_nonsys_str',   2, @() cyclgen(7, cyc_p74, "nonsys"), 1e-11);
nk_probe('cyclgen', 'C', 'three_out_hgk',    3, @() cyclgen(7, cyc_p74), 1e-11);
nk_probe_err('cyclgen', 'E', 'too_few_in',   1, @() cyclgen(7));
nk_probe_err('cyclgen', 'E', 'non_div_poly', 1, @() cyclgen(7, [1, 1, 1]));
nk_probe_err('cyclgen', 'E', 'no_args',      1, @() cyclgen());
nk_probe_err('cyclgen', 'E', 'too_many_out', 4, @() cyclgen(7, cyc_p74));

%% ========================================================================
%% 6. encode & 7. decode
%% ========================================================================
nk_probe('encode', 'A', 'hamming_default_mat', 1, @() encode(msg_k4_mat, 7, 4), 1e-11);
nk_probe('encode', 'A', 'hamming_col_vec',     1, @() encode(msg_k4_col, 7, 4), 1e-11);
nk_probe('encode', 'B', 'hamming_decimal',     1, @() encode(msg_k4_dec, 7, 4, 'hamming/decimal'), 1e-11);
nk_probe('encode', 'B', 'linear_binary_g',     1, @() encode(msg_k4_mat, 7, 4, 'linear/binary', G_std74), 1e-11);
nk_probe('encode', 'B', 'cyclic_binary_str',   1, @() encode(msg_k4_mat, 7, 4, "cyclic/binary", cyc_p74), 1e-11);
nk_probe('encode', 'C', 'two_out_added_pad',   2, @() encode(msg_k4_pad, 7, 4), 1e-11);
nk_probe_err('encode', 'E', 'too_few_in',      1, @() encode(msg_k4_mat, 7));
nk_probe_err('encode', 'E', 'n_lt_k',          1, @() encode(msg_k4_mat, 3, 4));
nk_probe_err('encode', 'E', 'bad_method',      1, @() encode(msg_k4_mat, 7, 4, '__bad__'));
nk_probe_err('encode', 'E', 'linear_no_g',     1, @() encode(msg_k4_mat, 7, 4, 'linear/binary'));

nk_probe('decode', 'A', 'hamming_clean_rt',    1, @() decode(encode(msg_k4_mat, 7, 4), 7, 4), 1e-11);
nk_probe('decode', 'A', 'hamming_1bit_corr',   1, @() h_decode_1bit_err(msg_k4_mat, 'hamming/binary', []), 1e-11);
nk_probe('decode', 'B', 'hamming_decimal_rt',  1, @() decode(encode(msg_k4_dec, 7, 4, 'hamming/decimal'), 7, 4, 'hamming/decimal'), 1e-11);
nk_probe('decode', 'B', 'linear_with_trt',     1, @() decode(encode(msg_k4_mat, 7, 4, 'linear/binary', G_std74), 7, 4, 'linear/binary', G_std74, syndtable(H_std74)), 1e-11);
nk_probe('decode', 'B', 'cyclic_1bit_str',     1, @() h_decode_1bit_err(msg_k4_mat, "cyclic/binary", cyc_p74), 1e-11);
nk_probe('decode', 'C', 'two_out_msg_err',     2, @() h_decode_1bit_err_3out(msg_k4_mat, 2), 1e-11);
nk_probe('decode', 'C', 'three_out_ccode',     3, @() h_decode_1bit_err_3out(msg_k4_mat, 3), 1e-11);
nk_probe_err('decode', 'E', 'too_few_in',      1, @() decode([1, 0, 1, 0, 1, 0, 1], 7));
nk_probe_err('decode', 'E', 'bad_method',      1, @() decode(encode(msg_k4_mat, 7, 4), 7, 4, '__bad__'));
nk_probe_err('decode', 'E', 'non_binary_code', 1, @() decode([0, 2, 1, 0, 1, 1, 0], 7, 4));
nk_probe_err('decode', 'E', 'too_many_out',    5, @() decode(encode(msg_k4_mat, 7, 4), 7, 4));

%% ========================================================================
%% 8. poly2trellis, 9. istrellis, 10. convenc & 11. vitdec
%% ========================================================================
nk_probe('poly2trellis', 'A', 'rate_1_2_k3',   1, @() poly2trellis(3, [7, 5]), 1e-11);
nk_probe('poly2trellis', 'A', 'rate_1_3_k4',   1, @() poly2trellis(4, [17, 15, 13]), 1e-11);
nk_probe('poly2trellis', 'A', 'feedback_rsc',  1, @() poly2trellis(3, [7, 5], 7), 1e-11);
nk_probe('poly2trellis', 'D', 'rate_2_3_mimo', 1, @() poly2trellis([3, 3], [7, 3, 5; 1, 6, 4]), 1e-11);
nk_probe_err('poly2trellis', 'E', 'too_few_in', 1, @() poly2trellis(3));
nk_probe_err('poly2trellis', 'E', 'bad_octal', 1, @() poly2trellis(3, [9, 5]));
nk_probe_err('poly2trellis', 'E', 'too_many_out', 2, @() poly2trellis(3, [7, 5]));

nk_probe('istrellis', 'A', 'valid_trel_true',  1, @() istrellis(trel_12), 1e-11);
nk_probe('istrellis', 'A', 'valid_rsc_true',   1, @() istrellis(trel_fb), 1e-11);
nk_probe('istrellis', 'C', 'two_out_valid',    2, @() istrellis(trel_12), 1e-11);
nk_probe('istrellis', 'D', 'invalid_num_false', 1, @() istrellis(42), 1e-11);
nk_probe('istrellis', 'D', 'bad_struct_false', 1, @() istrellis(struct('numInputSymbols', 2)), 1e-11);
nk_probe_err('istrellis', 'E', 'no_args',      1, @() istrellis());
nk_probe_err('istrellis', 'E', 'too_many_out', 3, @() istrellis(trel_12));

nk_probe('convenc', 'A', 'basic_rate12',       1, @() convenc(conv_msg, trel_12), 1e-11);
nk_probe('convenc', 'A', 'punctured_34',       1, @() convenc(conv_msg, trel_12, punc_34), 1e-11);
nk_probe('convenc', 'A', 'init_state_2',       1, @() convenc(conv_msg, trel_12, [1; 1], 2), 1e-11);
nk_probe('convenc', 'C', 'two_out_fstate',     2, @() convenc(conv_msg, trel_12), 1e-11);
nk_probe('convenc', 'D', 'row_logical_in',     1, @() convenc(logical(conv_msg'), trel_12), 1e-11);
nk_probe_err('convenc', 'E', 'too_few_in',     1, @() convenc(conv_msg));
nk_probe_err('convenc', 'E', 'non_bin_msg',    1, @() convenc([0; 1; 2; 0], trel_12));
nk_probe_err('convenc', 'E', 'bad_trellis',    1, @() convenc(conv_msg, struct('a', 1)));
nk_probe_err('convenc', 'E', 'too_many_out',   3, @() convenc(conv_msg, trel_12));

nk_probe('vitdec', 'A', 'trunc_hard_rt',       1, @() vitdec(convenc(conv_msg, trel_12), trel_12, 4, 'trunc', 'hard'), 1e-11);
nk_probe('vitdec', 'B', 'term_hard_rt',        1, @() vitdec(convenc(conv_term, trel_12), trel_12, 4, 'term', 'hard'), 1e-11);
nk_probe('vitdec', 'B', 'cont_hard_delayed',   1, @() vitdec(convenc(conv_msg, trel_12), trel_12, 3, 'cont', 'hard'), 1e-11);
nk_probe('vitdec', 'B', 'trunc_unquant_str',   1, @() vitdec(1 - 2 * convenc(conv_msg, trel_12), trel_12, 4, "trunc", "unquant"), 1e-11);
nk_probe('vitdec', 'B', 'trunc_soft_3bit',     1, @() vitdec(7 * (1 - convenc(conv_msg, trel_12)), trel_12, 4, 'trunc', 'soft', 3), 1e-11);
nk_probe('vitdec', 'B', 'punctured_34_rt',     1, @() vitdec(convenc(conv_msg, trel_12, punc_34), trel_12, 4, 'trunc', 'hard', punc_34), 1e-11);
nk_probe('vitdec', 'C', 'cont_4out_state',     4, @() vitdec(convenc(conv_msg, trel_12), trel_12, 3, 'cont', 'hard'), 1e-11);
nk_probe_err('vitdec', 'E', 'too_few_in',      1, @() vitdec([1; 0; 1; 1], trel_12, 2, 'trunc'));
nk_probe_err('vitdec', 'E', 'bad_opmode',      1, @() vitdec(convenc(conv_msg, trel_12), trel_12, 3, '__bad__', 'hard'));
nk_probe_err('vitdec', 'E', 'soft_missing_ns', 1, @() vitdec(convenc(conv_msg, trel_12), trel_12, 3, 'trunc', 'soft'));
nk_probe_err('vitdec', 'E', 'trunc_2out_err',  2, @() vitdec(convenc(conv_msg, trel_12), trel_12, 3, 'trunc', 'hard'));

%% ========================================================================
%% 12. huffmandict, 13. huffmanenco & 14. huffmandeco
%% ========================================================================
nk_probe('huffmandict', 'A', 'binary_5sym',    1, @() huffmandict(1:5, huff_prob), 1e-11);
nk_probe('huffmandict', 'A', 'ternary_nary3',  2, @() huffmandict(1:5, huff_prob, 3), 1e-11);
nk_probe('huffmandict', 'B', 'var_min',        2, @() huffmandict(1:5, [0.4, 0.2, 0.2, 0.1, 0.1], 2, 'min'), 1e-11);
nk_probe('huffmandict', 'B', 'var_max_str',    2, @() huffmandict(1:5, [0.4, 0.2, 0.2, 0.1, 0.1], 2, "max"), 1e-11);
nk_probe('huffmandict', 'C', 'two_out_avglen', 2, @() huffmandict(huff_sym, huff_prob), 1e-11);
nk_probe_err('huffmandict', 'E', 'too_few_in', 1, @() huffmandict(1:4));
nk_probe_err('huffmandict', 'E', 'prob_sum_ne1', 1, @() huffmandict(1:3, [0.5, 0.5, 0.5]));
nk_probe_err('huffmandict', 'E', 'bad_var',    1, @() huffmandict(1:5, huff_prob, 2, '__bad__'));
nk_probe_err('huffmandict', 'E', 'too_many_out', 3, @() huffmandict(1:5, huff_prob));

nk_probe('huffmanenco', 'A', 'row_seq',        1, @() huffmanenco(huff_seq, huffmandict(1:5, huff_prob)), 1e-11);
nk_probe('huffmanenco', 'A', 'col_seq',        1, @() huffmanenco(huff_seq', huffmandict(1:5, huff_prob)), 1e-11);
nk_probe('huffmanenco', 'D', 'ternary_enco',   1, @() huffmanenco(huff_seq, huffmandict(1:5, huff_prob, 3)), 1e-11);
nk_probe_err('huffmanenco', 'E', 'too_few_in', 1, @() huffmanenco(huff_seq));
nk_probe_err('huffmanenco', 'E', 'unknown_sym', 1, @() huffmanenco([1, 99], huffmandict(1:5, huff_prob)));
nk_probe_err('huffmanenco', 'E', 'too_many_out', 2, @() huffmanenco(huff_seq, huffmandict(1:5, huff_prob)));

nk_probe('huffmandeco', 'A', 'binary_rt',      1, @() h_huffman_rt(huff_seq, 1:5, huff_prob, 2), 1e-11);
nk_probe('huffmandeco', 'D', 'ternary_rt',     1, @() h_huffman_rt(huff_seq', 1:5, huff_prob, 3), 1e-11);
nk_probe_err('huffmandeco', 'E', 'too_few_in', 1, @() huffmandeco([1, 0, 1]));
nk_probe_err('huffmandeco', 'E', 'bad_dict',   1, @() huffmandeco([1, 0, 1], {1, 2}));
nk_probe_err('huffmandeco', 'E', 'too_many_out', 2, @() h_huffman_rt_2out(huff_seq, 1:5, huff_prob));

%% ========================================================================
%% 15. arithenco & 16. arithdeco
%% ========================================================================
nk_probe('arithenco', 'A', 'row_seq_4sym',     1, @() arithenco(arith_seq, arith_cnt), 1e-11);
nk_probe('arithenco', 'D', 'col_seq_2sym',     1, @() arithenco([1; 2; 1; 1; 2; 1], [70, 30]), 1e-11);
nk_probe_err('arithenco', 'E', 'too_few_in',   1, @() arithenco(arith_seq));
nk_probe_err('arithenco', 'E', 'sym_zero_err', 1, @() arithenco([0, 1, 2], arith_cnt));
nk_probe_err('arithenco', 'E', 'sym_gt_len',   1, @() arithenco([1, 5], arith_cnt));
nk_probe_err('arithenco', 'E', 'too_many_out', 2, @() arithenco(arith_seq, arith_cnt));

nk_probe('arithdeco', 'A', 'row_4sym_rt',      1, @() arithdeco(arithenco(arith_seq, arith_cnt), arith_cnt, numel(arith_seq)), 1e-11);
nk_probe('arithdeco', 'D', 'col_2sym_rt',      1, @() arithdeco(arithenco([1; 2; 1; 1; 2; 1], [70, 30]), [70, 30], 6), 1e-11);
nk_probe_err('arithdeco', 'E', 'too_few_in',   1, @() arithdeco([0, 1, 0], arith_cnt));
nk_probe_err('arithdeco', 'E', 'non_bin_code', 1, @() arithdeco([0, 2, 1], arith_cnt, 3));
nk_probe_err('arithdeco', 'E', 'neg_len',      1, @() arithdeco([0, 1, 0], arith_cnt, -2));
nk_probe_err('arithdeco', 'E', 'too_many_out', 2, @() arithdeco(arithenco(arith_seq, arith_cnt), arith_cnt, numel(arith_seq)));

%% ========================================================================
%% 17. compand, 18. quantiz & 19. lloyds
%% ========================================================================
nk_probe('compand', 'A', 'mu_default_3arg',    1, @() compand(q_sig, 255, 2.4), 1e-10);
nk_probe('compand', 'B', 'mu_comp_char',       1, @() compand(q_sig, 255, 2.4, 'mu/compressor'), 1e-10);
nk_probe('compand', 'B', 'mu_expand_rt',       1, @() compand(compand(q_sig, 255, 2.4, 'mu/compressor'), 255, 2.4, 'mu/expander'), 1e-9);
nk_probe('compand', 'B', 'alaw_comp_str',      1, @() compand(q_sig, 87.6, 2.4, "A/compressor"), 1e-10);
nk_probe('compand', 'B', 'alaw_expand_rt',     1, @() compand(compand(q_sig, 87.6, 2.4, 'A/compressor'), 87.6, 2.4, "A/expander"), 1e-9);
nk_probe('compand', 'D', 'mat_2d_single',      1, @() compand(F.sng, 255, 6.0, 'mu/compressor'), 1e-5);
nk_probe_err('compand', 'E', 'too_few_in',     1, @() compand(q_sig, 255));
nk_probe_err('compand', 'E', 'neg_param',      1, @() compand(q_sig, -255, 2.4));
nk_probe_err('compand', 'E', 'bad_method',     1, @() compand(q_sig, 255, 2.4, '__bad__'));
nk_probe_err('compand', 'E', 'too_many_out',   2, @() compand(q_sig, 255, 2.4));

nk_probe('quantiz', 'A', 'index_only_2arg',    1, @() quantiz(q_sig, q_part), 1e-11);
nk_probe('quantiz', 'C', 'two_out_quants',     2, @() quantiz(q_sig, q_part, q_cb), 1e-11);
nk_probe('quantiz', 'C', 'three_out_distor',   3, @() quantiz(q_sig, q_part, q_cb), 1e-11);
nk_probe('quantiz', 'D', 'col_vec_in',         2, @() quantiz(q_sig', q_part, q_cb), 1e-11);
nk_probe_err('quantiz', 'E', 'too_few_in',     1, @() quantiz(q_sig));
nk_probe_err('quantiz', 'E', 'unsorted_part',  1, @() quantiz(q_sig, [1.5, 0.0, -1.5]));
nk_probe_err('quantiz', 'E', 'bad_cb_len',     2, @() quantiz(q_sig, q_part, [1, 2]));
nk_probe_err('quantiz', 'E', 'too_many_out',   4, @() quantiz(q_sig, q_part, q_cb));

nk_probe('lloyds', 'A', 'len_4_2out',          2, @() lloyds(train_sig, 4), 1e-6);
nk_probe('lloyds', 'A', 'init_cb_tol',         2, @() lloyds(train_sig, [-1.0, -0.3, 0.3, 1.0], 1e-8), 1e-6);
nk_probe('lloyds', 'C', 'one_out_part',        1, @() lloyds(train_sig, [-1.0, 0.0, 1.0]), 1e-6);
nk_probe('lloyds', 'C', 'three_out_dist',      3, @() lloyds(train_sig, [-1.0, -0.3, 0.3, 1.0], 1e-8), 1e-6);
nk_probe('lloyds', 'C', 'four_out_reldist',    4, @() lloyds(train_sig, [-1.0, -0.3, 0.3, 1.0], 1e-8), 1e-5);
nk_probe_err('lloyds', 'E', 'too_few_in',      1, @() lloyds(train_sig));
nk_probe_err('lloyds', 'E', 'nonpos_len',      2, @() lloyds(train_sig, -2));
nk_probe_err('lloyds', 'E', 'mat_train_err',   2, @() lloyds(F.mat, 4));
nk_probe_err('lloyds', 'E', 'too_many_out',    5, @() lloyds(train_sig, 4));

%% ========================================================================
%% 20. dpcmopt, 21. dpcmenco & 22. dpcmdeco
%% ========================================================================
nk_probe('dpcmopt', 'A', 'ord1_1out_pred',     1, @() dpcmopt(train_sig, 1), 1e-7);
nk_probe('dpcmopt', 'A', 'ord2_init_cb',       3, @() dpcmopt(train_sig, 2, [-0.6, -0.2, 0.2, 0.6]), 1e-6);
nk_probe('dpcmopt', 'C', 'ord1_len4_3out',     3, @() dpcmopt(train_sig, 1, 4), 1e-6);
nk_probe_err('dpcmopt', 'E', 'too_few_in',     1, @() dpcmopt(train_sig));
nk_probe_err('dpcmopt', 'E', 'mat_train_err',  1, @() dpcmopt(F.mat, 1));
nk_probe_err('dpcmopt', 'E', 'neg_ord',        1, @() dpcmopt(train_sig, -1));
nk_probe_err('dpcmopt', 'E', 'too_many_out',   4, @() dpcmopt(train_sig, 1, 4));

nk_probe('dpcmenco', 'A', 'ord1_1out_indx',    1, @() dpcmenco(train_sig(1:30), q_cb, q_part, dpcm_pred), 1e-10);
nk_probe('dpcmenco', 'C', 'ord1_2out_quants',  2, @() dpcmenco(train_sig(1:30), q_cb, q_part, dpcm_pred), 1e-10);
nk_probe('dpcmenco', 'D', 'col_sig_ord2',      2, @() dpcmenco(train_sig(1:20)', q_cb, q_part, [0, 0.7, 0.15]), 1e-10);
nk_probe_err('dpcmenco', 'E', 'too_few_in',    1, @() dpcmenco(train_sig(1:10), q_cb, q_part));
nk_probe_err('dpcmenco', 'E', 'bad_part_len',  1, @() dpcmenco(train_sig(1:10), q_cb, [-1, 1], dpcm_pred));
nk_probe_err('dpcmenco', 'E', 'short_pred',    1, @() dpcmenco(train_sig(1:10), q_cb, q_part, 0));
nk_probe_err('dpcmenco', 'E', 'too_many_out',  3, @() dpcmenco(train_sig(1:10), q_cb, q_part, dpcm_pred));

nk_probe('dpcmdeco', 'A', 'ord1_1out_rt',      1, @() dpcmdeco(dpcmenco(train_sig(1:30), q_cb, q_part, dpcm_pred), q_cb, dpcm_pred), 1e-10);
nk_probe('dpcmdeco', 'C', 'ord1_2out_quants',  2, @() dpcmdeco(dpcmenco(train_sig(1:30), q_cb, q_part, dpcm_pred), q_cb, dpcm_pred), 1e-10);
nk_probe('dpcmdeco', 'D', 'ord2_pipeline',     1, @() h_dpcm_full_pipeline(train_sig), 1e-6);
nk_probe_err('dpcmdeco', 'E', 'too_few_in',    1, @() dpcmdeco([0, 1, 2], q_cb));
nk_probe_err('dpcmdeco', 'E', 'too_many_out',  3, @() dpcmdeco([0, 1, 2], q_cb, dpcm_pred));

%% ========================================================================
%% 23. int2bit, 24. bit2int, 25. de2bi & 26. bi2de
%% ========================================================================
nk_probe('int2bit', 'A', 'msb_default_col',    1, @() int2bit(u_col4, 4), 1e-11);
nk_probe('int2bit', 'A', 'mat_2x3_n4',         1, @() int2bit(u_mat2x3, 4), 1e-11);
nk_probe('int2bit', 'B', 'msb_true',           1, @() int2bit(u_col4, 4, true), 1e-11);
nk_probe('int2bit', 'B', 'lsb_false',          1, @() int2bit(u_col4, 4, false), 1e-11);
nk_probe('int2bit', 'D', 'signed_neg_dbl',     1, @() int2bit(s_col4, 4), 1e-11);
nk_probe('int2bit', 'D', 'int8_preserve_cls',  1, @() int2bit(int8(s_col4), 4, false), 1e-11);
nk_probe('int2bit', 'D', 'uint8_row',          1, @() int2bit(uint8([3, 7, 12]), 4), 1e-11);
nk_probe_err('int2bit', 'E', 'too_few_in',     1, @() int2bit(u_col4));
nk_probe_err('int2bit', 'E', 'n_zero_err',       1, @() int2bit(5, 0));
nk_probe_err('int2bit', 'E', 'n_gt_64',        1, @() int2bit(5, 65));
nk_probe_err('int2bit', 'E', 'too_many_out',   2, @() int2bit(u_col4, 4));

nk_probe('bit2int', 'A', 'msb_default_rt',     1, @() bit2int(int2bit(u_col4, 4), 4), 1e-11);
nk_probe('bit2int', 'A', 'mat_2x3_rt',         1, @() bit2int(int2bit(u_mat2x3, 4), 4), 1e-11);
nk_probe('bit2int', 'B', 'lsb_false_rt',       1, @() bit2int(int2bit(u_col4, 4, false), 4, false), 1e-11);
nk_probe('bit2int', 'B', 'issigned_true',      1, @() bit2int(int2bit(s_col4, 4), 4, 'IsSigned', true), 1e-11);
nk_probe('bit2int', 'B', 'lsb_issigned_str',   1, @() bit2int(int2bit(s_col4, 4, false), 4, false, "IsSigned", true), 1e-11);
nk_probe('bit2int', 'D', 'logical_bits_in',    1, @() bit2int(logical(int2bit(u_col4, 4)), 4), 1e-11);
nk_probe('bit2int', 'D', 'uint8_bits_in',      1, @() bit2int(uint8(int2bit(u_col4, 4)), 4), 1e-11);
nk_probe_err('bit2int', 'E', 'too_few_in',     1, @() bit2int([1; 0; 1; 0]));
nk_probe_err('bit2int', 'E', 'rows_not_mult',  1, @() bit2int([1; 0; 1], 2));
nk_probe_err('bit2int', 'E', 'non_binary_in',  1, @() bit2int([1; 2; 0; 1], 4));
nk_probe_err('bit2int', 'E', 'too_many_out',   2, @() bit2int([1; 0; 1; 0], 4));

nk_probe('de2bi', 'A', 'default_right_msb',    1, @() de2bi([0, 5, 10, 15]), 1e-11);
nk_probe('de2bi', 'A', 'explicit_n6',          1, @() de2bi([3; 12; 25], 6), 1e-11);
nk_probe('de2bi', 'A', 'ternary_base3',        1, @() de2bi([0; 4; 8; 26], 4, 3), 1e-11);
nk_probe('de2bi', 'B', 'left_msb_char',        1, @() de2bi([3; 10; 15], 4, 'left-msb'), 1e-11);
nk_probe('de2bi', 'B', 'base2_left_msb_str',   1, @() de2bi([3; 10; 15], 5, 2, "left-msb"), 1e-11);
nk_probe('de2bi', 'D', 'uint16_2d_in',         1, @() de2bi(uint16([1, 2; 3, 4]), 4), 1e-11);
nk_probe_err('de2bi', 'E', 'no_args',          1, @() de2bi());
nk_probe_err('de2bi', 'E', 'neg_input',        1, @() de2bi([-1, 3]));
nk_probe_err('de2bi', 'E', 'n_too_small',      1, @() de2bi(15, 2));
nk_probe_err('de2bi', 'E', 'too_many_out',     2, @() de2bi([1, 2, 3]));

nk_probe('bi2de', 'A', 'default_right_msb',    1, @() bi2de(de2bi([0; 5; 10; 15], 4)), 1e-11);
nk_probe('bi2de', 'A', 'ternary_base3_rt',     1, @() bi2de(de2bi([0; 4; 8; 26], 4, 3), 3), 1e-11);
nk_probe('bi2de', 'B', 'left_msb_rt',          1, @() bi2de(de2bi([3; 10; 15], 4, 'left-msb'), 'left-msb'), 1e-11);
nk_probe('bi2de', 'B', 'base4_left_str',       1, @() bi2de([1, 2, 3; 0, 3, 1], 4, "left-msb"), 1e-11);
nk_probe('bi2de', 'D', 'logical_in',           1, @() bi2de(logical([1, 0, 1, 1; 0, 1, 1, 0])), 1e-11);
nk_probe_err('bi2de', 'E', 'no_args',          1, @() bi2de());
nk_probe_err('bi2de', 'E', 'digit_ge_base',    1, @() bi2de([0, 2, 1], 2));
nk_probe_err('bi2de', 'E', 'bad_flag',         1, @() bi2de([1, 0, 1], '__bad__'));
nk_probe_err('bi2de', 'E', 'too_many_out',     2, @() bi2de([1, 0, 1]));

%% ========================================================================
%% 27. vec2mat, 28. biterr & 29. symerr
%% ========================================================================
nk_probe('vec2mat', 'A', 'exact_12_by_4',      1, @() vec2mat(1:12, 4), 1e-11);
nk_probe('vec2mat', 'A', 'pad_default_zero',   1, @() vec2mat(1:10, 4), 1e-11);
nk_probe('vec2mat', 'A', 'pad_custom_neg1',    1, @() vec2mat((1:10)', 4, -1), 1e-11);
nk_probe('vec2mat', 'C', 'two_out_padded_cnt', 2, @() vec2mat(1:10, 4, 99), 1e-11);
nk_probe('vec2mat', 'D', 'cplx_vec_pad',       2, @() vec2mat(F.cplx_row, 3, 1 - 1i), 1e-11);
nk_probe_err('vec2mat', 'E', 'too_few_in',     1, @() vec2mat(1:6));
nk_probe_err('vec2mat', 'E', 'neg_matcol',     1, @() vec2mat(1:6, -3));
nk_probe_err('vec2mat', 'E', 'too_many_out',   3, @() vec2mat(1:6, 3));

nk_probe('biterr', 'A', 'bin_mat_1out',        1, @() biterr(b_err_a, b_err_b), 1e-11);
nk_probe('biterr', 'A', 'int_sym_explicit_k4', 2, @() biterr([3, 7, 12; 1, 5, 15], [2, 7, 10; 1, 4, 15], 4), 1e-11);
nk_probe('biterr', 'A', 'row_broadcast_mat',   2, @() biterr([1, 0, 1, 1], b_err_b), 1e-11);
nk_probe('biterr', 'B', 'flag_overall',        2, @() biterr(b_err_a, b_err_b, [], 'overall'), 1e-11);
nk_probe('biterr', 'B', 'flag_row_wise',       2, @() biterr(b_err_a, b_err_b, [], 'row-wise'), 1e-11);
nk_probe('biterr', 'B', 'flag_col_wise_str',   2, @() biterr(b_err_a, b_err_b, 1, "column-wise"), 1e-11);
nk_probe('biterr', 'C', 'three_out_loc',       3, @() biterr(b_err_a, b_err_b), 1e-11);
nk_probe('biterr', 'D', 'logical_inputs',      2, @() biterr(logical(b_err_a), logical(b_err_b)), 1e-11);
nk_probe_err('biterr', 'E', 'too_few_in',      1, @() biterr(b_err_a));
nk_probe_err('biterr', 'E', 'short_word_k',    1, @() biterr([0, 8], [0, 1], 2));
nk_probe_err('biterr', 'E', 'size_mismatch',   1, @() biterr(zeros(2, 3), zeros(4, 5)));
nk_probe_err('biterr', 'E', 'too_many_out',    4, @() biterr(b_err_a, b_err_b));

nk_probe('symerr', 'A', 'sym_mat_1out',        1, @() symerr([0, 3, 2; 1, 1, 0], [0, 2, 2; 3, 1, 1]), 1e-11);
nk_probe('symerr', 'A', 'col_broadcast_mat',   2, @() symerr([1; 0; 1], b_err_b), 1e-11);
nk_probe('symerr', 'B', 'flag_overall',        2, @() symerr(b_err_a, b_err_b, 'overall'), 1e-11);
nk_probe('symerr', 'B', 'flag_row_wise',       2, @() symerr(b_err_a, b_err_b, 'row-wise'), 1e-11);
nk_probe('symerr', 'B', 'flag_col_wise_str',   2, @() symerr(b_err_a, b_err_b, "column-wise"), 1e-11);
nk_probe('symerr', 'C', 'three_out_loc',       3, @() symerr(b_err_a, b_err_b), 1e-11);
nk_probe_err('symerr', 'E', 'too_few_in',      1, @() symerr(b_err_a));
nk_probe_err('symerr', 'E', 'size_mismatch',   1, @() symerr(ones(2, 3), ones(4, 5)));
nk_probe_err('symerr', 'E', 'no_args',         1, @() symerr());
nk_probe_err('symerr', 'E', 'too_many_out',    4, @() symerr(b_err_a, b_err_b));

%% ========================================================================
%% 30. qfunc, 31. qfuncinv & 32. marcumq
%% ========================================================================
nk_probe('qfunc', 'A', 'scalar_zero',          1, @() qfunc(0), 1e-11);
nk_probe('qfunc', 'A', 'row_neg_pos',          1, @() qfunc([-3, -1.5, 0, 1.5, 3, 5]), 1e-11);
nk_probe('qfunc', 'A', 'mat_2d',               1, @() qfunc(F.mat), 1e-11);
nk_probe('qfunc', 'D', 'inf_and_nan',          1, @() qfunc([-Inf, 0, Inf, NaN]), 1e-11);
nk_probe('qfunc', 'D', 'single_in',            1, @() qfunc(single([-2, 0, 2])), 1e-6);
nk_probe_err('qfunc', 'E', 'no_args',          1, @() qfunc());
nk_probe_err('qfunc', 'E', 'cplx_in',          1, @() qfunc(1 + 1i));
nk_probe_err('qfunc', 'E', 'too_many_out',     2, @() qfunc(0));

nk_probe('qfuncinv', 'A', 'scalar_half',       1, @() qfuncinv(0.5), 1e-11);
nk_probe('qfuncinv', 'A', 'vec_probs',         1, @() qfuncinv([0, 0.01, 0.1, 0.25, 0.5, 0.75, 0.9, 1]), 1e-10);
nk_probe('qfuncinv', 'D', 'roundtrip_qfunc',   1, @() qfuncinv(qfunc([-2.5, -1.0, 0.0, 1.25, 3.0])), 1e-9);
nk_probe('qfuncinv', 'D', 'single_in',         1, @() qfuncinv(single([0.1, 0.5, 0.9])), 1e-6);
nk_probe_err('qfuncinv', 'E', 'no_args',       1, @() qfuncinv());
nk_probe_err('qfuncinv', 'E', 'cplx_in',       1, @() qfuncinv(0.5 + 0.1i));
nk_probe_err('qfuncinv', 'E', 'too_many_out',  2, @() qfuncinv(0.5));

nk_probe('marcumq', 'A', 'order1_default',     1, @() marcumq(1.5, 2.0), 1e-10);
nk_probe('marcumq', 'A', 'vec_b_m1',           1, @() marcumq(2.0, [0.0, 1.0, 2.0, 3.5]), 1e-10);
nk_probe('marcumq', 'A', 'gen_order_m3',       1, @() marcumq([0.5, 1.5, 2.5], [1.0, 2.0, 3.0], 3), 1e-10);
nk_probe('marcumq', 'D', 'mat_order_m4',       1, @() marcumq([1.0, 2.0; 0.5, 1.5], [1.5, 2.5; 1.0, 2.0], 4), 1e-10);
nk_probe('marcumq', 'D', 'mat_a_scalar_b',     1, @() marcumq([0.5, 1.5; 2.0, 3.0], 2.0, 2), 1e-10);
nk_probe_err('marcumq', 'E', 'too_few_in',     1, @() marcumq(1.5));
nk_probe_err('marcumq', 'E', 'neg_a',          1, @() marcumq(-1.0, 2.0));
nk_probe_err('marcumq', 'E', 'nonint_m',       1, @() marcumq(1.0, 2.0, 1.5));
nk_probe_err('marcumq', 'E', 'too_many_out',   2, @() marcumq(1.5, 2.0));

%% ========================================================================
%% 33. berawgn, 34. berconfint, 35. convertSNR & 36. noisebw
%% ========================================================================
nk_probe('berawgn', 'A', 'bpsk_nondiff',       1, @() berawgn(ebno_vec, 'psk', 2, 'nondiff'), 1e-10);
nk_probe('berawgn', 'A', 'qpsk_diff',          1, @() berawgn(ebno_vec, 'psk', 4, 'diff'), 1e-10);
nk_probe('berawgn', 'A', 'qam16',              1, @() berawgn(ebno_vec, 'qam', 16), 1e-10);
nk_probe('berawgn', 'A', 'pam4_and_dpsk4',     2, @() h_berawgn_pair(ebno_vec), 1e-10);
nk_probe('berawgn', 'B', 'oqpsk_nondiff',      1, @() berawgn(ebno_vec, 'oqpsk', 'nondiff'), 1e-10);
nk_probe('berawgn', 'B', 'fsk4_coherent',      1, @() berawgn(ebno_vec, 'fsk', 4, 'coherent'), 1e-10);
nk_probe('berawgn', 'B', 'fsk4_noncoh_str',    1, @() berawgn(ebno_vec, "fsk", 4, "noncoherent"), 1e-10);
nk_probe('berawgn', 'B', 'msk_precoding_on',   1, @() berawgn(ebno_vec, 'msk', 'on'), 1e-10);
nk_probe('berawgn', 'B', 'cpfsk_5arg',         1, @() berawgn(ebno_vec, 'cpfsk', 2, 0.5, 1), 1e-9);
nk_probe('berawgn', 'C', 'two_out_ber_ser',    2, @() berawgn(ebno_vec, 'qam', 16), 1e-10);
nk_probe_err('berawgn', 'E', 'too_few_in',     1, @() berawgn(ebno_vec, 'qam'));
nk_probe_err('berawgn', 'E', 'psk_missing_4th', 1, @() berawgn(ebno_vec, 'psk', 4));
nk_probe_err('berawgn', 'E', 'bad_modtype',    1, @() berawgn(ebno_vec, '__bad__', 4));
nk_probe_err('berawgn', 'E', 'too_many_out',   3, @() berawgn(ebno_vec, 'qam', 16));

nk_probe('berconfint', 'A', 'default_95_1out', 1, @() berconfint(25, 1000), 1e-8);
nk_probe('berconfint', 'A', 'zero_errs_2out',  2, @() berconfint(0, 500), 1e-8);
nk_probe('berconfint', 'B', 'level_99',        2, @() berconfint(25, 1000, 0.99), 1e-8);
nk_probe('berconfint', 'C', 'two_out_ber_ci',  2, @() berconfint(15, 2000, 0.90), 1e-8);
nk_probe_err('berconfint', 'E', 'too_few_in',  1, @() berconfint(10));
nk_probe_err('berconfint', 'E', 'errs_gt_tr',  1, @() berconfint(200, 100));
nk_probe_err('berconfint', 'E', 'bad_level',   1, @() berconfint(10, 100, 1.5));
nk_probe_err('berconfint', 'E', 'too_many_out', 3, @() berconfint(10, 100));

nk_probe('convertSNR', 'A', 'ebno_to_snr_def', 1, @() convertSNR(10, 'ebno'), 1e-10);
nk_probe('convertSNR', 'A', 'esno_to_snr_vec', 1, @() convertSNR([6, 10, 14], 'esno', 'snr', 'SamplesPerSymbol', 4), 1e-10);
nk_probe('convertSNR', 'B', 'ebno_to_esno_nv', 1, @() convertSNR(8, 'ebno', 'esno', 'BitsPerSymbol', 4, 'CodingRate', 0.5), 1e-10);
nk_probe('convertSNR', 'B', 'ebno_to_snr_full', 1, @() convertSNR([0, 5, 10], "ebno", "snr", "BitsPerSymbol", 2, "CodingRate", 0.75, "SamplesPerSymbol", 4), 1e-10);
nk_probe('convertSNR', 'B', 'snrsc_to_snr_ofdm', 1, @() convertSNR(15, 'snrsc', 'snr', 'FFTLength', 64, 'NumActiveSubcarriers', 52, 'SamplesPerSymbol', 1), 1e-10);
nk_probe('convertSNR', 'D', 'single_row_in',   1, @() convertSNR(single([3, 6, 9]), 'ebno', 'esno', 'BitsPerSymbol', 4), 1e-5);
nk_probe_err('convertSNR', 'E', 'too_few_in',  1, @() convertSNR(10));
nk_probe_err('convertSNR', 'E', 'bad_mode',    1, @() convertSNR(10, '__bad__'));
nk_probe_err('convertSNR', 'E', 'act_gt_fft',  1, @() convertSNR(10, 'snrsc', 'snr', 'FFTLength', 32, 'NumActiveSubcarriers', 64));
nk_probe_err('convertSNR', 'E', 'too_many_out', 2, @() convertSNR(10, 'ebno'));

nk_probe('noisebw', 'A', 'fir_boxcar4',        1, @() noisebw([0.25, 0.25, 0.25, 0.25], 1, 128, 1000), 1e-9);
nk_probe('noisebw', 'A', 'iir_1pole_lp',       1, @() noisebw(0.2, [1, -0.8], 256, 2000), 1e-8);
nk_probe('noisebw', 'D', 'rcos_pulse_bw',      1, @() noisebw(rcosdesign(0.25, 6, 4), 1, 128, 4000), 1e-8);
nk_probe_err('noisebw', 'E', 'too_few_in',     1, @() noisebw([0.5, 0.5], 1, 64));
nk_probe_err('noisebw', 'E', 'neg_fs',         1, @() noisebw([0.5, 0.5], 1, 64, -1000));
nk_probe_err('noisebw', 'E', 'neg_n',          1, @() noisebw([0.5, 0.5], 1, -10, 1000));
nk_probe_err('noisebw', 'E', 'too_many_out',   2, @() noisebw([0.5, 0.5], 1, 64, 1000));

%% ========================================================================
%% 37. awgn, 38. wgn, 39. bsc, 40. randsrc & 41. randerr
%% (Exact deterministic boundary cases + N=4000 statistical contract invariants)
%% ========================================================================
nk_probe('awgn', 'A', 'real_db_default',       1, @() h_awgn_contract('real_db'), 1e-11);
nk_probe('awgn', 'A', 'explicit_sigpow_db',    1, @() h_awgn_contract('sigpow_db'), 1e-11);
nk_probe('awgn', 'B', 'measured_cplx_db',      1, @() h_awgn_contract('measured_cplx'), 1e-11);
nk_probe('awgn', 'B', 'linear_mode_seeded',    1, @() h_awgn_contract('linear_seed'), 1e-11);
nk_probe('awgn', 'D', 'single_preserve_cls',   1, @() h_awgn_contract('single_cls'), 1e-11);
nk_probe_err('awgn', 'E', 'too_few_in',        1, @() awgn([1; -1; 1]));
nk_probe_err('awgn', 'E', 'neg_linear_snr',    1, @() awgn([1; -1; 1; -1], -2, 1, 'linear'));
nk_probe_err('awgn', 'E', 'bad_powtype',       1, @() awgn([1; -1; 1; -1], 10, 0, '__bad__'));
nk_probe_err('awgn', 'E', 'too_many_out',      3, @() awgn([1; -1; 1; -1], 10));

nk_probe('wgn', 'A', 'zero_watts_linear_det',  1, @() wgn(3, 4, 0, 1, 'linear'), 1e-11);
nk_probe('wgn', 'A', 'real_dbw_contract',      1, @() h_wgn_contract('real_dbw'), 1e-11);
nk_probe('wgn', 'A', 'imp50_dbw_contract',     1, @() h_wgn_contract('imp50'), 1e-11);
nk_probe('wgn', 'B', 'dbm_mode_contract',      1, @() h_wgn_contract('dbm'), 1e-11);
nk_probe('wgn', 'B', 'complex_seeded_str',     1, @() h_wgn_contract('cplx_seed'), 1e-11);
nk_probe('wgn', 'B', 'linear_watts_contract',  1, @() h_wgn_contract('linear'), 1e-11);
nk_probe_err('wgn', 'E', 'too_few_in',         1, @() wgn(4, 4));
nk_probe_err('wgn', 'E', 'neg_linear_pow',     1, @() wgn(4, 4, -1, 1, 'linear'));
nk_probe_err('wgn', 'E', 'neg_imp',            1, @() wgn(4, 4, 0, -50));
nk_probe_err('wgn', 'E', 'bad_powmode',        1, @() wgn(4, 4, 0, 1, '__bad__'));
nk_probe_err('wgn', 'E', 'too_many_out',       2, @() wgn(4, 4, 0));

nk_probe('bsc', 'A', 'p0_identity_det',        1, @() bsc(b_err_a, 0), 1e-11);
nk_probe('bsc', 'A', 'p1_invert_det',          1, @() bsc(b_err_a, 1), 1e-11);
nk_probe('bsc', 'C', 'p0_2out_det',            2, @() bsc(b_err_a, 0), 1e-11);
nk_probe('bsc', 'C', 'p1_2out_det',            2, @() bsc(b_err_a, 1), 1e-11);
nk_probe('bsc', 'D', 'p025_stoch_contract',    1, @() h_bsc_contract(0.25), 1e-11);
nk_probe('bsc', 'D', 'logical_in_p1_det',      1, @() bsc(logical(b_err_a), 1), 1e-11);
nk_probe_err('bsc', 'E', 'too_few_in',         1, @() bsc(b_err_a));
nk_probe_err('bsc', 'E', 'prob_gt_1',          1, @() bsc(b_err_a, 1.5));
nk_probe_err('bsc', 'E', 'non_binary_data',    1, @() bsc([0, 2, 1], 0.1));
nk_probe_err('bsc', 'E', 'too_many_out',       3, @() bsc(b_err_a, 0));

nk_probe('randsrc', 'A', 'single_sym_det',     1, @() randsrc(3, 4, 7), 1e-11);
nk_probe('randsrc', 'A', 'prob1_weighted_det', 1, @() randsrc(4, 3, [-5, 9; 1.0, 0.0]), 1e-11);
nk_probe('randsrc', 'A', 'default_bipolar_inv', 1, @() h_randsrc_contract('default_bip'), 1e-11);
nk_probe('randsrc', 'B', 'weighted_3sym_seed', 1, @() h_randsrc_contract('weighted_seed'), 1e-11);
nk_probe_err('randsrc', 'E', 'neg_dim',        1, @() randsrc(-3, 4));
nk_probe_err('randsrc', 'E', 'prob_sum_ne1',   1, @() randsrc(4, 4, [1, 2; 0.3, 0.3]));
nk_probe_err('randsrc', 'E', 'alphabet_3rows', 1, @() randsrc(4, 4, ones(3, 2)));
nk_probe_err('randsrc', 'E', 'too_many_out',   2, @() randsrc(3, 3, 7));

nk_probe('randerr', 'A', 'zero_errs_rect_det', 1, @() randerr(4, 5, 0), 1e-11);
nk_probe('randerr', 'A', 'zero_errs_sq_det',   1, @() randerr(5, 5, 0), 1e-11);
nk_probe('randerr', 'A', 'full_errs_ones_det', 1, @() randerr(4, 4, 4), 1e-11);
nk_probe('randerr', 'B', 'arg1_sq_1err_inv',   1, @() h_randerr_contract('sq_1arg'), 1e-11);
nk_probe('randerr', 'B', 'arg3_fixed2_inv',    1, @() h_randerr_contract('fixed_2'), 1e-11);
nk_probe('randerr', 'D', 'weighted_2_3_seed',  1, @() h_randerr_contract('weighted_23'), 1e-11);
nk_probe_err('randerr', 'E', 'no_args',        1, @() randerr());
nk_probe_err('randerr', 'E', 'errs_gt_cols',   1, @() randerr(4, 3, 5));
nk_probe_err('randerr', 'E', 'prob_sum_ne1',   1, @() randerr(4, 5, [1, 2; 0.4, 0.4]));
nk_probe_err('randerr', 'E', 'too_many_out',   2, @() randerr(4, 5, 0));

%% ========================================================================
%% Local Helpers (coding pipelines & N=4000 stochastic channel contracts)
%% ========================================================================
function dec = h_decode_1bit_err(msg_mat, method, opt)
    if isempty(opt)
        c = encode(msg_mat, 7, 4, method);
        c(:, 2) = 1 - c(:, 2);
        dec = decode(c, 7, 4, method);
    else
        c = encode(msg_mat, 7, 4, method, opt);
        c(:, 3) = 1 - c(:, 3);
        dec = decode(c, 7, 4, method, opt);
    end
end

function varargout = h_decode_1bit_err_3out(msg_mat, nout)
    c = encode(msg_mat, 7, 4);
    c(1, 2) = 1 - c(1, 2);
    c(3, 5) = 1 - c(3, 5);
    if nout == 2
        [m, e] = decode(c, 7, 4);
        varargout = {m, e};
    else
        [m, e, cc] = decode(c, 7, 4);
        varargout = {m, e, cc};
    end
end

function dec = h_huffman_rt(seq, syms, probs, nary)
    dict = huffmandict(syms, probs, nary);
    comp = huffmanenco(seq, dict);
    dec  = huffmandeco(comp, dict);
end

function [a, b] = h_huffman_rt_2out(seq, syms, probs)
    dict = huffmandict(syms, probs);
    comp = huffmanenco(seq, dict);
    [a, b] = huffmandeco(comp, dict);
end

function rec = h_dpcm_full_pipeline(train_sig)
    [pred, cb, part] = dpcmopt(train_sig, 2, 8);
    indx = dpcmenco(train_sig(1:40), cb, part, pred);
    rec  = dpcmdeco(indx, cb, pred);
end

function [b_pam, b_dpsk] = h_berawgn_pair(ebno)
    b_pam  = berawgn(ebno, 'pam', 4);
    b_dpsk = berawgn(ebno, 'dpsk', 4);
end

function inv = h_awgn_contract(mode)
    N = 4000;
    t = (0:N-1)' / N;
    switch mode
        case 'real_db'
            x = sqrt(2) * sin(2 * pi * 17 * t);
            y = awgn(x, 10);
            n = y - x;
            np_db = 10 * log10(mean(abs(n) .^ 2));
            inv = {class(y), size(y), isreal(y), abs(np_db - (-10.0)) < 0.35};
        case 'sigpow_db'
            x = 2 * sqrt(2) * cos(2 * pi * 23 * t);
            y = awgn(x, 10, 6.0206);
            n = y - x;
            np_db = 10 * log10(mean(abs(n) .^ 2));
            inv = {class(y), size(y), isreal(y), abs(np_db - (-3.9794)) < 0.35};
        case 'measured_cplx'
            x = sqrt(3) * exp(1i * 2 * pi * 13 * t);
            y = awgn(x, 10, 'measured');
            n = y - x;
            snr_meas = 10 * log10(mean(abs(x) .^ 2) / mean(abs(n) .^ 2));
            inv = {class(y), size(y), isreal(y), abs(snr_meas - 10.0) < 0.35};
        case 'linear_seed'
            x = 2 * ones(N, 1);
            y = awgn(x, 8, 4, 123, 'linear');
            n = y - x;
            inv = {class(y), size(y), isreal(y), abs(mean(n .^ 2) - 0.5) < 0.06};
        case 'single_cls'
            x = single(sqrt(2) * sin(2 * pi * 19 * t));
            y = awgn(x, 12, 'measured');
            n = double(y - x);
            snr_meas = 10 * log10(1.0 / mean(n .^ 2));
            inv = {class(y), size(y), isreal(y), abs(snr_meas - 12.0) < 0.35};
        otherwise
            error('unknown mode');
    end
end

function inv = h_wgn_contract(mode)
    switch mode
        case 'real_dbw'
            y = wgn(400, 10, 3.0);
            p_db = 10 * log10(mean(y(:) .^ 2));
            inv = {class(y), size(y), isreal(y), abs(p_db - 3.0) < 0.35};
        case 'imp50'
            y = wgn(400, 10, 0.0, 50);
            p_db = 10 * log10(mean(y(:) .^ 2) / 50);
            inv = {class(y), size(y), isreal(y), abs(p_db - 0.0) < 0.35};
        case 'dbm'
            y = wgn(400, 10, 30.0, 1, 'dBm');
            p_dbw = 10 * log10(mean(y(:) .^ 2));
            inv = {class(y), size(y), isreal(y), abs(p_dbw - 0.0) < 0.35};
        case 'cplx_seed'
            y = wgn(400, 10, 6.0, 1, 77, "dBW", "complex");
            p_dbw = 10 * log10(mean(abs(y(:)) .^ 2));
            inv = {class(y), size(y), isreal(y), abs(p_dbw - 6.0) < 0.35};
        case 'linear'
            y = wgn(400, 10, 2.5, 1, 'linear');
            p_db = 10 * log10(mean(y(:) .^ 2) / 2.5);
            inv = {class(y), size(y), isreal(y), abs(p_db) < 0.35};
        otherwise
            error('unknown mode');
    end
end

function inv = h_bsc_contract(p)
    bits = mod((1:4000)', 2);
    [y, err] = bsc(bits, p, 99);
    xor_ok = isequal(y, double(xor(bits ~= 0, err ~= 0)));
    bin_ok = all(y == 0 | y == 1) && all(err == 0 | err == 1);
    rate_ok = abs(mean(err) - p) < 0.04;
    inv = {class(y), size(y), xor_ok, bin_ok, rate_ok};
end

function inv = h_randsrc_contract(mode)
    switch mode
        case 'default_bip'
            y = randsrc(400, 10);
            in_set = all(y(:) == -1 | y(:) == 1);
            bal_ok = abs(mean(y(:))) < 0.08;
            inv = {class(y), size(y), in_set, bal_ok};
        case 'weighted_seed'
            y = randsrc(400, 10, [10, 20, 30; 0.2, 0.3, 0.5], 55);
            in_set = all(y(:) == 10 | y(:) == 20 | y(:) == 30);
            p30_ok = abs(mean(y(:) == 30) - 0.50) < 0.05;
            inv = {class(y), size(y), in_set, p30_ok};
        otherwise
            error('unknown mode');
    end
end

function inv = h_randerr_contract(mode)
    switch mode
        case 'sq_1arg'
            E = randerr(12);
            bin_ok = all(E(:) == 0 | E(:) == 1);
            row_ok = all(sum(E, 2) == 1);
            inv = {class(E), size(E), bin_ok, row_ok};
        case 'fixed_2'
            E = randerr(15, 8, 2);
            bin_ok = all(E(:) == 0 | E(:) == 1);
            row_ok = all(sum(E, 2) == 2);
            inv = {class(E), size(E), bin_ok, row_ok};
        case 'weighted_23'
            E = randerr(400, 8, [2, 3; 0.25, 0.75], 101);
            bin_ok = all(E(:) == 0 | E(:) == 1);
            rs = sum(E, 2);
            set_ok = all(rs == 2 | rs == 3);
            p3_ok  = abs(mean(rs == 3) - 0.75) < 0.07;
            inv = {class(E), size(E), bin_ok, set_ok, p3_ok};
        otherwise
            error('unknown mode');
    end
end
