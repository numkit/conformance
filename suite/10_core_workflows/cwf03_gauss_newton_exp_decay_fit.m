% @bench: true
% @tol: 1e-7
% @tags: core-workflow, nonlinear-least-squares, qr, fminbnd
% Pure Core MATLAB workflow: damped Gauss-Newton (Levenberg-Marquardt) bi-exponential
% nonlinear regression, QR covariance diagonal, and 1D fminbnd cross-check.

t = linspace(0.0, 4.0, 81)';
p_true = [3.2; 1.4; 1.1; 0.25];
y_obs = p_true(1) * exp(-p_true(2) * t) + p_true(3) * exp(-p_true(4) * t) ...
    + 0.005 * sin(17.0 * t) .* cos(7.0 * t);

p = [2.5; 1.0; 0.8; 0.4];
lambda = 1e-3;

for it = 1:40
    e1 = exp(-p(2) * t);
    e2 = exp(-p(4) * t);
    f = p(1) * e1 + p(3) * e2;
    r = y_obs - f;
    J = [e1, -p(1) * t .* e1, e2, -p(3) * t .* e2];
    g = J' * r;
    if norm(g, inf) < 1e-11
        break;
    end
    H = J' * J + lambda * eye(4);
    dp = H \ g;
    p_try = p + dp;
    f_try = p_try(1) * exp(-p_try(2) * t) + p_try(3) * exp(-p_try(4) * t);
    r_try = y_obs - f_try;
    if sum(r_try.^2) < sum(r.^2)
        p = p_try;
        lambda = max(lambda * 0.3, 1e-12);
    else
        lambda = lambda * 4.0;
    end
end

e1 = exp(-p(2) * t);
e2 = exp(-p(4) * t);
r = y_obs - (p(1) * e1 + p(3) * e2);
J = [e1, -p(1) * t .* e1, e2, -p(3) * t .* e2];
[~, R] = qr(J, 0);
s2 = sum(r.^2) / (numel(t) - 4);
R_inv = R \ eye(4);
cov_diag = s2 * sum(R_inv.^2, 2)';

p2_1d = fminbnd(@(k2) sum((y_obs - (p(1) * exp(-k2 * t) + p(3) * exp(-p(4) * t))).^2), 0.5, 2.5);

out_params = p(:)';
out_rmse = sqrt(mean(r.^2));
out_grad_inf = norm(J' * r, inf);
out_cov_diag = cov_diag;
out_fminbnd_diff = abs(p2_1d - p(2));
