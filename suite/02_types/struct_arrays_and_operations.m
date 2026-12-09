% @tags: struct, struct-array, fieldnames, rmfield, orderfields, cell2struct
% Struct array construction via cell broadcasting, `0x0` structs with fields,
% field reflection/manipulation, and `struct2cell` / `cell2struct`.

% Cell argument `{10, 20; 30, 40}` sizes a 2x2 struct array; scalar `99` and
% double-wrapped cell `{{'x', 'y'}}` broadcast to every element:
S = struct('a', {10, 20; 30, 40}, 'b', 99, 'tag', {{'x', 'y'}});
out_struct_grid = S;

% Empty 0x0 struct array that still carries defined field names:
S_empty = struct('id', {}, 'val', {});
out_empty_struct = S_empty;
out_empty_fields = fieldnames(S_empty);

% Field query and manipulation builtins:
rec = struct('z', 300, 'a', 100, 'm', 200);
out_fieldnames = fieldnames(rec);
out_isfield    = [isfield(rec, 'a'), isfield(rec, 'missing'), isfield(rec, {'z', 'nope', 'm'})];
out_removed    = rmfield(rec, 'm');
out_ordered    = orderfields(rec);

% Conversions between structs and cells:
row_st = struct('k', {'p', 'q', 'r'}, 'v', {1, 2, 3});
out_s2c = struct2cell(row_st);

C = {101, 102, 103; 'first', 'second', 'third'};
out_c2s = cell2struct(C, {'code', 'label'}, 1);
