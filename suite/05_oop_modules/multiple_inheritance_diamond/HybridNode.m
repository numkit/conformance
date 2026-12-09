classdef HybridNode < TaggedBase & ScaledMixin
    properties
        Offset = 0
    end
    methods
        function obj = HybridNode(tag, initAcc, gain, offset)
            if nargin < 1
                tag = 'untagged';
            end
            if nargin < 2
                initAcc = 0;
            end
            if nargin < 3
                gain = 1.0;
            end
            obj@TaggedBase(tag, initAcc);
            obj@ScaledMixin(gain);
            if nargin >= 4
                obj.Offset = offset;
            end
        end

        function v = step(obj, delta)
            scaledDelta = step@ScaledMixin(obj, delta);
            obj.Acc = obj.Acc + scaledDelta + obj.Offset;
            v = obj.Acc;
        end

        function s = describe(obj)
            s = [describe@TaggedBase(obj), ':hybrid'];
        end
    end
end
