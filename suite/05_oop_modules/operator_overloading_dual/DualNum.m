classdef DualNum
    % Clean-room forward-mode automatic differentiation dual number (0BSD).
    properties
        Val = 0
        Dot = 0
    end
    methods
        function obj = DualNum(val, dot)
            if nargin >= 1
                obj.Val = val;
            end
            if nargin >= 2
                obj.Dot = dot;
            end
        end

        function r = uminus(a)
            r = DualNum(-a.Val, -a.Dot);
        end

        function r = plus(a, b)
            if ~isa(a, 'DualNum')
                a = DualNum(a, 0);
            end
            if ~isa(b, 'DualNum')
                b = DualNum(b, 0);
            end
            r = DualNum(a.Val + b.Val, a.Dot + b.Dot);
        end

        function r = minus(a, b)
            if ~isa(a, 'DualNum')
                a = DualNum(a, 0);
            end
            if ~isa(b, 'DualNum')
                b = DualNum(b, 0);
            end
            r = DualNum(a.Val - b.Val, a.Dot - b.Dot);
        end

        function r = mtimes(a, b)
            if ~isa(a, 'DualNum')
                a = DualNum(a, 0);
            end
            if ~isa(b, 'DualNum')
                b = DualNum(b, 0);
            end
            r = DualNum(a.Val * b.Val, a.Dot * b.Val + a.Val * b.Dot);
        end

        function r = mrdivide(a, b)
            if ~isa(a, 'DualNum')
                a = DualNum(a, 0);
            end
            if ~isa(b, 'DualNum')
                b = DualNum(b, 0);
            end
            denom = b.Val * b.Val;
            r = DualNum(a.Val / b.Val, (a.Dot * b.Val - a.Val * b.Dot) / denom);
        end

        function r = mpower(a, b)
            if ~isa(a, 'DualNum')
                a = DualNum(a, 0);
            end
            if ~isa(b, 'DualNum')
                b = DualNum(b, 0);
            end
            if b.Dot == 0
                if b.Val == 0
                    r = DualNum(1, 0);
                else
                    v = a.Val ^ b.Val;
                    d = b.Val * (a.Val ^ (b.Val - 1)) * a.Dot;
                    r = DualNum(v, d);
                end
            else
                v = a.Val ^ b.Val;
                d = v * (b.Dot * log(a.Val) + b.Val * a.Dot / a.Val);
                r = DualNum(v, d);
            end
        end

        function tf = eq(a, b)
            if ~isa(a, 'DualNum')
                a = DualNum(a, 0);
            end
            if ~isa(b, 'DualNum')
                b = DualNum(b, 0);
            end
            tf = (a.Val == b.Val);
        end

        function tf = lt(a, b)
            if ~isa(a, 'DualNum')
                a = DualNum(a, 0);
            end
            if ~isa(b, 'DualNum')
                b = DualNum(b, 0);
            end
            tf = (a.Val < b.Val);
        end
    end
end
