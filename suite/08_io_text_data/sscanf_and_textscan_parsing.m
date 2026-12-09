% SPDX-License-Identifier: 0BSD
% @expect: ok
% @tags: sscanf, textscan, parsing, csv

% Column-major matrix fill from sscanf with size [2, 3]
[vals, cnt, errmsg, nextidx] = sscanf('10 20 30 40 50 60', '%d', [2, 3]);
out_ss_mat = vals;
out_ss_cnt = cnt;
out_ss_err_empty = isempty(errmsg);
out_ss_next = nextidx;

% sscanf stopping at first non-matching token and reporting nextidx
src_mixed = '12 34.5 xyz 99';
[v_stop, c_stop, err_stop, next_stop] = sscanf(src_mixed, '%f');
out_stop_vals = v_stop;
out_stop_cnt = c_stop;
out_stop_has_err = ~isempty(err_stop);
out_stop_next = next_stop;
out_stop_tail = src_mixed(next_stop:end);

% Skipped fields with %*s
out_ss_skip = sscanf('key 42 key -7 key 105', '%*s %d');

% textscan with Delimiter, HeaderLines, CommentStyle, and TreatAsEmpty
csv_str = sprintf([ ...
    'col_name,col_val,col_int\n', ...
    '# comment immediately after header\n', ...
    'alpha,1.5,10\n', ...
    'beta,NA,-25\n', ...
    '# comment mid-stream\n', ...
    'gamma,3.25,40\n']);

C = textscan(csv_str, '%s %f %d', ...
    'Delimiter', ',', ...
    'HeaderLines', 1, ...
    'CommentStyle', '#', ...
    'TreatAsEmpty', 'NA');

out_ts_names = C{1};
out_ts_floats = C{2};
out_ts_float_isnan = isnan(C{2});
out_ts_ints = C{3};
out_ts_int_class = class(C{3});
