% Clean-room (0BSD) 5-Axis API probes: JSON serialization, legacy date/time
% functions, workspace/code execution, error/validation helpers & strtok/fscanf.

F = nk_api_fixtures();

% ── jsonencode & jsondecode ──────────────────────────────────────────────
st_j = struct('id', 7, 'tags', {{'x', 'y'}}, 'ok', true, 'vec', [1.5, -2.0]);
nk_probe('jsonencode', 'A', 'struct_basic',     1, @() jsonencode(st_j));
nk_probe('jsonencode', 'B', 'pretty_print',     1, @() contains(jsonencode(struct('a', 1), 'PrettyPrint', true), newline));
nk_probe('jsonencode', 'B', 'nan_inf_null',     1, @() jsonencode([1, NaN, Inf]));
nk_probe('jsonencode', 'B', 'nan_inf_false_nv', 1, @() jsonencode([1, 2], ConvertInfAndNaN=false));
nk_probe('jsonencode', 'D', 'empty_cell',       1, @() jsonencode({}));
nk_probe('jsonencode', 'B', 'nan_inf_literal_false', 1, @() jsonencode([1, NaN, Inf], 'ConvertInfAndNaN', false));
nk_probe_err('jsonencode', 'E', 'err_bad_nv',        1, @() jsonencode(1, '__BadOpt__', true));

nk_probe('jsondecode', 'A', 'object_to_struct', 1, @() jsondecode('{"a":10,"b":[1,2,3],"ok":false}'));
nk_probe('jsondecode', 'D', 'string_scalar_in', 1, @() jsondecode("[10, 20, null]"));
nk_probe_err('jsondecode', 'E', 'err_malformed',1, @() jsondecode('{bad json'));
nk_probe_err('jsondecode', 'E', 'err_0args',    1, @() jsondecode());

% ── Legacy date/time: datenum, datevec, datestr, etime, weekday, calendar ─
nk_probe('datenum', 'A', 'ymd_3args',           1, @() datenum(2026, 3, 15));
nk_probe('datenum', 'A', 'ymdhms_6args',        1, @() datenum(2026, 3, 15, 12, 30, 0));
nk_probe('datenum', 'A', 'iso_str_fmt',         1, @() datenum('2026-03-15', 'yyyy-mm-dd'));
nk_probe_err('datenum', 'E', 'err_0args',       1, @() datenum());

dn_ref = datenum(2026, 3, 15, 6, 15, 30);
nk_probe('datevec', 'A', '1out_vec6',           1, @() datevec(dn_ref));
nk_probe('datevec', 'C', '3out_ymd',            3, @() datevec(datenum(2026, 3, 15)));
nk_probe('datevec', 'C', '6out_ymdhms',         6, @() datevec(dn_ref));

nk_probe('datestr', 'A', 'custom_iso',          1, @() datestr(dn_ref, 'yyyy-mm-dd HH:MM:SS'));
nk_probe('datestr', 'B', 'vec_input_iso',       1, @() datestr([2026, 12, 31, 0, 0, 0], 'yyyy/mm/dd'));

nk_probe('etime', 'A', 'diff_seconds',          1, @() etime([2026, 3, 15, 1, 2, 10], [2026, 3, 15, 1, 0, 5]));
nk_probe_err('etime', 'E', 'err_badlen',        1, @() etime([2026, 3], [2026, 3]));

nk_probe('weekday', 'A', '1out_dow',            1, @() weekday(datenum(2026, 3, 15)));
nk_probe('weekday', 'C', '2out_short',          2, @() weekday(datenum(2026, 3, 15)));
nk_probe('weekday', 'B', '2out_long',           2, @() weekday(datenum(2026, 3, 15), 'long'));

nk_probe('calendar', 'A', 'ym_6x7_grid',        1, @() calendar(2024, 2)); % leap Feb 2024
nk_probe_err('calendar', 'E', 'err_bad_month',  1, @() calendar(2024, 13));

% ── String legacy & fscanf: strtok, findstr, isstr, setstr, fscanf ───────
nk_probe('strtok', 'A', 'ws_1out',              1, @() strtok('  alpha  beta gamma'));
nk_probe('strtok', 'C', 'ws_2out_rem',          2, @() strtok('  alpha  beta', ' '));
nk_probe('strtok', 'B', 'custom_delim',         2, @() strtok('key=value=99', '='));
nk_probe('strtok', 'D', 'string_scalar',        2, @() strtok("one:two", ":"));

nk_probe('findstr', 'A', 'substr_hits',         1, @() findstr('abracadabra', 'abra'));
nk_probe('findstr', 'D', 'symmetric_order',     1, @() findstr('abra', 'abracadabra'));

nk_probe('fscanf', 'A', 'file_1out',            1, @() h_fscanf_test(false));
nk_probe('fscanf', 'C', 'file_2out_cnt',        2, @() h_fscanf_test(true));

% ── Error, Assertion & Argument Validation Builtins ──────────────────────
nk_probe('assert', 'A', 'true_cond_noop',       0, @() assert(true));
nk_probe('assert', 'B', 'true_with_msg_fmt',    0, @() assert(2 + 2 == 4, 'MathPkg:Id', 'Failed %d', 4));
nk_probe_err('assert', 'E', 'false_throws',     0, @() assert(false, 'Test:Fail', 'boom %d', 7));
nk_probe_err('assert', 'E', 'err_0args',        0, @() assert());

nk_probe('error', 'A', 'empty_char_noop',       0, @() error(''));
nk_probe('error', 'A', 'empty_struct_noop',     0, @() error(struct([])));
nk_probe_err('error', 'E', 'msg_throws',        0, @() error('plain error'));
nk_probe_err('error', 'E', 'id_fmt_throws',     0, @() error('Pkg:Bad', 'code %d', 42));

nk_probe('MException', 'A', 'ctor_props',       2, @() h_mexception_props());
nk_probe_err('rethrow', 'E', 'rethrows_me',     0, @() rethrow(MException('Pkg:Rethrow', 'rethrown')));

nk_probe('validateattributes', 'A', 'valid_pos_mat', 0, @() validateattributes([1, 2; 3, 4], {'double'}, {'2d', 'positive', 'size', [2, 2]}));
nk_probe_err('validateattributes', 'E', 'fail_neg',  0, @() validateattributes([1, -2], {'double'}, {'positive'}));
nk_probe_err('validateattributes', 'E', 'fail_cls',  0, @() validateattributes('abc', {'numeric'}, {'nonempty'}));

nk_probe('validatestring', 'A', 'prefix_ci_match',   1, @() validatestring('Omit', {'includenan', 'omitnan', 'all'}));
nk_probe_err('validatestring', 'E', 'ambig_err',     1, @() validatestring('in', {'includenan', 'intersect'}));

nk_probe('mustBeNumeric',     'A', 'pass_int',  0, @() mustBeNumeric(int32([1, 2])));
nk_probe_err('mustBeNumeric', 'E', 'fail_char', 0, @() mustBeNumeric('abc'));
nk_probe('mustBeReal',        'A', 'pass_real', 0, @() mustBeReal([1.5, -2.0]));
nk_probe_err('mustBeReal',    'E', 'fail_cplx', 0, @() mustBeReal(1 + 2i));
nk_probe('mustBeFinite',      'A', 'pass_fin',  0, @() mustBeFinite([0, -3.5]));
nk_probe_err('mustBeFinite',  'E', 'fail_inf',  0, @() mustBeFinite([1, Inf]));
nk_probe('mustBePositive',    'A', 'pass_pos',  0, @() mustBePositive([0.1, 5]));
nk_probe_err('mustBePositive','E', 'fail_zero', 0, @() mustBePositive([0, 1]));
nk_probe('mustBeNonnegative', 'A', 'pass_zero', 0, @() mustBeNonnegative([0, 3]));
nk_probe_err('mustBeNonnegative','E','fail_neg',0, @() mustBeNonnegative([-0.1, 1]));
nk_probe('mustBeInteger',     'A', 'pass_flint',0, @() mustBeInteger([-2.0, 0.0, 5.0]));
nk_probe_err('mustBeInteger', 'E', 'fail_frac', 0, @() mustBeInteger(1.5));
nk_probe('mustBeNonempty',    'A', 'pass_1x1',  0, @() mustBeNonempty(0));
nk_probe_err('mustBeNonempty','E', 'fail_empty',0, @() mustBeNonempty([]));
nk_probe('mustBeMember',      'A', 'pass_str',  0, @() mustBeMember('fast', {'slow', 'fast'}));
nk_probe_err('mustBeMember',  'E', 'fail_mem',  0, @() mustBeMember('turbo', {'slow', 'fast'}));

% ── Workspace, Dynamic Eval & Identifier Predicates ──────────────────────
nk_probe('isvarname', 'A', 'valid_ident',       1, @() isvarname('valid_Name_9'));
nk_probe('isvarname', 'D', 'invalid_digit_kw',  1, @() [isvarname('9bad'), isvarname('for'), isvarname('')]);
nk_probe('iskeyword', 'A', 'check_kw_vs_id',    1, @() [iskeyword('classdef'), iskeyword('while'), iskeyword('properties')]);
nk_probe('iskeyword', 'C', 'list_all_count',    1, @() numel(iskeyword()) >= 15);
nk_probe('namelengthmax', 'A', 'positive_int',  1, @() namelengthmax());

nk_probe('eval',   'A', 'expr_1out',            1, @() eval('3 * 7 + 1'));
nk_probe('eval',   'B', 'try_fallback_2arg',    1, @() eval(' error(''x'') ', '99'));
nk_probe('evalc',  'A', 'capture_disp',         1, @() strtrim(evalc('fprintf(''hello_%d'', 42)')));
nk_probe('evalin', 'A', 'caller_scope',         1, @() h_evalin_assignin());
nk_probe('assignin','A','caller_mut',           1, @() h_evalin_assignin());
nk_probe('who',    'A', 'local_pattern',        1, @() h_who_whos(false));
nk_probe('whos',   'A', 'local_struct_info',    1, @() h_who_whos(true));

% ── Local helpers ────────────────────────────────────────────────────────
function varargout = h_fscanf_test(two_out)
    tmp = [tempname, '.txt'];
    c = onCleanup(@() h_rm(tmp));
    fid = fopen(tmp, 'w');
    fprintf(fid, '10 25 40 55');
    fclose(fid);
    fid = fopen(tmp, 'r');
    c2 = onCleanup(@() fclose(fid));
    if two_out
        [A, cnt] = fscanf(fid, '%d', [2, 2]);
        varargout{1} = A;
        varargout{2} = cnt;
    else
        varargout{1} = fscanf(fid, '%d');
    end
end

function h_rm(p)
    if isfile(p)
        delete(p);
    end
end

function [id, msg] = h_mexception_props()
    me = MException('NumKit:ApiTest', 'Value %d out of range', -9);
    id = me.identifier;
    msg = me.message;
end

function res = h_evalin_assignin()
    loc_x = 10; %#ok<NASGU>
    sub_mutate_caller();
    res = eval('loc_x + loc_added');
end

function sub_mutate_caller()
    v = evalin('caller', 'loc_x * 3');
    assignin('caller', 'loc_added', v + 5);
end

function out = h_who_whos(use_whos)
    var_alpha = [1, 2, 3]; %#ok<NASGU>
    var_beta  = int16([4; 5]); %#ok<NASGU>
    other     = 'skip'; %#ok<NASGU>
    if use_whos
        w = whos('var_*');
        out = {numel(w), w(1).name, w(1).size, w(1).class, w(2).name, w(2).class};
    else
        names = sort(who('var_*'));
        out = names(:)';
    end
end
