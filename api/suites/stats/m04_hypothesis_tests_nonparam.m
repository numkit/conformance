% SPDX-License-Identifier: 0BSD
% MATLAB R2025b 5-Axis API Conformance Suite — Stats 04: Hypothesis Tests, Nonparametric & Resampling
% All display/plotting flags suppressed ('off' / 'Display','off') and nout >= 1 on ecdf/ksdensity/kde

F = nk_api_fixtures();

s1    = [1.2, 2.5, 1.8, 3.1, 2.9, 2.2, 3.6, 1.5, 2.7, 3.0];
s2    = [3.4, 4.1, 3.9, 5.2, 4.7, 3.8, 4.9, 5.5, 4.2, 4.6];
s2_sh = [3.5, 4.2, 3.8, 5.0, 4.8, 3.9, 5.1, 4.4];
mat_t = [1.0, 5.0, 2.0;
         1.5, 5.5, 2.2;
         2.0, 6.0, 1.8;
         2.5, 6.5, 2.4;
         3.0, 7.0, 2.1];
skew10 = [1.0, 1.2, 1.3, 1.5, 1.8, 2.2, 2.9, 4.5, 6.8, 7.2];
gof30  = norminv((1:30)' / 31, 2.0, 1.5);

% Linear regression residuals for dwtest
dw_X   = [ones(12, 1), (1:12)'];
dw_y   = [2.1; 3.9; 6.4; 8.5; 9.7; 11.4; 13.8; 16.5; 18.2; 19.6; 21.9; 24.4];
dw_r   = dw_y - dw_X * (dw_X \ dw_y);

% Balanced 1-way & 2-way ANOVA matrices
aov1_X = [4.1, 6.2, 8.5;
          4.5, 5.9, 8.9;
          3.9, 6.5, 9.2;
          4.3, 6.1, 8.7;
          4.0, 6.4, 9.0];
aov2_X = [4.1, 6.0, 8.2;
          4.3, 6.2, 8.4;
          5.5, 7.4, 9.6;
          5.7, 7.6, 9.8];

%% 1. ttest
nk_probe('ttest', 'A', 'one_sample', 1, @() ttest(s1));
nk_probe('ttest', 'A', 'mean_m2',    2, @() ttest(s1, 2.0));
nk_probe('ttest', 'A', 'paired_xy',  4, @() ttest(s1, s2));
nk_probe('ttest', 'B', 'tail_right', 4, @() ttest(s1, 2.0, 'Alpha', 0.01, 'Tail', 'right'));
nk_probe('ttest', 'B', 'tail_left',  2, @() ttest(s1, 3.0, 'Tail', 'left'));
nk_probe('ttest', 'B', 'mat_dim2',   2, @() ttest(mat_t, 2.0, 'Dim', 2));
nk_probe('ttest', 'C', 'nout4_full', 4, @() ttest(s1, 2.0));
nk_probe('ttest', 'D', 'with_nan',   4, @() ttest([s1, NaN], 2.0));
nk_probe_err('ttest', 'E', 'no_args',   1, @() ttest());
nk_probe_err('ttest', 'E', 'bad_alpha', 1, @() ttest(s1, 0, 'Alpha', 1.5));

%% 2. ttest2
nk_probe('ttest2', 'A', 'equal_var',   1, @() ttest2(s1, s2_sh));
nk_probe('ttest2', 'B', 'unequal_var', 4, @() ttest2(s1, s2_sh, 'Vartype', 'unequal'));
nk_probe('ttest2', 'B', 'tail_left',   4, @() ttest2(s1, s2_sh, 'Alpha', 0.01, 'Tail', 'left'));
nk_probe('ttest2', 'B', 'mat_dim2',    2, @() ttest2(mat_t, mat_t + 1.5, 'Dim', 2));
nk_probe('ttest2', 'C', 'nout4_full',  4, @() ttest2(s1, s2_sh));
nk_probe('ttest2', 'D', 'with_nan',    4, @() ttest2([s1, NaN], s2_sh));
nk_probe_err('ttest2', 'E', 'too_few_args', 1, @() ttest2(s1));
nk_probe_err('ttest2', 'E', 'bad_vartype',  1, @() ttest2(s1, s2_sh, 'Vartype', '__bad__'));

%% 3. ztest
nk_probe('ztest', 'A', 'basic',      1, @() ztest(s1, 2.0, 0.8));
nk_probe('ztest', 'B', 'tail_right', 4, @() ztest(s1, 2.0, 0.8, 'Alpha', 0.01, 'Tail', 'right'));
nk_probe('ztest', 'B', 'mat_dim2',   2, @() ztest(mat_t, 2.0, 1.5, 'Dim', 2));
nk_probe('ztest', 'C', 'nout4_full', 4, @() ztest(s1, 2.0, 0.8));
nk_probe('ztest', 'D', 'with_nan',   4, @() ztest([s1, NaN], 2.0, 0.8));
nk_probe_err('ztest', 'E', 'too_few_args', 1, @() ztest(s1, 2.0));
nk_probe_err('ztest', 'E', 'neg_sigma',    1, @() ztest(s1, 2.0, -1.0));

%% 4. vartest
nk_probe('vartest', 'A', 'basic',      1, @() vartest(s1, 0.5));
nk_probe('vartest', 'B', 'tail_right', 4, @() vartest(s1, 0.3, 'Alpha', 0.1, 'Tail', 'right'));
nk_probe('vartest', 'B', 'mat_dim2',   2, @() vartest(mat_t, 1.0, 'Dim', 2));
nk_probe('vartest', 'C', 'nout4_full', 4, @() vartest(s1, 0.5));
nk_probe_err('vartest', 'E', 'too_few_args', 1, @() vartest(s1));
nk_probe_err('vartest', 'E', 'neg_var',      1, @() vartest(s1, -1.0));

%% 5. vartest2
nk_probe('vartest2', 'A', 'basic',      1, @() vartest2(s1, 2.0 * s2_sh));
nk_probe('vartest2', 'B', 'tail_left',  4, @() vartest2(s1, 2.0 * s2_sh, 'Alpha', 0.05, 'Tail', 'left'));
nk_probe('vartest2', 'B', 'mat_dim2',   2, @() vartest2(mat_t, 2.0 * mat_t, 'Dim', 2));
nk_probe('vartest2', 'C', 'nout4_full', 4, @() vartest2(s1, s2_sh));
nk_probe_err('vartest2', 'E', 'too_few_args', 1, @() vartest2(s1));
nk_probe_err('vartest2', 'E', 'bad_tail',     1, @() vartest2(s1, s2_sh, 'Tail', '__bad__'));

%% 6. vartestn
nk_probe('vartestn', 'A', 'bartlett_mat', 1, @() vartestn(aov1_X, 'Display', 'off'));
nk_probe('vartestn', 'B', 'brown_fors',   2, @() vartestn(aov1_X, 'TestType', 'BrownForsythe', 'Display', 'off'));
nk_probe('vartestn', 'B', 'levene_abs',   2, @() vartestn(aov1_X, 'TestType', 'LeveneAbsolute', 'Display', 'off'));
nk_probe('vartestn', 'B', 'levene_quad',  2, @() vartestn(aov1_X, 'TestType', 'LeveneQuadratic', 'Display', 'off'));
nk_probe('vartestn', 'B', 'obrien',       2, @() vartestn(aov1_X, 'TestType', 'OBrien', 'Display', 'off'));
nk_probe('vartestn', 'C', 'nout2_p_st',   2, @() vartestn([s1'; s2'], [ones(10, 1); 2 * ones(10, 1)], 'Display', 'off'));
nk_probe_err('vartestn', 'E', 'no_args',  1, @() vartestn());
nk_probe_err('vartestn', 'E', 'bad_type', 1, @() vartestn(aov1_X, 'TestType', '__bad__', 'Display', 'off'));

%% 7. kstest
nk_probe('kstest', 'A', 'std_normal', 1, @() kstest(s1 - 2.5));
nk_probe('kstest', 'B', 'custom_cdf', 4, @() kstest(s1', 'CDF', [s1', normcdf(s1', 2.5, 0.8)]));
nk_probe('kstest', 'B', 'tail_lgr',   4, @() kstest(s1 - 2.5, 'Alpha', 0.01, 'Tail', 'larger'));
nk_probe('kstest', 'C', 'nout4_full', 4, @() kstest(s1 - 2.5));
nk_probe_err('kstest', 'E', 'no_args',  1, @() kstest());
nk_probe_err('kstest', 'E', 'bad_tail', 1, @() kstest(s1, 'Tail', '__bad__'));

%% 8. kstest2
nk_probe('kstest2', 'A', 'two_samp',   1, @() kstest2(s1, s2_sh));
nk_probe('kstest2', 'B', 'tail_sml',   3, @() kstest2(s1, s2_sh, 'Alpha', 0.01, 'Tail', 'smaller'));
nk_probe('kstest2', 'C', 'nout3_full', 3, @() kstest2(s1, s2));
nk_probe_err('kstest2', 'E', 'too_few_args', 1, @() kstest2(s1));
nk_probe_err('kstest2', 'E', 'bad_alpha',    1, @() kstest2(s1, s2, 'Alpha', -0.1));

%% 9. lillietest
nk_probe('lillietest', 'A', 'norm_skew',  1, @() lillietest(skew10));
nk_probe('lillietest', 'B', 'distr_exp',  4, @() lillietest(skew10, 'Distr', 'exp'));
nk_probe('lillietest', 'B', 'distr_ev',   4, @() lillietest(skew10, 'Distr', 'ev', 'Alpha', 0.05));
nk_probe('lillietest', 'C', 'nout4_full', 4, @() lillietest(skew10));
nk_probe_err('lillietest', 'E', 'no_args',   1, @() lillietest());
nk_probe_err('lillietest', 'E', 'too_short', 1, @() lillietest([1.0, 2.0]));

%% 10. jbtest
nk_probe('jbtest', 'A', 'skew_vec',   1, @() jbtest([skew10, 12.0, 15.0]));
nk_probe('jbtest', 'B', 'alpha_005',  4, @() jbtest([skew10, 12.0, 15.0], 0.05));
nk_probe('jbtest', 'C', 'nout4_full', 4, @() jbtest([skew10, 12.0, 15.0]));
nk_probe_err('jbtest', 'E', 'no_args',   1, @() jbtest());
nk_probe_err('jbtest', 'E', 'bad_alpha', 1, @() jbtest(skew10, 0.9));

%% 11. adtest
nk_probe('adtest', 'A', 'norm_default', 1, @() adtest(skew10));
nk_probe('adtest', 'B', 'dist_exp',     4, @() adtest(skew10, 'Distribution', 'exp'));
nk_probe('adtest', 'B', 'dist_weibull', 4, @() adtest(skew10, 'Distribution', 'weibull'), 1e-5);
nk_probe('adtest', 'B', 'dist_ev_alpha', 4, @() adtest(skew10, 'Distribution', 'ev', 'Alpha', 0.01));
nk_probe('adtest', 'C', 'nout4_full',   4, @() adtest(skew10));
nk_probe_err('adtest', 'E', 'no_args',  1, @() adtest());
nk_probe_err('adtest', 'E', 'bad_dist', 1, @() adtest(skew10, 'Distribution', '__bad__'));

%% 12. chi2gof
nk_probe('chi2gof', 'A', 'default_norm', 1, @() chi2gof(gof30));
nk_probe('chi2gof', 'B', 'nbins_emin',   3, @() chi2gof(gof30, 'NBins', 5, 'EMin', 0, 'Alpha', 0.1));
nk_probe('chi2gof', 'B', 'edges_exp',    3, @() chi2gof(gof30, 'Edges', [-2, 1, 2, 3, 6], 'Expected', [6, 8, 8, 8], 'EMin', 0));
nk_probe('chi2gof', 'C', 'nout3_full',   3, @() chi2gof(gof30, 'NBins', 5, 'EMin', 0));
nk_probe_err('chi2gof', 'E', 'no_args',   1, @() chi2gof());
nk_probe_err('chi2gof', 'E', 'bad_nbins', 1, @() chi2gof(gof30, 'NBins', 0));

%% 13. dwtest
nk_probe('dwtest', 'A', 'exact_both',  1, @() dwtest(dw_r, dw_X), 1e-6);
nk_probe('dwtest', 'B', 'approx_rght', 2, @() dwtest(dw_r, dw_X, 'approximate', 'right'), 1e-6);
nk_probe('dwtest', 'B', 'exact_left',  2, @() dwtest(dw_r, dw_X, 'exact', 'left'), 1e-6);
nk_probe('dwtest', 'C', 'nout2_p_dw',  2, @() dwtest(dw_r, dw_X), 1e-6);
nk_probe_err('dwtest', 'E', 'too_few_args', 1, @() dwtest(dw_r));
nk_probe_err('dwtest', 'E', 'no_args',      1, @() dwtest());

%% 14. runstest
nk_probe('runstest', 'A', 'above_below', 1, @() runstest([1, 2, 3, 4, 8, 9, 10, 11, 2, 1]));
nk_probe('runstest', 'A', 'custom_v',    3, @() runstest(s1, 2.5));
nk_probe('runstest', 'B', 'up_down',     3, @() runstest([1, 3, 2, 5, 4, 7, 6, 9, 8], 'ud'));
nk_probe('runstest', 'B', 'approx_tail', 3, @() runstest([1, 2, 3, 9, 8, 7, 1, 2, 3, 9, 8, 7], 5.0, 'Method', 'approximate', 'Tail', 'left'));
nk_probe('runstest', 'C', 'nout3_full',  3, @() runstest(s1));
nk_probe_err('runstest', 'E', 'no_args',    1, @() runstest());
nk_probe_err('runstest', 'E', 'bad_method', 1, @() runstest(s1, 'method', '__bad__'));

%% 15. ranksum
nk_probe('ranksum', 'A', 'two_samp',    1, @() ranksum(s1, s2_sh));
nk_probe('ranksum', 'B', 'exact_right', 3, @() ranksum([1, 2, 3, 4], [3, 5, 6, 7], 'method', 'exact', 'tail', 'left'));
nk_probe('ranksum', 'B', 'approx_both', 3, @() ranksum(s1, s2, 'method', 'approximate', 'alpha', 0.01));
nk_probe('ranksum', 'C', 'nout3_phs',   3, @() ranksum(s1, s2_sh));
nk_probe_err('ranksum', 'E', 'too_few_args', 1, @() ranksum(s1));
nk_probe_err('ranksum', 'E', 'bad_tail',     1, @() ranksum(s1, s2, 'tail', '__bad__'));

%% 16. signrank
nk_probe('signrank', 'A', 'one_samp',   1, @() signrank(s1 - 2.0));
nk_probe('signrank', 'A', 'paired_xy',  2, @() signrank(s1, s2));
nk_probe('signrank', 'B', 'exact_rght', 3, @() signrank(s1, 1.5, 'method', 'exact', 'tail', 'right'));
nk_probe('signrank', 'B', 'approx',     3, @() signrank([s1, s2], 2.0, 'method', 'approximate'));
nk_probe('signrank', 'C', 'nout3_phs',  3, @() signrank(s1, 2.0));
nk_probe_err('signrank', 'E', 'no_args',      1, @() signrank());
nk_probe_err('signrank', 'E', 'len_mismatch', 1, @() signrank(s1, s2_sh));

%% 17. signtest
nk_probe('signtest', 'A', 'one_samp',   1, @() signtest(s1 - 2.0));
nk_probe('signtest', 'A', 'paired_xy',  2, @() signtest(s1, s2));
nk_probe('signtest', 'B', 'exact_left', 3, @() signtest(s1, 3.0, 'method', 'exact', 'tail', 'left'));
nk_probe('signtest', 'B', 'approx',     3, @() signtest([s1, s2], 2.5, 'method', 'approximate'));
nk_probe('signtest', 'C', 'nout3_phs',  3, @() signtest(s1, 2.0));
nk_probe_err('signtest', 'E', 'no_args',      1, @() signtest());
nk_probe_err('signtest', 'E', 'len_mismatch', 1, @() signtest(s1, s2_sh));

%% 18. ansaribradley
nk_probe('ansaribradley', 'A', 'two_samp',    1, @() ansaribradley(s1 - mean(s1), 2.5 * (s2_sh - mean(s2_sh))));
nk_probe('ansaribradley', 'B', 'exact_left',  3, @() ansaribradley([-1, 0, 1, 0.5], [-4, -2, 2, 5], 'Method', 'exact', 'Tail', 'left'));
nk_probe('ansaribradley', 'B', 'approx_dim2', 2, @() ansaribradley(mat_t, 2.0 * mat_t, 'Method', 'approximate', 'Dim', 2));
nk_probe('ansaribradley', 'C', 'nout3_hps',   3, @() ansaribradley(s1 - mean(s1), s2 - mean(s2)));
nk_probe_err('ansaribradley', 'E', 'too_few_args', 1, @() ansaribradley(s1));
nk_probe_err('ansaribradley', 'E', 'bad_tail',     1, @() ansaribradley(s1, s2, 'Tail', '__bad__'));

%% 19. fishertest
nk_probe('fishertest', 'A', 'tbl_2x2',    1, @() fishertest([8, 2; 1, 9]));
nk_probe('fishertest', 'B', 'tail_right', 3, @() fishertest([8, 2; 1, 9], 'Tail', 'right', 'Alpha', 0.01));
nk_probe('fishertest', 'B', 'tail_left',  3, @() fishertest([1, 9; 8, 2], 'Tail', 'left'));
nk_probe('fishertest', 'C', 'nout3_hps',  3, @() fishertest([6, 4; 3, 7]));
nk_probe_err('fishertest', 'E', 'no_args', 1, @() fishertest());
nk_probe_err('fishertest', 'E', 'not_2x2', 1, @() fishertest(ones(3, 3)));
nk_probe_err('fishertest', 'E', 'neg_cnt', 1, @() fishertest([5, -1; 2, 4]));

%% 20. anova1
nk_probe('anova1', 'A', 'mat_off',    1, @() anova1(aov1_X, [], 'off'));
nk_probe('anova1', 'A', 'vec_grp',    1, @() anova1([4.1, 4.5, 3.9, 6.2, 5.9, 8.5, 8.9], [1, 1, 1, 2, 2, 3, 3], 'off'));
nk_probe('anova1', 'C', 'nout3_full', 3, @() anova1(aov1_X, {'G1', 'G2', 'G3'}, 'off'));
nk_probe('anova1', 'D', 'with_nan',   2, @() anova1([aov1_X; NaN, 6.0, 8.8], [], 'off'));
nk_probe_err('anova1', 'E', 'no_args',      1, @() anova1());
nk_probe_err('anova1', 'E', 'grp_mismatch', 1, @() anova1([1, 2, 3, 4], [1, 2], 'off'));

%% 21. anova2
nk_probe('anova2', 'A', 'reps1_off',  1, @() anova2([4.1, 6.0, 8.2; 5.5, 7.4, 9.6], 1, 'off'));
nk_probe('anova2', 'A', 'reps2_off',  1, @() anova2(aov2_X, 2, 'off'));
nk_probe('anova2', 'C', 'nout3_full', 3, @() anova2(aov2_X, 2, 'off'));
nk_probe_err('anova2', 'E', 'no_args',  1, @() anova2());
nk_probe_err('anova2', 'E', 'bad_reps', 1, @() anova2(aov2_X, 3, 'off'));

%% 22. kruskalwallis
nk_probe('kruskalwallis', 'A', 'mat_off',    1, @() kruskalwallis(aov1_X, [], 'off'));
nk_probe('kruskalwallis', 'A', 'vec_grp',    1, @() kruskalwallis([1, 2, 1.5, 5, 6, 5.5, 9, 10], [1, 1, 1, 2, 2, 2, 3, 3], 'off'));
nk_probe('kruskalwallis', 'C', 'nout3_full', 3, @() kruskalwallis(aov1_X, {'A', 'B', 'C'}, 'off'));
nk_probe_err('kruskalwallis', 'E', 'no_args',      1, @() kruskalwallis());
nk_probe_err('kruskalwallis', 'E', 'grp_mismatch', 1, @() kruskalwallis([1, 2, 3], [1, 2], 'off'));

%% 23. friedman
nk_probe('friedman', 'A', 'reps1_off',  1, @() friedman(aov1_X, 1, 'off'));
nk_probe('friedman', 'A', 'reps2_off',  1, @() friedman(aov2_X, 2, 'off'));
nk_probe('friedman', 'C', 'nout3_full', 3, @() friedman(aov1_X, 1, 'off'));
nk_probe_err('friedman', 'E', 'no_args',  1, @() friedman());
nk_probe_err('friedman', 'E', 'bad_reps', 1, @() friedman(aov2_X, 3, 'off'));

%% 24. multcompare
nk_probe('multcompare', 'A', 'tukey_default', 1, @() h_multcmp(aov1_X, 'tukey-kramer', 0.05));
nk_probe('multcompare', 'B', 'bonferroni',    2, @() h_multcmp(aov1_X, 'bonferroni', 0.01));
nk_probe('multcompare', 'B', 'lsd_scheffe',   2, @() h_multcmp(aov1_X, 'scheffe', 0.05));
nk_probe('multcompare', 'C', 'nout4_gnames',  4, @() h_multcmp4(aov1_X));
nk_probe_err('multcompare', 'E', 'no_args',    1, @() multcompare());
nk_probe_err('multcompare', 'E', 'bad_struct', 1, @() multcompare(struct('bad', 1), 'Display', 'off'));

%% 25. bootstrp
nk_probe('bootstrp', 'A', 'degen_const', 1, @() bootstrp(8, @mean, [5.0; 5.0; 5.0; 5.0]));
nk_probe('bootstrp', 'B', 'stoch_mean',  1, @() h_chk_bootstrp(s1'));
nk_probe('bootstrp', 'C', 'nout2_sam',   1, @() h_chk_bootsam(s1'));
nk_probe_err('bootstrp', 'E', 'too_few_args', 1, @() bootstrp(10, @mean));
nk_probe_err('bootstrp', 'E', 'neg_nboot',    1, @() bootstrp(-5, @mean, s1'));

%% 26. bootci
nk_probe('bootci', 'B', 'stoch_per',  1, @() h_chk_bootci(s1', 'percentile'));
nk_probe('bootci', 'B', 'stoch_norm', 1, @() h_chk_bootci(s1', 'normal'));
nk_probe('bootci', 'B', 'stoch_bca',  1, @() h_chk_bootci(s1', 'bca'));
nk_probe_err('bootci', 'E', 'too_few_args', 1, @() bootci(50, @mean));
nk_probe_err('bootci', 'E', 'bad_type',     1, @() bootci(20, {@mean, s1'}, 'type', '__bad__'));

%% 27. jackknife
nk_probe('jackknife', 'A', 'mean_1d',  1, @() jackknife(@mean, s1'));
nk_probe('jackknife', 'A', 'std_1d',   1, @() jackknife(@std, s1'));
nk_probe('jackknife', 'A', 'two_vecs', 1, @() jackknife(@(x, y) mean(x .* y), s1', s2'));
nk_probe('jackknife', 'D', 'multi_fn', 1, @() jackknife(@(x) [mean(x), var(x)], s1'));
nk_probe_err('jackknife', 'E', 'too_few_args', 1, @() jackknife(@mean));
nk_probe_err('jackknife', 'E', 'len_mismatch', 1, @() jackknife(@(x, y) mean(x + y), s1', s2_sh'));

%% 28. crossval
nk_probe('crossval', 'A', 'loocv_mse', 1, @() crossval('mse', (1:8)', (2.1 * (1:8)' + 0.5), 'Predfun', @h_ols_pred, 'leaveout', 1));
nk_probe('crossval', 'B', 'loocv_mcr', 1, @() crossval('mcr', [-3; -2; -1; 2; 3; 4], [1; 1; 1; 2; 2; 2], 'Predfun', @h_nc_pred, 'leaveout', 1));
nk_probe('crossval', 'B', 'custom_fn', 1, @() crossval(@(Xtr, Xte) sum((Xte - mean(Xtr, 1)).^2), (1:6)', 'leaveout', 1));
nk_probe_err('crossval', 'E', 'too_few_args', 1, @() crossval('mse'));
nk_probe_err('crossval', 'E', 'row_mismatch', 1, @() crossval('mse', (1:6)', (1:4)', 'Predfun', @h_ols_pred, 'leaveout', 1));

%% 29. ecdf
nk_probe('ecdf', 'A', 'basic_cdf',  2, @() ecdf([2.0, 1.0, 3.0, 2.0, 5.0]));
nk_probe('ecdf', 'B', 'survivor',   2, @() ecdf([2.0, 1.0, 3.0, 4.0, 5.0], 'Function', 'survivor'));
nk_probe('ecdf', 'B', 'cumhazard',  2, @() ecdf([1.0, 2.0, 3.0, 4.0, 5.0], 'Function', 'cumhazard'));
nk_probe('ecdf', 'B', 'cens_freq',  2, @() ecdf([1.0, 2.0, 3.0, 4.0, 5.0], 'Censoring', [0, 1, 0, 0, 1], 'Frequency', [1, 2, 1, 3, 1]));
nk_probe('ecdf', 'C', 'nout4_bnds', 4, @() ecdf([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], 'Alpha', 0.1));
nk_probe_err('ecdf', 'E', 'no_args', 1, @() ecdf());
nk_probe_err('ecdf', 'E', 'mat_2d',  2, @() ecdf(F.mat));

%% 30. ecdfhist
nk_probe('ecdfhist', 'A', 'default_10', 1, @() h_ecdfhist([1, 2, 2, 3, 4, 5, 7, 8, 9, 10], []));
nk_probe('ecdfhist', 'A', 'nbins_4',    2, @() h_ecdfhist([1, 2, 2, 3, 4, 5, 7, 8, 9, 10], 4));
nk_probe('ecdfhist', 'B', 'centers',    2, @() h_ecdfhist([1, 2, 3, 4, 5, 6, 7, 8], [2.0, 4.5, 7.0]));
nk_probe_err('ecdfhist', 'E', 'too_few_args', 1, @() ecdfhist([0, 0.5, 1]));
nk_probe_err('ecdfhist', 'E', 'neg_nbins',    1, @() ecdfhist([0, 0.5, 1], [1, 2, 3], -3));

%% 31. ksdensity
nk_probe('ksdensity', 'A', 'pts_pdf',    2, @() ksdensity(s1, [1.0, 2.0, 2.5, 3.0, 4.0]));
nk_probe('ksdensity', 'B', 'epanech_bw', 2, @() ksdensity(s1, [1.5, 2.5, 3.5], 'Kernel', 'epanechnikov', 'Bandwidth', 0.8));
nk_probe('ksdensity', 'B', 'func_cdf',   2, @() ksdensity(s1, [1.5, 2.5, 3.5], 'Function', 'cdf', 'Bandwidth', 0.7));
nk_probe('ksdensity', 'B', 'pos_supp',   2, @() ksdensity(s1, [1.0, 2.5, 4.0], 'Support', 'positive'));
nk_probe('ksdensity', 'C', 'nout3_bw',   3, @() ksdensity(s1, [1.5, 2.5, 3.5]));
nk_probe_err('ksdensity', 'E', 'no_args',    1, @() ksdensity());
nk_probe_err('ksdensity', 'E', 'bad_kernel', 2, @() ksdensity(s1, 'Kernel', '__bad__'));

%% 32. kde
nk_probe('kde', 'A', 'eval_pts_bw', 2, @() kde(s1, 'Bandwidth', 0.6, 'EvaluationPoints', [1.0, 2.0, 2.5, 3.0, 4.0]));
nk_probe('kde', 'B', 'prob_cdf',    2, @() kde(s1, 'Bandwidth', 0.6, 'EvaluationPoints', [1.0, 2.5, 4.0], 'ProbabilityFcn', 'cdf'));
nk_probe('kde', 'C', 'nout3_bw',    3, @() kde(s1, 'EvaluationPoints', [1.5, 2.5, 3.5]), 1e-5);
nk_probe('kde', 'D', 'single_in',   2, @() kde(single(s1), 'Bandwidth', 0.6, 'EvaluationPoints', single([1.5, 2.5, 3.5])), 1e-5);
nk_probe_err('kde', 'E', 'no_args', 1, @() kde());
nk_probe_err('kde', 'E', 'neg_bw',  2, @() kde(s1, 'Bandwidth', -0.5));

%% Local deterministic helpers
function [c, m] = h_multcmp(X, ctype, alpha)
    [~, ~, st] = anova1(X, {'G1', 'G2', 'G3'}, 'off');
    [c, m] = multcompare(st, 'CriticalValueType', ctype, 'Alpha', alpha, 'Display', 'off');
end

function [c, m, h, gn] = h_multcmp4(X)
    [~, ~, st] = anova1(X, {'G1', 'G2', 'G3'}, 'off');
    [c, m, h, gn] = multcompare(st, 'Display', 'off');
end

function out = h_chk_bootstrp(x)
    rng(42, 'twister');
    B = bootstrp(1000, @mean, x);
    ok = isequal(size(B), [1000, 1]) && all(isfinite(B)) && ...
         all(B >= min(x)) && all(B <= max(x)) && abs(mean(B) - mean(x)) < 0.08;
    out = {class(B), size(B), ok};
end

function out = h_chk_bootsam(x)
    rng(42, 'twister');
    n = numel(x);
    [B, sam] = bootstrp(25, @mean, x);
    recomputed = mean(x(sam), 1)';
    ok = isequal(size(B), [25, 1]) && isequal(size(sam), [n, 25]) && ...
         all(sam(:) >= 1) && all(sam(:) <= n) && max(abs(B - recomputed)) < 1e-12;
    out = {size(B), size(sam), ok};
end

function out = h_chk_bootci(x, ci_type)
    rng(42, 'twister');
    ci = bootci(800, {@mean, x}, 'type', ci_type, 'alpha', 0.05);
    mx = mean(x);
    ok = isequal(size(ci), [2, 1]) && all(isfinite(ci)) && ...
         ci(1) < mx && mx < ci(2) && (ci(2) - ci(1)) > 0.1 && (ci(2) - ci(1)) < 2.0;
    out = {class(ci), size(ci), ok};
end

function yfit = h_ols_pred(Xtr, ytr, Xte)
    Ztr = [ones(size(Xtr, 1), 1), Xtr];
    Zte = [ones(size(Xte, 1), 1), Xte];
    b = Ztr \ ytr;
    yfit = Zte * b;
end

function yfit = h_nc_pred(Xtr, ytr, Xte)
    u = unique(ytr);
    m1 = mean(Xtr(ytr == u(1), :), 1);
    m2 = mean(Xtr(ytr == u(2), :), 1);
    d1 = abs(Xte - m1);
    d2 = abs(Xte - m2);
    yfit = repmat(u(1), size(Xte, 1), 1);
    yfit(d2 < d1) = u(2);
end

function [n, c] = h_ecdfhist(y, arg3)
    [f, x] = ecdf(y);
    if isempty(arg3)
        [n, c] = ecdfhist(f, x);
    else
        [n, c] = ecdfhist(f, x, arg3);
    end
end
