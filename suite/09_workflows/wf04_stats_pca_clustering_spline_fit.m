% SPDX-License-Identifier: 0BSD
% @bench: true
% @tol: 1e-6
% @tags: workflow, stats, pca, pdist, linkage, kmeans, silhouette, knnsearch, csaps
% Multivariate unsupervised learning & spline calculus workflow: PCA low-rank
% subspace recovery, hierarchical & deterministic k-means clustering, nearest
% neighbor queries, and cubic smoothing spline differentiation & integration.

% 1. Construct 45x5 dataset lying primarily in a 2D plane + small perturbation
t = linspace(-1, 1, 15)';
c1 = [t,       0.5*t]       + [-4.0, -3.0];
c2 = [0.4*t,  -t]           + [ 0.0,  4.0];
c3 = [-0.6*t,  0.3*t]       + [ 5.0, -1.0];
Z2 = [c1; c2; c3]; % 45x2 latent coordinates

W = [ 1.0,  0.5, -0.8,  0.3,  0.6;
     -0.4,  1.1,  0.7,  0.9, -0.5];
ripples = 0.02 * sin((1:45)' * (1:5));
X = Z2 * W + [10, -5, 3, 0, 2] + ripples;

% 2. PCA variance compaction & rank-2 reconstruction
[coeff, score, latent, ~, explained, mu] = pca(X);
X_rec2 = score(:, 1:2) * coeff(:, 1:2)' + mu;
out_explained_top2 = sum(explained(1:2));
out_pca_rel_err    = norm(X - X_rec2, 'fro') / norm(X - mu, 'fro');
out_latent_top2    = latent(1:2);

% 3. Pairwise distances, hierarchical clustering & deterministic-start k-means
D_vec = pdist(X, 'euclidean');
D_mat = squareform(D_vec);
Z_tree = linkage(D_vec, 'ward');
out_cophenet = cophenet(Z_tree, D_vec);

init_C = [mean(X(1:15, :), 1); mean(X(16:30, :), 1); mean(X(31:45, :), 1)];
[idx_km, C_km, sumd] = kmeans(X, 3, 'Start', init_C);
sil = silhouette(X, idx_km);
out_km_pure = all(idx_km(1:15) == 1) && all(idx_km(16:30) == 2) && all(idx_km(31:45) == 3);
out_mean_sil = mean(sil);

% 4. Exact k-NN lookup of cluster centroids
[nn_idx, nn_dist] = knnsearch(C_km, [X(8, :); X(23, :); X(38, :)]);
out_nn_clusters = nn_idx';

% 5. Cubic smoothing spline (`csaps`) + derivative & definite integral (`fnder`, `fnint`)
xs = linspace(0, pi, 41);
ys = sin(xs);
pp = csaps(xs, ys, 0.999999);
dp = fnder(pp, 1);
ip = fnint(pp);
xq = [0.25, 0.5, 1.0, 2.0, pi];

out_spline_val_err = max(abs(fnval(pp, xq) - sin(xq)));
out_spline_der_err = max(abs(fnval(dp, xq(1:4)) - cos(xq(1:4))));
out_spline_int_pi  = fnval(ip, pi); % analytical integral of sin(x) on [0, pi] == 2
