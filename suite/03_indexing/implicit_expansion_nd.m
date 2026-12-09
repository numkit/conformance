% @tags: implicit-expansion, broadcasting, nd-array, empty-array
% R2016b+ implicit singleton expansion across 2D and 3D arithmetic, relational
% ops, elementwise builtins, 0-length empty dimension expansion, and errors.

% 1) 2D outer expansion (3x1) op (1x4) and matrix +/- vector:
col = [10; 20; 30];
row = [1, 2, 3, 4];
out_2d_add = col + row;
out_2d_rel = col >= (row * 7);

M = reshape(1:12, 3, 4);
out_2d_mat_centered = (M - row) .* col;

% 2) 3D mutual singleton expansion (2x1x3) .* (1x4x1) + (1x1x3):
A3 = reshape([1, 2, 3, 4, 5, 6], 2, 1, 3);
B3 = reshape([10, 20, 30, 40], 1, 4, 1);
C3 = reshape([-1, 0, 1], 1, 1, 3);
R3 = A3 .* B3 + C3;
out_3d_sz   = size(R3);          % [2, 4, 3]
out_3d_p1   = R3(:, :, 1);
out_3d_p2   = R3(:, :, 2);
out_3d_p3   = R3(:, :, 3);

% 3) Builtin two-argument elementwise functions with implicit expansion:
out_hypot_2d = hypot([3; 6], [4, 8]);
out_max_2d   = max([1; 5; 3], [4, 2]);
out_pow_2d   = ([2; 3]) .^ [0, 1, 2, 3];

% 4) Empty-dimension implicit expansion: (1x0) + (3x1) -> 3x0 empty!
e_2d = zeros(1, 0) + ones(3, 1);
e_3d = ones(2, 1, 3) .* zeros(1, 0, 1);
out_empty_2d_sz = size(e_2d);    % [3, 0]
out_empty_3d_sz = size(e_3d);    % [2, 0, 3]

% 5) Incompatible non-singleton dimensions throw runtime error:
try
    bad2d = ones(2, 3) + ones(4, 3); %#ok<NASGU>
    out_err_2d_mismatch = false;
catch
    out_err_2d_mismatch = true;
end

try
    bad3d = ones(2, 3, 2) .* ones(2, 3, 4); %#ok<NASGU>
    out_err_3d_mismatch = false;
catch
    out_err_3d_mismatch = true;
end
