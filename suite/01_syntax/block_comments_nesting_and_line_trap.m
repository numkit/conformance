% @tags: lexer, comments, block-comments, nesting
% Multiline `%{ ... %}` block comments (including leading/trailing whitespace
% on delimiter lines), nested block comments, and the single-line `%{ text` trap.

% 1) Standard multiline block comment (with optional whitespace on `%{` / `%}` lines):
v_basic = 10;
%{
v_basic = -999;
%}
    %{   
    v_basic = -888;
    %}   
v_basic = v_basic + 5;
out_basic = v_basic; % 15

% 2) Nested block comments (`%{` inside `%{ ... %}` requires a matching `%}` for each level):
%    A non-nesting lexer would prematurely close the comment at the inner `%}`
%    and execute `v_nested = -333;`.
v_nested = 20;
%{
v_nested = -111;
    %{
    v_nested = -222;
    %}
v_nested = -333;
%}
v_nested = v_nested + 7;
out_nested = v_nested; % 27

% 3) Famous MATLAB lexer trap: `%{` followed by non-whitespace on the same line
%    is treated as an ordinary single-line `%` comment and does NOT open a block
%    comment — the very next line executes normally and requires NO `%}`!
v_trap = 100;
%{ non-whitespace on same line means single-line comment ONLY!
v_trap = v_trap + 23;
v_trap = v_trap * 2; %{ trailing inline comment starting with percent-brace
v_trap = v_trap + 4;
out_line_trap = v_trap; % (100 + 23) * 2 + 4 = 250
