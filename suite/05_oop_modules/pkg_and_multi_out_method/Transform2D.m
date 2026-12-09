classdef Transform2D
    properties
        Theta = 0
        Shift = [0, 0]
    end
    methods
        function obj = Transform2D(theta, shift)
            obj.Theta = theta;
            obj.Shift = shift;
        end
        function [x2, y2, mag] = apply(obj, x, y)
            [xr, yr] = geom.planar.rot2d(x, y, obj.Theta);
            x2 = xr + obj.Shift(1);
            y2 = yr + obj.Shift(2);
            mag = hypot(x2, y2);
        end
    end
end
