% @tags: classdef, handle-class, events, notify, addlistener, eventdata
% Custom event.EventData subclass, handle event publishing via notify(), listener
% registration with addlistener(), and unsubscribing via delete(lh).

mon = TempMonitor(80.0);
lh = addlistener(mon, 'Overheated', @on_alert);

out_listener_valid_before = isvalid(lh);

% Record normal and overheated readings (fires twice: at 85.5 and 92.25)
mon.record(74.0);
mon.record(85.5);
mon.record(80.0);
mon.record(92.25);

out_count_before_unsub = size(mon.Alerts, 1);

% Unsubscribe listener via delete(lh) and trigger a third overheat event
delete(lh);
out_listener_valid_after = isvalid(lh);

mon.record(105.0);

out_readings = mon.Readings;
out_count_after_unsub = size(mon.Alerts, 1);
out_alert_temps = mon.Alerts(:, 1)';
out_alert_limits = mon.Alerts(:, 2)';
out_alert_meta_ok = all(mon.Alerts(:, 3) == 1) && all(mon.Alerts(:, 4) == 1);

function on_alert(src, evt)
    name_ok = strcmp(evt.EventName, 'Overheated');
    src_ok = eq(src, evt.Source) && isa(evt, 'TempAlertData') && isa(evt, 'event.EventData');
    src.appendAlert(evt.Celsius, evt.Limit, name_ok, src_ok);
end
