% @tags: arguments, validation, defaults, type-coercion, size-coercion
% Positional `arguments ... end` blocks: defaults referencing earlier parameters,
% automatic class conversion (`double`, `int32`, `logical`), vector orientation
% reshaping (`3x1` into `(1,:)`), and incompatible fixed-size rejection.

% 1) Positional defaults referencing earlier arguments (`b = 2 * a`, `c = a + b + 1`):
out_def_0 = dep_defaults();            % [3, 6, 10]
out_def_1 = dep_defaults(5);           % [5, 10, 16]
out_def_2 = dep_defaults(5, 20);       % [5, 20, 26]
out_def_3 = dep_defaults(5, 20, 100);  % [5, 20, 100]

% 2) Class conversion (`double`, `int32`, `logical`):
[out_conv_dbl, out_conv_i32, out_conv_log] = coerce_classes( ...
    int16([4, -5, 9]), [12, -30, 400], [0, 3, -2, 0]);

% 3) Size coercion: `(1,:) double` reshapes a `3x1` column input into `1x3` row:
col_in = [10; 20; 30];
out_reshaped_row = as_row_vec(col_in);
out_reshaped_sz  = size(out_reshaped_row);

% 4) Fixed `(2,2) double` accepts `2x2` input and rejects `1x3` input:
out_valid_2x2 = sum_2x2([1, 2; 3, 4]);

bad_size_caught = false;
try
    unused_val = sum_2x2([1, 2, 3]); %#ok<NASGU>
catch ME
    bad_size_caught = isa(ME, 'MException') && ~isempty(ME.message);
end
out_bad_size_caught = bad_size_caught;

function vec = dep_defaults(a, b, c)
    arguments
        a (1,1) double = 3
        b (1,1) double = 2 * a
        c (1,1) double = a + b + 1
    end
    vec = [a, b, c];
end

function [d_out, i_out, l_out] = coerce_classes(d, i, l)
    arguments
        d (1,:) double
        i (1,:) int32
        l (1,:) logical
    end
    d_out = d;
    i_out = i;
    l_out = l;
end

function r = as_row_vec(v)
    arguments
        v (1,:) double
    end
    r = v;
end

function s = sum_2x2(M)
    arguments
        M (2,2) double
    end
    s = sum(M(:));
end
