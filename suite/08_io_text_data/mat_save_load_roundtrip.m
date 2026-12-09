% SPDX-License-Identifier: 0BSD
% @expect: ok
% @tags: save, load, mat-file, roundtrip, sparse, types

v_dbl = [1.25, -3.5, pi; 0.0, Inf, -1e-12];
v_cplx = [1.5 - 2.5i, -3.0 + 0.0i; 0.0 + 4.25i, -1.25 - 0.5i];
v_sng = single([10.5, -20.25; 30.125, 0.5]);
v_i64 = int64([9007199254740993, -9007199254740993, 0]);
v_u8 = uint8([0, 127, 128, 255]);
v_log = logical([1, 0, 1; 0, 1, 0]);
v_chr = ['NumKit'; 'MATLAB'];
v_str = ["alpha", ""; "beta", "gamma"];
v_sp = sparse([1, 3, 4], [2, 1, 3], [4.5, -2.0, 8.25], 4, 4);
v_cell = {int32([1, 2]), 'hello', [10.0; 20.0]};
v_struct = struct('id', int16(7), 'flag', true, 'vec', [1.0, 2.0, 3.0]);

tmp = [tempname, '.mat'];
try
    save(tmp, 'v_dbl', 'v_cplx', 'v_sng', 'v_i64', 'v_u8', ...
        'v_log', 'v_chr', 'v_str', 'v_sp', 'v_cell', 'v_struct');

    S = load(tmp);
    S2 = load(tmp, 'v_sp', 'v_i64');
catch ME
    if isfile(tmp)
        delete(tmp);
    end
    rethrow(ME);
end

if isfile(tmp)
    delete(tmp);
end

out_dbl = S.v_dbl;
out_cplx = S.v_cplx;
out_sng = S.v_sng;
out_i64 = S.v_i64;
out_u8 = S.v_u8;
out_log = S.v_log;
out_chr = S.v_chr;
out_str = S.v_str;
out_sp = S.v_sp;
out_cell = S.v_cell;
out_struct = S.v_struct;

out_all_field_cnt = numel(fieldnames(S));
out_sel_fields = sort(string(fieldnames(S2)));
out_sel_sp_flag = issparse(S2.v_sp);
out_sel_sp_match = isequal(S2.v_sp, v_sp) && issparse(S2.v_sp);
out_sel_i64_match = isequal(S2.v_i64, v_i64) && strcmp(class(S2.v_i64), 'int64');
out_cleanup_ok = ~isfile(tmp);
