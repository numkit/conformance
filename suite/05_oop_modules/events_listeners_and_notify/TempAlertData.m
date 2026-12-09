classdef (ConstructOnLoad) TempAlertData < event.EventData
    % Custom event payload carrying measured temperature and threshold limit.
    properties
        Celsius = 0
        Limit = 0
    end
    methods
        function data = TempAlertData(celsius, limit)
            if nargin >= 1
                data.Celsius = celsius;
            end
            if nargin >= 2
                data.Limit = limit;
            end
        end
    end
end
