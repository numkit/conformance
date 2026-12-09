% @tags: lexer, parser, quotes, transpose, char, string, cell
% Single-quote vs transpose disambiguation, escaped quotes in char and string
% literals, horizontal concatenation, and transposed char columns.

out_cat_space = ['a' 'b'];
out_cat_comma = ['a','b'];

% Escaped single quote inside char vector (`'ab'cd'`, 1x5 char):
out_escaped_sq     = 'ab''cd';
out_escaped_sq_len = numel(out_escaped_sq);

% Trailing escaped quote `'ab'''` (1x3 char `ab'`) vs parenthesized transpose:
out_trailing_sq = 'ab''';
out_col_cat     = [('ab')' ('cd')'];   % 2x2 char: ['ac'; 'bd']

% Cell literal with whitespace separator and escaped single quote:
out_cell_quotes = { 'a''b' 'cd' };

% Double-quoted string array literal with escaped double quote `""`:
out_str_quotes = ["a""b" "c"];
