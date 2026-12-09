% @tags: eval, evalin, assignin, workspace, caller-scope
% Dynamic evaluation via `eval` in local function scope, cross-frame caller
% mutation/inspection via `assignin('caller', ...)` + `evalin('caller', ...)`,
% and runtime error capture from invalid `eval` expressions.

% 1) `eval` expression and statement mutation inside local function workspace:
[out_local_eval_y, out_local_eval_expr] = run_local_eval(6);

% 2) Subfunction reading & mutating its caller function's workspace:
[out_caller_before, out_caller_after, out_evalin_calc] = caller_driver(15);

% 3) Error inside `eval` propagates cleanly to enclosing `try/catch`:
try
    eval('nonexistent_var_xyz_123 + 1;');
    out_err_eval = false;
catch
    out_err_eval = true;
end

function [y_out, z_out] = run_local_eval(x_in)
    vec = [10, 20, 30]; %#ok<NASGU>
    y_mut = 0; %#ok<NASGU>
    eval('y_mut = x_in * 4 + vec(2);');
    y_out = y_mut;
    z_out = eval('y_mut + vec(3) - x_in');
end

function [before_v, after_v, calc_v] = caller_driver(seed)
    dyn_v = seed;
    bias  = 7; %#ok<NASGU>
    [before_v, calc_v] = mutating_subfn();
    after_v = dyn_v;
end

function [old_val, doubled_plus_bias] = mutating_subfn()
    old_val = evalin('caller', 'dyn_v');
    assignin('caller', 'dyn_v', 123);
    doubled_plus_bias = evalin('caller', 'dyn_v * 2 + bias');
end
