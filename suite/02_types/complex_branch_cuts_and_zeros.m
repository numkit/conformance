% @tags: complex, branch-cuts, isreal, conj, angle
% Principal complex branch cuts (`sqrt`, `log`, `^`), `conj`, `abs`, `angle`,
% and `isreal` semantics on explicit zero-imaginary `complex(x, 0)` values.

out_sqrt_neg  = sqrt(-4);
out_sqrt_vec  = sqrt([-9, 0, 16, -2.25]);
out_log_neg1  = log(-1);
out_pow_half  = (-1)^(0.5);

z = [3 + 4i, 0, -5 - 12i, -2 + 0i];
out_conj  = conj([3 + 4i, -2 - 5i, 7]);
out_abs   = abs([3 + 4i, 0, -5 - 12i]);
out_angle = angle([1, 1i, -1, -1i, 1 + 1i]);

% `complex(5, 0)` allocates an explicit imaginary array of 0 -> `isreal` is false!
c_explicit = complex(5, 0);
out_isreal_explicit = isreal(c_explicit);
out_real_explicit   = real(c_explicit);
out_imag_explicit   = imag(c_explicit);

c_vec_explicit = complex([1, 2], [0, 0]);
out_isreal_vec_explicit = isreal(c_vec_explicit);

% Arithmetic cancellation of imaginary part:
c_cancelled = (3 + 2i) - 2i;
out_isreal_cancelled = isreal(c_cancelled);
out_real_cancelled   = real(c_cancelled);
out_imag_cancelled   = imag(c_cancelled);
