% @tol: 1e-11
% @tags: special-functions, gamma, gammaln, beta, erf, erfc, erfinv, besselj, atan2, hypot
% Core mathematical special functions and numerical safety identities:
% gamma/gammaln/beta, erf/erfc/erfinv round-trips, Bessel J recurrence,
% four-quadrant atan2, and overflow/underflow-safe hypot(1e200, 1e200).

% 1) Gamma, gammaln, and beta identities:
g_ints = gamma(1:7);
z = [0.25, 0.5, 1.7, 3.5, 6.4];
res_gamma_rec = norm(gamma(z + 1) - z .* gamma(z));
res_gammaln = norm(gammaln(z) - log(gamma(z)));
gln_251 = gammaln(251);
gln_251_exact = sum(log(1:250));

a = [0.5, 1.5, 2.7, 5.0];
b = [0.5, 2.5, 1.3, 3.0];
beta_ab = beta(a, b);
beta_from_gln = exp(gammaln(a) + gammaln(b) - gammaln(a + b));

% 2) Error functions erf, erfc, erfinv:
xe = [-1.6, -0.5, 0.0, 0.75, 1.9];
ue = [-0.9, -0.45, 0.0, 0.35, 0.85];
erf_vals = erf(xe);
erfc_vals = erfc(xe);
res_erf_comp = norm((erf_vals + erfc_vals) - 1.0);
res_erf_odd  = norm(erf(-xe) + erf_vals);
res_erfinv_1 = norm(erf(erfinv(ue)) - ue);
res_erfinv_2 = norm(erfinv(erf_vals) - xe);

% 3) Bessel functions of the first kind J_n(x): J_{n-1}(x) + J_{n+1}(x) == (2n/x)*J_n(x) for n=1:
xb = [0.5, 1.2, 2.5, 5.0, 8.5];
J0 = besselj(0, xb);
J1 = besselj(1, xb);
J2 = besselj(2, xb);
res_bessel_rec = norm((J0 + J2) - (2.0 ./ xb) .* J1);

% 4) Four-quadrant atan2 and overflow/underflow-safe hypot:
ang = atan2([1, 1, -1, -1, 0], [1, -1, -1, 1, -1]);
ang_exact = [pi / 4, 3 * pi / 4, -3 * pi / 4, -pi / 4, pi];

h_big1 = hypot(1e200, 1e200);
h_big2 = hypot(3e200, 4e200);
h_tiny = hypot(3e-200, 4e-200);

out_gamma_half_and_3half = [gamma(0.5), gamma(3.5)];
out_beta_vals = beta_ab;
out_erf_vals = erf_vals;
out_bessel_j0 = J0;
out_atan2_vals = ang;
out_hypot_scaled = [h_big1 / 1e200, h_big2 / 1e200, h_tiny * 1e200];
out_inv_ok = [ ...
    isequal(g_ints, [1, 1, 2, 6, 24, 120, 720]), ...
    abs(gamma(0.5) - sqrt(pi)) < 1e-14, ...
    res_gamma_rec < 1e-13, ...
    res_gammaln < 1e-14, ...
    abs(gln_251 - gln_251_exact) < 1e-11, ...
    abs(beta(0.5, 0.5) - pi) < 1e-14, ...
    norm(beta_ab - beta(b, a)) < 1e-15, ...
    norm(beta_ab - beta_from_gln) < 1e-14, ...
    res_erf_comp < 1e-14, ...
    res_erf_odd < 1e-15, ...
    res_erfinv_1 < 1e-13, ...
    res_erfinv_2 < 1e-13, ...
    besselj(0, 0) == 1 && besselj(1, 0) == 0 && besselj(2, 0) == 0, ...
    res_bessel_rec < 1e-14, ...
    norm(ang - ang_exact) < 1e-15, ...
    isfinite(h_big1) && isfinite(h_big2) && (h_tiny > 0), ...
    abs(h_big1 / 1e200 - sqrt(2)) < 1e-14, ...
    abs(h_big2 / 1e200 - 5.0) < 1e-14, ...
    abs(h_tiny * 1e200 - 5.0) < 1e-14 ...
];
