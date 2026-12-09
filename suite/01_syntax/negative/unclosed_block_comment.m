% @expect: parse-error
% @tags: lexer, comments, block-comments, negative
% Standalone `%{` block comment opener without a matching closing `%}`.

x = 1;
%{
y = 2;
z = x + y;
