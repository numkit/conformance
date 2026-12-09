% @tags: vm-fastpath, fusion, ewise, transpose, complex, single, nan, inf
% White-box boundary for FUSE_EWISE and CALL_TRANSPOSED_TRY:
% complex conjugate transpose `'` vs non-conjugate `.'` in fused GEMM calls,
% chained elementwise + broadcast expressions, IEEE NaN/Inf/-0.0 propagation,
% and single-precision preservation compared against unfused temporaries.

% 1) CALL_TRANSPOSED_TRY: complex `(A * B')'` vs `(A * B.').'` and `A' * C'` vs `A.' * C.'`:
A = [1 + 2i, -3 + 1i, 0.5 - 1.5i, 2 + 0i;
     0 - 1i,  4 + 2i, -1 + 3i,    1 - 2i;
     2 + 1i,  1 - 0.5i, 3 + 0.25i, -2 + 1i];
B = [2 - 1i,  0.5 + 2i, -1 + 1i,  3 - 0.5i;
    -1 + 3i,  2 + 0i,    1.5 - 2i, 0.5 + 1i];
C = reshape((1:12) * 0.5, 4, 3) + 1i * reshape((12:-1:1) * 0.25, 4, 3);

fused_conj_ab = (A * B')';
t_bh = B';
t_ab_h = A * t_bh;
ref_conj_ab = t_ab_h';

fused_tran_ab = (A * B.').';
t_bt = B.';
t_ab_t = A * t_bt;
ref_tran_ab = t_ab_t.';

fused_hh = A' * C';
t_ah = A';
t_ch = C';
ref_hh = t_ah * t_ch;

fused_tt = A.' * C.';
t_at = A.';
t_ct = C.';
ref_tt = t_at * t_ct;

out_conj_ab      = fused_conj_ab;
out_tran_ab      = fused_tran_ab;
out_conj_ab_diff = max(abs(fused_conj_ab(:) - ref_conj_ab(:)));
out_tran_ab_diff = max(abs(fused_tran_ab(:) - ref_tran_ab(:)));
out_hh_diff      = max(abs(fused_hh(:) - ref_hh(:)));
out_tt_diff      = max(abs(fused_tt(:) - ref_tt(:)));

% 2) FUSE_EWISE: trig identity and 2D broadcasting `(u + 2 * v) ./ (1 + abs(u))`:
x = linspace(-2.5, 2.5, 13);
trig_fused = sin(x).^2 + cos(x).^2;
t_s = sin(x);
t_c = cos(x);
t_s2 = t_s .^ 2;
t_c2 = t_c .^ 2;
trig_ref = t_s2 + t_c2;

out_trig_vals = trig_fused;
out_trig_diff = max(abs(trig_fused - trig_ref));

u = [-3.0; -0.5; 0.0; 2.25];
v = [-1.5, -0.25, 0.5, 1.75, 4.0];
bcast_fused = (u + 2 * v) ./ (1 + abs(u));
t_2v  = 2 * v;
t_num = u + t_2v;
t_au  = abs(u);
t_den = 1 + t_au;
bcast_ref = t_num ./ t_den;

out_bcast_vals = bcast_fused;
out_bcast_diff = max(abs(bcast_fused(:) - bcast_ref(:)));

% 3) IEEE-754 NaN / Inf / -Inf / -0.0 inside fused elementwise chain:
sp = [-Inf, -2.0, -0.0, 0.0, 2.0, Inf, NaN];
sp_fused = (sp .* 2 + 1) ./ (abs(sp) + 1);
t_sp1 = sp .* 2;
t_sp2 = t_sp1 + 1;
t_sp3 = abs(sp);
t_sp4 = t_sp3 + 1;
sp_ref = t_sp2 ./ t_sp4;

out_special_vals      = sp_fused;
out_special_nan_match = isequal(isnan(sp_fused), isnan(sp_ref));

% 4) Single-precision fused expression + single transposed GEMM:
su = single([1.25; -2.5; 0.5]);
sv = single([0.5, -1.5, 3.0, 2.25]);
sf_fused = (su .* sv - single(0.75)) ./ (single(1) + abs(su));
ts1 = su .* sv;
ts2 = ts1 - single(0.75);
ts3 = single(1) + abs(su);
sf_ref = ts2 ./ ts3;

SA = single([1, 2, 3; 4, 5, 6]);
SB = single([2, -1, 0.5; 1, 3, -2]);
sg_fused = SA * SB';
t_sbh = SB';
sg_ref = SA * t_sbh;

out_single_ewise_cls  = isa(sf_fused, 'single');
out_single_ewise_vals = sf_fused;
out_single_ewise_diff = double(max(abs(sf_fused(:) - sf_ref(:))));
out_single_gemm_cls   = isa(sg_fused, 'single');
out_single_gemm_diff  = double(max(abs(sg_fused(:) - sg_ref(:))));
