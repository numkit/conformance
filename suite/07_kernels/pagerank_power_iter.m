% @bench: true
% @tol: 1e-11
% @tags: kernel, pagerank, sparse, power-iteration
% Deterministic sparse PageRank power-iteration kernel on a directed ring+hubs graph.

n = 300;
damping = 0.85;

% Build deterministic directed graph edges (ring + modular shortcuts + hub links):
src = [];
dst = [];
for u = 1:n
    v1 = mod(u, n) + 1;
    v2 = mod(u * 7 + 3, n) + 1;
    src = [src, u, u]; %#ok<AGROW>
    dst = [dst, v1, v2]; %#ok<AGROW>
    if mod(u, 5) == 0
        hub = mod(u / 5, 6) + 1;
        src = [src, u]; %#ok<AGROW>
        dst = [dst, hub]; %#ok<AGROW>
    end
end

A = sparse(dst, src, ones(1, numel(src)), n, n);
A = spones(A); % deduplicate parallel edges
deg = full(sum(A, 1));
P = A * spdiags((1 ./ deg)', 0, n, n);

r = ones(n, 1) / n;
teleport = (1 - damping) / n;
iters = 0;
for it = 1:200
    r_next = damping * (P * r) + teleport;
    iters = it;
    if norm(r_next - r, 1) < 1e-13
        r = r_next;
        break;
    end
    r = r_next;
end

out_iters = iters;
out_prob_sum = sum(r);
out_top6 = r(1:6)';
