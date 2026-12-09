classdef SubVal < BaseVal
    properties
        Bias = 0
    end
    methods
        function obj = SubVal(x, y, b)
            obj = obj@BaseVal(x, y);
            obj.Bias = b;
        end
        function obj = set.Bias(obj, v)
            obj.Bias = round(v * 2) / 2;
        end
        function obj = scale(obj, k)
            obj = scale@BaseVal(obj, k);
            obj.Bias = obj.Bias * k;
        end
    end
end
