% @tags: lexer, parser, numeric-literals, floating-point, dot-operators
% Leading-dot, trailing-dot, signed leading-dot, scientific notation adjacent to
% decimal points, matrix whitespace separation, and adjacent dot/arithmetic ops.

out_lead_dot     = .5;
out_neg_lead_dot = -.25;
out_pos_lead_dot = +.75;
out_trail_dot    = 5.;
out_trail_sci    = 1.e2;
out_lead_sci     = .5e2;
out_lead_sci_neg = .5e-2;
out_trail_sci_up = 2.E+3;

out_vec_dots  = [.1 .2 -.3 +.4];
out_ediv_dots = .5 ./ .25;
out_mul_trail = 5. * 2.;
out_mix_arith = 5. + .75 - .25 * 1.e2;
out_mat_forms = [5., .5; 1.e2, .5e2];
