% @tags: for-loop, vm-fastpath, range
% White-box boundary for FOR_INIT_RANGE (`for x = a:s:b`) vs FOR_INIT
% (`r = a:s:b; for x = r`), loop-variable body mutation, and matrix column iteration.

% 1) Fractional step equivalence:
acc_fast = [];
for x = 0.1:0.3:1.0
    acc_fast = [acc_fast, x]; %#ok<AGROW>
end
r_frac = 0.1:0.3:1.0;
acc_slow = [];
for x = r_frac
    acc_slow = [acc_slow, x]; %#ok<AGROW>
end
out_frac_diff = max(abs(acc_fast - acc_slow));
out_frac_vals = acc_fast;

% 2) Negative step + overwriting loop variable inside body:
visited = [];
for k = 7:-2:1
    visited = [visited, k]; %#ok<AGROW>
    k = 999; %#ok<FXSET> % must NOT corrupt loop iterator state!
end
out_neg_mut = visited;

% 3) Empty range (body executes 0 times):
runs_empty = 0;
for k = 5:1
    runs_empty = runs_empty + 1;
end
out_empty_runs = runs_empty;

% 4) Iterating over a 2D matrix yields each column (2x1) per step:
M = reshape(1:6, 2, 3);
col_sums = [];
for col = M
    col_sums = [col_sums, size(col, 1) * 100 + sum(col)]; %#ok<AGROW>
end
out_mat_cols = col_sums;
