% SPDX-License-Identifier: 0BSD
% @bench: true
% @tol: 1e-6
% @tags: workflow, stats, zscore, regress, ridge, glmfit, anova1, ttest2, corr
% End-to-end statistical inference & modeling pipeline: standardization, OLS &
% Ridge linear regression, binomial logistic GLM classification, one-way ANOVA,
% two-sample t-test / KS-test, and rank/linear correlation matrix checks.

n = 60;
idx = (1:n)';
x1 = sin(0.23 * idx) + 0.15 * cos(0.71 * idx);
x2 = cos(0.19 * idx) - 0.20 * sin(0.53 * idx);
x3 = 0.5 * x1 - 0.3 * x2 + 0.4 * sin(1.13 * idx);

[Xz, mu_x, sig_x] = zscore([x1, x2, x3]);
noise = 0.08 * sin(1.97 * idx);
y_lin = 2.5 + 1.8 * Xz(:, 1) - 1.1 * Xz(:, 2) + 0.4 * Xz(:, 3) + noise;

% 1. OLS regression with confidence intervals & diagnostics
X_des = [ones(n, 1), Xz];
[b_ols, bint, resid, ~, stats_ols] = regress(y_lin, X_des);
out_b_ols      = b_ols;
out_r2_high    = stats_ols(1) > 0.98;
out_ci_covers  = all(bint(:, 1) <= b_ols & b_ols <= bint(:, 2));
out_resid_orth = max(abs(X_des' * resid));

% 2. Ridge shrinkage monotonicity (||b_ridge(k2)||_2 < ||b_ridge(k1)||_2)
B_ridge = ridge(y_lin, Xz, [0.0, 5.0, 25.0], 0);
out_ridge_ols_match = max(abs(B_ridge(:, 1) - b_ols));
out_ridge_shrinks   = norm(B_ridge(2:end, 3)) < norm(B_ridge(2:end, 2)) && ...
                      norm(B_ridge(2:end, 2)) < norm(B_ridge(2:end, 1));

% 3. Binomial logistic GLM on linearly separable latent score
score = 3.2 * Xz(:, 1) - 2.4 * Xz(:, 2) + 0.3;
y_bin = double(score > 0);
b_glm = glmfit(Xz(:, 1:2), y_bin, 'binomial', 'link', 'logit');
p_hat = glmval(b_glm, Xz(:, 1:2), 'logit');
out_glm_acc = mean(double(p_hat >= 0.5) == y_bin);

% 4. Hypothesis tests & rank correlation across three treatment groups
g1 = 10.0 + 0.5 * sin(1:20)';
g2 = 10.02 + 0.5 * sin((1:20)' + 0.1);
g3 = 13.5 + 0.5 * cos(1:20)';

[h_same, p_same] = ttest2(g1, g2);
[h_diff, p_diff] = ttest2(g1, g3);
[h_ks,   p_ks]   = kstest2(g1, g3);
p_anova          = anova1([g1, g2, g3], [], 'off');

out_hyp_decisions = [double(h_same), double(h_diff), double(h_ks), double(p_anova < 1e-6)];
out_corr_spearman = corr(Xz, 'Type', 'Spearman');
