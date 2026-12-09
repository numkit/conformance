% @tags: cow, struct, cell, compound-lvalue, aliasing
% White-box boundary for LVAL_UNSHARE_FIELD / LVAL_UNSHARE_CELL:
% deep mutation `s(i).a{j}.b(r,c) = val` when unshared (refCount==1) vs
% shared with a live alias (refCount>1), plus self-referencing RHS.

s(1).a = {struct('b', [1 2; 3 4]), struct('b', 10)};
s(2).a = {struct('b', [5 6]), struct('b', [7 8; 9 10])};

% 1) Unshared in-place deep update (refCount == 1):
s(2).a{2}.b(1, 2) = 88;

% 2) Shared update: create live copy `snap`, then mutate `s` deeply:
snap = s;
s(1).a{1}.b(2, 1) = 333;
s(2).a{2}.b(2, 2) = s(2).a{2}.b(1, 2) + 12; % RHS reads same container!

out_snap_intact_1 = snap(1).a{1}.b;   % must still have 3 at (2,1), NOT 333
out_snap_intact_2 = snap(2).a{2}.b;   % must have 88 at (1,2) and 10 at (2,2)
out_mutated_1     = s(1).a{1}.b;      % has 333 at (2,1)
out_mutated_2     = s(2).a{2}.b;      % has 88 at (1,2) and 100 at (2,2)
