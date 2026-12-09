% @expect: parse-error
% @tags: parser, assignment, negative
% Chained assignment `a = b = 1` is invalid in MATLAB (unlike Octave/C).

a = b = 1;
