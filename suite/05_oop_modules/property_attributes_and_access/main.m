% @tags: classdef, properties, constant, access-control, setaccess-private
% Constant properties, default property expressions, SetAccess = private,
% Access = protected read/write in subclass, and runtime enforcement via try/catch.

v_def = VaultItem();
out_const = [VaultItem.SCHEMA_VER, VaultItem.FEE_BP, v_def.SCHEMA_VER];
out_def_label = v_def.Label;
out_def_num = [v_def.DailyQuota, v_def.Balance, v_def.OpsCount, v_def.saltedChecksum()];

v1 = VaultItem('primary', 100, 20);
v1 = v1.deposit(50);
v1 = v1.deposit(25);
out_v1 = [v1.Balance, v1.OpsCount, v1.saltedChecksum()];

av = AuditedVaultItem('audited', 200, 30, 7);
av = av.deposit(40);
av = av.rotateSalt(5);
out_audit = [av.Balance, av.OpsCount, av.auditDigest()];

caught_priv_write = false;
try
    v1.Balance = 9999;
catch
    caught_priv_write = true;
end

caught_prot_read = false;
try
    leak = v1.SecretSalt; %#ok<NASGU>
catch
    caught_prot_read = true;
end

caught_prot_write = false;
try
    v1.SecretSalt = 0;
catch
    caught_prot_write = true;
end

caught_const_write = false;
try
    v1.SCHEMA_VER = 99;
catch
    caught_const_write = true;
end

out_access_enforced = [caught_priv_write, caught_prot_read, caught_prot_write, caught_const_write];
out_v1_unchanged = v1.Balance;
