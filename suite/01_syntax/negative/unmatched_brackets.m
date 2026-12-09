% @expect: parse-error
% @tags: parser, delimiters, brackets, negative
% Mismatched matrix `[` and closing parenthesis `)` is a syntax error.

A = [1, 2; 3, 4);
