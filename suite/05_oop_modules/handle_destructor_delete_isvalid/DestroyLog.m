classdef DestroyLog < handle
    % Mutable handle sink recording the exact order of TrackedResource delete() calls.
    properties
        Order = zeros(1, 0)
    end
    methods
        function recordDestroy(obj, id)
            obj.Order = [obj.Order, id];
        end
    end
end
