% @tol: 1e-6
% @tags: ode45, odeset, events, zero-crossing, harmonic-oscillator
% 2D simple harmonic oscillator y'' + y = 0, y(0) = 0, y'(0) = 1 on [0, 7] solved via ode45
% with non-terminal zero-crossing events (TE at pi, 2*pi) and a terminal falling-crossing event.

sho_rhs = @(t, y) [y(2); -y(1)];
t0 = 0.2;
y0 = [sin(t0); cos(t0)];

% 1) Non-terminal zero crossings of y(1) = sin(t) on [0.2, 7] -> interior crossings at pi and 2*pi:
opts_nonterm = odeset('RelTol', 1e-9, 'AbsTol', 1e-12, 'Events', @zero_cross_nonterm);
[T1, Y1, TE1, YE1, IE1] = ode45(sho_rhs, [t0, 7.0], y0, opts_nonterm);

% 2) Terminal falling zero crossing (isterminal = 1, direction = -1) -> stops at t = pi:
opts_term = odeset('RelTol', 1e-9, 'AbsTol', 1e-12, 'Events', @zero_cross_falling_term);
[T2, Y2, TE2, YE2, IE2] = ode45(sho_rhs, [t0, 7.0], y0, opts_term);

err_traj1 = max(max(abs(Y1 - [sin(T1), cos(T1)])));
err_energy1 = max(abs((Y1(:, 1).^2 + Y1(:, 2).^2) - 1.0));

out_y1_end = Y1(end, :);
out_te_nonterm = TE1(:)';
out_ye_nonterm = YE1;
out_ie_nonterm = IE1(:)';

out_t2_end = T2(end);
out_y2_end = Y2(end, :);
out_te_term = TE2(:)';
out_ye_term = YE2;
out_ie_term = IE2(:)';

out_inv_ok = [ ...
    err_traj1 < 1e-8, ...
    err_energy1 < 1e-8, ...
    numel(TE1) == 2, ...
    norm(TE1(:) - [pi; 2.0 * pi]) < 1e-8, ...
    abs(T2(end) - pi) < 1e-8, ...
    numel(TE2) == 1, ...
    abs(TE2(1) - pi) < 1e-8, ...
    abs(Y2(end, 1)) < 1e-8, ...
    abs(Y2(end, 2) - (-1.0)) < 1e-8 ...
];

function [value, isterminal, direction] = zero_cross_nonterm(~, y)
    value = y(1);
    isterminal = 0;
    direction = 0;
end

function [value, isterminal, direction] = zero_cross_falling_term(~, y)
    value = y(1);
    isterminal = 1;
    direction = -1;
end
