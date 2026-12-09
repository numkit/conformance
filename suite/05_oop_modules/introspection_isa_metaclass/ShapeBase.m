classdef ShapeBase < handle
    properties
        Origin = [0, 0]
    end
    properties (Access = protected)
        InternalLayer = 1
    end
    methods
        function obj = ShapeBase(origin)
            if nargin >= 1
                obj.Origin = origin;
            end
        end

        function translate(obj, dx, dy)
            obj.Origin = obj.Origin + [dx, dy];
        end
    end
end
