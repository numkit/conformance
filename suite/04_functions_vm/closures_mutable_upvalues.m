% @tags: closures, nested-functions, upvalues
% Multiple nested closures sharing and mutating outer lexical variables,
% across independent factory invocations.

[incA, mulA, getA] = make_acc(10);
[incB, mulB, getB] = make_acc(100);

incA(5);          % A -> 15
mulA(2);          % A -> 30
incB(-20);        % B -> 80
incA(getB() / 8); % A -> 40

out_a = getA();
out_b = getB();

function [inc_fn, mul_fn, get_fn] = make_acc(seed)
    state = seed;
    calls = 0;

    function y = do_inc(delta)
        state = state + delta;
        calls = calls + 1;
        y = state;
    end

    function y = do_mul(factor)
        state = state * factor;
        calls = calls + 1;
        y = state;
    end

    function info = do_get()
        info = state + 0.01 * calls;
    end

    inc_fn = @do_inc;
    mul_fn = @do_mul;
    get_fn = @do_get;
end
