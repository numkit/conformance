classdef TaggedBase < handle
    properties
        Tag = 'untagged'
        Acc = 0
    end
    methods
        function obj = TaggedBase(tag, initAcc)
            if nargin >= 1
                obj.Tag = tag;
            end
            if nargin >= 2
                obj.Acc = initAcc;
            end
        end

        function s = describe(obj)
            s = ['[', obj.Tag, ']'];
        end

        function resetAcc(obj)
            obj.Acc = 0;
        end
    end
end
