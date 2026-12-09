classdef VaultItem
    properties (Constant)
        SCHEMA_VER = 4
        FEE_BP = 25
    end
    properties
        Label = 'vault-std'
        DailyQuota = 12 * 25
    end
    properties (SetAccess = private)
        Balance = 0
        OpsCount = 0
    end
    properties (Access = protected)
        SecretSalt = 137
    end
    methods
        function obj = VaultItem(label, initBal, salt)
            if nargin >= 1
                obj.Label = label;
            end
            if nargin >= 2
                obj.Balance = initBal;
            end
            if nargin >= 3
                obj.SecretSalt = salt;
            end
        end

        function obj = deposit(obj, amount)
            obj.Balance = obj.Balance + amount;
            obj.OpsCount = obj.OpsCount + 1;
        end

        function c = saltedChecksum(obj)
            c = obj.Balance + obj.SecretSalt * 3;
        end
    end
end
