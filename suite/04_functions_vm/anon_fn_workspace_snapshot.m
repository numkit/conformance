% @tags: anonymous-function, closures, workspace-snapshot, nested-functions
% Contrasts MATLAB anonymous function value-snapshot capture against nested
% function mutable lexical upvalue binding in the exact same scope.

% 1) Script-level anonymous function captures value snapshot at creation time:
a = 10;
v = [1, 2, 3];
f_snap1 = @(x) x * a + sum(v);

% Mutating `a` and `v` afterwards MUST NOT alter `f_snap1`:
a = 999;
v(2) = 500;
f_snap2 = @(x) x * a + sum(v);

out_script_snap1 = f_snap1(4);   % 4 * 10 + 6 = 46
out_script_snap2 = f_snap2(4);   % 4 * 999 + 504 = 4500

% 2) Loop creation snapshots each iteration's loop variable value independently:
fns = cell(1, 4);
for k = 1:4
    fns{k} = @(x) x + 10 * k;
end
k = 777;
out_loop_snaps = [fns{1}(5), fns{2}(5), fns{3}(5), fns{4}(5)]; % [15, 25, 35, 45]

% 3) Side-by-side anonymous vs nested function sharing the same local variable:
out_side_by_side = compare_anon_vs_nested();

function res = compare_anon_vs_nested()
    shared = 20;

    f_anon = @(x) x + shared;

    function y = f_nest(x)
        y = x + shared;
    end

    function bump(delta)
        shared = shared + delta;
    end

    nh = @f_nest;
    bh = @bump;

    % Before mutation (`shared == 20`): both return 25
    b_anon = f_anon(5);
    b_nest = nh(5);

    % Direct mutation inside enclosing function (`shared -> 300`):
    shared = 300;
    m1_anon = f_anon(5);         % still 25 (value snapshot!)
    m1_nest = nh(5);             % 305 (live lexical binding!)

    % Mutation via sibling nested closure (`shared -> 700`):
    bh(400);
    m2_anon = f_anon(5);         % still 25!
    m2_nest = nh(5);             % 705!

    % Fresh anonymous handle created after mutations snapshots 700:
    f_anon_late = @(x) x + shared;
    late_val = f_anon_late(5);   % 705

    res = [b_anon, b_nest, m1_anon, m1_nest, m2_anon, m2_nest, late_val];
end
