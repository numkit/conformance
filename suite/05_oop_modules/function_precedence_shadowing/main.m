% @tags: scoping, precedence, shadowing, local-functions
% Verifies MATLAB identifier resolution precedence:
%   variable > local function in current .m file > external .m file in folder.

[out_var_win, out_local_win] = precedence_driver(3);
out_ext_win = helper_target(3);
out_chain = [out_var_win, out_local_win, out_ext_win];
