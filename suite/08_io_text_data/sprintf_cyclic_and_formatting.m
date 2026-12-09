% SPDX-License-Identifier: 0BSD
% @expect: ok
% @tags: sprintf, formatting, cyclic, text

% Column-major cyclic format reuse across 2D numeric matrices
M1 = [1, 2; 3, 4];
out_cyc_single = sprintf('[%d]', M1);
out_cyc_pair = sprintf('%d:%d;', [10, 20; 30, 40]);
out_cyc_partial = sprintf('(%d,%d)', [1, 2, 3]);

% Width, precision, alignment, sign, zero-padding, radix, and literal percent
out_left_flt = sprintf('|%-8.2f|%-8.2f|', 12.345, -0.5);
out_sign_zpad = sprintf('%+06d/%+06d/% 05d', 42, -42, 7);
out_sci = sprintf('%.4e|%.4E', 0.00123456, -9876.5);
out_hex_oct_pct = sprintf('%x|%X|%o|100%%', 255, 255, 64);
out_compact_g = sprintf('%.4g|%.4g', 123.456, 0.0000123456);

% Dynamic width and precision via '*' and positional parameter specifiers
out_star_pos = sprintf('%*.*f', 7, 2, 3.14159);
out_star_left = sprintf('|%*.*f|', -8, 3, 2.5);
out_positional = sprintf('%2$s=%1$04d', 99, 'id');

% Multi-argument char/string and numeric vector interleaving
out_multi_interleave = sprintf('%s=[%d,%d];', 'A', [1, 2], 'B', [3, 4]);
out_char_seq = sprintf('%c-', 'XYZ');
out_str_kv = sprintf('%s:%d ', "k1", 10, "k2", 20);
