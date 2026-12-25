local _, ns = ...
local L = ns.ConfigLocale
local _G = getfenv(0)

local CleanBars = LibStub("AceAddon-3.0"):GetAddon("CleanBars")
local Options = CleanBars.Options

local function CombatBlock(self, revertFunc)
    if InCombatLockdown() then
        if revertFunc then 
            self:SetChecked(revertFunc()) 
        end
        CleanBars:Print("Can't change settings in combat.")
        return true
    end
    return false
end

local lock = Options:NewButton(L.EnterConfigMode, 136, 22)
lock:SetScript('OnClick', function(selfBtn)
    selfBtn = (type(selfBtn) == 'table' and selfBtn) or this or lock
    if CombatBlock(selfBtn) then return end
    CleanBars:ToggleLockedFrames()
    if InterfaceOptionsFrame then
        HideUIPanel(InterfaceOptionsFrame)
    end
end)
lock:SetPoint('TOPLEFT', 12, -72)

local bind = Options:NewButton(L.EnterBindingMode, 136, 22)
bind:SetScript('OnClick', function(selfBtn)
    selfBtn = (type(selfBtn) == 'table' and selfBtn) or this or bind
    if CombatBlock(selfBtn) then return end
    CleanBars:ToggleBindingMode()
    if InterfaceOptionsFrame then
        HideUIPanel(InterfaceOptionsFrame)
    end
end)
bind:SetPoint('LEFT', lock, 'RIGHT', 4, 0)

local stickyBars = Options:NewCheckButton('StickyBars', L.StickyBars)
stickyBars:SetScript('OnShow', function(selfBtn)
    selfBtn = (type(selfBtn) == 'table' and selfBtn) or this or stickyBars
    selfBtn:SetChecked(CleanBars:Sticky())
end)
stickyBars:SetScript('OnClick', function(selfBtn)
    selfBtn = (type(selfBtn) == 'table' and selfBtn) or this or stickyBars
    if CombatBlock(selfBtn, function() return CleanBars:Sticky() end) then return end
    CleanBars:SetSticky(selfBtn:GetChecked() and true or false)
end)
stickyBars:SetPoint('TOPLEFT', lock, 'BOTTOMLEFT', 0, -24)

local linkedOpacity = Options:NewSmallCheckButton('LinkedOpacity', L.LinkedOpacity)
linkedOpacity:SetScript('OnShow', function(selfBtn)
    selfBtn = (type(selfBtn) == 'table' and selfBtn) or this or linkedOpacity
    selfBtn:SetChecked(CleanBars:IsLinkedOpacityEnabled())
end)
linkedOpacity:SetScript('OnClick', function(selfBtn)
    selfBtn = (type(selfBtn) == 'table' and selfBtn) or this or linkedOpacity
    if CombatBlock(selfBtn, function() return CleanBars:IsLinkedOpacityEnabled() end) then return end
    CleanBars:SetLinkedOpacity(selfBtn:GetChecked() and true or false)
end)
linkedOpacity:SetPoint('TOP', stickyBars, 'BOTTOM', 8, -2)

local showMinimapButton = Options:NewCheckButton('ShowMinimapButton', L.ShowMinimapButton)
showMinimapButton:SetScript('OnShow', function(selfBtn)
    selfBtn = (type(selfBtn) == 'table' and selfBtn) or this or showMinimapButton
    selfBtn:SetChecked(CleanBars:ShowingMinimap())
end)
showMinimapButton:SetScript('OnClick', function(selfBtn)
    selfBtn = (type(selfBtn) == 'table' and selfBtn) or this or showMinimapButton
    if CombatBlock(selfBtn, function() return CleanBars:ShowingMinimap() end) then return end
    CleanBars:SetShowMinimap(selfBtn:GetChecked() and true or false)
end)
showMinimapButton:SetPoint('TOP', linkedOpacity, 'BOTTOM', -8, -10)

local lockButtons = Options:NewCheckButton('LockActionButtons', L.LockActionButtons)
lockButtons:SetScript('OnShow', function(selfBtn)
    selfBtn = (type(selfBtn) == 'table' and selfBtn) or this or lockButtons
    selfBtn:SetChecked(LOCK_ACTIONBAR == '1')
end)
lockButtons:SetScript('OnClick', function(selfBtn, ...)
    selfBtn = (type(selfBtn) == 'table' and selfBtn) or this or lockButtons
    if CombatBlock(selfBtn, function() return LOCK_ACTIONBAR == '1' end) then return end
    local btn = _G['InterfaceOptionsActionBarsPanelLockActionBars']
    if btn then
        btn:Click(...)
    else
        LOCK_ACTIONBAR = selfBtn:GetChecked() and '1' or '0'
    end
end)
lockButtons:SetPoint('TOP', showMinimapButton, 'BOTTOM', 0, -10)

local showEmpty = Options:NewCheckButton('ShowEmptyButtons', L.ShowEmptyButtons)
showEmpty:SetScript('OnShow', function(selfBtn)
    selfBtn = (type(selfBtn) == 'table' and selfBtn) or this or showEmpty
    selfBtn:SetChecked(CleanBars:ShowGrid())
end)
showEmpty:SetScript('OnClick', function(selfBtn)
    selfBtn = (type(selfBtn) == 'table' and selfBtn) or this or showEmpty
    if CombatBlock(selfBtn, function() return CleanBars:ShowGrid() end) then return end
    CleanBars:SetShowGrid(selfBtn:GetChecked() and true or false)
end)
showEmpty:SetPoint('TOP', lockButtons, 'BOTTOM', 0, -10)

local showBindings = Options:NewCheckButton('ShowBindingText', L.ShowBindingText)
showBindings:SetScript('OnShow', function(selfBtn)
    selfBtn = (type(selfBtn) == 'table' and selfBtn) or this or showBindings
    selfBtn:SetChecked(CleanBars:ShowBindingText())
end)
showBindings:SetScript('OnClick', function(selfBtn)
    selfBtn = (type(selfBtn) == 'table' and selfBtn) or this or showBindings
    if CombatBlock(selfBtn, function() return CleanBars:ShowBindingText() end) then return end
    CleanBars:SetShowBindingText(selfBtn:GetChecked() and true or false)
end)
showBindings:SetPoint('TOP', showEmpty, 'BOTTOM', 0, -10)

local showMacros = Options:NewCheckButton('ShowMacroText', L.ShowMacroText)
showMacros:SetScript('OnShow', function(selfBtn)
    selfBtn = (type(selfBtn) == 'table' and selfBtn) or this or showMacros
    selfBtn:SetChecked(CleanBars:ShowMacroText())
end)
showMacros:SetScript('OnClick', function(selfBtn)
    selfBtn = (type(selfBtn) == 'table' and selfBtn) or this or showMacros
    if CombatBlock(selfBtn, function() return CleanBars:ShowMacroText() end) then return end
    CleanBars:SetShowMacroText(selfBtn:GetChecked() and true or false)
end)
showMacros:SetPoint('TOP', showBindings, 'BOTTOM', 0, -10)

local showTooltips = Options:NewCheckButton('ShowTooltips', L.ShowTooltips)
showTooltips:SetScript('OnShow', function(selfBtn)
    selfBtn = (type(selfBtn) == 'table' and selfBtn) or this or showTooltips
    selfBtn:SetChecked(CleanBars:ShowTooltips())
end)
showTooltips:SetScript('OnClick', function(selfBtn)
    selfBtn = (type(selfBtn) == 'table' and selfBtn) or this or showTooltips
    if CombatBlock(selfBtn, function() return CleanBars:ShowTooltips() end) then return end
    CleanBars:SetShowTooltips(selfBtn:GetChecked() and true or false)
end)
showTooltips:SetPoint('TOP', showMacros, 'BOTTOM', 0, -10)

do
    local info = {}
    local function AddItem(text, value, func, checked, arg1)
        info.text = text
        info.func = func
        info.value = value
        info.checked = checked
        info.arg1 = arg1
        UIDropDownMenu_AddButton(info)
    end

    local function AddClickActionSelector(self, id, name, action)
        local dd = self:NewDropdown(id, name)

        dd:SetScript('OnShow', function(selfBox)
            selfBox = (type(selfBox) == 'table' and selfBox) or this or dd
            UIDropDownMenu_SetWidth(selfBox, 110)
            UIDropDownMenu_Initialize(selfBox, selfBox.Initialize)
            UIDropDownMenu_SetSelectedValue(selfBox, GetModifiedClick(action) or 'NONE')
        end)

        local function Item_OnClick(selfItem)
            selfItem = (type(selfItem) == 'table' and selfItem) or this
            if not selfItem then return end
            if InCombatLockdown() then
                CleanBars:Print("Can't change settings in combat.")
                return
            end
            SetModifiedClick(action, selfItem.value)
            UIDropDownMenu_SetSelectedValue(dd, selfItem.value)
            SaveBindings(GetCurrentBindingSet())
        end

        dd.Initialize = function()
            local selected = GetModifiedClick(action) or 'NONE'
            AddItem(ALT_KEY, 'ALT', Item_OnClick, 'ALT' == selected)
            AddItem(CTRL_KEY, 'CTRL', Item_OnClick, 'CTRL' == selected)
            AddItem(SHIFT_KEY, 'SHIFT', Item_OnClick, 'SHIFT' == selected)
            AddItem(NONE_KEY, 'NONE', Item_OnClick, 'NONE' == selected)
        end
        return dd
    end

    local function AddRightClickTargetSelector(self)
        local dd = self:NewDropdown('RightClickUnit', L.RightClickUnit)

        dd:SetScript('OnShow', function(selfBox)
            selfBox = (type(selfBox) == 'table' and selfBox) or this or dd
            UIDropDownMenu_SetWidth(selfBox, 110)
            UIDropDownMenu_Initialize(selfBox, selfBox.Initialize)
            UIDropDownMenu_SetSelectedValue(selfBox, CleanBars:GetRightClickUnit() or 'NONE')
        end)

        local function Item_OnClick(selfItem)
            selfItem = (type(selfItem) == 'table' and selfItem) or this
            if not selfItem then return end
            if InCombatLockdown() then
                CleanBars:Print("Can't change settings in combat.")
                return
            end
            CleanBars:SetRightClickUnit(selfItem.value ~= 'NONE' and selfItem.value or nil)
            UIDropDownMenu_SetSelectedValue(dd, selfItem.value)
        end

        dd.Initialize = function()
            local selected = CleanBars:GetRightClickUnit() or 'NONE'
            AddItem(L.RCUPlayer, 'player', Item_OnClick, 'player' == selected)
            AddItem(L.RCUFocus, 'focus', Item_OnClick, 'focus' == selected)
            AddItem(L.RCUToT, 'targettarget', Item_OnClick, 'targettarget' == selected)
            AddItem(NONE_KEY, 'NONE', Item_OnClick, 'NONE' == selected)
        end
        return dd
    end

    local function AddPossessBarSelector(self)
        local dd = self:NewDropdown('PossessBar', L.PossessBar)

        dd:SetScript('OnShow', function(selfBox)
            selfBox = (type(selfBox) == 'table' and selfBox) or this or dd
            UIDropDownMenu_SetWidth(selfBox, 110)
            UIDropDownMenu_Initialize(selfBox, selfBox.Initialize)
            local possessBar = CleanBars:GetPossessBar()
            UIDropDownMenu_SetSelectedValue(selfBox, possessBar and possessBar.id or 1)
        end)

        local function Item_OnClick(selfItem)
            selfItem = (type(selfItem) == 'table' and selfItem) or this
            if not selfItem then return end
            if InCombatLockdown() then
                CleanBars:Print("Can't change settings in combat.")
                return
            end
            CleanBars:SetPossessBar(selfItem.value)
            UIDropDownMenu_SetSelectedValue(dd, selfItem.value)
        end

        dd.Initialize = function()
            local possessBar = CleanBars:GetPossessBar()
            local selected = possessBar and possessBar.id or 1
            for i = 1, CleanBars:NumBars() do
                AddItem('Action Bar ' .. i, i, Item_OnClick, i == selected)
            end
        end
        return dd
    end

    if not ns.isVanilla then
        local quickMove = AddClickActionSelector(Options, 'QuickMoveKey', L.QuickMoveKey, 'PICKUPACTION')
        quickMove:ClearAllPoints()
        quickMove:SetPoint('TOPLEFT', stickyBars, 'TOPRIGHT', 160, -6)

        local rightClickUnit = AddRightClickTargetSelector(Options)
        rightClickUnit:ClearAllPoints()
        rightClickUnit:SetPoint('TOPLEFT', quickMove, 'BOTTOMLEFT', 0, -32)

        local possess = AddPossessBarSelector(Options)
        possess:ClearAllPoints()
        possess:SetPoint('TOPLEFT', rightClickUnit, 'BOTTOMLEFT', 0, -32)
    end
end

do
    local grid = CreateFrame('Frame', 'CleanBarsAlignmentGrid', UIParent)
    grid:SetAllPoints(UIParent)
    grid:SetFrameStrata('BACKGROUND')
    grid:Hide()
    
    grid.lines = {}
    
    grid.Build = function(self)
        for _, line in ipairs(self.lines) do line:Hide() end
        
        local w, h = UIParent:GetRight(), UIParent:GetTop()
        local size = 36
        local lineIndex = 1
        
        local function GetLine()
            local line = self.lines[lineIndex]
            if not line then
                line = self:CreateTexture(nil, 'BACKGROUND')
                self.lines[lineIndex] = line
            end
            lineIndex = lineIndex + 1
            line:Show()
            return line
        end

        local cx = GetLine()
        cx:SetTexture(0, 1, 1, 0.6)
        cx:SetPoint('TOP', UIParent, 'TOP', 0, 0)
        cx:SetPoint('BOTTOM', UIParent, 'BOTTOM', 0, 0)
        cx:SetWidth(1)

        local cy = GetLine()
        cy:SetTexture(0, 1, 1, 0.6)
        cy:SetPoint('LEFT', UIParent, 'LEFT', 0, 0)
        cy:SetPoint('RIGHT', UIParent, 'RIGHT', 0, 0)
        cy:SetHeight(1)

        local cols = math.floor(w / size / 2)
        local rows = math.floor(h / size / 2)

        for i = 1, cols do
            local right = GetLine()
            right:SetTexture(1, 1, 1, 0.15)
            right:SetPoint('TOP', UIParent, 'TOP', i * size, 0)
            right:SetPoint('BOTTOM', UIParent, 'BOTTOM', i * size, 0)
            right:SetWidth(1)

            local left = GetLine()
            left:SetTexture(1, 1, 1, 0.15)
            left:SetPoint('TOP', UIParent, 'TOP', -i * size, 0)
            left:SetPoint('BOTTOM', UIParent, 'BOTTOM', -i * size, 0)
            left:SetWidth(1)
        end

        for i = 1, rows do
            local up = GetLine()
            up:SetTexture(1, 1, 1, 0.15)
            up:SetPoint('LEFT', UIParent, 'LEFT', 0, i * size)
            up:SetPoint('RIGHT', UIParent, 'RIGHT', 0, i * size)
            up:SetHeight(1)

            local down = GetLine()
            down:SetTexture(1, 1, 1, 0.15)
            down:SetPoint('LEFT', UIParent, 'LEFT', 0, -i * size)
            down:SetPoint('RIGHT', UIParent, 'RIGHT', 0, -i * size)
            down:SetHeight(1)
        end
    end
    
    grid:RegisterEvent("DISPLAY_SIZE_CHANGED")
    grid:SetScript("OnEvent", grid.Build)
    grid:Build()
    
    hooksecurefunc(CleanBars, "SetLock", function(self, enable)
        if enable then
            grid:Hide()
        else
            grid:Show()
        end
    end)
end
