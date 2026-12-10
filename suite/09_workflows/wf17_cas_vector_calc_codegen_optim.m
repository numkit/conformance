% SPDX-License-Identifier: 0BSD
% @bench: true
% @tol: 1e-6
% @tags: workflow, cas, optim, ode45, gradient, hessian, curl, divergence, matlabFunction, fminunc
% Cross-toolbox Symbolic-to-Numerical workflow: verify vector-calculus identities
% (curl(grad) == 0, div(curl) == 0), symbolically derive gradient & Hessian +
% Euler-Lagrange Hamiltonian equations of motion, compile via `matlabFunction`,
% minimize potential energy with `fminunc`, and integrate trajectory via `ode45`.

syms q1 q2 dq1 dq2 x y z real

% 1. Exact 3D vector calculus identities
phi = x^2 * y * exp(-z) + sin(x * z) * y^2;
G_phi = gradient(phi, [x, y, z]);
curl_grad = simplify(curl(G_phi, [x, y, z]));
lap_phi   = simplify(laplacian(phi, [x, y, z]) - divergence(G_phi, [x, y, z]));

F_vec = [y * z^2 - sin(y); x * z + z^3; x^2 * y];
div_curl = simplify(divergence(curl(F_vec, [x, y, z]), [x, y, z]));

out_vec_identities_zero = [all(logical(isAlways(curl_grad == 0))), ...
                           logical(isAlways(lap_phi == 0)), ...
                           logical(isAlways(div_curl == 0))];

% 2. Coupled nonlinear 2-DOF anharmonic potential V(q1, q2) -> equilibrium via `matlabFunction` + `fminunc`
V_pot = 2*(q1 - 1.2)^2 + 1.5*(q2 + 0.8)^2 + 0.5*(q1 - q2)^2 + 0.25*(q1 - 1.2)^4;
g_V   = gradient(V_pot, [q1; q2]);
H_V   = hessian(V_pot, [q1; q2]);

v_fn  = matlabFunction(V_pot, 'Vars', {[q1; q2]});
gv_fn = matlabFunction(g_V,   'Vars', {[q1; q2]});
hv_fn = matlabFunction(H_V,   'Vars', {[q1; q2]});

obj_with_grad = @(q) deal_fg(v_fn, gv_fn, q);
opts = optimoptions('fminunc', 'Display', 'off', 'Algorithm', 'quasi-newton', ...
    'SpecifyObjectiveGradient', true, 'OptimalityTolerance', 1e-11);
[q_eq, v_min] = fminunc(obj_with_grad, [0.0; 0.0], opts);

% Positive-definite Hessian eigenvalues at equilibrium
eig_H_eq = sort(eig(hv_fn(q_eq)));
out_q_eq     = q_eq;
out_v_min    = v_min;
out_hess_spd = all(eig_H_eq > 0);

% 3. Euler-Lagrange conservative dynamics T = 0.5*(dq1^2 + dq2^2) => ddq = -grad V(q)
%    Integrate via `ode45` and verify total mechanical energy E(t) = T + V conservation!
rhs_ode = @(t_val, st) [st(3); st(4); -gv_fn(st(1:2))];
st0 = [0.5; -0.2; 0.4; -0.3];
e0  = 0.5 * sum(st0(3:4).^2) + v_fn(st0(1:2));

ode_opts = odeset('RelTol', 1e-9, 'AbsTol', 1e-11);
[t_tr, Y_tr] = ode45(rhs_ode, linspace(0, 4.0, 41), st0, ode_opts);

energies = zeros(size(t_tr));
for k = 1:length(t_tr)
    qk = Y_tr(k, 1:2)';
    dqk = Y_tr(k, 3:4)';
    energies(k) = 0.5 * sum(dqk.^2) + v_fn(qk);
end

out_final_state     = Y_tr(end, :);
out_energy_max_drift = max(abs(energies - e0));

function [f, g] = deal_fg(f_h, g_h, q)
    f = f_h(q);
    if nargout > 1
        g = g_h(q);
    end
end
