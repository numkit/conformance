% @tags: single, float32, promotion, complex, mixed-precision
% Single-precision arithmetic, single+double narrowing to single, complex single,
% matrix multiplication, IEEE-754 single constants, and int+single rejection.

s = single([1.5, -2.25, 4.0]);
d = [10.0, 20.0, -3.5];

out_add_sd     = s + d;
out_add_sd_cls = class(out_add_sd);
out_mul_ds     = d .* s;
out_mul_ds_cls = class(out_mul_ds);

% Complex single combined with complex double yields complex single:
cs = single(3 + 4i);
cd = 1 - 2i;
out_cplx_prod = cs * cd;
out_cplx_cls  = class(out_cplx_prod);
out_cplx_abs  = abs(cs);

% Single matrix multiplication (pure single and mixed single * double):
A = single([1, 2; 3, 4]);
B = single([5, 6; 7, 8]);
out_matmul_ss = A * B;
out_matmul_sd = A * [2.0, -1.0; 0.5, 3.0];
out_matmul_sd_cls = class(out_matmul_sd);

% Single-precision IEEE-754 limits:
out_eps_single     = eps('single');
out_realmax_single = realmax('single');
out_realmin_single = realmin('single');

% MATLAB permits integer + scalar double, but forbids integer + single:
out_i32_plus_dbl = int32(5) + 2.0;

try
    bad1 = int32(5) + single(2); %#ok<NASGU>
    out_err_i32_single = false;
catch
    out_err_i32_single = true;
end

try
    bad2 = uint8([1, 2]) .* single([3, 4]); %#ok<NASGU>
    out_err_u8_single = false;
catch
    out_err_u8_single = true;
end
