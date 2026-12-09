% @tags: cow, aliasing, pass-by-value, function-args, slice2d
% Pass-by-value Copy-on-Write guarantees when passing the same variable
% multiple times `fn(A, A)` / `fn(M, M, M)` across vector, 2D slice-binop,
% and nested struct/cell mutations.

% 1) Same vector passed twice `mutate_first_arg(A, A)`:
A = [10, 20, 30, 40];
[x_val, y_val, x_vec, y_vec] = mutate_first_vec(A, A);

out_vec_seen_inside = [x_val, y_val];   % [999, 10]
out_vec_mutated_ret = x_vec;            % [999, 20, 30, 40]
out_vec_alias_ret   = y_vec;            % [10, 20, 30, 40]
out_vec_caller      = A;                % [10, 20, 30, 40]

% 2) Same 2D matrix passed 3 times with SLICE2D_BINOP_SET mutation on arg 1:
M = reshape(1:12, 3, 4);
[ma, mb, mc] = mutate_three_mats(M, M, M);

out_mat_a      = ma;
out_mat_b      = mb;
out_mat_c_same = isequal(mc, M);
out_mat_caller = M;

% 3) Deep nested struct-of-cells passed twice `mutate_deep_struct(S, S)`:
S = struct('name', 'orig', 'cells', {{[1, 2], [3, 4; 5, 6]}});
[sx, sy] = mutate_deep_struct(S, S);

out_deep_mutated = sx.cells{2};
out_deep_sibling = sy.cells{2};
out_deep_caller  = S.cells{2};
out_deep_names   = {sx.name, sy.name, S.name};

function [x1, y1, x, y] = mutate_first_vec(x, y)
    x(1) = 999;
    x1 = x(1);
    y1 = y(1);
end

function [a, b, c] = mutate_three_mats(a, b, c)
    a(:, 2) = a(:, 2) + 100 * a(:, 1);
    b(3, 4) = -777;
end

function [sx, sy] = mutate_deep_struct(sx, sy)
    sx.cells{2}(1, 2) = 555;
    sx.name = 'changed';
end
