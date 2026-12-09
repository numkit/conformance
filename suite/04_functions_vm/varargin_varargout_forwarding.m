% @tags: varargin, varargout, forwarding, csl, nargin, nargout
% Forwarding `varargin{:}` and `[varargout{1:nargout}]` across 0..3 outputs,
% mixed fixed + variadic inputs/outputs, and handle arity introspection.

% 1) Pure wrapper forwarding with 0, 1, 2, and 3 requested outputs:
forward_if_branch(3, 4, 5);                   % nargout == 0
s1         = forward_if_branch(3, 4, 5);      % nargout == 1
[s2, n2]   = forward_if_branch(3, 4, 5, 6);   % nargout == 2
[s3, n3, p3] = forward_if_branch(2, 3, 4);    % nargout == 3

% Preallocated `varargout = cell(1, nargout)` idiom across 0 and 3 outputs:
forward_prealloc(7, 8);                       % nargout == 0
[sp1, np1, pp1] = forward_prealloc(5, 6);     % nargout == 3

% Empty argument forwarding:
[se, ne, pe] = forward_if_branch();

out_forwarded = [s1, s2, n2, s3, n3, p3, sp1, np1, pp1, se, ne, pe];
out_inner_zero_calls = inner_stats(-999);

% 2) Mixed fixed + variadic `(a, b, varargin)` -> `[head, varargout]`:
h_only          = mixed_fn(10, 20);
[h2, v1]        = mixed_fn(10, 20, 3, 4);
[h3, w1, w2]    = mixed_fn(10, 20, 3, 4, 5);
out_mixed = [h_only, h2, v1, h3, w1, w2];

% 3) Handle nargin/nargout returns -(num_fixed + 1) for variadic functions:
out_variadic_arity = [nargin(@forward_if_branch), nargout(@forward_if_branch), ...
                      nargin(@mixed_fn), nargout(@mixed_fn)];

function varargout = forward_if_branch(varargin)
    if nargout == 0
        inner_stats(varargin{:});
    else
        [varargout{1:nargout}] = inner_stats(varargin{:});
    end
end

function varargout = forward_prealloc(varargin)
    varargout = cell(1, nargout);
    [varargout{1:nargout}] = inner_stats(varargin{:});
end

function [total, cnt, prod_val] = inner_stats(varargin)
    persistent zero_out_calls;
    if isempty(zero_out_calls)
        zero_out_calls = 0;
    end
    if nargin == 1 && isequal(varargin{1}, -999)
        total = zero_out_calls;
        return;
    end
    if nargout == 0
        zero_out_calls = zero_out_calls + 1;
        return;
    end
    cnt = nargin;
    total = 0;
    prod_val = 1;
    for k = 1:cnt
        total = total + varargin{k};
        prod_val = prod_val * varargin{k};
    end
end

function [head, varargout] = mixed_fn(a, b, varargin)
    % `nargin` includes fixed `a, b` plus count of `varargin`:
    head = a + b + 100 * nargin;
    extra_sum = 0;
    for k = 1:numel(varargin)
        extra_sum = extra_sum + varargin{k};
    end
    if nargout >= 2
        varargout{1} = extra_sum;
    end
    if nargout >= 3
        varargout{2} = numel(varargin) * 10 + nargout;
    end
end
