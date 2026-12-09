% @expect: parse-error
% @tags: parser, switch, case, otherwise, negative
% A `case` clause is illegal after the `otherwise` clause in a `switch` block.

x = 2;
switch x
    case 1
        y = 1;
    otherwise
        y = 2;
    case 2
        y = 3;
end
