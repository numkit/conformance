% @bench: true
% @tol: 1e-9
% @tags: core-workflow, sparse, pagerank, sort, eig, laplacian
% Pure Core MATLAB workflow: sparse PageRank power iteration on a deterministic
% multi-community directed graph plus normalized Laplacian spectral gap (Fiedler eigenvalue).

n = 80;
damping = 0.85;

src = [];
dst = [];
for u = 1:n
    v1 = mod(u, n) + 1;
    v2 = mod(u + 3, n) + 1;
    src = [src, u, u]; %#ok<AGROW>
    dst = [dst, v1, v2]; %#ok<AGROW>
    if mod(u, 4) == 0
        hub = mod(u / 4 - 1, 5) + 1;
        src = [src, u]; %#ok<AGROW>
        dst = [dst, hub]; %#ok<AGROW>
    end
end

A = sparse(dst, src, ones(1, numel(src)), n, n);
A = spones(A);
deg = full(sum(A, 1));
P = A * spdiags((1.0 ./ deg)', 0, n, n);

r = ones(n, 1) / n;
teleport = (1.0 - damping) / n;
iters = 0;
for it = 1:200
    r_next = damping * (P * r) + teleport;
    iters = it;
    if norm(r_next - r, 1) < 1e-12
        r = r_next;
        break;
    end
    r = r_next;
end

[top_scores, top_idx] = sort(r, 'descend');

W = spones(A + A');
W = W - spdiags(diag(W), 0, n, n);
d_sym = full(sum(W, 2));
D_is = spdiags(1.0 ./ sqrt(d_sym), 0, n, n);
L_sym = full(speye(n) - D_is * W * D_is);
L_sym = 0.5 * (L_sym + L_sym');
ev = sort(real(eig(L_sym)));

out_pr_iters = iters;
out_pr_sum = sum(r);
out_top5_idx = top_idx(1:5)';
out_top5_scores = top_scores(1:5)';
out_zero_eig = abs(ev(1));
out_fiedler_eig = ev(2);
