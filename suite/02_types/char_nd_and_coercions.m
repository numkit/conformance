% @tags: char, nd-char, coercion, strcmp, ascii
% 2D/3D character arrays, numeric-to-char concatenation coercion, code-point
% conversions, and `strcmp` / `strncmp` / `strcmpi`.

out_c2d_lit  = ['abc'; 'def'];
out_c2d_mix  = ['hi'; char([65, 66])];
out_c2d_grid = char([97, 98, 99; 100, 101, 102]);

% Concatenating char with numeric codes coerces numbers to `char`:
coerced = ['a', 66, 67];
out_coerced_val = coerced;
out_coerced_cls = class(coerced);

% Arithmetic on `char` promotes to `double`:
out_codes_abc = double('ABC');
out_char_diff = 'z' - 'a';
out_diff_cls  = class(out_char_diff);

% 3D character array via `cat`:
out_c3d = cat(3, ['ab'; 'cd'], ['ef'; 'gh']);

% String comparison builtins on char arrays and cellstr:
out_strcmp = [ ...
    strcmp('matlab', 'matlab'), ...
    strcmp('matlab', 'MATLAB'), ...
    strcmp(['ab'; 'cd'], ['ab'; 'cd']), ...
    strcmp('abc', 123)];

out_strncmp = [ ...
    strncmp('numkit_v1', 'numkit_v2', 8), ...
    strncmp('numkit_v1', 'numkit_v2', 9)];

out_strcmpi = [ ...
    strcmpi('CleanRoom', 'cleanroom'), ...
    strcmpi('Alpha', 'Beta')];

out_strcmp_cell = strcmp('beta', {'alpha', 'beta', 'BETA', 'beta'});
