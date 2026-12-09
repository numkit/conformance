function [var_val, local_val] = precedence_driver(idx)
% Exercises MATLAB name resolution priority inside a function file:
%   1. Local workspace variable `helper_target` inside `local_var_scope`
%   2. Local function `helper_target` in `precedence_driver.m`
%   3. External file `helper_target.m` in the same directory
    var_val = local_var_scope(idx);
    local_val = helper_target(idx);
end

function r = local_var_scope(idx)
    helper_target = [11, 22, 33, 44, 55];
    r = helper_target(idx);
end

function y = helper_target(x)
    y = 200 + x;
end
