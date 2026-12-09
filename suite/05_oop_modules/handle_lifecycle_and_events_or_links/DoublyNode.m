classdef DoublyNode < handle
    properties
        Id = 0
        Payload = 0
        Prev = []
        Next = []
    end
    methods
        function obj = DoublyNode(id, payload)
            if nargin >= 1
                obj.Id = id;
            end
            if nargin >= 2
                obj.Payload = payload;
            end
        end

        function insertAfter(obj, newNode)
            oldNext = obj.Next;
            newNode.Prev = obj;
            newNode.Next = oldNext;
            obj.Next = newNode;
            if ~isempty(oldNext)
                oldNext.Prev = newNode;
            end
        end

        function detach(obj)
            p = obj.Prev;
            n = obj.Next;
            if ~isempty(p)
                p.Next = n;
            end
            if ~isempty(n)
                n.Prev = p;
            end
            obj.Prev = [];
            obj.Next = [];
        end

        function bumpPayload(obj, delta)
            obj.Payload = obj.Payload + delta;
        end

        function [ids, vals] = walkForward(obj, maxSteps)
            ids = zeros(1, maxSteps);
            vals = zeros(1, maxSteps);
            cur = obj;
            cnt = 0;
            while ~isempty(cur) && cnt < maxSteps
                cnt = cnt + 1;
                ids(cnt) = cur.Id;
                vals(cnt) = cur.Payload;
                cur = cur.Next;
            end
            ids = ids(1:cnt);
            vals = vals(1:cnt);
        end

        function [ids, vals] = walkBackward(obj, maxSteps)
            ids = zeros(1, maxSteps);
            vals = zeros(1, maxSteps);
            cur = obj;
            cnt = 0;
            while ~isempty(cur) && cnt < maxSteps
                cnt = cnt + 1;
                ids(cnt) = cur.Id;
                vals(cnt) = cur.Payload;
                cur = cur.Prev;
            end
            ids = ids(1:cnt);
            vals = vals(1:cnt);
        end
    end
end
