% @tags: colon, range, char-range, integer-range, float-tolerance, nan
% Colon operator (`a:b`, `a:s:b`) edge cases: 1x0 empty ranges, char ranges,
% IEEE-754 endpoint tolerance, integer class preservation, NaN bounds,
% and non-scalar first-element extraction.

% 1) Empty ranges always have shape 1x0:
e1 = 1:0;
e2 = 5:-1:6;
e3 = 1:0:5;

out_empty_1_0_sz  = size(e1);
out_empty_neg_sz  = size(e2);
out_empty_zero_sz = size(e3);

% Non-scalar operands (including 0x0 `[]` and vectors) error in MATLAB R2025b:
try
    bad_empty = []:5; %#ok<NASGU>
    out_err_empty_operand = false;
catch
    out_err_empty_operand = true;
end

% 2) Character ranges:
out_char_asc   = 'a':'f';
out_char_step  = 'z':-2:'t';
ch_empty       = 'f':'a';
out_char_empty_info = [double(ischar(ch_empty)), size(ch_empty)];

% 3) Floating-point endpoint tolerance:
out_float_01_03 = 0:0.1:0.3;       % 4 elements: [0, 0.1, 0.2, 0.3]
out_float_sym   = -0.3:0.1:0.3;    % 7 elements

% 4) Integer ranges preserve integer class:
out_int32_unit = int32(1):int32(5);
out_uint8_step = uint8(10):uint8(3):uint8(20);
out_int16_neg  = int16(5):int16(-2):int16(-1);

% 5) NaN bounds yield scalar NaN; opposing Inf bound yields 1x0 empty:
r_nan1 = 1:NaN;
r_nan2 = 1:NaN:5;
r_nan3 = NaN:2:10;
r_inf_empty = 1:-1:Inf;

out_nan_flags      = [isnan(r_nan1), isnan(r_nan2), isnan(r_nan3)];
out_nan_sizes      = [size(r_nan1), size(r_nan2), size(r_nan3)];
out_inf_empty_size = size(r_inf_empty);

% 6) Vector / complex operands error in MATLAB R2025b ("Colon operands must be real scalars"):
try
    bad_vec = [1, 10]:[4, 20]; %#ok<NASGU>
    out_err_vec_operand = false;
catch
    out_err_vec_operand = true;
end

try
    bad_cplx = (1 + 2i):5; %#ok<NASGU>
    out_err_complex_operand = false;
catch
    out_err_complex_operand = true;
end
