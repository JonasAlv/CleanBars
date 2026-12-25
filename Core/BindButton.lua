local _, ns = ...
local _G = getfenv(0)
local format = string.format
local select = select
local GetBindingKey = GetBindingKey
local GetBindingText = GetBindingText
local SetBinding = SetBinding
local SetBindingClick = SetBindingClick
local InCombatLockdown = InCombatLockdown

local BindableButton = CleanBars:CreateClass('CheckButton')
CleanBars.BindableButton = BindableButton

local KeyBound = LibStub('LibKeyBound-1.0')

function BindableButton:UpdateHotkey(buttonType)
    local key = BindableButton.GetHotkey(self, buttonType)
    local hotkeyText = _G[self:GetName() .. 'HotKey']
    
    if not hotkeyText then return end

    if key ~= '' and CleanBars:ShowBindingText() then
        hotkeyText:SetText(key)
        hotkeyText:Show()
    else
        hotkeyText:SetText('') 
        hotkeyText:Hide()
    end
end

function BindableButton:GetHotkey(buttonType)
    local key = BindableButton.GetBlizzBindings(self, buttonType) or BindableButton.GetClickBindings(self)
    return key and KeyBound:ToShortKey(key) or ''
end

local function vanillaBindingName(btn)
    if not ns.isVanilla or not btn then return nil end
    local id = btn.vanillaBindingID or btn.cleanBarsActionID or btn:GetID()
    if not id or id < 1 or id > 72 then return nil end
    if id <= 12 then
        return 'ACTIONBUTTON' .. id
    elseif id <= 24 then
        return 'MULTIACTIONBAR1BUTTON' .. (id - 12)
    elseif id <= 36 then
        return 'MULTIACTIONBAR3BUTTON' .. (id - 24)
    elseif id <= 48 then
        return 'MULTIACTIONBAR4BUTTON' .. (id - 36)
    elseif id <= 60 then
        return 'MULTIACTIONBAR2BUTTON' .. (id - 48)
    end
    return nil
end

function BindableButton:GetBlizzBindings(buttonType)
    local bType = buttonType or self.buttonType
    if bType then
        local id = (self.GetAttribute and self:GetAttribute('bindingid')) or self.vanillaBindingID or self:GetID()
        return GetBindingKey(bType .. id)
    end
    local vanillaName = vanillaBindingName(self)
    if vanillaName then
        return GetBindingKey(vanillaName)
    end
end

function BindableButton:GetClickBindings()
    return GetBindingKey(format('CLICK %s:LeftButton', self:GetName()))
end

local function getKeyStrings(...)
    local keys
    for i = 1, select('#', ...) do
        local key = select(i, ...)
        if keys then
            keys = keys .. ", " .. GetBindingText(key, "KEY_")
        else
            keys = GetBindingText(key, "KEY_")
        end
    end
    return keys
end

function BindableButton:GetBindings()
    local blizzKeys = getKeyStrings(BindableButton.GetBlizzBindings(self))
    local clickKeys = getKeyStrings(BindableButton.GetClickBindings(self))

    if blizzKeys then
        if clickKeys then
            return blizzKeys .. ', ' .. clickKeys
        end
        return blizzKeys
    else
        return clickKeys
    end
end

function BindableButton:SetKey(key)
    if InCombatLockdown() then return end
    
    if self.buttonType then
        local id = (self.GetAttribute and self:GetAttribute('bindingid')) or self.vanillaBindingID or self:GetID()
        SetBinding(key, self.buttonType .. id)
    else
        local vanillaName = vanillaBindingName(self)
        if vanillaName then
            SetBinding(key, vanillaName)
        else
            SetBindingClick(key, self:GetName(), 'LeftButton')
        end
    end
end

local function ClearBindings(...)
    for i = 1, select('#', ...) do
        SetBinding(select(i, ...), nil)
    end
end

function BindableButton:ClearBindings()
    if InCombatLockdown() then return end
    ClearBindings(BindableButton.GetBlizzBindings(self))
    ClearBindings(BindableButton.GetClickBindings(self))
end