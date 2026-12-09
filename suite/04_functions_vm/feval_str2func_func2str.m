% @tags: feval, str2func, func2str, function-handle, multi-output
% Dynamic invocation via `feval` (handles and char names), multi-output `feval`,
% `str2func` on builtin names and `@(...)` anonymous expressions, and `func2str`.

% 1) Single-output `feval` with function handle and char function name:
out_feval_sin   = feval(@sin, pi / 6);
out_feval_max   = feval('max', [3, 9, 2, 7]);
out_feval_hypot = feval('hypot', 3, 4);

% 2) Multi-output `feval` on builtin and local function handle:
[v_max, idx_max] = feval(@max, [4, 8, 1, 8]);
[s_loc, p_loc]   = feval(@local_sum_prod, 6, 7);
out_multi_feval  = [v_max, idx_max, s_loc, p_loc];

% 3) `str2func` for named function and anonymous expression string:
fh_hypot = str2func('hypot');
fh_anon  = str2func('@(x,y) x.^2 + y.^2');

out_str2func_named = fh_hypot(5, 12);
out_str2func_anon  = fh_anon([1, 3, 5], [2, 4, 12]);
out_feval_str2func = feval(fh_anon, 3, 4);

% 4) `func2str` round-trip on builtin, local, and compact anonymous handles:
fh_compact = @(x,y)x.^2+y.^2;
out_f2s_sin     = func2str(@sin);
out_f2s_hypot   = func2str(fh_hypot);
out_f2s_local   = func2str(@local_sum_prod);
out_f2s_compact = func2str(fh_compact);

function [s, p] = local_sum_prod(a, b)
    s = a + b;
    p = a * b;
end
