% SPDX-License-Identifier: 0BSD
% 13_strfun_manip_convert.m — 5-Axis MATLAB R2025b API conformance probes:
% string/char manipulation, inspection, padding, formatting, and text-number conversions.

F = nk_api_fixtures();

%% string
nk_probe('string', 'A', 'from_char_row', 1, @() string('NumKit_2025b'));
nk_probe('string', 'D', 'from_chr2d_rows', 1, @() string(['ab '; 'cde']));
nk_probe('string', 'D', 'from_cellstr_2d', 1, @() string({'a', 'bc'; 'def', ''}));
nk_probe('string', 'D', 'from_num_nan_miss', 1, @() string([10, -2.5, NaN]));
nk_probe('string', 'D', 'from_logical_vec', 1, @() string(F.log_row));
nk_probe_err('string', 'E', 'from_struct_err', 1, @() string(struct('a', 1)));

%% char
nk_probe('char', 'A', 'from_string_scalar', 1, @() char("hello"));
nk_probe('char', 'A', 'multi_arg_padding', 1, @() char('a', 'abc', 'xy'));
nk_probe('char', 'D', 'multi_arg_with_empty', 1, @() char('a', '', 'abcd'));
nk_probe('char', 'D', 'from_string_vec_pad', 1, @() char(["ab", "cdef", "x"]));
nk_probe('char', 'D', 'from_cellstr_pad', 1, @() char({'hi', 'world'}));
nk_probe('char', 'D', 'from_ascii_codes', 1, @() char([78, 117, 109, 75, 105, 116]));
nk_probe('char', 'A', 'no_args_empty', 1, @() char());

%% cellstr
nk_probe('cellstr', 'A', 'from_chr2d_trims_trail', 1, @() cellstr(['a  '; 'abc'; 'xy ']));
nk_probe('cellstr', 'D', 'from_str_arr', 1, @() cellstr(F.str_arr));
nk_probe('cellstr', 'D', 'passthrough_cellstr', 1, @() cellstr(F.cstr));
nk_probe_err('cellstr', 'E', 'numeric_err', 1, @() cellstr([1, 2, 3]));
nk_probe('cellstr', 'D', 'missing_str_conv', 1, @() cellstr(F.str_miss));

%% convertStringsToChars
nk_probe('convertStringsToChars', 'A', 'scalar_str', 1, @() convertStringsToChars("hello"));
nk_probe('convertStringsToChars', 'D', 'str_arr_to_cellstr', 1, @() convertStringsToChars(F.str_arr));
nk_probe('convertStringsToChars', 'D', 'numeric_passthrough', 1, @() convertStringsToChars(F.i32));
nk_probe('convertStringsToChars', 'C', 'nout2_mixed', 2, @() convertStringsToChars("alpha", [1, 2, 3]));
nk_probe('convertStringsToChars', 'C', 'nout3_mixed', 3, @() convertStringsToChars("x", ["y", "z"], 'raw'));
nk_probe_err('convertStringsToChars', 'E', 'nout_exceeds_nin', 2, @() convertStringsToChars("only_one"));

%% convertCharsToStrings
nk_probe('convertCharsToStrings', 'A', 'char_vec', 1, @() convertCharsToStrings('hello'));
nk_probe('convertCharsToStrings', 'D', 'cellstr_to_str_arr', 1, @() convertCharsToStrings({'a', 'b'; 'c', 'd'}));
nk_probe('convertCharsToStrings', 'D', 'numeric_passthrough', 1, @() convertCharsToStrings(42.5));
nk_probe('convertCharsToStrings', 'C', 'nout2_mixed', 2, @() convertCharsToStrings('alpha', {'u'; 'v'}));
nk_probe('convertCharsToStrings', 'C', 'nout3_mixed', 3, @() convertCharsToStrings('x', [10, 20], "already"));
nk_probe_err('convertCharsToStrings', 'E', 'nout_exceeds_nin', 2, @() convertCharsToStrings('only_one'));

%% strlength
nk_probe('strlength', 'A', 'char_with_trailing_sp', 1, @() strlength('hello  '));
nk_probe('strlength', 'D', 'str_arr_2d', 1, @() strlength(F.str_arr));
nk_probe('strlength', 'D', 'cellstr_row', 1, @() strlength(F.cstr));
nk_probe('strlength', 'D', 'missing_and_empty', 1, @() strlength(F.str_miss));
nk_probe_err('strlength', 'E', 'numeric_err', 1, @() strlength(123));

%% strcat
nk_probe('strcat', 'A', 'char_strips_trailing_sp', 1, @() strcat('hello   ', 'world  '));
nk_probe('strcat', 'D', 'cellstr_preserves_sp', 1, @() strcat({'hello  ', 'a '}, {'world ', 'b  '}));
nk_probe('strcat', 'D', 'string_preserves_sp', 1, @() strcat("hello  ", "world "));
nk_probe('strcat', 'D', 'mixed_str_char_preserves_sp', 1, @() strcat("hello  ", 'world  '));
nk_probe('strcat', 'A', 'broadcast_prefix_str_arr', 1, @() strcat("pre_", F.str_arr));
nk_probe('strcat', 'D', 'missing_propagation', 1, @() strcat(F.str_miss, "_s"));
nk_probe_err('strcat', 'E', 'too_many_outs', 2, @() strcat('a', 'b'));

%% append
nk_probe('append', 'A', 'char_preserves_trailing_sp', 1, @() append('hello  ', 'world '));
nk_probe('append', 'D', 'mixed_str_char_cell', 1, @() append("a ", 'b ', {'c ', 'd '}));
nk_probe('append', 'D', 'char_and_cellstr', 1, @() append('item_', {'1 ', '2 '}));
nk_probe('append', 'D', 'missing_propagation', 1, @() append(F.str_miss, "!"));
nk_probe_err('append', 'E', 'no_args', 1, @() append());

%% strjoin
nk_probe('strjoin', 'A', 'default_space_cell', 1, @() strjoin({'one', 'two', 'three'}));
nk_probe('strjoin', 'A', 'custom_delim_str', 1, @() strjoin(["2025", "12", "09"], "-"));
nk_probe('strjoin', 'B', 'per_gap_delim_cell', 1, @() strjoin({'x', 'y', 'z'}, {' + ', ' = '}));
nk_probe_err('strjoin', 'E', 'wrong_delim_count', 1, @() strjoin({'a', 'b', 'c', 'd'}, {'+', '-'}));

%% join
nk_probe('join', 'A', 'str2d_default_lastdim', 1, @() join(["a", "b"; "c", "d"]));
nk_probe('join', 'A', 'str2d_custom_delim', 1, @() join(["a", "b"; "c", "d"], "-"));
nk_probe('join', 'A', 'str2d_dim1_only', 1, @() join(["a", "b"; "c", "d"], 1));
nk_probe('join', 'A', 'str2d_delim_and_dim1', 1, @() join(["a", "b"; "c", "d"], ":", 1));
nk_probe_err('join', 'E', 'bad_dim_zero', 1, @() join(["a", "b"], "-", 0));

%% strsplit
nk_probe('strsplit', 'A', 'default_ws_collapse', 1, @() strsplit(sprintf('one   two\tthree\nfour')));
nk_probe('strsplit', 'C', 'cell_delims_nout2', 2, @() strsplit('a,b;c,,d', {',', ';'}));
nk_probe('strsplit', 'B', 'collapse_false_nv', 1, @() strsplit('a,,b,c,', ',', 'CollapseDelimiters', false));
nk_probe('strsplit', 'B', 'collapse_false_eq', 1, @() strsplit("a--b-c", "-", CollapseDelimiters=false));
nk_probe('strsplit', 'B', 'regex_delim_nout2', 2, @() strsplit('v1_22__3', '_+', 'DelimiterType', 'RegularExpression'));
nk_probe_err('strsplit', 'E', 'unknown_nv', 1, @() strsplit('a,b', ',', 'UnknownOption', true));

%% split
nk_probe('split', 'A', 'scalar_ws_to_col', 1, @() split("alpha beta gamma"));
nk_probe('split', 'A', 'scalar_delim', 1, @() split("a::b::c", "::"));
nk_probe('split', 'A', 'str2d_uniform_delim', 1, @() split(["a-b"; "c-d"; "e-f"], "-"));
nk_probe('split', 'A', 'row_split_along_dim1', 1, @() split(["a-b", "c-d"], "-", 1));
nk_probe_err('split', 'E', 'unequal_piece_counts', 1, @() split(["a-b", "c-d-e"], "-"));

%% strcmp
nk_probe('strcmp', 'A', 'char_equal_and_diff', 1, @() [strcmp('abc', 'abc'), strcmp('abc', 'ABC')]);
nk_probe('strcmp', 'D', 'str_arr_vs_scalar', 1, @() strcmp(F.str_arr, "alpha"));
nk_probe('strcmp', 'D', 'cellstr_vs_char', 1, @() strcmp(F.cstr, 'apple'));
nk_probe('strcmp', 'D', 'non_text_returns_false', 1, @() strcmp('abc', 123));
nk_probe_err('strcmp', 'E', 'one_arg', 1, @() strcmp('abc'));

%% strncmp
nk_probe('strncmp', 'A', 'prefix_len3', 1, @() [strncmp('Matlab', 'MatKit', 3), strncmp('Matlab', 'matKit', 3)]);
nk_probe('strncmp', 'D', 'cellstr_prefix', 1, @() strncmp(F.cstr, 'app', 3));
nk_probe('strncmp', 'D', 'n_gt_len', 1, @() [strncmp('hi', 'hi', 10), strncmp('hi', 'hit', 10)]);
nk_probe_err('strncmp', 'E', 'two_args_missing_n', 1, @() strncmp('abc', 'abd'));

%% strcmpi
nk_probe('strcmpi', 'A', 'char_case_fold', 1, @() strcmpi('NumKit_R2025b', 'numkit_r2025b'));
nk_probe('strcmpi', 'D', 'str_arr_icase', 1, @() strcmpi(F.str_arr, "ALPHA"));
nk_probe('strcmpi', 'D', 'cellstr_icase', 1, @() strcmpi({'AbC', 'def'}, {'abc', 'DEF'}));
nk_probe_err('strcmpi', 'E', 'one_arg', 1, @() strcmpi('abc'));

%% strncmpi
nk_probe('strncmpi', 'A', 'char_prefix_icase', 1, @() strncmpi('NumKit', 'NUMPY', 3));
nk_probe('strncmpi', 'D', 'str_arr_prefix_icase', 1, @() strncmpi(F.str_arr, "ga", 2));
nk_probe_err('strncmpi', 'E', 'two_args_missing_n', 1, @() strncmpi('abc', 'ABC'));

%% contains
nk_probe('contains', 'A', 'str_arr_sub', 1, @() contains(F.str_arr, "ph"));
nk_probe('contains', 'A', 'multi_pattern_or', 1, @() contains(F.cstr, {'pe', 'or'}));
nk_probe('contains', 'B', 'ignore_case_nv', 1, @() contains(F.str_arr, "gamma", 'IgnoreCase', true));
nk_probe('contains', 'B', 'ignore_case_eq', 1, @() contains('NumKit_API', 'api', IgnoreCase=true));
nk_probe('contains', 'D', 'empty_pat_and_missing', 1, @() [contains("abc", ""), contains(F.str_miss, "o")]);
nk_probe_err('contains', 'E', 'unknown_nv', 1, @() contains("abc", "a", 'BadFlag', true));

%% startsWith
nk_probe('startsWith', 'A', 'basic_str_arr', 1, @() startsWith(F.str_arr, "al"));
nk_probe('startsWith', 'A', 'multi_pattern_cell', 1, @() startsWith(F.cstr, {'pe', 'or'}));
nk_probe('startsWith', 'B', 'ignore_case_nv', 1, @() startsWith(F.str_arr, "ga", 'IgnoreCase', true));
nk_probe('startsWith', 'B', 'ignore_case_eq', 1, @() startsWith("NumKit", "num", IgnoreCase=true));
nk_probe_err('startsWith', 'E', 'one_arg', 1, @() startsWith("abc"));

%% endsWith
nk_probe('endsWith', 'A', 'basic_cellstr', 1, @() endsWith(F.cstr, 'le'));
nk_probe('endsWith', 'A', 'multi_pattern_str', 1, @() endsWith(["a.m", "b.mat", "c.txt"], [".m", ".mat"]));
nk_probe('endsWith', 'B', 'ignore_case_nv', 1, @() endsWith(F.str_arr, "MA", 'IgnoreCase', false));
nk_probe('endsWith', 'B', 'ignore_case_eq', 1, @() endsWith(F.str_arr, "ta", IgnoreCase=true));
nk_probe_err('endsWith', 'E', 'one_arg', 1, @() endsWith("abc"));

%% count
nk_probe('count', 'A', 'non_overlapping_aaaa', 1, @() [count("aaaa", "aa"), count("ababa", "aba")]);
nk_probe('count', 'A', 'multi_pattern_sum', 1, @() count("a1-b2-c3", ["-", "2"]));
nk_probe('count', 'B', 'ignore_case_nv', 1, @() count("Abc_ABC_abc", "abc", 'IgnoreCase', true));
nk_probe('count', 'B', 'ignore_case_eq', 1, @() count(F.str_arr, "A", IgnoreCase=true));
nk_probe('count', 'D', 'empty_pattern', 1, @() count("abc", ""));
nk_probe_err('count', 'E', 'one_arg', 1, @() count("abc"));

%% strfind
nk_probe('strfind', 'A', 'char_multiple_hits', 1, @() strfind('abracadabra', 'abra'));
nk_probe('strfind', 'A', 'overlapping_hits', 1, @() strfind('aaaa', 'aa'));
nk_probe('strfind', 'D', 'cellstr_returns_cell', 1, @() strfind(F.cstr, 'a'));
nk_probe('strfind', 'B', 'force_cell_nv', 1, @() strfind('abracadabra', 'abra', 'ForceCellOutput', true));
nk_probe('strfind', 'B', 'force_cell_eq', 1, @() strfind('xyz', 'q', ForceCellOutput=true));
nk_probe_err('strfind', 'E', 'one_arg', 1, @() strfind('abc'));

%% extractBetween
nk_probe('extractBetween', 'A', 'numeric_bounds', 1, @() extractBetween("NumKit_R2025b", 4, 6));
nk_probe('extractBetween', 'A', 'text_bounds_multi', 1, @() extractBetween("<x>one</x><x>two</x>", "<x>", "</x>"));
nk_probe('extractBetween', 'B', 'bounds_inclusive_nv', 1, @() extractBetween('pre[mid]post', '[', ']', 'Boundaries', 'inclusive'));
nk_probe('extractBetween', 'B', 'bounds_exclusive_num_eq', 1, @() extractBetween("abcdef", 1, 6, Boundaries="exclusive"));
nk_probe_err('extractBetween', 'E', 'start_gt_end', 1, @() extractBetween("abcdef", 5, 2));

%% extractBefore
nk_probe('extractBefore', 'A', 'numeric_pos', 1, @() extractBefore("abcdef", 4));
nk_probe('extractBefore', 'A', 'substr_first_hit', 1, @() extractBefore("key=val=extra", "="));
nk_probe('extractBefore', 'D', 'char_and_cellstr', 1, @() {extractBefore('hello_world', '_'), extractBefore({'a:1', 'b:2'}, ':')});
nk_probe_err('extractBefore', 'E', 'pos_zero_err', 1, @() extractBefore("abc", 0));

%% extractAfter
nk_probe('extractAfter', 'A', 'numeric_pos', 1, @() extractAfter("abcdef", 4));
nk_probe('extractAfter', 'A', 'substr_first_hit', 1, @() extractAfter("key=val=extra", "="));
nk_probe('extractAfter', 'D', 'char_and_str_arr', 1, @() {extractAfter('hello_world', '_'), extractAfter(["x/1", "y/2"], "/")});
nk_probe_err('extractAfter', 'E', 'neg_pos_err', 1, @() extractAfter("abc", -1));

%% insertBefore
nk_probe('insertBefore', 'A', 'numeric_pos', 1, @() insertBefore("ac", 2, "b"));
nk_probe('insertBefore', 'A', 'substr_all_hits', 1, @() insertBefore('a-b-c', '-', '+'));
nk_probe('insertBefore', 'D', 'str_arr_broadcast', 1, @() insertBefore(["x1", "x2"], "1", "0"));
nk_probe_err('insertBefore', 'E', 'pos_oob_err', 1, @() insertBefore("abc", 10, "x"));

%% insertAfter
nk_probe('insertAfter', 'A', 'numeric_pos', 1, @() insertAfter("ab", 2, "c"));
nk_probe('insertAfter', 'A', 'substr_all_hits', 1, @() insertAfter("x1_x2", "x", "0"));
nk_probe('insertAfter', 'D', 'cellstr_input', 1, @() insertAfter({'a1', 'b1'}, 1, '_'));
nk_probe_err('insertAfter', 'E', 'pos_oob_err', 1, @() insertAfter("abc", 10, "x"));

%% replace
nk_probe('replace', 'A', 'scalar_old_new', 1, @() replace("abracadabra", "abra", "X"));
nk_probe('replace', 'A', 'multi_old_single_new', 1, @() replace("a-b_c.d", ["-", "_", "."], ":"));
nk_probe('replace', 'A', 'multi_old_multi_new', 1, @() replace("a-b_c", ["-", "_"], ["+", "/"]));
nk_probe('replace', 'D', 'overlap_left_to_right', 1, @() replace('aaaa', 'aa', 'b'));
nk_probe_err('replace', 'E', 'mismatched_old_new_len', 1, @() replace("abc", ["a", "b"], ["x", "y", "z"]));

%% strrep
nk_probe('strrep', 'A', 'char_replace', 1, @() strrep('abracadabra', 'abra', 'X'));
nk_probe('strrep', 'D', 'cellstr_broadcast', 1, @() strrep(F.cstr, 'a', '@'));
nk_probe('strrep', 'D', 'str_arr_replace', 1, @() strrep(F.str_arr, "a", "A"));
nk_probe_err('strrep', 'E', 'two_args', 1, @() strrep('abc', 'a'));

%% replaceBetween
nk_probe('replaceBetween', 'A', 'numeric_bounds', 1, @() replaceBetween("abcdef", 2, 5, "XY"));
nk_probe('replaceBetween', 'B', 'bounds_inclusive_nv', 1, @() replaceBetween("a[1]b[2]c", "[", "]", "X", 'Boundaries', 'inclusive'));
nk_probe('replaceBetween', 'B', 'bounds_exclusive_eq', 1, @() replaceBetween("a[1]b[2]c", "[", "]", "X", Boundaries="exclusive"));
nk_probe_err('replaceBetween', 'E', 'start_gt_end', 1, @() replaceBetween("abcdef", 5, 2, "X"));

%% erase
nk_probe('erase', 'A', 'single_substr', 1, @() erase("NumKit_R2025b_API", "_"));
nk_probe('erase', 'A', 'multi_substr_list', 1, @() erase("a-b_c.d", ["-", "_", "."]));
nk_probe('erase', 'D', 'char_and_cellstr', 1, @() {erase('hello', 'l'), erase({'a1', 'b1'}, '1')});
nk_probe_err('erase', 'E', 'one_arg', 1, @() erase("abc"));

%% eraseBetween
nk_probe('eraseBetween', 'A', 'numeric_bounds', 1, @() eraseBetween("abcdef", 2, 4));
nk_probe('eraseBetween', 'B', 'bounds_inclusive_nv', 1, @() eraseBetween("a(1)b(2)c", "(", ")", 'Boundaries', 'inclusive'));
nk_probe('eraseBetween', 'B', 'bounds_exclusive_eq', 1, @() eraseBetween("a(1)b(2)c", "(", ")", Boundaries="exclusive"));
nk_probe_err('eraseBetween', 'E', 'start_gt_end', 1, @() eraseBetween("abcdef", 5, 2));

%% strip
nk_probe('strip', 'A', 'default_both', 1, @() strip("   hello world  "));
nk_probe('strip', 'B', 'left_only', 1, @() strip('  hello  ', 'left'));
nk_probe('strip', 'B', 'right_only', 1, @() strip('  hello  ', 'right'));
nk_probe('strip', 'B', 'custom_char_both', 1, @() strip("xxhelloxxx", 'both', 'x'));
nk_probe('strip', 'D', 'str_arr_and_cellstr', 1, @() {strip([" a ", "b  "]), strip({' x ', ' y'})});
nk_probe_err('strip', 'E', 'invalid_side_flag', 1, @() strip(" abc ", 'center'));

%% strtrim
nk_probe('strtrim', 'A', 'char_lead_and_trail', 1, @() strtrim(sprintf(' \t hello \n ')));
nk_probe('strtrim', 'D', 'str_arr_and_cellstr', 1, @() {strtrim(["  a ", " b  "]), strtrim({' x ', 'y  '})});
nk_probe_err('strtrim', 'E', 'numeric_err', 1, @() strtrim(123));

%% deblank
nk_probe('deblank', 'A', 'keeps_leading_sp', 1, @() deblank('   hello   '));
nk_probe('deblank', 'D', 'chr2d_strips_trail_cols', 1, @() deblank(['a   '; 'ab  ']));
nk_probe('deblank', 'D', 'str_arr_and_cellstr', 1, @() {deblank([" a  ", "b "]), deblank({' x  ', 'y'})});
nk_probe('deblank', 'D', 'numeric_codes', 1, @() deblank([65, 32]));

%% pad
nk_probe('pad', 'A', 'auto_longest_arr', 1, @() pad(["a", "abcd", "bc"]));
nk_probe('pad', 'A', 'width_default_right', 1, @() [pad("hi", 5), pad("abcdef", 3)]);
nk_probe('pad', 'B', 'width_left', 1, @() pad('hi', 6, 'left'));
nk_probe('pad', 'B', 'width_both_even_odd', 1, @() [pad("hi", 6, 'both'), pad("hi", 5, 'both')]);
nk_probe('pad', 'B', 'custom_pad_char', 1, @() pad("42", 5, 'left', '0'));
nk_probe_err('pad', 'E', 'multi_char_pad_err', 1, @() pad("hi", 5, 'left', '00'));

%% upper
nk_probe('upper', 'A', 'char_and_chr2d', 1, @() {upper('NumKit_25b'), upper(F.chr2d)});
nk_probe('upper', 'D', 'str_arr_and_missing', 1, @() {upper(F.str_arr), upper(F.str_miss)});
nk_probe('upper', 'D', 'cellstr', 1, @() upper(F.cstr));
nk_probe('upper', 'D', 'numeric_code_to_char', 1, @() upper(97));

%% lower
nk_probe('lower', 'A', 'char_and_chr2d', 1, @() {lower('NumKit_25B'), lower(['AB'; 'CD'])});
nk_probe('lower', 'D', 'str_arr_and_missing', 1, @() {lower(F.str_arr), lower(F.str_miss)});
nk_probe('lower', 'D', 'cellstr', 1, @() lower({'ABC', 'DeF'}));
nk_probe('lower', 'D', 'numeric_code_to_char', 1, @() lower(65));

%% reverse
nk_probe('reverse', 'A', 'char_vec', 1, @() reverse('abcdef'));
nk_probe('reverse', 'D', 'str_arr_and_missing', 1, @() {reverse(F.str_arr), reverse(F.str_miss)});
nk_probe('reverse', 'D', 'cellstr', 1, @() reverse(F.cstr));
nk_probe_err('reverse', 'E', 'numeric_err', 1, @() reverse(123));

%% splitlines
nk_probe('splitlines', 'A', 'char_lf_and_crlf', 1, @() splitlines(sprintf('first\nsecond\r\nthird')));
nk_probe('splitlines', 'D', 'string_with_trailing_nl', 1, @() splitlines("line1" + newline + "line2" + newline));
nk_probe_err('splitlines', 'E', 'numeric_err', 1, @() splitlines(123));

%% compose
nk_probe('compose', 'A', 'escape_translate_1arg', 1, @() compose('a\nb\tc'));
nk_probe('compose', 'A', 'fmt_numeric_matrix_str', 1, @() compose("%.2f", [1.5, -2.75; 0.0, 4.125]));
nk_probe('compose', 'A', 'fmt_multi_arg_cols', 1, @() compose("%s=%d", ["x"; "y"], [10; 20]));
nk_probe('compose', 'D', 'char_fmt_returns_cellstr', 1, @() compose('%04d', [7, 42]));
nk_probe_err('compose', 'E', 'no_args', 1, @() compose());

%% isletter
nk_probe('isletter', 'A', 'char_mixed', 1, @() isletter('Ab3_ z!'));
nk_probe('isletter', 'D', 'string_scalar_and_empty', 1, @() {isletter("A1b2"), isletter('')});
nk_probe('isletter', 'D', 'numeric_false', 1, @() isletter(65));

%% isspace
nk_probe('isspace', 'A', 'ws_tab_nl_cr', 1, @() isspace(sprintf('a b\tc\nd\re')));
nk_probe('isspace', 'D', 'string_scalar', 1, @() isspace("x y"));
nk_probe('isspace', 'D', 'numeric_false', 1, @() isspace(32));

%% isstrprop
nk_probe('isstrprop', 'B', 'digit_and_xdigit', 1, @() {isstrprop('09aF_g', 'digit'), isstrprop('09aF_g', 'xdigit')});
nk_probe('isstrprop', 'B', 'alpha_and_alphanum', 1, @() {isstrprop('A1_b', 'alpha'), isstrprop('A1_b', 'alphanum')});
nk_probe('isstrprop', 'B', 'upper_lower_wspace', 1, @() {isstrprop('Ab C', 'upper'), isstrprop('Ab C', 'lower'), isstrprop(sprintf('a\tb '), 'wspace')});
nk_probe('isstrprop', 'D', 'cellstr_and_force_cell', 1, @() {isstrprop({'a1', '2b'}, 'digit'), isstrprop('a1', 'digit', 'ForceCellOutput', true)});
nk_probe_err('isstrprop', 'E', 'unknown_category', 1, @() isstrprop('abc', 'not_a_prop'));

%% blanks
nk_probe('blanks', 'A', 'len4', 1, @() blanks(4));
nk_probe('blanks', 'D', 'zero_and_negative', 1, @() {blanks(0), blanks(-3)});
nk_probe_err('blanks', 'E', 'non_scalar_err', 1, @() blanks([2, 3]));

%% newline
nk_probe('newline', 'A', 'zero_arg_lf', 1, @() newline());
nk_probe_err('newline', 'E', 'too_many_inputs', 1, @() newline(1));

%% num2str
nk_probe('num2str', 'A', 'scalar_and_precision', 1, @() {num2str(3.14159265), num2str(3.14159265, 4)});
nk_probe('num2str', 'B', 'formatspec_matrix', 1, @() num2str([1.5, -2.25; 10.0, 0.5], '%6.2f'));
nk_probe('num2str', 'D', 'complex_and_logical', 1, @() {num2str(2 - 3.5i), num2str([true, false])});
nk_probe_err('num2str', 'E', 'no_args', 1, @() num2str());

%% int2str
nk_probe('int2str', 'A', 'int_row', 1, @() int2str([10, -5, 200]));
nk_probe('int2str', 'D', 'float_round_and_2d', 1, @() {int2str([1.6, -2.4]), int2str([1, 12; 123, -4])});
nk_probe_err('int2str', 'E', 'no_args', 1, @() int2str());

%% mat2str
nk_probe('mat2str', 'A', 'matrix_2d', 1, @() mat2str([1, 2.5; -3, 4]));
nk_probe('mat2str', 'B', 'class_flag_int16', 1, @() mat2str(int16([1, -2; 3, 4]), 'class'));
nk_probe('mat2str', 'B', 'precision_and_class', 1, @() mat2str(single([1.23456, -2.5]), 3, 'class'));
nk_probe('mat2str', 'D', 'logical_and_complex', 1, @() {mat2str([true, false]), mat2str([1 + 2i, 3 - 4i])});
nk_probe_err('mat2str', 'E', 'invalid_flag', 1, @() mat2str([1, 2], 'bad_flag'));

%% str2double
nk_probe('str2double', 'A', 'scalar_sci', 1, @() [str2double('3.14'), str2double('-2.5e3')]);
nk_probe('str2double', 'D', 'cellstr_with_invalid', 1, @() str2double({'1.5', 'bad'; 'NaN', '-Inf'}));
nk_probe('str2double', 'D', 'str_arr_complex', 1, @() str2double(["2+3i", "-4i", "Inf"]));
nk_probe_err('str2double', 'E', 'no_args', 1, @() str2double());

%% str2num
nk_probe('str2num', 'A', 'matrix_literal', 1, @() str2num('1 2 3; 4 5 6'));
nk_probe('str2num', 'C', 'nout2_ok_true', 2, @() str2num('[10, 20; 30, 40]'));
nk_probe('str2num', 'C', 'nout2_ok_false', 2, @() str2num('not_a_valid_number_xyz'));
nk_probe('str2num', 'B', 'evaluation_restricted_nv', 1, @() str2num('1 + 2i', 'Evaluation', 'restricted'));
nk_probe_err('str2num', 'E', 'numeric_input_err', 1, @() str2num(123));

%% dec2hex
nk_probe('dec2hex', 'A', 'scalar_and_mindigits', 1, @() {dec2hex(255), dec2hex([10, 255], 4)});
nk_probe('dec2hex', 'D', 'signed_neg_twos_comp', 1, @() dec2hex(int8([-1, -5, 15])));
nk_probe_err('dec2hex', 'E', 'non_integer_float', 1, @() dec2hex(1.5));

%% hex2dec
nk_probe('hex2dec', 'A', 'upper_and_lower', 1, @() [hex2dec('FF'), hex2dec('1a')]);
nk_probe('hex2dec', 'D', 'cellstr_and_str_arr', 1, @() {hex2dec({'0A', '100'}), hex2dec(["1F", "2B"])});
nk_probe_err('hex2dec', 'E', 'invalid_hex_char', 1, @() hex2dec('1G'));

%% dec2bin
nk_probe('dec2bin', 'A', 'scalar_and_mindigits', 1, @() {dec2bin(13), dec2bin([2, 5], 6)});
nk_probe('dec2bin', 'D', 'signed_neg_twos_comp', 1, @() dec2bin(int8(-3)));
nk_probe_err('dec2bin', 'E', 'nan_err', 1, @() dec2bin(NaN));

%% bin2dec
nk_probe('bin2dec', 'A', 'char_row', 1, @() bin2dec('1101'));
nk_probe('bin2dec', 'D', 'cellstr_and_str_arr', 1, @() {bin2dec({'101', '1111'}), bin2dec(["10", "1000"])});
nk_probe_err('bin2dec', 'E', 'invalid_bin_digit', 1, @() bin2dec('102'));

%% dec2base
nk_probe('dec2base', 'A', 'base16_and_base36', 1, @() {dec2base(255, 16), dec2base(35, 36)});
nk_probe('dec2base', 'A', 'base8_mindigits', 1, @() dec2base([7, 15], 8, 4));
nk_probe_err('dec2base', 'E', 'base_out_of_range', 1, @() dec2base(10, 37));

%% base2dec
nk_probe('base2dec', 'A', 'base16_and_base36', 1, @() [base2dec('FF', 16), base2dec('Z', 36)]);
nk_probe('base2dec', 'D', 'base8_cell_and_str', 1, @() {base2dec({'10', '77'}, 8), base2dec(["11", "20"], 3)});
nk_probe_err('base2dec', 'E', 'digit_exceeds_base', 1, @() base2dec('89', 8));

%% num2hex
nk_probe('num2hex', 'A', 'double_vec_specials', 1, @() num2hex([1.0; -1.5; 0.0; Inf]));
nk_probe('num2hex', 'D', 'single_32bit_hex', 1, @() num2hex(single([1.0; -2.0])));
nk_probe_err('num2hex', 'E', 'char_input_err', 1, @() num2hex('abc'));

%% hex2num
nk_probe('hex2num', 'A', 'double_cell_and_mat', 1, @() hex2num({'3ff0000000000000'; 'bff8000000000000'}));
nk_probe('hex2num', 'D', 'short_hex_zero_padded', 1, @() [hex2num('400'), hex2num("3ff8")]);
nk_probe_err('hex2num', 'E', 'invalid_hex_char', 1, @() hex2num('ZZZZ'));
