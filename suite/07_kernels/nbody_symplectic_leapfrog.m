% @bench: true
% @tol: 1e-10
% @tags: kernel, nbody, symplectic, leapfrog, conservation
% 12-body 3D softened gravitational system integrated for 250 symplectic
% Velocity-Verlet / Leapfrog steps, checking momentum and energy conservation.

nb = 12;
nsteps = 250;
dt = 0.004;
G = 1.0;
eps2 = 0.04;

m = zeros(nb, 1);
pos = zeros(nb, 3);
vel = zeros(nb, 3);

for i = 1:nb
    m(i) = 0.8 + 0.1 * mod(i * 3, 7);
    theta = 2.0 * pi * (i - 1) / nb;
    rad = 1.5 + 0.35 * cos(2.0 * theta);
    pos(i, 1) = rad * cos(theta);
    pos(i, 2) = rad * sin(theta);
    pos(i, 3) = 0.6 * sin(3.0 * theta);
    vel(i, 1) = -0.75 * sin(theta);
    vel(i, 2) =  0.75 * cos(theta);
    vel(i, 3) =  0.20 * cos(2.0 * theta);
end

% Shift into exact zero center-of-mass and zero linear-momentum frame:
M_tot = sum(m);
com0 = (m' * pos) / M_tot;
mom0 = (m' * vel) / M_tot;
pos = pos - ones(nb, 1) * com0;
vel = vel - ones(nb, 1) * mom0;

% Initial pairwise accelerations and potential energy:
acc = zeros(nb, 3);
pe_init = 0.0;
for i = 1:nb-1
    for j = i+1:nb
        dx = pos(j, 1) - pos(i, 1);
        dy = pos(j, 2) - pos(i, 2);
        dz = pos(j, 3) - pos(i, 3);
        r2 = dx * dx + dy * dy + dz * dz + eps2;
        inv_r = 1.0 / sqrt(r2);
        inv_r3 = inv_r / r2;
        fx = G * dx * inv_r3;
        fy = G * dy * inv_r3;
        fz = G * dz * inv_r3;
        acc(i, 1) = acc(i, 1) + m(j) * fx;
        acc(i, 2) = acc(i, 2) + m(j) * fy;
        acc(i, 3) = acc(i, 3) + m(j) * fz;
        acc(j, 1) = acc(j, 1) - m(i) * fx;
        acc(j, 2) = acc(j, 2) - m(i) * fy;
        acc(j, 3) = acc(j, 3) - m(i) * fz;
        pe_init = pe_init - G * m(i) * m(j) * inv_r;
    end
end
ke_init = 0.5 * sum(m .* sum(vel.^2, 2));
E_init = ke_init + pe_init;

% Symplectic Velocity-Verlet integration:
for step = 1:nsteps
    vel = vel + (0.5 * dt) * acc;
    pos = pos + dt * vel;

    acc = zeros(nb, 3);
    pe = 0.0;
    for i = 1:nb-1
        for j = i+1:nb
            dx = pos(j, 1) - pos(i, 1);
            dy = pos(j, 2) - pos(i, 2);
            dz = pos(j, 3) - pos(i, 3);
            r2 = dx * dx + dy * dy + dz * dz + eps2;
            inv_r = 1.0 / sqrt(r2);
            inv_r3 = inv_r / r2;
            fx = G * dx * inv_r3;
            fy = G * dy * inv_r3;
            fz = G * dz * inv_r3;
            acc(i, 1) = acc(i, 1) + m(j) * fx;
            acc(i, 2) = acc(i, 2) + m(j) * fy;
            acc(i, 3) = acc(i, 3) + m(j) * fz;
            acc(j, 1) = acc(j, 1) - m(i) * fx;
            acc(j, 2) = acc(j, 2) - m(i) * fy;
            acc(j, 3) = acc(j, 3) - m(i) * fz;
            pe = pe - G * m(i) * m(j) * inv_r;
        end
    end

    vel = vel + (0.5 * dt) * acc;
end

ke_final = 0.5 * sum(m .* sum(vel.^2, 2));
E_final = ke_final + pe;
P_final = m' * vel;
com_final = (m' * pos) / M_tot;
rel_energy_err = abs(E_final - E_init) / abs(E_init);

body_dists = sqrt(sum(pos.^2, 2));

out_body_dist_probes = body_dists([1, 4, 7, 10, 12])';
out_energy_pair = [E_init, E_final];
out_inv_ok = [ ...
    norm(P_final) < 1e-13, ...
    norm(com_final) < 1e-13, ...
    rel_energy_err < 1e-5 ...
];
