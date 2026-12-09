classdef AbstractMetric
    % Abstract metric base defining an abstract property, abstract method, and sealed helper.
    properties (Abstract)
        Dim
    end
    methods (Abstract)
        d = compute(obj, u, v)
    end
    methods (Sealed)
        function ok = sameSize(obj, u, v)
            ok = isequal(size(u), size(v)) && (numel(u) == obj.Dim);
        end
    end
end
