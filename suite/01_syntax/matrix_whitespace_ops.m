% @tags: lexer, parser, matrix-literal, whitespace
% Disambiguation of whitespace and unary/binary +/- inside matrix literals.

a = [2; 5];
b = [10; 20];

out_two_elems = [1 -2];          % 1x2: [1, -2]
out_one_elem  = [1 - 2];         % 1x1: -1
out_unary_pos = [3 +4 -5 + 6];   % 1x3: [3, 4, 1]
out_comma_sp  = [1, - 2, + 3];   % 1x3: [1, -2, 3]

% Transpose immediately followed by signed element vs subtraction:
out_trans_two = [a' -b'];        % 1x4: [2, 5, -10, -20]
out_trans_sub = [a'-b'];         % 1x2: [-8, -15]
out_trans_sp  = [a' - b'];       % 1x2: [-8, -15]

out_nested = [[1 -2] [3 - 4]];   % 1x3: [1, -2, -1]
