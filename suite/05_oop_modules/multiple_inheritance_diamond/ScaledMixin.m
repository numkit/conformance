classdef ScaledMixin < handle
    properties
        Gain = 1.0
    end
    methods
        function obj = ScaledMixin(gain)
            if nargin >= 1
                obj.Gain = gain;
            end
        end

        function v = step(obj, delta)
            v = obj.Gain * delta;
        end
    end
end
