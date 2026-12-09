% @tags: indexing, deletion, orientation
% Element and slice deletion (`= []`) orientation invariants.

r = [10, 20, 30, 40, 50];
r([2, 4]) = [];
out_row_del = r;              % stays 1x3 row

c = [10; 20; 30; 40; 50];
c([2, 4]) = [];
out_col_del = c;              % stays 3x1 column!

M = reshape(1:12, 3, 4);
M(:, 2) = [];
out_mat_coldel = M;           % 3x3

M2 = reshape(1:6, 2, 3);
M2(3) = [];
out_mat_lindel = M2;          % linear deletion on 2D collapses to 1x5 row!
