% @bench: true
% @tol: 1e-11
% @tags: kernel, fft, cooley-tukey, bit-reversal, complex
% Pure .m iterative bit-reversal radix-2 Cooley-Tukey forward and inverse FFT
% on an N = 256 complex signal, verified against builtin fft(x) to < 1e-13.

N = 256;
logN = 8;

t = 0:N-1;
x = sin(0.19 * t + 0.3) + 0.65 * cos(0.73 * t) + 1i * (0.8 * cos(0.31 * t - 0.2) - 0.45 * sin(1.13 * t));

% Step 1: Pure .m bit-reversal permutation for forward FFT
X = zeros(1, N);
rev_idx = zeros(1, N);
for idx = 0:N-1
    rev = 0;
    tmp = idx;
    for b = 1:logN
        rev = rev * 2 + mod(tmp, 2);
        tmp = floor(tmp / 2);
    end
    rev_idx(idx + 1) = rev + 1;
    X(rev + 1) = x(idx + 1);
end

% Step 2: Iterative radix-2 butterfly stages
for s = 1:logN
    m = 2^s;
    half = m / 2;
    tw = exp(-2i * pi * (0:half-1) / m);
    for k = 1:m:N
        for j = 0:half-1
            u = X(k + j);
            v = tw(j + 1) * X(k + j + half);
            X(k + j) = u + v;
            X(k + j + half) = u - v;
        end
    end
end

% Step 3: Pure .m inverse FFT using positive-phase butterflies
x_inv = zeros(1, N);
for idx = 1:N
    x_inv(rev_idx(idx)) = X(idx);
end
for s = 1:logN
    m = 2^s;
    half = m / 2;
    tw_inv = exp(2i * pi * (0:half-1) / m);
    for k = 1:m:N
        for j = 0:half-1
            u = x_inv(k + j);
            v = tw_inv(j + 1) * x_inv(k + j + half);
            x_inv(k + j) = u + v;
            x_inv(k + j + half) = u - v;
        end
    end
end
x_inv = x_inv / N;

X_ref = fft(x);
max_fwd_err = max(abs(X - X_ref));
max_inv_err = max(abs(x_inv - x));
e_time = sum(abs(x).^2);
e_freq = sum(abs(X).^2) / N;

out_spec_probes = X([1, 7, 25, 65, 129, 211]);
out_inv_ok = [ ...
    max_fwd_err < 1e-13, ...
    max_inv_err < 1e-13, ...
    abs(e_time - e_freq) / e_time < 1e-13 ...
];
