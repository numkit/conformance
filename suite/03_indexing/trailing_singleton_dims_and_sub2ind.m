% @tags: trailing-singletons, ndims, size, sub2ind, ind2sub, folded-indexing
% Trailing singleton dimension stripping, multi-dim `size` / `ndims` queries,
% `sub2ind` & `ind2sub` 3D round-trip, and 2-subscript folded access on 3D arrays.

% 1) Trailing singleton dimensions are stripped down to 2D minimum:
Z_231  = ones(2, 3, 1);
Z_2311 = ones(2, 3, 1, 1);
Z_2131 = ones(2, 1, 3, 1);
Z_11   = ones(1, 1);

out_sz_231   = [size(Z_231), ndims(Z_231)];     % [2, 3, 2]
out_sz_2311  = [size(Z_2311), ndims(Z_2311)];   % [2, 3, 2]
out_sz_2131  = [size(Z_2131), ndims(Z_2131)];   % [2, 1, 3, 3]
out_sz_11    = [size(Z_11), ndims(Z_11)];       % [1, 1, 2]

% 2) Explicit dimension queries on 3D array (including dims > ndims -> 1):
A = reshape(1:24, 2, 3, 4);
[d1, d2, d3]    = size(A, 1, 2, 3);
sz_vec          = size(A, [1, 3, 5]);
[fold1, fold2]  = size(A);      % 2-output size() on 3D folds dims 2..3 -> [2, 12]!
[p1, p2, p3, p4] = size(A);     % 4-output size() pads trailing dim with 1!

out_size_queries = [d1, d2, d3, sz_vec, fold1, fold2, p1, p2, p3, p4];

% 3) sub2ind and ind2sub 3D round-trip:
rows  = [1, 2, 1, 2];
cols  = [1, 3, 2, 2];
pages = [1, 1, 3, 4];
lin_idx = sub2ind(size(A), rows, cols, pages);
[rr, cc, pp] = ind2sub(size(A), lin_idx);

out_sub2ind       = lin_idx;
out_ind2sub_match = isequal([rr; cc; pp], [rows; cols; pages]);

% 2-output ind2sub on 3D size folds trailing dimensions:
[r2, c2] = ind2sub(size(A), 16);
out_ind2sub_folded = [r2, c2];

% 4) 2-subscript read & write on 3D array folds dims 2..3, plus extra trailing 1s:
out_fold_read_scalar = A(2, 5);         % page 2, col 2, row 2 -> 10
out_fold_read_slice  = A(1, 9:12);      % row 1 across cols 9..12

A(2, 11) = 999;                         % writes (2, 2, 4) while keeping 2x3x4 shape
out_fold_write_sz  = size(A);
out_fold_write_val = A(2, 2, 4);
out_trailing_ones  = A(2, 2, 4, 1, 1);  % trailing 1 subscripts are valid on any ND array
