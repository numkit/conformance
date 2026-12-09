% @expect: parse-error
% @tags: lexer, numeric-literals, hex, negative
% Invalid hexadecimal digit `G` in hex integer literal `0x1G`.

x = 0x1G;
