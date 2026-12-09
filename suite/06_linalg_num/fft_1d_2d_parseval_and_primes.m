% @tol: 1e-11
% @tags: fft, ifft, fft2, ifft2, fftshift, ifftshift, parseval, convolution
% 1D FFT/IFFT on power-of-two (64) and prime lengths (7, 13, 19), Parseval energy
% theorem, circular convolution theorem, 2D FFT on 7x11 complex matrix, and fftshift/ifftshift.

% 1) Power-of-two and prime-length 1D FFT round-trip + Parseval energy identity:
lengths = [64, 7, 13, 19];
rt_ok = true(1, 4);
parseval_ok = true(1, 4);

for idx = 1:4
    N = lengths(idx);
    t = (0:N-1);
    x = sin(0.7 * t + 0.2) + 1i * cos(1.1 * t - 0.3);
    X = fft(x);
    x_rec = ifft(X);
    rt_ok(idx) = (norm(x_rec - x) / norm(x)) < 1e-13;
    e_time = sum(abs(x).^2);
    e_freq = sum(abs(X).^2) / N;
    parseval_ok(idx) = (abs(e_time - e_freq) / e_time) < 1e-13;
end

% Exact DFT matrix cross-check on prime lengths N = 7 and N = 13:
x7 = (1:7) + 1i * sin(1:7);
k7 = (0:6);
W7 = exp(-2i * pi * (k7' * k7) / 7);
X7 = fft(x7);
X7_dft = (W7 * x7.').';

x13 = cos(0.9 * (0:12)) - 0.5i * sin(1.3 * (0:12));
k13 = (0:12);
W13 = exp(-2i * pi * (k13' * k13) / 13);
X13 = fft(x13);
X13_dft = (W13 * x13.').';

% 2) Circular convolution theorem on prime length N = 19:
N19 = 19;
a = sin(0.5 * (1:N19)) + 0.3i * cos(0.8 * (1:N19));
b = cos(0.4 * (1:N19)) - 0.6i * sin(0.9 * (1:N19));
cc_fft = ifft(fft(a) .* fft(b));
cc_dir = zeros(1, N19);
for n = 0:N19-1
    acc = 0;
    for m = 0:N19-1
        acc = acc + a(m + 1) * b(mod(n - m, N19) + 1);
    end
    cc_dir(n + 1) = acc;
end

% 3) 2D FFT/IFFT on 7x11 complex matrix:
rr = (1:7)' * ones(1, 11);
cc = ones(7, 1) * (1:11);
M = sin(0.6 * rr + 0.4 * cc) + 1i * cos(0.8 * rr - 0.3 * cc);
F2 = fft2(M);
F2_sep = fft(fft(M, [], 1), [], 2);
M_rec = ifft2(F2);
e2_spatial = sum(abs(M(:)).^2);
e2_freq = sum(abs(F2(:)).^2) / numel(M);

% 4) fftshift / ifftshift on odd, even, and 2D arrays:
v_odd = 1:7;
v_even = 1:8;
s_odd = fftshift(v_odd);
is_odd = ifftshift(v_odd);

out_fft7_probes = X7([1, 3, 7]);
out_cc19_probes = cc_fft([1, 8, 15]);
out_fft2_corners = [F2(1, 1), F2(4, 6), F2(7, 11)];
out_shift_odd = s_odd;
out_ishift_odd = is_odd;
out_inv_ok = [ ...
    all(rt_ok), ...
    all(parseval_ok), ...
    norm(X7 - X7_dft) / norm(X7) < 1e-13, ...
    norm(X13 - X13_dft) / norm(X13) < 1e-13, ...
    norm(cc_fft - cc_dir) / norm(cc_dir) < 1e-13, ...
    norm(F2 - F2_sep, 'fro') / norm(F2, 'fro') < 1e-13, ...
    norm(M_rec - M, 'fro') / norm(M, 'fro') < 1e-13, ...
    abs(e2_spatial - e2_freq) / e2_spatial < 1e-13, ...
    isequal(s_odd, [5, 6, 7, 1, 2, 3, 4]), ...
    isequal(is_odd, [4, 5, 6, 7, 1, 2, 3]), ...
    isequal(ifftshift(fftshift(v_odd)), v_odd), ...
    isequal(ifftshift(fftshift(v_even)), v_even), ...
    isequal(ifftshift(fftshift(M)), M) ...
];
