function y = polyval_at(p, x)
    c = p.coeffs;
    y = zeros(size(x));
    for k = 1:numel(c)
        y = y .* x + c(k);
    end
end
