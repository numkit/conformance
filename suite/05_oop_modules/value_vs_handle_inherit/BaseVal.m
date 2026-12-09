classdef BaseVal
    properties
        X = 0
        Y = 0
    end
    properties (Dependent)
        NormSq
    end
    methods
        function obj = BaseVal(x, y)
            if nargin > 0
                obj.X = x;
                obj.Y = y;
            end
        end
        function val = get.NormSq(obj)
            val = obj.X^2 + obj.Y^2;
        end
        function obj = scale(obj, k)
            obj.X = obj.X * k;
            obj.Y = obj.Y * k;
        end
    end
end
