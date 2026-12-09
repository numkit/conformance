% @tags: sparse, accumulation, spfun, nonzeros, logical-sparse
% Sparse matrix construction with duplicate `(i, j)` summation, explicit zero
% dropping, sparse/full result-sparsity rules, `nnz`, `nonzeros`, and `spfun`.

% Duplicate (i, j) pairs accumulate by summation: (1,1)->10+25=35, (2,3)->4+6=10
ii = [1, 2, 1, 3, 2];
jj = [1, 3, 1, 2, 3];
vv = [10, 4, 25, -7, 6];
S = sparse(ii, jj, vv, 3, 4);

out_S_accum  = S;
out_nnz      = nnz(S);
out_nonzeros = nonzeros(S);

% Explicit zeros in value vector are pruned from stored nonzeros:
S_zero = sparse([1, 2, 3], [1, 2, 3], [5, 0, -2], 3, 3);
out_S_zero   = S_zero;
out_nnz_zero = nnz(S_zero);

% Sparsity propagation across +, .*, and *:
F = reshape(1:12, 3, 4);
add_res  = S + F;           % sparse + full -> full
emul_res = S .* F;          % sparse .* full -> sparse
B_full   = [1, 2; 0, 1; 3, -1; 2, 0];
mmul_sf  = S * B_full;      % sparse * full -> full
mmul_ss  = S * sparse(B_full); % sparse * sparse -> sparse

out_add_res          = add_res;
out_add_issparse     = issparse(add_res);
out_emul_res         = emul_res;
out_emul_issparse    = issparse(emul_res);
out_mmul_sf          = mmul_sf;
out_mmul_sf_issparse = issparse(mmul_sf);
out_mmul_ss          = mmul_ss;
out_mmul_ss_issparse = issparse(mmul_ss);

% `spfun` applies function only to stored nonzero entries:
out_spfun = spfun(@(x) x + 100, S);

% Logical sparse matrix:
SL = sparse([1, 3, 2, 3], [2, 1, 2, 3], [true, true, false, true], 3, 3);
out_logical_sparse = SL;
out_logical_nnz    = nnz(SL);
