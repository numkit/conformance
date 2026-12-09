% @tags: concatenation, horzcat, vertcat, cat, type-precedence, promotion
% Type precedence and promotion rules in horzcat / vertcat / cat(3, ...):
% cell, string, char, integer (with rounding & saturation), single, double,
% logical, empty [] double interaction, and mixed-integer error cases.

% 1) double + logical -> double:
out_dbl_log = [1.5, true, false];

% 2) char + numeric -> char (codepoints), while char + logical errors in MATLAB:
out_char_mix = ['A', 66, 67];
try
    bad_char_bool = ['A', true]; %#ok<NASGU>
    out_err_char_logical = false;
catch
    out_err_char_logical = true;
end

% 3) integer + double + logical -> integer (round-to-nearest + saturation):
out_int16_mix = [int16(5), 3.6, -2.4, true];
out_uint8_sat = [uint8(250), 999.0, -12.0, false];

% 4) single + double + logical -> single:
out_single_mix = [single(2.5), 3.25, true];

% 5) cell + non-cell wraps non-cells as scalar cell elements:
out_cell_horz = [{'a'}, 'bc', 42];
out_cell_vert = [{'top'}; [1, 2]; false];

% 6) string + char / numeric -> string array:
out_string_mix = ["hello", 'world'];

% 7) 3D concatenation cat(3, single, double) -> single 2x2x2:
C3 = cat(3, single([1, 2; 3, 4]), [5, 6; 7, 8]);
out_cat3_single_cls = isa(C3, 'single');
out_cat3_vals       = C3;

% 8) Interaction with `[]` (0x0 double):
%    int32/single/char dominate double `[]`, while `[true, []]` promotes logical to double!
out_int32_empty  = [int32([10, 20]), []];
out_single_empty = [single([1, 2]), []];
out_char_empty   = ['hi', []];
out_bool_empty   = [true, []];

% 9) Incompatible integer classes & complex-into-integer throw runtime errors:
try
    bad1 = [int8(1), uint8(1)]; %#ok<NASGU>
    out_err_signed_unsigned = false;
catch
    out_err_signed_unsigned = true;
end

try
    bad2 = [int16(1), int32(1)]; %#ok<NASGU>
    out_err_int_widths = false;
catch
    out_err_int_widths = true;
end

try
    bad3 = [int32(1), 2 + 3i]; %#ok<NASGU>
    out_err_int_complex = false;
catch
    out_err_int_complex = true;
end
