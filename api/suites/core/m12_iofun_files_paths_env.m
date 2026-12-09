% SPDX-License-Identifier: 0BSD
% 5-Axis MATLAB R2025b API conformance suite: Formatted text, file I/O, MAT/CSV persistence, paths & arg checks.
% Functions: sprintf, sscanf, textscan, fopen, fclose, fwrite, fread, fseek, ftell,
%            frewind, feof, ferror, fgetl, fgets, fprintf, save, load, fileread,
%            writelines, readlines, writematrix, readmatrix, fileparts, fullfile,
%            exist, nargin, nargout, narginchk, nargoutchk.

F = nk_api_fixtures();

csv_sample = sprintf([ ...
    'name,val,code\n', ...
    '# comment line\n', ...
    'alpha,1.5,10\n', ...
    'beta,NA,-25\n', ...
    'gamma,3.25,40\n']);

%% ========================================================================
%% 1. sprintf
%% ========================================================================
nk_probe('sprintf', 'A', 'basic_mix',      1, @() sprintf('k=%d,v=%.2f,s=%s', 7, -3.5, 'ok'), 1e-11);
nk_probe('sprintf', 'A', 'cyclic_mat',     1, @() sprintf('[%d:%d]', [10, 20; 30, 40]), 1e-11);
nk_probe('sprintf', 'A', 'star_width_prec',1, @() sprintf('|%*.*f|', -8, 2, 3.25), 1e-11);
nk_probe('sprintf', 'B', 'positional',     1, @() sprintf('%2$s=%1$04d', 42, 'id'), 1e-11);
nk_probe('sprintf', 'B', 'radix_sci_pct',  1, @() sprintf('%x|%X|%o|%.3e|100%%', 255, 255, 64, 12.5), 1e-11);
nk_probe('sprintf', 'C', 'two_out_errmsg', 2, @() sprintf('%d-%s', 9, 'clean'), 1e-11);
nk_probe('sprintf', 'D', 'string_fmt',     1, @() sprintf("item_%02d=%s", 5, "ready"), 1e-11);
nk_probe_err('sprintf', 'E', 'no_args',    1, @() sprintf());

%% ========================================================================
%% 2. sscanf
%% ========================================================================
nk_probe('sscanf', 'A', 'ints_col',       1, @() sscanf('10 -20 30 40', '%d'), 1e-11);
nk_probe('sscanf', 'A', 'count_k',        1, @() sscanf('10 20 30 40 50', '%d', 3), 1e-11);
nk_probe('sscanf', 'A', 'size_2x3',       1, @() sscanf('10 20 30 40 50 60', '%d', [2, 3]), 1e-11);
nk_probe('sscanf', 'A', 'size_2xinf',     1, @() sscanf('1 2 3 4 5 6', '%f', [2, Inf]), 1e-11);
nk_probe('sscanf', 'B', 'skip_star',      1, @() sscanf('k 15 k -8 k 99', '%*s %d'), 1e-11);
nk_probe('sscanf', 'C', 'two_out_cnt',    2, @() sscanf('1.5 2.5 3.5', '%f'), 1e-11);
nk_probe('sscanf', 'C', 'four_out_clean', 4, @() sscanf('10 20 30 40 50 60', '%d', [2, 3]), 1e-11);
nk_probe('sscanf', 'C', 'four_out_stop',  4, @() h_sscanf_stop('12 34.5 xyz 99', '%f'), 1e-11);
nk_probe('sscanf', 'D', 'string_input',   1, @() sscanf("1.25, -2.5, 4.0", "%f,"), 1e-11);
nk_probe_err('sscanf', 'E', 'one_arg',    1, @() sscanf('10 20'));
nk_probe_err('sscanf', 'E', 'neg_size',   1, @() sscanf('10 20', '%d', [-1, 2]));

%% ========================================================================
%% 3. textscan
%% ========================================================================
nk_probe('textscan', 'A', 'basic_str',       1, @() textscan(sprintf('a 1.5 10\nb -2.0 20'), '%s %f %d'), 1e-11);
nk_probe('textscan', 'B', 'csv_hdr_cmt_na',  1, @() textscan(csv_sample, '%s %f %d', 'Delimiter', ',', 'HeaderLines', 1, 'CommentStyle', '#', 'TreatAsEmpty', 'NA'), 1e-11);
nk_probe('textscan', 'B', 'collect_output',  1, @() textscan(sprintf('1 2 3\n4 5 6'), '%f %f %f', 'CollectOutput', true), 1e-11);
nk_probe('textscan', 'B', 'mult_delims_one', 1, @() textscan('10,,,20,,30', '%d', 'Delimiter', ',', 'MultipleDelimsAsOne', true), 1e-11);
nk_probe('textscan', 'C', 'two_out_pos',     2, @() textscan('10 20 30', '%d'), 1e-11);
nk_probe('textscan', 'D', 'from_file_fid',   1, @() h_textscan_fid(), 1e-11);
nk_probe_err('textscan', 'E', 'one_arg',     1, @() textscan('1 2 3'));
nk_probe_err('textscan', 'E', 'bad_nv',      1, @() textscan('1 2', '%f', 'BadOptionXYZ', 1));

%% ========================================================================
%% 4..15. Low-Level File I/O (self-deleting tempname helpers, deterministic outputs)
%% ========================================================================
nk_probe('fopen', 'A', 'write_read_ok',     1, @() h_fopen_modes('w+b', 'ieee-le'), 1e-11);
nk_probe('fopen', 'B', 'append_mode_be',    1, @() h_fopen_modes('a+b', 'ieee-be'), 1e-11);
nk_probe('fopen', 'C', 'missing_2out',      2, @() h_fopen_missing(), 1e-11);
nk_probe_err('fopen', 'E', 'fopen_all_removed_r2025b', 1, @() fopen('all'));
nk_probe_err('fopen', 'E', 'no_args',       1, @() fopen());

nk_probe('fclose', 'A', 'close_status_0',   1, @() h_fclose_ok(), 1e-11);
nk_probe_err('fclose', 'E', 'no_args',      1, @() fclose());
nk_probe_err('fclose', 'E', 'bad_fid',      1, @() fclose(-999));

nk_probe('fwrite', 'A', 'default_uint8',    2, @() h_fwrite_read([10, 20, 250], 'uint8'), 1e-11);
nk_probe('fwrite', 'B', 'double_le',        2, @() h_fwrite_read([1.5, -2.25, 3.75, 0.125], 'double'), 1e-11);
nk_probe('fwrite', 'B', 'int16_be',         2, @() h_fwrite_endian(int16([-300, 1024, -1]), 'int16', 'ieee-be'), 1e-11);
nk_probe('fwrite', 'B', 'skip_stride',      2, @() h_fwrite_skip(), 1e-11);
nk_probe_err('fwrite', 'E', 'bad_fid',      1, @() fwrite(-1, [1, 2, 3]));

nk_probe('fread', 'A', 'all_as_double',     1, @() h_fread_modes('all_dbl'), 1e-11);
nk_probe('fread', 'A', 'shape_2x3_keep',    2, @() h_fread_modes('mat_keep'), 1e-11);
nk_probe('fread', 'B', 'cast_i16_to_i32',   2, @() h_fread_modes('cast_i32'), 1e-11);
nk_probe('fread', 'C', 'two_out_count',     2, @() h_fread_modes('two_out'), 1e-11);
nk_probe_err('fread', 'E', 'bad_fid',       1, @() fread(-1));

nk_probe('fseek', 'A', 'bof_cof_eof',       2, @() h_fseek_ftell('origins'), 1e-11);
nk_probe('fseek', 'B', 'numeric_origins',   2, @() h_fseek_ftell('num_codes'), 1e-11);
nk_probe('fseek', 'D', 'past_bof_neg1',     1, @() h_fseek_past_bof(), 1e-11);
nk_probe_err('fseek', 'E', 'no_args',       1, @() fseek());
nk_probe_err('fseek', 'E', 'bad_fid',       1, @() fseek(-1, 0, 'bof'));

nk_probe('ftell', 'A', 'positions_seq',     1, @() h_ftell_seq(), 1e-11);
nk_probe_err('ftell', 'E', 'bad_fid_neg1_err',  1, @() ftell(-1));
nk_probe_err('ftell', 'E', 'no_args',       1, @() ftell());

nk_probe('frewind', 'A', 'reset_pos_eof',   1, @() h_frewind_eof(), 1e-11);
nk_probe_err('frewind', 'E', 'no_args',     0, @() frewind());
nk_probe_err('frewind', 'E', 'bad_fid',     0, @() frewind(-1));

nk_probe('feof', 'A', 'lifecycle_flags',    1, @() h_feof_lifecycle(), 1e-11);
nk_probe_err('feof', 'E', 'no_args',        1, @() feof());
nk_probe_err('feof', 'E', 'bad_fid',        1, @() feof(-1));

nk_probe('ferror', 'A', 'clean_1out',       1, @() h_ferror_clean(1), 1e-11);
nk_probe('ferror', 'B', 'clear_flag',       1, @() h_ferror_clean(3), 1e-11);
nk_probe('ferror', 'C', 'clean_2out',       2, @() h_ferror_2out(), 1e-11);
nk_probe_err('ferror', 'E', 'no_args',      1, @() ferror());

nk_probe('fgetl', 'A', 'lf_crlf_eof',       4, @() h_fgetl_lines(), 1e-11);
nk_probe_err('fgetl', 'E', 'no_args',       1, @() fgetl());
nk_probe_err('fgetl', 'E', 'bad_fid',       1, @() fgetl(-1));

nk_probe('fgets', 'A', 'keep_newlines',     4, @() h_fgets_lines(), 1e-11);
nk_probe('fgets', 'A', 'bounded_nchar',     1, @() h_fgets_nchar(4), 1e-11);
nk_probe_err('fgets', 'E', 'no_args',       1, @() fgets());
nk_probe_err('fgets', 'E', 'bad_fid',       1, @() fgets(-1));

nk_probe('fprintf', 'A', 'count_and_text',  2, @() h_fprintf_file('%s=%04d\n', {'id', 42}), 1e-11);
nk_probe('fprintf', 'A', 'cyclic_matrix',   2, @() h_fprintf_file('%d:%d;', {[1, 3; 2, 4]}), 1e-11);
nk_probe_err('fprintf', 'E', 'bad_fid',     1, @() fprintf(-1, 'test'));

%% ========================================================================
%% 16. save & 17. load
%% ========================================================================
nk_probe('save', 'A', 'mat_multi_types',   2, @() h_save_load_mat('all'), 1e-11);
nk_probe('save', 'B', 'mat_append_flag',   1, @() h_save_load_mat('append'), 1e-11);
nk_probe('save', 'B', 'mat_struct_flag',   1, @() h_save_load_mat('struct_flag'), 1e-11);
nk_probe('save', 'B', 'ascii_double',      1, @() h_save_load_ascii(), 1e-11);
nk_probe_err('save', 'E', 'missing_var',   0, @() h_save_missing_var());

nk_probe('load', 'A', 'mat_all_struct',    2, @() h_save_load_mat('all'), 1e-11);
nk_probe('load', 'A', 'mat_selective',     1, @() h_save_load_mat('selective'), 1e-11);
nk_probe('load', 'B', 'ascii_flag',        1, @() h_save_load_ascii(), 1e-11);
nk_probe_err('load', 'E', 'missing_file',  1, @() load('__nk_nonexistent_file_99999__.mat'));

%% ========================================================================
%% 18. fileread, 19. writelines, 20. readlines, 21. writematrix, 22. readmatrix
%% ========================================================================
nk_probe('fileread', 'A', 'exact_chars',    1, @() h_fileread_rt('Hello NumKit\nLine 2'), 1e-11);
nk_probe_err('fileread', 'E', 'missing',    1, @() fileread('__nk_nonexistent_file_99999__.txt'));

nk_probe('writelines', 'A', 'str_col_rt',      1, @() h_lines_rt(["alpha"; "bravo"; "delta"], 'default'), 1e-11);
nk_probe('writelines', 'B', 'append_no_trail', 1, @() h_lines_rt(["first"; "second"], 'append'), 1e-11);
nk_probe_err('writelines', 'E', 'one_arg',     0, @() writelines("only_text"));

nk_probe('readlines', 'A', 'default_lines',    1, @() h_lines_rt(["one"; ""; "three"], 'default'), 1e-11);
nk_probe('readlines', 'B', 'skip_empty_trim',  1, @() h_lines_rt(["  one "; ""; "  two  "], 'skip_trim'), 1e-11);
nk_probe_err('readlines', 'E', 'missing_file', 1, @() readlines('__nk_nonexistent_file_99999__.txt'));

nk_probe('writematrix', 'A', 'csv_mat_rt',     1, @() h_matrix_rt(F.mat, 'csv'), 1e-11);
nk_probe('writematrix', 'B', 'semi_delim_app', 1, @() h_matrix_rt(F.mat, 'append_semi'), 1e-11);
nk_probe_err('writematrix', 'E', 'no_args',    0, @() writematrix());

nk_probe('readmatrix', 'A', 'csv_numeric',     1, @() h_matrix_rt(F.mat2, 'csv'), 1e-11);
nk_probe('readmatrix', 'B', 'hdr_and_delim',   1, @() h_readmatrix_hdr(), 1e-11);
nk_probe_err('readmatrix', 'E', 'missing',     1, @() readmatrix('__nk_nonexistent_file_99999__.csv'));

%% ========================================================================
%% 23. fileparts, 24. fullfile, 25. exist
%% ========================================================================
nk_probe('fileparts', 'A', 'path_1out',     1, @() fileparts('dir/sub/file.ext'), 1e-11);
nk_probe('fileparts', 'C', 'path_2out',     2, @() fileparts('dir/sub/file.ext'), 1e-11);
nk_probe('fileparts', 'C', 'path_3out',     3, @() fileparts('dir/sub/file.ext'), 1e-11);
nk_probe('fileparts', 'D', 'multi_dot_gz',  3, @() fileparts('archive.tar.gz'), 1e-11);
nk_probe('fileparts', 'D', 'no_ext_str',    3, @() fileparts("dir/sub/README"), 1e-11);
nk_probe_err('fileparts', 'E', 'no_args',   1, @() fileparts());
nk_probe_err('fileparts', 'E', 'four_outs', 4, @() fileparts('dir/file.m'));

nk_probe('fullfile', 'A', 'three_parts_eq', 1, @() strcmp(fullfile('dir', 'sub', 'file.m'), ['dir', filesep, 'sub', filesep, 'file.m']), 1e-11);
nk_probe('fullfile', 'A', 'skip_empty',     1, @() strcmp(fullfile('dir', '', 'file.m'), ['dir', filesep, 'file.m']), 1e-11);
nk_probe('fullfile', 'D', 'string_parts',   1, @() isstring(fullfile("dir", "sub", "f.m")) && (fullfile("dir", "sub") == string(['dir', filesep, 'sub'])), 1e-11);
nk_probe('fullfile', 'D', 'cell_broadcast', 1, @() isequal(fullfile('d', {'a.m', 'b.m'}), {['d', filesep, 'a.m'], ['d', filesep, 'b.m']}), 1e-11);

nk_probe('exist', 'B', 'builtin_sin',       1, @() exist('sin', 'builtin'), 1e-11);
nk_probe('exist', 'B', 'builtin_missing',   1, @() exist('__nk_no_builtin_999__', 'builtin'), 1e-11);
nk_probe('exist', 'B', 'class_double',      1, @() exist('double', 'class'), 1e-11);
nk_probe('exist', 'B', 'var_in_func',       1, @() h_exist_var(), 1e-11);
nk_probe('exist', 'B', 'temp_file_and_dir', 1, @() h_exist_file_dir(), 1e-11);
nk_probe_err('exist', 'E', 'no_args',       1, @() exist());
nk_probe_err('exist', 'E', 'bad_kind',      1, @() exist('sin', 'not_a_valid_kind'));

%% ========================================================================
%% 26. nargin, 27. nargout, 28. narginchk, 29. nargoutchk
%% ========================================================================
nk_probe('nargin', 'A', 'inside_fn_counts', 1, @() [h_count_in(10), h_count_in(10, 20, 30)], 1e-11);
nk_probe('nargin', 'A', 'handle_builtin',   1, @() nargin(@sin), 1e-11);
nk_probe('nargin', 'A', 'handle_local3',    1, @() nargin(@h_fixed3), 1e-11);
nk_probe('nargin', 'D', 'handle_anon_var',  1, @() [nargin(@(x, y) x + y), nargin(@(x, varargin) x)], 1e-11);
nk_probe_err('nargin', 'E', 'unknown_fn',   1, @() nargin('__nk_nonexistent_fn_999__'));

nk_probe('nargout', 'A', 'handle_sin',      1, @() nargout(@sin), 1e-11);
nk_probe('nargout', 'A', 'handle_lu',       1, @() nargout(@lu), 1e-11);
nk_probe('nargout', 'A', 'handle_local',    1, @() [nargout(@h_fixed3), nargout(@h_varout)], 1e-11);
nk_probe('nargout', 'C', 'inside_fn_1_2_3', 3, @() h_count_out(), 1e-11);
nk_probe_err('nargout', 'E', 'unknown_fn',  1, @() nargout('__nk_nonexistent_fn_999__'));

nk_probe('narginchk', 'A', 'within_bounds', 1, @() [h_inchk_1_3(5), h_inchk_1_3(5, 6, 7)], 1e-11);
nk_probe('narginchk', 'B', 'inf_upper',     1, @() h_inchk_2_inf(1, 2, 3, 4), 1e-11);
nk_probe_err('narginchk', 'E', 'too_few',   1, @() h_inchk_1_3());
nk_probe_err('narginchk', 'E', 'too_many',  1, @() h_inchk_1_3(1, 2, 3, 4));

nk_probe('nargoutchk', 'A', 'within_1out',  1, @() h_outchk_1_2(), 1e-11);
nk_probe('nargoutchk', 'C', 'within_2out',  2, @() h_outchk_1_2(), 1e-11);
nk_probe_err('nargoutchk', 'E', 'too_few',  1, @() h_outchk_2_3());
nk_probe_err('nargoutchk', 'E', 'too_many', 3, @() h_outchk_1_2());

%% ========================================================================
%% Local Self-Deleting Temp-File & Introspection Helpers
%% ========================================================================

function [v, cnt, has_err, next_i] = h_sscanf_stop(str, fmt)
    [v, cnt, err, next_i] = sscanf(str, fmt);
    has_err = ~isempty(err);
end

function C = h_textscan_fid()
    tmp = [tempname, '.txt'];
    fid = -1;
    try
        fid = fopen(tmp, 'wb');
        fwrite(fid, uint8(sprintf('x 10.5\ny -3.25\n')), 'uint8');
        fclose(fid);
        fid = fopen(tmp, 'r');
        C = textscan(fid, '%s %f');
        fclose(fid);
        fid = -1;
    catch ME
        if fid ~= -1, fclose(fid); end
        if isfile(tmp), delete(tmp); end
        rethrow(ME);
    end
    if isfile(tmp), delete(tmp); end
end

function ok = h_fopen_modes(perm, arch)
    tmp = [tempname, '.bin'];
    fid = -1;
    try
        fid = fopen(tmp, perm, arch);
        [~, p_out, m_out] = fopen(fid);
        st = fclose(fid);
        fid = -1;
        ok = logical([strcmp(p_out, perm), strncmp(m_out, arch, numel(arch)), st == 0]);
    catch ME
        if fid ~= -1, fclose(fid); end
        if isfile(tmp), delete(tmp); end
        rethrow(ME);
    end
    if isfile(tmp), delete(tmp); end
end

function [fid, has_msg] = h_fopen_missing()
    [fid, msg] = fopen('__nk_nonexistent_file_99999__.bin', 'r');
    has_msg = ~isempty(msg);
end

function delta = h_fopen_all_count()
    tmp = [tempname, '.bin'];
    n0 = numel(fopen('all'));
    fid = fopen(tmp, 'wb');
    n1 = numel(fopen('all'));
    fclose(fid);
    n2 = numel(fopen('all'));
    if isfile(tmp), delete(tmp); end
    delta = [n1 - n0, n2 - n0];
end

function st = h_fclose_ok()
    tmp = [tempname, '.bin'];
    fid = fopen(tmp, 'wb');
    fwrite(fid, uint8([1, 2, 3]), 'uint8');
    st = fclose(fid);
    if isfile(tmp), delete(tmp); end
end

function [cnt, vals] = h_fwrite_read(data, prec)
    tmp = [tempname, '.bin'];
    fid = -1;
    try
        fid = fopen(tmp, 'w+b', 'ieee-le');
        cnt = fwrite(fid, data, prec);
        frewind(fid);
        vals = fread(fid, Inf, ['*', prec])';
        fclose(fid);
        fid = -1;
    catch ME
        if fid ~= -1, fclose(fid); end
        if isfile(tmp), delete(tmp); end
        rethrow(ME);
    end
    if isfile(tmp), delete(tmp); end
end

function [cnt, vals] = h_fwrite_endian(data, prec, arch)
    tmp = [tempname, '.bin'];
    fid = -1;
    try
        fid = fopen(tmp, 'w+b', arch);
        cnt = fwrite(fid, data, prec);
        frewind(fid);
        vals = fread(fid, Inf, ['*', prec], 0, arch)';
        fclose(fid);
        fid = -1;
    catch ME
        if fid ~= -1, fclose(fid); end
        if isfile(tmp), delete(tmp); end
        rethrow(ME);
    end
    if isfile(tmp), delete(tmp); end
end

function [cnt, raw_bytes] = h_fwrite_skip()
    tmp = [tempname, '.bin'];
    fid = -1;
    try
        fid = fopen(tmp, 'w+b', 'ieee-le');
        fwrite(fid, uint8(zeros(1, 6)), 'uint8');
        frewind(fid);
        cnt = fwrite(fid, uint8([77, 88]), 'uint8', 2);
        frewind(fid);
        raw_bytes = fread(fid, Inf, '*uint8')';
        fclose(fid);
        fid = -1;
    catch ME
        if fid ~= -1, fclose(fid); end
        if isfile(tmp), delete(tmp); end
        rethrow(ME);
    end
    if isfile(tmp), delete(tmp); end
end

function [out1, out2] = h_fread_modes(mode)
    tmp = [tempname, '.bin'];
    fid = -1;
    try
        fid = fopen(tmp, 'w+b', 'ieee-le');
        switch mode
            case 'all_dbl'
                fwrite(fid, uint8([10, 20, 30, 40]), 'uint8');
                frewind(fid);
                out1 = fread(fid);
                out2 = [];
            case 'mat_keep'
                fwrite(fid, [1.5, -2.0, 3.25, 4.0, -5.5, 6.0], 'double');
                frewind(fid);
                out1 = fread(fid, [2, 3], '*double');
                out2 = class(out1);
            case 'cast_i32'
                fwrite(fid, int16([-100, 250, -30]), 'int16');
                frewind(fid);
                out1 = fread(fid, 3, 'int16=>int32');
                out2 = class(out1);
            case 'two_out'
                fwrite(fid, uint8([1, 2, 3]), 'uint8');
                frewind(fid);
                [out1, out2] = fread(fid, [2, 2], '*uint8');
        end
        fclose(fid);
        fid = -1;
    catch ME
        if fid ~= -1, fclose(fid); end
        if isfile(tmp), delete(tmp); end
        rethrow(ME);
    end
    if isfile(tmp), delete(tmp); end
end

function [statuses, positions] = h_fseek_ftell(mode)
    tmp = [tempname, '.bin'];
    fid = -1;
    try
        fid = fopen(tmp, 'w+b');
        fwrite(fid, uint8(1:20), 'uint8');
        if strcmp(mode, 'origins')
            s1 = fseek(fid, 4, 'bof');  p1 = ftell(fid);
            s2 = fseek(fid, 6, 'cof');  p2 = ftell(fid);
            s3 = fseek(fid, -5, 'eof'); p3 = ftell(fid);
        else
            s1 = fseek(fid, 3, -1);     p1 = ftell(fid);
            s2 = fseek(fid, 5, 0);      p2 = ftell(fid);
            s3 = fseek(fid, -2, 1);     p3 = ftell(fid);
        end
        statuses = [s1, s2, s3];
        positions = [p1, p2, p3];
        fclose(fid);
        fid = -1;
    catch ME
        if fid ~= -1, fclose(fid); end
        if isfile(tmp), delete(tmp); end
        rethrow(ME);
    end
    if isfile(tmp), delete(tmp); end
end

function st = h_fseek_past_bof()
    tmp = [tempname, '.bin'];
    fid = fopen(tmp, 'w+b');
    fwrite(fid, uint8(1:8), 'uint8');
    st = fseek(fid, -50, 'bof');
    fclose(fid);
    if isfile(tmp), delete(tmp); end
end

function pos_vec = h_ftell_seq()
    tmp = [tempname, '.bin'];
    fid = fopen(tmp, 'w+b');
    p0 = ftell(fid);
    fwrite(fid, [1.0, 2.0, 3.0], 'double');
    p1 = ftell(fid);
    frewind(fid);
    p2 = ftell(fid);
    fread(fid, 1, 'double');
    p3 = ftell(fid);
    fclose(fid);
    if isfile(tmp), delete(tmp); end
    pos_vec = [p0, p1, p2, p3];
end

function info = h_frewind_eof()
    tmp = [tempname, '.bin'];
    fid = fopen(tmp, 'w+b');
    fwrite(fid, uint8([11, 22]), 'uint8');
    frewind(fid);
    fread(fid, 10, '*uint8');
    eof1 = double(logical(feof(fid)));
    frewind(fid);
    pos2 = ftell(fid);
    eof2 = double(logical(feof(fid)));
    first_b = double(fread(fid, 1, '*uint8'));
    fclose(fid);
    if isfile(tmp), delete(tmp); end
    info = [eof1, pos2, eof2, first_b];
end

function flags = h_feof_lifecycle()
    tmp = [tempname, '.bin'];
    fid = fopen(tmp, 'w+b');
    fwrite(fid, uint8([5, 6, 7]), 'uint8');
    frewind(fid);
    e0 = logical(feof(fid));
    fread(fid, 3, '*uint8');
    fread(fid, 1, '*uint8');
    e1 = logical(feof(fid));
    frewind(fid);
    e2 = logical(feof(fid));
    fclose(fid);
    if isfile(tmp), delete(tmp); end
    flags = [e0, e1, e2];
end

function msg = h_ferror_clean(mode)
    tmp = [tempname, '.bin'];
    fid = fopen(tmp, 'w+b');
    fwrite(fid, uint8([1, 2]), 'uint8');
    if mode == 3
        msg = ferror(fid, 'clear');
    else
        msg = ferror(fid);
    end
    fclose(fid);
    if isfile(tmp), delete(tmp); end
end

function [msg, num] = h_ferror_2out()
    tmp = [tempname, '.bin'];
    fid = fopen(tmp, 'w+b');
    [msg, num] = ferror(fid);
    fclose(fid);
    if isfile(tmp), delete(tmp); end
end

function [l1, l2, l3, eof_val] = h_fgetl_lines()
    tmp = [tempname, '.txt'];
    fid = -1;
    try
        fid = fopen(tmp, 'wb');
        fwrite(fid, uint8(['alpha', char(10), 'bravo', char(13), char(10), 'tail']), 'uint8');
        fclose(fid);
        fid = fopen(tmp, 'r');
        l1 = fgetl(fid);
        l2 = fgetl(fid);
        l3 = fgetl(fid);
        eof_val = fgetl(fid);
        fclose(fid);
        fid = -1;
    catch ME
        if fid ~= -1, fclose(fid); end
        if isfile(tmp), delete(tmp); end
        rethrow(ME);
    end
    if isfile(tmp), delete(tmp); end
end

function [c1, c2, l3, eof_val] = h_fgets_lines()
    tmp = [tempname, '.txt'];
    fid = -1;
    try
        fid = fopen(tmp, 'wb');
        fwrite(fid, uint8(['alpha', char(10), 'bravo', char(13), char(10), 'tail']), 'uint8');
        fclose(fid);
        fid = fopen(tmp, 'r');
        c1 = double(fgets(fid));
        c2 = double(fgets(fid));
        l3 = fgets(fid);
        eof_val = fgets(fid);
        fclose(fid);
        fid = -1;
    catch ME
        if fid ~= -1, fclose(fid); end
        if isfile(tmp), delete(tmp); end
        rethrow(ME);
    end
    if isfile(tmp), delete(tmp); end
end

function s = h_fgets_nchar(n)
    tmp = [tempname, '.txt'];
    fid = fopen(tmp, 'wb');
    fwrite(fid, uint8(['abcdefg', char(10)]), 'uint8');
    fclose(fid);
    fid = fopen(tmp, 'r');
    s = fgets(fid, n);
    fclose(fid);
    if isfile(tmp), delete(tmp); end
end

function [nbytes, content] = h_fprintf_file(fmt, args_cell)
    tmp = [tempname, '.txt'];
    fid = -1;
    try
        fid = fopen(tmp, 'wb');
        nbytes = fprintf(fid, fmt, args_cell{:});
        fclose(fid);
        fid = -1;
        content = fileread(tmp);
    catch ME
        if fid ~= -1, fclose(fid); end
        if isfile(tmp), delete(tmp); end
        rethrow(ME);
    end
    if isfile(tmp), delete(tmp); end
end

function [out1, out2] = h_save_load_mat(mode)
    tmp = [tempname, '.mat'];
    v_num = [1.5, -2.5; 3.0, 4.25];
    v_str = ["one", "two"];
    v_sp  = sparse([1, 3], [2, 1], [5.5, -1.25], 3, 3);
    v_i32 = int32([-10, 20, 30]);
    try
        switch mode
            case 'all'
                save(tmp, 'v_num', 'v_str', 'v_sp', 'v_i32');
                S = load(tmp);
                out1 = S.v_num;
                out2 = logical([isequal(S.v_str, v_str), isequal(S.v_sp, v_sp), ...
                                issparse(S.v_sp), isequal(S.v_i32, v_i32)]);
            case 'selective'
                save(tmp, 'v_num', 'v_str', 'v_i32');
                S = load(tmp, 'v_i32', 'v_num');
                out1 = logical([numel(fieldnames(S)) == 2, isfield(S, 'v_i32'), ...
                                ~isfield(S, 'v_str'), isequal(S.v_i32, v_i32)]);
                out2 = [];
            case 'append'
                save(tmp, 'v_num');
                save(tmp, 'v_i32', '-append');
                S = load(tmp);
                out1 = logical([isfield(S, 'v_num'), isfield(S, 'v_i32'), isequal(S.v_i32, v_i32)]);
                out2 = [];
            case 'struct_flag'
                Sin = struct('a', [10, 20], 'b', true);
                save(tmp, '-struct', 'Sin');
                Sout = load(tmp);
                out1 = logical([isequal(Sout.a, [10, 20]), isequal(Sout.b, true)]);
                out2 = [];
        end
    catch ME
        if isfile(tmp), delete(tmp); end
        rethrow(ME);
    end
    if isfile(tmp), delete(tmp); end
end

function M_out = h_save_load_ascii()
    tmp = [tempname, '.txt'];
    M_in = [1.25, -3.5, 0.0; 4.125, 100.5, -0.75];
    try
        save(tmp, 'M_in', '-ascii', '-double');
        M_out = load(tmp, '-ascii');
    catch ME
        if isfile(tmp), delete(tmp); end
        rethrow(ME);
    end
    if isfile(tmp), delete(tmp); end
end

function h_save_missing_var()
    tmp = [tempname, '.mat'];
    try
        save(tmp, '__nk_no_such_local_var_999__');
    catch ME
        if isfile(tmp), delete(tmp); end
        rethrow(ME);
    end
    if isfile(tmp), delete(tmp); end
end

function txt = h_fileread_rt(src_fmt)
    tmp = [tempname, '.txt'];
    fid = fopen(tmp, 'wb');
    fwrite(fid, uint8(sprintf(src_fmt)), 'uint8');
    fclose(fid);
    txt = fileread(tmp);
    if isfile(tmp), delete(tmp); end
end

function lines_out = h_lines_rt(lines_in, mode)
    tmp = [tempname, '.txt'];
    try
        switch mode
            case 'append'
                writelines(lines_in(1), tmp);
                writelines(lines_in(2), tmp, 'WriteMode', 'append', 'TrailingLineEndingRule', 'never');
                lines_out = readlines(tmp);
            case 'skip_trim'
                writelines(lines_in, tmp);
                lines_out = readlines(tmp, 'EmptyLineRule', 'skip', 'WhitespaceRule', 'trim');
            otherwise
                writelines(lines_in, tmp);
                lines_out = readlines(tmp);
        end
    catch ME
        if isfile(tmp), delete(tmp); end
        rethrow(ME);
    end
    if isfile(tmp), delete(tmp); end
end

function M_out = h_matrix_rt(M_in, mode)
    tmp = [tempname, '.csv'];
    try
        if strcmp(mode, 'append_semi')
            writematrix(M_in(1:2, :), tmp, 'Delimiter', ';');
            writematrix(M_in(3, :), tmp, 'Delimiter', ';', 'WriteMode', 'append');
            M_out = readmatrix(tmp, 'Delimiter', ';');
        else
            writematrix(M_in, tmp);
            M_out = readmatrix(tmp);
        end
    catch ME
        if isfile(tmp), delete(tmp); end
        rethrow(ME);
    end
    if isfile(tmp), delete(tmp); end
end

function M_out = h_readmatrix_hdr()
    tmp = [tempname, '.csv'];
    try
        writelines(["# metadata line 1"; "colA;colB;colC"; "1.5;-2.0;3.25"; "4.0;5.5;-6.0"], tmp);
        M_out = readmatrix(tmp, 'NumHeaderLines', 2, 'Delimiter', ';');
    catch ME
        if isfile(tmp), delete(tmp); end
        rethrow(ME);
    end
    if isfile(tmp), delete(tmp); end
end

function codes = h_exist_var()
    local_present_var = 42; %#ok<NASGU>
    codes = [exist('local_present_var', 'var'), exist('__nk_absent_var_999__', 'var')];
end

function codes = h_exist_file_dir()
    tmp_f = [tempname, '.txt'];
    tmp_d = tempname;
    try
        writelines("probe", tmp_f);
        mkdir(tmp_d);
        c_f1 = exist(tmp_f, 'file');
        c_d1 = exist(tmp_d, 'dir');
        delete(tmp_f);
        rmdir(tmp_d);
        c_f0 = exist(tmp_f, 'file');
        c_d0 = exist(tmp_d, 'dir');
        codes = [c_f1, c_d1, c_f0, c_d0];
    catch ME
        if isfile(tmp_f), delete(tmp_f); end
        if isfolder(tmp_d), rmdir(tmp_d, 's'); end
        rethrow(ME);
    end
end

function n = h_count_in(varargin)
    n = nargin;
end

function [y1, y2] = h_fixed3(a, b, c)
    y1 = a + b + c;
    y2 = a - c;
end

function [y1, varargout] = h_varout(x)
    y1 = x;
    varargout{1} = 2 * x;
end

function [c1, c2, c3] = h_count_out()
    c1 = h_report_nout();
    [~, c2] = h_report_nout();
    [~, ~, c3] = h_report_nout();
end

function [a, b, c] = h_report_nout()
    n = nargout;
    a = n;
    b = n;
    c = n;
end

function n = h_inchk_1_3(varargin)
    narginchk(1, 3);
    n = nargin;
end

function n = h_inchk_2_inf(varargin)
    narginchk(2, Inf);
    n = nargin;
end

function varargout = h_outchk_1_2()
    nargoutchk(1, 2);
    varargout = {10, 20};
end

function varargout = h_outchk_2_3()
    nargoutchk(2, 3);
    varargout = {1, 2, 3};
end
