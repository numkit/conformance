classdef L2WeightedMetric < AbstractMetric
    % Concrete weighted Euclidean metric implementing AbstractMetric.
    properties
        Dim = 0
        Weights = []
    end
    methods
        function obj = L2WeightedMetric(weights)
            if nargin >= 1
                w = weights(:)';
                obj.Weights = w;
                obj.Dim = numel(w);
            end
        end

        function d = compute(obj, u, v)
            if ~obj.sameSize(u, v)
                error('L2WeightedMetric:DimensionMismatch', 'Inputs must match metric dimension.');
            end
            dv = u(:)' - v(:)';
            d = sqrt(sum(obj.Weights .* (dv .^ 2)));
        end
    end
end
