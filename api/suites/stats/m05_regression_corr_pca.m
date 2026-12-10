% SPDX-License-Identifier: 0BSD
% MATLAB R2025b 5-Axis API Conformance Suite — Stats 05: Correlation, Regression, GLM & PCA/DA
% Deterministic options throughout (Lambda explicit, RelTol tight, OGK/medianball, nout >= 1 on *corr)

F = nk_api_fixtures();

% Full-rank observation matrices (N = 10, p = 3)
X10 = [1.0,  2.1, -0.5;
       2.0,  3.8,  1.2;
       3.0,  6.2,  0.3;
       4.0,  7.9, -1.1;
       5.0, 10.3,  2.4;
       6.0, 11.8,  0.8;
       7.0, 14.1, -0.9;
       8.0, 16.0,  1.7;
       9.0, 17.9,  0.2;
      10.0, 20.2, -1.4];

X_reg = [1.0,  0.5;
         2.0, -1.0;
         3.0,  1.5;
         4.0, -0.5;
         5.0,  2.0;
         6.0,  0.2;
         7.0, -1.5;
         8.0,  1.1;
         9.0, -0.8;
        10.0,  1.8];
y_reg = 1.5 + 2.2 * X_reg(:, 1) - 0.9 * X_reg(:, 2) + [0.1; -0.15; 0.05; 0.2; -0.1; 0.08; -0.12; 0.14; -0.09; -0.11];
X_des = [ones(10, 1), X_reg];

% Time-series vectors (T = 20) for autocorr / parcorr / crosscorr
ts_t  = (1:20)';
ts_y1 = sin(0.6 * ts_t) + 0.15 * cos(1.3 * ts_t) + 0.05 * ts_t;
ts_y2 = cos(0.6 * ts_t) - 0.10 * sin(1.1 * ts_t) + 0.04 * ts_t;

% Indefinite near-correlation matrix for nearcorr
A_indef = [1.0,  0.9,  0.8;
           0.9,  1.0, -0.6;
           0.8, -0.6,  1.0];

% Multivariate dataset with clear outlier for robustcov (N = 14, p = 2)
rc_X = [1.0, 2.1; 1.2, 1.9; 0.8, 2.0; 1.1, 2.2; 0.9, 1.8; 1.3, 2.3; 0.7, 1.7;
        1.05, 2.05; 0.95, 1.95; 1.15, 2.15; 0.85, 1.85; 1.25, 2.0; 0.75, 2.1;
        25.0, -20.0];

% Nonlinear regression fixtures: y = b1 * exp(-b2 * x)
nl_fn = @(b, x) b(1) * exp(-b(2) * x);
nl_x  = [0.5; 1.0; 1.5; 2.0; 2.5; 3.0; 3.5; 4.0];
nl_b  = [4.0; 0.5];
nl_r  = [0.04; -0.03; 0.02; -0.05; 0.01; 0.03; -0.02; 0.00];
nl_J  = [exp(-nl_b(2) * nl_x), -nl_b(1) * nl_x .* exp(-nl_b(2) * nl_x)];
nl_Cv = (sum(nl_r.^2) / 6) * inv(nl_J' * nl_J);

% Discriminant training & sample data
da_tr = [-2.0, -1.8; -2.4, -2.1; -1.7, -2.3; -2.2, -1.6; -1.9, -2.0;
          2.0,  2.2;  2.5,  1.9;  1.8,  2.4;  2.3,  2.1;  2.1,  1.7];
da_gr = [1; 1; 1; 1; 1; 2; 2; 2; 2; 2];
da_te = [-2.1, -1.9; 0.0, 0.0; 2.2, 2.0];

%% 1. corr
nk_probe('corr', 'A', 'mat_pearson',  1, @() corr(X10));
nk_probe('corr', 'A', 'two_mats_xy',  1, @() corr(X10(:, 1:2), X10(:, 2:3)));
nk_probe('corr', 'B', 'spearman',     2, @() corr(X10, 'Type', 'Spearman'));
nk_probe('corr', 'B', 'kendall',      2, @() corr(X10, 'Type', 'Kendall'));
nk_probe('corr', 'B', 'rows_compl',   2, @() corr([X10; NaN, 5.0, 1.0], 'Rows', 'complete'));
nk_probe('corr', 'B', 'tail_right',   2, @() corr(X10(:, 1), X10(:, 2), 'Tail', 'right'));
nk_probe('corr', 'C', 'nout2_r_p',    2, @() corr(X10));
nk_probe_err('corr', 'E', 'no_args',  1, @() corr());
nk_probe_err('corr', 'E', 'bad_type', 1, @() corr(X10, 'Type', '__bad__'));

%% 2. corrcoef
nk_probe('corrcoef', 'A', 'mat_in',      1, @() corrcoef(X10));
nk_probe('corrcoef', 'A', 'two_vecs',    1, @() corrcoef(X10(:, 1), X10(:, 3)));
nk_probe('corrcoef', 'B', 'rows_compl',  2, @() corrcoef([X10; NaN, 2.0, 1.0], 'Rows', 'complete'));
nk_probe('corrcoef', 'B', 'alpha_001',   4, @() corrcoef(X10, 'Alpha', 0.01));
nk_probe('corrcoef', 'C', 'nout4_bounds', 4, @() corrcoef(X10));
nk_probe_err('corrcoef', 'E', 'no_args',      1, @() corrcoef());
nk_probe_err('corrcoef', 'E', 'size_mismatch', 1, @() corrcoef([1, 2], [1, 2, 3]));

%% 3. partialcorr
nk_probe('partialcorr', 'A', 'mat_all',    1, @() partialcorr(X10));
nk_probe('partialcorr', 'A', 'x_given_z',  2, @() partialcorr(X10(:, 1:2), X10(:, 3)));
nk_probe('partialcorr', 'A', 'xy_given_z', 2, @() partialcorr(X10(:, 1), X10(:, 2), X10(:, 3)));
nk_probe('partialcorr', 'B', 'spearman',   2, @() partialcorr(X10, 'Type', 'Spearman', 'Tail', 'both'));
nk_probe('partialcorr', 'B', 'rows_compl', 2, @() partialcorr([X10; NaN, 4.0, 1.0], 'Rows', 'complete'));
nk_probe_err('partialcorr', 'E', 'no_args',  1, @() partialcorr());
nk_probe_err('partialcorr', 'E', 'bad_type', 1, @() partialcorr(X10, 'Type', '__bad__'));

%% 4. partialcorri
nk_probe('partialcorri', 'A', 'y_on_x',     1, @() partialcorri(X10(:, 1), X10(:, 2:3)));
nk_probe('partialcorri', 'B', 'spearman',   2, @() partialcorri(X10(:, 1), X10(:, 2:3), 'Type', 'Spearman'));
nk_probe('partialcorri', 'B', 'rows_compl', 2, @() partialcorri([X10(:, 1); NaN], [X10(:, 2:3); 1.0, 2.0], 'Rows', 'complete'));
nk_probe('partialcorri', 'C', 'nout2_rp',   2, @() partialcorri(X10(:, 1), X10(:, 2:3)));
nk_probe_err('partialcorri', 'E', 'too_few_args', 1, @() partialcorri(X10(:, 1)));
nk_probe_err('partialcorri', 'E', 'row_mismatch', 1, @() partialcorri(X10(1:5, 1), X10(:, 2:3)));

%% 5. autocorr
nk_probe('autocorr', 'A', 'default_acf', 1, @() autocorr(ts_y1));
nk_probe('autocorr', 'B', 'numlags_std', 3, @() autocorr(ts_y1, 'NumLags', 5, 'NumSTD', 2));
nk_probe('autocorr', 'B', 'numma_1',     3, @() autocorr(ts_y1, 'NumLags', 4, 'NumMA', 1));
nk_probe('autocorr', 'C', 'nout3_full',  3, @() autocorr(ts_y1, 'NumLags', 5));
nk_probe_err('autocorr', 'E', 'no_args',  1, @() autocorr());
nk_probe_err('autocorr', 'E', 'bad_lags', 1, @() autocorr(ts_y1, 'NumLags', 50));

%% 6. crosscorr
nk_probe('crosscorr', 'A', 'default_xcf', 1, @() crosscorr(ts_y1, ts_y2));
nk_probe('crosscorr', 'B', 'numlags_std', 3, @() crosscorr(ts_y1, ts_y2, 'NumLags', 5, 'NumSTD', 2.5));
nk_probe('crosscorr', 'C', 'nout3_full',  3, @() crosscorr(ts_y1, ts_y2, 'NumLags', 4));
nk_probe_err('crosscorr', 'E', 'too_few_args', 1, @() crosscorr(ts_y1));
nk_probe_err('crosscorr', 'E', 'bad_lags',     1, @() crosscorr(ts_y1, ts_y2, 'NumLags', -2));

%% 7. parcorr
nk_probe('parcorr', 'A', 'default_pacf', 1, @() parcorr(ts_y1));
nk_probe('parcorr', 'B', 'numlags_std',  3, @() parcorr(ts_y1, 'NumLags', 5, 'NumSTD', 2));
nk_probe('parcorr', 'C', 'nout3_full',   3, @() parcorr(ts_y1, 'NumLags', 4));
nk_probe_err('parcorr', 'E', 'no_args',  1, @() parcorr());
nk_probe_err('parcorr', 'E', 'bad_lags', 1, @() parcorr(ts_y1, 'NumLags', 50));

%% 8. cholcov
nk_probe('cholcov', 'A', 'spd_mat',    1, @() cholcov(F.spd));
nk_probe('cholcov', 'A', 'psd_semidef', 2, @() cholcov([1.0, 1.0; 1.0, 1.0], 1));
nk_probe('cholcov', 'B', 'psd_flag0',  2, @() cholcov([1.0, 1.0; 1.0, 1.0], 0));
nk_probe('cholcov', 'C', 'nout2_indef', 2, @() cholcov([1.0, 2.0; 2.0, 1.0]));
nk_probe_err('cholcov', 'E', 'no_args',       1, @() cholcov());
nk_probe_err('cholcov', 'E', 'too_many_outs', 3, @() cholcov(F.spd));

%% 9. corrcov
nk_probe('corrcov', 'A', 'spd_cov',   1, @() corrcov(F.spd));
nk_probe('corrcov', 'C', 'nout2_rs',  2, @() corrcov([4.0, 1.5; 1.5, 9.0]));
nk_probe('corrcov', 'D', 'single_in', 2, @() corrcov(single([4.0, 1.0; 1.0, 9.0])), 1e-6);
nk_probe_err('corrcov', 'E', 'no_args', 1, @() corrcov());
nk_probe_err('corrcov', 'E', 'not_cov', 1, @() corrcov([1.0, 2.0; 3.0, 4.0]));

%% 10. nearcorr
nk_probe('nearcorr', 'A', 'default_indef', 1, @() nearcorr(A_indef), 1e-6);
nk_probe('nearcorr', 'B', 'projection',    1, @() nearcorr(A_indef, 'Method', 'projection', 'Tolerance', 1e-10), 1e-6);
nk_probe('nearcorr', 'B', 'newton_wts',    1, @() nearcorr(A_indef, 'Method', 'newton', 'Weights', [1.0, 2.0, 1.5]), 1e-6);
nk_probe('nearcorr', 'D', 'already_corr',  1, @() nearcorr([1.0, 0.5; 0.5, 1.0]));
nk_probe_err('nearcorr', 'E', 'no_args',       1, @() nearcorr());
nk_probe_err('nearcorr', 'E', 'too_many_outs', 2, @() nearcorr(A_indef));

%% 11. robustcov
nk_probe('robustcov', 'A', 'ogk_sig',      1, @() robustcov(rc_X, 'Method', 'ogk'), 1e-5);
nk_probe('robustcov', 'B', 'olive_medb',   4, @() robustcov(rc_X, 'Method', 'olivehawkins', 'StartMethod', 'medianball'), 1e-5);
nk_probe('robustcov', 'B', 'ogk_iter2',    2, @() robustcov(rc_X, 'Method', 'ogk', 'NumOGKIterations', 2), 1e-5);
nk_probe('robustcov', 'C', 'nout4_ogk',    4, @() robustcov(rc_X, 'Method', 'ogk'), 1e-5);
nk_probe_err('robustcov', 'E', 'no_args',    1, @() robustcov());
nk_probe_err('robustcov', 'E', 'bad_method', 1, @() robustcov(rc_X, 'Method', '__bad__'));

%% 12. regress
nk_probe('regress', 'A', 'b_only',     1, @() regress(y_reg, X_des));
nk_probe('regress', 'B', 'alpha_01',   5, @() regress(y_reg, X_des, 0.1));
nk_probe('regress', 'C', 'nout3_brr',  3, @() regress(y_reg, X_des));
nk_probe('regress', 'C', 'nout5_full', 5, @() regress(y_reg, X_des));
nk_probe_err('regress', 'E', 'too_few_args', 1, @() regress(y_reg));
nk_probe_err('regress', 'E', 'row_mismatch', 1, @() regress(y_reg(1:5), X_des));

%% 13. lscov
nk_probe('lscov', 'A', 'ols_basic',  1, @() lscov(X_des, y_reg));
nk_probe('lscov', 'A', 'weighted_w', 3, @() lscov(X_des, y_reg, (1:10)'));
nk_probe('lscov', 'A', 'cov_mat_v',  4, @() lscov(X_des, y_reg, eye(10) + 0.1 * ones(10)));
nk_probe('lscov', 'B', 'alg_orth',   3, @() lscov(X_des, y_reg, (1:10)', 'orth'));
nk_probe('lscov', 'C', 'nout4_full', 4, @() lscov(X_des, y_reg));
nk_probe_err('lscov', 'E', 'too_few_args', 1, @() lscov(X_des));
nk_probe_err('lscov', 'E', 'neg_weights',  1, @() lscov(X_des, y_reg, -ones(10, 1)));

%% 14. robustfit
nk_probe('robustfit', 'A', 'bisq_default', 1, @() robustfit(X_reg, y_reg), 1e-5);
nk_probe('robustfit', 'B', 'huber_wfun',   2, @() robustfit(X_reg, y_reg, 'huber'), 1e-5);
nk_probe('robustfit', 'B', 'ols_noconst',  2, @() robustfit(X_des, y_reg, 'ols', [], 'off'), 1e-5);
nk_probe('robustfit', 'C', 'nout2_stats',  2, @() robustfit(X_reg, y_reg), 1e-5);
nk_probe_err('robustfit', 'E', 'too_few_args', 1, @() robustfit(X_reg));
nk_probe_err('robustfit', 'E', 'bad_wfun',     1, @() robustfit(X_reg, y_reg, '__bad__'));

%% 15. ridge
nk_probe('ridge', 'A', 'scaled1_k1',  1, @() ridge(y_reg, X_reg, 0.5));
nk_probe('ridge', 'A', 'multi_k_vec', 1, @() ridge(y_reg, X_reg, [0.0, 0.1, 1.0, 5.0]));
nk_probe('ridge', 'B', 'scaled0_int', 1, @() ridge(y_reg, X_reg, [0.1, 1.0], 0));
nk_probe_err('ridge', 'E', 'too_few_args', 1, @() ridge(y_reg, X_reg));
nk_probe_err('ridge', 'E', 'bad_scaled',   1, @() ridge(y_reg, X_reg, 0.5, 2));

%% 16. lasso
nk_probe('lasso', 'A', 'explicit_lam', 1, @() lasso(X_reg, y_reg, 'Lambda', [0.05, 0.2, 0.8], 'RelTol', 1e-8), 1e-5);
nk_probe('lasso', 'B', 'elastic_net',  2, @() lasso(X_reg, y_reg, 'Alpha', 0.5, 'Lambda', [0.05, 0.3], 'RelTol', 1e-8), 1e-5);
nk_probe('lasso', 'B', 'nostd_wts',    2, @() lasso(X_reg, y_reg, 'Lambda', [0.1, 0.5], 'Standardize', false, 'Weights', (1:10)', 'RelTol', 1e-8), 1e-5);
nk_probe('lasso', 'C', 'nout2_info',   2, @() lasso(X_reg, y_reg, 'Lambda', [0.05, 0.2], 'RelTol', 1e-8), 1e-5);
nk_probe_err('lasso', 'E', 'too_few_args', 1, @() lasso(X_reg));
nk_probe_err('lasso', 'E', 'bad_alpha',    1, @() lasso(X_reg, y_reg, 'Alpha', 1.5, 'Lambda', 0.1));

%% 17. lassoglm
nk_probe('lassoglm', 'A', 'poisson_lam',  1, @() lassoglm(X_reg, [2; 3; 5; 7; 11; 13; 15; 19; 22; 26], 'poisson', 'Lambda', [0.05, 0.2], 'RelTol', 1e-8), 1e-4);
nk_probe('lassoglm', 'B', 'binomial_el',  2, @() lassoglm(X_reg, [0; 0; 0; 0; 1; 0; 1; 1; 1; 1], 'binomial', 'Alpha', 0.5, 'Lambda', [0.08, 0.25], 'RelTol', 1e-8), 1e-4);
nk_probe('lassoglm', 'C', 'nout2_normal', 2, @() lassoglm(X_reg, y_reg, 'normal', 'Lambda', [0.1, 0.4], 'RelTol', 1e-8), 1e-4);
nk_probe_err('lassoglm', 'E', 'too_few_args', 1, @() lassoglm(X_reg));
nk_probe_err('lassoglm', 'E', 'bad_distr',    1, @() lassoglm(X_reg, y_reg, '__bad__', 'Lambda', 0.1));

%% 18. glmfit
nk_probe('glmfit', 'A', 'normal_id',   1, @() glmfit(X_reg, y_reg, 'normal'), 1e-6);
nk_probe('glmfit', 'B', 'poisson_log', 2, @() glmfit((1:8)', [1; 2; 3; 5; 8; 12; 19; 29], 'poisson', 'Link', 'log'), 1e-5);
nk_probe('glmfit', 'B', 'binom_logit', 2, @() glmfit((1:6)', [[1; 2; 4; 6; 8; 9], 10 * ones(6, 1)], 'binomial', 'Link', 'logit'), 1e-5);
nk_probe('glmfit', 'B', 'const_off',   1, @() glmfit(X_des, y_reg, 'normal', 'Constant', 'off'), 1e-6);
nk_probe('glmfit', 'C', 'nout3_stats', 3, @() glmfit(X_reg, y_reg, 'normal'), 1e-6);
nk_probe_err('glmfit', 'E', 'too_few_args', 1, @() glmfit(X_reg));
nk_probe_err('glmfit', 'E', 'bad_distr',    1, @() glmfit(X_reg, y_reg, '__bad__'));

%% 19. glmval
nk_probe('glmval', 'A', 'identity_fit', 1, @() glmval([1.5; 2.0; -0.5], [1.0, 2.0; 3.0, -1.0], 'identity'));
nk_probe('glmval', 'B', 'logit_size',   1, @() glmval([-1.0; 0.5], [1.0; 2.0; 3.0], 'logit', 'Size', [10; 20; 30]));
nk_probe('glmval', 'B', 'const_off',    1, @() glmval([2.0; -0.5], [1.0, 2.0; 3.0, 4.0], 'log', 'Constant', 'off'));
nk_probe('glmval', 'C', 'nout3_ci',     3, @() h_glmval_ci(X_reg, y_reg));
nk_probe_err('glmval', 'E', 'too_few_args', 1, @() glmval([1; 2], [1; 2]));
nk_probe_err('glmval', 'E', 'bad_link',     1, @() glmval([1; 2], [1; 2], '__bad__'));

%% 20. nlparci
nk_probe('nlparci', 'A', 'from_jac',   1, @() nlparci(nl_b, nl_r, 'jacobian', nl_J));
nk_probe('nlparci', 'B', 'from_covar', 1, @() nlparci(nl_b, nl_r, 'covariance', nl_Cv));
nk_probe('nlparci', 'B', 'alpha_01',   1, @() nlparci(nl_b, nl_r, 'jacobian', nl_J, 'alpha', 0.1));
nk_probe_err('nlparci', 'E', 'too_few_args', 1, @() nlparci(nl_b, nl_r));
nk_probe_err('nlparci', 'E', 'bad_alpha',    1, @() nlparci(nl_b, nl_r, 'jacobian', nl_J, 'alpha', 1.5));

%% 21. nlpredci
nk_probe('nlpredci', 'A', 'from_jac',   2, @() nlpredci(nl_fn, [1.0; 2.0; 3.0], nl_b, nl_r, 'Jacobian', nl_J));
nk_probe('nlpredci', 'B', 'from_covar', 2, @() nlpredci(nl_fn, [1.0; 2.5], nl_b, nl_r, 'Covariance', nl_Cv, 'Alpha', 0.1));
nk_probe('nlpredci', 'B', 'obs_sim_on', 2, @() nlpredci(nl_fn, [1.0; 2.5], nl_b, nl_r, 'Jacobian', nl_J, 'PredOpt', 'observation', 'SimOpt', 'on'));
nk_probe('nlpredci', 'C', 'nout1_pred', 1, @() nlpredci(nl_fn, [1.0; 2.0], nl_b, nl_r, 'Jacobian', nl_J));
nk_probe_err('nlpredci', 'E', 'too_few_args', 1, @() nlpredci(nl_fn, [1.0; 2.0], nl_b));
nk_probe_err('nlpredci', 'E', 'bad_predopt',  2, @() nlpredci(nl_fn, [1.0; 2.0], nl_b, nl_r, 'Jacobian', nl_J, 'PredOpt', '__bad__'));

%% 22. pca
nk_probe('pca', 'A', 'invariants_6', 1, @() h_pca_inv(X10, {}));
nk_probe('pca', 'B', 'numcomp_2',    1, @() h_pca_inv(X10, {'NumComponents', 2}));
nk_probe('pca', 'B', 'alg_eig',      1, @() h_pca_inv(X10, {'Algorithm', 'eig'}));
nk_probe('pca', 'B', 'centered_off', 1, @() h_pca_inv(X10, {'Centered', false}));
nk_probe('pca', 'B', 'var_weights',  1, @() h_pca_inv(X10, {'VariableWeights', 'variance'}));
nk_probe_err('pca', 'E', 'no_args', 1, @() pca());
nk_probe_err('pca', 'E', 'bad_alg', 1, @() pca(X10, 'Algorithm', '__bad__'));

%% 23. pcacov
nk_probe('pcacov', 'A', 'invariants_3', 1, @() h_pcacov_inv(cov(X10)));
nk_probe('pcacov', 'C', 'nout1_abs',    1, @() abs(pcacov([5.0, 1.2; 1.2, 2.0])));
nk_probe_err('pcacov', 'E', 'no_args', 1, @() pcacov());
nk_probe_err('pcacov', 'E', 'not_sq',  1, @() pcacov(F.mat));

%% 24. pcares
nk_probe('pcares', 'A', 'ndim1_res',  1, @() pcares(X10, 1));
nk_probe('pcares', 'A', 'ndim2_res',  2, @() pcares(X10, 2));
nk_probe('pcares', 'C', 'ndim3_zero', 2, @() pcares(X10, 3));
nk_probe_err('pcares', 'E', 'too_few_args', 1, @() pcares(X10));
nk_probe_err('pcares', 'E', 'ndim_too_big', 1, @() pcares(X10, 5));

%% 25. canoncorr
nk_probe('canoncorr', 'A', 'invariants', 1, @() h_canon_inv(X10(:, 1:2), [X10(:, 3), X10(:, 1) + 0.3 * X10(:, 2) - 0.5 * sin((1:10)')]));
nk_probe_err('canoncorr', 'E', 'too_few_args', 1, @() canoncorr(X10));
nk_probe_err('canoncorr', 'E', 'row_mismatch', 1, @() canoncorr(X10(1:5, 1:2), X10(:, 2:3)));

%% 26. classify
nk_probe('classify', 'A', 'linear_da',  1, @() classify(da_te, da_tr, da_gr));
nk_probe('classify', 'B', 'diaglinear', 3, @() classify(da_te, da_tr, da_gr, 'diagLinear'));
nk_probe('classify', 'B', 'quadratic',  3, @() classify(da_te, da_tr, da_gr, 'quadratic', [0.6, 0.4]));
nk_probe('classify', 'B', 'diagquad',   2, @() classify(da_te, da_tr, da_gr, 'diagQuadratic'));
nk_probe('classify', 'B', 'mahal_type', 2, @() classify(da_te, da_tr, da_gr, 'mahalanobis'));
nk_probe('classify', 'C', 'nout5_full', 5, @() classify(da_te, da_tr, da_gr, 'linear'));
nk_probe_err('classify', 'E', 'too_few_args', 1, @() classify(da_te, da_tr));
nk_probe_err('classify', 'E', 'bad_type',     1, @() classify(da_te, da_tr, da_gr, '__bad__'));

%% Local sign-invariant & GLM helpers
function [yf, dlo, dhi] = h_glmval_ci(X, y)
    [b, ~, st] = glmfit(X, y, 'normal');
    [yf, dlo, dhi] = glmval(b, X(1:4, :), 'identity', st, 'Confidence', 0.90);
end

function out = h_pca_inv(X, nv_cell)
    [coeff, score, latent, tsquared, explained, mu] = pca(X, nv_cell{:});
    k = size(coeff, 2);
    orth_ok = norm(coeff' * coeff - eye(k), 'fro') < 1e-11;
    if k == size(X, 2)
        rec = score * coeff' + mu;
    else
        rec = score * coeff';
    end
    out = {abs(coeff), latent, tsquared, explained, mu, orth_ok, size(rec)};
end

function out = h_pcacov_inv(V)
    [coeff, latent, explained] = pcacov(V);
    rec_err = norm(coeff * diag(latent) * coeff' - V, 'fro');
    out = {abs(coeff), latent, explained, rec_err < 1e-11};
end

function out = h_canon_inv(X, Y)
    [A, B, r, U, V, stats] = canoncorr(X, Y);
    uv_corr = diag(corr(U, V))';
    out = {r, abs(A), abs(B), uv_corr, stats};
end
