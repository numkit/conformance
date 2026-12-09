classdef PairVal
    % Value class holding a pair of values for recursive isequal / isequaln tests.
    properties
        First = 0
        Second = 0
    end
    methods
        function obj = PairVal(first, second)
            if nargin >= 1
                obj.First = first;
            end
            if nargin >= 2
                obj.Second = second;
            end
        end
    end
end
