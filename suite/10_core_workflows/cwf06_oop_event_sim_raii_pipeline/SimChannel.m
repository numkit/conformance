classdef SimChannel < handle
    properties (Constant)
        PROTOCOL_VER = 3
    end
    properties
        Id
        Buffer
        ClosedCount = 0
    end
    methods
        function obj = SimChannel(id)
            if nargin == 0
                id = 0;
            end
            obj.Id = id;
            obj.Buffer = [];
        end
        function push(obj, val)
            obj.Buffer = [obj.Buffer, val];
        end
        function markClosed(obj)
            obj.ClosedCount = obj.ClosedCount + 1;
        end
    end
    methods (Static)
        function arr = createPair(id1, id2)
            arr = [SimChannel(id1), SimChannel(id2)];
        end
    end
end
