% @tags: string, char, missing
% Strict distinction between double-quoted `string` and single-quoted `char`.

s = "abc";
c = 'abc';

out_s_size = size(s);         % [1, 1]
out_c_size = size(c);         % [1, 3]
out_s_plus = "ab" + "cd";     % "abcd" (1x1 string)
out_c_plus = 'ab' + 'cd';     % [196, 198] (1x2 double ASCII sum)

% String vs char vector comparison tests whole text -> scalar logical true!
out_eq_scalar = (s == c);
out_arr = ["alpha", "beta"; "gamma", ""];

m = string(NaN);
out_has_missing = ismissing([s, m, "x" + m]);
out_missing_eq  = (m == m);   % logical false (like NaN)
