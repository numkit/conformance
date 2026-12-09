classdef TrackedResource < handle
    % Handle object implementing delete(obj) to log deterministic destruction order.
    properties
        Id = 0
        Payload = 0
        Logger = []
    end
    methods
        function obj = TrackedResource(id, payload, logger)
            if nargin >= 1
                obj.Id = id;
            end
            if nargin >= 2
                obj.Payload = payload;
            end
            if nargin >= 3
                obj.Logger = logger;
            end
        end

        function delete(obj)
            if ~isempty(obj.Logger) && isvalid(obj.Logger)
                obj.Logger.recordDestroy(obj.Id);
            end
        end
    end
end
