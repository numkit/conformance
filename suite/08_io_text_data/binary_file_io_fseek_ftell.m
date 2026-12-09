% SPDX-License-Identifier: 0BSD
% @expect: ok
% @tags: fopen, fwrite, fread, fseek, ftell, frewind, feof, binary-io

tmp = [tempname, '.bin'];
fid = -1;
try
    fid = fopen(tmp, 'w+b', 'ieee-le');

    hdr_in = uint32(305419896);
    pay_in = [1.5, -2.25, 3.75, 4.0, -5.5, 6.125];
    tail_in = int16([-100, 250]);

    c1 = fwrite(fid, hdr_in, 'uint32');
    c2 = fwrite(fid, pay_in, 'double');
    c3 = fwrite(fid, tail_in, 'int16');
    out_write_counts = [c1, c2, c3];
    out_pos_after_write = ftell(fid);

    % Seek 4 bytes from beginning of file to read 2x3 double payload preserving class
    st1 = fseek(fid, 4, 'bof');
    out_pos_bof4 = ftell(fid);
    out_payload = fread(fid, [2, 3], '*double');
    out_payload_class = class(out_payload);
    out_pos_after_payload = ftell(fid);

    % Seek -4 bytes from end of file and read int16 promoted to int32
    st2 = fseek(fid, -4, 'eof');
    out_pos_eof_m4 = ftell(fid);
    out_tail_i32 = fread(fid, 2, 'int16=>int32');
    out_tail_class = class(out_tail_i32);

    % Trigger and verify EOF indicator, then rewind
    extra = fread(fid, 1, '*uint8');
    out_extra_empty = isempty(extra);
    out_eof_reached = logical(feof(fid));

    frewind(fid);
    out_pos_rewound = ftell(fid);
    out_eof_cleared = ~logical(feof(fid));
    out_hdr_read = fread(fid, 1, '*uint32');
    out_hdr_class = class(out_hdr_read);

    out_fseek_ok = (st1 == 0) && (st2 == 0);
    out_fclose_status = fclose(fid);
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
