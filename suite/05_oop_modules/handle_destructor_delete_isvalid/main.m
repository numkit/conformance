% @tags: classdef, handle-class, destructor, delete, isvalid
% Handle lifecycle: deterministic delete(obj) destructor execution, isvalid on scalars
% and object arrays, error on deleted-handle property read/write, and idempotent re-delete.

dlog = DestroyLog();
r1 = TrackedResource(101, 45, dlog);
r2 = TrackedResource(202, 88, dlog);
r3 = TrackedResource(303, 99, dlog);
r1_alias = r1;

out_valid_before = [isvalid(r1), isvalid(r1_alias), isvalid(r2), isvalid(r3)];

% Delete r1 explicitly: destructor runs immediately and invalidates all aliases
delete(r1);
out_valid_after_r1 = [isvalid(r1), isvalid(r1_alias), isvalid(r2), isvalid(r3)];
out_vec_valid = isvalid([r1, r2]);
out_order_after_first = dlog.Order;

% Reading or writing a property on a deleted handle throws a runtime error
caught_deleted_read = false;
try
    leaked = r1.Payload; %#ok<NASGU>
catch
    caught_deleted_read = true;
end

caught_deleted_write = false;
try
    r1.Payload = 777;
catch
    caught_deleted_write = true;
end

% Calling delete() a second time (via r1 or alias) is a safe no-op; delete(obj) does NOT re-run
delete(r1);
delete(r1_alias);
out_order_after_redelete = dlog.Order;

% Destroy remaining handles in explicit order r3 then r2
out_r2_payload_alive = r2.Payload;
delete(r3);
delete(r2);

out_deleted_errors = [caught_deleted_read, caught_deleted_write];
out_final_order = dlog.Order;
out_all_invalid = isvalid([r1, r2, r3]);
