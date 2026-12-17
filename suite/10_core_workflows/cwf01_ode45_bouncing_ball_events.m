% @bench: true
% @tol: 1e-5
% @tags: core-workflow, ode45, odeset, events, interp1, trapz
% Pure Core MATLAB workflow: bouncing projectile with quadratic/linear drag
% using ode45 terminal zero-crossing Events, restitution restarts, PCHIP
% resampling, and trapezoidal impulse integration.

rhs = @(t, y) [y(2); -9.81 - 0.15 * y(2)];
opts = odeset('RelTol', 1e-9, 'AbsTol', 1e-11, 'MaxStep', 0.02, 'Events', @ground_event);

t_cur = 0.0;
y_cur = [10.0; 0.0];
restitution = 0.75;

T_all = [];
Y_all = [];
apex_heights = zeros(1, 3);
bounce_times = zeros(1, 3);

for b = 1:3
    [T_seg, Y_seg, te, ye, ~] = ode45(rhs, [t_cur, t_cur + 6.0], y_cur, opts);
    if isempty(te)
        error('Expected terminal ground bounce event');
    end
    t_dense = linspace(T_seg(1), T_seg(end), 400);
    apex_heights(b) = max(interp1(T_seg, Y_seg(:, 1), t_dense, 'spline'));
    bounce_times(b) = te(end);
    if b == 1
        T_all = T_seg;
        Y_all = Y_seg;
    else
        T_all = [T_all; T_seg(2:end)]; %#ok<AGROW>
        Y_all = [Y_all; Y_seg(2:end, :)]; %#ok<AGROW>
    end
    t_cur = te(end);
    y_cur = [0.0; -restitution * ye(end, 2)];
end

t_grid = linspace(0.0, T_all(end), 200)';
h_grid = interp1(T_all, Y_all(:, 1), t_grid, 'pchip');

out_apex_heights = apex_heights;
out_bounce_times = bounce_times;
out_height_integral = trapz(t_grid, h_grid);
out_energy_monotone = all(diff(apex_heights) < 0);

function [value, isterminal, direction] = ground_event(~, y)
    value = y(1);
    isterminal = 1;
    direction = -1;
end
