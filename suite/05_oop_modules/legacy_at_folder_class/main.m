% @tags: legacy-class, at-folder, operator-overloading
% Classic pre-classdef @LegacyPoly folder class constructed via class(s, 'LegacyPoly'),
% testing method dispatch, overloaded +, and double() conversion.

p0 = LegacyPoly();
p1 = LegacyPoly([2, -3, 1]);       % 2*x^2 - 3*x + 1
p2 = LegacyPoly([0, 4, 5, -2]);    % leading zero trimmed -> 4*x^2 + 5*x - 2
p_cancel = LegacyPoly([-2, 3, -1]);

p_sum = p1 + p2;                   % 6*x^2 + 2*x - 1
p_shift_r = p_sum + 10;            % 6*x^2 + 2*x + 9
p_shift_l = 4 + p1;                % 2*x^2 - 3*x + 5
p_zero = p1 + p_cancel;            % 0

out_c0 = double(p0);
out_c_sum = double(p_sum);
out_c_shift_r = double(p_shift_r);
out_c_shift_l = double(p_shift_l);
out_c_zero = double(p_zero);
out_eval = polyval_at(p_sum, [-2, -1, 0, 1, 3]);
out_class = class(p_sum);
out_isa = isa(p_sum, 'LegacyPoly');
