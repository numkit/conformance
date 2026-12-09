% SPDX-License-Identifier: 0BSD
% @expect: ok
% @tol: 1e-11
% @tags: save, load, ascii, roundtrip

M = [ 1.250000000000000e+00, -3.141592653589793e+00,  0.000000000000000e+00,  4.500000000000000e+04, -1.250000000000000e-06; ...
     -2.718281828459045e+05,  9.876543210987654e-08, -5.000000000000000e-01,  7.125000000000000e+01,  3.333333333333333e-01; ...
      6.022140760000000e+08, -1.602176634000000e-09,  4.200000000000000e+01, -9.999999999999999e-01,  2.500000000000000e-04; ...
     -8.125000000000000e-03,  1.414213562373095e+00, -1.732050807568877e+00,  2.236067977499790e+00, -1.000000000000000e+07];

tmp = [tempname, '.txt'];
try
    save(tmp, 'M', '-ascii', '-double');
    M_loaded = load(tmp, '-ascii');
catch ME
    if isfile(tmp)
        delete(tmp);
    end
    rethrow(ME);
end

if isfile(tmp)
    delete(tmp);
end

out_loaded = M_loaded;
out_shape = size(M_loaded);
out_class = class(M_loaded);
out_cleanup_ok = ~isfile(tmp);
