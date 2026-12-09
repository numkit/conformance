% @tags: cell, cell2mat, num2cell, mat2cell, cellfun
% Nested cell arrays, non-square empty cells, `cell2mat`, `num2cell` (element
% and dimensional slicing), `mat2cell`, and `cellfun`.

out_nested = {{10, 'ab'}, {[1, 2; 3, 4], true}; "hello", {}};

out_empty_20 = cell(2, 0);
out_empty_03 = cell(0, 3);

% `cell2mat` reassembles block-compatible numeric submatrices:
tiles = {[1, 2; 3, 4], [5; 6]; [7, 8], 9};
out_cell2mat = cell2mat(tiles);

% `num2cell` elementwise vs along a specified dimension:
M = reshape(1:6, 2, 3);
out_num2cell_all = num2cell(M);
out_num2cell_d1  = num2cell(M, 1); % 1x3 cell of 2x1 column vectors
out_num2cell_d2  = num2cell(M, 2); % 2x1 cell of 1x3 row vectors

% `mat2cell` uneven block partitioning:
B = reshape(1:12, 3, 4);
out_mat2cell = mat2cell(B, [1, 2], [3, 1]);

% `cellfun` with uniform scalar outputs vs non-uniform cell outputs:
words = {'alpha', 'be', 'gamma', 'delta'};
out_cf_uniform = cellfun(@numel, words);
out_cf_cell    = cellfun(@(w) upper(w(1:2)), words, 'UniformOutput', false);
