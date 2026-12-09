% @bench: true
% @tol: 1e-11
% @tags: kernel, fdtd, loops, slices
% 1D Yee-grid FDTD electromagnetic cavity kernel (PEC boundaries, lossless).
% Exercises tight loop + slice updates and verifies discrete energy invariance.

nx = 400;
nt = 600;
courant = 0.5;

ez = zeros(1, nx + 1);
hy = zeros(1, nx);

% Smooth Gaussian initial electric pulse inside PEC cavity:
xc = (0:nx) - nx / 2;
ez = exp(-(xc / 18).^2);
ez(1) = 0;
ez(end) = 0;

energy_mid = 0;
for step = 1:nt
    hy = hy + courant * (ez(2:end) - ez(1:end-1));
    ez(2:end-1) = ez(2:end-1) + courant * (hy(2:end) - hy(1:end-1));
    if step == 1
        % Leapfrog discrete energy at half-step initialization
        energy_init = sum(ez.^2) + sum(hy.^2);
    elseif step == nt / 2
        energy_mid = sum(ez.^2) + sum(hy.^2);
    end
end
energy_final = sum(ez.^2) + sum(hy.^2);

out_probes = ez([51, 121, 201, 281, 351]);
out_energy_drift = abs(energy_final - energy_mid) / energy_init;
