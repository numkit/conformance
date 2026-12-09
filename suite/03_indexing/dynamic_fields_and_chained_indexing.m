% @tags: struct, dynamic-field, chained-indexing, cell, cow
% Dynamic field names `s.(expr)` combined with chained `()`, `{}`, and `.`
% reads, writes, dynamic field creation, CoW unsharing, and invalid field errors.

s = struct();
s.vec = [10, 20, 30, 40, 50];
s.f1  = {'head', [100, 200, 300], 'tail'};

% 1) Dynamic field + array slice read and write:
fn = 'vec';
out_dyn_slice_read = s.(fn)(2:4);
s.(fn)(2:3) = [22, 33];
out_dyn_slice_after = s.vec;

% 2) Computed expression field + cell brace + `end` indexing:
out_chain_end_read = s.(strcat('f', '1')){2}(end);
s.(strcat('f', '1')){2}(end - 1:end) = [222, 333];
out_chain_end_after = s.f1{2};

% 3) Dynamic field creation:
dyn = 'newly_added';
s.(dyn) = 42;
out_created_val = s.newly_added;
out_field_count = numel(fieldnames(s));

% 4) Deep struct -> cell -> struct-array -> dynamic field read/write + CoW check:
n1 = struct('w', [1, 2, 3], 'tag', 'a');
n2 = struct('w', [4, 5; 6, 7], 'tag', 'b');
root.layers = {struct('nodes', n1), struct('nodes', [n1, n2])};

snap = root;
wfield = 'w';
out_deep_read = root.layers{2}.nodes(2).(wfield)(2, end);

root.layers{2}.nodes(2).(wfield)(1, 2) = -99;
root.layers{2}.nodes(1).(strcat('t', 'ag')) = 'updated';

out_deep_mutated_w   = root.layers{2}.nodes(2).w;
out_deep_mutated_tag = root.layers{2}.nodes(1).tag;
out_snap_preserved_w = snap.layers{2}.nodes(2).w;
out_snap_preserved_t = snap.layers{2}.nodes(1).tag;

% 5) Invalid dynamic field names throw runtime error:
try
    s.('123invalid') = 1;
    out_err_bad_fieldname = false;
catch
    out_err_bad_fieldname = true;
end

try
    s.('') = 1;
    out_err_empty_fieldname = false;
catch
    out_err_empty_fieldname = true;
end
