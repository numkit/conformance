% @tol: 1e-10
% @tags: interp1, spline, ppval, pchip, trapz, cumtrapz, integral
% 1D interpolation ('linear', 'nearest', 'pchip', 'spline') on a non-uniform grid,
% spline pp-struct evaluation via ppval, non-uniform trapz/cumtrapz, and adaptive integral().

% Non-uniform strictly increasing nodes:
x = [0.0, 0.2, 0.55, 1.0, 1.35, 1.9, 2.4, 3.0, 3.3, 4.0];
y = sin(1.3 * x) + 0.4 * cos(0.7 * x.^2);

% Query points chosen strictly away from segment midpoints to avoid nearest-neighbor ties:
xq = [0.07, 0.42, 0.85, 1.50, 2.05, 2.82, 3.55];

y_lin  = interp1(x, y, xq, 'linear');
y_near = interp1(x, y, xq, 'nearest');
y_pch  = interp1(x, y, xq, 'pchip');
y_spl  = interp1(x, y, xq, 'spline');

pp = spline(x, y);
y_pp = ppval(pp, xq);

% Exact cubic polynomial reproduction by not-a-knot cubic spline:
yc = 0.5 * x.^3 - 1.2 * x.^2 + 0.8 * x - 0.3;
yqc_exact = 0.5 * xq.^3 - 1.2 * xq.^2 + 0.8 * xq - 0.3;
yqc_spl = spline(x, yc, xq);

% Non-uniform trapezoidal integration trapz & cumtrapz:
t_val = trapz(x, y);
ct_vals = cumtrapz(x, y);
t_linear_exact = trapz(x, 2.0 * x + 3.0); % int_0^4 (2x + 3) dx = 16 + 12 = 28

% Adaptive numerical quadrature integral():
q_osc = integral(@(t) exp(-t.^2) .* cos(3.0 * t), 0.0, 4.0);
q_erf = integral(@(t) exp(-t.^2), 0.0, 1.5);
q_erf_exact = 0.5 * sqrt(pi) * erf(1.5);

out_y_linear = y_lin;
out_y_nearest = y_near;
out_y_pchip = y_pch;
out_y_spline = y_spl;
out_trapz = t_val;
out_cumtrapz_probes = ct_vals([1, 4, 7, 10]);
out_integral_osc = q_osc;
out_inv_ok = [ ...
    norm(y_pp - y_spl) < 1e-14, ...
    norm(yqc_spl - yqc_exact) < 1e-13, ...
    ct_vals(1) == 0, ...
    abs(ct_vals(end) - t_val) < 1e-14, ...
    abs(t_linear_exact - 28.0) < 1e-13, ...
    abs(q_erf - q_erf_exact) < 1e-11 ...
];
