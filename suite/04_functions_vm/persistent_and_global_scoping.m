% @tags: persistent, global, scoping
% `persistent` initialization and cross-call survival, name isolation of
% identically-named `persistent count` variables across separate functions,
% `global` sharing across functions vs un-declared local shadowing, and cleanup.

% 1) Independent `persistent count` variables in two separate functions:
a1 = counter_alpha(5);      % 105
a2 = counter_alpha(10);     % 115
b1 = counter_beta(3);       % 1003
a3 = counter_alpha(-20);    % 95
b2 = counter_beta(7);       % 1010

out_persistent_seq = [a1, a2, b1, a3, b2];

% 2) Global variable shared across script and helper functions, but isolated
%    from a function that uses the same variable name locally without `global`:
global G_SHARED;
G_SHARED = [10, 20];

global_append_scaled(3);        % G_SHARED -> [10, 20, 60]
local_val = shadow_without_global();  % local G_SHARED = -999; must NOT touch global!
g_sum     = global_read_sum();  % 10 + 20 + 60 = 90

out_global_vec    = G_SHARED;
out_global_sum    = g_sum;
out_shadow_local  = local_val;

clear global G_SHARED;

function val = counter_alpha(delta)
    persistent count;
    if isempty(count)
        count = 100;
    end
    count = count + delta;
    val = count;
end

function val = counter_beta(delta)
    persistent count;
    if isempty(count)
        count = 1000;
    end
    count = count + delta;
    val = count;
end

function global_append_scaled(factor)
    global G_SHARED;
    G_SHARED = [G_SHARED, G_SHARED(end) * factor];
end

function s = global_read_sum()
    global G_SHARED;
    s = sum(G_SHARED);
end

function x = shadow_without_global()
    G_SHARED = -999;
    x = G_SHARED;
end
