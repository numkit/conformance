% @tags: control-flow, switch, while, for, break, continue, matrix-if
% Nested for/while with `continue` and `break` (inner-only break), `switch`
% on char/string/numeric/cell-cases/otherwise (no fallthrough), and MATLAB
% `if`/`while` matrix all-nonzero truthiness semantics.

% 1) Nested `for` + `while`: `break` exits only innermost loop, `continue` skips:
outer_trace = [];
for r = 1:4
    if r == 2
        continue;
    end
    c = 0;
    inner_sum = 0;
    while c < 10
        c = c + 1;
        if mod(c, 2) == 0
            continue;
        end
        if c > 5
            break;      % exits `while`, NOT outer `for`!
        end
        inner_sum = inner_sum + c;  % 1 + 3 + 5 = 9
    end
    outer_trace = [outer_trace, r * 100 + inner_sum]; %#ok<AGROW>
end
out_nested_loop_trace = outer_trace;    % [109, 309, 409]

% 2) `switch` on char, string, scalar numeric, cell multi-case, and otherwise:
tokens_char = {'alpha', 'yes', 'y', 'other', 'beta'};
char_codes  = zeros(1, numel(tokens_char));
for k = 1:numel(tokens_char)
    switch tokens_char{k}
        case 'alpha'
            char_codes(k) = 1;
        case {'yes', 'y', 'Y'}
            char_codes(k) = 2;
        case 'beta'
            char_codes(k) = 3;
        otherwise
            char_codes(k) = -1;
    end
end
out_switch_char = char_codes;

str_inputs = ["gamma", "delta", "unknown"];
str_codes  = zeros(1, numel(str_inputs));
for k = 1:numel(str_inputs)
    switch str_inputs(k)
        case "alpha"
            str_codes(k) = 10;
        case {"gamma", "delta"}
            str_codes(k) = 20;
        otherwise
            str_codes(k) = 99;
    end
end
out_switch_string = str_codes;

num_inputs = [-1, 2.5, 20, 77];
num_codes  = zeros(1, numel(num_inputs));
for k = 1:numel(num_inputs)
    switch num_inputs(k)
        case -1
            num_codes(k) = 100;
        case 2.5
            num_codes(k) = 200;
        case {10, 20, 30}
            num_codes(k) = 300;
    end
    % Note: no `otherwise` branch -> unmatched 77 leaves 0 untouched!
end
out_switch_num = num_codes;

% 3) Matrix condition in `if` and `while`: TRUE iff non-empty AND ALL elements nonzero!
if [1, 2; 3, 0]
    m_with_zero = 1;
else
    m_with_zero = 0;
end

if [1, 2; 3, -4]
    m_all_nz = 1;
else
    m_all_nz = 0;
end

if [true, true; true, false]
    m_bool_mixed = 1;
else
    m_bool_mixed = 0;
end

if []
    m_empty = 1;
else
    m_empty = 0;
end

out_if_matrix_rules = [m_with_zero, m_all_nz, m_bool_mixed, m_empty];

% `while` on matrix stops as soon as ANY element becomes 0:
w = [4, 2];
w_iters = 0;
while w
    w_iters = w_iters + 1;
    w = w - 1;
end
out_while_matrix = [w_iters, w];    % 2 iterations -> w == [2, 0]

% 4) `if NaN` and `if 1i` throw runtime error in MATLAB:
try
    if NaN
        x = 1; %#ok<NASGU>
    end
    out_err_if_nan = false;
catch
    out_err_if_nan = true;
end

try
    if 1 + 2i
        x = 1; %#ok<NASGU>
    end
    out_err_if_complex = false;
catch
    out_err_if_complex = true;
end
