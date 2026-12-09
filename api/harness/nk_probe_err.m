function nk_probe_err(fn_name, axis_id, probe_id, nout, thunk)
% NK_PROBE_ERR  Execute one isolated negative API call signature (Axis 'E')
% that MUST throw a catchable runtime error in MATLAB (too few/many inputs,
% too many outputs, invalid dimension, unknown flag, malformed Name-Value).

    fprintf('__NKA_BEGIN__ %s|%s|%s %d %.3e\n', fn_name, axis_id, probe_id, nout, 0);
    try
        switch nout
            case 0
                thunk();
            case 1
                [y1] = thunk(); %#ok<NASGU>
            case 2
                [y1, y2] = thunk(); %#ok<ASGLU>
            case 3
                [y1, y2, y3] = thunk(); %#ok<ASGLU>
            case 4
                [y1, y2, y3, y4] = thunk(); %#ok<ASGLU>
            case 5
                [y1, y2, y3, y4, y5] = thunk(); %#ok<ASGLU>
            case 6
                [y1, y2, y3, y4, y5, y6] = thunk(); %#ok<ASGLU>
            otherwise
                error('nk_probe_err: unsupported nout=%d', nout);
        end
        fprintf('__NKA_UNEXPECTED_OK__\n');
    catch ME
        msg = strrep(strrep(ME.message, char(10), ' '), char(13), ' ');
        fprintf('__NKA_EXPECTED_ERR__ %s\n', msg);
    end
    fprintf('__NKA_END__\n');
end
