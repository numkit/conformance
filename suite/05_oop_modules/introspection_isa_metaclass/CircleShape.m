classdef CircleShape < ShapeBase
    properties
        Radius = 1.0
    end
    methods
        function obj = CircleShape(radius, origin)
            if nargin < 2
                origin = [0, 0];
            end
            obj@ShapeBase(origin);
            if nargin >= 1
                obj.Radius = radius;
            end
        end

        function a = area(obj)
            a = pi * (obj.Radius ^ 2);
        end

        function p = circumference(obj)
            p = 2 * pi * obj.Radius;
        end
    end
end
