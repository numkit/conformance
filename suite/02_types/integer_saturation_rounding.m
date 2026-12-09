% @tags: integer, saturation, rounding, int64
% Saturating integer arithmetic, round-half-away-from-zero division,
% scalar double + integer array promotion, and 64-bit integer exactness.

out_u8_add = uint8([200, 10, 255]) + uint8([100, 20, 1]);
out_u8_sub = uint8([5, 50, 0]) - uint8([20, 10, 1]);
out_i8_sat = int8([-100, 100]) + int8([-50, 50]);

% MATLAB integer division `/` rounds ties away from zero (not truncation!).
num = int32([-7, -5, -3, -1, 1, 3, 5, 7]);
out_i32_div2 = num / int32(2);

% Scalar double combines with integer array yielding the integer class:
out_i16_mixed = int16([1000, -1000, 32760]) + 25.6;

% Full 64-bit integer precision above IEEE-754 double 53-bit mantissa:
big = int64(2)^60;
out_i64_exact = [big, big + int64(1), big + int64(7), big - int64(3)];
