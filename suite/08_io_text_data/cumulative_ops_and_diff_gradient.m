% SPDX-License-Identifier: 0BSD
% @expect: ok
% @tags: cumsum, cumprod, cummin, cummax, diff, gradient

A = [1, 4, 2,  7; ...
     3, 0, 5, -2; ...
     2, 6, 1,  4];

% Cumulative reductions along dims 1 & 2 and 'reverse' direction
out_cumsum_d1 = cumsum(A, 1);
out_cumsum_d2 = cumsum(A, 2);
out_cumsum_rev = cumsum(A, 1, 'reverse');

P = [2, -1, 3; 4, 5, -2];
out_cumprod_d1 = cumprod(P, 1);
out_cumprod_d2_rev = cumprod(P, 2, 'reverse');

out_cummin_d1 = cummin(A, 1);
out_cummin_d2_rev = cummin(A, 2, 'reverse');
out_cummax_d1 = cummax(A, 1);
out_cummax_d2 = cummax(A, 2);

% 'includenan' vs 'omitnan' handling
vn = [2.0, NaN, 5.0, -1.0, NaN, 4.0];
out_cumsum_incl = cumsum(vn, 'includenan');
out_cumsum_omit = cumsum(vn, 'omitnan');
out_cumprod_omit = cumprod([2.0, NaN, 3.0, 0.5], 'omitnan');
out_cummin_omit = cummin(vn, 'omitnan');
out_cummax_omit_rev = cummax(vn, 'reverse', 'omitnan');

% First- and second-order finite differences along dimensions 1 and 2
out_diff_1_1 = diff(A, 1, 1);
out_diff_2_2 = diff(A, 2, 2);
out_diff_quad2 = diff((0:5).^2, 2);

% Numerical gradient recovery on linear and quadratic uniform grids
h = 0.25;
x = 0:h:2;
out_grad_lin = gradient(4 * x - 7, h);

g_quad = gradient(3 * x.^2 - 2 * x + 5, h);
out_grad_quad = g_quad;
out_grad_quad_interior = g_quad(2:end-1);
out_grad_quad_exact_interior = 6 * x(2:end-1) - 2;

[X, Y] = meshgrid(0:0.5:2, 0:0.25:1);
[out_grad2_fx, out_grad2_fy] = gradient(2.5 * X - 1.5 * Y + 3, 0.5, 0.25);
