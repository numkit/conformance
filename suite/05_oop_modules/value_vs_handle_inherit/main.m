% @tags: classdef, value-class, handle-class, inheritance, get-set
% Value copy semantics vs handle reference identity, superclass `obj@Base`
% and `method@Base`, Dependent getter, and property setter coercion.

v1 = SubVal(3, 4, 1.26);  % Bias setter rounds 1.26 -> 1.5
v2 = v1;                  % value copy
v2 = v2.scale(2);         % mutates v2 only

h1 = BoxHandle(10);
h2 = h1;                  % handle alias
h2.bump(7);               % mutates shared object!

out_v1 = [v1.X, v1.Y, v1.Bias, v1.NormSq];
out_v2 = [v2.X, v2.Y, v2.Bias, v2.NormSq];
out_handles = [h1.Count, h2.Count];
