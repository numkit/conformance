% @tags: private-folder, scoping, package, visibility
% Verifies that functions in private/ are callable from sibling functions in
% their parent folder (both top-level and inside +modpriv/), while remaining
% inaccessible outside that parent folder.

out_public_calc = public_api_calc(5);   % 2 * (25 + 15 - 7) + 1 = 67
out_pkg_entry = modpriv.entry(6);       % (6 + 4) * (6 - 1) + 100 = 150

blocked_unqualified = false;
try
    bad1 = hidden_step(6); %#ok<NASGU>
catch
    blocked_unqualified = true;
end

blocked_pkg_qualified = false;
try
    bad2 = modpriv.hidden_step(6); %#ok<NASGU>
catch
    blocked_pkg_qualified = true;
end

out_isolated = [blocked_unqualified, blocked_pkg_qualified];
