% SPDX-License-Identifier: 0BSD
% 14_strfun_regex.m — 5-Axis MATLAB R2025b API conformance probes:
% regular expression matching, token extraction, replacement, and translation
% (`regexp`, `regexpi`, `regexprep`, `regexptranslate`).

F = nk_api_fixtures();

rx_dates = 'Events: 2025-03-14 and 2026-11-09 confirmed';
rx_dpat  = '(?<year>\d{4})-(?<month>\d{2})-(?<day>\d{2})';
rx_lines = sprintf('alpha 10\nbeta 20\ngamma 30');

%% regexp — Axis A: core patterns, quantifiers, lookaround, backreferences
nk_probe('regexp', 'A', 'start_basic', 1, @() regexp('abracadabra', 'abra'));
nk_probe('regexp', 'A', 'no_match_empty', 1, @() regexp('abcdef', '\d+'));
nk_probe('regexp', 'A', 'char_classes_quantifiers', 1, @() regexp('id_01 id_222 id_3', 'id_\d{2,3}', 'match'));
nk_probe('regexp', 'A', 'alternation_groups', 1, @() regexp('cat dog bird cow', 'cat|bird', 'match'));
nk_probe('regexp', 'A', 'greedy_vs_lazy', 1, @() {regexp('<a>1</a><a>2</a>', '<a>.*</a>', 'match'), regexp('<a>1</a><a>2</a>', '<a>.*?</a>', 'match')});
nk_probe('regexp', 'A', 'lookahead_pos_neg', 1, @() {regexp('10px 20em 30px', '\d+(?=px)', 'match'), regexp('10px 20em 30px', '\d+(?!px|\d)', 'match')});
nk_probe('regexp', 'A', 'lookbehind_pos_neg', 1, @() {regexp('$10 #20 $30', '(?<=\$)\d+', 'match'), regexp('$10 #20 $30', '(?<!\$|\d)\d+', 'match')});
nk_probe('regexp', 'A', 'backref_numbered', 1, @() regexp('aba coco xyx abcd', '(\w)\w\1', 'match'));
nk_probe('regexp', 'A', 'backref_named', 1, @() regexp('<b1>ok</b1> <b2>bad</b3>', '<(?<t>\w+)>.*?</\k<t>>', 'match'));
nk_probe('regexp', 'A', 'unmatched_optional_token', 1, @() regexp('x1 y', '([a-z])(\d)?', 'tokens'));

%% regexp — Axis B: output keywords & matching option flags
nk_probe('regexp', 'B', 'kw_start', 1, @() regexp(rx_dates, rx_dpat, 'start'));
nk_probe('regexp', 'B', 'kw_end', 1, @() regexp(rx_dates, rx_dpat, 'end'));
nk_probe('regexp', 'B', 'kw_match', 1, @() regexp(rx_dates, rx_dpat, 'match'));
nk_probe('regexp', 'B', 'kw_tokens', 1, @() regexp(rx_dates, rx_dpat, 'tokens'));
nk_probe('regexp', 'B', 'kw_tokenExtents', 1, @() regexp(rx_dates, rx_dpat, 'tokenExtents'));
nk_probe('regexp', 'B', 'kw_names', 1, @() regexp(rx_dates, rx_dpat, 'names'));
nk_probe('regexp', 'B', 'kw_split', 1, @() regexp('a,b;  c,,d', '[,;]\s*', 'split'));
nk_probe('regexp', 'B', 'kw_string_scalars', 1, @() regexp(rx_dates, rx_dpat, "match", "once"));
nk_probe('regexp', 'B', 'kw_mixed_case', 1, @() regexp(rx_dates, rx_dpat, 'Match', 'Once'));
nk_probe('regexp', 'B', 'opt_once_match', 1, @() regexp(rx_dates, rx_dpat, 'match', 'once'));
nk_probe('regexp', 'B', 'opt_once_nomatch_char_str', 1, @() {regexp('abcdef', '\d+', 'match', 'once'), regexp("abcdef", "\d+", 'match', 'once')});
nk_probe('regexp', 'B', 'opt_once_tokens', 1, @() regexp(rx_dates, rx_dpat, 'tokens', 'once'));
nk_probe('regexp', 'B', 'opt_once_names_hit_miss', 1, @() {regexp(rx_dates, rx_dpat, 'names', 'once'), regexp('none', rx_dpat, 'names', 'once')});
nk_probe('regexp', 'B', 'opt_once_split', 1, @() regexp('a:b:c:d', ':', 'split', 'once'));
nk_probe('regexp', 'B', 'opt_all_explicit', 1, @() regexp('a1 b2 c3', '\w\d', 'match', 'all'));
nk_probe('regexp', 'B', 'opt_emptymatch_vs_noempty', 1, @() {regexp('abc', 'x*', 'start', 'noemptymatch'), regexp('abc', 'x*', 'start', 'emptymatch')});
nk_probe('regexp', 'B', 'opt_dotexceptnewline_vs_dotall', 1, @() {regexp(rx_lines, 'alpha.*20', 'match', 'dotall'), regexp(rx_lines, 'alpha.*20', 'match', 'dotexceptnewline')});
nk_probe('regexp', 'B', 'opt_lineanchors_vs_stringanchors', 1, @() {regexp(rx_lines, '^\w+', 'match', 'stringanchors'), regexp(rx_lines, '^\w+', 'match', 'lineanchors')});
nk_probe('regexp', 'B', 'opt_freespacing_vs_literal', 1, @() {regexp('2025-03', '\d{4} - \d{2}', 'match', 'freespacing'), regexp('2025-03', '\d{4} - \d{2}', 'match', 'literalspacing')});
nk_probe('regexp', 'B', 'opt_ignorecase_flag', 1, @() regexp('AbC abc ABC', 'abc', 'start', 'ignorecase'));
nk_probe('regexp', 'B', 'opt_forceCellOutput_once', 1, @() regexp('a1 b2', '\d', 'match', 'once', 'forceCellOutput'));
nk_probe('regexp', 'B', 'opt_forceCellOutput_start', 1, @() regexp('a1 b2', '\d', 'start', 'forceCellOutput'));
nk_probe('regexp', 'B', 'opt_warnings_nowarnings', 1, @() regexp('x=42', '\d+', 'match', 'nowarnings'));

%% regexp — Axis C: multi-output arities (nout = 2..6) & multi-keyword ordering
nk_probe('regexp', 'C', 'nout2_default_start_end', 2, @() regexp(rx_dates, rx_dpat));
nk_probe('regexp', 'C', 'nout3_default_with_extents', 3, @() regexp(rx_dates, rx_dpat));
nk_probe('regexp', 'C', 'nout4_default_with_match', 4, @() regexp(rx_dates, rx_dpat));
nk_probe('regexp', 'C', 'nout5_default_with_tokens', 5, @() regexp(rx_dates, rx_dpat));
nk_probe('regexp', 'C', 'nout6_default_with_names', 6, @() regexp(rx_dates, rx_dpat));
nk_probe('regexp', 'C', 'nout5_multi_kw_canonical', 5, @() regexp(rx_dates, rx_dpat, 'match', 'tokens', 'tokenExtents', 'names', 'split'));
nk_probe('regexp', 'C', 'nout3_reordered_keywords', 3, @() regexp('a1:b2:c3', ':', 'split', 'match', 'start'));
nk_probe('regexp', 'C', 'nout2_once_match_tokens', 2, @() regexp(rx_dates, rx_dpat, 'match', 'tokens', 'once'));

%% regexp — Axis D: char, cellstr, string scalar/2D, and pattern cell polymorphism
nk_probe('regexp', 'D', 'char_with_pattern_cell', 1, @() regexp('item_42_ok', {'[a-z]+', '\d+'}, 'match'));
nk_probe('regexp', 'D', 'cellstr_with_scalar_pat', 1, @() regexp({'a10', 'b200', 'none'}, '\d+', 'match'));
nk_probe('regexp', 'D', 'cellstr_pairwise_pats', 1, @() regexp({'abc123', 'abc123'}, {'[a-z]+', '\d+'}, 'match'));
nk_probe('regexp', 'D', 'string_scalar_match_split', 1, @() {regexp("a1-b2-c3", "\w\d", 'match'), regexp("a1-b2-c3", "-", 'split')});
nk_probe('regexp', 'D', 'string_2d_array', 1, @() regexp(F.str_arr, '[A-Za-z]{4}', 'match'));
nk_probe('regexp', 'D', 'empty_char_and_str', 1, @() {regexp('', 'a', 'match'), regexp("", "a", 'match')});

%% regexp — Axis E: negative contract / runtime errors
nk_probe_err('regexp', 'E', 'one_arg', 1, @() regexp('abc'));
nk_probe_err('regexp', 'E', 'unknown_option', 1, @() regexp('abc', 'a', 'not_a_valid_flag'));
nk_probe_err('regexp', 'E', 'mismatched_cell_sizes', 1, @() regexp({'a', 'b'}, {'a', 'b', 'c'}));
nk_probe_err('regexp', 'E', 'numeric_text_err', 1, @() regexp(123, 'a'));
nk_probe_err('regexp', 'E', 'numeric_pat_err', 1, @() regexp('abc', 123));
nk_probe_err('regexp', 'E', 'nout7_too_many', 7, @() regexp('abc', 'a'));

%% regexpi — Axis A: case-insensitive matching & backreferences
nk_probe('regexpi', 'A', 'start_icase_basic', 1, @() regexpi('AbC abc aBc ABC', 'abc'));
nk_probe('regexpi', 'A', 'no_match_empty', 1, @() regexpi('abcdef', '\d+'));
nk_probe('regexpi', 'A', 'backref_icase', 1, @() regexpi('AbA cOc XyZ', '([a-z])[a-z]\1', 'match'));
nk_probe('regexpi', 'A', 'named_tokens_icase', 1, @() regexpi('Key=VAL1 key=val2', '(?<k>key)=(?<v>val\d)', 'names'));

%% regexpi — Axis B: keywords & flags
nk_probe('regexpi', 'B', 'kw_start_and_end', 1, @() {regexpi('Err:warn:ERR', 'err', 'start'), regexpi('Err:warn:ERR', 'err', 'end')});
nk_probe('regexpi', 'B', 'kw_match', 1, @() regexpi('Err:WARN:err:Info:warn', 'err|warn', 'match'));
nk_probe('regexpi', 'B', 'kw_tokens', 1, @() regexpi('V1=10 v2=20', 'v(\d)=(\d+)', 'tokens'));
nk_probe('regexpi', 'B', 'kw_tokenExtents', 1, @() regexpi('V1=10 v2=20', 'v(\d)=(\d+)', 'tokenExtents'));
nk_probe('regexpi', 'B', 'kw_names', 1, @() regexpi('ID_a1 id_B2', 'id_(?<tag>[a-z]\d)', 'names'));
nk_probe('regexpi', 'B', 'kw_split', 1, @() regexpi('oneANDtwoandTHREE', 'and', 'split'));
nk_probe('regexpi', 'B', 'kw_string_flags', 1, @() regexpi("Abc DEF abc", "abc", "match", "once"));
nk_probe('regexpi', 'B', 'opt_once_match', 1, @() regexpi('Err:WARN:err', 'err|warn', 'match', 'once'));
nk_probe('regexpi', 'B', 'opt_once_tokens_names', 2, @() regexpi('ID_A9 id_b8', 'id_(?<c>[a-z])(?<n>\d)', 'tokens', 'names', 'once'));
nk_probe('regexpi', 'B', 'opt_once_split', 1, @() regexpi('aSEP b sep c', '\s*sep\s*', 'split', 'once'));
nk_probe('regexpi', 'B', 'opt_matchcase_override', 1, @() regexpi('AbC abc ABC', 'abc', 'match', 'matchcase'));
nk_probe('regexpi', 'B', 'opt_emptymatch', 1, @() regexpi('Ab', 'z*', 'start', 'emptymatch'));
nk_probe('regexpi', 'B', 'opt_dotexceptnewline', 1, @() regexpi(rx_lines, 'ALPHA.*20', 'match', 'dotexceptnewline'));
nk_probe('regexpi', 'B', 'opt_lineanchors', 1, @() regexpi(rx_lines, '^[A-Z]+', 'match', 'lineanchors'));
nk_probe('regexpi', 'B', 'opt_freespacing', 1, @() regexpi('AbC-12', '[a-z]{3} - \d{2}', 'match', 'freespacing'));
nk_probe('regexpi', 'B', 'opt_forceCellOutput', 1, @() regexpi('Ab1 cD2', '[a-z]+\d', 'match', 'once', 'forceCellOutput'));
nk_probe('regexpi', 'B', 'opt_nowarnings', 1, @() regexpi('Test_99', 'test_\d+', 'match', 'nowarnings'));

%% regexpi — Axis C: multi-output arities
nk_probe('regexpi', 'C', 'nout2_default_start_end', 2, @() regexpi('AbC_abc', 'abc'));
nk_probe('regexpi', 'C', 'nout4_default', 4, @() regexpi('V1 v2', 'v(\d)'));
nk_probe('regexpi', 'C', 'nout5_multi_kw_canonical', 5, @() regexpi('ID_a1;id_B2', 'id_(?<k>[a-z]\d)', 'match', 'tokens', 'tokenExtents', 'names', 'split'));
nk_probe('regexpi', 'C', 'nout3_reordered_kw', 3, @() regexpi('x1SEP y2', 'sep\s*', 'split', 'end', 'start'));
nk_probe('regexpi', 'C', 'nout2_once_match_split', 2, @() regexpi('aORb or c', '\s*or\s*', 'match', 'split', 'once'));

%% regexpi — Axis D: container & shape polymorphism
nk_probe('regexpi', 'D', 'char_pattern_cell', 1, @() regexpi('NumKit_R2025B', {'numkit', 'r\d+b'}, 'match'));
nk_probe('regexpi', 'D', 'cellstr_scalar_pat', 1, @() regexpi(F.cstr, 'APPLE', 'match'));
nk_probe('regexpi', 'D', 'cellstr_pairwise_pats', 1, @() regexpi({'AbC', 'xYz'}, {'abc', 'xyz'}, 'start'));
nk_probe('regexpi', 'D', 'string_scalar', 1, @() regexpi("Alpha BETA gamma", "beta|GAMMA", 'match'));
nk_probe('regexpi', 'D', 'string_2d_arr', 1, @() regexpi(F.str_arr, 'alpha|gamma', 'match'));
nk_probe('regexpi', 'D', 'empty_inputs', 1, @() {regexpi('', 'a', 'match'), regexpi("", "a", 'match')});

%% regexpi — Axis E: negative contract / runtime errors
nk_probe_err('regexpi', 'E', 'one_arg', 1, @() regexpi('abc'));
nk_probe_err('regexpi', 'E', 'unknown_option', 1, @() regexpi('abc', 'a', 'bad_option_xyz'));
nk_probe_err('regexpi', 'E', 'mismatched_cells', 1, @() regexpi({'a', 'b', 'c'}, {'a', 'b'}));
nk_probe_err('regexpi', 'E', 'numeric_text_err', 1, @() regexpi(123, 'a'));
nk_probe_err('regexpi', 'E', 'numeric_pat_err', 1, @() regexpi('abc', 123));
nk_probe_err('regexpi', 'E', 'nout7_too_many', 7, @() regexpi('abc', 'a'));

%% regexprep — Axis A: replacements, positional/named backreferences, chained cells
nk_probe('regexprep', 'A', 'global_basic_char', 1, @() regexprep('a1 b22 c333', '\d+', '#'));
nk_probe('regexprep', 'A', 'no_match_unchanged', 1, @() regexprep('abcdef', '\d+', 'X'));
nk_probe('regexprep', 'A', 'positional_backref_swap', 1, @() regexprep('first_second third_fourth', '([a-z]+)_([a-z]+)', '$2-$1'));
nk_probe('regexprep', 'A', 'whole_match_backref_0', 1, @() regexprep('v1 and v2', 'v\d', '[$0]'));
nk_probe('regexprep', 'A', 'escaped_literal_dollar', 1, @() regexprep('price=10', '(\d+)', '\$$1.00'));
nk_probe('regexprep', 'A', 'named_token_backref', 1, @() regexprep('2025-03-14 and 2026-11-09', rx_dpat, '$<day>/$<month>/$<year>'));
nk_probe('regexprep', 'A', 'chained_cell_pats_and_reps', 1, @() regexprep('foo 123 bar', {'[a-z]+', '\d+', 'WORD'}, {'WORD', 'NUM', 'TOKEN'}));
nk_probe('regexprep', 'A', 'cell_pats_scalar_rep', 1, @() regexprep('a-b_c.d', {'-', '_', '\.'}, ':'));
nk_probe('regexprep', 'A', 'lookaround_boundary_insert', 1, @() regexprep('camelCaseIdentifier', '(?<=[a-z])(?=[A-Z])', '_'));
nk_probe('regexprep', 'A', 'erase_with_empty_rep', 1, @() regexprep('  extra   spaces  ', '\s+', ' '));

%% regexprep — Axis B: 'once', nth-occurrence integer, case & anchor flags
nk_probe('regexprep', 'B', 'opt_once', 1, @() regexprep('a1 b2 c3 d4', '\w\d', 'X', 'once'));
nk_probe('regexprep', 'B', 'opt_all_explicit', 1, @() regexprep('a1 b2 c3', '\w\d', 'X', 'all'));
nk_probe('regexprep', 'B', 'opt_nth_occurrence_1', 1, @() regexprep('a1 b2 c3 d4', '\w\d', 'X', 1));
nk_probe('regexprep', 'B', 'opt_nth_occurrence_2', 1, @() regexprep('a1 b2 c3 d4', '\w\d', 'X', 2));
nk_probe('regexprep', 'B', 'opt_nth_occurrence_3', 1, @() regexprep('a1 b2 c3 d4', '\w\d', 'X', 3));
nk_probe('regexprep', 'B', 'opt_nth_exceeds_count', 1, @() regexprep('a1 b2', '\w\d', 'X', 5));
nk_probe('regexprep', 'B', 'opt_ignorecase', 1, @() regexprep('Foo foo FOO', 'foo', 'bar', 'ignorecase'));
nk_probe('regexprep', 'B', 'opt_matchcase', 1, @() regexprep('Foo foo FOO', 'foo', 'bar', 'matchcase'));
nk_probe('regexprep', 'B', 'opt_preservecase', 1, @() regexprep({'apple', 'Apple', 'APPLE'}, 'apple', 'orange', 'preservecase'));
nk_probe('regexprep', 'B', 'opt_emptymatch', 1, @() regexprep('ab', '^', '>', 'emptymatch'));
nk_probe('regexprep', 'B', 'opt_dotexceptnewline', 1, @() regexprep(rx_lines, 'alpha.*', 'HEAD', 'dotexceptnewline'));
nk_probe('regexprep', 'B', 'opt_lineanchors', 1, @() regexprep(rx_lines, '^\w+', 'KEY', 'lineanchors'));
nk_probe('regexprep', 'B', 'opt_freespacing', 1, @() regexprep('2025-03', '(\d{4}) - (\d{2})', '$2/$1', 'freespacing'));
nk_probe('regexprep', 'B', 'opt_string_flags', 1, @() regexprep("Abc abc ABC", "abc", "X", "ignorecase", "once"));
nk_probe('regexprep', 'B', 'opt_nowarnings', 1, @() regexprep('x=10', '\d+', '20', 'nowarnings'));

%% regexprep — Axis D: string scalar/array, missing, cellstr, empty polymorphism
nk_probe('regexprep', 'D', 'string_scalar', 1, @() regexprep("item_01 item_02", "\d+", "N"));
nk_probe('regexprep', 'D', 'string_2d_arr', 1, @() regexprep(F.str_arr, '[aeiouAEIOU]', '*'));
nk_probe('regexprep', 'D', 'string_missing_arr', 1, @() regexprep(F.str_miss, '[a-z]+', 'W'));
nk_probe('regexprep', 'D', 'cellstr_input', 1, @() regexprep(F.cstr, '^a', 'A'));
nk_probe('regexprep', 'D', 'cellstr_text_and_cell_pats', 1, @() regexprep({'a1_b2', 'c3_d4'}, {'\d', '_'}, {'#', '-'}));
nk_probe('regexprep', 'D', 'empty_text_inputs', 1, @() {regexprep('', 'a', 'b'), regexprep("", "a", "b")});

%% regexprep — Axis E: negative contract / runtime errors
nk_probe_err('regexprep', 'E', 'two_args', 1, @() regexprep('abc', 'a'));
nk_probe_err('regexprep', 'E', 'unknown_option', 1, @() regexprep('abc', 'a', 'b', 'bad_flag_xyz'));
nk_probe_err('regexprep', 'E', 'numeric_text_err', 1, @() regexprep(123, 'a', 'b'));
nk_probe_err('regexprep', 'E', 'numeric_pat_err', 1, @() regexprep('abc', 123, 'b'));
nk_probe_err('regexprep', 'E', 'numeric_rep_err', 1, @() regexprep('abc', 'a', 123));
nk_probe_err('regexprep', 'E', 'mismatched_pat_rep_cells', 1, @() regexprep('abc', {'a', 'b', 'c'}, {'x', 'y'}));
nk_probe_err('regexprep', 'E', 'too_many_outs', 2, @() regexprep('abc', 'a', 'b'));

%% regexptranslate — Axis A & B: 'escape' and 'wildcard' translations & roundtrips
nk_probe('regexptranslate', 'A', 'escape_metachars', 1, @() regexptranslate('escape', 'a.b*c+d?e^f$g|h'));
nk_probe('regexptranslate', 'A', 'escape_brackets_parens_backslash', 1, @() regexptranslate('escape', '[1](2){3}\end'));
nk_probe('regexptranslate', 'A', 'escape_plain_alphanum', 1, @() regexptranslate('escape', 'NumKit_R2025b'));
nk_probe('regexptranslate', 'B', 'escape_mixed_case_and_str_flag', 1, @() {regexptranslate('Escape', 'a.b'), regexptranslate("escape", "a+b")});
nk_probe('regexptranslate', 'A', 'wildcard_star_and_qmark', 1, @() regexptranslate('wildcard', 'data_*.mat'));
nk_probe('regexptranslate', 'A', 'wildcard_qmark_and_meta', 1, @() regexptranslate('wildcard', 'file_??_(v1).m'));
nk_probe('regexptranslate', 'A', 'wildcard_plain_text', 1, @() regexptranslate('wildcard', 'exact_name'));
nk_probe('regexptranslate', 'B', 'wildcard_mixed_case_and_str_flag', 1, @() {regexptranslate('Wildcard', '*.m'), regexptranslate("wildcard", "test_?.m")});
nk_probe('regexptranslate', 'A', 'roundtrip_escape_in_regexp', 1, @() regexp('cost is $5.00 (USD)', regexptranslate('escape', '$5.00 (USD)'), 'match'));
nk_probe('regexptranslate', 'A', 'roundtrip_wildcard_in_regexp', 1, @() regexp({'a1.m', 'ab1.m', 'a2.mat'}, ['^', regexptranslate('wildcard', 'a?.m'), '$'], 'match'));

%% regexptranslate — Axis D: string scalar/array, cellstr, empty polymorphism
nk_probe('regexptranslate', 'D', 'escape_string_scalar', 1, @() regexptranslate('escape', "x(1) + y(2)"));
nk_probe('regexptranslate', 'D', 'escape_string_2d_arr', 1, @() regexptranslate('escape', ["a.b", "c*d"; "e+f", "g?h"]));
nk_probe('regexptranslate', 'D', 'escape_cellstr', 1, @() regexptranslate('escape', {'a.1', 'b*2'}));
nk_probe('regexptranslate', 'D', 'wildcard_string_arr', 1, @() regexptranslate('wildcard', ["*.m", "test_?.txt"]));
nk_probe('regexptranslate', 'D', 'wildcard_cellstr', 1, @() regexptranslate('wildcard', {'*.csv', 'log_??.json'}));
nk_probe('regexptranslate', 'D', 'empty_char_and_str', 1, @() {regexptranslate('escape', ''), regexptranslate('wildcard', "")});

%% regexptranslate — Axis E: negative contract / runtime errors
nk_probe_err('regexptranslate', 'E', 'one_arg', 1, @() regexptranslate('escape'));
nk_probe_err('regexptranslate', 'E', 'unknown_op', 1, @() regexptranslate('not_an_op', 'abc'));
nk_probe_err('regexptranslate', 'E', 'numeric_input_err', 1, @() regexptranslate('escape', 123));
nk_probe_err('regexptranslate', 'E', 'too_many_outs', 2, @() regexptranslate('escape', 'a.b'));
