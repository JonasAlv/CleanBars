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

if not _G.ALT_KEY then
    _G.ALT_KEY = 'ALT'
end

if not _G.CTRL_KEY then
    _G.CTRL_KEY = 'CTRL'
end

if not _G.SHIFT_KEY then
    _G.SHIFT_KEY = 'SHIFT'
end

if not _G.NONE_KEY then
    _G.NONE_KEY = 'None'
end

if not _G.InterfaceOptions_AddCategory then
    _G.InterfaceOptions_AddCategory = function() end
end

if not _G.GetModifiedClick then
    _G.GetModifiedClick = function()
        return 'NONE'
    end
end

if not _G.SetModifiedClick then
    _G.SetModifiedClick = function() end
end

if not _G.SaveBindings then
    _G.SaveBindings = function() end
end

if not _G.GetCurrentBindingSet then
    _G.GetCurrentBindingSet = function()
        return 1
    end
end

if _G.UIDropDownMenu_SetWidth then
    local origSetWidth = _G.UIDropDownMenu_SetWidth
    _G.UIDropDownMenu_SetWidth = function(a, b, ...)
        if type(a) == 'table' and type(b) == 'number' then
            return origSetWidth(b, a, ...)
        end
        return origSetWidth(a, b, ...)
    end
end

if _G.UIDropDownMenu_SetText then
    local origSetText = _G.UIDropDownMenu_SetText
    _G.UIDropDownMenu_SetText = function(a, b, ...)
        if type(a) == 'table' and type(b) == 'string' then
            return origSetText(b, a, ...)
        end
        return origSetText(a, b, ...)
    end
end

if _G.ActionButton_GetPagedID then
    local origGetPagedID = _G.ActionButton_GetPagedID
    _G.ActionButton_GetPagedID = function(button)
        local btn = button or this
        if btn and btn.cleanBarsActionID then
            return btn.cleanBarsActionID
        end
        if not btn or not btn:GetParent() then
            local fallbackID = btn and btn.GetID and btn:GetID() or 1
            return fallbackID > 0 and fallbackID or 1
        end
        local id = origGetPagedID(btn)
        if not id or id < 1 then
            return 1
        end
        return id
    end
end

if _G.ActionButton_Update then
    local origUpdate = _G.ActionButton_Update
    _G.ActionButton_Update = function(button, ...)
        local btn = button or this
        if not btn or (btn.GetName and string.find(btn:GetName() or '', '^CleanBarsActionButton') and not btn.cleanBarsActionID) then
            return
        end
        return origUpdate(button, ...)
    end
end
