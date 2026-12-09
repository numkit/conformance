classdef SensorSample
    properties
        Channel = 0
        Reading = 0.0
        Label = 'empty'
    end
    methods
        function obj = SensorSample(ch, rd, lbl)
            if nargin > 0
                obj.Channel = ch;
                obj.Reading = rd;
                if nargin >= 3
                    obj.Label = lbl;
                else
                    obj.Label = 'auto';
                end
            end
        end

        function s = totalReading(objs)
            s = sum([objs.Reading]);
        end

        function objs = calibrate(objs, scale, bias)
            for k = 1:numel(objs)
                objs(k).Reading = objs(k).Reading * scale + bias;
            end
        end
    end
end
