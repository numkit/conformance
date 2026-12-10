% SPDX-License-Identifier: 0BSD
% MATLAB R2025b 5-Axis API Conformance Suite — Stats 02: Continuous Distributions Part 1 & Generic
% Families: norm, logn, exp, gam, beta, unif, rayl, wbl + pdf, cdf, icdf, mle, random, fitdist

F = nk_api_fixtures();

x_norm   = [-2.0, -0.5, 0.0, 1.25, 3.0];
x_pos    = [0.2, 0.5, 1.0, 2.5, 4.0, 6.0];
x_pos_c  = x_pos';
x_unit   = [0.1, 0.25, 0.4, 0.65, 0.85, 0.92];
x_unit_c = x_unit';
p_grid   = [0.0, 0.05, 0.25, 0.5, 0.75, 0.95, 1.0];
p_int    = [0.05, 0.25, 0.5, 0.75, 0.95];
pcov2    = [0.04, 0.005; 0.005, 0.02];
cens_vec = [0, 0, 0, 0, 1, 0];
freq_vec = [1, 2, 2, 3, 1, 1];

%% 1. normpdf
nk_probe('normpdf', 'A', 'std_default',  1, @() normpdf(x_norm));
nk_probe('normpdf', 'A', 'mu_only',      1, @() normpdf(x_norm, 1.0));
nk_probe('normpdf', 'A', 'mu_sigma',     1, @() normpdf(x_norm, 1.5, 2.0));
nk_probe('normpdf', 'A', 'bcast_vec',    1, @() normpdf([-1.0, 0.0, 2.0], [-1.0, 0.5, 1.0], [1.0, 2.0, 0.5]));
nk_probe('normpdf', 'D', 'bad_sigma_na', 1, @() normpdf(0.0, 0.0, -1.0));
nk_probe('normpdf', 'D', 'inf_nan_x',    1, @() normpdf([-Inf, 0.0, Inf, NaN], 0.0, 1.0));
nk_probe('normpdf', 'D', 'single_in',    1, @() normpdf(single(x_norm), single(0.5), single(1.5)), 1e-6);
nk_probe_err('normpdf', 'E', 'no_args',       1, @() normpdf());
nk_probe_err('normpdf', 'E', 'size_mismatch', 1, @() normpdf([1, 2], [1, 2, 3], 1));
nk_probe_err('normpdf', 'E', 'too_many_outs', 2, @() normpdf(0));

%% 2. normcdf
nk_probe('normcdf', 'A', 'std_default', 1, @() normcdf(x_norm));
nk_probe('normcdf', 'A', 'mu_sigma',    1, @() normcdf(x_norm, 1.0, 2.0));
nk_probe('normcdf', 'A', 'bcast_mat',   1, @() normcdf(F.mat, 0.5, 1.5));
nk_probe('normcdf', 'B', 'upper_tail',  1, @() normcdf(x_norm, 0.0, 1.0, 'upper'));
nk_probe('normcdf', 'B', 'upper_std',   1, @() normcdf(20.0, 'upper'));
nk_probe('normcdf', 'C', 'nout3_pcov',  3, @() normcdf([0.5, 1.5], 1.0, 0.8, pcov2, 0.05));
nk_probe('normcdf', 'D', 'inf_nan_x',   1, @() normcdf([-Inf, 0.0, Inf, NaN]));
nk_probe('normcdf', 'D', 'single_in',   1, @() normcdf(single(x_norm)), 1e-6);
nk_probe_err('normcdf', 'E', 'no_args',       1, @() normcdf());
nk_probe_err('normcdf', 'E', 'bad_flag',      1, @() normcdf(0.0, 0.0, 1.0, '__bad__'));
nk_probe_err('normcdf', 'E', 'size_mismatch', 1, @() normcdf([1, 2], [1, 2, 3], 1));

%% 3. norminv
nk_probe('norminv', 'A', 'std_default', 1, @() norminv(p_grid));
nk_probe('norminv', 'A', 'mu_sigma',    1, @() norminv(p_int, 2.0, 0.5));
nk_probe('norminv', 'A', 'bcast_vec',   1, @() norminv([0.25, 0.5, 0.75], [-1.0, 0.0, 2.0], [0.5, 1.0, 2.0]));
nk_probe('norminv', 'C', 'nout3_pcov',  3, @() norminv([0.25, 0.75], 1.0, 0.8, pcov2, 0.1));
nk_probe('norminv', 'D', 'out_of_01',   1, @() norminv([-0.1, 0.5, 1.1]));
nk_probe('norminv', 'D', 'single_in',   1, @() norminv(single(p_int), single(1.0), single(2.0)), 1e-6);
nk_probe_err('norminv', 'E', 'no_args',       1, @() norminv());
nk_probe_err('norminv', 'E', 'size_mismatch', 1, @() norminv([0.2, 0.5], [1, 2, 3], 1));

%% 4. normstat
nk_probe('normstat', 'A', 'scalar',     1, @() normstat(2.5, 1.5));
nk_probe('normstat', 'A', 'bcast_vec',  2, @() normstat([-1.0, 0.0, 3.0], [0.5, 1.0, 2.0]));
nk_probe('normstat', 'C', 'nout2_mv',   2, @() normstat(2.5, 1.5));
nk_probe('normstat', 'D', 'bad_sigma',  2, @() normstat(1.0, -2.0));
nk_probe_err('normstat', 'E', 'too_few_args',  1, @() normstat(1.0));
nk_probe_err('normstat', 'E', 'size_mismatch', 2, @() normstat([1, 2], [1, 2, 3]));

%% 5. normfit
nk_probe('normfit', 'A', 'vec_1d',     2, @() normfit(x_norm));
nk_probe('normfit', 'A', 'mat_cols',   2, @() normfit(F.mat));
nk_probe('normfit', 'B', 'alpha_01',   4, @() normfit(x_norm, 0.1));
nk_probe('normfit', 'B', 'cens_freq',  4, @() normfit(x_pos, 0.05, cens_vec, freq_vec), 1e-5);
nk_probe('normfit', 'C', 'nout1_mu',   1, @() normfit(x_norm));
nk_probe('normfit', 'C', 'nout4_full', 4, @() normfit(x_norm));
nk_probe_err('normfit', 'E', 'no_args',   1, @() normfit());
nk_probe_err('normfit', 'E', 'cens_mismatch', 2, @() normfit(x_pos, 0.05, [0, 1]));

%% 6. normlike
nk_probe('normlike', 'A', 'nlogl_only', 1, @() normlike([0.5, 1.5], x_norm'));
nk_probe('normlike', 'B', 'cens_freq',  2, @() normlike([2.0, 1.5], x_pos', cens_vec', freq_vec'));
nk_probe('normlike', 'C', 'nout2_avar', 2, @() normlike([0.5, 1.5], x_norm'));
nk_probe_err('normlike', 'E', 'too_few_args', 1, @() normlike([0, 1]));
nk_probe_err('normlike', 'E', 'bad_params',   1, @() normlike(0.5, x_norm'));

%% 7. normrnd
nk_probe('normrnd', 'A', 'degen_sig0',  1, @() normrnd([2.5, -1.5, 0.0], 0.0));
nk_probe('normrnd', 'A', 'degen_sz',    1, @() normrnd(-3.0, 0.0, [2, 3]));
nk_probe('normrnd', 'B', 'stoch_2d',    1, @() h_chk_rnd(@() normrnd(2.0, 0.5, 2500, 2), 'double', [2500, 2], -Inf, Inf, 2.0, 0.08));
nk_probe('normrnd', 'D', 'single_cls',  1, @() h_chk_rnd(@() normrnd(single(1.0), single(0.5), [1000, 1]), 'single', [1000, 1], -Inf, Inf, 1.0, 0.12));
nk_probe('normrnd', 'D', 'neg_sig_nan', 1, @() normrnd(0.0, -1.0));
nk_probe_err('normrnd', 'E', 'too_few_args',  1, @() normrnd(0.0));
nk_probe_err('normrnd', 'E', 'size_mismatch', 1, @() normrnd([1, 2], [1, 2, 3]));

%% 8. lognpdf
nk_probe('lognpdf', 'A', 'std_default', 1, @() lognpdf(x_pos));
nk_probe('lognpdf', 'A', 'mu_sigma',    1, @() lognpdf(x_pos, 0.5, 0.8));
nk_probe('lognpdf', 'A', 'bcast_vec',   1, @() lognpdf([0.5, 1.0, 2.0], [0.0, 0.5, 1.0], [1.0, 0.5, 1.5]));
nk_probe('lognpdf', 'D', 'neg_zero_x',  1, @() lognpdf([-1.0, 0.0, 1.0], 0.0, 1.0));
nk_probe('lognpdf', 'D', 'single_in',   1, @() lognpdf(single(x_pos), single(0.2), single(0.7)), 1e-6);
nk_probe_err('lognpdf', 'E', 'no_args',       1, @() lognpdf());
nk_probe_err('lognpdf', 'E', 'size_mismatch', 1, @() lognpdf([1, 2], [1, 2, 3], 1));

%% 9. logncdf
nk_probe('logncdf', 'A', 'std_default', 1, @() logncdf(x_pos));
nk_probe('logncdf', 'A', 'mu_sigma',    1, @() logncdf(x_pos, 0.5, 0.8));
nk_probe('logncdf', 'B', 'upper_tail',  1, @() logncdf(x_pos, 0.5, 0.8, 'upper'));
nk_probe('logncdf', 'C', 'nout3_pcov',  3, @() logncdf([0.5, 2.0], 0.3, 0.6, pcov2, 0.05));
nk_probe('logncdf', 'D', 'neg_zero_x',  1, @() logncdf([-2.0, 0.0, Inf, NaN], 0.0, 1.0));
nk_probe_err('logncdf', 'E', 'no_args',  1, @() logncdf());
nk_probe_err('logncdf', 'E', 'bad_flag', 1, @() logncdf(1.0, 0.0, 1.0, '__bad__'));

%% 10. logninv
nk_probe('logninv', 'A', 'std_default', 1, @() logninv(p_grid));
nk_probe('logninv', 'A', 'mu_sigma',    1, @() logninv(p_int, 0.5, 0.8));
nk_probe('logninv', 'C', 'nout3_pcov',  3, @() logninv([0.25, 0.75], 0.3, 0.6, pcov2, 0.05));
nk_probe('logninv', 'D', 'out_of_01',   1, @() logninv([-0.1, 0.5, 1.2], 0.0, 1.0));
nk_probe_err('logninv', 'E', 'no_args',       1, @() logninv());
nk_probe_err('logninv', 'E', 'size_mismatch', 1, @() logninv([0.2, 0.8], [1, 2, 3], 1));

%% 11. lognstat
nk_probe('lognstat', 'A', 'scalar',    1, @() lognstat(0.5, 0.8));
nk_probe('lognstat', 'A', 'bcast_vec', 2, @() lognstat([0.0, 0.5, 1.0], [0.5, 1.0, 0.25]));
nk_probe('lognstat', 'C', 'nout2_mv',  2, @() lognstat(0.5, 0.8));
nk_probe('lognstat', 'D', 'bad_sigma', 2, @() lognstat(0.5, -1.0));
nk_probe_err('lognstat', 'E', 'too_few_args',  1, @() lognstat(0.5));
nk_probe_err('lognstat', 'E', 'size_mismatch', 2, @() lognstat([1, 2], [1, 2, 3]));

%% 12. lognfit
nk_probe('lognfit', 'A', 'phat_only',  1, @() lognfit(x_pos));
nk_probe('lognfit', 'B', 'alpha_01',   2, @() lognfit(x_pos, 0.1));
nk_probe('lognfit', 'B', 'cens_freq',  2, @() lognfit(x_pos, 0.05, cens_vec, freq_vec), 1e-5);
nk_probe('lognfit', 'C', 'nout2_pci',  2, @() lognfit(x_pos));
nk_probe_err('lognfit', 'E', 'no_args',  1, @() lognfit());
nk_probe_err('lognfit', 'E', 'neg_data', 1, @() lognfit([-1.0, 2.0, 3.0]));

%% 13. lognlike
nk_probe('lognlike', 'A', 'nlogl_only', 1, @() lognlike([0.4, 0.9], x_pos_c));
nk_probe('lognlike', 'B', 'cens_freq',  2, @() lognlike([0.4, 0.9], x_pos_c, cens_vec', freq_vec'));
nk_probe('lognlike', 'C', 'nout2_avar', 2, @() lognlike([0.4, 0.9], x_pos_c));
nk_probe_err('lognlike', 'E', 'too_few_args', 1, @() lognlike([0, 1]));
nk_probe_err('lognlike', 'E', 'bad_params',   1, @() lognlike(0.4, x_pos_c));

%% 14. lognrnd
nk_probe('lognrnd', 'A', 'degen_sig0', 1, @() lognrnd([0.0, 1.0], 0.0));
nk_probe('lognrnd', 'B', 'stoch_vec',  1, @() h_chk_rnd(@() lognrnd(0.0, 0.5, [2500, 1]), 'double', [2500, 1], 0.0, Inf, exp(0.125), 0.08));
nk_probe('lognrnd', 'D', 'neg_sigma',  1, @() lognrnd(0.0, -1.0));
nk_probe_err('lognrnd', 'E', 'too_few_args',  1, @() lognrnd(0.0));
nk_probe_err('lognrnd', 'E', 'size_mismatch', 1, @() lognrnd([1, 2], [1, 2, 3]));

%% 15. exppdf
nk_probe('exppdf', 'A', 'std_mu1',   1, @() exppdf(x_pos));
nk_probe('exppdf', 'A', 'mu_2_5',    1, @() exppdf(x_pos, 2.5));
nk_probe('exppdf', 'A', 'bcast_vec', 1, @() exppdf([0.0, 1.0, 2.0], [1.0, 2.0, 4.0]));
nk_probe('exppdf', 'D', 'neg_x_zero', 1, @() exppdf([-2.0, 0.0, 2.0], 2.0));
nk_probe('exppdf', 'D', 'single_in', 1, @() exppdf(single(x_pos), single(2.0)), 1e-6);
nk_probe_err('exppdf', 'E', 'no_args',       1, @() exppdf());
nk_probe_err('exppdf', 'E', 'size_mismatch', 1, @() exppdf([1, 2], [1, 2, 3]));

%% 16. expcdf
nk_probe('expcdf', 'A', 'std_mu1',    1, @() expcdf(x_pos));
nk_probe('expcdf', 'A', 'mu_2_5',     1, @() expcdf(x_pos, 2.5));
nk_probe('expcdf', 'B', 'upper_tail', 1, @() expcdf(x_pos, 2.5, 'upper'));
nk_probe('expcdf', 'C', 'nout3_pcov', 3, @() expcdf([1.0, 3.0], 2.0, 0.09, 0.05));
nk_probe('expcdf', 'D', 'neg_inf_x',  1, @() expcdf([-1.0, 0.0, Inf, NaN], 2.0));
nk_probe_err('expcdf', 'E', 'no_args',  1, @() expcdf());
nk_probe_err('expcdf', 'E', 'bad_flag', 1, @() expcdf(1.0, 2.0, '__bad__'));

%% 17. expinv
nk_probe('expinv', 'A', 'std_mu1',    1, @() expinv(p_grid));
nk_probe('expinv', 'A', 'mu_3',       1, @() expinv(p_int, 3.0));
nk_probe('expinv', 'C', 'nout3_pcov', 3, @() expinv([0.25, 0.75], 2.0, 0.09, 0.1));
nk_probe('expinv', 'D', 'out_of_01',  1, @() expinv([-0.1, 0.5, 1.1], 2.0));
nk_probe_err('expinv', 'E', 'no_args',       1, @() expinv());
nk_probe_err('expinv', 'E', 'size_mismatch', 1, @() expinv([0.2, 0.5], [1, 2, 3]));

%% 18. expstat
nk_probe('expstat', 'A', 'scalar',   1, @() expstat(3.0));
nk_probe('expstat', 'A', 'vec_mu',   2, @() expstat([0.5, 1.0, 4.0]));
nk_probe('expstat', 'C', 'nout2_mv', 2, @() expstat(2.5));
nk_probe('expstat', 'D', 'bad_mu',   2, @() expstat(-1.0));
nk_probe_err('expstat', 'E', 'no_args',       1, @() expstat());
nk_probe_err('expstat', 'E', 'too_many_outs', 3, @() expstat(2.0));

%% 19. expfit
nk_probe('expfit', 'A', 'muhat_only', 1, @() expfit(x_pos));
nk_probe('expfit', 'A', 'mat_cols',   2, @() expfit([1.0, 2.0; 2.0, 4.0; 3.0, 6.0]));
nk_probe('expfit', 'B', 'alpha_01',   2, @() expfit(x_pos, 0.1));
nk_probe('expfit', 'B', 'cens_freq',  2, @() expfit(x_pos, 0.05, cens_vec, freq_vec));
nk_probe('expfit', 'C', 'nout2_ci',   2, @() expfit(x_pos));
nk_probe_err('expfit', 'E', 'no_args',   1, @() expfit());
nk_probe_err('expfit', 'E', 'cens_mismatch', 2, @() expfit(x_pos, 0.05, [0, 1]));

%% 20. explike
nk_probe('explike', 'A', 'nlogl_only', 1, @() explike(2.0, x_pos_c));
nk_probe('explike', 'B', 'cens_freq',  2, @() explike(2.0, x_pos_c, cens_vec', freq_vec'));
nk_probe('explike', 'C', 'nout2_avar', 2, @() explike(2.0, x_pos_c));
nk_probe_err('explike', 'E', 'too_few_args', 1, @() explike(2.0));
nk_probe_err('explike', 'E', 'bad_param_sz', 1, @() explike([1.0, 2.0], x_pos_c));

%% 21. exprnd
nk_probe('exprnd', 'A', 'degen_mu0', 1, @() exprnd(0.0, [2, 3]));
nk_probe('exprnd', 'B', 'stoch_2d',  1, @() h_chk_rnd(@() exprnd(2.5, 2500, 1), 'double', [2500, 1], 0.0, Inf, 2.5, 0.15));
nk_probe('exprnd', 'D', 'neg_mu_na', 1, @() exprnd(-2.0));
nk_probe_err('exprnd', 'E', 'no_args',  1, @() exprnd());
nk_probe_err('exprnd', 'E', 'bad_size', 1, @() exprnd([1, 2], [3, 3]));

%% 22. gampdf
nk_probe('gampdf', 'A', 'a_b1',      1, @() gampdf(x_pos, 2.5, 1.0));
nk_probe('gampdf', 'A', 'a_b',       1, @() gampdf(x_pos, 2.0, 1.5));
nk_probe('gampdf', 'A', 'bcast_vec', 1, @() gampdf([0.5, 1.0, 3.0], [1.0, 2.0, 3.5], [1.0, 0.5, 2.0]));
nk_probe('gampdf', 'D', 'neg_zero',  1, @() gampdf([-1.0, 0.0, 1.0], 2.0, 1.0));
nk_probe('gampdf', 'D', 'single_in', 1, @() gampdf(single(x_pos), single(2.0), single(1.5)), 1e-6);
nk_probe_err('gampdf', 'E', 'too_few_args',  1, @() gampdf(1.0));
nk_probe_err('gampdf', 'E', 'size_mismatch', 1, @() gampdf([1, 2], [1, 2, 3], 1));

%% 23. gamcdf
nk_probe('gamcdf', 'A', 'a_only',     1, @() gamcdf(x_pos, 2.5));
nk_probe('gamcdf', 'A', 'a_b',        1, @() gamcdf(x_pos, 2.0, 1.5));
nk_probe('gamcdf', 'B', 'upper_tail', 1, @() gamcdf(x_pos, 2.0, 1.5, 'upper'));
nk_probe('gamcdf', 'C', 'nout3_pcov', 3, @() gamcdf([1.0, 3.0], 2.0, 1.5, pcov2, 0.05));
nk_probe('gamcdf', 'D', 'neg_inf_x',  1, @() gamcdf([-1.0, 0.0, Inf, NaN], 2.0, 1.0));
nk_probe_err('gamcdf', 'E', 'too_few_args', 1, @() gamcdf(1.0));
nk_probe_err('gamcdf', 'E', 'bad_flag',     1, @() gamcdf(1.0, 2.0, 1.0, '__bad__'));

%% 24. gaminv
nk_probe('gaminv', 'A', 'p_a_b',      1, @() gaminv(p_grid, 2.0, 1.5));
nk_probe('gaminv', 'A', 'bcast_vec',  1, @() gaminv([0.25, 0.5, 0.75], [1.5, 2.0, 3.0], [1.0, 2.0, 0.5]));
nk_probe('gaminv', 'C', 'nout3_pcov', 3, @() gaminv([0.25, 0.75], 2.0, 1.5, pcov2, 0.05));
nk_probe('gaminv', 'D', 'out_of_01',  1, @() gaminv([-0.1, 0.5, 1.1], 2.0, 1.0));
nk_probe_err('gaminv', 'E', 'too_few_args',  1, @() gaminv(0.5));
nk_probe_err('gaminv', 'E', 'size_mismatch', 1, @() gaminv([0.2, 0.5], [1, 2, 3], 1));

%% 25. gamstat
nk_probe('gamstat', 'A', 'a_only',    2, @() gamstat(3.0));
nk_probe('gamstat', 'A', 'a_b_vec',   2, @() gamstat([1.5, 2.0, 4.0], [2.0, 0.5, 1.0]));
nk_probe('gamstat', 'C', 'nout1_m',   1, @() gamstat(2.0, 3.0));
nk_probe('gamstat', 'D', 'bad_param', 2, @() gamstat(-1.0, 2.0));
nk_probe_err('gamstat', 'E', 'no_args',       1, @() gamstat());
nk_probe_err('gamstat', 'E', 'size_mismatch', 2, @() gamstat([1, 2], [1, 2, 3]));

%% 26. gamfit
nk_probe('gamfit', 'A', 'phat_only', 1, @() gamfit(x_pos), 1e-6);
nk_probe('gamfit', 'B', 'alpha_01',  2, @() gamfit(x_pos, 0.1), 1e-5);
nk_probe('gamfit', 'B', 'cens_freq', 2, @() gamfit(x_pos, 0.05, cens_vec, freq_vec), 1e-5);
nk_probe('gamfit', 'C', 'nout2_pci', 2, @() gamfit(x_pos), 1e-5);
nk_probe_err('gamfit', 'E', 'no_args',  1, @() gamfit());
nk_probe_err('gamfit', 'E', 'neg_data', 1, @() gamfit([-1.0, 2.0, 3.0]));

%% 27. gamlike
nk_probe('gamlike', 'A', 'nlogl_only', 1, @() gamlike([2.0, 1.2], x_pos_c));
nk_probe('gamlike', 'B', 'cens_freq',  2, @() gamlike([2.0, 1.2], x_pos_c, cens_vec', freq_vec'));
nk_probe('gamlike', 'C', 'nout2_avar', 2, @() gamlike([2.0, 1.2], x_pos_c));
nk_probe_err('gamlike', 'E', 'too_few_args', 1, @() gamlike([2, 1]));
nk_probe_err('gamlike', 'E', 'bad_params',   1, @() gamlike(2.0, x_pos_c));

%% 28. gamrnd
nk_probe('gamrnd', 'A', 'degen_b0',  1, @() gamrnd(2.0, 0.0, [2, 2]));
nk_probe('gamrnd', 'B', 'stoch_vec', 1, @() h_chk_rnd(@() gamrnd(3.0, 0.5, [2500, 1]), 'double', [2500, 1], 0.0, Inf, 1.5, 0.1));
nk_probe('gamrnd', 'D', 'neg_a_nan', 1, @() gamrnd(-1.0, 2.0));
nk_probe_err('gamrnd', 'E', 'too_few_args',  1, @() gamrnd(2.0));
nk_probe_err('gamrnd', 'E', 'size_mismatch', 1, @() gamrnd([1, 2], [1, 2, 3]));

%% 29. betapdf
nk_probe('betapdf', 'A', 'sym_2_2',    1, @() betapdf(x_unit, 2.0, 2.0));
nk_probe('betapdf', 'A', 'skew_2_5',   1, @() betapdf(x_unit, 2.0, 5.0));
nk_probe('betapdf', 'A', 'bcast_vec',  1, @() betapdf([0.2, 0.5, 0.8], [1.0, 2.0, 3.0], [1.0, 4.0, 2.0]));
nk_probe('betapdf', 'D', 'outside_01', 1, @() betapdf([-0.5, 0.0, 0.5, 1.0, 1.5], 2.0, 3.0));
nk_probe('betapdf', 'D', 'single_in',  1, @() betapdf(single(x_unit), single(2.0), single(3.0)), 1e-6);
nk_probe_err('betapdf', 'E', 'too_few_args',  1, @() betapdf(0.5, 2.0));
nk_probe_err('betapdf', 'E', 'size_mismatch', 1, @() betapdf([0.2, 0.5], [1, 2, 3], 2));

%% 30. betacdf
nk_probe('betacdf', 'A', 'skew_2_5',   1, @() betacdf(x_unit, 2.0, 5.0));
nk_probe('betacdf', 'A', 'bcast_vec',  1, @() betacdf([0.2, 0.5, 0.8], [1.0, 2.0, 3.0], [3.0, 2.0, 1.5]));
nk_probe('betacdf', 'B', 'upper_tail', 1, @() betacdf(x_unit, 2.0, 5.0, 'upper'));
nk_probe('betacdf', 'D', 'outside_01', 1, @() betacdf([-1.0, 0.0, 0.5, 1.0, 2.0], 2.0, 3.0));
nk_probe_err('betacdf', 'E', 'too_few_args', 1, @() betacdf(0.5, 2.0));
nk_probe_err('betacdf', 'E', 'bad_flag',     1, @() betacdf(0.5, 2.0, 3.0, '__bad__'));

%% 31. betainv
nk_probe('betainv', 'A', 'p_grid',    1, @() betainv(p_grid, 2.0, 5.0));
nk_probe('betainv', 'A', 'bcast_vec', 1, @() betainv([0.25, 0.5, 0.75], [1.0, 2.0, 4.0], [1.0, 3.0, 2.0]));
nk_probe('betainv', 'D', 'out_of_01', 1, @() betainv([-0.1, 0.5, 1.1], 2.0, 3.0));
nk_probe('betainv', 'D', 'single_in', 1, @() betainv(single(p_int), single(2.0), single(3.0)), 1e-6);
nk_probe_err('betainv', 'E', 'too_few_args',  1, @() betainv(0.5, 2.0));
nk_probe_err('betainv', 'E', 'size_mismatch', 1, @() betainv([0.2, 0.5], [1, 2, 3], 2));

%% 32. betastat
nk_probe('betastat', 'A', 'scalar',    1, @() betastat(2.0, 5.0));
nk_probe('betastat', 'A', 'bcast_vec', 2, @() betastat([1.0, 2.0, 3.0], [1.0, 4.0, 2.0]));
nk_probe('betastat', 'C', 'nout2_mv',  2, @() betastat(2.0, 5.0));
nk_probe('betastat', 'D', 'bad_param', 2, @() betastat(-1.0, 2.0));
nk_probe_err('betastat', 'E', 'too_few_args',  1, @() betastat(2.0));
nk_probe_err('betastat', 'E', 'size_mismatch', 2, @() betastat([1, 2], [1, 2, 3]));

%% 33. betafit
nk_probe('betafit', 'A', 'phat_only', 1, @() betafit(x_unit), 1e-5);
nk_probe('betafit', 'B', 'alpha_01',  2, @() betafit(x_unit, 0.1), 1e-5);
nk_probe('betafit', 'C', 'nout2_pci', 2, @() betafit(x_unit), 1e-5);
nk_probe_err('betafit', 'E', 'no_args',   1, @() betafit());
nk_probe_err('betafit', 'E', 'out_of_01', 1, @() betafit([-0.1, 0.5, 1.2]));

%% 34. betalike
nk_probe('betalike', 'A', 'nlogl_only', 1, @() betalike([2.0, 2.5], x_unit_c));
nk_probe('betalike', 'C', 'nout2_avar', 2, @() betalike([2.0, 2.5], x_unit_c));
nk_probe_err('betalike', 'E', 'too_few_args', 1, @() betalike([2, 2]));
nk_probe_err('betalike', 'E', 'bad_params',   1, @() betalike(2.0, x_unit_c));

%% 35. betarnd
nk_probe('betarnd', 'B', 'stoch_2_2',  1, @() h_chk_rnd(@() betarnd(2.0, 2.0, [2500, 1]), 'double', [2500, 1], 0.0, 1.0, 0.5, 0.04));
nk_probe('betarnd', 'B', 'stoch_2_6',  1, @() h_chk_rnd(@() betarnd(2.0, 6.0, 2500, 1), 'double', [2500, 1], 0.0, 1.0, 0.25, 0.03));
nk_probe('betarnd', 'D', 'bad_a_nan',  1, @() betarnd(-1.0, 2.0));
nk_probe_err('betarnd', 'E', 'too_few_args',  1, @() betarnd(2.0));
nk_probe_err('betarnd', 'E', 'size_mismatch', 1, @() betarnd([1, 2], [1, 2, 3]));

%% 36. unifpdf
nk_probe('unifpdf', 'A', 'std_01',    1, @() unifpdf([-0.5, 0.0, 0.4, 1.0, 1.5]));
nk_probe('unifpdf', 'A', 'ab_bounds', 1, @() unifpdf([-3.0, -1.0, 2.0, 5.0], -2.0, 4.0));
nk_probe('unifpdf', 'A', 'bcast_vec', 1, @() unifpdf([0.5, 1.5, 2.5], [0.0, 1.0, 3.0], [1.0, 3.0, 5.0]));
nk_probe('unifpdf', 'D', 'a_ge_b_na', 1, @() unifpdf(1.0, 3.0, 1.0));
nk_probe_err('unifpdf', 'E', 'no_args',       1, @() unifpdf());
nk_probe_err('unifpdf', 'E', 'size_mismatch', 1, @() unifpdf([1, 2], [0, 0, 0], 1));

%% 37. unifcdf
nk_probe('unifcdf', 'A', 'std_01',     1, @() unifcdf([-0.5, 0.0, 0.25, 0.8, 1.5]));
nk_probe('unifcdf', 'A', 'ab_bounds',  1, @() unifcdf([-3.0, -1.0, 1.0, 5.0], -2.0, 4.0));
nk_probe('unifcdf', 'B', 'upper_tail', 1, @() unifcdf([-1.0, 1.0, 3.0], -2.0, 4.0, 'upper'));
nk_probe('unifcdf', 'D', 'a_ge_b_na',  1, @() unifcdf(1.0, 3.0, 2.0));
nk_probe_err('unifcdf', 'E', 'no_args',  1, @() unifcdf());
nk_probe_err('unifcdf', 'E', 'bad_flag', 1, @() unifcdf(0.5, 0.0, 1.0, '__bad__'));

%% 38. unifinv
nk_probe('unifinv', 'A', 'std_01',    1, @() unifinv(p_grid));
nk_probe('unifinv', 'A', 'ab_bounds', 1, @() unifinv(p_grid, -2.0, 6.0));
nk_probe('unifinv', 'A', 'bcast_vec', 1, @() unifinv([0.25, 0.5, 0.75], [0.0, -2.0, 10.0], [4.0, 2.0, 20.0]));
nk_probe('unifinv', 'D', 'out_of_01', 1, @() unifinv([-0.2, 0.5, 1.2], 0.0, 10.0));
nk_probe_err('unifinv', 'E', 'no_args',       1, @() unifinv());
nk_probe_err('unifinv', 'E', 'size_mismatch', 1, @() unifinv([0.2, 0.5], [0, 0, 0], 1));

%% 39. unifstat
nk_probe('unifstat', 'A', 'scalar',    1, @() unifstat(-2.0, 4.0));
nk_probe('unifstat', 'A', 'bcast_vec', 2, @() unifstat([0.0, -3.0], [6.0, 3.0]));
nk_probe('unifstat', 'C', 'nout2_mv',  2, @() unifstat(-2.0, 4.0));
nk_probe('unifstat', 'D', 'a_gt_b_na', 2, @() unifstat(4.0, 2.0));
nk_probe_err('unifstat', 'E', 'too_few_args',  1, @() unifstat(0.0));
nk_probe_err('unifstat', 'E', 'size_mismatch', 2, @() unifstat([1, 2], [3, 4, 5]));

%% 40. unifit
nk_probe('unifit', 'A', 'vec_ab',     2, @() unifit([-1.5, 0.0, 2.0, 3.5, 4.5]));
nk_probe('unifit', 'A', 'mat_cols',   2, @() unifit([1.0, 10.0; 2.0, 20.0; 5.0, 30.0]));
nk_probe('unifit', 'B', 'alpha_01',   4, @() unifit([-1.0, 0.5, 2.0, 3.0, 5.0], 0.1));
nk_probe('unifit', 'C', 'nout1_a',    1, @() unifit(x_pos));
nk_probe('unifit', 'C', 'nout4_full', 4, @() unifit(x_pos));
nk_probe_err('unifit', 'E', 'no_args',   1, @() unifit());
nk_probe_err('unifit', 'E', 'too_many_outs', 5, @() unifit(x_pos));

%% 41. unifrnd
nk_probe('unifrnd', 'A', 'degen_a_eq_b', 1, @() unifrnd(3.5, 3.5, [2, 3]));
nk_probe('unifrnd', 'B', 'stoch_vec',    1, @() h_chk_rnd(@() unifrnd(-2.0, 6.0, 2500, 1), 'double', [2500, 1], -2.0, 6.0, 2.0, 0.15));
nk_probe('unifrnd', 'D', 'a_gt_b_nan',   1, @() unifrnd(5.0, 2.0));
nk_probe_err('unifrnd', 'E', 'too_few_args',  1, @() unifrnd(0.0));
nk_probe_err('unifrnd', 'E', 'size_mismatch', 1, @() unifrnd([1, 2], [3, 4, 5]));

%% 42. raylpdf
nk_probe('raylpdf', 'A', 'b_1_5',     1, @() raylpdf(x_pos, 1.5));
nk_probe('raylpdf', 'A', 'bcast_vec', 1, @() raylpdf([0.5, 1.0, 2.0], [1.0, 2.0, 0.5]));
nk_probe('raylpdf', 'D', 'neg_zero',  1, @() raylpdf([-1.0, 0.0, 1.0], 2.0));
nk_probe('raylpdf', 'D', 'single_in', 1, @() raylpdf(single(x_pos), single(1.5)), 1e-6);
nk_probe_err('raylpdf', 'E', 'no_args',       1, @() raylpdf());
nk_probe_err('raylpdf', 'E', 'size_mismatch', 1, @() raylpdf([1, 2], [1, 2, 3]));

%% 43. raylcdf
nk_probe('raylcdf', 'A', 'b_1_5',      1, @() raylcdf(x_pos, 1.5));
nk_probe('raylcdf', 'A', 'bcast_vec',  1, @() raylcdf([0.5, 1.0, 2.0], [1.0, 2.0, 0.5]));
nk_probe('raylcdf', 'B', 'upper_tail', 1, @() raylcdf(x_pos, 1.5, 'upper'));
nk_probe('raylcdf', 'D', 'neg_inf_x',  1, @() raylcdf([-1.0, 0.0, Inf, NaN], 2.0));
nk_probe_err('raylcdf', 'E', 'no_args',  1, @() raylcdf());
nk_probe_err('raylcdf', 'E', 'bad_flag', 1, @() raylcdf(1.0, 2.0, '__bad__'));

%% 44. raylinv
nk_probe('raylinv', 'A', 'p_grid',    1, @() raylinv(p_grid, 1.5));
nk_probe('raylinv', 'A', 'bcast_vec', 1, @() raylinv([0.25, 0.5, 0.75], [1.0, 2.0, 3.0]));
nk_probe('raylinv', 'D', 'out_of_01', 1, @() raylinv([-0.1, 0.5, 1.1], 2.0));
nk_probe_err('raylinv', 'E', 'no_args',       1, @() raylinv());
nk_probe_err('raylinv', 'E', 'size_mismatch', 1, @() raylinv([0.2, 0.5], [1, 2, 3]));

%% 45. raylstat
nk_probe('raylstat', 'A', 'scalar',   1, @() raylstat(2.0));
nk_probe('raylstat', 'A', 'vec_b',    2, @() raylstat([0.5, 1.0, 3.0]));
nk_probe('raylstat', 'C', 'nout2_mv', 2, @() raylstat(2.0));
nk_probe('raylstat', 'D', 'neg_b_na', 2, @() raylstat(-1.0));
nk_probe_err('raylstat', 'E', 'no_args',       1, @() raylstat());
nk_probe_err('raylstat', 'E', 'too_many_outs', 3, @() raylstat(2.0));

%% 46. raylfit
nk_probe('raylfit', 'A', 'phat_only', 1, @() raylfit(x_pos));
nk_probe('raylfit', 'B', 'alpha_01',  2, @() raylfit(x_pos, 0.1));
nk_probe('raylfit', 'C', 'nout2_pci', 2, @() raylfit(x_pos));
nk_probe_err('raylfit', 'E', 'no_args',   1, @() raylfit());
nk_probe_err('raylfit', 'E', 'too_many_outs', 3, @() raylfit(x_pos));

%% 47. raylrnd
nk_probe('raylrnd', 'A', 'degen_b0',  1, @() raylrnd(0.0, [1, 4]));
nk_probe('raylrnd', 'B', 'stoch_vec', 1, @() h_chk_rnd(@() raylrnd(2.0, [2500, 1]), 'double', [2500, 1], 0.0, Inf, 2.0 * sqrt(pi / 2), 0.12));
nk_probe('raylrnd', 'D', 'neg_b_nan', 1, @() raylrnd(-1.0));
nk_probe_err('raylrnd', 'E', 'no_args',  1, @() raylrnd());
nk_probe_err('raylrnd', 'E', 'bad_size', 1, @() raylrnd([1, 2], [3, 3]));

%% 48. wblpdf
nk_probe('wblpdf', 'A', 'std_1_1',   1, @() wblpdf(x_pos));
nk_probe('wblpdf', 'A', 'a_b',       1, @() wblpdf(x_pos, 2.0, 1.5));
nk_probe('wblpdf', 'A', 'bcast_vec', 1, @() wblpdf([0.5, 1.0, 2.0], [1.0, 2.0, 3.0], [1.5, 2.0, 0.8]));
nk_probe('wblpdf', 'D', 'neg_zero',  1, @() wblpdf([-1.0, 0.0, 1.0], 2.0, 1.5));
nk_probe('wblpdf', 'D', 'single_in', 1, @() wblpdf(single(x_pos), single(2.0), single(1.5)), 1e-6);
nk_probe_err('wblpdf', 'E', 'no_args',       1, @() wblpdf());
nk_probe_err('wblpdf', 'E', 'size_mismatch', 1, @() wblpdf([1, 2], [1, 2, 3], 1));

%% 49. wblcdf
nk_probe('wblcdf', 'A', 'std_1_1',    1, @() wblcdf(x_pos));
nk_probe('wblcdf', 'A', 'a_b',        1, @() wblcdf(x_pos, 2.0, 1.5));
nk_probe('wblcdf', 'B', 'upper_tail', 1, @() wblcdf(x_pos, 2.0, 1.5, 'upper'));
nk_probe('wblcdf', 'C', 'nout3_pcov', 3, @() wblcdf([1.0, 3.0], 2.0, 1.5, pcov2, 0.05));
nk_probe('wblcdf', 'D', 'neg_inf_x',  1, @() wblcdf([-1.0, 0.0, Inf, NaN], 2.0, 1.5));
nk_probe_err('wblcdf', 'E', 'no_args',  1, @() wblcdf());
nk_probe_err('wblcdf', 'E', 'bad_flag', 1, @() wblcdf(1.0, 2.0, 1.5, '__bad__'));

%% 50. wblinv
nk_probe('wblinv', 'A', 'std_1_1',    1, @() wblinv(p_grid));
nk_probe('wblinv', 'A', 'a_b',        1, @() wblinv(p_int, 2.0, 1.5));
nk_probe('wblinv', 'C', 'nout3_pcov', 3, @() wblinv([0.25, 0.75], 2.0, 1.5, pcov2, 0.05));
nk_probe('wblinv', 'D', 'out_of_01',  1, @() wblinv([-0.1, 0.5, 1.1], 2.0, 1.5));
nk_probe_err('wblinv', 'E', 'no_args',       1, @() wblinv());
nk_probe_err('wblinv', 'E', 'size_mismatch', 1, @() wblinv([0.2, 0.5], [1, 2, 3], 1));

%% 51. wblstat
nk_probe('wblstat', 'A', 'scalar',    1, @() wblstat(2.0, 1.5));
nk_probe('wblstat', 'A', 'bcast_vec', 2, @() wblstat([1.0, 2.0, 3.0], [1.0, 2.0, 0.5]));
nk_probe('wblstat', 'C', 'nout2_mv',  2, @() wblstat(2.0, 1.5));
nk_probe('wblstat', 'D', 'bad_param', 2, @() wblstat(-1.0, 1.5));
nk_probe_err('wblstat', 'E', 'too_few_args',  1, @() wblstat(2.0));
nk_probe_err('wblstat', 'E', 'size_mismatch', 2, @() wblstat([1, 2], [1, 2, 3]));

%% 52. wblfit
nk_probe('wblfit', 'A', 'phat_only', 1, @() wblfit(x_pos), 1e-5);
nk_probe('wblfit', 'B', 'alpha_01',  2, @() wblfit(x_pos, 0.1), 1e-5);
nk_probe('wblfit', 'B', 'cens_freq', 2, @() wblfit(x_pos, 0.05, cens_vec, freq_vec), 1e-5);
nk_probe('wblfit', 'C', 'nout2_pci', 2, @() wblfit(x_pos), 1e-5);
nk_probe_err('wblfit', 'E', 'no_args',   1, @() wblfit());
nk_probe_err('wblfit', 'E', 'zero_data', 1, @() wblfit([0.0, 1.0, 2.0]));

%% 53. wbllike
nk_probe('wbllike', 'A', 'nlogl_only', 1, @() wbllike([2.0, 1.5], x_pos_c));
nk_probe('wbllike', 'B', 'cens_freq',  2, @() wbllike([2.0, 1.5], x_pos_c, cens_vec', freq_vec'));
nk_probe('wbllike', 'C', 'nout2_avar', 2, @() wbllike([2.0, 1.5], x_pos_c));
nk_probe_err('wbllike', 'E', 'too_few_args', 1, @() wbllike([2, 1.5]));
nk_probe_err('wbllike', 'E', 'bad_params',   1, @() wbllike(2.0, x_pos_c));

%% 54. wblrnd
nk_probe('wblrnd', 'B', 'stoch_2_2', 1, @() h_chk_rnd(@() wblrnd(2.0, 2.0, [2500, 1]), 'double', [2500, 1], 0.0, Inf, sqrt(pi), 0.1));
nk_probe('wblrnd', 'D', 'neg_a_nan', 1, @() wblrnd(-1.0, 2.0));
nk_probe_err('wblrnd', 'E', 'too_few_args',  1, @() wblrnd(2.0));
nk_probe_err('wblrnd', 'E', 'size_mismatch', 1, @() wblrnd([1, 2], [1, 2, 3]));

%% 55. pdf
nk_probe('pdf', 'A', 'normal_name', 1, @() pdf('Normal', x_norm, 0.5, 1.5));
nk_probe('pdf', 'B', 'gamma_name',  1, @() pdf('Gamma', x_pos, 2.0, 1.5));
nk_probe('pdf', 'B', 'beta_name',   1, @() pdf('Beta', x_unit, 2.0, 3.0));
nk_probe('pdf', 'B', 'bino_name',   1, @() pdf('Binomial', 0:4, 4, 0.25));
nk_probe('pdf', 'B', 'weibull_str', 1, @() pdf("Weibull", x_pos, 2.0, 1.5));
nk_probe('pdf', 'D', 'probdist_in', 1, @() pdf(fitdist(x_pos_c, 'Exponential'), [0.5, 1.5, 3.0]));
nk_probe_err('pdf', 'E', 'too_few_args', 1, @() pdf('Normal'));
nk_probe_err('pdf', 'E', 'unknown_dist', 1, @() pdf('__bad_dist__', 1.0, 0.0, 1.0));

%% 56. cdf
nk_probe('cdf', 'A', 'normal_name', 1, @() cdf('Normal', x_norm, 0.5, 1.5));
nk_probe('cdf', 'B', 'norm_upper',  1, @() cdf('Normal', x_norm, 0.5, 1.5, 'upper'));
nk_probe('cdf', 'B', 'exp_upper',   1, @() cdf('Exponential', x_pos, 2.0, 'upper'));
nk_probe('cdf', 'B', 'poiss_name',  1, @() cdf('Poisson', 0:5, 2.5));
nk_probe('cdf', 'D', 'probdist_in', 1, @() cdf(fitdist(x_pos_c, 'Exponential'), [0.5, 1.5, 3.0]));
nk_probe_err('cdf', 'E', 'too_few_args', 1, @() cdf('Normal'));
nk_probe_err('cdf', 'E', 'unknown_dist', 1, @() cdf('__bad_dist__', 1.0, 0.0, 1.0));

%% 57. icdf
nk_probe('icdf', 'A', 'normal_name', 1, @() icdf('Normal', p_int, 1.0, 2.0));
nk_probe('icdf', 'B', 'unif_name',   1, @() icdf('Uniform', p_grid, -2.0, 4.0));
nk_probe('icdf', 'B', 'chi2_name',   1, @() icdf('Chisquare', p_int, 4));
nk_probe('icdf', 'D', 'probdist_in', 1, @() icdf(fitdist(x_pos_c, 'Exponential'), [0.25, 0.5, 0.75]));
nk_probe_err('icdf', 'E', 'too_few_args', 1, @() icdf('Normal'));
nk_probe_err('icdf', 'E', 'unknown_dist', 1, @() icdf('__bad_dist__', 0.5, 0.0, 1.0));

%% 58. mle
nk_probe('mle', 'A', 'default_norm', 1, @() mle(x_norm));
nk_probe('mle', 'B', 'dist_exp',     2, @() mle(x_pos, 'distribution', 'Exponential'));
nk_probe('mle', 'B', 'dist_poiss',   2, @() mle([1, 3, 2, 4, 2, 5], 'distribution', 'Poisson', 'Alpha', 0.1));
nk_probe('mle', 'B', 'dist_bino',    2, @() mle([2, 4, 3, 5, 1], 'distribution', 'Binomial', 'NTrials', 6), 1e-5);
nk_probe('mle', 'B', 'custom_pdf',   1, @() mle(x_pos, 'pdf', @(x, m) exppdf(x, m), 'start', 1.5, 'LowerBound', 0.01), 1e-4);
nk_probe('mle', 'C', 'nout2_pci',    2, @() mle(x_norm));
nk_probe_err('mle', 'E', 'no_args',      1, @() mle());
nk_probe_err('mle', 'E', 'unknown_dist', 1, @() mle(x_norm, 'distribution', '__bad__'));

%% 59. random
nk_probe('random', 'A', 'degen_norm', 1, @() random('Normal', [1.5, -2.0], 0.0));
nk_probe('random', 'A', 'degen_bino', 1, @() random('Binomial', 5, 1.0, [1, 3]));
nk_probe('random', 'B', 'stoch_exp',  1, @() h_chk_rnd(@() random('Exponential', 2.0, [2500, 1]), 'double', [2500, 1], 0.0, Inf, 2.0, 0.15));
nk_probe('random', 'D', 'probdist',   1, @() h_chk_rnd(@() random(fitdist(x_pos_c, 'Exponential'), 2000, 1), 'double', [2000, 1], 0.0, Inf, mean(x_pos_c), 0.2));
nk_probe_err('random', 'E', 'no_args',      1, @() random());
nk_probe_err('random', 'E', 'unknown_dist', 1, @() random('__bad_dist__', 1.0));

%% 60. fitdist
nk_probe('fitdist', 'A', 'obj_normal',  1, @() fitdist(x_norm', 'Normal'));
nk_probe('fitdist', 'B', 'unbox_norm',  1, @() h_fitdist_unbox(x_norm', 'Normal', [-1.0, 0.0, 1.0]));
nk_probe('fitdist', 'B', 'unbox_exp',   1, @() h_fitdist_unbox(x_pos_c, 'Exponential', [0.5, 2.0]));
nk_probe('fitdist', 'B', 'unbox_gamma', 1, @() h_fitdist_unbox(x_pos_c, 'Gamma', [1.0, 3.0]), 1e-5);
nk_probe('fitdist', 'B', 'cens_freq',   1, @() h_fitdist_cf(x_pos_c, 'Exponential', cens_vec', freq_vec'));
nk_probe('fitdist', 'B', 'by_group',    1, @() fitdist([1; 2; 3; 10; 11; 12], 'Normal', 'By', [1; 1; 1; 2; 2; 2]));
nk_probe_err('fitdist', 'E', 'too_few_args', 1, @() fitdist(x_norm'));
nk_probe_err('fitdist', 'E', 'row_vec_err',  1, @() fitdist(x_norm, 'Normal'));
nk_probe_err('fitdist', 'E', 'unknown_dist', 1, @() fitdist(x_norm', '__bad__'));

%% Local deterministic stochastic & OOP unboxing helpers
function out = h_chk_rnd(fn_thunk, exp_cls, exp_sz, lo, hi, exp_mean, mean_tol)
    rng(42, 'twister');
    X = fn_thunk();
    xd = double(X(:));
    ok = strcmp(class(X), exp_cls) && isequal(size(X), exp_sz) && ...
         all(isfinite(xd)) && all(xd >= lo) && all(xd <= hi) && ...
         abs(mean(xd) - exp_mean) <= mean_tol;
    out = {class(X), size(X), ok};
end

function out = h_fitdist_unbox(x_col, dist_name, xq)
    pd = fitdist(x_col, dist_name);
    out = {pd.DistributionName, pd.ParameterValues, pdf(pd, xq), cdf(pd, xq), icdf(pd, [0.25, 0.5, 0.75])};
end

function out = h_fitdist_cf(x_col, dist_name, cens, freq)
    pd = fitdist(x_col, dist_name, 'Censoring', cens, 'Frequency', freq);
    out = {pd.DistributionName, pd.ParameterValues};
end
