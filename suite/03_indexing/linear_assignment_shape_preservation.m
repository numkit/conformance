% @tags: linear-indexing, shape-preservation, colon-assign, scalar-expansion
% Shape preservation under `A(:) = ...` and vector linear assignment `A(idx) = vec`,
% RHS vector orientation invariance, scalar expansion, and shape mismatch errors.

% 1) `A(:) = rhs` preserves 3D target shape regardless of RHS shape (if numel matches):
A = zeros(2, 3, 2);
A(:) = 1:numel(A);
out_colon_from_row_sz = size(A);
out_colon_from_row_p2 = A(:, :, 2);

A(:) = reshape(101:112, 4, 3);
out_colon_from_mat_sz = size(A);
out_colon_from_mat_p1 = A(:, :, 1);

% 2) Linear index vector assignment ignores row/col orientation of 1D RHS vector:
A([2, 5, 9]) = [200; 500; 900];        % 1x3 index, 3x1 column RHS
A([1; 7; 12]) = [-10, -70, -120];      % 3x1 index, 1x3 row RHS
out_lin_vec_sz = size(A);
out_lin_vec_p1 = A(:, :, 1);
out_lin_vec_p2 = A(:, :, 2);

% 3) Scalar expansion into 2D sub-block, full colon `A(:)`, and empty slice no-op:
M = reshape(1:12, 4, 3);
M(2:4, 1:2) = 7;
M([], 1:2)  = 999;                     % empty LHS slice -> no-op
out_subblock_scalar = M;

B = ones(2, 2, 2);
B(:) = -5;
out_colon_scalar_sz   = size(B);
out_colon_scalar_vals = reshape(B, 1, []);

% 4) Non-vector 2D matrix RHS assigned to linear vector index throws mismatch error:
try
    A([1, 2, 3, 4]) = [11, 22; 33, 44];
    out_err_mat_to_vec_idx = false;
catch
    out_err_mat_to_vec_idx = true;
end
