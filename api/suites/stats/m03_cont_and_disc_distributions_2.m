% SPDX-License-Identifier: 0BSD
% MATLAB R2025b 5-Axis API Conformance Suite — Stats 03: Continuous Part 2, Discrete & Multivariate
% Families: chi2, t, f, ev, gev, gp, ncf, nct, ncx2, bino, poiss, geo, hyge, nbin, unid,
%           mvn*, mvt*, mn*, wishrnd, iwishrnd, copulapdf, copulacdf, randg

F = nk_api_fixtures();

x_pos  = [0.25, 0.5, 1.0, 2.5, 5.0, 8.0];
x_real = [-2.5, -1.0, 0.0, 1.25, 3.0];
p_grid = [0.0, 0.05, 0.25, 0.5, 0.75, 0.95, 1.0];
p_int  = [0.05, 0.25, 0.5, 0.75, 0.95];
pcov2  = [0.04, 0.005; 0.005, 0.02];

% Smooth deterministic quantile samples for iterative MLE fits
q15      = (1:15)' / 16;
ev_samp  = evinv(q15, 1.5, 0.8);
gev_samp = gevinv(q15, 0.1, 1.5, 2.0);
gp_samp  = gpinv(q15, 0.1, 1.5, 0.0);
nbin_dat = [0, 1, 0, 3, 8, 2, 12, 1, 5, 0, 7, 1];

% Multivariate & Copula fixtures
mv_X   = [0.0, 0.0; 1.0, -0.5; -0.5, 1.5];
mv_mu  = [0.5, -0.25];
mv_Sig = [1.5, 0.4; 0.4, 1.2];
mv_Cor = [1.0, 0.4; 0.4, 1.0];
cop_u  = [0.2, 0.3; 0.5, 0.6; 0.8, 0.4; 0.35, 0.75];

%% 1. chi2pdf
nk_probe('chi2pdf', 'A', 'v4',        1, @() chi2pdf(x_pos, 4));
nk_probe('chi2pdf', 'A', 'bcast_vec', 1, @() chi2pdf([0.5, 1.5, 3.0], [1, 3, 6]));
nk_probe('chi2pdf', 'D', 'neg_zero',  1, @() chi2pdf([-1.0, 0.0, 2.0], 3));
nk_probe('chi2pdf', 'D', 'single_in', 1, @() chi2pdf(single(x_pos), single(4)), 1e-6);
nk_probe_err('chi2pdf', 'E', 'too_few_args',  1, @() chi2pdf(1.0));
nk_probe_err('chi2pdf', 'E', 'size_mismatch', 1, @() chi2pdf([1, 2], [1, 2, 3]));

%% 2. chi2cdf
nk_probe('chi2cdf', 'A', 'v4',         1, @() chi2cdf(x_pos, 4));
nk_probe('chi2cdf', 'B', 'upper_tail', 1, @() chi2cdf(x_pos, 4, 'upper'));
nk_probe('chi2cdf', 'D', 'neg_inf_x',  1, @() chi2cdf([-1.0, 0.0, Inf, NaN], 4));
nk_probe_err('chi2cdf', 'E', 'too_few_args', 1, @() chi2cdf(1.0));
nk_probe_err('chi2cdf', 'E', 'bad_flag',     1, @() chi2cdf(2.0, 4, '__bad__'));

%% 3. chi2inv
nk_probe('chi2inv', 'A', 'p_grid',    1, @() chi2inv(p_grid, 4));
nk_probe('chi2inv', 'A', 'bcast_vec', 1, @() chi2inv([0.25, 0.5, 0.75], [2, 4, 8]));
nk_probe('chi2inv', 'D', 'out_of_01', 1, @() chi2inv([-0.1, 0.5, 1.1], 4));
nk_probe_err('chi2inv', 'E', 'too_few_args',  1, @() chi2inv(0.5));
nk_probe_err('chi2inv', 'E', 'size_mismatch', 1, @() chi2inv([0.2, 0.5], [1, 2, 3]));

%% 4. chi2stat
nk_probe('chi2stat', 'A', 'scalar',   1, @() chi2stat(5));
nk_probe('chi2stat', 'C', 'nout2_mv', 2, @() chi2stat([2, 5, 10]));
nk_probe('chi2stat', 'D', 'bad_v_na', 2, @() chi2stat(-2));
nk_probe_err('chi2stat', 'E', 'no_args',       1, @() chi2stat());
nk_probe_err('chi2stat', 'E', 'too_many_outs', 3, @() chi2stat(4));

%% 5. chi2rnd
nk_probe('chi2rnd', 'B', 'stoch_v4', 1, @() h_chk_rnd(@() chi2rnd(4, [2500, 1]), 'double', [2500, 1], 0.0, Inf, 4.0, 0.2));
nk_probe('chi2rnd', 'D', 'neg_v_na', 1, @() chi2rnd(-1));
nk_probe_err('chi2rnd', 'E', 'no_args',  1, @() chi2rnd());
nk_probe_err('chi2rnd', 'E', 'bad_size', 1, @() chi2rnd([2, 4], [3, 3]));

%% 6. tpdf
nk_probe('tpdf', 'A', 'v5',        1, @() tpdf(x_real, 5));
nk_probe('tpdf', 'A', 'bcast_vec', 1, @() tpdf([-1.0, 0.0, 2.0], [1, 5, 20]));
nk_probe('tpdf', 'D', 'inf_nan_x', 1, @() tpdf([-Inf, 0.0, Inf, NaN], 4));
nk_probe('tpdf', 'D', 'single_in', 1, @() tpdf(single(x_real), single(5)), 1e-6);
nk_probe_err('tpdf', 'E', 'too_few_args',  1, @() tpdf(0.0));
nk_probe_err('tpdf', 'E', 'size_mismatch', 1, @() tpdf([1, 2], [1, 2, 3]));

%% 7. tcdf
nk_probe('tcdf', 'A', 'v5',         1, @() tcdf(x_real, 5));
nk_probe('tcdf', 'B', 'upper_tail', 1, @() tcdf(x_real, 5, 'upper'));
nk_probe('tcdf', 'D', 'v_inf_norm', 1, @() tcdf([-1.0, 0.0, 1.0], Inf));
nk_probe_err('tcdf', 'E', 'too_few_args', 1, @() tcdf(0.0));
nk_probe_err('tcdf', 'E', 'bad_flag',     1, @() tcdf(0.0, 5, '__bad__'));

%% 8. tinv
nk_probe('tinv', 'A', 'p_grid',    1, @() tinv(p_grid, 5));
nk_probe('tinv', 'A', 'bcast_vec', 1, @() tinv([0.1, 0.5, 0.9], [2, 5, 30]));
nk_probe('tinv', 'D', 'out_of_01', 1, @() tinv([-0.1, 0.5, 1.1], 5));
nk_probe_err('tinv', 'E', 'too_few_args',  1, @() tinv(0.5));
nk_probe_err('tinv', 'E', 'size_mismatch', 1, @() tinv([0.2, 0.5], [1, 2, 3]));

%% 9. tstat
nk_probe('tstat', 'A', 'v5_m',     1, @() tstat(5));
nk_probe('tstat', 'C', 'nout2_mv', 2, @() tstat([5, 10]));
nk_probe('tstat', 'D', 'v1_2_lim', 2, @() tstat([1, 2, 4]));
nk_probe_err('tstat', 'E', 'no_args',       1, @() tstat());
nk_probe_err('tstat', 'E', 'too_many_outs', 3, @() tstat(5));

%% 10. trnd
nk_probe('trnd', 'B', 'stoch_v6', 1, @() h_chk_rnd(@() trnd(6, [2500, 1]), 'double', [2500, 1], -Inf, Inf, 0.0, 0.1));
nk_probe('trnd', 'D', 'neg_v_na', 1, @() trnd(-2));
nk_probe_err('trnd', 'E', 'no_args',  1, @() trnd());
nk_probe_err('trnd', 'E', 'bad_size', 1, @() trnd([2, 4], [3, 3]));

%% 11. fpdf
nk_probe('fpdf', 'A', 'v_5_10',    1, @() fpdf(x_pos, 5, 10));
nk_probe('fpdf', 'A', 'bcast_vec', 1, @() fpdf([0.5, 1.0, 2.5], [2, 5, 8], [6, 10, 15]));
nk_probe('fpdf', 'D', 'neg_zero',  1, @() fpdf([-1.0, 0.0, 1.5], 4, 8));
nk_probe_err('fpdf', 'E', 'too_few_args',  1, @() fpdf(1.0, 5));
nk_probe_err('fpdf', 'E', 'size_mismatch', 1, @() fpdf([1, 2], [2, 4, 6], 10));

%% 12. fcdf
nk_probe('fcdf', 'A', 'v_5_10',     1, @() fcdf(x_pos, 5, 10));
nk_probe('fcdf', 'B', 'upper_tail', 1, @() fcdf(x_pos, 5, 10, 'upper'));
nk_probe('fcdf', 'D', 'neg_inf_x',  1, @() fcdf([-1.0, 0.0, Inf, NaN], 5, 10));
nk_probe_err('fcdf', 'E', 'too_few_args', 1, @() fcdf(1.0, 5));
nk_probe_err('fcdf', 'E', 'bad_flag',     1, @() fcdf(1.0, 5, 10, '__bad__'));

%% 13. finv
nk_probe('finv', 'A', 'p_grid',    1, @() finv(p_grid, 5, 10));
nk_probe('finv', 'A', 'bcast_vec', 1, @() finv([0.25, 0.5, 0.75], [3, 5, 8], [10, 12, 20]));
nk_probe('finv', 'D', 'out_of_01', 1, @() finv([-0.1, 0.5, 1.1], 5, 10));
nk_probe_err('finv', 'E', 'too_few_args',  1, @() finv(0.5, 5));
nk_probe_err('finv', 'E', 'size_mismatch', 1, @() finv([0.2, 0.5], [3, 5, 8], 10));

%% 14. fstat
nk_probe('fstat', 'A', 'scalar',   1, @() fstat(5, 10));
nk_probe('fstat', 'C', 'nout2_mv', 2, @() fstat([4, 6], [8, 12]));
nk_probe('fstat', 'D', 'small_v2', 2, @() fstat([4, 4], [2, 4]));
nk_probe_err('fstat', 'E', 'too_few_args',  1, @() fstat(5));
nk_probe_err('fstat', 'E', 'size_mismatch', 2, @() fstat([2, 4], [6, 8, 10]));

%% 15. frnd
nk_probe('frnd', 'B', 'stoch_6_12', 1, @() h_chk_rnd(@() frnd(6, 12, [2500, 1]), 'double', [2500, 1], 0.0, Inf, 1.2, 0.12));
nk_probe('frnd', 'D', 'neg_v_nan',  1, @() frnd(-2, 5));
nk_probe_err('frnd', 'E', 'too_few_args',  1, @() frnd(5));
nk_probe_err('frnd', 'E', 'size_mismatch', 1, @() frnd([2, 4], [6, 8, 10]));

%% 16. evpdf
nk_probe('evpdf', 'A', 'std_0_1',  1, @() evpdf(x_real));
nk_probe('evpdf', 'A', 'mu_sigma', 1, @() evpdf(x_real, 1.0, 2.0));
nk_probe('evpdf', 'D', 'bad_sig',  1, @() evpdf(0.0, 0.0, -1.0));
nk_probe_err('evpdf', 'E', 'no_args',       1, @() evpdf());
nk_probe_err('evpdf', 'E', 'size_mismatch', 1, @() evpdf([1, 2], [1, 2, 3], 1));

%% 17. evcdf
nk_probe('evcdf', 'A', 'std_0_1',    1, @() evcdf(x_real));
nk_probe('evcdf', 'A', 'mu_sigma',   1, @() evcdf(x_real, 1.0, 2.0));
nk_probe('evcdf', 'B', 'upper_tail', 1, @() evcdf(x_real, 1.0, 2.0, 'upper'));
nk_probe('evcdf', 'C', 'nout3_pcov', 3, @() evcdf([0.0, 1.5], 1.0, 0.8, pcov2, 0.05));
nk_probe_err('evcdf', 'E', 'no_args',  1, @() evcdf());
nk_probe_err('evcdf', 'E', 'bad_flag', 1, @() evcdf(0.0, 0.0, 1.0, '__bad__'));

%% 18. evinv
nk_probe('evinv', 'A', 'std_0_1',    1, @() evinv(p_grid));
nk_probe('evinv', 'A', 'mu_sigma',   1, @() evinv(p_int, 1.0, 2.0));
nk_probe('evinv', 'C', 'nout3_pcov', 3, @() evinv([0.25, 0.75], 1.0, 0.8, pcov2, 0.05));
nk_probe_err('evinv', 'E', 'no_args',       1, @() evinv());
nk_probe_err('evinv', 'E', 'size_mismatch', 1, @() evinv([0.2, 0.5], [1, 2, 3], 1));

%% 19. evstat
nk_probe('evstat', 'A', 'scalar',   1, @() evstat(1.5, 0.8));
nk_probe('evstat', 'C', 'nout2_mv', 2, @() evstat([0.0, 2.0], [1.0, 0.5]));
nk_probe('evstat', 'D', 'bad_sig',  2, @() evstat(1.0, -1.0));
nk_probe_err('evstat', 'E', 'too_few_args',  1, @() evstat(1.0));
nk_probe_err('evstat', 'E', 'size_mismatch', 2, @() evstat([1, 2], [1, 2, 3]));

%% 20. evfit
nk_probe('evfit', 'A', 'phat_only', 1, @() evfit(ev_samp), 1e-5);
nk_probe('evfit', 'B', 'alpha_01',  2, @() evfit(ev_samp, 0.1), 1e-5);
nk_probe('evfit', 'C', 'nout2_pci', 2, @() evfit(ev_samp), 1e-5);
nk_probe_err('evfit', 'E', 'no_args',   1, @() evfit());
nk_probe_err('evfit', 'E', 'cens_mismatch', 2, @() evfit(ev_samp, 0.05, [0; 1]));

%% 21. evlike
nk_probe('evlike', 'A', 'nlogl_only', 1, @() evlike([1.5, 0.8], ev_samp));
nk_probe('evlike', 'C', 'nout2_avar', 2, @() evlike([1.5, 0.8], ev_samp));
nk_probe_err('evlike', 'E', 'too_few_args', 1, @() evlike([1.5, 0.8]));
nk_probe_err('evlike', 'E', 'bad_params',   1, @() evlike(1.5, ev_samp));

%% 22. evrnd
nk_probe('evrnd', 'A', 'degen_sig0', 1, @() evrnd([2.0, -1.0], 0.0));
nk_probe('evrnd', 'B', 'stoch_vec',  1, @() h_chk_rnd(@() evrnd(2.0, 0.5, [2500, 1]), 'double', [2500, 1], -Inf, Inf, evstat(2.0, 0.5), 0.08));
nk_probe('evrnd', 'D', 'neg_sig_na', 1, @() evrnd(0.0, -1.0));
nk_probe_err('evrnd', 'E', 'too_few_args',  1, @() evrnd(0.0));
nk_probe_err('evrnd', 'E', 'size_mismatch', 1, @() evrnd([1, 2], [1, 2, 3]));

%% 23. gevpdf
nk_probe('gevpdf', 'A', 'k0_gumbel', 1, @() gevpdf(x_real, 0.0, 1.5, 0.5));
nk_probe('gevpdf', 'A', 'k_pos_neg', 1, @() gevpdf([0.0, 1.0, 2.0], [-0.2, 0.0, 0.3], [1.0, 1.5, 2.0], [0.0, 0.5, 1.0]));
nk_probe('gevpdf', 'D', 'bad_sig',   1, @() gevpdf(1.0, 0.1, -1.0, 0.0));
nk_probe_err('gevpdf', 'E', 'no_args',       1, @() gevpdf());
nk_probe_err('gevpdf', 'E', 'size_mismatch', 1, @() gevpdf([1, 2], [0.1, 0.2, 0.3], 1.0, 0.0));

%% 24. gevcdf
nk_probe('gevcdf', 'A', 'k_pos',      1, @() gevcdf(x_real, 0.2, 1.5, 0.5));
nk_probe('gevcdf', 'A', 'k0_gumbel',  1, @() gevcdf(x_real, 0.0, 1.0, 0.0));
nk_probe('gevcdf', 'B', 'upper_tail', 1, @() gevcdf(x_real, 0.2, 1.5, 0.5, 'upper'));
nk_probe_err('gevcdf', 'E', 'no_args',  1, @() gevcdf());
nk_probe_err('gevcdf', 'E', 'bad_flag', 1, @() gevcdf(1.0, 0.1, 1.0, 0.0, '__bad__'));

%% 25. gevinv
nk_probe('gevinv', 'A', 'k_pos',    1, @() gevinv(p_grid, 0.2, 1.5, 0.5));
nk_probe('gevinv', 'A', 'k0_gumb',  1, @() gevinv(p_int, 0.0, 1.0, 0.0));
nk_probe('gevinv', 'D', 'out_01',   1, @() gevinv([-0.1, 0.5, 1.1], 0.2, 1.5, 0.5));
nk_probe_err('gevinv', 'E', 'no_args',       1, @() gevinv());
nk_probe_err('gevinv', 'E', 'size_mismatch', 1, @() gevinv([0.2, 0.5], [0.1, 0.2, 0.3], 1.0, 0.0));

%% 26. gevstat
nk_probe('gevstat', 'A', 'k_0_1',    1, @() gevstat(0.1, 1.5, 2.0));
nk_probe('gevstat', 'C', 'nout2_mv', 2, @() gevstat([-0.2, 0.0, 0.2], [1.0, 1.5, 2.0], [0.0, 1.0, 2.0]));
nk_probe('gevstat', 'D', 'k_heavy',  2, @() gevstat([0.6, 1.2], [1.0, 1.0], [0.0, 0.0]));
nk_probe_err('gevstat', 'E', 'too_few_args',  1, @() gevstat(0.1, 1.0));
nk_probe_err('gevstat', 'E', 'size_mismatch', 2, @() gevstat([0.1, 0.2], [1, 2, 3], 0));

%% 27. gevfit
nk_probe('gevfit', 'A', 'phat_only', 1, @() gevfit(gev_samp), 1e-4);
nk_probe('gevfit', 'B', 'alpha_01',  2, @() gevfit(gev_samp, 0.1), 1e-4);
nk_probe('gevfit', 'C', 'nout2_pci', 2, @() gevfit(gev_samp), 1e-4);
nk_probe_err('gevfit', 'E', 'no_args',   1, @() gevfit());
nk_probe_err('gevfit', 'E', 'too_many_outs', 3, @() gevfit(gev_samp));

%% 28. gevlike
nk_probe('gevlike', 'A', 'nlogl_only', 1, @() gevlike([0.1, 1.5, 2.0], gev_samp));
nk_probe('gevlike', 'C', 'nout2_avar', 2, @() gevlike([0.1, 1.5, 2.0], gev_samp));
nk_probe_err('gevlike', 'E', 'too_few_args', 1, @() gevlike([0.1, 1.5, 2.0]));
nk_probe_err('gevlike', 'E', 'bad_params',   1, @() gevlike([0.1, 1.5], gev_samp));

%% 29. gevrnd
nk_probe('gevrnd', 'A', 'degen_sig0', 1, @() gevrnd(0.1, 0.0, [2.0, -1.0]));
nk_probe('gevrnd', 'B', 'stoch_vec',  1, @() h_chk_rnd(@() gevrnd(0.0, 0.5, 1.0, [2500, 1]), 'double', [2500, 1], -Inf, Inf, gevstat(0.0, 0.5, 1.0), 0.1));
nk_probe('gevrnd', 'D', 'neg_sig_na', 1, @() gevrnd(0.1, -1.0, 0.0));
nk_probe_err('gevrnd', 'E', 'too_few_args',  1, @() gevrnd(0.1, 1.0));
nk_probe_err('gevrnd', 'E', 'size_mismatch', 1, @() gevrnd([0.1, 0.2], [1, 2, 3], 0.0));

%% 30. gppdf
nk_probe('gppdf', 'A', 'k_pos',     1, @() gppdf(x_pos, 0.2, 1.5, 0.0));
nk_probe('gppdf', 'A', 'k0_exp',    1, @() gppdf(x_pos, 0.0, 2.0, 0.1));
nk_probe('gppdf', 'D', 'below_th',  1, @() gppdf([-1.0, 0.5, 2.0], 0.1, 1.5, 1.0));
nk_probe_err('gppdf', 'E', 'no_args',       1, @() gppdf());
nk_probe_err('gppdf', 'E', 'size_mismatch', 1, @() gppdf([1, 2], [0.1, 0.2, 0.3], 1.0, 0.0));

%% 31. gpcdf
nk_probe('gpcdf', 'A', 'k_pos',      1, @() gpcdf(x_pos, 0.2, 1.5, 0.0));
nk_probe('gpcdf', 'B', 'upper_tail', 1, @() gpcdf(x_pos, 0.2, 1.5, 0.0, 'upper'));
nk_probe('gpcdf', 'D', 'below_th',   1, @() gpcdf([-1.0, 0.5, 2.0], 0.1, 1.5, 1.0));
nk_probe_err('gpcdf', 'E', 'no_args',  1, @() gpcdf());
nk_probe_err('gpcdf', 'E', 'bad_flag', 1, @() gpcdf(1.0, 0.2, 1.5, 0.0, '__bad__'));

%% 32. gpinv
nk_probe('gpinv', 'A', 'k_pos',  1, @() gpinv(p_grid, 0.2, 1.5, 0.5));
nk_probe('gpinv', 'A', 'k0_exp', 1, @() gpinv(p_int, 0.0, 2.0, 1.0));
nk_probe('gpinv', 'D', 'out_01', 1, @() gpinv([-0.1, 0.5, 1.1], 0.2, 1.5, 0.0));
nk_probe_err('gpinv', 'E', 'no_args',       1, @() gpinv());
nk_probe_err('gpinv', 'E', 'size_mismatch', 1, @() gpinv([0.2, 0.5], [0.1, 0.2, 0.3], 1.0, 0.0));

%% 33. gpstat
nk_probe('gpstat', 'A', 'k_sig_th', 1, @() gpstat(0.2, 1.5, 1.0));
nk_probe('gpstat', 'C', 'nout2_mv', 2, @() gpstat([-0.2, 0.0, 0.2], [1.0, 1.5, 2.0], [0.0, 0.5, 1.0]));
nk_probe('gpstat', 'D', 'k_heavy',  2, @() gpstat([0.6, 1.2], [1.0, 1.0], [0.0, 0.0]));
nk_probe_err('gpstat', 'E', 'too_few_args',  1, @() gpstat(0.1));
nk_probe_err('gpstat', 'E', 'size_mismatch', 2, @() gpstat([0.1, 0.2], [1, 2, 3], 0));

%% 34. gpfit
nk_probe('gpfit', 'A', 'phat_only', 1, @() gpfit(gp_samp), 1e-4);
nk_probe('gpfit', 'B', 'alpha_01',  2, @() gpfit(gp_samp, 0.1), 1e-4);
nk_probe('gpfit', 'C', 'nout2_pci', 2, @() gpfit(gp_samp), 1e-4);
nk_probe_err('gpfit', 'E', 'no_args',  1, @() gpfit());
nk_probe_err('gpfit', 'E', 'neg_data', 1, @() gpfit([-1.0, 1.0, 2.0]));

%% 35. gplike
nk_probe('gplike', 'A', 'nlogl_only', 1, @() gplike([0.1, 1.5], gp_samp));
nk_probe('gplike', 'C', 'nout2_avar', 2, @() gplike([0.1, 1.5], gp_samp));
nk_probe_err('gplike', 'E', 'too_few_args', 1, @() gplike([0.1, 1.5]));
nk_probe_err('gplike', 'E', 'bad_params',   1, @() gplike(0.1, gp_samp));

%% 36. gprnd
nk_probe('gprnd', 'A', 'degen_sig0', 1, @() gprnd(0.1, 0.0, [2.0, 5.0]));
nk_probe('gprnd', 'B', 'stoch_k0',   1, @() h_chk_rnd(@() gprnd(0.0, 1.5, 1.0, [2500, 1]), 'double', [2500, 1], 1.0, Inf, 2.5, 0.12));
nk_probe('gprnd', 'D', 'neg_sig_na', 1, @() gprnd(0.1, -1.0, 0.0));
nk_probe_err('gprnd', 'E', 'too_few_args',  1, @() gprnd(0.1, 1.0));
nk_probe_err('gprnd', 'E', 'size_mismatch', 1, @() gprnd([0.1, 0.2], [1, 2, 3], 0.0));

%% 37. ncfpdf
nk_probe('ncfpdf', 'A', 'std_call',  1, @() ncfpdf([0.5, 1.0, 2.5, 4.0], 5, 10, 2.0), 1e-8);
nk_probe('ncfpdf', 'A', 'delta0_f',  1, @() ncfpdf([0.5, 1.5, 3.0], 4, 8, 0.0), 1e-8);
nk_probe('ncfpdf', 'D', 'neg_x_0',   1, @() ncfpdf([-1.0, 0.0, 1.0], 5, 10, 1.5), 1e-8);
nk_probe_err('ncfpdf', 'E', 'too_few_args',  1, @() ncfpdf(1.0, 5, 10));
nk_probe_err('ncfpdf', 'E', 'size_mismatch', 1, @() ncfpdf([1, 2], [4, 5, 6], 10, 1.0));

%% 38. ncfcdf
nk_probe('ncfcdf', 'A', 'std_call',   1, @() ncfcdf([0.5, 1.0, 2.5, 4.0], 5, 10, 2.0), 1e-7);
nk_probe('ncfcdf', 'B', 'upper_tail', 1, @() ncfcdf([0.5, 1.0, 2.5, 4.0], 5, 10, 2.0, 'upper'), 1e-7);
nk_probe('ncfcdf', 'D', 'neg_inf_x',  1, @() ncfcdf([-1.0, 0.0, Inf], 5, 10, 2.0), 1e-7);
nk_probe_err('ncfcdf', 'E', 'too_few_args', 1, @() ncfcdf(1.0, 5, 10));
nk_probe_err('ncfcdf', 'E', 'bad_flag',     1, @() ncfcdf(1.0, 5, 10, 2.0, '__bad__'));

%% 39. ncfinv
nk_probe('ncfinv', 'A', 'p_int',   1, @() ncfinv([0.1, 0.5, 0.9], 5, 10, 2.0), 1e-5);
nk_probe('ncfinv', 'D', 'p_ends',  1, @() ncfinv([-0.1, 0.0, 1.0, 1.1], 5, 10, 2.0));
nk_probe_err('ncfinv', 'E', 'too_few_args',  1, @() ncfinv(0.5, 5, 10));
nk_probe_err('ncfinv', 'E', 'size_mismatch', 1, @() ncfinv([0.2, 0.5], [4, 5, 6], 10, 2.0));

%% 40. ncfstat
nk_probe('ncfstat', 'A', 'scalar',   1, @() ncfstat(5, 10, 2.0));
nk_probe('ncfstat', 'C', 'nout2_mv', 2, @() ncfstat([4, 6], [10, 12], [1.0, 3.0]));
nk_probe('ncfstat', 'D', 'neg_d_na', 2, @() ncfstat(5, 10, -1.0));
nk_probe_err('ncfstat', 'E', 'too_few_args',  1, @() ncfstat(5, 10));
nk_probe_err('ncfstat', 'E', 'size_mismatch', 2, @() ncfstat([4, 6], [8, 10, 12], 1.0));

%% 41. ncfrnd
nk_probe('ncfrnd', 'B', 'stoch_6_14', 1, @() h_chk_rnd(@() ncfrnd(6, 14, 3.0, [2500, 1]), 'double', [2500, 1], 0.0, Inf, ncfstat(6, 14, 3.0), 0.18));
nk_probe('ncfrnd', 'D', 'neg_d_nan',  1, @() ncfrnd(5, 10, -1.0));
nk_probe_err('ncfrnd', 'E', 'too_few_args',  1, @() ncfrnd(5, 10));
nk_probe_err('ncfrnd', 'E', 'size_mismatch', 1, @() ncfrnd([4, 6], [8, 10, 12], 1.0));

%% 42. nctpdf
nk_probe('nctpdf', 'A', 'std_call', 1, @() nctpdf(x_real, 6, 1.5), 1e-8);
nk_probe('nctpdf', 'A', 'delta0_t', 1, @() nctpdf([-1.0, 0.0, 1.0], 5, 0.0), 1e-8);
nk_probe('nctpdf', 'D', 'bad_nu',   1, @() nctpdf(0.0, -2, 1.0));
nk_probe_err('nctpdf', 'E', 'too_few_args',  1, @() nctpdf(0.0, 5));
nk_probe_err('nctpdf', 'E', 'size_mismatch', 1, @() nctpdf([0.0, 1.0], [4, 5, 6], 1.0));

%% 43. nctcdf
nk_probe('nctcdf', 'A', 'std_call',   1, @() nctcdf(x_real, 6, 1.5), 1e-7);
nk_probe('nctcdf', 'B', 'upper_tail', 1, @() nctcdf(x_real, 6, 1.5, 'upper'), 1e-7);
nk_probe('nctcdf', 'D', 'inf_x',      1, @() nctcdf([-Inf, 0.0, Inf], 6, 1.5), 1e-7);
nk_probe_err('nctcdf', 'E', 'too_few_args', 1, @() nctcdf(0.0, 5));
nk_probe_err('nctcdf', 'E', 'bad_flag',     1, @() nctcdf(0.0, 5, 1.0, '__bad__'));

%% 44. nctinv
nk_probe('nctinv', 'A', 'p_int',  1, @() nctinv([0.1, 0.5, 0.9], 6, 1.5), 1e-5);
nk_probe('nctinv', 'D', 'p_ends', 1, @() nctinv([-0.1, 0.0, 1.0, 1.1], 6, 1.5));
nk_probe_err('nctinv', 'E', 'too_few_args',  1, @() nctinv(0.5, 6));
nk_probe_err('nctinv', 'E', 'size_mismatch', 1, @() nctinv([0.2, 0.8], [4, 5, 6], 1.0));

%% 45. nctstat
nk_probe('nctstat', 'A', 'scalar',   1, @() nctstat(6, 1.5));
nk_probe('nctstat', 'C', 'nout2_mv', 2, @() nctstat([5, 10], [-1.0, 2.0]));
nk_probe('nctstat', 'D', 'nu1_2',    2, @() nctstat([1, 2, 5], [1.0, 1.0, 1.0]));
nk_probe_err('nctstat', 'E', 'too_few_args',  1, @() nctstat(6));
nk_probe_err('nctstat', 'E', 'size_mismatch', 2, @() nctstat([4, 6], [1.0, 2.0, 3.0]));

%% 46. nctrnd
nk_probe('nctrnd', 'B', 'stoch_v8', 1, @() h_chk_rnd(@() nctrnd(8, 1.5, [2500, 1]), 'double', [2500, 1], -Inf, Inf, nctstat(8, 1.5), 0.12));
nk_probe('nctrnd', 'D', 'neg_nu',   1, @() nctrnd(-2, 1.0));
nk_probe_err('nctrnd', 'E', 'too_few_args',  1, @() nctrnd(6));
nk_probe_err('nctrnd', 'E', 'size_mismatch', 1, @() nctrnd([4, 6], [1.0, 2.0, 3.0]));

%% 47. ncx2pdf
nk_probe('ncx2pdf', 'A', 'std_call', 1, @() ncx2pdf(x_pos, 4, 2.0), 1e-8);
nk_probe('ncx2pdf', 'A', 'delta0',   1, @() ncx2pdf([1.0, 2.0, 4.0], 4, 0.0), 1e-8);
nk_probe('ncx2pdf', 'D', 'neg_x_0',  1, @() ncx2pdf([-1.0, 0.0, 2.0], 4, 2.0), 1e-8);
nk_probe_err('ncx2pdf', 'E', 'too_few_args',  1, @() ncx2pdf(2.0, 4));
nk_probe_err('ncx2pdf', 'E', 'size_mismatch', 1, @() ncx2pdf([1, 2], [3, 4, 5], 2.0));

%% 48. ncx2cdf
nk_probe('ncx2cdf', 'A', 'std_call',   1, @() ncx2cdf(x_pos, 4, 2.0), 1e-7);
nk_probe('ncx2cdf', 'B', 'upper_tail', 1, @() ncx2cdf(x_pos, 4, 2.0, 'upper'), 1e-7);
nk_probe('ncx2cdf', 'D', 'neg_inf_x',  1, @() ncx2cdf([-1.0, 0.0, Inf], 4, 2.0), 1e-7);
nk_probe_err('ncx2cdf', 'E', 'too_few_args', 1, @() ncx2cdf(2.0, 4));
nk_probe_err('ncx2cdf', 'E', 'bad_flag',     1, @() ncx2cdf(2.0, 4, 2.0, '__bad__'));

%% 49. ncx2inv
nk_probe('ncx2inv', 'A', 'p_int',  1, @() ncx2inv([0.1, 0.5, 0.9], 4, 2.0), 1e-5);
nk_probe('ncx2inv', 'D', 'p_ends', 1, @() ncx2inv([-0.1, 0.0, 1.0, 1.1], 4, 2.0));
nk_probe_err('ncx2inv', 'E', 'too_few_args',  1, @() ncx2inv(0.5, 4));
nk_probe_err('ncx2inv', 'E', 'size_mismatch', 1, @() ncx2inv([0.2, 0.8], [3, 4, 5], 2.0));

%% 50. ncx2stat
nk_probe('ncx2stat', 'A', 'scalar',   1, @() ncx2stat(4, 2.5));
nk_probe('ncx2stat', 'C', 'nout2_mv', 2, @() ncx2stat([2, 5], [1.0, 3.0]));
nk_probe('ncx2stat', 'D', 'neg_d_na', 2, @() ncx2stat(4, -1.0));
nk_probe_err('ncx2stat', 'E', 'too_few_args',  1, @() ncx2stat(4));
nk_probe_err('ncx2stat', 'E', 'size_mismatch', 2, @() ncx2stat([2, 4], [1, 2, 3]));

%% 51. ncx2rnd
nk_probe('ncx2rnd', 'B', 'stoch_4_2', 1, @() h_chk_rnd(@() ncx2rnd(4, 2.0, [2500, 1]), 'double', [2500, 1], 0.0, Inf, 6.0, 0.22));
nk_probe('ncx2rnd', 'D', 'neg_d_nan', 1, @() ncx2rnd(4, -1.0));
nk_probe_err('ncx2rnd', 'E', 'too_few_args',  1, @() ncx2rnd(4));
nk_probe_err('ncx2rnd', 'E', 'size_mismatch', 1, @() ncx2rnd([2, 4], [1, 2, 3]));

%% 52. binopdf
nk_probe('binopdf', 'A', 'n5_p04',    1, @() binopdf(0:5, 5, 0.4));
nk_probe('binopdf', 'A', 'bcast_vec', 1, @() binopdf([0, 2, 4], [4, 4, 6], [0.25, 0.5, 0.75]));
nk_probe('binopdf', 'D', 'nonint_x',  1, @() binopdf([-1, 1.5, 6], 5, 0.4));
nk_probe_err('binopdf', 'E', 'too_few_args',  1, @() binopdf(2, 5));
nk_probe_err('binopdf', 'E', 'size_mismatch', 1, @() binopdf([1, 2], [4, 5, 6], 0.5));

%% 53. binocdf
nk_probe('binocdf', 'A', 'n5_p04',     1, @() binocdf(-1:6, 5, 0.4));
nk_probe('binocdf', 'B', 'upper_tail', 1, @() binocdf(0:5, 5, 0.4, 'upper'));
nk_probe('binocdf', 'D', 'bad_p_nan',  1, @() binocdf(2, 5, 1.5));
nk_probe_err('binocdf', 'E', 'too_few_args', 1, @() binocdf(2, 5));
nk_probe_err('binocdf', 'E', 'bad_flag',     1, @() binocdf(2, 5, 0.4, '__bad__'));

%% 54. binoinv
nk_probe('binoinv', 'A', 'p_grid',    1, @() binoinv(p_grid, 8, 0.4));
nk_probe('binoinv', 'D', 'out_of_01', 1, @() binoinv([-0.1, 0.5, 1.1], 8, 0.4));
nk_probe_err('binoinv', 'E', 'too_few_args',  1, @() binoinv(0.5, 8));
nk_probe_err('binoinv', 'E', 'size_mismatch', 1, @() binoinv([0.2, 0.5], [4, 6, 8], 0.5));

%% 55. binostat
nk_probe('binostat', 'A', 'scalar',   1, @() binostat(10, 0.3));
nk_probe('binostat', 'C', 'nout2_mv', 2, @() binostat([10, 20], [0.25, 0.5]));
nk_probe('binostat', 'D', 'bad_p',    2, @() binostat(10, -0.2));
nk_probe_err('binostat', 'E', 'too_few_args',  1, @() binostat(10));
nk_probe_err('binostat', 'E', 'size_mismatch', 2, @() binostat([5, 10], [0.2, 0.4, 0.6]));

%% 56. binofit
nk_probe('binofit', 'A', 'phat_only', 1, @() binofit(7, 20));
nk_probe('binofit', 'A', 'vec_xn',    2, @() binofit([3, 15], [10, 20]));
nk_probe('binofit', 'B', 'alpha_01',  2, @() binofit(7, 20, 0.1));
nk_probe('binofit', 'C', 'nout2_pci', 2, @() binofit(7, 20));
nk_probe_err('binofit', 'E', 'too_few_args', 1, @() binofit(7));
nk_probe_err('binofit', 'E', 'too_many_outs', 3, @() binofit(7, 20));

%% 57. binornd
nk_probe('binornd', 'A', 'degen_p0_p1', 1, @() binornd([8, 8], [0.0, 1.0]));
nk_probe('binornd', 'B', 'stoch_10_04', 1, @() h_chk_rnd(@() binornd(10, 0.4, [2500, 1]), 'double', [2500, 1], 0.0, 10.0, 4.0, 0.12));
nk_probe('binornd', 'D', 'bad_p_nan',   1, @() binornd(10, 1.5));
nk_probe_err('binornd', 'E', 'too_few_args',  1, @() binornd(10));
nk_probe_err('binornd', 'E', 'size_mismatch', 1, @() binornd([5, 10], [0.2, 0.4, 0.6]));

%% 58. poisspdf
nk_probe('poisspdf', 'A', 'lam_2_5',   1, @() poisspdf(0:6, 2.5));
nk_probe('poisspdf', 'A', 'bcast_vec', 1, @() poisspdf([0, 2, 4], [1.0, 2.5, 5.0]));
nk_probe('poisspdf', 'D', 'nonint_x',  1, @() poisspdf([-1, 0, 1.5], 2.5));
nk_probe_err('poisspdf', 'E', 'too_few_args',  1, @() poisspdf(2));
nk_probe_err('poisspdf', 'E', 'size_mismatch', 1, @() poisspdf([1, 2], [1, 2, 3]));

%% 59. poisscdf
nk_probe('poisscdf', 'A', 'lam_2_5',    1, @() poisscdf(-1:6, 2.5));
nk_probe('poisscdf', 'B', 'upper_tail', 1, @() poisscdf(0:6, 2.5, 'upper'));
nk_probe('poisscdf', 'D', 'neg_lam_na', 1, @() poisscdf(2, -1.0));
nk_probe_err('poisscdf', 'E', 'too_few_args', 1, @() poisscdf(2));
nk_probe_err('poisscdf', 'E', 'bad_flag',     1, @() poisscdf(2, 2.5, '__bad__'));

%% 60. poissinv
nk_probe('poissinv', 'A', 'p_grid',    1, @() poissinv(p_grid, 2.5));
nk_probe('poissinv', 'D', 'out_of_01', 1, @() poissinv([-0.1, 0.5, 1.1], 2.5));
nk_probe_err('poissinv', 'E', 'too_few_args',  1, @() poissinv(0.5));
nk_probe_err('poissinv', 'E', 'size_mismatch', 1, @() poissinv([0.2, 0.5], [1, 2, 3]));

%% 61. poisstat
nk_probe('poisstat', 'A', 'scalar',   1, @() poisstat(3.5));
nk_probe('poisstat', 'C', 'nout2_mv', 2, @() poisstat([1.0, 2.5, 6.0]));
nk_probe('poisstat', 'D', 'neg_lam',  2, @() poisstat(-1.0));
nk_probe_err('poisstat', 'E', 'no_args',       1, @() poisstat());
nk_probe_err('poisstat', 'E', 'too_many_outs', 3, @() poisstat(3.5));

%% 62. poissfit
nk_probe('poissfit', 'A', 'lam_only', 1, @() poissfit([1, 3, 2, 4, 2, 6]));
nk_probe('poissfit', 'B', 'alpha_01', 2, @() poissfit([1, 3, 2, 4, 2, 6], 0.1));
nk_probe('poissfit', 'C', 'nout2_ci', 2, @() poissfit([1, 3, 2, 4, 2, 6]));
nk_probe_err('poissfit', 'E', 'no_args',   1, @() poissfit());
nk_probe_err('poissfit', 'E', 'too_many_outs', 3, @() poissfit([1, 2, 3]));

%% 63. poissrnd
nk_probe('poissrnd', 'A', 'degen_lam0', 1, @() poissrnd(0.0, [2, 3]));
nk_probe('poissrnd', 'B', 'stoch_3_5',  1, @() h_chk_rnd(@() poissrnd(3.5, [2500, 1]), 'double', [2500, 1], 0.0, Inf, 3.5, 0.14));
nk_probe('poissrnd', 'D', 'neg_lam_na', 1, @() poissrnd(-1.0));
nk_probe_err('poissrnd', 'E', 'no_args',  1, @() poissrnd());
nk_probe_err('poissrnd', 'E', 'bad_size', 1, @() poissrnd([1, 2], [3, 3]));

%% 64. geopdf
nk_probe('geopdf', 'A', 'p_0_4',     1, @() geopdf(0:5, 0.4));
nk_probe('geopdf', 'A', 'bcast_vec', 1, @() geopdf([0, 1, 3], [0.2, 0.5, 0.8]));
nk_probe('geopdf', 'D', 'neg_nonint', 1, @() geopdf([-1, 0, 1.5], 0.4));
nk_probe_err('geopdf', 'E', 'too_few_args',  1, @() geopdf(2));
nk_probe_err('geopdf', 'E', 'size_mismatch', 1, @() geopdf([0, 1], [0.2, 0.5, 0.8]));

%% 65. geocdf
nk_probe('geocdf', 'A', 'p_0_4',      1, @() geocdf(-1:5, 0.4));
nk_probe('geocdf', 'B', 'upper_tail', 1, @() geocdf(0:5, 0.4, 'upper'));
nk_probe('geocdf', 'D', 'bad_p_nan',  1, @() geocdf(2, 1.5));
nk_probe_err('geocdf', 'E', 'too_few_args', 1, @() geocdf(2));
nk_probe_err('geocdf', 'E', 'bad_flag',     1, @() geocdf(2, 0.4, '__bad__'));

%% 66. geoinv
nk_probe('geoinv', 'A', 'p_grid',    1, @() geoinv(p_grid, 0.4));
nk_probe('geoinv', 'D', 'out_of_01', 1, @() geoinv([-0.1, 0.5, 1.1], 0.4));
nk_probe_err('geoinv', 'E', 'too_few_args',  1, @() geoinv(0.5));
nk_probe_err('geoinv', 'E', 'size_mismatch', 1, @() geoinv([0.2, 0.5], [0.2, 0.5, 0.8]));

%% 67. geostat
nk_probe('geostat', 'A', 'scalar',   1, @() geostat(0.25));
nk_probe('geostat', 'C', 'nout2_mv', 2, @() geostat([0.25, 0.5, 1.0]));
nk_probe('geostat', 'D', 'bad_p',    2, @() geostat(0.0));
nk_probe_err('geostat', 'E', 'no_args',       1, @() geostat());
nk_probe_err('geostat', 'E', 'too_many_outs', 3, @() geostat(0.5));

%% 68. geornd
nk_probe('geornd', 'A', 'degen_p1',  1, @() geornd(1.0, [2, 3]));
nk_probe('geornd', 'B', 'stoch_p05', 1, @() h_chk_rnd(@() geornd(0.5, [2500, 1]), 'double', [2500, 1], 0.0, Inf, 1.0, 0.12));
nk_probe('geornd', 'D', 'bad_p_nan', 1, @() geornd(0.0));
nk_probe_err('geornd', 'E', 'no_args',  1, @() geornd());
nk_probe_err('geornd', 'E', 'bad_size', 1, @() geornd([0.2, 0.5], [3, 3]));

%% 69. hygepdf
nk_probe('hygepdf', 'A', 'm20_k8_n5', 1, @() hygepdf(0:5, 20, 8, 5));
nk_probe('hygepdf', 'D', 'out_range', 1, @() hygepdf([-1, 6, 1.5], 20, 8, 5));
nk_probe_err('hygepdf', 'E', 'too_few_args',  1, @() hygepdf(2, 20, 8));
nk_probe_err('hygepdf', 'E', 'size_mismatch', 1, @() hygepdf([1, 2], [20, 30, 40], 8, 5));

%% 70. hygecdf
nk_probe('hygecdf', 'A', 'm20_k8_n5',  1, @() hygecdf(-1:6, 20, 8, 5));
nk_probe('hygecdf', 'B', 'upper_tail', 1, @() hygecdf(0:5, 20, 8, 5, 'upper'));
nk_probe_err('hygecdf', 'E', 'too_few_args', 1, @() hygecdf(2, 20, 8));
nk_probe_err('hygecdf', 'E', 'bad_flag',     1, @() hygecdf(2, 20, 8, 5, '__bad__'));

%% 71. hygeinv
nk_probe('hygeinv', 'A', 'p_int',     1, @() hygeinv(p_int, 20, 8, 5));
nk_probe('hygeinv', 'D', 'bcast_m',   1, @() hygeinv([0.05, 0.25, 0.5, 0.95], [20, 20, 30, 30], 8, 5));
nk_probe_err('hygeinv', 'E', 'too_few_args',  1, @() hygeinv(0.5, 20, 8));
nk_probe_err('hygeinv', 'E', 'size_mismatch', 1, @() hygeinv([0.2, 0.5], [20, 30, 40], 8, 5));

%% 72. hygestat
nk_probe('hygestat', 'A', 'scalar',   1, @() hygestat(20, 8, 5));
nk_probe('hygestat', 'C', 'nout2_mv', 2, @() hygestat([20, 50], [8, 10], [5, 10]));
nk_probe('hygestat', 'D', 'k_gt_m',   2, @() hygestat(10, 15, 5));
nk_probe_err('hygestat', 'E', 'too_few_args',  1, @() hygestat(20, 8));
nk_probe_err('hygestat', 'E', 'size_mismatch', 2, @() hygestat([20, 30], [5, 8, 10], 4));

%% 73. hygernd
nk_probe('hygernd', 'A', 'degen_k0_km', 1, @() hygernd([10, 10], [0, 10], [4, 4]));
nk_probe('hygernd', 'B', 'stoch_20_8',  1, @() h_chk_rnd(@() hygernd(20, 8, 5, [2500, 1]), 'double', [2500, 1], 0.0, 5.0, 2.0, 0.08));
nk_probe('hygernd', 'D', 'bad_k_nan',   1, @() hygernd(10, 15, 5));
nk_probe_err('hygernd', 'E', 'too_few_args',  1, @() hygernd(20, 8));
nk_probe_err('hygernd', 'E', 'size_mismatch', 1, @() hygernd([20, 30], [5, 8, 10], 4));

%% 74. nbinpdf
nk_probe('nbinpdf', 'A', 'r3_p05',    1, @() nbinpdf(0:6, 3, 0.5));
nk_probe('nbinpdf', 'A', 'nonint_r',  1, @() nbinpdf(0:5, 2.5, 0.4));
nk_probe('nbinpdf', 'D', 'neg_nonint', 1, @() nbinpdf([-1, 0, 1.5], 3, 0.5));
nk_probe_err('nbinpdf', 'E', 'too_few_args',  1, @() nbinpdf(2, 3));
nk_probe_err('nbinpdf', 'E', 'size_mismatch', 1, @() nbinpdf([0, 1], [2, 3, 4], 0.5));

%% 75. nbincdf
nk_probe('nbincdf', 'A', 'r3_p05',     1, @() nbincdf(-1:6, 3, 0.5));
nk_probe('nbincdf', 'B', 'upper_tail', 1, @() nbincdf(0:6, 3, 0.5, 'upper'));
nk_probe_err('nbincdf', 'E', 'too_few_args', 1, @() nbincdf(2, 3));
nk_probe_err('nbincdf', 'E', 'bad_flag',     1, @() nbincdf(2, 3, 0.5, '__bad__'));

%% 76. nbininv
nk_probe('nbininv', 'A', 'p_grid',    1, @() nbininv(p_grid, 3, 0.5));
nk_probe('nbininv', 'D', 'bcast_r',   1, @() nbininv([0.0, 0.25, 0.5, 0.9], [2, 3, 4, 5], 0.5));
nk_probe_err('nbininv', 'E', 'too_few_args',  1, @() nbininv(0.5, 3));
nk_probe_err('nbininv', 'E', 'size_mismatch', 1, @() nbininv([0.2, 0.5], [2, 3, 4], 0.5));

%% 77. nbinstat
nk_probe('nbinstat', 'A', 'scalar',   1, @() nbinstat(3, 0.5));
nk_probe('nbinstat', 'C', 'nout2_mv', 2, @() nbinstat([2, 4], [0.25, 0.5]));
nk_probe('nbinstat', 'D', 'bad_p',    2, @() nbinstat(3, 1.5));
nk_probe_err('nbinstat', 'E', 'too_few_args',  1, @() nbinstat(3));
nk_probe_err('nbinstat', 'E', 'size_mismatch', 2, @() nbinstat([2, 3], [0.2, 0.4, 0.6]));

%% 78. nbinfit
nk_probe('nbinfit', 'A', 'phat_only', 1, @() nbinfit(nbin_dat), 1e-4);
nk_probe('nbinfit', 'B', 'alpha_01',  2, @() nbinfit(nbin_dat, 0.1), 1e-4);
nk_probe('nbinfit', 'C', 'nout2_pci', 2, @() nbinfit(nbin_dat), 1e-4);
nk_probe_err('nbinfit', 'E', 'no_args',   1, @() nbinfit());
nk_probe_err('nbinfit', 'E', 'neg_data',  1, @() nbinfit([-1, 2, 5]));

%% 79. nbinrnd
nk_probe('nbinrnd', 'A', 'degen_p1',  1, @() nbinrnd(4, 1.0, [2, 2]));
nk_probe('nbinrnd', 'B', 'stoch_3_5', 1, @() h_chk_rnd(@() nbinrnd(3, 0.5, [2500, 1]), 'double', [2500, 1], 0.0, Inf, 3.0, 0.16));
nk_probe('nbinrnd', 'D', 'bad_p_nan', 1, @() nbinrnd(3, 0.0));
nk_probe_err('nbinrnd', 'E', 'too_few_args',  1, @() nbinrnd(3));
nk_probe_err('nbinrnd', 'E', 'size_mismatch', 1, @() nbinrnd([2, 3], [0.2, 0.4, 0.6]));

%% 80. unidpdf
nk_probe('unidpdf', 'A', 'n5',       1, @() unidpdf(0:6, 5));
nk_probe('unidpdf', 'D', 'nonint_x', 1, @() unidpdf([-1, 1.5, 3], 5));
nk_probe_err('unidpdf', 'E', 'too_few_args',  1, @() unidpdf(2));
nk_probe_err('unidpdf', 'E', 'size_mismatch', 1, @() unidpdf([1, 2], [4, 5, 6]));

%% 81. unidcdf
nk_probe('unidcdf', 'A', 'n5',         1, @() unidcdf(0:6, 5));
nk_probe('unidcdf', 'B', 'upper_tail', 1, @() unidcdf(0:6, 5, 'upper'));
nk_probe_err('unidcdf', 'E', 'too_few_args', 1, @() unidcdf(2));
nk_probe_err('unidcdf', 'E', 'bad_flag',     1, @() unidcdf(2, 5, '__bad__'));

%% 82. unidinv
nk_probe('unidinv', 'A', 'p_grid',    1, @() unidinv(p_grid, 6));
nk_probe('unidinv', 'D', 'bcast_n',   1, @() unidinv([0.0, 0.25, 0.5, 1.0], [4, 6, 8, 10]));
nk_probe_err('unidinv', 'E', 'too_few_args',  1, @() unidinv(0.5));
nk_probe_err('unidinv', 'E', 'size_mismatch', 1, @() unidinv([0.2, 0.5], [4, 5, 6]));

%% 83. unidstat
nk_probe('unidstat', 'A', 'scalar',   1, @() unidstat(6));
nk_probe('unidstat', 'C', 'nout2_mv', 2, @() unidstat([1, 5, 10]));
nk_probe('unidstat', 'D', 'bad_n',    2, @() unidstat([0, -2, 2.5]));
nk_probe_err('unidstat', 'E', 'no_args',       1, @() unidstat());
nk_probe_err('unidstat', 'E', 'too_many_outs', 3, @() unidstat(6));

%% 84. unidrnd
nk_probe('unidrnd', 'A', 'degen_n1', 1, @() unidrnd(1, [2, 3]));
nk_probe('unidrnd', 'B', 'stoch_n6', 1, @() h_chk_rnd(@() unidrnd(6, [2500, 1]), 'double', [2500, 1], 1.0, 6.0, 3.5, 0.1));
nk_probe('unidrnd', 'D', 'bad_n_na', 1, @() unidrnd(0));
nk_probe_err('unidrnd', 'E', 'no_args',  1, @() unidrnd());
nk_probe_err('unidrnd', 'E', 'bad_size', 1, @() unidrnd([4, 6], [3, 3]));

%% 85. mvnpdf
nk_probe('mvnpdf', 'A', 'std_2d',    1, @() mvnpdf(mv_X));
nk_probe('mvnpdf', 'A', 'mu_only',   1, @() mvnpdf(mv_X, mv_mu));
nk_probe('mvnpdf', 'A', 'mu_sigma',  1, @() mvnpdf(mv_X, mv_mu, mv_Sig));
nk_probe('mvnpdf', 'A', 'diag_sig',  1, @() mvnpdf(mv_X, mv_mu, [1.5, 0.8]));
nk_probe('mvnpdf', 'D', 'single_in', 1, @() mvnpdf(single(mv_X), single(mv_mu), single(mv_Sig)), 1e-6);
nk_probe_err('mvnpdf', 'E', 'no_args',   1, @() mvnpdf());
nk_probe_err('mvnpdf', 'E', 'not_spd',   1, @() mvnpdf(mv_X, mv_mu, [1.0, 2.0; 2.0, 1.0]));

%% 86. mvncdf
nk_probe('mvncdf', 'A', 'std_2d',    1, @() mvncdf([0.0, 0.0; 1.0, 0.5]), 1e-4);
nk_probe('mvncdf', 'A', 'mu_sigma',  1, @() mvncdf([0.5, 0.2; 1.5, 1.0], mv_mu, mv_Sig), 1e-4);
nk_probe('mvncdf', 'A', 'rect_xlxu', 1, @() mvncdf([-1.0, -1.0], [1.0, 1.0], mv_mu, mv_Sig), 1e-4);
nk_probe('mvncdf', 'C', 'nout2_err', 2, @() mvncdf([0.0, 0.0], mv_mu, mv_Sig), 1e-4);
nk_probe_err('mvncdf', 'E', 'no_args', 1, @() mvncdf());
nk_probe_err('mvncdf', 'E', 'not_spd', 1, @() mvncdf([0.0, 0.0], mv_mu, [1.0, 2.0; 2.0, 1.0]));

%% 87. mvnrnd
nk_probe('mvnrnd', 'A', 'degen_sig0', 1, @() mvnrnd([1.5, -2.5], zeros(2, 2), 3));
nk_probe('mvnrnd', 'B', 'stoch_2d',   1, @() h_chk_mvn(mv_mu, mv_Sig, 2500));
nk_probe('mvnrnd', 'C', 'nout2_rt',   1, @() h_chk_mvn_t(mv_mu, mv_Sig));
nk_probe_err('mvnrnd', 'E', 'too_few_args', 1, @() mvnrnd(mv_mu));
nk_probe_err('mvnrnd', 'E', 'bad_sigma',    1, @() mvnrnd(mv_mu, [1.0, 2.0; 2.0, 1.0], 4));

%% 88. mvtpdf
nk_probe('mvtpdf', 'A', 'cor_df5',   1, @() mvtpdf(mv_X, mv_Cor, 5));
nk_probe('mvtpdf', 'A', 'cov_scale', 1, @() mvtpdf(mv_X, mv_Sig, 8));
nk_probe('mvtpdf', 'D', 'single_in', 1, @() mvtpdf(single(mv_X), single(mv_Cor), single(5)), 1e-6);
nk_probe_err('mvtpdf', 'E', 'too_few_args', 1, @() mvtpdf(mv_X, mv_Cor));
nk_probe_err('mvtpdf', 'E', 'bad_df',       1, @() mvtpdf(mv_X, mv_Cor, 0));

%% 89. mvtcdf
nk_probe('mvtcdf', 'A', 'upper_inf', 1, @() mvtcdf([0.0, 0.0; 1.0, 0.5], mv_Cor, 5), 1e-4);
nk_probe('mvtcdf', 'A', 'rect_xlxu', 1, @() mvtcdf([-1.0, -1.0], [1.0, 1.0], mv_Cor, 5), 1e-4);
nk_probe('mvtcdf', 'C', 'nout2_err', 2, @() mvtcdf([0.5, 0.5], mv_Cor, 6), 1e-4);
nk_probe_err('mvtcdf', 'E', 'too_few_args', 1, @() mvtcdf([0.0, 0.0], mv_Cor));
nk_probe_err('mvtcdf', 'E', 'not_spd',      1, @() mvtcdf([0.0, 0.0], [1.0, 1.5; 1.5, 1.0], 5));

%% 90. mvtrnd
nk_probe('mvtrnd', 'B', 'stoch_2d', 1, @() h_chk_rnd(@() mvtrnd(mv_Cor, 8, 2500), 'double', [2500, 2], -Inf, Inf, 0.0, 0.1));
nk_probe_err('mvtrnd', 'E', 'too_few_args', 1, @() mvtrnd(mv_Cor));
nk_probe_err('mvtrnd', 'E', 'bad_df',       1, @() mvtrnd(mv_Cor, -1, 5));

%% 91. mnpdf
nk_probe('mnpdf', 'A', 'single_row', 1, @() mnpdf([2, 3, 5], [0.2, 0.3, 0.5]));
nk_probe('mnpdf', 'A', 'multi_rows', 1, @() mnpdf([2, 1, 3; 0, 4, 2; 1, 2, 3], [0.2, 0.3, 0.5]));
nk_probe('mnpdf', 'A', 'row_probs',  1, @() mnpdf([1, 2; 3, 0], [0.4, 0.6; 0.7, 0.3]));
nk_probe('mnpdf', 'D', 'bad_p_sum',  1, @() mnpdf([1, 2], [0.5, 0.8]));
nk_probe_err('mnpdf', 'E', 'too_few_args', 1, @() mnpdf([1, 2]));
nk_probe_err('mnpdf', 'E', 'col_mismatch', 1, @() mnpdf([1, 2, 3], [0.5, 0.5]));

%% 92. mnrnd
nk_probe('mnrnd', 'A', 'degen_p010', 1, @() mnrnd(7, [0.0, 1.0, 0.0], 3));
nk_probe('mnrnd', 'B', 'stoch_10',   1, @() h_chk_mn(10, [0.2, 0.3, 0.5], 2500));
nk_probe('mnrnd', 'D', 'bad_p_nan',  1, @() mnrnd(5, [0.5, 0.8]));
nk_probe_err('mnrnd', 'E', 'too_few_args', 1, @() mnrnd(5));
nk_probe_err('mnrnd', 'E', 'size_err',     1, @() mnrnd([5, 6], [0.5, 0.5; 0.3, 0.7; 0.1, 0.9]));

%% 93. wishrnd
nk_probe('wishrnd', 'B', 'stoch_spd', 1, @() h_chk_wish(mv_Sig, 8, false));
nk_probe('wishrnd', 'C', 'nout2_wd',  1, @() h_chk_wish_d(mv_Sig, 8, false));
nk_probe_err('wishrnd', 'E', 'too_few_args', 1, @() wishrnd(mv_Sig));
nk_probe_err('wishrnd', 'E', 'bad_df',       1, @() wishrnd(mv_Sig, 0));

%% 94. iwishrnd
nk_probe('iwishrnd', 'B', 'stoch_spd', 1, @() h_chk_wish(mv_Sig, 10, true));
nk_probe('iwishrnd', 'C', 'nout2_wdi', 1, @() h_chk_wish_d(mv_Sig, 10, true));
nk_probe_err('iwishrnd', 'E', 'too_few_args', 1, @() iwishrnd(mv_Sig));
nk_probe_err('iwishrnd', 'E', 'df_too_small', 1, @() iwishrnd(mv_Sig, 1));

%% 95. copulapdf
nk_probe('copulapdf', 'A', 'gaussian', 1, @() copulapdf('Gaussian', cop_u, mv_Cor));
nk_probe('copulapdf', 'B', 't_copula', 1, @() copulapdf('t', cop_u, mv_Cor, 4));
nk_probe('copulapdf', 'B', 'clayton',  1, @() copulapdf('Clayton', cop_u, 2.0));
nk_probe('copulapdf', 'B', 'frank',    1, @() copulapdf('Frank', cop_u, 3.0));
nk_probe('copulapdf', 'B', 'gumbel',   1, @() copulapdf('Gumbel', cop_u, 2.0));
nk_probe_err('copulapdf', 'E', 'too_few_args', 1, @() copulapdf('Gaussian', cop_u));
nk_probe_err('copulapdf', 'E', 'bad_family',   1, @() copulapdf('__bad__', cop_u, 1.0));

%% 96. copulacdf
nk_probe('copulacdf', 'A', 'gaussian', 1, @() copulacdf('Gaussian', cop_u, mv_Cor), 1e-4);
nk_probe('copulacdf', 'B', 't_copula', 1, @() copulacdf('t', cop_u, mv_Cor, 4), 1e-4);
nk_probe('copulacdf', 'B', 'clayton',  1, @() copulacdf('Clayton', cop_u, 2.0));
nk_probe('copulacdf', 'B', 'frank',    1, @() copulacdf('Frank', cop_u, 3.0));
nk_probe('copulacdf', 'B', 'gumbel',   1, @() copulacdf('Gumbel', cop_u, 2.0));
nk_probe_err('copulacdf', 'E', 'too_few_args', 1, @() copulacdf('Gaussian', cop_u));
nk_probe_err('copulacdf', 'E', 'bad_family',   1, @() copulacdf('__bad__', cop_u, 1.0));

%% 97. randg
nk_probe('randg', 'A', 'degen_a0',  1, @() randg(0.0, [2, 3]));
nk_probe('randg', 'B', 'stoch_3_5', 1, @() h_chk_rnd(@() randg(3.5, [2500, 1]), 'double', [2500, 1], 0.0, Inf, 3.5, 0.14));
nk_probe('randg', 'D', 'single_in', 1, @() h_chk_rnd(@() randg(single(2.0), [1200, 1]), 'single', [1200, 1], 0.0, Inf, 2.0, 0.15));
nk_probe_err('randg', 'E', 'too_many_outs', 2, @() randg(2.0));
nk_probe_err('randg', 'E', 'size_mismatch', 1, @() randg([2.0, 3.0], [4, 4]));

%% Local deterministic stochastic verification helpers
function out = h_chk_rnd(fn_thunk, exp_cls, exp_sz, lo, hi, exp_mean, mean_tol)
    rng(42, 'twister');
    X = fn_thunk();
    xd = double(X(:));
    ok = strcmp(class(X), exp_cls) && isequal(size(X), exp_sz) && ...
         all(isfinite(xd)) && all(xd >= lo) && all(xd <= hi) && ...
         abs(mean(xd) - exp_mean) <= mean_tol;
    out = {class(X), size(X), ok};
end

function out = h_chk_mvn(mu, Sig, N)
    rng(42, 'twister');
    R = mvnrnd(mu, Sig, N);
    m_err = max(abs(mean(R, 1) - mu));
    c_err = max(max(abs(cov(R) - Sig)));
    ok = isequal(size(R), [N, numel(mu)]) && all(isfinite(R(:))) && m_err < 0.1 && c_err < 0.15;
    out = {class(R), size(R), ok};
end

function out = h_chk_mvn_t(mu, Sig)
    rng(42, 'twister');
    [R, T] = mvnrnd(mu, Sig, 10);
    rec_err = norm(T' * T - Sig, 'fro');
    ok = isequal(size(R), [10, 2]) && isequal(size(T), [2, 2]) && rec_err < 1e-11;
    out = {size(R), size(T), ok};
end

function out = h_chk_mn(n, p, m)
    rng(42, 'twister');
    R = mnrnd(n, p, m);
    sums_ok = all(sum(R, 2) == n) && all(R(:) >= 0) && all(R(:) == floor(R(:)));
    mean_ok = max(abs(mean(R, 1) - n * p)) < 0.15;
    out = {class(R), size(R), sums_ok && mean_ok};
end

function out = h_chk_wish(Sig, df, is_inv)
    rng(42, 'twister');
    M = 600;
    acc = zeros(size(Sig));
    spd_ok = true;
    for k = 1:M
        if is_inv
            W = iwishrnd(Sig, df);
        else
            W = wishrnd(Sig, df);
        end
        if norm(W - W', 'fro') > 1e-11 || any(eig((W + W') / 2) <= 0)
            spd_ok = false;
        end
        acc = acc + W;
    end
    W_mean = acc / M;
    d = size(Sig, 1);
    if is_inv
        exp_M = Sig / (df - d - 1);
        tol_m = 0.08;
    else
        exp_M = df * Sig;
        tol_m = 0.8;
    end
    mean_ok = max(max(abs(W_mean - exp_M))) < tol_m;
    out = {size(W), spd_ok && mean_ok};
end

function out = h_chk_wish_d(Sig, df, is_inv)
    rng(42, 'twister');
    if is_inv
        [W1, DI] = iwishrnd(Sig, df);
        W2 = iwishrnd(Sig, df, DI);
    else
        [W1, D] = wishrnd(Sig, df);
        W2 = wishrnd(Sig, df, D);
    end
    ok = isequal(size(W1), size(Sig)) && isequal(size(W2), size(Sig)) && ...
         all(eig((W1 + W1') / 2) > 0) && all(eig((W2 + W2') / 2) > 0);
    out = {size(W1), ok};
end
