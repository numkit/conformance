function obj = LegacyPoly(coeffs)
% Pre-classdef @LegacyPoly constructor using struct + class(s, 'LegacyPoly').
    if nargin == 0
        s = struct('coeffs', 0);
        obj = class(s, 'LegacyPoly');
    elseif isa(coeffs, 'LegacyPoly')
        obj = coeffs;
    else
        c = reshape(double(coeffs), 1, []);
        if isempty(c)
            c = 0;
        else
            nz = find(c ~= 0, 1, 'first');
            if isempty(nz)
                c = 0;
            else
                c = c(nz:end);
            end
        end
        s = struct('coeffs', c);
        obj = class(s, 'LegacyPoly');
    end
end
