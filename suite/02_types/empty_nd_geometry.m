% @tags: empty, nd-array, reductions, shape
% Non-trivial empty shapes (0x0, 0x3, 3x0, 2x0x4) across matrix multiply,
% reductions, logical predicates, and concatenation.

e00 = zeros(0, 0);
e03 = zeros(0, 3);
e30 = zeros(3, 0);
e204 = zeros(2, 0, 4);

% Inner-dimension-zero matrix product yields a 3x4 matrix of zeros:
out_matmul_30_04 = e30 * zeros(0, 4);
out_matmul_03_30 = e03 * e30; % 0x0!

out_sum_03_d1 = sum(e03, 1);  % 1x3 zeros
out_sum_03_d2 = sum(e03, 2);  % 0x1 empty
out_prod_03   = prod(e03, 1); % 1x3 ones

out_any_03 = any(e03, 1);     % 1x3 logical false
out_all_03 = all(e03, 1);     % 1x3 logical true

out_cat_h = [e30, ones(3, 2)];      % 3x2 ones
out_cat_v = [e03; 7 * ones(2, 3)];  % 2x3 sevens
out_nd_sz = size(sum(e204, 2));     % [2, 1, 4]
