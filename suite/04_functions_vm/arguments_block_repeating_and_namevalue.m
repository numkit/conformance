% @tags: arguments, repeating, name-value, validation
% `arguments (Repeating)` scalar double collection and `opts.Field` Name-Value
% validation called via `'Name', Value`, `Name=Value`, defaults, and unknown-option
% rejection via `try/catch`.

% 1) `arguments (Repeating)` with 0, 1, and multiple mixed-type numeric inputs:
[tot0, cnt0, vec0] = collect_repeating();
[tot1, cnt1, ~]    = collect_repeating(7.5);
[tot4, cnt4, vec4] = collect_repeating(int16(10), 2.5, int32(-4), true);

out_rep_totals = [tot0, tot1, tot4];
out_rep_counts = [cnt0, cnt1, cnt4];
out_rep_vec0   = vec0;
out_rep_vec4   = vec4;

% Non-scalar passed to `(1,1) double` repeating argument is rejected:
rep_bad_caught = false;
try
    [~, ~, ~] = collect_repeating(1, [2, 3]);
catch ME1
    rep_bad_caught = isa(ME1, 'MException') && ~isempty(ME1.message);
end
out_rep_bad_caught = rep_bad_caught;

% 2) Name-Value `opts.Scale` and `opts.Bias` via defaults, `'Scale', 5`, and `Scale=5, Bias=-1`:
out_nv_default = scale_and_bias([1, 2, 3]);                       % [2, 4, 6]
out_nv_classic = scale_and_bias([1, 2, 3], 'Scale', 5);           % [5, 10, 15]
out_nv_equals  = scale_and_bias([1, 2, 3], Scale=5, Bias=-1);     % [4, 9, 14]
out_nv_reord   = scale_and_bias([2, 4], Bias=int16(10), Scale=3); % [16, 22]

% Unknown option names must be rejected under both call styles:
unknown_opt_caught = false;
try
    unused_nv = scale_and_bias([1, 2], Scale=3, UnknownOpt=99); %#ok<NASGU>
catch ME2
    unknown_opt_caught = isa(ME2, 'MException') && ~isempty(ME2.message);
end
out_unknown_opt_caught = unknown_opt_caught;

unknown_classic_caught = false;
try
    unused_nv2 = scale_and_bias([1, 2], 'BogusField', 12); %#ok<NASGU>
catch ME3
    unknown_classic_caught = isa(ME3, 'MException') && ~isempty(ME3.message);
end
out_unknown_classic_caught = unknown_classic_caught;

function [total, count, vec] = collect_repeating(x)
    arguments (Repeating)
        x (1,1) double
    end
    count = numel(x);
    vec = zeros(1, count);
    for k = 1:count
        vec(k) = x{k};
    end
    total = sum(vec);
end

function y = scale_and_bias(x, opts)
    arguments
        x double
        opts.Scale (1,1) double = 2
        opts.Bias (1,1) double = 0
    end
    y = x * opts.Scale + opts.Bias;
end
