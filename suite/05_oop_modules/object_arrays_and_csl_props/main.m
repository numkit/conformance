% @tags: classdef, object-array, csl, zero-arg-ctor
% 1D/2D classdef object arrays, implicit 0-arg constructor fill on array growth,
% comma-separated list expansion [arr.Prop] and {arr.Prop}, and array methods.

row = [ ...
    SensorSample(1, 10.5, 'alpha'), ...
    SensorSample(2, 20.5, 'beta'), ...
    SensorSample(3, 30.5, 'gamma') ...
];

out_row_size = size(row);
out_row_readings = [row.Reading];
out_row_channels = [row.Channel];

lbls = {row.Label};
out_labels_joined = [lbls{1}, '|', lbls{2}, '|', lbls{3}];
out_total = row.totalReading();

% Calibrate returns mutated value-array copy without changing original row
cal = row.calibrate(2.0, -0.5);
out_cal_readings = [cal.Reading];
out_orig_readings = [row.Reading];

% Growing object array beyond current length invokes 0-arg constructor for gap
grown = SensorSample(10, 4.25, 'head');
grown(3) = SensorSample(30, 9.75, 'tail');
grown_lbls = {grown.Label};
out_grown_channels = [grown.Channel];
out_grown_readings = [grown.Reading];
out_grown_mid_label = grown_lbls{2};

% 2D object matrix CSL expansion follows column-major linear order
grid = [ ...
    SensorSample(1, 1.5, 'r1c1'), SensorSample(2, 2.5, 'r1c2'); ...
    SensorSample(3, 3.5, 'r2c1'), SensorSample(4, 4.5, 'r2c2') ...
];
out_grid_size = size(grid);
out_grid_colmajor_ch = [grid.Channel];
out_grid_total = grid.totalReading();
