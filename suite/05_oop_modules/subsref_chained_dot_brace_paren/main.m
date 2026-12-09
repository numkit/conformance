% @tags: classdef, subsref, subsasgn, chained-indexing, value-class
% Multi-level subsref and subsasgn forwarding across dot-brace-paren chains:
% bag.slot{2}(2:3) read, bag.slot{2}(3) = 99 chained mutation, bag.count, and CoW value copies.

bag = PacketBag({[10, 20], [100, 200, 300, 400], [7, 8, 9]});
bag_orig = bag;

out_init_count = bag.count;
out_slice_read = bag.slot{2}(2:3);
out_full_slot3 = bag.slot{3};

% Chained 3-level dot -> brace -> paren write and 2-level dot -> brace append
bag.slot{2}(3) = 99;
bag.slot{3}(1:2) = [70, 80];
bag.slot{4} = [555, 666];

out_after_count = bag.count;
out_after_writes = bag.writes;
out_mut_slot2 = bag.slot{2};
out_mut_slot2_sub = bag.slot{2}(2:4);
out_mut_slot3 = bag.slot{3};
out_new_slot4 = bag.slot{4};

% Read-only virtual property assignment throws
caught_readonly = false;
try
    bag.count = 10;
catch
    caught_readonly = true;
end
out_caught_readonly = caught_readonly;

% Value-class copy taken prior to chained subsasgn remains unaltered
out_orig_count = bag_orig.count;
out_orig_slot2 = bag_orig.slot{2};
