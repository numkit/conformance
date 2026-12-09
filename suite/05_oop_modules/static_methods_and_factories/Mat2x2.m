classdef Mat2x2
    properties
        A = 1
        B = 0
        C = 0
        D = 1
    end
    methods
        function obj = Mat2x2(a, b, c, d)
            if nargin == 4
                obj.A = a;
                obj.B = b;
                obj.C = c;
                obj.D = d;
            end
        end

        function d = det(obj)
            d = obj.A * obj.D - obj.B * obj.C;
        end

        function t = trace(obj)
            t = obj.A + obj.D;
        end

        function r = mul(obj, other)
            r = Mat2x2( ...
                obj.A * other.A + obj.B * other.C, ...
                obj.A * other.B + obj.B * other.D, ...
                obj.C * other.A + obj.D * other.C, ...
                obj.C * other.B + obj.D * other.D ...
            );
        end

        function M = toMatrix(obj)
            M = [obj.A, obj.B; obj.C, obj.D];
        end
    end
    methods (Static)
        function m = identity(varargin)
            m = Mat2x2(1, 0, 0, 1);
        end

        function m = rotation(theta)
            c = cos(theta);
            s = sin(theta);
            m = Mat2x2(c, -s, s, c);
        end

        function m = scaling(sx, sy)
            m = Mat2x2(sx, 0, 0, sy);
        end
    end
end
