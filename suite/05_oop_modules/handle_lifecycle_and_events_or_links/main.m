% @tags: classdef, handle-class, linked-graph, reference-identity
% Doubly-linked cyclic handle graph testing reference identity (eq),
% pointer relinking, in-place mutation across links, and cyclic traversal.

n1 = DoublyNode(1, 100);
n2 = DoublyNode(2, 200);
n3 = DoublyNode(3, 300);

% Build n1 <-> n2 <-> n3 by inserting n3 after n1, then n2 after n1
n1.insertAfter(n3);
n1.insertAfter(n2);

out_identity = [ ...
    eq(n1.Next, n2), ...
    eq(n2.Next, n3), ...
    eq(n3.Prev, n2), ...
    eq(n2.Prev, n1), ...
    eq(n1.Next.Next, n3), ...
    eq(n1, n2) ...
];

% Mutate middle node through neighbor pointer
n1.Next.bumpPayload(55);
out_mid_views = [n2.Payload, n3.Prev.Payload];

[fwd_ids, fwd_vals] = n1.walkForward(10);
[bwd_ids, bwd_vals] = n3.walkBackward(10);
out_fwd = [fwd_ids; fwd_vals];
out_bwd = [bwd_ids; bwd_vals];

% Detach n2 -> n1 <-> n3
n2.detach();
out_detached_state = [eq(n1.Next, n3), eq(n3.Prev, n1), isempty(n2.Prev), isempty(n2.Next)];
[after_ids, after_vals] = n1.walkForward(10);
out_after_detach = [after_ids; after_vals];

% Close a cycle n1 <-> n3 <-> n1 and traverse 5 steps
n3.Next = n1;
n1.Prev = n3;
[ring_ids, ring_vals] = n1.walkForward(5);
out_ring5 = [ring_ids; ring_vals];
