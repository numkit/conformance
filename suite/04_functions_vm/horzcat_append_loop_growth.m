% @tags: horzcat, vertcat, vm-fastpath, cow, loop-growth
% White-box boundary for HORZCAT_APPEND in-place buffer growth optimization:
% taking live snapshots mid-loop (`snap = acc`) at interior and power-of-2
% capacity points MUST trigger unsharing so later appends never corrupt `snap`.

% 1) Mid-loop snapshot at k == 15 (length 14) during 1..30 `acc = [acc, k*2]`:
acc = [];
for k = 1:30
    if k == 15
        snap15 = acc;
    end
    acc = [acc, k * 2]; %#ok<AGROW>
end

out_snap15_len  = numel(snap15);    % must be 14!
out_snap15_vals = snap15;           % 2:2:28
out_acc30_len   = numel(acc);       % 30
out_acc30_vals  = acc;              % 2:2:60

% 2) Multiple snapshots across power-of-2 capacity boundaries (4, 8, 16) & interior:
buf = [];
for k = 1:20
    if k == 5
        s_cap4 = buf;       % length 4
    elseif k == 8
        s_int7 = buf;       % length 7 (one slot left in cap 8!)
    elseif k == 9
        s_cap8 = buf;       % length 8
    elseif k == 17
        s_cap16 = buf;      % length 16
    end
    buf = [buf, k * 10 + 1]; %#ok<AGROW>
end

out_multi_snap_lens = [numel(s_cap4), numel(s_int7), numel(s_cap8), numel(s_cap16), numel(buf)];
out_s_int7          = s_int7;
out_s_cap8          = s_cap8;

% 3) Multi-element chunk append `acc = [acc, k, -k]` with snapshot:
chunks = [];
for k = 1:10
    if k == 6
        snap_chunks = chunks;
    end
    chunks = [chunks, k, -k]; %#ok<AGROW>
end
out_chunk_snap = snap_chunks;       % 10 elements (k = 1..5)
out_chunk_full = chunks;            % 20 elements (k = 1..10)

% 4) Column vertcat growth `col = [col; val]` and cell append `ce = [ce, {val}]`:
col = [];
ce  = {};
for k = 1:12
    if k == 7
        snap_col = col;
        snap_ce  = ce;
    end
    col = [col; k * 3]; %#ok<AGROW>
    ce  = [ce, {k * 5}]; %#ok<AGROW>
end

out_vert_snap = snap_col;           % 6x1 column
out_vert_full = col;                % 12x1 column
out_cell_snap = snap_ce;            % 1x6 cell
out_cell_full = ce;                 % 1x12 cell
