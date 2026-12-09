% @expect: parse-error
% @tags: lexer, parser, operators, negative
% Increment operator `++` (C/Octave) is a syntax error in MATLAB.

x = 1;
x++;
