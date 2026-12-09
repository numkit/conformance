% @tags: cell, indexing, deletion, deal, csl
% Cell smooth-paren `C(...)` vs curly-brace `C{...}` assignment and the
% classic deletion `C(2) = []` (shrinks cell) vs `C{2} = []` (clears content) trap.

% 1) Smooth-paren slice assignment vs curly-brace CSL deal assignment:
C = {1, 2, 3, 4};
C(1:2) = {10, 20};
out_after_paren_assign = C;

[C{2:3}] = deal(200, 300);
out_after_brace_deal = C;

% Scalar cell expansion via smooth parens:
C_bcast = cell(1, 3);
C_bcast(1:3) = {77};
out_paren_scalar_expand = C_bcast;

% 2) Classic MATLAB trap: `C(2) = []` vs `C{2} = []`:
C_del = {'alpha', 'beta', 'gamma', 'delta'};
C_del(2) = [];
out_paren_del_cell = C_del;          % 1x3 cell {'alpha', 'gamma', 'delta'}
out_paren_del_sz   = size(C_del);

C_clr = {'alpha', 'beta', 'gamma', 'delta'};
C_clr{2} = [];
out_brace_clr_cell    = C_clr;       % 1x4 cell {'alpha', [], 'gamma', 'delta'}
out_brace_clr_sz      = size(C_clr);
out_brace_clr_2_empty = isempty(C_clr{2}) && isa(C_clr{2}, 'double');

% 3) 2D cell column deletion vs content assignment:
M = {'a', 'b', 'c'; 'd', 'e', 'f'};
M(:, 2) = [];
out_2d_cell_coldel = M;              % 2x2 cell

% 4) Assigning non-cell RHS to smooth-paren cell index throws error:
try
    C_bad = {1, 2};
    C_bad(1) = 99; %#ok<NASGU>
    out_err_paren_noncell = false;
catch
    out_err_paren_noncell = true;
end
