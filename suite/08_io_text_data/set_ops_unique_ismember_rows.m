% SPDX-License-Identifier: 0BSD
% @expect: ok
% @tags: unique, ismember, intersect, union, setdiff, setxor, set-ops

% Column vector unique and index reconstruction invariants
vc = [30; 10; 20; 10; 30; 20];
[Cc, iac, icc] = unique(vc);
out_col_C = Cc;
out_col_ia = iac;
out_col_ic = icc;
out_col_inv_ia = isequal(Cc, vc(iac));
out_col_inv_ic = isequal(vc(:), Cc(icc(:)));

% Row vector unique ('sorted' default vs 'stable') and ia/ic column orientation
vr = [30, 10, 20, 10, 30, 20];
[Cr, iar, icr] = unique(vr);
[Crs, iars, icrs] = unique(vr, 'stable');
out_row_C = Cr;
out_row_ia = iar;
out_row_ic = icr;
out_stable_C = Crs;
out_stable_ia = iars;
out_stable_ic = icrs;
out_row_inv_ia = isequal(Cr, vr(iar));
out_row_inv_ic = isequal(vr, Cr(icr));
out_stable_inv_ia = isequal(Crs, vr(iars));
out_stable_inv_ic = isequal(vr, Crs(icrs));

% Row-wise unique on 2D matrix
M = [2, 1; 1, 3; 2, 1; 1, 2; 1, 3];
[Mu, ia_m, ic_m] = unique(M, 'rows');
out_urows_C = Mu;
out_urows_ia = ia_m;
out_urows_ic = ic_m;
out_urows_recon = isequal(M, Mu(ic_m, :));

% Element-wise and row-wise ismember (lowest matching index in B)
A = [5, 2, 8, 2, 1];
B = [2, 4, 2, 5, 9];
[out_ism_tf, out_ism_loc] = ismember(A, B);
[out_ism_rows_tf, out_ism_rows_loc] = ismember([1, 3; 9, 9; 2, 1], M, 'rows');

% Binary set operations with index outputs
S1 = [4, 1, 3, 1, 7];
S2 = [3, 5, 4, 2, 3];
[out_inter_c, out_inter_ia, out_inter_ib] = intersect(S1, S2);
out_inter_stable = intersect(S1, S2, 'stable');
[out_union_c, out_union_ia, out_union_ib] = union(S1, S2);
[out_diff_c, out_diff_ia] = setdiff(S1, S2);
[out_xor_c, out_xor_ia, out_xor_ib] = setxor(S1, S2);
out_inter_rows = intersect([2, 1; 9, 9; 1, 3], M, 'rows');
