% @tags: short-circuit, logical-ops, if-condition, empty-condition
% Scalar `&&` / `||` short-circuiting (guarding OOB indexing and side effects),
% `if []` / `while []` empty-is-false semantics, MATLAB's legacy `if A & B`
% condition short-circuiting vs eager `x = A & B` expression evaluation,
% and non-scalar operand errors on `&&` / `||`.

% 1) `&&` and `||` short-circuit guarding out-of-bounds indexing and throwing calls:
v = [10, -5, 30];
idx_oob = 9;
idx_neg = 0;
idx_ok  = 3;

out_guard_and_oob = (idx_oob <= numel(v)) && (v(idx_oob) > 0);
out_guard_and_ok  = (idx_ok <= numel(v)) && (v(idx_ok) > 0);
out_guard_or_neg  = (idx_neg < 1) || (v(idx_neg) > 0);
out_guard_boom_1  = false && must_not_execute();
out_guard_boom_2  = true || must_not_execute();

% 2) Exact RHS evaluation count in `&&` / `||` vs eager `&` / `|` in expressions:
track_eval(-1); % reset counter to 0
r1 = false && track_eval(true);
r2 = true  || track_eval(false);
cnt_after_short = track_eval(-2);   % must be 0!

r3 = true  && track_eval(true);
r4 = false || track_eval(false);
cnt_after_taken = track_eval(-2);   % must be 2!

% In an ordinary assignment expression, elementwise `&` and `|` do NOT short-circuit:
r5 = false & track_eval(true);
r6 = true  | track_eval(false);
cnt_after_eager = track_eval(-2);   % must be 4!

out_eval_results = [r1, r2, r3, r4, r5, r6];
out_eval_counts  = [cnt_after_short, cnt_after_taken, cnt_after_eager];

% 3) Inside `if` and `while` conditions directly, MATLAB short-circuits `&` and `|`:
if [1, 0] & must_not_execute() %#ok<AND2>
    if_and_sc = 1;
else
    if_and_sc = 0;
end

if [1, 2] | must_not_execute() %#ok<OR2>
    if_or_sc = 1;
else
    if_or_sc = 0;
end

% `if []` takes `else` cleanly and `while []` executes 0 times:
if []
    empty_if_branch = 1;
else
    empty_if_branch = 2;
end

w_runs = 0;
while []
    w_runs = w_runs + 1;
end

out_if_special = [if_and_sc, if_or_sc, empty_if_branch, w_runs];

% 4) Non-scalar or empty operands to `&&` / `||` throw runtime error:
try
    bad_empty = ([] && true); %#ok<NASGU>
    out_err_empty_sc = false;
catch
    out_err_empty_sc = true;
end

try
    bad_vec = ([true, true] || false); %#ok<NASGU>
    out_err_vec_sc = false;
catch
    out_err_vec_sc = true;
end

function tf = must_not_execute()
    error('NumKit:ShortCircuitBroken', 'RHS should never have been evaluated');
    tf = true; %#ok<UNRCH>
end

function out = track_eval(arg)
    persistent calls;
    if isempty(calls)
        calls = 0;
    end
    if isnumeric(arg) && arg == -1
        calls = 0;
        out = 0;
        return;
    elseif isnumeric(arg) && arg == -2
        out = calls;
        return;
    end
    calls = calls + 1;
    out = logical(arg);
end
