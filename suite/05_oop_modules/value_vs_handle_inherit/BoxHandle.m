classdef BoxHandle < handle
    properties
        Count = 0
    end
    methods
        function obj = BoxHandle(c)
            obj.Count = c;
        end
        function bump(obj, d)
            obj.Count = obj.Count + d;
        end
    end
end
