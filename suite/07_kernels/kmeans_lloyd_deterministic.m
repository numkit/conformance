% @bench: true
% @tol: 1e-10
% @tags: kernel, kmeans, clustering, lloyd, loops
% Deterministic Lloyd k-means clustering kernel (N = 300 points in 4D,
% K = 5 fixed offset initial centroids, 40 iterations), verifying monotonic
% objective inertia descent and exact cluster cardinality recovery.

N = 300;
D = 4;
K = 5;
iters = 40;

true_sizes = [48, 55, 60, 65, 72];
true_centers = [ 0.0,  0.0,  0.0,  0.0;
                 4.0,  0.0,  0.0,  0.0;
                 0.0,  4.0,  0.0,  0.0;
                 0.0,  0.0,  4.0,  0.0;
                 2.5,  2.5,  2.5,  4.0];

X = zeros(N, D);
seed = 97531;
row = 0;
for c = 1:K
    cnt = true_sizes(c);
    for p = 1:cnt
        row = row + 1;
        for d = 1:D
            seed = mod(seed * 48271, 2147483647);
            u = (seed / 2147483647) - 0.5; % in (-0.5, 0.5)
            X(row, d) = true_centers(c, d) + 1.1 * u;
        end
    end
end

% Fixed initial centroids intentionally offset so early iterations reassign points:
C = [ 1.3,  1.3,  0.1,  0.0;
      2.2, -0.3,  0.1,  0.0;
      0.2,  2.7,  0.2,  0.0;
      0.2,  0.2,  2.7,  0.0;
      1.9,  1.9,  1.9,  2.8];

labels = zeros(N, 1);
counts = zeros(K, 1);
inertia_init = 0.0;
inertia = 0.0;
prev_inertia = inf;
monotone_ok = true;

for it = 1:iters
    cur_inertia = 0.0;
    for i = 1:N
        best_d2 = inf;
        best_k = 1;
        xi1 = X(i, 1); xi2 = X(i, 2); xi3 = X(i, 3); xi4 = X(i, 4);
        for k = 1:K
            dx1 = xi1 - C(k, 1);
            dx2 = xi2 - C(k, 2);
            dx3 = xi3 - C(k, 3);
            dx4 = xi4 - C(k, 4);
            d2 = dx1 * dx1 + dx2 * dx2 + dx3 * dx3 + dx4 * dx4;
            if d2 < best_d2
                best_d2 = d2;
                best_k = k;
            end
        end
        labels(i) = best_k;
        cur_inertia = cur_inertia + best_d2;
    end

    if it == 1
        inertia_init = cur_inertia;
    end
    if cur_inertia > prev_inertia + 1e-10
        monotone_ok = false;
    end
    prev_inertia = cur_inertia;
    inertia = cur_inertia;

    % Recompute centroids:
    sums = zeros(K, D);
    counts = zeros(K, 1);
    for i = 1:N
        lk = labels(i);
        counts(lk) = counts(lk) + 1;
        sums(lk, :) = sums(lk, :) + X(i, :);
    end
    for k = 1:K
        if counts(k) > 0
            C(k, :) = sums(k, :) / counts(k);
        end
    end
end

sorted_sizes = sort(counts)';
centroid_norms = sort(sqrt(sum(C.^2, 2)))';

out_cluster_sizes = sorted_sizes;
out_inertia = inertia;
out_centroid_norms = centroid_norms;
out_inv_ok = [ ...
    sum(counts) == N, ...
    isequal(sorted_sizes, true_sizes), ...
    inertia < 0.6 * inertia_init, ...
    monotone_ok ...
];
