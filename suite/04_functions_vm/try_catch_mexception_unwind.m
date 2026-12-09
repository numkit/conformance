% @tags: try-catch, mexception, rethrow, error, stack-unwind
% MException construction, identifier & formatted message capture, nested
% try/catch with rethrow(ME), persistence of local mutations prior to error(),
% and clean stack unwinding across 3 nested call frames.

% 1) Direct MException throw & catch:
try
    me_init = MException('MyPkg:BadInput', 'Value %d failed', -3);
    throw(me_init);
catch ME1
    out_me1_id  = ME1.identifier;
    out_me1_msg = ME1.message;
end

% 2) Local modifications before `error(...)` persist in the catching frame:
stage = 0;
acc   = 5;
try
    stage = 1;
    acc   = acc + 15;
    stage = 2;
    error('MyPkg:MidBlock', 'Stopped at stage %d', stage);
    stage = 99; %#ok<UNRCH>
    acc   = 999;
catch ME2
    out_pre_err_state = [stage, acc];
    out_me2_id        = ME2.identifier;
    out_me2_msg       = ME2.message;
end

% 3) Nested try/catch with `rethrow(ME)`:
trace_flags = [0, 0, 0];
try
    try
        trace_flags(1) = 1;
        error('MyPkg:Inner', 'Code %d:%s', 404, 'missing');
    catch ME_in
        trace_flags(2) = 1;
        rethrow(ME_in);
    end
    trace_flags(3) = 99; %#ok<UNRCH>
catch ME_out
    out_rethrow_trace = trace_flags;
    out_rethrow_id    = ME_out.identifier;
    out_rethrow_msg   = ME_out.message;
end

% 4) Stack unwind across 3 function frames (frame1 -> frame2 -> frame3):
[out_unwind_id, out_unwind_msg, out_unwind_trace] = frame1_entry(7);

function [id_str, msg_str, trace] = frame1_entry(seed)
    local_f1 = seed * 10;
    post_f1  = 0;
    try
        local_f1 = local_f1 + 1;
        r2 = frame2_mid(seed); %#ok<NASGU>
        post_f1 = 888;
    catch ME
        id_str  = ME.identifier;
        msg_str = ME.message;
    end
    unwind_log = record_step(-999);
    trace = [local_f1, post_f1, unwind_log];
end

function y = frame2_mid(v)
    record_step(20);
    z = frame3_leaf(v);
    record_step(29); % must NOT execute!
    y = z + 1;
end

function y = frame3_leaf(v)
    record_step(30);
    if v > 0
        throw(MException('MyPkg:LeafAbort', 'Leaf aborted on %d', v));
    end
    record_step(39); % must NOT execute!
    y = v;
end

function out = record_step(code)
    persistent steps;
    if isempty(steps)
        steps = [];
    end
    if code == -999
        out = steps;
        return;
    end
    steps = [steps, code];
    out = steps;
end
