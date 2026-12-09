% SPDX-License-Identifier: 0BSD
% MATLAB R2025b 5-Axis API Conformance Suite — Core 06: Sort, Diff, Conv, FFT, Group & Moving
% Axes: A (overloads/dims), B (flags/string/NV), C (multi-nargout), D (polymorphism), E (negative errors)

F = nk_api_fixtures();

%% 1. sort
nk_probe('sort', 'A', 'default_mat',  1, @() sort(F.mat));
nk_probe('sort', 'A', 'dim2',         1, @() sort(F.mat, 2));
nk_probe('sort', 'B', 'descend_row',  1, @() sort(F.row, 'descend'));
nk_probe('sort', 'B', 'dim2_descend', 1, @() sort(F.mat, 2, "DESCEND"));
nk_probe('sort', 'B', 'miss_first',   1, @() sort(F.nan_row, 'MissingPlacement', 'first'));
nk_probe('sort', 'B', 'cmp_abs_nv',   1, @() sort([-5.0, 2.0, -1.0, 4.0], ComparisonMethod="abs"));
nk_probe('sort', 'C', 'nout2_ties',   2, @() sort([3.0, 1.0, 3.0, 2.0, 1.0]));
nk_probe('sort', 'C', 'nout2_dim2',   2, @() sort(F.mat, 2, 'descend'));
nk_probe('sort', 'D', 'single_pres',  1, @() sort(F.sng_row));
nk_probe('sort', 'D', 'complex_row',  1, @() sort(F.cplx_row));
nk_probe('sort', 'D', 'str_arr',      1, @() sort(F.str_arr));
nk_probe('sort', 'D', 'empty_0x3',    1, @() sort(F.e03));
nk_probe_err('sort', 'E', 'no_args',       1, @() sort());
nk_probe_err('sort', 'E', 'bad_dim0',      1, @() sort(F.mat, 0));
nk_probe_err('sort', 'E', 'bad_dir',       1, @() sort(F.row, '__bad__'));
nk_probe_err('sort', 'E', 'too_many_outs', 3, @() sort(F.row));
nk_probe_err('sort', 'E', 'dangling_nv',   1, @() sort(F.row, 'ComparisonMethod'));

%% 2. sortrows
nk_probe('sortrows', 'A', 'default_mat',   1, @() sortrows([3, 2; 1, 4; 1, 2; 3, 1]));
nk_probe('sortrows', 'A', 'signed_cols',   1, @() sortrows([3, 2; 1, 2; 1, 4; 3, 1], [1, -2]));
nk_probe('sortrows', 'B', 'cell_dirs',     1, @() sortrows([3, 2; 1, 2; 1, 4; 3, 1], [1, 2], {'ascend', 'descend'}));
nk_probe('sortrows', 'B', 'miss_first_nv', 1, @() sortrows(F.nan_mat, 1, MissingPlacement="first"));
nk_probe('sortrows', 'B', 'cmp_abs_nv',    1, @() sortrows([-4, 1; 2, 3; -1, 5], 1, 'ComparisonMethod', 'abs'));
nk_probe('sortrows', 'C', 'nout2_idx',     2, @() sortrows([3, 2; 1, 4; 1, 2], [1, -2]));
nk_probe('sortrows', 'D', 'chr2d',         1, @() sortrows(['delta'; 'alpha'; 'bravo']));
nk_probe('sortrows', 'D', 'str_arr',       1, @() sortrows(F.str_arr));
nk_probe_err('sortrows', 'E', 'no_args',    1, @() sortrows());
nk_probe_err('sortrows', 'E', 'col_zero',   1, @() sortrows(F.mat, 0));
nk_probe_err('sortrows', 'E', 'col_oob',    1, @() sortrows(F.mat, 99));

%% 3. issorted
nk_probe('issorted', 'A', 'default_vec',  1, @() issorted([1, 2, 2, 5]));
nk_probe('issorted', 'A', 'mat_dim2',     1, @() issorted([1, 3, 5; 2, 2, 4], 2));
nk_probe('issorted', 'B', 'descend',      1, @() issorted([5, 3, 3, 1], 'descend'));
nk_probe('issorted', 'B', 'strictascend', 1, @() issorted([1, 2, 2, 5], 'strictascend'));
nk_probe('issorted', 'B', 'monotonic',    1, @() issorted([5, 4, 4, 1], "monotonic"));
nk_probe('issorted', 'B', 'rows_legacy',  1, @() issorted([1, 4; 1, 5; 2, 1], 'rows'));
nk_probe('issorted', 'B', 'miss_first',   1, @() issorted([NaN, 1, 3], MissingPlacement="first"));
nk_probe('issorted', 'D', 'empty_0x0',    1, @() issorted(F.e00));
nk_probe_err('issorted', 'E', 'no_args',  1, @() issorted());
nk_probe_err('issorted', 'E', 'bad_dim0', 1, @() issorted(F.mat, 0));
nk_probe_err('issorted', 'E', 'bad_flag', 1, @() issorted(F.row, '__bad__'));

%% 4. issortedrows
nk_probe('issortedrows', 'A', 'default_mat',  1, @() issortedrows([1, 2; 1, 5; 3, 1]));
nk_probe('issortedrows', 'A', 'signed_cols',  1, @() issortedrows([1, 5; 1, 2; 3, 4], [1, -2]));
nk_probe('issortedrows', 'B', 'cell_dirs',    1, @() issortedrows([1, 5; 1, 2; 3, 4], [1, 2], {'ascend', 'descend'}));
nk_probe('issortedrows', 'B', 'strictascend', 1, @() issortedrows([1, 2; 1, 2; 3, 4], "strictascend"));
nk_probe('issortedrows', 'B', 'cmp_abs_nv',   1, @() issortedrows([-1, 2; 2, 1; -4, 0], 1, ComparisonMethod="abs"));
nk_probe('issortedrows', 'D', 'empty_0x3',    1, @() issortedrows(F.e03));
nk_probe_err('issortedrows', 'E', 'no_args', 1, @() issortedrows());
nk_probe_err('issortedrows', 'E', 'col_oob', 1, @() issortedrows(F.mat, 99));

%% 5. topkrows
nk_probe('topkrows', 'A', 'mat_k2',       1, @() topkrows(F.mat, 2));
nk_probe('topkrows', 'A', 'mat_k2_col',   1, @() topkrows([3, 1; 1, 5; 3, 4; 2, 9], 2, [1, 2]));
nk_probe('topkrows', 'B', 'ascend_flag',  1, @() topkrows(F.mat, 2, 1, 'ascend'));
nk_probe('topkrows', 'B', 'cell_dirs',    1, @() topkrows([3, 1; 3, 4; 1, 5; 2, 9], 3, [1, 2], {'descend', 'ascend'}));
nk_probe('topkrows', 'B', 'cmp_abs_nv',   1, @() topkrows(F.mat, 2, 1, ComparisonMethod="abs"));
nk_probe('topkrows', 'C', 'nout2_idx',    2, @() topkrows(F.mat, 2, 2));
nk_probe('topkrows', 'D', 'k_zero_empty', 1, @() topkrows(F.mat, 0));
nk_probe_err('topkrows', 'E', 'one_arg',  1, @() topkrows(F.mat));
nk_probe_err('topkrows', 'E', 'neg_k',    1, @() topkrows(F.mat, -1));

%% 6. diff
nk_probe('diff', 'A', 'default_mat',   1, @() diff(F.mat));
nk_probe('diff', 'A', 'order2_vec',    1, @() diff([1, 4, 9, 16, 25], 2));
nk_probe('diff', 'A', 'order1_dim2',   1, @() diff(F.mat, 1, 2));
nk_probe('diff', 'A', 'empty_n_dim2',  1, @() diff(F.mat, [], 2));
nk_probe('diff', 'D', 'order_ge_len',  1, @() diff([1.0, 4.0, 9.0], 3));
nk_probe('diff', 'D', 'single_pres',   1, @() diff(F.sng));
nk_probe('diff', 'D', 'logical_dbl',   1, @() diff(F.log_row));
nk_probe_err('diff', 'E', 'no_args',   1, @() diff());
nk_probe_err('diff', 'E', 'neg_order', 1, @() diff(F.row, -1));
nk_probe_err('diff', 'E', 'bad_dim0',  1, @() diff(F.mat, 1, 0));

%% 7. gradient
nk_probe('gradient', 'A', 'vec_unit',     1, @() gradient([1.0, 4.0, 9.0, 16.0, 25.0]));
nk_probe('gradient', 'A', 'vec_step_h',   1, @() gradient([1.0, 4.0, 9.0, 16.0], 0.5));
nk_probe('gradient', 'A', 'vec_coords',   1, @() gradient([0.0, 1.0, 9.0, 25.0], [0.0, 1.0, 3.0, 5.0]));
nk_probe('gradient', 'C', 'mat_1out_fx',  1, @() gradient(F.mat));
nk_probe('gradient', 'C', 'mat_2out_fxy', 2, @() gradient(F.mat));
nk_probe('gradient', 'C', 'mat_2out_hxy', 2, @() gradient(F.mat, 0.5, 0.25));
nk_probe('gradient', 'C', 'nd3_3out',     3, @() gradient(F.nd3));
nk_probe('gradient', 'D', 'single_pres',  1, @() gradient(F.sng_row));
nk_probe_err('gradient', 'E', 'no_args',       1, @() gradient());
nk_probe_err('gradient', 'E', 'bad_coord_len', 1, @() gradient(F.row, [1.0, 2.0]));

%% 8. del2
nk_probe('del2', 'A', 'vec_1d',      1, @() del2([0.0, 1.0, 4.0, 9.0, 16.0]));
nk_probe('del2', 'A', 'mat_2d',      1, @() del2(F.sq));
nk_probe('del2', 'A', 'mat_h_scal',  1, @() del2(F.sq, 0.5));
nk_probe('del2', 'A', 'mat_hx_hy',   1, @() del2(F.sq, 0.5, 0.25));
nk_probe('del2', 'D', 'single_pres', 1, @() del2(F.sng_sq));
nk_probe_err('del2', 'E', 'no_args',       1, @() del2());
nk_probe_err('del2', 'E', 'bad_coord_len', 1, @() del2(F.sq, [1.0, 2.0]));

%% 9. conv
nk_probe('conv', 'A', 'default_full', 1, @() conv([1, 2, 3], [1, -1, 2]));
nk_probe('conv', 'B', 'full_flag',    1, @() conv(F.row, [1.0, 0.5, -0.5], 'full'));
nk_probe('conv', 'B', 'same_flag',    1, @() conv(F.row, [1.0, 0.5, -0.5], 'same'));
nk_probe('conv', 'B', 'str_valid',    1, @() conv(F.row, [1.0, 0.5, -0.5], "valid"));
nk_probe('conv', 'D', 'col_orient',   1, @() conv([1; 2; 3], [4; 5]));
nk_probe('conv', 'D', 'single_pres',  1, @() conv(single([1, 2, 3]), single([1, -1])));
nk_probe('conv', 'D', 'complex_vec',  1, @() conv([1+1i, 2-1i], [1-1i, 3]));
nk_probe_err('conv', 'E', 'one_arg',   1, @() conv(F.row));
nk_probe_err('conv', 'E', 'non_vec',   1, @() conv(F.mat, F.mat2));
nk_probe_err('conv', 'E', 'bad_shape', 1, @() conv(F.row, [1, 2], '__bad__'));

%% 10. conv2
nk_probe('conv2', 'A', 'mat_full',      1, @() conv2(F.mat, [1, -1; 0, 2]));
nk_probe('conv2', 'A', 'separable_uv',  1, @() conv2([1, 2, 1], [1, -1], F.mat));
nk_probe('conv2', 'B', 'same_flag',     1, @() conv2(F.mat, [1, 2; -1, 1], 'same'));
nk_probe('conv2', 'B', 'valid_flag',    1, @() conv2(F.mat, [1, 2; -1, 1], 'valid'));
nk_probe('conv2', 'B', 'sep_str_same',  1, @() conv2([1, 2, 1], [1, 0, -1], F.mat, "same"));
nk_probe('conv2', 'D', 'single_pres',   1, @() conv2(F.sng, single([1, -1; 2, 0])));
nk_probe_err('conv2', 'E', 'one_arg',   1, @() conv2(F.mat));
nk_probe_err('conv2', 'E', 'nd3_input', 1, @() conv2(F.nd3, F.mat));
nk_probe_err('conv2', 'E', 'bad_shape', 1, @() conv2(F.mat, F.mat2, '__bad__'));

%% 11. convn
nk_probe('convn', 'A', 'nd3_full',     1, @() convn(F.nd3, ones(2, 2, 2)));
nk_probe('convn', 'B', 'nd3_same',     1, @() convn(F.nd3, ones(2, 2, 2), 'same'));
nk_probe('convn', 'B', 'nd3_valid',    1, @() convn(F.nd3, ones(2, 2, 2), "valid"));
nk_probe('convn', 'D', 'single_pres',  1, @() convn(F.sng, single([1, 2; 3, 4])));
nk_probe_err('convn', 'E', 'one_arg',   1, @() convn(F.nd3));
nk_probe_err('convn', 'E', 'bad_shape', 1, @() convn(F.nd3, ones(2, 2, 2), '__bad__'));

%% 12. deconv
nk_probe('deconv', 'A', 'nout1_quot',   1, @() deconv([1, 5, 10, 10, 5], [1, 2]));
nk_probe('deconv', 'C', 'nout2_qr',     2, @() deconv([2, 7, 9, 11], [1, 3]));
nk_probe('deconv', 'D', 'deg_u_lt_v',   2, @() deconv([3, 5], [1, 2, 4]));
nk_probe('deconv', 'D', 'single_pres',  2, @() deconv(single([1, 3, 5]), single([1, 1])));
nk_probe_err('deconv', 'E', 'one_arg',   1, @() deconv(F.row));
nk_probe_err('deconv', 'E', 'lead_zero', 2, @() deconv([1, 2, 3], [0, 1]));

%% 13. filter
nk_probe('filter', 'A', 'fir_vec',       1, @() filter([0.5, 0.5], 1, F.row));
nk_probe('filter', 'A', 'iir_vec',       1, @() filter([1.0, -0.5], [1.0, -0.25], F.row));
nk_probe('filter', 'A', 'mat_zi_dim2',   1, @() filter([1.0, 0.5], [1.0, -0.2], F.mat, [0.1, 0.2, 0.3], 2));
nk_probe('filter', 'A', 'empty_zi_dim2', 1, @() filter([1.0, 0.5], 1, F.mat, [], 2));
nk_probe('filter', 'C', 'nout2_zf',      2, @() filter([1.0, 0.5], [1.0, -0.25], F.row, 0.5));
nk_probe('filter', 'D', 'single_pres',   1, @() filter(single([0.5, 0.5]), single(1), F.sng_row));
nk_probe_err('filter', 'E', 'two_args',   1, @() filter([1, 2], 1));
nk_probe_err('filter', 'E', 'bad_zi_len', 1, @() filter([1, 2], [1, -0.5], F.row, [1, 2, 3]));
nk_probe_err('filter', 'E', 'bad_dim0',   1, @() filter([1, 2], 1, F.mat, [], 0));

%% 14. fft
nk_probe('fft', 'A', 'vec_default',  1, @() fft([1.0, 2.0, -1.0, 0.5]), 1e-10);
nk_probe('fft', 'A', 'vec_pad_n8',   1, @() fft([1.0, 2.0, -1.0], 8), 1e-10);
nk_probe('fft', 'A', 'vec_trunc_n3', 1, @() fft(F.row, 3), 1e-10);
nk_probe('fft', 'A', 'mat_dim2',     1, @() fft(F.mat, [], 2), 1e-10);
nk_probe('fft', 'A', 'mat_n4_dim1',  1, @() fft(F.mat, 4, 1), 1e-10);
nk_probe('fft', 'D', 'single_pres',  1, @() fft(single([1.0, -1.0, 2.0, 0.0])), 1e-6);
nk_probe('fft', 'D', 'empty_0x0',    1, @() fft(F.e00));
nk_probe_err('fft', 'E', 'no_args',  1, @() fft());
nk_probe_err('fft', 'E', 'neg_n',    1, @() fft(F.row, -1));
nk_probe_err('fft', 'E', 'bad_dim0', 1, @() fft(F.mat, [], 0));

%% 15. ifft
nk_probe('ifft', 'A', 'roundtrip_vec', 1, @() ifft(fft([1.0, 2.0, -1.0, 0.5])), 1e-10);
nk_probe('ifft', 'A', 'pad_n4',        1, @() ifft([4.0, 1.0+1.0i, 0.0], 4), 1e-10);
nk_probe('ifft', 'A', 'mat_dim2',      1, @() ifft(fft(F.mat, [], 2), [], 2), 1e-10);
nk_probe('ifft', 'B', 'symmetric',     1, @() ifft(fft(F.row), 'symmetric'), 1e-10);
nk_probe('ifft', 'B', 'str_nonsymm',   1, @() ifft(fft(F.row), "nonsymmetric"), 1e-10);
nk_probe('ifft', 'D', 'single_pres',   1, @() ifft(fft(single([1.0, 2.0, 3.0, 4.0]))), 1e-6);
nk_probe_err('ifft', 'E', 'no_args',  1, @() ifft());
nk_probe_err('ifft', 'E', 'bad_flag', 1, @() ifft(F.row, '__bad__'));

%% 16. fft2
nk_probe('fft2', 'A', 'mat_default', 1, @() fft2(F.mat), 1e-10);
nk_probe('fft2', 'A', 'mat_m4_n4',   1, @() fft2(F.mat, 4, 4), 1e-10);
nk_probe('fft2', 'A', 'mat_trunc',   1, @() fft2(F.mat, 2, 3), 1e-10);
nk_probe('fft2', 'D', 'single_pres', 1, @() fft2(F.sng), 1e-5);
nk_probe_err('fft2', 'E', 'no_args',  1, @() fft2());
nk_probe_err('fft2', 'E', 'two_args', 1, @() fft2(F.mat, 4));

%% 17. ifft2
nk_probe('ifft2', 'A', 'roundtrip_mat', 1, @() ifft2(fft2(F.mat)), 1e-10);
nk_probe('ifft2', 'A', 'mat_m4_n4',     1, @() ifft2(fft2(F.mat), 4, 4), 1e-10);
nk_probe('ifft2', 'B', 'symmetric',     1, @() ifft2(fft2(F.mat), 'symmetric'), 1e-10);
nk_probe('ifft2', 'B', 'str_nonsymm',   1, @() ifft2(fft2(F.mat), "nonsymmetric"), 1e-10);
nk_probe_err('ifft2', 'E', 'no_args', 1, @() ifft2());
nk_probe_err('ifft2', 'E', 'nan_m_err', 1, @() ifft2(F.mat, NaN, 2));

%% 18. fftn
nk_probe('fftn', 'A', 'nd3_default', 1, @() fftn(F.nd3), 1e-10);
nk_probe('fftn', 'A', 'nd3_sz',      1, @() fftn(F.nd3, [2, 4, 2]), 1e-10);
nk_probe('fftn', 'D', 'single_pres', 1, @() fftn(single(F.nd3)), 1e-5);
nk_probe_err('fftn', 'E', 'no_args', 1, @() fftn());
nk_probe_err('fftn', 'E', 'neg_sz',  1, @() fftn(F.nd3, [-1, 2, 2]));

%% 19. ifftn
nk_probe('ifftn', 'A', 'roundtrip_nd3', 1, @() ifftn(fftn(F.nd3)), 1e-10);
nk_probe('ifftn', 'A', 'nd3_sz',        1, @() ifftn(fftn(F.nd3), [2, 3, 2]), 1e-10);
nk_probe('ifftn', 'B', 'symmetric',     1, @() ifftn(fftn(F.nd3), 'symmetric'), 1e-10);
nk_probe('ifftn', 'B', 'str_nonsymm',   1, @() ifftn(fftn(F.nd3), "nonsymmetric"), 1e-10);
nk_probe_err('ifftn', 'E', 'no_args',  1, @() ifftn());
nk_probe_err('ifftn', 'E', 'bad_flag', 1, @() ifftn(F.nd3, '__bad__'));

%% 20. fftshift
nk_probe('fftshift', 'A', 'even_vec', 1, @() fftshift([1, 2, 3, 4]));
nk_probe('fftshift', 'A', 'odd_vec',  1, @() fftshift(F.row));
nk_probe('fftshift', 'A', 'mat_all',  1, @() fftshift(F.mat));
nk_probe('fftshift', 'A', 'mat_dim2', 1, @() fftshift(F.mat, 2));
nk_probe_err('fftshift', 'E', 'no_args',  1, @() fftshift());
nk_probe_err('fftshift', 'E', 'bad_dim0', 1, @() fftshift(F.mat, 0));

%% 21. ifftshift
nk_probe('ifftshift', 'A', 'even_vec',      1, @() ifftshift([1, 2, 3, 4]));
nk_probe('ifftshift', 'A', 'odd_roundtrip', 1, @() ifftshift(fftshift(F.row)));
nk_probe('ifftshift', 'A', 'mat_all',       1, @() ifftshift(F.mat));
nk_probe('ifftshift', 'A', 'mat_dim1',      1, @() ifftshift(F.mat, 1));
nk_probe_err('ifftshift', 'E', 'no_args', 1, @() ifftshift());
nk_probe_err('ifftshift', 'E', 'bad_dim', 1, @() ifftshift(F.mat, -1));

%% 22. accumarray
nk_probe('accumarray', 'A', 'subs1d_sum',  1, @() accumarray([1; 3; 1; 2; 3], [10; 20; 30; 40; 50]));
nk_probe('accumarray', 'A', 'subs1d_scal', 1, @() accumarray([1; 3; 1; 3], 1));
nk_probe('accumarray', 'A', 'subs2d_sum',  1, @() accumarray([1, 1; 2, 3; 1, 1; 3, 2], [5; 10; 15; 20]));
nk_probe('accumarray', 'A', 'arg3_sz',     1, @() accumarray([1; 2; 1], [4; 5; 6], [5, 1]));
nk_probe('accumarray', 'A', 'arg4_max',    1, @() accumarray([1; 2; 1; 2], [4; 9; 7; 2], [], @max));
nk_probe('accumarray', 'A', 'arg5_fill',   1, @() accumarray([1; 3; 1], [2.5; 4.0; 1.5], [4, 1], @sum, -1.0));
nk_probe('accumarray', 'D', 'arg6_sparse', 1, @() accumarray([1, 1; 4, 3; 1, 1], [2.0; 5.0; 3.0], [4, 4], @sum, 0, true));
nk_probe_err('accumarray', 'E', 'no_args',       1, @() accumarray());
nk_probe_err('accumarray', 'E', 'zero_sub',      1, @() accumarray([0; 1], [10; 20]));
nk_probe_err('accumarray', 'E', 'size_mismatch', 1, @() accumarray([1; 2], [10; 20; 30]));

%% 23. histcounts
nk_probe('histcounts', 'A', 'nbins_4',       1, @() histcounts([1, 2, 2, 3, 5, 8, 9], 4));
nk_probe('histcounts', 'A', 'explicit_edge', 1, @() histcounts([0, 2, 5, 5, 9, 10], [0, 5, 10]));
nk_probe('histcounts', 'B', 'norm_prob',     1, @() histcounts([1, 2, 2, 4, 6, 8], [0, 4, 8], 'Normalization', 'probability'));
nk_probe('histcounts', 'B', 'norm_cdf_nv',   1, @() histcounts([1, 2, 4, 7], [0, 3, 6, 9], Normalization="cdf"));
nk_probe('histcounts', 'B', 'binwidth_nv',   1, @() histcounts([0.5, 1.5, 2.2, 4.8], 'BinWidth', 2.0, 'BinLimits', [0, 6]));
nk_probe('histcounts', 'C', 'nout2_edges',   2, @() histcounts([1, 3, 4, 7, 9], 2));
nk_probe('histcounts', 'C', 'nout3_bins',    3, @() histcounts([1.5, 4.0, 9.5, 12.0], [0, 5, 10]));
nk_probe('histcounts', 'D', 'nan_ignored',   1, @() histcounts([1.0, NaN, 3.0, Inf, 7.0], [0, 5, 10]));
nk_probe_err('histcounts', 'E', 'no_args',       1, @() histcounts());
nk_probe_err('histcounts', 'E', 'zero_nbins',    1, @() histcounts(F.row, 0));
nk_probe_err('histcounts', 'E', 'unsorted_edge', 1, @() histcounts(F.row, [5, 2, 1]));
nk_probe_err('histcounts', 'E', 'dangling_nv',   1, @() histcounts(F.row, 'Normalization'));

%% 24. discretize
nk_probe('discretize', 'A', 'explicit_edge', 1, @() discretize([1, 3, 5, 8, 10, 12], [0, 4, 8, 10]));
nk_probe('discretize', 'A', 'custom_vals',   1, @() discretize([1, 5, 9], [0, 4, 8, 10], [-10, 0, 10]));
nk_probe('discretize', 'B', 'right_edge_nv', 1, @() discretize([0, 4, 8, 10], [0, 4, 8, 10], IncludedEdge="right"));
nk_probe('discretize', 'B', 'str_values',    1, @() discretize([1, 6, 9], [0, 4, 8, 10], ["low", "mid", "high"]));
nk_probe('discretize', 'C', 'nout2_nbins',   2, @() discretize([0, 2, 5, 8, 10], 2));
nk_probe_err('discretize', 'E', 'one_arg',       1, @() discretize(F.row));
nk_probe_err('discretize', 'E', 'unsorted_edge', 1, @() discretize(F.row, [5, 2]));

%% 25. findgroups
nk_probe('findgroups', 'A', 'num_vec',      1, @() findgroups([20; 10; 20; 30; 10]));
nk_probe('findgroups', 'C', 'nout2_id',     2, @() findgroups([20; 10; 20; 30; 10]));
nk_probe('findgroups', 'C', 'nout3_2vars',  3, @() findgroups([1; 1; 2; 1; 2], ["a"; "b"; "a"; "a"; "a"]));
nk_probe('findgroups', 'D', 'nan_group',    2, @() findgroups([5.0; NaN; 2.0; 5.0]));
nk_probe_err('findgroups', 'E', 'no_args',       1, @() findgroups());
nk_probe_err('findgroups', 'E', 'mat_disallowed',1, @() findgroups(F.mat));
nk_probe_err('findgroups', 'E', 'len_mismatch',  1, @() findgroups([1; 2; 3], [1; 2]));

%% 26. splitapply
nk_probe('splitapply', 'A', 'sum_by_grp',   1, @() splitapply(@sum, [10; 20; 30; 40; 50], [1; 2; 1; 2; 1]));
nk_probe('splitapply', 'A', 'two_datavars', 1, @() splitapply(@(x, y) sum(x .* y), [1; 2; 3; 4], [10; 20; 30; 40], [1; 2; 1; 2]));
nk_probe('splitapply', 'D', 'nan_grp_skip', 1, @() splitapply(@mean, [10.0; 99.0; 30.0; 20.0], [1; NaN; 1; 2]));
nk_probe_err('splitapply', 'E', 'no_args',      1, @() splitapply());
nk_probe_err('splitapply', 'E', 'zero_grp',     1, @() splitapply(@sum, [10; 20], [0; 1]));
nk_probe_err('splitapply', 'E', 'len_mismatch', 1, @() splitapply(@sum, [10; 20; 30], [1; 2]));

%% 27. movsum
nk_probe('movsum', 'A', 'win_k3',        1, @() movsum(F.row, 3));
nk_probe('movsum', 'A', 'win_asym_20',   1, @() movsum(F.row, [2, 0]));
nk_probe('movsum', 'A', 'mat_k2_dim2',   1, @() movsum(F.mat, 2, 2));
nk_probe('movsum', 'B', 'omitnan',       1, @() movsum(F.nan_row, 3, 'omitnan'));
nk_probe('movsum', 'B', 'ep_discard_nv', 1, @() movsum(F.row, 3, Endpoints="discard"));
nk_probe('movsum', 'B', 'ep_fill_val',   1, @() movsum(F.row, 3, 'Endpoints', 0));
nk_probe('movsum', 'D', 'single_pres',   1, @() movsum(F.sng_row, 2));
nk_probe_err('movsum', 'E', 'one_arg',   1, @() movsum(F.row));
nk_probe_err('movsum', 'E', 'zero_win',  1, @() movsum(F.row, 0));
nk_probe_err('movsum', 'E', 'bad_dim0',  1, @() movsum(F.mat, 2, 0));

%% 28. movmean
nk_probe('movmean', 'A', 'win_k3',        1, @() movmean(F.row, 3));
nk_probe('movmean', 'A', 'win_asym_12',   1, @() movmean(F.row, [1, 2]));
nk_probe('movmean', 'A', 'mat_k2_dim2',   1, @() movmean(F.mat, 2, 2));
nk_probe('movmean', 'B', 'str_omitmiss',  1, @() movmean(F.nan_row, 3, "OmitMissing"));
nk_probe('movmean', 'B', 'ep_discard_nv', 1, @() movmean(F.row, 3, Endpoints="discard"));
nk_probe('movmean', 'B', 'ep_fill_flag',  1, @() movmean(F.row, 3, 'Endpoints', 'fill'));
nk_probe('movmean', 'D', 'single_pres',   1, @() movmean(F.sng_row, 3));
nk_probe_err('movmean', 'E', 'one_arg',   1, @() movmean(F.row));
nk_probe_err('movmean', 'E', 'bad_ep',    1, @() movmean(F.row, 3, 'Endpoints', '__bad__'));

%% 29. movmax
nk_probe('movmax', 'A', 'win_k3',        1, @() movmax(F.row, 3));
nk_probe('movmax', 'A', 'win_asym_11',   1, @() movmax(F.mat, [1, 0], 2));
nk_probe('movmax', 'B', 'omitnan',       1, @() movmax(F.nan_row, 2, 'omitnan'));
nk_probe('movmax', 'B', 'includenan',    1, @() movmax(F.nan_row, 2, 'includenan'));
nk_probe('movmax', 'B', 'ep_discard_nv', 1, @() movmax(F.row, 3, Endpoints="discard"));
nk_probe('movmax', 'D', 'int16_pres',    1, @() movmax(F.i16, 2, 2));
nk_probe_err('movmax', 'E', 'one_arg',   1, @() movmax(F.row));
nk_probe_err('movmax', 'E', 'zero_win',  1, @() movmax(F.row, 0));

%% 30. movmin
nk_probe('movmin', 'A', 'win_k3',        1, @() movmin(F.row, 3));
nk_probe('movmin', 'A', 'win_asym_02',   1, @() movmin(F.mat, [0, 2], 2));
nk_probe('movmin', 'B', 'str_omitnan',   1, @() movmin(F.nan_row, 2, "OmitNaN"));
nk_probe('movmin', 'B', 'ep_discard_nv', 1, @() movmin(F.row, 3, Endpoints="discard"));
nk_probe('movmin', 'B', 'samplepts_nv',  1, @() movmin([4.0, 1.0, 7.0, 2.0], 2.5, 'SamplePoints', [0.0, 1.0, 4.0, 5.0]));
nk_probe('movmin', 'D', 'single_pres',   1, @() movmin(F.sng_row, 2));
nk_probe_err('movmin', 'E', 'one_arg',   1, @() movmin(F.row));
nk_probe_err('movmin', 'E', 'neg_win',   1, @() movmin(F.row, -2));
