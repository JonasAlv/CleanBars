local _, ns = ...
local _G = getfenv(0)

local _, _, _, toc = GetBuildInfo()
ns.isVanilla = (tonumber(toc) or 11200) < 20000

if not ns.isVanilla then
    return
end

if not _G.InCombatLockdown then
    _G.InCombatLockdown = function()
        return false
    end
end

if not _G.RegisterStateDriver then
    _G.RegisterStateDriver = function() end
end

if not _G.UnregisterStateDriver then
    _G.UnregisterStateDriver = function() end
end

if not _G.CanExitVehicle then
    _G.CanExitVehicle = function()
        return false
    end
end

if not _G.IsVehicleAimAngleAdjustable then
    _G.IsVehicleAimAngleAdjustable = function()
        return false
    end
end

if not _G.UIPARENT_MANAGED_FRAME_POSITIONS then
    _G.UIPARENT_MANAGED_FRAME_POSITIONS = {}
end

if not _G.SHIFT_KEY_TEXT then
    _G.SHIFT_KEY_TEXT = 'SHIFT'
end

if not _G.CTRL_KEY_TEXT then
    _G.CTRL_KEY_TEXT = 'CTRL'
end

if not _G.ALT_KEY_TEXT then
    _G.ALT_KEY_TEXT = 'ALT'
end

if not _G.AUTO_SELF_CAST_KEY_TEXT then
    _G.AUTO_SELF_CAST_KEY_TEXT = 'Self Cast Key'
end
