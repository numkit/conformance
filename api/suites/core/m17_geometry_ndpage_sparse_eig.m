% Clean-room (0BSD) 5-Axis API probes: Page-wise linear algebra, bsxfun,
% sparse eigensolvers (eigs/svds), N-D interpolation, geometry & metrics.

F = nk_api_fixtures();

% ── bsxfun ───────────────────────────────────────────────────────────────
nk_probe('bsxfun', 'A', 'plus_col_row',     1, @() bsxfun(@plus, [1; 2; 3], [10, 20, 30, 40]));
nk_probe('bsxfun', 'A', 'times_mat_row',    1, @() bsxfun(@times, F.mat, [1, 2, 3, 4]));
nk_probe('bsxfun', 'A', 'minus_mat_col',    1, @() bsxfun(@minus, F.mat, [1; 2; 3]));
nk_probe('bsxfun', 'A', 'nd3_broadcast',    1, @() bsxfun(@hypot, reshape(1:6, 2, 3, 1), reshape(1:4, 1, 1, 4)));
nk_probe('bsxfun', 'B', 'anon_fn_handle',   1, @() bsxfun(@(a, b) a.^2 + 2*b, [1; 2], [3, 4, 5]));
nk_probe('bsxfun', 'D', 'single_pres',      1, @() bsxfun(@plus, single([1; 2]), single([3, 4])));
nk_probe('bsxfun', 'D', 'logical_eq',       1, @() bsxfun(@eq, [1; 2; 3], [2, 3]));
nk_probe('bsxfun', 'D', 'empty_0x3',        1, @() bsxfun(@plus, zeros(0, 3), [1, 2, 3]));
nk_probe_err('bsxfun', 'E', 'err_incompat', 1, @() bsxfun(@plus, ones(2, 3), ones(4, 3)));
nk_probe_err('bsxfun', 'E', 'err_not_fh',   1, @() bsxfun('plus', [1; 2], [3, 4]));
nk_probe_err('bsxfun', 'E', 'err_nout2',    2, @() bsxfun(@plus, 1, 2));

% ── pagemtimes / pagemldivide / pageinv ──────────────────────────────────
P1 = reshape(1:12, 2, 3, 2);
P2 = reshape(1:12, 3, 2, 2);
PS = cat(3, [4, 1; 1, 3], [5, -1; 2, 4]);
nk_probe('pagemtimes', 'A', 'basic_3d',       1, @() pagemtimes(P1, P2));
nk_probe('pagemtimes', 'B', 'trans_first',    1, @() pagemtimes(P2, 'transpose', P2, 'none'));
nk_probe('pagemtimes', 'B', 'none_trans',     1, @() pagemtimes(P1, 'none', P1, 'transpose'));
nk_probe('pagemtimes', 'B', 'ctrans_cplx',    1, @() pagemtimes(P1 + 1i, 'ctranspose', P1 + 1i, 'none'));
nk_probe('pagemtimes', 'B', 'str_flags',      1, @() pagemtimes(P1, "NONE", P1, "TRANSPOSE"));
nk_probe('pagemtimes', 'D', 'broadcast_page', 1, @() pagemtimes(P1, [1, 0; 0, 1; 1, -1]));
nk_probe('pagemtimes', 'D', 'single_in',      1, @() pagemtimes(single(P1), single(P2)));
nk_probe_err('pagemtimes', 'E', 'err_inner',  1, @() pagemtimes(P1, P1));
nk_probe_err('pagemtimes', 'E', 'err_badflg', 1, @() pagemtimes(P1, '__bad__', P2, 'none'));

nk_probe('pagemldivide', 'A', 'solve_3d',     1, @() pagemldivide(PS, reshape([1, 2, 3, 4], 2, 1, 2)));
nk_probe_err('pagemldivide', 'E', 'err_dim',  1, @() pagemldivide(PS, ones(3, 1, 2)));

nk_probe('pageinv', 'A', 'inv_3d',            1, @() pageinv(PS));
nk_probe_err('pageinv', 'E', 'err_nonsq',     1, @() pageinv(P1));

% ── nnz / nonzeros / hadamard ────────────────────────────────────────────
nk_probe('nnz', 'A', 'dense_mat',      1, @() nnz([0, 2, 0; -1, 0, 3]));
nk_probe('nnz', 'D', 'sparse_mat',     1, @() nnz(F.sp));
nk_probe('nnz', 'D', 'logical_mat',    1, @() nnz(F.log_mat));
nk_probe('nnz', 'D', 'empty_03',       1, @() nnz(F.e03));
nk_probe_err('nnz', 'E', 'err_0args',  1, @() nnz());
nk_probe_err('nnz', 'E', 'err_nout2',  2, @() nnz(F.sp));

nk_probe('nonzeros', 'A', 'dense_col',     1, @() nonzeros([0, 4; -2, 0]));
nk_probe('nonzeros', 'D', 'sparse_in',     1, @() nonzeros(F.sp));
nk_probe('nonzeros', 'D', 'cplx_in',       1, @() nonzeros([0, 1+2i, 0]));
nk_probe('nonzeros', 'D', 'empty_in',      1, @() nonzeros(F.e03));
nk_probe_err('nonzeros', 'E', 'err_2args', 1, @() nonzeros(F.sp, 1));

nk_probe('hadamard', 'A', 'n4',            1, @() hadamard(4));
nk_probe('hadamard', 'B', 'n4_single',     1, @() hadamard(4, 'single'));
nk_probe('hadamard', 'B', 'n4_int8_str',   1, @() hadamard(4, "int8"));
nk_probe_err('hadamard', 'E', 'err_n3',    1, @() hadamard(3));

% ── eigs & svds (canonical sorted values & convergence flag) ─────────────
S_eig = spdiags([ones(10,1), (1:10)' + 5, ones(10,1)], -1:1, 10, 10);
S_eig = 0.5 * (S_eig + S_eig');
nk_probe('eigs', 'A', 'top3_default',   1, @() sort(eigs(S_eig, 3)), 1e-8);
nk_probe('eigs', 'B', 'largestabs',     1, @() sort(eigs(S_eig, 2, 'largestabs')), 1e-8);
nk_probe('eigs', 'B', 'smallestabs',    1, @() sort(eigs(S_eig, 2, 'smallestabs')), 1e-8);
nk_probe('eigs', 'B', 'sigma_shift',    1, @() sort(eigs(S_eig, 2, 7.2)), 1e-8);
nk_probe('eigs', 'C', 'nout3_res_flag', 2, @() h_eigs_check(S_eig, 3), 1e-8);
nk_probe_err('eigs', 'E', 'err_nonsq',  1, @() eigs(sparse(ones(3, 4)), 2));

nk_probe('svds', 'A', 'top2_default',   1, @() sort(svds(S_eig, 2), 'descend'), 1e-8);
nk_probe('svds', 'B', 'smallest',       1, @() sort(svds(S_eig, 2, 'smallest')), 1e-8);
nk_probe('svds', 'C', 'nout4_res_flag', 2, @() h_svds_check(S_eig, 2), 1e-8);
nk_probe_err('svds', 'E', 'err_badflg', 1, @() svds(S_eig, 2, '__bad__'));

% ── randperm (invariant probes) ──────────────────────────────────────────
nk_probe('randperm', 'A', 'full_perm_sort', 1, @() sort(randperm(8)));
nk_probe('randperm', 'A', 'k_subset_info',  1, @() [numel(unique(randperm(10, 4))), all(randperm(10, 4) >= 1 & randperm(10, 4) <= 10)]);
nk_probe('randperm', 'D', 'n0_empty',       1, @() randperm(0));
nk_probe_err('randperm', 'E', 'err_k_gt_n', 1, @() randperm(4, 6));
nk_probe_err('randperm', 'E', 'err_nonint', 1, @() randperm(2.5));

% ── interp3 / interpn / griddata / filter2 ───────────────────────────────
[X3, Y3, Z3] = ndgrid(1:3, 1:3, 1:3);
V3 = 2*X3 + 3*Y3 - Z3;
nk_probe('interpn', 'A', 'linear_3d',      1, @() interpn(X3, Y3, Z3, V3, 1.5, 2.5, 1.5));
nk_probe('interpn', 'B', 'nearest_3d',     1, @() interpn(X3, Y3, Z3, V3, 1.4, 2.6, 1.2, 'nearest'));
nk_probe('interpn', 'B', 'spline_3d_str',  1, @() interpn(X3, Y3, Z3, V3, 1.5, 2.0, 2.5, "spline"), 1e-9);
nk_probe('interpn', 'B', 'extrapval_oob',  1, @() interpn(X3, Y3, Z3, V3, 9.0, 1.0, 1.0, 'linear', -99));
nk_probe_err('interpn', 'E', 'err_badm',   1, @() interpn(X3, Y3, Z3, V3, 1.5, 1.5, 1.5, '__bad__'));

[Xm, Ym, Zm] = meshgrid(1:3, 1:3, 1:3);
Vm = Xm - 2*Ym + 4*Zm;
nk_probe('interp3', 'A', 'linear_mesh',    1, @() interp3(Xm, Ym, Zm, Vm, 1.5, 2.5, 1.5));
nk_probe('interp3', 'B', 'nearest_mesh',   1, @() interp3(Xm, Ym, Zm, Vm, 1.2, 2.8, 1.9, 'nearest'));

gx = [0; 1; 0; 1; 0.5];
gy = [0; 0; 1; 1; 0.5];
gv = 2*gx + 5*gy + 1;
nk_probe('griddata', 'A', 'linear_exact',  1, @() griddata(gx, gy, gv, [0.25, 0.75], [0.25, 0.5], 'linear'), 1e-9);
nk_probe('griddata', 'B', 'nearest_pts',   1, @() griddata(gx, gy, gv, 0.49, 0.51, 'nearest'));
nk_probe_err('griddata', 'E', 'err_len_mismatch', 1, @() griddata([0; 1], [0], [1; 2], 0.5, 0.5));

H2 = [1, 2; -1, 0.5];
nk_probe('filter2', 'A', 'same_default',   1, @() filter2(H2, F.mat));
nk_probe('filter2', 'B', 'valid_shape',    1, @() filter2(H2, F.mat, 'valid'));
nk_probe('filter2', 'B', 'full_shape_str', 1, @() filter2(H2, F.mat, "FULL"));
nk_probe_err('filter2', 'E', 'err_flag',   1, @() filter2(H2, F.mat, '__bad__'));

% ── Computational Geometry: inpolygon, polyarea, convhull, rectint ───────
px = [0, 4, 4, 0, 0];
py = [0, 0, 3, 3, 0];
qx = [2, 4, -1];
qy = [1.5, 2, 1];
nk_probe('inpolygon', 'A', 'in_1out',        1, @() inpolygon(qx, qy, px, py));
nk_probe('inpolygon', 'C', 'in_on_2out',     2, @() inpolygon(qx, qy, px, py));
nk_probe_err('inpolygon', 'E', 'err_3args',  1, @() inpolygon(qx, qy, px));

nk_probe('polyarea', 'A', 'rect_area',       1, @() polyarea([0, 4, 4, 0], [0, 0, 3, 3]));
nk_probe('polyarea', 'A', 'mat_dim2',        1, @() polyarea([0, 2, 0; 0, 4, 0], [0, 0, 3; 0, 0, 5], 2));
nk_probe_err('polyarea', 'E', 'err_mismatch',1, @() polyarea([0, 1, 0], [0, 1]));

chx = [0; 2; 2; 0; 1; 0.5];
chy = [0; 0; 3; 3; 1.5; 1];
nk_probe('convhull', 'A', 'hull_idx_1out',   1, @() numel(convhull(chx, chy)));
nk_probe('convhull', 'C', 'hull_area_2out',  2, @() h_convhull_2out(chx, chy));
nk_probe_err('convhull', 'E', 'err_collin',  1, @() convhull([0; 1; 2], [0; 1; 2]));

nk_probe('rectint', 'A', 'pair_overlap',     1, @() rectint([0, 0, 4, 3; 2, 1, 4, 3], [1, 1, 2, 2; 10, 10, 1, 1]));
nk_probe_err('rectint', 'E', 'err_badcols',  1, @() rectint([0, 0, 4], [1, 1, 2, 2]));

% ── Error metrics: rmse ──────────────────────────────────────────────────
nk_probe('rmse', 'A', 'vec_default',         1, @() rmse([2, 4, 6], [1, 4, 3]));
nk_probe('rmse', 'A', 'mat_dim2',            1, @() rmse(F.mat, F.mat2, 2));
nk_probe('rmse', 'A', 'mat_all',             1, @() rmse(F.mat, F.mat2, 'all'));
nk_probe('rmse', 'B', 'nan_omit',            1, @() rmse([1, NaN, 4], [2, 5, 1], 'omitnan'));
nk_probe_err('rmse', 'E', 'err_size',        1, @() rmse([1, 2], [1, 2, 3]));

% ── Local helpers ────────────────────────────────────────────────────────
function [vals, ok] = h_eigs_check(A, k)
    [V, D, flg] = eigs(A, k);
    vals = sort(diag(D));
    ok = (flg == 0) && (norm(A * V - V * D, 'fro') / norm(A, 'fro') < 1e-8);
end

function [vals, ok] = h_svds_check(A, k)
    [U, S, V, flg] = svds(A, k);
    vals = sort(diag(S), 'descend');
    ok = (flg == 0) && (norm(A * V - U * S, 'fro') / norm(A, 'fro') < 1e-8);
end

function [n_idx, area] = h_convhull_2out(x, y)
    [k, area] = convhull(x, y);
    n_idx = numel(k);
end
