function r = plus(a, b)
    if ~isa(a, 'LegacyPoly')
        a = LegacyPoly(a);
    end
    if ~isa(b, 'LegacyPoly')
        b = LegacyPoly(b);
    end
    ca = a.coeffs;
    cb = b.coeffs;
    na = numel(ca);
    nb = numel(cb);
    n = max(na, nb);
    pa = [zeros(1, n - na), ca];
    pb = [zeros(1, n - nb), cb];
    r = LegacyPoly(pa + pb);
end
