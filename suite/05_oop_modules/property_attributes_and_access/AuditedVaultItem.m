classdef AuditedVaultItem < VaultItem
    properties
        AuditorId = 1
    end
    methods
        function obj = AuditedVaultItem(label, initBal, salt, auditorId)
            if nargin < 1
                label = 'vault-std';
            end
            if nargin < 2
                initBal = 0;
            end
            if nargin < 3
                salt = 137;
            end
            obj@VaultItem(label, initBal, salt);
            if nargin >= 4
                obj.AuditorId = auditorId;
            end
        end

        function obj = rotateSalt(obj, deltaSalt)
            obj.SecretSalt = obj.SecretSalt + deltaSalt;
        end

        function code = auditDigest(obj)
            code = obj.SecretSalt * 10 + obj.Balance + obj.AuditorId;
        end
    end
end
