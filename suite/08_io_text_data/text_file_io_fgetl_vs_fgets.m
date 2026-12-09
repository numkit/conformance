% SPDX-License-Identifier: 0BSD
% @expect: ok
% @tags: fgetl, fgets, fopen, text-io, line-endings, eof

tmp = [tempname, '.txt'];
fid = -1;
try
    % Write exact LF, CRLF, and unterminated final line bytes without OS translation
    raw_bytes = uint8(['line1', char(10), 'line2', char(13), char(10), 'last']);
    fid = fopen(tmp, 'wb');
    fwrite(fid, raw_bytes, 'uint8');
    fclose(fid);
    fid = -1;

    % Read back in untranslated binary stream mode to test fgetl vs fgets terminators
    fid = fopen(tmp, 'r');

    out_fgetl_1 = fgetl(fid);
    out_fgetl_2 = fgetl(fid);
    out_fgetl_3 = fgetl(fid);
    eof_l = fgetl(fid);
    out_eof_l_isnum = isnumeric(eof_l) && isscalar(eof_l) && (eof_l == -1);
    out_eof_l_val = eof_l;

    frewind(fid);
    s1 = fgets(fid);
    s2 = fgets(fid);
    s3 = fgets(fid);
    eof_s = fgets(fid);

    out_fgets_1_codes = double(s1);
    out_fgets_2_codes = double(s2);
    out_fgets_3 = s3;
    out_eof_s_isnum = isnumeric(eof_s) && isscalar(eof_s) && (eof_s == -1);
    out_eof_s_val = eof_s;

    % Bounded character count read with fgets(fid, nchar)
    frewind(fid);
    out_fgets_nchar = fgets(fid, 3);

    fclose(fid);
    fid = -1;
catch ME
    if fid ~= -1
        fclose(fid);
    end
    if isfile(tmp)
        delete(tmp);
    end
    rethrow(ME);
end

if isfile(tmp)
    delete(tmp);
end
out_cleanup_ok = ~isfile(tmp);
