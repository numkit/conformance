% @tags: parser, anonymous-functions, closures, feval
% Anonymous function syntax edges: curried/nested handles, zero-arg handles,
% capture-by-value at construction time, and handles in cell/struct literals.

% Nested curried anonymous functions:
add_curried = @(x) @(y) x + y;
add5 = add_curried(5);
out_curried = [add5(3), add5(-2), feval(add_curried(10), 25)];

% Zero-argument anonymous function:
const_fn = @() 42;
out_zero_arg = [const_fn(), feval(const_fn)];
out_fn_class = class(const_fn);

% Value snapshot semantics at anonymous function creation:
factor = 10;
scale_fn = @(v) v * factor;
factor = 999; %#ok<NASGU>
out_captured = scale_fn([1, 2, 3]); % [10, 20, 30]

% Anonymous functions inside cell literals:
cell_fns = {@(x) x + 1, @(x) x * 3, @(x, y) x.^2 + y};
out_from_cell = [cell_fns{1}(7), cell_fns{2}(7), cell_fns{3}(4, 5)];

% Anonymous functions inside struct fields:
st = struct('inc', @(z) z + 1, 'sq', @(z) z.^2);
out_from_struct = st.sq(st.inc([1, 2, 3, 4]));

% Immediately evaluated anonymous function via feval:
out_feval_direct = feval(@(a, b, c) a * b - c, 6, 7, 2);
