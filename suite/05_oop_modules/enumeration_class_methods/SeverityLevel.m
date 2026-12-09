classdef SeverityLevel
    % Enumeration class with immutable properties, constructor, and methods.
    properties (SetAccess = immutable)
        Weight
        ShortCode
    end
    enumeration
        Low      (1, 'L')
        Medium   (3, 'M')
        High     (7, 'H')
        Critical (15, 'C')
    end
    methods
        function obj = SeverityLevel(w, code)
            obj.Weight = w;
            obj.ShortCode = code;
        end

        function tf = requiresPage(obj)
            tf = obj.Weight >= 7;
        end

        function score = computePenalty(obj, count)
            score = count * obj.Weight;
        end
    end
end
