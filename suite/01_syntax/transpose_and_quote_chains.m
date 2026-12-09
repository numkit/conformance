% @tags: lexer, parser, transpose, conjugate-transpose, cells
% Conjugate transpose `'`, non-conjugate transpose `.'`, chained transposes
% (`A''`, `(A')'`), and transposing cell arrays of character vectors.

R = [1, 2, 3; 4, 5, 6];
out_real_t     = R';
out_real_dot_t = R.';
out_real_dbl_t = R'';
out_real_par_t = (R')';

C = [1 + 2i, 3 - 4i, -5i; 6 + 0i, -7 + 8i, 9 - 1i];
out_cplx_conj_t    = C';
out_cplx_nonconj_t = C.';
out_cplx_dbl_t     = C'';
out_cplx_mix_t1    = (C').';   % conj(C)
out_cplx_mix_t2    = (C.')';   % conj(C)

% Transposing a cell array permutes the cell container, leaving inner chars intact:
row_cells = {'ab', 'cde', 'f'};
out_cell_col = row_cells';

grid_cells = {'r1c1', 'r1c2'; 'r2c1', 'r2c2'};
out_cell_grid_t = grid_cells';
out_cell_elem_sz = [size(out_cell_col{1}), size(out_cell_col{2})];
