% @tags: indexing, end, nested-indexing, cell, struct, nd-array
% `end` binding inside nested and multi-dimensional expressions, cell braces,
% struct-array field chains, and folded ND subscripts.

% 1) `end` in multi-dim matrix with nested array lookup using different `end` targets:
A = reshape(1:30, 5, 6);        % A(1,1) == 1, A(2,1) == 2
out_mat_expr = A(end - A(1, 1), floor(end / 2):end);   % A(4, 3:6)

u   = 100:100:700;              % length 7 -> outer `end` == 7
idx = [3, 5, 2];                % length 3 -> inner `end` == 3 -> idx(3) == 2
out_nested_diff_end = u(end - idx(end));               % u(7 - 2) == 500

v = [10, 2, 30, 40, 1];
out_nested_same_end = v(end - v(end));                 % v(5 - 1) == 40

% 2) `end` in 1-subscript linear vs 2-subscript folded vs 3-subscript 3D access:
B = reshape(1:24, 2, 3, 4);
out_3d_lin_end  = B(end - 3:end);        % end == 24 -> [21, 22, 23, 24]
out_3d_fold_end = B(2, end - 2:end);     % folded 2nd dim end == 12 -> B(2, 10:12)
out_3d_full_end = squeeze(B(end, end - 1:end, end))';  % B(2, 2:3, 4)

% 3) Chained cell `{end}` and array `(end)` with distinct lengths:
C = {[1, 2], [10, 20, 30, 40], [100, 200, 300]};
out_cell_chain_1 = C{end}(end - 1:end);      % [200, 300]
out_cell_chain_2 = C{end - 1}(2:end - 1);    % [20, 30]

% 4) Chained struct-array `S(end).vals(2:end)`:
S(1).vals = [5, 6];
S(2).vals = [10, 20, 30, 40, 50];
out_struct_chain = S(end).vals(2:end);       % [20, 30, 40, 50]

% 5) LHS assignment using `end` across dimensions and nested index reads:
A(end - 1, end - A(2, 1):end) = [-10, -20, -30];   % row 4, cols 4:6
S(end).vals(end - 1:end) = [444, 555];
out_lhs_mat    = A(4, :);
out_lhs_struct = S(2).vals;
