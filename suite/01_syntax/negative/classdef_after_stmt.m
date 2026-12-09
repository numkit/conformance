% @expect: parse-error
% @tags: parser, classdef, negative
% `classdef` is only legal as the leading construct of a file.

x = 42;
classdef IllegalMidScript
    properties
        Value = 1
    end
end
