% @tags: classdef, multiple-inheritance, diamond-handle, super-dispatch
% Multiple inheritance (HybridNode < TaggedBase & ScaledMixin, diamond over handle),
% explicit superclass constructors obj@Base(...), and method@Base(...) chaining.

node = HybridNode('ch-alpha', 10.0, 2.5, 1.5);
alias = node;

s1 = node.step(4.0);    % 10 + (2.5 * 4.0) + 1.5 = 21.5
s2 = alias.step(-2.0);  % 21.5 + (2.5 * -2.0) + 1.5 = 18.0

out_steps = [s1, s2, node.Acc];
out_props = [node.Gain, node.Offset];
out_desc = node.describe();
out_isa = [isa(node, 'HybridNode'), isa(node, 'TaggedBase'), isa(node, 'ScaledMixin'), isa(node, 'handle'), eq(node, alias)];

alias.resetAcc();
out_after_reset = node.Acc;
