% SPDX-License-Identifier: 0BSD
% @expect: ok
% @tags: regexprep, backreferences, string, cellstr

% Positional capture group backreferences ($2/$1) and named backreference
out_swap_ym = regexprep('2025-08, 2026-12', '(\d{4})-(\d{2})', '$2/$1');
out_named_ref = regexprep('x=10, y=20', '(?<k>[a-z]+)=(?<v>\d+)', '$<v>:$<k>');

% First-match-only replacement ('once') and case-insensitive replacement ('ignorecase')
out_once = regexprep('aa bb aa cc aa', 'aa', 'XX', 'once');
out_icase = regexprep('Foo foo FOO bar', 'foo', 'baz', 'ignorecase');

% Vectorized replacement over a 2D string array
sa = ["item_01", "ITEM_02"; "none", "Item_99"];
out_str_arr = regexprep(sa, 'item_(\d+)', '#$1', 'ignorecase');

% Vectorized replacement over a cell array of character vectors
cs = {'lead   mid   tail', 'one_token', 'a   b'};
out_cellstr = regexprep(cs, '\s+', '_');
