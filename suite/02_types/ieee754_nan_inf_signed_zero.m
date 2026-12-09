% @tags: ieee754, nan, inf, signed-zero, min, max, atan2
% IEEE-754 special values: NaN comparisons, Inf arithmetic, signed zero (-0.0),
% branch sensitivity of `atan2`, and `'omitnan'` vs `'includenan'` reductions.

nz = -0.0;
pz = 0.0;

out_nan_eq = (NaN == NaN);
out_nan_ne = (NaN ~= NaN);
out_nan_lt = (NaN < 0);
out_nan_gt = (NaN > 0);
out_isequal_nan  = isequal(NaN, NaN);
out_isequaln_nan = isequaln(NaN, NaN);

vec = [NaN, Inf, -Inf, pz, nz, -42.5];
out_isnan    = isnan(vec);
out_isinf    = isinf(vec);
out_isfinite = isfinite(vec);

% Infinite and indeterminate forms:
out_inf_sub_inf  = Inf - Inf;
out_inf_add_inf  = Inf + Inf;
out_zero_mul_inf = 0.0 * Inf;
out_inf_div_inf  = Inf / Inf;
out_div_pos_zero = 1.0 / pz;
out_div_neg_zero = 1.0 / nz;
out_signed_zero_eq = (pz == nz);
out_neg_zero_val = nz;

% Branch cut sensitivity to signed zero in atan2(y, x) along negative real axis:
out_atan2_neg_zero = atan2(nz, -1.0); % -pi
out_atan2_pos_zero = atan2(pz, -1.0); % +pi

% NaN propagation modes in min / max:
sample = [4.0, NaN, -2.5, 9.0, NaN];
out_min_omit = min(sample, [], 'omitnan');
out_min_incl = min(sample, [], 'includenan');
out_max_omit = max(sample, [], 'omitnan');
out_max_incl = max(sample, [], 'includenan');
