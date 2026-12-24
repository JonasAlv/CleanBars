local _, ns = ...
local _G = getfenv(0)
local format = string.format
local BUTTON_SIZE = 30
local BUTTON_BORDER_SCALE = (66/36) * BUTTON_SIZE
local KeyBound = LibStub('LibKeyBound-1.0')
local ButtonFacade = LibStub('LibButtonFacade', true)
local InCombatLockdown = InCombatLockdown

local ClassButton = CleanBars:CreateClass('CheckButton', CleanBars.BindableButton)

function ClassButton:New(id)
    return self:Restore(id) or self:Create(id)
end

function ClassButton:Create(id)
    local name = format('CleanBarsClassButton%d', id)

    local template = not ns.isVanilla and 'SecureActionButtonTemplate' or nil
    local b = self:Bind(CreateFrame('CheckButton', name, nil, template))
    b:SetWidth(BUTTON_SIZE)
    b:SetHeight(BUTTON_SIZE)
    b:SetID(id)

    b.icon = b:CreateTexture(name .. 'Icon', 'BACKGROUND')
    b.icon:SetAllPoints(b)

    b:SetNormalTexture('Interface\\Buttons\\UI-Quickslot2')
    
    local nt = b:GetNormalTexture()
    nt:ClearAllPoints()
    nt:SetPoint('CENTER', 0, -1)
    nt:SetWidth(BUTTON_BORDER_SCALE)
    nt:SetHeight(BUTTON_BORDER_SCALE)
    _G[name .. 'NormalTexture'] = nt

    b:SetPushedTexture('Interface\\Buttons\\UI-Quickslot-Depress')
    b:SetHighlightTexture('Interface\\Buttons\\ButtonHilight-Square')
    b:SetCheckedTexture('Interface\\Buttons\\CheckButtonHilight')

    b.hotkey = b:CreateFontString(name .. 'HotKey', 'ARTWORK')
    b.hotkey:SetFontObject('NumberFontNormalSmallGray')
    b.hotkey:SetPoint('TOPRIGHT', 2, -2)
    b.hotkey:SetJustifyH('RIGHT')
    b.hotkey:SetWidth(BUTTON_SIZE)
    b.hotkey:SetHeight(10)

    b.cooldown = CreateFrame('Cooldown', name .. 'Cooldown', b, 'CooldownFrameTemplate')
    b.cooldown:SetAllPoints(b)

    if not InCombatLockdown() then
        b:SetAttribute('type', 'spell')
    end
    
    b:SetScript('PostClick', b.PostClick)
    b:SetScript('OnEvent', b.OnEvent)
    b:SetScript('OnEnter', b.OnEnter)
    b:SetScript('OnLeave', b.OnLeave)
    b:SetScript('OnShow', b.UpdateEvents)
    b:SetScript('OnHide', b.UpdateEvents)

    b:UpdateSpell()
    b:UpdateEvents()
    b:UpdateHotkey()

    if ButtonFacade then
        ButtonFacade:Group('CleanBars', 'Class Bar'):AddButton(b)
    else
        b.icon:SetTexCoord(0.06, 0.94, 0.06, 0.94)
        b:GetNormalTexture():SetVertexColor(1, 1, 1, 0.5)
    end

    return b
end

function ClassButton:Restore(id)
    local unused = self.unused
    if unused then
        local b = unused[id]
        if b then
            unused[id] = nil
            if not InCombatLockdown() then
                b:Show()
            end
            return b
        end
    end
end

function ClassButton:Free()
    local unused = ClassButton.unused or {}
    unused[self:GetID()] = self
    ClassButton.unused = unused

    if not InCombatLockdown() then
        self:SetParent(nil)
        self:Hide()
    end
end

function ClassButton:UpdateEvents()
    if self:IsShown() then
        self:RegisterEvent('UPDATE_SHAPESHIFT_FORMS')
        self:RegisterEvent('PLAYER_ENTERING_WORLD')
        self:RegisterEvent('SPELL_UPDATE_COOLDOWN')
        self:RegisterEvent('SPELL_UPDATE_USABLE')
        self:RegisterEvent('UNIT_AURA')
        self:RegisterEvent('UPDATE_BINDINGS')
    else
        self:UnregisterAllEvents()
    end
end

function ClassButton:OnEvent(event, arg1)
    if event == 'UPDATE_BINDINGS' then
        self:UpdateHotkey()
    elseif event == 'UPDATE_SHAPESHIFT_FORMS' and (self:GetID() > (GetNumShapeshiftForms() or 0)) then
        if not InCombatLockdown() then
            self:Hide()
        end
    elseif event == 'UNIT_AURA' then
        if arg1 == 'player' then
            self:Update()
        end
    else
        self:Update()
    end
end

function ClassButton:OnEnter()
    if CleanBars:ShowTooltips() then
        if GetCVar('UberTooltips') == '1' then
            GameTooltip_SetDefaultAnchor(GameTooltip, self)
        else
            GameTooltip:SetOwner(self, 'ANCHOR_RIGHT')
        end
        GameTooltip:SetShapeshift(self:GetID())
    end
    KeyBound:Set(self)
end

function ClassButton:OnLeave()
    GameTooltip:Hide()
end

function ClassButton:PostClick()
    self:SetChecked(not self:GetChecked())
end

function ClassButton:Update()
    local texture, name, isActive, isCastable = GetShapeshiftFormInfo(self:GetID())
    self:SetChecked(isActive)

    local icon = self.icon
    icon:SetTexture(texture)
    if isCastable then
        icon:SetVertexColor(1, 1, 1)
    else
        icon:SetVertexColor(0.4, 0.4, 0.4)
    end

    if texture then
        local start, duration, enable = GetShapeshiftFormCooldown(self:GetID())
        CooldownFrame_SetTimer(self.cooldown, start, duration, enable)
    else
        CooldownFrame_SetTimer(self.cooldown, 0, 0, 0)
    end
end

function ClassButton:UpdateSpell()
    if not InCombatLockdown() then
        self:SetAttribute('spell', select(2, GetShapeshiftFormInfo(self:GetID())))
    end
    self:Update()
end

local ClassBar = CleanBars:CreateClass('Frame', CleanBars.Frame)
CleanBars.ClassBar  = ClassBar

function ClassBar:New()
    local f = self.super.New(self, 'class')
    f:SetScript('OnEvent', f.UpdateForms)
    f:RegisterEvent('UPDATE_SHAPESHIFT_FORMS')
    f:UpdateForms()

    return f
end

function ClassBar:GetDefaults()
    return {
        point = 'BOTTOM',
        x = -180,
        y = 144,
        anchor = '3TL',
        spacing = 2
    }
end

function ClassBar:Free()
    self:UnregisterAllEvents()
    self.super.Free(self)
end

function ClassBar:LoadButtons()
    self:UpdateForms()
end

function ClassBar:AddButton(i)
    local b = ClassButton:New(i)
    if not InCombatLockdown() then
        b:SetParent(self.header)
    end
    self.buttons[i] = b

    return b
end

function ClassBar:RemoveButton(i)
    local b = self.buttons[i]
    self.buttons[i] = nil
    b:Free()
end

function ClassBar:UpdateForms()
    local numForms = GetNumShapeshiftForms() or 0
    
    for i = 1, numForms do
        local b = self.buttons[i]
        
        if not b then
            if not InCombatLockdown() then
                b = self:AddButton(i)
            end
        end
        
        if b then
            b:UpdateSpell()
            if not InCombatLockdown() then
                b:Show()
            end
        end
    end
    
    if not InCombatLockdown() then
        self:SetNumButtons(numForms)
    end
end