% @bench: true
% @tol: 1e-11
% @tags: kernel, edit-distance, dynamic-programming, alignment
% Wagner-Fischer 2D dynamic programming sequence alignment / Levenshtein edit-distance
% kernel on length 180 x 160 deterministic integer sequences with full traceback.

m = 180;
n = 160;
alpha_sz = 6;

seqA = zeros(1, m);
seqB = zeros(1, n);
seed = 24681;
for i = 1:m
    seed = mod(seed * 48271, 2147483647);
    seqA(i) = mod(seed, alpha_sz) + 1;
end
for j = 1:n
    seed = mod(seed * 48271, 2147483647);
    if mod(j, 3) ~= 0 && j <= m
        seqB(j) = seqA(j);
    else
        seqB(j) = mod(seed, alpha_sz) + 1;
    end
end

D = zeros(m + 1, n + 1);
D(:, 1) = (0:m)';
D(1, :) = 0:n;

for i = 1:m
    ai = seqA(i);
    for j = 1:n
        sub_cost = D(i, j) + (ai ~= seqB(j));
        del_cost = D(i, j + 1) + 1;
        ins_cost = D(i + 1, j) + 1;
        best = sub_cost;
        if del_cost < best
            best = del_cost;
        end
        if ins_cost < best
            best = ins_cost;
        end
        D(i + 1, j + 1) = best;
    end
end

opt_cost = D(m + 1, n + 1);

% Deterministic traceback counting matches, substitutions, deletions, and insertions:
matches = 0;
subs = 0;
dels = 0;
ins = 0;
i = m;
j = n;
while i > 0 || j > 0
    cur = D(i + 1, j + 1);
    if i > 0 && j > 0 && cur == D(i, j) + (seqA(i) ~= seqB(j))
        if seqA(i) == seqB(j)
            matches = matches + 1;
        else
            subs = subs + 1;
        end
        i = i - 1;
        j = j - 1;
    elseif i > 0 && cur == D(i, j + 1) + 1
        dels = dels + 1;
        i = i - 1;
    else
        ins = ins + 1;
        j = j - 1;
    end
end

align_score = 2 * matches - (subs + dels + ins);

out_opt_cost = opt_cost;
out_align_score = align_score;
out_op_counts = [matches, subs, dels, ins];
out_dp_probes = [D(46, 41), D(91, 81), D(136, 121), D(181, 161)];
out_inv_ok = [ ...
    (subs + dels + ins) == opt_cost, ...
    (matches + subs + dels) == m, ...
    (matches + subs + ins) == n, ...
    opt_cost >= abs(m - n) && opt_cost <= max(m, n) ...
];
