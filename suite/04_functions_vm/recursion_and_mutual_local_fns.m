% @tags: recursion, mutual-recursion, local-functions, call-stack
% Deep call-frame isolation under recursive merge-sort, Ackermann recursion,
% memo-passing Fibonacci, and mutual recursion across sibling local functions.

% 1) Recursive merge-sort on vector with negatives and duplicates:
unsorted = [38, -5, 27, 43, 3, 9, 82, 10, -5, 0, 19];
out_mergesort = merge_sort_rec(unsorted);

% 2) Ackermann function exercising non-tail multi-branch recursion:
out_ack = [ack_rec(0, 5), ack_rec(1, 4), ack_rec(2, 3), ack_rec(3, 2), ack_rec(3, 3)];

% 3) Memo-passing Fibonacci (n = 20 -> 6765):
memo_init = -ones(1, 21);
[fib20, memo_done] = fib_memo_rec(20, memo_init);
out_fib20      = fib20;
out_fib_prefix = memo_done(1:10);

% 4) Mutual recursion `is_even_rec` <-> `is_odd_rec` across local functions:
even_flags = false(1, 10);
odd_flags  = false(1, 10);
for n = 0:9
    even_flags(n + 1) = is_even_rec(n);
    odd_flags(n + 1)  = is_odd_rec(n);
end
out_mutual_even = even_flags;
out_mutual_odd  = odd_flags;

function sorted = merge_sort_rec(arr)
    n = numel(arr);
    if n <= 1
        sorted = arr;
        return;
    end
    mid   = floor(n / 2);
    left  = merge_sort_rec(arr(1:mid));
    right = merge_sort_rec(arr(mid + 1:end));
    sorted = merge_halves(left, right);
end

function merged = merge_halves(a, b)
    na = numel(a);
    nb = numel(b);
    merged = zeros(1, na + nb);
    ia = 1;
    ib = 1;
    k  = 1;
    while ia <= na && ib <= nb
        if a(ia) <= b(ib)
            merged(k) = a(ia);
            ia = ia + 1;
        else
            merged(k) = b(ib);
            ib = ib + 1;
        end
        k = k + 1;
    end
    while ia <= na
        merged(k) = a(ia);
        ia = ia + 1;
        k  = k + 1;
    end
    while ib <= nb
        merged(k) = b(ib);
        ib = ib + 1;
        k  = k + 1;
    end
end

function v = ack_rec(m, n)
    if m == 0
        v = n + 1;
    elseif n == 0
        v = ack_rec(m - 1, 1);
    else
        v = ack_rec(m - 1, ack_rec(m, n - 1));
    end
end

function [val, memo] = fib_memo_rec(n, memo)
    if memo(n + 1) >= 0
        val = memo(n + 1);
        return;
    end
    if n <= 1
        val = n;
    else
        [v1, memo] = fib_memo_rec(n - 1, memo);
        [v2, memo] = fib_memo_rec(n - 2, memo);
        val = v1 + v2;
    end
    memo(n + 1) = val;
end

function tf = is_even_rec(n)
    if n == 0
        tf = true;
    else
        tf = is_odd_rec(n - 1);
    end
end

function tf = is_odd_rec(n)
    if n == 0
        tf = false;
    else
        tf = is_even_rec(n - 1);
    end
end
