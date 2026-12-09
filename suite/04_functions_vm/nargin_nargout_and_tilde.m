% @tags: nargin, nargout, tilde, ignored-outputs, function-handle
% Branching on `nargin` (0..3) and `nargout` (0..3), caller output suppression
% with `~` (must preserve `nargout` inside callee!), 0-output statement call,
% and `~` in callee parameter lists.

% 0) Call in 0-output statement context (`nargout` inside `probe_io` must be 0):
probe_io(10);

% 1) Single output across 0, 1, 2, 3 inputs:
r_1_0 = probe_io();
r_1_1 = probe_io(10);
r_1_2 = probe_io(10, 20);
r_1_3 = probe_io(10, 20, 30);
out_single_outs = [r_1_0, r_1_1, r_1_2, r_1_3];

% 2) Multi-output with `~` discarded positions (`nargout` is still full LHS length!):
[a2, b2]    = probe_io(7);
[~, mid, ~] = probe_io(10, 20, 30);    % nargout == 3!
[~, ~, end3] = probe_io(5, 6);         % nargout == 3, nargin == 2!
out_multi_outs = [a2, b2, mid, end3];

% Retrieve the exact `[nargin, nargout]` log recorded inside `probe_io`:
out_call_log = probe_io(-999);

% 3) Callee ignoring a positional input parameter with `~`:
[v2, nin2] = skip_second(4, 888);
[v3, nin3] = skip_second(4, 888, 9);
out_tilde_param = [v2, nin2, v3, nin3];

% 4) Static arity queries via function handle:
out_handle_arity = [nargin(@probe_io), nargout(@probe_io)];

function [o1, o2, o3] = probe_io(a, b, c)
    persistent log_pairs;
    if isempty(log_pairs)
        log_pairs = zeros(0, 2);
    end
    if nargin == 1 && isequal(a, -999)
        o1 = log_pairs;
        return;
    end

    log_pairs = [log_pairs; nargin, nargout];

    if nargin < 1, a = 1; end
    if nargin < 2, b = 2; end
    if nargin < 3, c = 3; end

    sig = nargin * 100 + nargout * 10;
    if nargout >= 1
        o1 = sig + a;
    end
    if nargout >= 2
        o2 = sig + a + b;
    end
    if nargout >= 3
        o3 = sig + a + b + c;
    end
end

function [res, nin] = skip_second(first, ~, third)
    nin = nargin;
    if nargin < 3
        res = first * 10;
    else
        res = first * 10 + third;
    end
end
