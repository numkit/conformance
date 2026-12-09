% SPDX-License-Identifier: 0BSD
% @expect: ok
% @tags: accumarray, findgroups, splitapply, sparse, grouping

% 1D accumarray with default @sum and custom @max reducer + fill value
subs = [1; 4; 1; 3; 4];
vals = [10.5; -2.0; 3.5; 8.0; -1.25];
out_acc_1d = accumarray(subs, vals);
out_acc_max = accumarray(subs, vals, [5, 1], @max, -Inf);
out_acc_count = accumarray(subs, 1, [5, 1]);

% 2D subscript accumarray into explicit [3, 4] shape
r = [1; 3; 1; 2; 3];
c = [2; 4; 2; 1; 4];
v2 = [5.0; 10.0; 15.0; -3.0; 2.5];
out_acc_2d = accumarray([r, c], v2, [3, 4]);

% Sparse accumarray output
out_acc_sp = accumarray([1; 50], [3.5; 7.25], [60, 1], @sum, 0, true);
out_acc_sp_issparse = issparse(out_acc_sp);

% findgroups and splitapply aggregation (including NaN group exclusion)
keys = [20; 10; 20; 30; 10; 20];
gvals = [1.0; 2.0; 3.0; 4.0; 5.0; 6.0];
[G, id] = findgroups(keys);
out_fg_G = G;
out_fg_id = id;
out_split_sum = splitapply(@sum, gvals, G);
out_split_max = splitapply(@max, gvals, G);

keys_nan = [2; NaN; 1; 2; 1];
vals_nan = [10.0; 999.0; 30.0; 40.0; 50.0];
[G_nan, id_nan] = findgroups(keys_nan);
out_fg_nan_G = G_nan;
out_fg_nan_id = id_nan;
out_split_nan_sum = splitapply(@sum, vals_nan, G_nan);
