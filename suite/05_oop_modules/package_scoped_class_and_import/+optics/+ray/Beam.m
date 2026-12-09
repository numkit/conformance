classdef Beam
    properties
        WavelengthNm = 532
        AngleRad = 0
        PowerMw = 1.0
    end
    methods
        function obj = Beam(wl, ang, pwr)
            if nargin >= 1
                obj.WavelengthNm = wl;
            end
            if nargin >= 2
                obj.AngleRad = ang;
            end
            if nargin >= 3
                obj.PowerMw = pwr;
            end
        end

        function [b2, tir] = refractInto(obj, n1, n2)
            [ang2, tir] = optics.refract_snell(n1, n2, obj.AngleRad);
            if tir
                b2 = optics.ray.Beam(obj.WavelengthNm, -obj.AngleRad, obj.PowerMw);
            else
                b2 = optics.ray.Beam(obj.WavelengthNm, ang2, obj.PowerMw * 0.95);
            end
        end
    end
end
