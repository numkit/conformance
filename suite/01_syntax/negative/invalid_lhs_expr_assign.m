% @expect: parse-error
% @tags: parser, assignment, lvalue, negative
% Parenthesized expression on the LHS of assignment is invalid MATLAB syntax.

(a + b) = 5;
