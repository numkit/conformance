% @tags: oncleanup, raii, try-catch, stack-unwind, global
% Deterministic LIFO scope execution of `onCleanup(@() ...)` across two nested
% local function frames on both normal return and `error(...)` stack unwinding,
% plus synchronous cleanup upon early variable overwrite.

global G_CLEAN_LOG;
G_CLEAN_LOG = [];

% 1) Normal return across two nested local function frames (`normal_outer` -> `normal_inner`):
append_clean_log(10);
out_normal_val = normal_outer(5);
append_clean_log(30);

% 2) Early handle overwrite fires cleanup synchronously before scope exit:
early_clear_demo();

% 3) Exception unwinding through two nested local functions (`throw_outer` -> `throw_inner`):
append_clean_log(100);
caught_err_id = '';
try
    unused_res = throw_outer(7); %#ok<NASGU>
    append_clean_log(999); %#ok<UNRCH>
catch ME
    caught_err_id = ME.identifier;
    append_clean_log(130);
end

out_caught_id = caught_err_id;
out_log       = G_CLEAN_LOG;

clear global G_CLEAN_LOG;

function res = normal_outer(v)
    append_clean_log(11);
    guard_outer = onCleanup(@() append_clean_log(19)); %#ok<NASGU>
    mid = normal_inner(v + 1);
    append_clean_log(12);
    res = mid * 2;
end

function y = normal_inner(u)
    append_clean_log(21);
    guard_inner = onCleanup(@() append_clean_log(29)); %#ok<NASGU>
    append_clean_log(22);
    y = u * 10;
end

function early_clear_demo()
    append_clean_log(40);
    guard_early = onCleanup(@() append_clean_log(45));
    append_clean_log(41);
    guard_early = []; %#ok<NASGU>
    append_clean_log(42);
end

function res = throw_outer(v)
    append_clean_log(111);
    guard_outer = onCleanup(@() append_clean_log(119)); %#ok<NASGU>
    res = throw_inner(v);
    append_clean_log(998);
end

function z = throw_inner(v)
    append_clean_log(121);
    guard_inner = onCleanup(@() append_clean_log(129)); %#ok<NASGU>
    append_clean_log(122);
    if v > 0
        error('Conf:CleanupUnwind', 'Aborting inner at %d', v);
    end
    z = v;
end

function append_clean_log(code)
    global G_CLEAN_LOG;
    G_CLEAN_LOG = [G_CLEAN_LOG, code];
end
