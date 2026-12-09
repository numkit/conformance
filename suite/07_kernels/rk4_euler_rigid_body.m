% @bench: true
% @tol: 1e-10
% @tags: kernel, rk4, ode, rigid-body, euler, conservation
% Pure .m classical 4th-order Runge-Kutta integrator (2,000 steps, dt = 0.002)
% on the free asymmetric rigid-body Euler equations, verifying conservation of
% rotational kinetic energy E and squared angular momentum L^2 to < 1e-11.

I1 = 2.0;
I2 = 3.0;
I3 = 5.0;

c1 = (I2 - I3) / I1;
c2 = (I3 - I1) / I2;
c3 = (I1 - I2) / I3;

w = [0.9; 0.6; 1.1];
dt = 0.002;
nsteps = 2000;

E_init = 0.5 * (I1 * w(1)^2 + I2 * w(2)^2 + I3 * w(3)^2);
L2_init = (I1 * w(1))^2 + (I2 * w(2))^2 + (I3 * w(3))^2;

w_mid = zeros(3, 1);

for step = 1:nsteps
    k1 = [c1 * w(2) * w(3);
          c2 * w(3) * w(1);
          c3 * w(1) * w(2)];

    w2 = w + (0.5 * dt) * k1;
    k2 = [c1 * w2(2) * w2(3);
          c2 * w2(3) * w2(1);
          c3 * w2(1) * w2(2)];

    w3 = w + (0.5 * dt) * k2;
    k3 = [c1 * w3(2) * w3(3);
          c2 * w3(3) * w3(1);
          c3 * w3(1) * w3(2)];

    w4 = w + dt * k3;
    k4 = [c1 * w4(2) * w4(3);
          c2 * w4(3) * w4(1);
          c3 * w4(1) * w4(2)];

    w = w + (dt / 6.0) * (k1 + 2.0 * k2 + 2.0 * k3 + k4);

    if step == nsteps / 2
        w_mid = w;
    end
end

E_final = 0.5 * (I1 * w(1)^2 + I2 * w(2)^2 + I3 * w(3)^2);
L2_final = (I1 * w(1))^2 + (I2 * w(2))^2 + (I3 * w(3))^2;

rel_E_err = abs(E_final - E_init) / E_init;
rel_L2_err = abs(L2_final - L2_init) / L2_init;

out_w_mid = w_mid';
out_w_final = w';
out_conserved_init = [E_init, L2_init];
out_inv_ok = [ ...
    rel_E_err < 1e-11, ...
    rel_L2_err < 1e-11 ...
];
