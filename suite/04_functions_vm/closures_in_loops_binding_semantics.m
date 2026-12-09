% @tags: closures, anonymous-functions, nested-functions, loops, scoping
% Contrasts anonymous handles created in a loop (`@(x) x + k`, each capturing
% its own value snapshot `1, 2, 3, 4` of iteration `k`) against nested-function
% handles created in the same loop (all sharing the single mutable lexical
% variable `k` and observing final `k == 4` and any subsequent mutations).

[out_anon_after_loop, out_nest_during_loop, out_nest_after_loop, ...
 out_anon_after_mut, out_nest_after_mut, out_factory_bound] = run_loop_closure_test();

function [anon_after, nest_during, nest_after, anon_mut, nest_mut, factory_vals] = run_loop_closure_test()
    f_anon      = cell(1, 4);
    f_nest      = cell(1, 4);
    f_factory   = cell(1, 4);
    nest_during = zeros(1, 4);

    for k = 1:4
        f_anon{k}      = @(x) x + k;
        f_nest{k}      = @add_shared_k;
        f_factory{k}   = make_isolated_adder(k);
        nest_during(k) = f_nest{k}(100);   % [101, 102, 103, 104]
    end

    % After `for k = 1:4`, `k == 4`:
    anon_after = [f_anon{1}(10), f_anon{2}(10), f_anon{3}(10), f_anon{4}(10)]; % [11, 12, 13, 14]
    nest_after = [f_nest{1}(10), f_nest{2}(10), f_nest{3}(10), f_nest{4}(10)]; % [14, 14, 14, 14]

    % Mutating `k` after the loop updates all nested handles sharing `k`,
    % while anonymous snapshots and factory-isolated nested closures stay fixed:
    k = 50;
    anon_mut     = [f_anon{1}(10), f_anon{2}(10), f_anon{3}(10), f_anon{4}(10)];             % [11, 12, 13, 14]
    nest_mut     = [f_nest{1}(10), f_nest{2}(10), f_nest{3}(10), f_nest{4}(10)];             % [60, 60, 60, 60]
    factory_vals = [f_factory{1}(10), f_factory{2}(10), f_factory{3}(10), f_factory{4}(10)]; % [11, 12, 13, 14]

    function y = add_shared_k(x)
        y = x + k;
    end
end

function fn = make_isolated_adder(captured_k)
    function y = inner_add(x)
        y = x + captured_k;
    end
    fn = @inner_add;
end
