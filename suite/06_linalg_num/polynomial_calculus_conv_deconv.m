% @tol: 1e-11
% @tags: polynomial, conv, deconv, polyder, polyint, polyval, polyfit
% Polynomial algebra and calculus identities:
% conv/deconv Euclidean division a == conv(b, q) + r, polyder product rule,
% polyint & Fundamental Theorem of Calculus, and exact degree-4 polyfit recovery.

% 1) Euclidean polynomial division via conv & deconv:
a = [2.0, -5.0, 3.5, 7.0, -4.25, 1.5, 6.0];
b = [1.0, -2.0, 3.0];
[q, r] = deconv(a, b);
a_rec = conv(b, q) + r;

% 2) polyder single-argument and two-argument product rule:
u = [1.5, -2.0, 0.5, 3.0];
v = [2.0, 1.0, -1.5];
du = polyder(u);
dv = polyder(v);
duv_prod = polyder(u, v);
duv_conv = polyder(conv(u, v));

ts = [-1.8, -0.4, 0.7, 2.3];
leibniz_lhs = polyval(duv_prod, ts);
leibniz_rhs = polyval(du, ts) .* polyval(v, ts) + polyval(u, ts) .* polyval(dv, ts);

% 3) polyint antiderivative + Fundamental Theorem of Calculus:
c_int = 2.75;
Iu = polyint(u, c_int);
du_from_int = polyder(Iu);

% Definite integral of u(x) from x = -1 to x = 2:
% u(x) = 1.5*x^3 - 2*x^2 + 0.5*x + 3 -> antiderivative 0.375*x^4 - (2/3)*x^3 + 0.25*x^2 + 3*x
ftc_polyint = polyval(Iu, 2.0) - polyval(Iu, -1.0);
ftc_exact = (0.375 * 16 - (2 / 3) * 8 + 0.25 * 4 + 6) - (0.375 * 1 + (2 / 3) * 1 + 0.25 * 1 - 3);

% 4) Exact recovery of degree-4 polynomial via polyfit:
p_true = [1.25, -2.5, 0.75, 3.0, -1.5];
xs = [-2.0, -1.1, -0.3, 0.4, 1.2, 2.1, 3.0];
ys = polyval(p_true, xs);
p_fit = polyfit(xs, ys, 4);

out_quotient = q;
out_remainder = r(end-1:end);
out_duv = duv_prod;
out_Iu = Iu;
out_ftc_val = ftc_polyint;
out_p_fit = p_fit;
out_inv_ok = [ ...
    norm(a - a_rec) < 1e-13, ...
    all(abs(r(1:end-2)) < 1e-13), ...
    norm(duv_prod - duv_conv) < 1e-13, ...
    norm(leibniz_lhs - leibniz_rhs) < 1e-12, ...
    norm(du_from_int - u) < 1e-14, ...
    abs(Iu(end) - c_int) < 1e-15, ...
    abs(ftc_polyint - ftc_exact) < 1e-13, ...
    norm(p_fit - p_true) < 1e-12 ...
];
