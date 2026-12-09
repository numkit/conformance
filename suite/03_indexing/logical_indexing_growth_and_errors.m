% @tags: logical-indexing, auto-growth, mask, error-handling
% Logical indexing edge cases: scalar vs vector RHS, masks shorter than target,
% masks longer than target (trailing false vs trailing true growth on LHS),
% and runtime errors on non-logical 0 index or RHS count mismatch.

% 1) Scalar broadcast vs exact-count vector assignment (row or col RHS):
A = [10, 20, 30, 40, 50];
mask = [true, false, true, false, true];
A(mask) = -1;
out_scalar_fill = A;

A(mask) = [100; 300; 500];  % column RHS into row logical selection
out_vec_fill = A;

% 2) Logical mask SHORTER than target array:
v = [10, 20, 30, 40, 50];
out_short_mask_read = v([true, false, true]);   % [10, 30]
v([false, true]) = 222;
out_short_mask_write = v;                       % [10, 222, 30, 40, 50]

% 3) Logical mask LONGER than target array with trailing `false` (no growth, no error):
w = [10, 20, 30];
out_long_false_read = w([true, false, true, false, false]);
w([false, true, false, false, false]) = 88;
out_long_false_write = w;                       % stays 1x3 [10, 88, 30]

% 4) Logical mask LONGER than target array with trailing `true`:
%    - RHS read throws out-of-bounds error
%    - LHS write grows array and zero-fills intermediate gap!
try
    bad_read = w([false, false, false, true]); %#ok<NASGU>
    out_err_long_true_read = false;
catch
    out_err_long_true_read = true;
end

g = [10, 20];
g([false, false, false, false, true]) = 99;
out_long_true_grow = g;                         % 1x5 [10, 20, 0, 0, 99]

% 5) Non-logical numeric [0, 1] index and count mismatch errors:
try
    bad_idx = w([0, 1]); %#ok<NASGU>
    out_err_numeric_zero_idx = false;
catch
    out_err_numeric_zero_idx = true;
end

try
    w([true, false, true]) = [1, 2, 3];
    out_err_rhs_count_mismatch = false;
catch
    out_err_rhs_count_mismatch = true;
end
