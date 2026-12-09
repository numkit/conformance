% @tags: package, namespace, classdef, multi-output-method
% Nested `+geom/+planar` package resolution and multi-output dotted method
% dispatch (`CALL_METHOD_MULTI`).

T = Transform2D(pi / 2, [10, -3]);
[out_x, out_y, out_mag] = T.apply([1, 0], [0, 2]);
