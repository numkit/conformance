% SPDX-License-Identifier: 0BSD
% @expect: ok
% @tags: find, nnz, nonzeros, sparse, empty-shapes

A = [0, 5, 0, -2; ...
     3, 0, 7,  0; ...
     0, 0, 0,  9];

% Linear index find, bounded k with 'first' and 'last', and [r, c, v] outputs
out_find_all = find(A);
out_find_first3 = find(A, 3, 'first');
out_find_last2 = find(A, 2, 'last');
[out_sub_r, out_sub_c, out_sub_v] = find(A, 3, 'first');

% Row-vector vs column-vector orientation rules of find
rv = [0, 10, 0, -20, 30];
out_row_idx = find(rv);
[out_row_r, out_row_c, out_row_v] = find(rv);
out_col_idx = find(rv.');

% Sparse matrix [r, c, v] = find(S) in column-major order
S = sparse([1, 3, 2, 4], [2, 1, 4, 2], [10.5, -2.0, 7.25, 4.0], 4, 5);
[out_sp_r, out_sp_c, out_sp_v] = find(S);
out_sp_last2 = find(S, 2, 'last');

% Empty and all-zero orientation invariants
out_find_empty = find([]);
out_find_zeros_mat = find(zeros(2, 3));
out_find_zeros_row = find(zeros(1, 4));

% nnz and nonzeros (nonzeros always produces a column vector)
out_nnz_dense = nnz(A);
out_nnz_sparse = nnz(S);
out_nonzeros_dense = nonzeros(A);
out_nonzeros_row = nonzeros(rv);
out_nonzeros_sparse = nonzeros(S);
