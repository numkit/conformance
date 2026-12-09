function [theta2, total_internal] = refract_snell(n1, n2, theta1)
    s2 = (n1 / n2) * sin(theta1);
    if abs(s2) > 1.0
        theta2 = NaN;
        total_internal = true;
    else
        theta2 = asin(s2);
        total_internal = false;
    end
end
