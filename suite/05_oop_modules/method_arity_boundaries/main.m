% @tags: classdef, vm-arity, call-method, multi-output-method
% White-box test for VM CALL_METHOD and CALL_METHOD_MULTI nibble boundaries:
% 0-arg/0-out, 1-arg/1-out, 5-arg/4-out, 1-arg/6-out, 14/15/16 explicit inputs,
% and 15/16 explicit outputs.

p = ArityProbe(3);

% 0 explicit args, 0 outputs (twice)
p.pingZero();
p.pingZero();
out_pings = p.PingCount;

% 1 explicit arg, 1 output
out_one = p.scaleOne(7);

% 5 explicit args, 4 outputs
[m1, m2, m3, m4] = p.mix5to4(2, 3, 5, 7, 11);
out_mix4 = [m1, m2, m3, m4];

% 1 explicit arg, 6 outputs
[s1, s2, s3, s4, s5, s6] = p.split6(10);
out_split6 = [s1, s2, s3, s4, s5, s6];

% 14, 15, and 16 explicit args (15, 16, and 17 total args including self)
w14 = p.weighted14(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14);
w15 = p.weighted15(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15);
w16 = p.sumMany(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16);
out_high_inputs = [w14, w15, w16];

% 15 outputs and 16 outputs
[u1, u2, u3, u4, u5, u6, u7, u8, u9, u10, u11, u12, u13, u14, u15] = p.fanout15(2);
out_fan15 = [u1, u2, u3, u4, u5, u6, u7, u8, u9, u10, u11, u12, u13, u14, u15];

[v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16] = p.fanout16(4);
out_fan16 = [v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16];
