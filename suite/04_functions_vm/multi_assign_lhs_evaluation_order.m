% @tags: multi-assign, lhs-evaluation, deal, swap, struct, cell
% Multi-output LHS target assignment `[A(1), A(2), s.x] = fn()`, single-statement
% swaps via `deal`, cell/struct-array targets, repeated LHS slots, and dependent
% LHS subscript evaluation order.

% 1) Mixed array elements + struct field in one multi-assignment:
A = [0, 0, 99];
s = struct('x', -1, 'items', struct('v', {1, 2}));
[A(1), A(2), s.x] = three_outs(10);

out_mixed_arr   = A;
out_mixed_field = s.x;

% 2) Mixed cell braces + nested struct-array field:
C = {0, 0, 'keep'};
[C{1}, C{2}, s.items(2).v] = three_outs(100);

out_mixed_cell       = C;
out_mixed_nested_fld = [s.items(1).v, s.items(2).v];

% 3) Single-statement swaps via `deal`:
a = 11;
b = 22;
[a, b] = deal(b, a);
out_scalar_swap = [a, b];

v = [10, 20, 30, 40];
[v(1), v(4)] = deal(v(4), v(1));
out_vec_swap = v;

M = [1, 2, 3; 4, 5, 6; 7, 8, 9];
[M(1, 3), M(3, 1)] = deal(M(3, 1), M(1, 3));
out_mat_swap = M;

% 4) Repeated LHS element target (later output wins in left-to-right assignment):
u = [0, 0];
[u(1), u(2), u(1)] = three_outs(5);     % outputs 5, 15, 25 -> u == [25, 15]
out_repeated_lhs = u;

% 5) LHS subscript referencing a variable assigned by an earlier output slot:
idx = 1;
arr = [0, 0, 0, 0];
[idx, arr(idx)] = two_outs(3, 77);
out_dep_idx = idx;
out_dep_arr = arr;

function [o1, o2, o3] = three_outs(base)
    o1 = base;
    o2 = base + 10;
    o3 = base + 20;
end

function [first, second] = two_outs(a, b)
    first  = a;
    second = b;
end
