% SPDX-License-Identifier: 0BSD
% @expect: ok
% @tags: sort, sortrows, issorted, issortedrows, complex, nan

% NaN placement in 'ascend' vs 'descend' and explicit 'MissingPlacement'
x_nan = [3.0, NaN, -1.5, 2.0, NaN, -4.0];
[out_asc, out_asc_idx] = sort(x_nan, 'ascend');
[out_desc, out_desc_idx] = sort(x_nan, 'descend');
out_miss_first = sort(x_nan, 'ascend', 'MissingPlacement', 'first');
out_miss_last_desc = sort(x_nan, 'descend', 'MissingPlacement', 'last');

% Complex sorting: abs(z) primary key, angle(z) tie-breaker on equal magnitudes
z = [1i, -1, -1i, 1, 2, -2i, 1 + 1i, 1 - 1i];
[out_cplx_sorted, out_cplx_idx] = sort(z);
out_cplx_desc = sort(z, 'descend');

% Multi-column sortrows with ascending col 1 and descending col 2
M = [2, 10, 1; ...
     1,  5, 9; ...
     2, 30, 4; ...
     1, 20, 2; ...
     2, 20, 7];
[out_sortrows_B, out_sortrows_idx] = sortrows(M, [1, -2]);

% Dimension-aware matrix sort and issorted / issortedrows predicates
A2 = [3, 1, 2; 1, 4, 0];
out_mat_dim1 = sort(A2, 1);
out_mat_dim2_desc = sort(A2, 2, 'descend');

out_issorted_asc = issorted([1, 2, 2, 5]);
out_issorted_strict = issorted([1, 2, 2, 5], 'strictascend');
out_issorted_desc = issorted([9, 4, -1], 'descend');
out_issorted_nan_asc = issorted(out_asc);
out_issortedrows_ok = issortedrows(out_sortrows_B, [1, -2]);
