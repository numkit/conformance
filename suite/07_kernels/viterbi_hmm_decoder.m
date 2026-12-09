% @bench: true
% @tol: 1e-11
% @tags: kernel, viterbi, hmm, dynamic-programming
% Log-space Viterbi dynamic programming decoder for a 6-state Hidden Markov Model
% over T = 500 deterministic observations generated via a Park-Miller LCG.

K = 6;
M = 8;
T = 500;

% Deterministic transition matrix A_hmm (K x K) and emission matrix B_hmm (K x M):
A_hmm = zeros(K, K);
for i = 1:K
    for j = 1:K
        next_pref = 3.5 * (j == mod(i, K) + 1) + 1.4 * (j == i);
        A_hmm(i, j) = 0.4 + next_pref + 0.17 * mod(i * 5 + j * 3, 11);
    end
    A_hmm(i, :) = A_hmm(i, :) / sum(A_hmm(i, :));
end

B_hmm = zeros(K, M);
for i = 1:K
    for sym = 1:M
        emit_pref = 4.2 * (sym == i) + 1.6 * (sym == mod(i + 1, M) + 1);
        B_hmm(i, sym) = 0.3 + emit_pref + 0.13 * mod(i * 7 + sym * 2, 13);
    end
    B_hmm(i, :) = B_hmm(i, :) / sum(B_hmm(i, :));
end

pi_hmm = [0.28; 0.19; 0.16; 0.15; 0.12; 0.10];

logA = log(A_hmm);
logB = log(B_hmm);
logPi = log(pi_hmm);

% Generate T = 500 observations in 1..M via exact integer Park-Miller LCG:
obs = zeros(1, T);
seed = 13579;
for t = 1:T
    seed = mod(seed * 48271, 2147483647);
    obs(t) = mod(seed, M) + 1;
end

% Forward Viterbi trellis:
dp = zeros(K, T);
ptr = zeros(K, T);
dp(:, 1) = logPi + logB(:, obs(1));

for t = 2:T
    ot = obs(t);
    prev = dp(:, t - 1);
    for j = 1:K
        best_val = prev(1) + logA(1, j);
        best_idx = 1;
        for i = 2:K
            cand = prev(i) + logA(i, j);
            if cand > best_val
                best_val = cand;
                best_idx = i;
            end
        end
        dp(j, t) = best_val + logB(j, ot);
        ptr(j, t) = best_idx;
    end
end

% Backtrack optimal state sequence:
path = zeros(1, T);
[opt_logprob, last_state] = max(dp(:, T));
path(T) = last_state;
for t = T-1:-1:1
    path(t) = ptr(path(t + 1), t + 1);
end

% Independently recompute log-likelihood along decoded path:
recomputed_lp = logPi(path(1)) + logB(path(1), obs(1));
for t = 2:T
    recomputed_lp = recomputed_lp + logA(path(t - 1), path(t)) + logB(path(t), obs(t));
end

state_counts = zeros(1, K);
for k = 1:K
    state_counts(k) = sum(path == k);
end

out_opt_logprob = opt_logprob;
out_path_checksum = sum(path .* (1:T));
out_path_probes = path([1, 100, 250, 400, 500]);
out_state_counts = state_counts;
out_inv_ok = [ ...
    abs(opt_logprob - recomputed_lp) < 1e-11, ...
    sum(state_counts) == T, ...
    all(path >= 1) && all(path <= K) ...
];
