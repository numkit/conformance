% @tags: classdef, static-methods, factory
% Static factory methods called via class name and via instance, combined
% with ordinary instance methods det(), trace(), mul(), and toMatrix().

I_cls = Mat2x2.identity();
R = Mat2x2.rotation(pi / 3);
I_inst = R.identity();
S = Mat2x2.scaling(2.0, -3.0);

RS = R.mul(S);
R_inv = Mat2x2.rotation(-pi / 3);
roundtrip = R.mul(R_inv);

out_id_cls = I_cls.toMatrix();
out_id_inst = I_inst.toMatrix();
out_rot_invariants = [R.det(), R.trace()];
out_rs_invariants = [RS.det(), RS.trace()];
out_rs_mat = RS.toMatrix();
out_roundtrip = roundtrip.toMatrix();
