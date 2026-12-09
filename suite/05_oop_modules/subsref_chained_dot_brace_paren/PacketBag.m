classdef PacketBag
    % Value container overloading multi-level subsref and subsasgn across '.', '{}', and '()'.
    properties
        Slots = {}
        WriteCount = 0
    end
    methods
        function obj = PacketBag(slots)
            if nargin >= 1
                obj.Slots = slots;
            end
        end

        function n = numArgumentsFromSubscript(obj, S, ctx)
            if strcmp(S(1).type, '.') && strcmp(S(1).subs, 'slot')
                if numel(S) == 1
                    n = 1;
                else
                    n = numArgumentsFromSubscript(obj.Slots, S(2:end), ctx);
                end
            elseif strcmp(S(1).type, '.') && (strcmp(S(1).subs, 'count') || strcmp(S(1).subs, 'writes'))
                n = 1;
            else
                n = builtin('numArgumentsFromSubscript', obj, S, ctx);
            end
        end

        function varargout = subsref(obj, S)
            if strcmp(S(1).type, '.')
                switch S(1).subs
                    case 'slot'
                        if numel(S) == 1
                            varargout{1} = obj.Slots;
                        else
                            nout = max(nargout, 1);
                            [varargout{1:nout}] = subsref(obj.Slots, S(2:end));
                        end
                    case 'count'
                        if numel(S) == 1
                            varargout{1} = numel(obj.Slots);
                        else
                            nout = max(nargout, 1);
                            [varargout{1:nout}] = subsref(numel(obj.Slots), S(2:end));
                        end
                    case 'writes'
                        varargout{1} = obj.WriteCount;
                    otherwise
                        if nargout == 0
                            builtin('subsref', obj, S);
                        else
                            [varargout{1:nargout}] = builtin('subsref', obj, S);
                        end
                end
            else
                error('PacketBag:UnsupportedTopLevel', 'PacketBag requires dot subscripting at top level.');
            end
        end

        function obj = subsasgn(obj, S, val)
            if strcmp(S(1).type, '.') && strcmp(S(1).subs, 'slot')
                if numel(S) == 1
                    obj.Slots = val;
                else
                    obj.Slots = subsasgn(obj.Slots, S(2:end), val);
                end
                obj.WriteCount = obj.WriteCount + 1;
            elseif strcmp(S(1).type, '.') && strcmp(S(1).subs, 'count')
                error('PacketBag:ReadOnlyCount', 'Virtual property count cannot be assigned.');
            else
                obj = builtin('subsasgn', obj, S, val);
            end
        end
    end
end
