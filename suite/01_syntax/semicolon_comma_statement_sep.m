% @tags: lexer, parser, semicolons, commas, statements
% Multiple statements per line separated by commas and semicolons,
% repeated empty semicolon statements (`;;;`), and matrix separator variants.

a = 1, b = 2; c = 3, d = a + b + c; %#ok<NOPTS>
;;;
e = 10;;; f = 20;;; g = e * f - d;;;

out_scalars = [a, b, c, d, e, f, g];

% Single-line loop and conditional using comma and semicolon statement separators:
acc = 0; for k = 1:5, acc = acc + k * k; end
if acc > 50, tag = 1; else, tag = -1; end

out_acc_tag = [acc, tag];

% Matrix concatenation with mixed comma/space column separators and semicolons:
out_mat_std   = [1, 2; 3, 4];
out_mat_mixed = [1 2, 3; 4, 5 6];
