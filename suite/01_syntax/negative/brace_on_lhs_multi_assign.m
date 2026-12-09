% @expect: parse-error
% @tags: parser, assignment, multi-assign, negative
% Multi-output LHS assignment missing a valid RHS expression is a syntax error.

[a, b] = ;
