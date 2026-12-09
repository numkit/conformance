classdef PerfHandleCounter < handle
    properties
        Acc = 0.0
    end
    methods
        function obj = PerfHandleCounter(seed)
            if nargin > 0
                obj.Acc = seed;
            end
        end
        function step(obj, k)
            obj.Acc = obj.Acc * 0.999 + 0.01 * mod(k, 13);
        end
    end
end
