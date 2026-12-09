% @tags: table, indexing, filtering, properties
% Core `table` construction, dot variable access, `{}` numeric matrix extraction,
% logical row filtering, computed variable addition, and metadata properties.
% (Extracted into primitive/string/cell `out_*` variables for snapshot capture.)

Name   = ["Alice"; "Bob"; "Cara"; "Dan"];
Age    = [22; 35; 29; 41];
Score  = [88.5; 92.0; 79.5; 95.0];
Active = [true; false; true; true];

T = table(Name, Age, Score, Active, 'RowNames', {'r1', 'r2', 'r3', 'r4'});

out_table_cls  = class(T);
out_table_size = size(T);
out_table_hw   = [height(T), width(T)];
out_var_names  = T.Properties.VariableNames;
out_row_names  = T.Properties.RowNames;

% Dot access returns the underlying column vector:
out_col_age  = T.Age;
out_col_name = T.Name;

% Brace `{}` indexing extracts homogeneous columns into a single matrix:
out_brace_all_num = T{:, {'Age', 'Score'}};
out_brace_named   = T{{'r2', 'r4'}, {'Age', 'Score'}};

% Logical row filtering via subtable `()` indexing:
T_over25 = T(T.Age > 25, :);
out_filt_size   = size(T_over25);
out_filt_names  = T_over25.Name;
out_filt_scores = T_over25.Score;

% Appending a new computed variable via dot assignment:
T.Adjusted = T.Score + 5.0 * double(T.Active);
out_adjusted  = T.Adjusted;
out_new_width = width(T);
out_new_vars  = T.Properties.VariableNames;
