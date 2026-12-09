% @expect: parse-error
% @tags: parser, if, negative
% Unclosed `if` block missing `end` is a syntax error in MATLAB.

x = 1;
if x > 0
    y = 2;
