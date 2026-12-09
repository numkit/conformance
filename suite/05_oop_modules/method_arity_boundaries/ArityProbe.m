classdef ArityProbe < handle
    % White-box arity probe exercising VM CALL_METHOD / CALL_METHOD_MULTI
    % across 0, 1, 4, 6, 14, 15, and 16 input/output nibble boundaries.
    properties
        Base = 1
        PingCount = 0
    end
    methods
        function obj = ArityProbe(base)
            if nargin >= 1
                obj.Base = base;
            end
        end

        function pingZero(obj)
            obj.PingCount = obj.PingCount + 1;
        end

        function y = scaleOne(obj, x)
            y = obj.Base * x + obj.PingCount;
        end

        function [y1, y2, y3, y4] = mix5to4(obj, a, b, c, d, e)
            y1 = a + b + obj.Base;
            y2 = c - d;
            y3 = d * e;
            y4 = a + b + c + d + e;
        end

        function [o1, o2, o3, o4, o5, o6] = split6(obj, x)
            b = obj.Base;
            o1 = x + 1 * b;
            o2 = x + 2 * b;
            o3 = x + 3 * b;
            o4 = x + 4 * b;
            o5 = x + 5 * b;
            o6 = x + 6 * b;
        end

        function s = weighted14(obj, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14)
            s = obj.Base + ( ...
                1*a1 + 2*a2 + 3*a3 + 4*a4 + 5*a5 + 6*a6 + 7*a7 + ...
                8*a8 + 9*a9 + 10*a10 + 11*a11 + 12*a12 + 13*a13 + 14*a14 ...
            );
        end

        function s = weighted15(obj, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15)
            s = obj.Base + ( ...
                1*a1 + 2*a2 + 3*a3 + 4*a4 + 5*a5 + 6*a6 + 7*a7 + ...
                8*a8 + 9*a9 + 10*a10 + 11*a11 + 12*a12 + 13*a13 + 14*a14 + 15*a15 ...
            );
        end

        function s = sumMany(obj, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16)
            s = obj.Base + ( ...
                1*a1 + 2*a2 + 3*a3 + 4*a4 + 5*a5 + 6*a6 + 7*a7 + 8*a8 + ...
                9*a9 + 10*a10 + 11*a11 + 12*a12 + 13*a13 + 14*a14 + 15*a15 + 16*a16 ...
            );
        end

        function [u1, u2, u3, u4, u5, u6, u7, u8, u9, u10, u11, u12, u13, u14, u15] = fanout15(obj, seed)
            k = obj.Base + seed;
            u1 = 1 * k;   u2 = 2 * k;   u3 = 3 * k;   u4 = 4 * k;   u5 = 5 * k;
            u6 = 6 * k;   u7 = 7 * k;   u8 = 8 * k;   u9 = 9 * k;   u10 = 10 * k;
            u11 = 11 * k; u12 = 12 * k; u13 = 13 * k; u14 = 14 * k; u15 = 15 * k;
        end

        function [v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16] = fanout16(obj, seed)
            k = obj.Base + seed;
            v1 = 1 * k;   v2 = 2 * k;   v3 = 3 * k;   v4 = 4 * k;
            v5 = 5 * k;   v6 = 6 * k;   v7 = 7 * k;   v8 = 8 * k;
            v9 = 9 * k;   v10 = 10 * k; v11 = 11 * k; v12 = 12 * k;
            v13 = 13 * k; v14 = 14 * k; v15 = 15 * k; v16 = 16 * k;
        end
    end
end
