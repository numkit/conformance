% SPDX-License-Identifier: 0BSD
% MATLAB R2025b 5-Axis API Conformance Suite — Stats 06: Distances, Clustering, NN & DOE
% Deterministic initial centers for kmeans/kmedoids, nout=1 on silhouette (no plot), LHS invariants

F = nk_api_fixtures();

% Points with strictly distinct pairwise distances (no tie ambiguity in linkage/NN)
pts5 = [0.0,  0.0;
        1.0,  0.2;
        3.1, -0.4;
        8.0,  7.5;
        9.7,  8.1];

% Well-separated two-cluster dataset (N = 8, d = 2)
cl_X = [-0.2,  0.1;
         0.3, -0.1;
         0.1,  0.4;
        -0.3, -0.2;
        10.1,  9.8;
         9.7, 10.3;
        10.4, 10.1;
         9.9,  9.6];
cl_C0   = [0.0, 0.0; 10.0, 10.0];
cl_Ccos = [1.0, 0.1; 0.1, 1.0];
cl_Xcos = [5.0, 0.2; 4.8, 0.5; 5.2, 0.1; 0.2, 5.0; 0.4, 4.9; 0.1, 5.3];

% DBSCAN dataset with two dense clusters + 1 isolated noise point (-1)
db_X = [0.0, 0.0; 0.1, 0.0; 0.0, 0.1; 0.1, 0.1;
        5.0, 5.0; 5.1, 5.0; 5.0, 5.1; 5.1, 5.1;
        20.0, -15.0];

% Full-rank reference matrix for Mahalanobis distance
mh_X = [1.0, 2.0; 2.1, 3.8; 3.2, 6.5; 4.0, 7.1; 5.3, 11.2; 6.1, 11.5; 7.0, 14.8];
mh_Y = [2.0, 4.0; 5.0, 10.0; 0.0, 5.0];

%% 1. pdist
nk_probe('pdist', 'A', 'euclidean',  1, @() pdist(pts5));
nk_probe('pdist', 'B', 'sqeuclid',   1, @() pdist(pts5, 'squaredeuclidean'));
nk_probe('pdist', 'B', 'cityblock',  1, @() pdist(pts5, 'cityblock'));
nk_probe('pdist', 'B', 'chebychev',  1, @() pdist(pts5, 'chebychev'));
nk_probe('pdist', 'B', 'minkowski3', 1, @() pdist(pts5, 'minkowski', 3));
nk_probe('pdist', 'B', 'cosine',     1, @() pdist(pts5(2:5, :), 'cosine'));
nk_probe('pdist', 'B', 'seuclidean', 1, @() pdist(pts5, 'seuclidean'));
nk_probe('pdist', 'B', 'mahal_dist', 1, @() pdist(mh_X, 'mahalanobis'));
nk_probe('pdist', 'D', 'single_in',  1, @() pdist(single(pts5)), 1e-5);
nk_probe_err('pdist', 'E', 'no_args',    1, @() pdist());
nk_probe_err('pdist', 'E', 'bad_metric', 1, @() pdist(pts5, '__bad__'));

%% 2. pdist2
nk_probe('pdist2', 'A', 'euclidean',  1, @() pdist2(pts5(1:3, :), pts5(4:5, :)));
nk_probe('pdist2', 'B', 'cityblock',  1, @() pdist2(pts5(1:3, :), pts5(4:5, :), 'cityblock'));
nk_probe('pdist2', 'B', 'minkowski3', 1, @() pdist2(pts5(1:3, :), pts5(4:5, :), 'minkowski', 3));
nk_probe('pdist2', 'C', 'smallest_2', 2, @() pdist2(pts5, [0.1, 0.1; 8.5, 7.8], 'euclidean', 'Smallest', 2));
nk_probe('pdist2', 'C', 'largest_2',  2, @() pdist2(pts5, [0.1, 0.1; 8.5, 7.8], 'cityblock', 'Largest', 2));
nk_probe_err('pdist2', 'E', 'too_few_args', 1, @() pdist2(pts5));
nk_probe_err('pdist2', 'E', 'col_mismatch', 1, @() pdist2(pts5, [1, 2, 3]));

%% 3. squareform
nk_probe('squareform', 'A', 'vec_to_mat', 1, @() squareform(pdist(pts5(1:4, :))));
nk_probe('squareform', 'A', 'mat_to_vec', 1, @() squareform([0, 2, 5; 2, 0, 3; 5, 3, 0]));
nk_probe('squareform', 'B', 'tomatrix',   1, @() squareform([1.5, 2.5, 3.5], 'tomatrix'));
nk_probe('squareform', 'B', 'tovector',   1, @() squareform([0, 1.5, 2.5; 1.5, 0, 3.5; 2.5, 3.5, 0], 'tovector'));
nk_probe('squareform', 'D', 'logical_in', 1, @() squareform(logical([1, 0, 1])));
nk_probe_err('squareform', 'E', 'no_args',     1, @() squareform());
nk_probe_err('squareform', 'E', 'nonzero_dg',  1, @() squareform([1, 2; 2, 0]));
nk_probe_err('squareform', 'E', 'bad_vec_len', 1, @() squareform([1, 2, 3, 4]));

%% 4. mahal
nk_probe('mahal', 'A', 'basic_2d',  1, @() mahal(mh_Y, mh_X));
nk_probe('mahal', 'D', 'single_in', 1, @() mahal(single(mh_Y), single(mh_X)), 1e-4);
nk_probe_err('mahal', 'E', 'too_few_args', 1, @() mahal(mh_Y));
nk_probe_err('mahal', 'E', 'col_mismatch', 1, @() mahal(ones(3, 4), mh_X));

%% 5. linkage
nk_probe('linkage', 'A', 'from_pdist', 1, @() linkage(pdist(pts5)));
nk_probe('linkage', 'A', 'raw_single', 1, @() linkage(pts5, 'single'));
nk_probe('linkage', 'B', 'complete',   1, @() linkage(pts5, 'complete', 'cityblock'));
nk_probe('linkage', 'B', 'average',    1, @() linkage(pts5, 'average', 'euclidean'));
nk_probe('linkage', 'B', 'ward_eucl',  1, @() linkage(pts5, 'ward'));
nk_probe_err('linkage', 'E', 'no_args',    1, @() linkage());
nk_probe_err('linkage', 'E', 'bad_method', 1, @() linkage(pts5, '__bad__'));

%% 6. cluster
nk_probe('cluster', 'A', 'maxclust_2',   1, @() h_comember(cluster(linkage(cl_X, 'ward'), 'maxclust', 2)));
nk_probe('cluster', 'B', 'cutoff_dist',  1, @() h_comember(cluster(linkage(cl_X, 'single'), 'cutoff', 3.0, 'criterion', 'distance')));
nk_probe('cluster', 'B', 'multi_maxcl',  1, @() size(cluster(linkage(cl_X, 'complete'), 'maxclust', [2, 3])));
nk_probe_err('cluster', 'E', 'too_few_args', 1, @() cluster(linkage(pts5)));
nk_probe_err('cluster', 'E', 'bad_crit',     1, @() cluster(linkage(pts5), 'cutoff', 1.0, 'criterion', '__bad__'));

%% 7. clusterdata
nk_probe('clusterdata', 'A', 'maxclust_2',  1, @() h_comember(clusterdata(cl_X, 'Linkage', 'ward', 'MaxClust', 2)));
nk_probe('clusterdata', 'B', 'cutoff_dist', 1, @() h_comember(clusterdata(cl_X, 'Criterion', 'distance', 'Cutoff', 3.0, 'Distance', 'cityblock')));
nk_probe_err('clusterdata', 'E', 'too_few_args', 1, @() clusterdata(cl_X));
nk_probe_err('clusterdata', 'E', 'bad_linkage',  1, @() clusterdata(cl_X, 'Linkage', '__bad__', 'MaxClust', 2));

%% 8. cophenet
nk_probe('cophenet', 'A', 'c_only',     1, @() cophenet(linkage(pdist(pts5), 'average'), pdist(pts5)));
nk_probe('cophenet', 'C', 'nout2_c_d',  2, @() cophenet(linkage(pdist(pts5), 'single'), pdist(pts5)));
nk_probe_err('cophenet', 'E', 'too_few_args', 1, @() cophenet(linkage(pdist(pts5))));
nk_probe_err('cophenet', 'E', 'len_mismatch', 1, @() cophenet(linkage(pdist(pts5)), [1.0, 2.0]));

%% 9. inconsistent
nk_probe('inconsistent', 'A', 'default_d2', 1, @() inconsistent(linkage(pdist(pts5), 'average')));
nk_probe('inconsistent', 'B', 'depth_3',    1, @() inconsistent(linkage(pdist(cl_X), 'ward'), 3));
nk_probe_err('inconsistent', 'E', 'no_args',   1, @() inconsistent());
nk_probe_err('inconsistent', 'E', 'bad_tree', 1, @() inconsistent(ones(3, 2)));

%% 10. silhouette
nk_probe('silhouette', 'A', 'euclid_nout1', 1, @() silhouette(cl_X, [1; 1; 1; 1; 2; 2; 2; 2]));
nk_probe('silhouette', 'B', 'cityblock',    1, @() silhouette(cl_X, [1; 1; 1; 1; 2; 2; 2; 2], 'cityblock'));
nk_probe('silhouette', 'B', 'sqeuclidean',  1, @() silhouette(cl_X, [1; 1; 1; 1; 2; 2; 2; 2], 'sqEuclidean'));
nk_probe('silhouette', 'B', 'cosine',       1, @() silhouette(cl_Xcos, [1; 1; 1; 2; 2; 2], 'cosine'));
nk_probe_err('silhouette', 'E', 'too_few_args', 1, @() silhouette(cl_X));
nk_probe_err('silhouette', 'E', 'len_mismatch', 1, @() silhouette(cl_X, [1; 2]));

%% 11. kmeans
nk_probe('kmeans', 'A', 'start_explicit', 1, @() kmeans(cl_X, 2, 'Start', cl_C0));
nk_probe('kmeans', 'B', 'cityblock',      2, @() kmeans(cl_X, 2, 'Start', cl_C0, 'Distance', 'cityblock'));
nk_probe('kmeans', 'B', 'cosine',         2, @() kmeans(cl_Xcos, 2, 'Start', cl_Ccos, 'Distance', 'cosine'));
nk_probe('kmeans', 'C', 'nout4_full',     4, @() kmeans(cl_X, 2, 'Start', cl_C0));
nk_probe_err('kmeans', 'E', 'too_few_args', 1, @() kmeans(cl_X));
nk_probe_err('kmeans', 'E', 'k_gt_n',       1, @() kmeans(cl_X, 20));

%% 12. kmedoids
nk_probe('kmedoids', 'A', 'pam_explicit', 1, @() kmedoids(cl_X, 2, 'Start', [cl_X(1, :); cl_X(5, :)], 'Algorithm', 'pam'));
nk_probe('kmedoids', 'B', 'cityblock',    2, @() kmedoids(cl_X, 2, 'Start', [cl_X(1, :); cl_X(5, :)], 'Algorithm', 'pam', 'Distance', 'cityblock'));
nk_probe('kmedoids', 'C', 'nout5_full',   5, @() kmedoids(cl_X, 2, 'Start', [cl_X(1, :); cl_X(5, :)], 'Algorithm', 'pam'));
nk_probe_err('kmedoids', 'E', 'too_few_args', 1, @() kmedoids(cl_X));
nk_probe_err('kmedoids', 'E', 'k_gt_n',       1, @() kmedoids(cl_X, 20));

%% 13. dbscan
nk_probe('dbscan', 'A', 'eps_minpts',  1, @() dbscan(db_X, 0.5, 3));
nk_probe('dbscan', 'B', 'cityblock',   2, @() dbscan(db_X, 0.5, 3, 'Distance', 'cityblock'));
nk_probe('dbscan', 'B', 'minkowski_3', 2, @() dbscan(db_X, 0.5, 3, 'Distance', 'minkowski', 'P', 3));
nk_probe('dbscan', 'C', 'nout2_core',  2, @() dbscan(db_X, 0.5, 3));
nk_probe_err('dbscan', 'E', 'too_few_args', 1, @() dbscan(db_X, 0.5));
nk_probe_err('dbscan', 'E', 'neg_eps',      1, @() dbscan(db_X, -1.0, 3));

%% 14. knnsearch
nk_probe('knnsearch', 'A', 'k1_default', 1, @() knnsearch(pts5, [0.1, 0.1; 8.2, 7.6]));
nk_probe('knnsearch', 'B', 'k3_cityblk', 2, @() knnsearch(pts5, [0.1, 0.1; 8.2, 7.6], 'K', 3, 'Distance', 'cityblock'));
nk_probe('knnsearch', 'B', 'kdtree_m3',  2, @() knnsearch(pts5, [0.5, 0.0], 'K', 2, 'NSMethod', 'kdtree', 'Distance', 'minkowski', 'P', 3));
nk_probe('knnsearch', 'B', 'incl_ties',  2, @() knnsearch([0, 0; 2, 0; 5, 0], [1, 0], 'K', 1, 'IncludeTies', true));
nk_probe('knnsearch', 'C', 'nout2_id_d', 2, @() knnsearch(pts5, [0.1, 0.1; 8.2, 7.6], 'K', 2));
nk_probe_err('knnsearch', 'E', 'too_few_args', 1, @() knnsearch(pts5));
nk_probe_err('knnsearch', 'E', 'col_mismatch', 1, @() knnsearch(pts5, [1, 2, 3]));

%% 15. rangesearch
nk_probe('rangesearch', 'A', 'euclid_r2',  1, @() rangesearch(pts5, [0.0, 0.0; 8.5, 7.8], 2.0));
nk_probe('rangesearch', 'B', 'cityblock',  2, @() rangesearch(pts5, [0.0, 0.0; 8.5, 7.8], 2.5, 'Distance', 'cityblock'));
nk_probe('rangesearch', 'B', 'exhaustive', 2, @() rangesearch(pts5, [0.0, 0.0], 4.0, 'NSMethod', 'exhaustive'));
nk_probe('rangesearch', 'C', 'nout2_id_d', 2, @() rangesearch(pts5, [0.0, 0.0; 20.0, 20.0], 2.0));
nk_probe_err('rangesearch', 'E', 'too_few_args', 1, @() rangesearch(pts5, [0, 0]));
nk_probe_err('rangesearch', 'E', 'neg_radius',   1, @() rangesearch(pts5, [0, 0], -1.0));

%% 16. combnk
nk_probe('combnk', 'A', 'num_4_2',  1, @() combnk(1:4, 2));
nk_probe('combnk', 'A', 'num_5_3',  1, @() combnk([10, 20, 30, 40, 50], 3));
nk_probe('combnk', 'D', 'char_3_2', 1, @() combnk('abc', 2));
nk_probe('combnk', 'D', 'cell_3_2', 1, @() combnk({'p', 'q', 'r'}, 2));
nk_probe_err('combnk', 'E', 'too_few_args', 1, @() combnk(1:4));
nk_probe_err('combnk', 'E', 'mat_2d_err',   1, @() combnk(ones(2, 3), 2));

%% 17. randsample
nk_probe('randsample', 'A', 'degen_1_1',   1, @() randsample(1, 1));
nk_probe('randsample', 'A', 'perm_sorted', 1, @() sort(randsample(6, 6, false)));
nk_probe('randsample', 'B', 'degen_wt010', 1, @() randsample([10, 20, 30], 4, true, [0.0, 1.0, 0.0]));
nk_probe('randsample', 'B', 'stoch_wts',   1, @() h_chk_randsample());
nk_probe_err('randsample', 'E', 'too_few_args', 1, @() randsample(5));
nk_probe_err('randsample', 'E', 'k_gt_n_norep', 1, @() randsample(4, 6, false));

%% 18. datasample
nk_probe('datasample', 'A', 'degen_const', 1, @() datasample([7.0, 7.0, 7.0], 4));
nk_probe('datasample', 'A', 'norep_rows',  1, @() sortrows(datasample(pts5, 5, 1, 'Replace', false)));
nk_probe('datasample', 'B', 'degen_wt001', 1, @() datasample([10; 20; 30], 4, 'Weights', [0.0, 0.0, 1.0]));
nk_probe('datasample', 'C', 'nout2_y_idx', 1, @() h_chk_datasample(pts5));
nk_probe_err('datasample', 'E', 'too_few_args', 1, @() datasample(pts5));
nk_probe_err('datasample', 'E', 'k_gt_n_norep', 1, @() datasample(1:4, 6, 'Replace', false));

%% 19. lhsdesign
nk_probe('lhsdesign', 'A', 'smooth_off_1d', 1, @() sort(lhsdesign(5, 1, 'smooth', 'off')));
nk_probe('lhsdesign', 'B', 'strata_inv',    1, @() h_chk_lhs(8, 3, {}));
nk_probe('lhsdesign', 'B', 'crit_corr',     1, @() h_chk_lhs(6, 2, {'criterion', 'correlation', 'iterations', 5}));
nk_probe('lhsdesign', 'B', 'smooth_off_3d', 1, @() h_chk_lhs_nosmooth(6, 3));
nk_probe_err('lhsdesign', 'E', 'too_few_args', 1, @() lhsdesign(5));
nk_probe_err('lhsdesign', 'E', 'bad_crit',     1, @() lhsdesign(5, 2, 'criterion', '__bad__'));

%% 20. lhsnorm
nk_probe('lhsnorm', 'A', 'degen_sig0', 1, @() lhsnorm([2.5, -1.5], zeros(2, 2), 4));
nk_probe('lhsnorm', 'B', 'stoch_2d',   1, @() h_chk_lhsnorm([1.0, -2.0], [1.5, 0.4; 0.4, 0.8], 2000, 'on'));
nk_probe('lhsnorm', 'B', 'smooth_off', 1, @() h_chk_lhsnorm([1.0, -2.0], [1.5, 0.4; 0.4, 0.8], 2000, 'off'));
nk_probe_err('lhsnorm', 'E', 'too_few_args', 1, @() lhsnorm([0, 0], eye(2)));
nk_probe_err('lhsnorm', 'E', 'not_sym_psd',  1, @() lhsnorm([0, 0], [1, 2; 2, 1], 10));

%% 21. haltonset
nk_probe('haltonset', 'A', 'obj_2d',      1, @() haltonset(2));
nk_probe('haltonset', 'A', 'unbox_2d',    1, @() h_halton_unbox(2, {}, 6));
nk_probe('haltonset', 'B', 'skip_leap',   1, @() h_halton_unbox(3, {'Skip', 5, 'Leap', 2}, 5));
nk_probe('haltonset', 'B', 'rr2_scrambl', 1, @() h_halton_rr2(2, 6));
nk_probe_err('haltonset', 'E', 'neg_dim',  1, @() haltonset(-2));
nk_probe_err('haltonset', 'E', 'zero_dim', 1, @() haltonset(0));

%% Local deterministic & structural invariant helpers
function M = h_comember(T)
    M = logical(T == T');
end

function out = h_chk_randsample()
    rng(42, 'twister');
    s = randsample([10, 20, 30], 2500, true, [0.2, 0.3, 0.5]);
    p1 = mean(s == 10);
    p2 = mean(s == 20);
    p3 = mean(s == 30);
    ok = isequal(size(s), [1, 2500]) && abs(p1 - 0.2) < 0.04 && abs(p2 - 0.3) < 0.04 && abs(p3 - 0.5) < 0.04;
    out = {class(s), size(s), ok};
end

function out = h_chk_datasample(X)
    rng(42, 'twister');
    [Y, idx] = datasample(X, 12, 1);
    ok = isequal(size(Y), [12, size(X, 2)]) && isvector(idx) && numel(idx) == 12 && isequal(Y, X(idx, :));
    out = {size(Y), size(idx), ok};
end

function out = h_chk_lhs(n, p, nv)
    rng(42, 'twister');
    X = lhsdesign(n, p, nv{:});
    strata_ok = all(X(:) > 0 & X(:) < 1) && isequal(size(X), [n, p]);
    for j = 1:p
        if ~isequal(sort(ceil(n * X(:, j))), (1:n)')
            strata_ok = false;
        end
    end
    out = {class(X), size(X), strata_ok};
end

function out = h_chk_lhs_nosmooth(n, p)
    rng(42, 'twister');
    X = lhsdesign(n, p, 'smooth', 'off');
    grid = ((1:n)' - 0.5) / n;
    ok = isequal(size(X), [n, p]);
    for j = 1:p
        if max(abs(sort(X(:, j)) - grid)) > 1e-12
            ok = false;
        end
    end
    out = {size(X), ok};
end

function out = h_chk_lhsnorm(mu, Sig, n, flag)
    rng(42, 'twister');
    X = lhsnorm(mu, Sig, n, flag);
    m_err = max(abs(mean(X, 1) - mu));
    c_err = max(max(abs(cov(X) - Sig)));
    ok = isequal(size(X), [n, numel(mu)]) && m_err < 0.05 && c_err < 0.1;
    out = {class(X), size(X), ok};
end

function out = h_halton_unbox(d, nv, npts)
    p = haltonset(d, nv{:});
    pts = net(p, npts);
    out = {p.Dimensions, p.Skip, p.Leap, pts};
end

function out = h_halton_rr2(d, npts)
    p = scramble(haltonset(d), 'RR2');
    pts = net(p, npts);
    ok = isequal(size(pts), [npts, d]) && all(pts(:) >= 0 & pts(:) < 1) && isequal(pts(1, :), zeros(1, d));
    out = {size(pts), ok, pts};
end
