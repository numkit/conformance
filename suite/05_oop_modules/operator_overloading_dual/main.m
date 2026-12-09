% @tags: classdef, operator-overloading, autodiff, value-class
% Forward-mode automatic differentiation DualNum overloading plus, minus,
% mtimes, mrdivide, mpower, uminus, eq, and lt with mixed scalar operands.

x0 = 2.5;
x = DualNum(x0, 1.0);

% f(x) = (2*x^3 - 3*x + 5) / (x^2 + 1) - (-x + 4)
f = (2 * (x ^ 3) - x * 3 + 5) / ((x ^ 2) + 1) - (-x + 4);

num0 = 2 * (x0 ^ 3) - 3 * x0 + 5;
den0 = (x0 ^ 2) + 1;
dnum0 = 6 * (x0 ^ 2) - 3;
dden0 = 2 * x0;
f_exact = num0 / den0 + x0 - 4;
df_exact = (dnum0 * den0 - num0 * dden0) / (den0 ^ 2) + 1;

out_f = [f.Val, f.Dot];
out_f_exact = [f_exact, df_exact];

% Partial derivatives of g(x, y) = ((3 - x) * y^2) / (x + 2) + 2^x at (2, -1.5)
xv = 2.0;
yv = -1.5;
gx = ((3 - DualNum(xv, 1)) * (DualNum(yv, 0) ^ 2)) / (DualNum(xv, 1) + 2) + (2 ^ DualNum(xv, 1));
gy = ((3 - DualNum(xv, 0)) * (DualNum(yv, 1) ^ 2)) / (DualNum(xv, 0) + 2) + (2 ^ DualNum(xv, 0));

out_g_val = gx.Val;
out_g_grad = [gx.Dot, gy.Dot];

% Relational operators with DualNum on left, right, and both sides
d_same = DualNum(2.5, 99.0);
d_hi = DualNum(4.0, -1.0);
out_cmp = [x == d_same, x == 2.5, 2.5 == x, x == d_hi, x < d_hi, x < 3.0, 2.0 < x, d_hi < x];
