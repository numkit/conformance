classdef TempMonitor < handle
    % Handle publisher emitting Overheated events with TempAlertData payloads.
    properties
        Limit = 100
        Readings = zeros(1, 0)
        Alerts = zeros(0, 4)
    end
    events
        Overheated
    end
    methods
        function obj = TempMonitor(limit)
            if nargin >= 1
                obj.Limit = limit;
            end
        end

        function record(obj, c)
            obj.Readings = [obj.Readings, c];
            if c > obj.Limit
                notify(obj, 'Overheated', TempAlertData(c, obj.Limit));
            end
        end

        function appendAlert(obj, celsius, limit, eventNameOk, sourceMatch)
            obj.Alerts = [obj.Alerts; celsius, limit, double(eventNameOk), double(sourceMatch)];
        end
    end
end
