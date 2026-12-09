% @tags: datetime, duration, categorical, ordinal
% Core `duration`, `datetime`, and ordinal `categorical` arithmetic, differences,
% calendar extraction, category counts, and relational comparisons.
% (Extracted into primitive/string/cell `out_*` variables for snapshot capture.)

% --- duration ---
d1 = duration(1, 30, 0);
d2 = d1 + minutes(45);
d_vec = hours([1, 2.5]) + seconds([30, 90]);

out_dur_cls   = class(d1);
out_d2_hours  = hours(d2);
out_d2_mins   = minutes(d2);
out_d2_secs   = seconds(d2);
out_dvec_secs = seconds(d_vec);
out_dur_gt    = (d2 > d1);

% --- datetime ---
dt_start = datetime(2026, 3, 1);
dt_end   = datetime(2026, 3, 15);
dt_noon  = datetime(2026, 3, 15, 12, 0, 0);

out_dt_cls         = class(dt_start);
out_diff_whole_days = days(dt_end - dt_start);
out_diff_half_days  = days(dt_noon - dt_start);
out_diff_hours      = hours(dt_noon - dt_start);

dt_seq = dt_start + days(0:2:6);
out_seq_ymd = [year(dt_seq); month(dt_seq); day(dt_seq)];
out_dt_cmp  = [dt_start < dt_end, dt_end == datetime(2026, 3, 15)];

% --- categorical (ordinal and undefined values) ---
c = categorical( ...
    {'low', 'high', 'low', 'med', 'high'}, ...
    {'low', 'med', 'high'}, ...
    'Ordinal', true);

out_cat_cls    = class(c);
out_isordinal  = isordinal(c);
out_categories = categories(c);
out_counts     = countcats(c);
out_lt_med     = (c < 'med');
out_ge_med     = (c >= 'med');
out_eq_high    = (c == 'high');
out_cat_strs   = string(c);

c_undef = categorical({'a', 'unlisted', 'b'}, {'a', 'b'});
out_isundefined = isundefined(c_undef);
