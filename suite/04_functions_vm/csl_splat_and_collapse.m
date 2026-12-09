% @tags: csl, varargin, function-handle, cell, struct
% White-box boundary for CSL / COLLAPSE / CALL_FLATTEN* / CALL_INDIRECT_FLATTEN /
% CELL_APPEND_FLATTEN / HORZCAT_APPEND_CSL across 0, 1, and N elements.

args = {10, 20, 30};
fh = @sum_and_count;

idx_empty = 1:0;
idx_one   = 2;
idx_many  = [1, 3];

% Direct call + indirect handle multi-output call with dynamic CSL splat:
[s0, n0] = sum_and_count(args{idx_empty});
[s1, n1] = fh(args{idx_one});
[s2, n2] = fh(5, args{idx_many}, 100);

out_calls = [s0, n0, s1, n1, s2, n2];

% Cell builder flattening `{1, args{idx}, 99}` for 0, 1, and 2 items:
c0 = {1, args{idx_empty}, 99};
c1 = {1, args{idx_one}, 99};
c2 = {1, args{idx_many}, 99};
out_cells = [cell2mat(c0), -1, cell2mat(c1), -1, cell2mat(c2)];

% Struct-array field CSL expansion `[st.v]`:
st = struct('v', {3, [4, 5], 6});
out_struct_csl = [st.v];

function [total, cnt] = sum_and_count(varargin)
    cnt = nargin;
    total = 0;
    for k = 1:cnt
        total = total + varargin{k};
    end
end
