% @tags: parser, name-value, function-call, varargin, r2021a
% MATLAB R2021a+ `Name=Value` call syntax lowering to `'Name', Value` comma-
% separated argument pairs for `varargin` functions.

[res_eq, raw_eq]     = eval_nv(10, Scale=3, Offset=-2, Mode="fast");
[res_trad, raw_trad] = eval_nv(10, 'Scale', 3, 'Offset', -2, 'Mode', "fast");

out_res_eq          = res_eq;
out_raw_eq          = raw_eq;
out_first_key_class = class(raw_eq{1});
out_matches_classic = isequal(res_eq, res_trad) && isequal(raw_eq, raw_trad);

% Whitespace around `=` and compound RHS expressions in `Name=Value` arguments:
[res_expr, raw_expr] = eval_nv(5, Offset = 2 * 4 - 1, Scale = 1 + 3, Mode = "accurate");
out_res_expr = res_expr;
out_raw_expr = raw_expr;

% Pure `Name=Value` call with zero leading positional arguments:
out_zero_pos = pack_pairs(Alpha=10, Beta=[1, 2, 3], Flag=true);

function [score, captured] = eval_nv(x, varargin)
    captured = varargin;
    scale  = 1;
    offset = 0;
    bonus  = 0;
    for k = 1:2:numel(varargin)
        key = varargin{k};
        val = varargin{k + 1};
        if strcmp(key, 'Scale')
            scale = val;
        elseif strcmp(key, 'Offset')
            offset = val;
        elseif strcmp(key, 'Mode')
            if val == "fast"
                bonus = 100;
            else
                bonus = 200;
            end
        end
    end
    score = x * scale + offset + bonus;
end

function cells = pack_pairs(varargin)
    cells = varargin;
end
