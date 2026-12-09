% @tags: indexing, slice2d, vm-fastpath, aliasing, cow, complex, single
% White-box boundary for SLICE2D_BINOP_SET fast-path vs explicit-copy reference:
% column/row saxpy updates, self-aliasing slices, overlapping 2D sub-blocks,
% CoW shared snapshot preservation, complex slices, and single-precision slices.

% 1) Column update A(:, j) = A(:, j) - alpha * A(:, k) + self-aliasing j == k:
A0 = reshape(1:20, 4, 5) * 0.5;
A_fast = A0;
A_ref  = A0;

alpha = 1.75;
A_fast(:, 3) = A_fast(:, 3) - alpha * A_fast(:, 1);
t_col = A_ref(:, 3) - alpha * A_ref(:, 1);
A_ref(:, 3) = t_col;

% Self-aliased column read/write:
A_fast(:, 2) = A_fast(:, 2) - 0.25 * A_fast(:, 2);
t_self = A_ref(:, 2) - 0.25 * A_ref(:, 2);
A_ref(:, 2) = t_self;

out_col_fast = A_fast;
out_col_diff = max(abs(A_fast(:) - A_ref(:)));

% 2) Row update A(i, :) = A(i, :) + beta * B(m, :) and intra-matrix row update:
B = reshape(21:40, 4, 5) * 0.25;
beta = -2.5;
A_fast(2, :) = A_fast(2, :) + beta * B(4, :);
t_row1 = A_ref(2, :) + beta * B(4, :);
A_ref(2, :) = t_row1;

A_fast(4, :) = A_fast(4, :) + 0.5 * A_fast(2, :);
t_row2 = A_ref(4, :) + 0.5 * A_ref(2, :);
A_ref(4, :) = t_row2;

out_row_fast = A_fast;
out_row_diff = max(abs(A_fast(:) - A_ref(:)));

% 3) Overlapping multi-column and multi-row slices (must snapshot RHS before writing):
Ov = reshape(1:24, 4, 6);
Ov_ref = Ov;
Ov(:, 1:4) = Ov(:, 1:4) + 2 * Ov(:, 2:5);
rhs_ov1 = Ov_ref(:, 1:4) + 2 * Ov_ref(:, 2:5);
Ov_ref(:, 1:4) = rhs_ov1;

Ov(2:4, :) = Ov(2:4, :) - 0.5 * Ov(1:3, :);
rhs_ov2 = Ov_ref(2:4, :) - 0.5 * Ov_ref(1:3, :);
Ov_ref(2:4, :) = rhs_ov2;

% Reversed-stride overlapping block:
Ov(1:3, 5:-1:2) = Ov(1:3, 5:-1:2) + 3 * Ov(2:4, 2:5);
rhs_ov3 = Ov_ref(1:3, 5:-1:2) + 3 * Ov_ref(2:4, 2:5);
Ov_ref(1:3, 5:-1:2) = rhs_ov3;

out_overlap_mat  = Ov;
out_overlap_diff = max(abs(Ov(:) - Ov_ref(:)));

% 4) CoW alias check: live snapshot must not be mutated by SLICE2D_BINOP_SET:
cow_snap = Ov;
Ov(:, 2) = Ov(:, 2) + 100 * Ov(:, 1);
out_cow_snap_col2 = cow_snap(:, 2);
out_cow_live_col2 = Ov(:, 2);

% 5) Complex 2D slice binary ops + overlap:
C = complex(reshape(1:12, 3, 4), reshape(12:-1:1, 3, 4) * 0.5);
C_ref = C;
gamma = 1.5 - 2i;
C(:, 3) = C(:, 3) - gamma * C(:, 1);
t_c1 = C_ref(:, 3) - gamma * C_ref(:, 1);
C_ref(:, 3) = t_c1;

C(:, 1:3) = C(:, 1:3) + (0.5 + 1i) * C(:, 2:4);
t_c2 = C_ref(:, 1:3) + (0.5 + 1i) * C_ref(:, 2:4);
C_ref(:, 1:3) = t_c2;

out_cplx_mat  = C;
out_cplx_diff = max(abs(C(:) - C_ref(:)));

% 6) Single-precision 2D slice updates (must preserve `single` class):
S = single(reshape(1:15, 3, 5)) * single(0.5);
S_ref = S;
S(:, 4) = S(:, 4) - single(0.75) * S(:, 2);
t_s1 = S_ref(:, 4) - single(0.75) * S_ref(:, 2);
S_ref(:, 4) = t_s1;

S(1:2, 1:4) = S(1:2, 1:4) + single(1.25) * S(2:3, 2:5);
t_s2 = S_ref(1:2, 1:4) + single(1.25) * S_ref(2:3, 2:5);
S_ref(1:2, 1:4) = t_s2;

out_single_mat     = S;
out_single_is_sngl = isa(S, 'single');
out_single_diff    = double(max(abs(S(:) - S_ref(:))));
