% @tags: classdef, subsref, subsasgn, end-overload
% Custom 1-based circular indexing via subsref, subsasgn, and end(obj, k, n).

% Physical buffer [10, 20, 30, 40, 50] with Offset = 2 -> logical [30, 40, 50, 10, 20]
rb = RingBuf([10, 20, 30, 40, 50], 2);

out_view_all = rb(1:end);
out_tail_two = rb(end-1:end);
out_wrap_idx = [rb(0), rb(1), rb(6), rb(7)];
out_brace_4 = rb{4};
out_len = rb.len;

% Value copy before mutations
rb_orig = rb;

% Circular mutations via (), {}, and dot assignment
rb(end) = 99;
rb(1:2) = [300, 400];
rb{6} = 333;

out_mut_raw = rb.raw;
out_mut_raw_slice = rb.raw(2:4);
out_mut_view = rb(1:end);

% Shift offset via dot subsasgn and re-read logical view
rb.Offset = 4;
out_reoffset_view = rb(1:end);

% Original value copy remains untouched
out_orig_raw = rb_orig.raw;
