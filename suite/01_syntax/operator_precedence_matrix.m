% @tags: parser, precedence, associativity, short-circuit, colon
% Exhaustive MATLAB operator precedence and associativity matrix.

% Unary `-`/`+`/`~` bind LOOSER than `^` and `.^`, and `^` is LEFT-associative:
out_neg_pow      = -2^2;          % -(2^2) = -4
out_neg_epow     = -2.^2;         % -(2.^2) = -4
out_pos_neg_exp  = 2^-3;          % 2^(-3) = 0.125
out_pow_left_assoc  = 2^3^2;      % (2^3)^2 = 64 (NOT 512!)
out_epow_left_assoc = 2.^3.^2;    % (2.^3).^2 = 64
out_not_pow      = [~0^2, ~2^0];  % [~(0^2), ~(2^0)] = [true, false]

% Multiplicative (`*`, `/`, `\`) left-associativity vs additive (`+`, `-`):
out_mul_div_assoc = [24 / 6 / 2, 24 / 6 * 2, 2 \ 6 * 4];
out_add_mul       = [2 + 3 * 4, (2 + 3) * 4, 20 - 8 - 3];

% Colon `:` binds looser than `+`/`-` but tighter than relational operators:
out_colon_arith = 1 + 1 : 2 + 3;          % [2, 3, 4, 5]
out_colon_step  = 1 + 0 : 1 + 1 : 3 * 3;  % [1, 3, 5, 7, 9]
out_colon_rel   = (1:4 == 2);             % [false, true, false, false]
out_colon_lt    = (1:5 < 2 + 2);          % [true, true, true, false, false]

% Relational vs `&` vs `|` (`&` binds tighter than `|`):
out_rel_and_or = [true | false & false, (true | false) & false];
out_rel_chain  = [1 < 2 & 3 > 1, 4 == 2 + 2 | 5 < 3];

% Short-circuit `&&` binds tighter than `||` and skips RHS evaluation:
out_sc_prec = [true || false && false, (true || false) && false];
arr = 42;
out_sc_guard_and = (numel(arr) > 1) && (arr(2) == 99);
out_sc_guard_or  = (numel(arr) == 1) || (arr(2) == 99);
