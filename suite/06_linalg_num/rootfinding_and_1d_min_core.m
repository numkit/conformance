% @tol: 1e-8
% @tags: fzero, fminbnd, rootfinding, optimization
% Core MATLAB 1D root-finding (fzero) and bounded scalar minimization (fminbnd):
% Dottie fixed point cos(x) == x, Wallis cubic x^3 - 2x - 5 == 0, and convex quartic minimum.

% 1) Dottie number (unique real root of cos(x) - x = 0 in [0, 1]):
r_dottie = fzero(@(x) cos(x) - x, [0, 1]);

% 2) Wallis's classic cubic x^3 - 2*x - 5 = 0 in [2, 3]:
r_wallis = fzero(@(x) x.^3 - 2.0 * x - 5.0, [2, 3]);

% 3) Bounded 1D minimization via core fminbnd on [-1, 4] (exact minimum at x = 1.25, f = -3):
obj = @(x) (x - 1.25).^4 + 0.5 * (x - 1.25).^2 - 3.0;
[x_min, f_min] = fminbnd(obj, -1.0, 4.0);

out_dottie = r_dottie;
out_wallis = r_wallis;
out_xmin = x_min;
out_fmin = f_min;
out_inv_ok = [ ...
    abs(cos(r_dottie) - r_dottie) < 1e-13, ...
    abs(r_wallis^3 - 2.0 * r_wallis - 5.0) < 1e-12, ...
    abs(x_min - 1.25) < 1e-6, ...
    abs(f_min - (-3.0)) < 1e-11 ...
];
