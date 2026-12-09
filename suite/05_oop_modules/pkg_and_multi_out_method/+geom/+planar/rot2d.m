function [rx, ry] = rot2d(x, y, theta)
    c = cos(theta);
    s = sin(theta);
    rx = c * x - s * y;
    ry = s * x + c * y;
end
