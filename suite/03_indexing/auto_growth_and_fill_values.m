% @tags: indexing, auto-growth, fill-value, string, cell, struct, empty
% Out-of-bounds assignment growth and default fill values across numeric,
% logical, char, string (<missing>), cell ({[]}), struct ([] fields), and empty [].

% 1) Growing from [] (0x0 empty) vs 0x1 empty column:
u = [];
u(3) = 7;
out_from_empty_1d = u;           % 1x3 double [0, 0, 7]

v = [];
v(2, 3) = 5;
out_from_empty_2d = v;           % 2x3 double with 5 at (2,3), 0 elsewhere

col_empty = zeros(0, 1);
col_empty(3) = 9;
out_from_0x1_col = col_empty;    % 3x1 double [0; 0; 9]

% 2) Numeric growth preserves class and fills 0:
sng = single([2, 4]);
sng(5) = single(-3);
out_grow_single = sng;

i32 = int32([10; 20]);
i32(2, 3) = int32(77);
out_grow_int32 = i32;

% 3) Logical growth fills `false`:
lg = [true, true];
lg(5) = true;
out_grow_logical_1d = lg;

lg2 = true;
lg2(2, 3) = false;
out_grow_logical_2d = lg2;       % (1,1) true, all grown & (2,3) false

% 4) Char growth fills char(0) (NUL codepoint 0):
ch = 'ab';
ch(5) = 'z';
out_grow_char_codes = double(ch);
out_grow_char       = ch;

% 5) String array growth fills <missing>:
str = ["alpha", "beta"];
str(4) = "delta";
out_grow_string         = str;
out_grow_string_missing = ismissing(str);

str2 = "seed";
str2(2, 3) = "corner";
out_grow_string_2d_missing = ismissing(str2);

% 6) Cell array growth fills {[]}:
ce = {'first'};
ce{4} = 42;
out_grow_cell_1d       = ce;
out_grow_cell_2_empty  = isempty(ce{2}) && isa(ce{2}, 'double');

ce2 = {10};
ce2(2, 3) = {'end'};
out_grow_cell_2d = ce2;

% 7) Struct array growth fills [] (0x0 double) in every existing field:
st = struct('a', 10, 'b', 'hello');
st(3).a = 30;
out_grow_struct        = st;
out_struct_gap_empties = [isempty(st(2).a), isempty(st(2).b), isempty(st(3).b)];
