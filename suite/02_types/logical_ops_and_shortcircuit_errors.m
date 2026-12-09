% @tags: logical, boolean, short-circuit, nan-error, nonscalar-error
% Elementwise logical operators (`&`, `|`, `~`, `xor`), numeric-to-logical
% conversion, `logical(NaN)` runtime error, and non-scalar `&&`/`||` errors.

A = [true, true; false, false];
B = [true, false; true, false];

out_and = A & B;
out_or  = A | B;
out_not = ~A;
out_xor = xor(A, B);

out_from_num = logical([0, -3, 2.5, Inf, -Inf, -0.0]);
out_num_and  = ([0, -3, 2.5] & [4, 1, 0]);

% `logical(NaN)` and elementwise `&` containing `NaN` throw runtime errors:
try
    bad1 = logical(NaN); %#ok<NASGU>
    out_err_logical_nan = false;
catch
    out_err_logical_nan = true;
end

try
    bad2 = ([1, NaN] & [1, 1]); %#ok<NASGU>
    out_err_elem_and_nan = false;
catch
    out_err_elem_and_nan = true;
end

% Short-circuit `&&` and `||` require scalar logical-convertible operands:
try
    bad3 = ([true, false] && [true, true]); %#ok<NASGU>
    out_err_nonscalar_sc_and = false;
catch
    out_err_nonscalar_sc_and = true;
end

try
    bad4 = ([false, true] || false); %#ok<NASGU>
    out_err_nonscalar_sc_or = false;
catch
    out_err_nonscalar_sc_or = true;
end

% `if []` is false without error, whereas `[] && true` throws a runtime error:
if []
    out_if_empty = true;
else
    out_if_empty = false;
end

try
    bad5 = ([] && true); %#ok<NASGU>
    out_err_empty_sc_and = false;
catch
    out_err_empty_sc_and = true;
end
