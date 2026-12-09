% @tags: classdef, abstract-class, abstract-properties, abstract-methods, sealed-methods
% Abstract properties/methods disallow direct instantiation of AbstractMetric while
% concrete subclass L2WeightedMetric implements them and inherits the Sealed sameSize helper.

caught_abstract_ctor = false;
try
    bad = AbstractMetric(); %#ok<NASGU>
catch
    caught_abstract_ctor = true;
end

m = L2WeightedMetric([1.0, 4.0, 9.0]);
u = [2.0, 5.0, -1.0];
v = [5.0, 3.0,  1.0];
% dv = [-3, 2, -2] -> weighted sq = 1*9 + 4*4 + 9*4 = 9 + 16 + 36 = 61 -> sqrt(61)
dist_uv = m.compute(u, v);
dist_self = m.compute(u, u);

out_same_size = [ ...
    m.sameSize(u, v), ...
    m.sameSize(u', v'), ...
    m.sameSize(u, v'), ...
    m.sameSize([1.0, 2.0], [3.0, 4.0]) ...
];

caught_dim_mismatch = false;
try
    bad_d = m.compute([1.0, 2.0], [3.0, 4.0]); %#ok<NASGU>
catch
    caught_dim_mismatch = true;
end

mc_abs = ?AbstractMetric;
mc_sub = ?L2WeightedMetric;

out_caught = [caught_abstract_ctor, caught_dim_mismatch];
out_isa = [isa(m, 'L2WeightedMetric'), isa(m, 'AbstractMetric'), mc_abs.Abstract, mc_sub.Abstract];
out_dim = m.Dim;
out_distances = [dist_uv, dist_self];
