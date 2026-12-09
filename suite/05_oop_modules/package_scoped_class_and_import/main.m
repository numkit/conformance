% @tags: package, namespace, classdef, import
% Nested +optics/+ray/Beam.m classdef, +optics/refract_snell.m package function,
% and lexically scoped import inside a local helper function.

b0 = optics.ray.Beam(633, pi / 6, 12.0);
[b_glass, out_tir_enter] = b0.refractInto(1.0, 1.5);

b_steep = optics.ray.Beam(633, pi / 3, 8.0);
[b_refl, out_tir_exit] = b_steep.refractInto(1.5, 1.0);

[out_direct_ang, out_direct_tir] = optics.refract_snell(1.0, 1.333, pi / 4);
[out_imp_vec, out_imp_cls] = local_trace_with_import();

% Verify that import inside local_trace_with_import did not leak into main.m
unqualified_blocked = false;
try
    leaked = Beam(500, 0, 1); %#ok<NASGU>
catch
    unqualified_blocked = true;
end

out_glass = [b_glass.WavelengthNm, b_glass.AngleRad, b_glass.PowerMw];
out_refl = [b_refl.WavelengthNm, b_refl.AngleRad, b_refl.PowerMw];
out_class_name = class(b_glass);
out_import_isolated = unqualified_blocked;

function [vec, cls_name] = local_trace_with_import()
    import optics.ray.Beam
    import optics.refract_snell
    b = Beam(450, pi / 8, 5.0);
    [ang2, ~] = refract_snell(1.0, 1.4, b.AngleRad);
    b2 = Beam(b.WavelengthNm, ang2, b.PowerMw * 2.0);
    vec = [b2.WavelengthNm, b2.AngleRad, b2.PowerMw];
    cls_name = class(b2);
end
