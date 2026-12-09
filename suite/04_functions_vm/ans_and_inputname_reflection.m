% @tags: ans, inputname, reflection, multi-output
% Automatic `ans` binding on bare expressions and 0-LHS calls to multi-output
% functions, workspace isolation of `ans` across callee frames, and `inputname`
% variable-name reflection vs arithmetic, literal, and indexed expressions.

% 1) Bare expression sets `ans == 42`:
ans = -1; %#ok<NOANS>
7 * 6; %#ok<VUNUS>
out_ans_expr = ans; % 42

% Assigned call must NOT overwrite `ans`:
[p1, p2] = two_outs(3);
out_assigned_pair      = [p1, p2]; % [30, 300]
out_ans_after_assigned = ans;      % still 42

% Zero-output function (even with its own bare expression inside) has an
% isolated local workspace and must NOT clobber caller `ans`:
no_outputs_fn(99);
out_ans_after_void_fn = ans;       % still 42

% 2) Multi-output function called with 0 LHS outputs sets `ans` to 1st output:
two_outs(5);
out_ans_multi_zero_lhs = ans;      % 50

% 3) `inputname(1)` / `inputname(2)` reflection:
alpha_var = [10, 20, 30];
beta_var  = 7;
cell_box  = {alpha_var};
st_box    = struct('val', 99);

% Simple variable arguments return their exact identifier names:
[out_in_vars_1, out_in_vars_2] = inspect_two_names(alpha_var, beta_var);

% Expressions (`alpha_var + 1`) and literals (`42`) return empty 0x0 char `''`:
[out_in_expr_1, out_in_lit_2] = inspect_two_names(alpha_var + 1, 42);

% Indexed arguments (`alpha_var(1)`, `cell_box{1}`, `st_box.val`) return `''`:
[out_in_paren_1, out_in_brace_2] = inspect_two_names(alpha_var(1), cell_box{1});
[out_in_dot_1, out_in_var_2]     = inspect_two_names(st_box.val, alpha_var);

% Unpassed declared 3rd argument (`nargin == 2 < 3`) returns `''`,
% while `inputname(4)` beyond declared arg count throws an error:
[out_in_unpassed_3, out_err_oob_argnum] = inspect_third_name(alpha_var, beta_var);

out_empty_char_checks = [ ...
    ischar(out_in_expr_1)  && isequal(size(out_in_expr_1),  [0, 0]), ...
    ischar(out_in_lit_2)   && isequal(size(out_in_lit_2),   [0, 0]), ...
    ischar(out_in_paren_1) && isequal(size(out_in_paren_1), [0, 0]), ...
    ischar(out_in_brace_2) && isequal(size(out_in_brace_2), [0, 0]), ...
    ischar(out_in_dot_1)   && isequal(size(out_in_dot_1),   [0, 0]), ...
    ischar(out_in_unpassed_3) && isequal(size(out_in_unpassed_3), [0, 0])];

function [first_val, second_val] = two_outs(v)
    first_val  = v * 10;
    second_val = v * 100;
end

function no_outputs_fn(x)
    x + 1000; %#ok<VUNUS>
end

function [n1, n2] = inspect_two_names(a, b) %#ok<INUSD>
    n1 = inputname(1);
    n2 = inputname(2);
end

function [n3, threw_oob] = inspect_third_name(a, b, c) %#ok<INUSD>
    try
        n3 = inputname(3);
    catch
        n3 = '';
    end
    try
        bad = inputname(4); %#ok<NASGU>
        threw_oob = false;
    catch
        threw_oob = true;
    end
end
