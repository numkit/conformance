% @tags: lexer, dot-operators
% Disambiguation between numeric decimal point and elementwise dot operators.

v = [2, 4, 8];
out_rdiv = 1./v;
out_ldiv = 2.\v;
out_pow  = 2.^v;
out_sci  = 1e2./[4, 5];

s.x = [3, 6];
out_field_mul = (s.x).*2;
out_chained   = 1./(1 + 1./v);
