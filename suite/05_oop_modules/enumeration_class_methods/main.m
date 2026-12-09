% @tags: classdef, enumeration, switch, methods
% Enumeration class with constructor-initialized properties, methods,
% equality comparisons, and switch dispatch over enum instances.

levels = {SeverityLevel.Low, SeverityLevel.Medium, SeverityLevel.High, SeverityLevel.Critical};
n = numel(levels);

out_weights = zeros(1, n);
out_pages = false(1, n);
out_penalties = zeros(1, n);
out_switch_tier = zeros(1, n);
codes = repmat(' ', 1, n);

for k = 1:n
    lv = levels{k};
    out_weights(k) = lv.Weight;
    out_pages(k) = lv.requiresPage();
    out_penalties(k) = lv.computePenalty(4);
    codes(k) = lv.ShortCode;

    switch lv
        case SeverityLevel.Low
            out_switch_tier(k) = 100;
        case SeverityLevel.Medium
            out_switch_tier(k) = 200;
        case SeverityLevel.High
            out_switch_tier(k) = 300;
        case SeverityLevel.Critical
            out_switch_tier(k) = 900;
        otherwise
            out_switch_tier(k) = -1;
    end
end

out_codes = codes;
out_eq_checks = [ ...
    SeverityLevel.High == SeverityLevel.High, ...
    SeverityLevel.Low == SeverityLevel.Critical, ...
    SeverityLevel.Medium ~= SeverityLevel.High, ...
    SeverityLevel.Critical ~= SeverityLevel.Critical ...
];
