% @tags: indexing, linear, nd-array, end, logical-mask
% Linear indexing on 2D/3D arrays, `end` arithmetic, and logical mask orientation.

A = reshape(1:12, 3, 4);
out_lin_vec  = A([2, 5, 11]);           % 1x3 row
out_lin_col  = A([2; 5; 11]);           % 3x1 col
out_end_rev  = A(end:-1:1, 2:2:end);    % 3x2

B = reshape(1:24, 2, 3, 4);
out_3d_slice = reshape(B(2, end:-1:1, 2:3), 1, []);
out_3d_2idx  = B(1, 5:8);               % trailing dims folded in 2-subscript access!

% Logical indexing orientation rules:
row_v = 10:10:50;
out_mask_row = row_v(row_v > 25);       % row in + row mask -> 1x3 row
out_mask_mat = A(mod(A, 5) == 0);       % 2D matrix -> column vector!
