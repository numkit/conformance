% @expect: parse-error
% @tags: parser, arguments, functions, negative
% An `arguments` validation block cannot appear after an executable statement.

y = bad_order(5);

function out = bad_order(x)
    z = 1;
    arguments
        x double
    end
    out = x + z;
end
