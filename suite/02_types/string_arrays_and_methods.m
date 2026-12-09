% @tags: string, strlength, split, join, replace, broadcasting
% 2D string arrays, text manipulation builtins, pattern predicates,
% `double` parsing, and implicit expansion with `+`.

S = ["Alpha", "BetaTest"; "gamma_ray", ""];

out_strlength = strlength(S);
out_upper     = upper(S);
out_lower     = lower(S);
out_replace   = replace(["foo_bar_foo", "only_bar"], "foo", "baz");

% `split` on scalar string produces a column string array; `join` recombines:
parts = split("one,two,three,four", ",");
out_split     = parts;
out_join      = join(parts', "::");
out_split_2d  = split(["k1=10"; "k2=20"], "=");

% Prefix / suffix / substring predicates:
files = ["test_syntax.m", "test_types.txt", "helper_syntax.m"];
out_starts   = startsWith(files, "test_");
out_ends     = endsWith(files, ".m");
out_contains = contains(files, "syntax");

% Numeric parsing and string `+` implicit conversion & 2D broadcasting:
out_parsed_dbl = double(["12.5", "-0.25", "1e3", "not_a_number"]);
out_plus_vec   = "val=" + [1, 2, 3];
out_plus_grid  = ["R1"; "R2"] + "_" + ["C1", "C2", "C3"];
