% @bench: true
% @tol: 1e-11
% @tags: core-workflow, classdef, handle, oncleanup, persistent, isvalid
% Pure Core MATLAB OOP workflow: handle arrays, Constant properties, Static factories,
% persistent packet sequencing, onCleanup exception safety, and delete/isvalid.

clear transmit_with_guard;
ch1 = SimChannel(101);
ch2 = SimChannel(202);
pair = SimChannel.createPair(301, 302);
out_proto_vers = [SimChannel.PROTOCOL_VER, ch1.PROTOCOL_VER, pair(1).Id, pair(2).Id];

out_seq_first = transmit_with_guard(ch1, [10, 20, 30], 99);

caught_id = '';
try
    unused_seq = transmit_with_guard(ch2, [40, 50, 60], 1); %#ok<NASGU>
catch ME
    caught_id = ME.identifier;
end

out_ch1_buf = ch1.Buffer;
out_ch1_closed = ch1.ClosedCount;
out_ch2_buf = ch2.Buffer;
out_ch2_closed = ch2.ClosedCount;
out_caught_id = caught_id;

delete(ch1);
out_valid_mask = isvalid([ch1, ch2]);
out_has_prop = [isprop(ch2, 'Buffer'), isprop(ch2, 'MissingProp')];

function seq = transmit_with_guard(ch, payloads, fail_after)
    persistent next_seq
    if isempty(next_seq)
        next_seq = 1;
    end
    guard = onCleanup(@() ch.markClosed()); %#ok<NASGU>
    for k = 1:numel(payloads)
        if k > fail_after
            error('Sim:LimitExceeded', 'Payload limit exceeded at index %d', k);
        end
        ch.push(payloads(k) + next_seq);
        next_seq = next_seq + 1;
    end
    seq = next_seq;
end
