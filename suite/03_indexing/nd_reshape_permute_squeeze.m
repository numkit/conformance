% @tags: reshape, permute, ipermute, squeeze, shiftdim, pagetranspose, rot90
% ND shape transforms: reshape with [], permute/ipermute on 3D & 4D,
% squeeze 2D row-vector preservation vs 3D singleton collapse, shiftdim,
% rot90/fliplr/flipud, and pagetranspose.

% 1) reshape with [] inferred dimension + mismatch error:
base = 1:24;
R3 = reshape(base, 3, [], 2);      % 3x4x2
R2 = reshape(R3, [], 6);           % 4x6
out_reshape_3d_sz = size(R3);
out_reshape_2d    = R2;

try
    bad_r = reshape(1:10, 3, 4); %#ok<NASGU>
    out_err_reshape = false;
catch
    out_err_reshape = true;
end

% 2) permute and ipermute on 3D & 4D arrays:
P3 = permute(R3, [3, 1, 2]);       % 2x3x4
B3 = ipermute(P3, [3, 1, 2]);
out_perm3_sz        = size(P3);
out_perm3_vals      = reshape(P3, 1, []);
out_iperm3_roundtrip = isequal(B3, R3);

T4 = reshape(1:24, 2, 1, 3, 4);
P4 = permute(T4, [4, 3, 1, 2]);    % trailing singleton dim 4 dropped -> 4x3x2
B4 = ipermute(P4, [4, 3, 1, 2]);
out_perm4_sz         = size(P4);
out_iperm4_roundtrip = isequal(B4, T4);

% Widening a 2D vector into 3D via permute:
P_wide = permute([10, 20, 30], [3, 1, 2]); % 1x1x3
out_perm_wide_sz = size(P_wide);

% 3) Classic MATLAB squeeze rule: 2D 1xN stays 1xN, whereas 3D 1x1xN becomes Nx1!
sq_row2d = squeeze(ones(1, 5));
sq_col2d = squeeze(ones(5, 1));
sq_3dvec = squeeze(reshape(1:5, 1, 1, 5));
sq_4dmat = squeeze(reshape(1:12, 1, 3, 1, 4));
sq_scal  = squeeze(reshape(42, 1, 1, 1));

out_squeeze_row2d_sz = size(sq_row2d);  % [1, 5] - NOT transposed!
out_squeeze_col2d_sz = size(sq_col2d);  % [5, 1]
out_squeeze_3dvec_sz = size(sq_3dvec);  % [5, 1] - column vector!
out_squeeze_4dmat    = sq_4dmat;        % 3x4
out_squeeze_scalar   = sq_scal;

% 4) shiftdim: strip leading singletons, positive circular shift, negative prepend:
[sd_strip, nshifts] = shiftdim(reshape(1:6, 1, 1, 3, 2));
sd_left  = shiftdim(reshape(1:6, 2, 3), 1);   % 3x2
sd_right = shiftdim(reshape(1:6, 2, 3), -2);  % 1x1x2x3

out_shiftdim_strip_sz = [size(sd_strip), nshifts];
out_shiftdim_left     = sd_left;
out_shiftdim_right_sz = size(sd_right);

% 5) rot90, fliplr, flipud, and pagetranspose:
M = reshape(1:6, 2, 3);
out_rot90_1  = rot90(M);
out_rot90_2  = rot90(M, 2);
out_rot90_m1 = rot90(M, -1);
out_fliplr   = fliplr(M);
out_flipud   = flipud(M);

PT = pagetranspose(reshape(1:12, 2, 3, 2)); % 3x2x2
out_pagetranspose_sz   = size(PT);
out_pagetranspose_p1   = PT(:, :, 1);
out_pagetranspose_p2   = PT(:, :, 2);
