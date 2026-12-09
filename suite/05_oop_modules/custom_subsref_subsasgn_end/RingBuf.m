classdef RingBuf
    % 1-based circular shifted buffer overloading subsref, subsasgn, and end.
    properties
        Data = []
        Offset = 0
    end
    methods
        function obj = RingBuf(data, offset)
            if nargin >= 1
                obj.Data = data;
            end
            if nargin >= 2
                obj.Offset = offset;
            end
        end

        function ind = end(obj, k, n)
            if n == 1
                ind = numel(obj.Data);
            else
                sz = size(obj.Data);
                if k <= numel(sz)
                    ind = sz(k);
                else
                    ind = 1;
                end
            end
        end

        function n = numArgumentsFromSubscript(obj, S, ctx)
            switch S(1).type
                case {'()', '{}'}
                    n = 1;
                case '.'
                    if strcmp(S(1).subs, 'raw') || strcmp(S(1).subs, 'len')
                        n = 1;
                    else
                        n = builtin('numArgumentsFromSubscript', obj, S, ctx);
                    end
            end
        end

        function varargout = subsref(obj, S)
            switch S(1).type
                case '()'
                    idx = S(1).subs{1};
                    len = numel(obj.Data);
                    wrapped = mod(idx - 1 + obj.Offset, len) + 1;
                    vals = obj.Data(wrapped);
                    if numel(S) == 1
                        varargout{1} = vals;
                    else
                        [varargout{1:nargout}] = subsref(vals, S(2:end));
                    end
                case '{}'
                    idx = S(1).subs{1};
                    len = numel(obj.Data);
                    wrapped = mod(idx - 1 + obj.Offset, len) + 1;
                    item = obj.Data(wrapped);
                    if numel(S) == 1
                        varargout{1} = item;
                    else
                        [varargout{1:nargout}] = subsref(item, S(2:end));
                    end
                case '.'
                    if strcmp(S(1).subs, 'raw')
                        rawVal = obj.Data;
                        if numel(S) == 1
                            varargout{1} = rawVal;
                        else
                            [varargout{1:nargout}] = subsref(rawVal, S(2:end));
                        end
                    elseif strcmp(S(1).subs, 'len')
                        varargout{1} = numel(obj.Data);
                    else
                        if nargout == 0
                            builtin('subsref', obj, S);
                        else
                            [varargout{1:nargout}] = builtin('subsref', obj, S);
                        end
                    end
            end
        end

        function obj = subsasgn(obj, S, val)
            switch S(1).type
                case {'()', '{}'}
                    idx = S(1).subs{1};
                    len = numel(obj.Data);
                    wrapped = mod(idx - 1 + obj.Offset, len) + 1;
                    obj.Data(wrapped) = val;
                case '.'
                    obj = builtin('subsasgn', obj, S, val);
            end
        end
    end
end
