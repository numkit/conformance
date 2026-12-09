% @tags: lexer, complex-literals, shadowing, imaginary-unit
% Numeric imaginary literals (`2i`, `2.5j`, `1e-3i`) always denote complex
% constants even when `i` and `j` are shadowed as ordinary variables.

out_pre_shadow = [1i, 2.5j, 1e-3i, 0.25j];

i = 10;
j = 20;

out_lit_post_shadow = [2i, 2.5j, 1e-3i, 0.5j, 3e2j];
out_var_exprs       = [i, j, 2 * i, 2.5 * j, i + j];
out_mixed_row       = [1, i, 2i, j, 3j, 1 + 2i, 1 + 2*i, j - 4j];

% Imaginary literal with exponent and unary negation:
out_neg_lit = [-4i, -1.5e1j, +2.25i];
out_zero_imag_val = 0i;
out_zero_imag_isreal = isreal(0i);
