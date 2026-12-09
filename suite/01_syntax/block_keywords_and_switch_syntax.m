% @tags: parser, control-flow, if, switch, case
% Block keywords (`if`/`elseif`/`else`/`end`, `switch`/`case`/`otherwise`)
% including cell-array switch cases, string/char switch cases, and matrix `if`.

% Standard `if` / `elseif` / `else`:
vals = [-5, 0, 7, 25];
buckets = zeros(1, numel(vals));
for idx = 1:numel(vals)
    v = vals(idx);
    if v < 0
        buckets(idx) = -1;
    elseif v == 0
        buckets(idx) = 0;
    elseif v < 10
        buckets(idx) = 1;
    else
        buckets(idx) = 2;
    end
end
out_buckets = buckets;

% In MATLAB, `if A` requires A to be non-empty with ALL elements nonzero:
if [1, 2; 3, 4]
    out_if_all_nz = true;
else
    out_if_all_nz = false;
end

if [1, 0; 3, 4]
    out_if_has_zero = true;
else
    out_if_has_zero = false;
end

% Nested single-line `if`:
flag = true;
if flag, if 2 > 1, out_nested_1line = 11; else, out_nested_1line = 22; end, else, out_nested_1line = 33; end

% `switch` with cell-array multi-value cases and no fall-through:
codes = [1, 2, 5, 9, 3];
mapped = zeros(1, numel(codes));
for idx = 1:numel(codes)
    switch codes(idx)
        case {1, 3}
            mapped(idx) = 100;
        case 2
            mapped(idx) = 200;
        case {4, 5, 6}
            mapped(idx) = 300;
        otherwise
            mapped(idx) = -1;
    end
end
out_switch_num = mapped;

% `switch` on character vectors:
modes = {'fast', 'strict', 'safe', 'unknown'};
mode_ids = zeros(1, numel(modes));
for idx = 1:numel(modes)
    switch modes{idx}
        case 'fast'
            mode_ids(idx) = 1;
        case {'safe', 'strict'}
            mode_ids(idx) = 2;
        otherwise
            mode_ids(idx) = 0;
    end
end
out_switch_char = mode_ids;
