% @expect: parse-error
% @tags: parser, end, negative
% Stray `end` token without an enclosing control block or function is invalid.

x = 1;
end
