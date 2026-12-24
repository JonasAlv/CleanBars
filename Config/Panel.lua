local _, ns = ...
local Panel = CleanBars:CreateClass('Frame')
local _G = getfenv(0)
local CHECK_TEMPLATE = ns.isVanilla and 'OptionsCheckButtonTemplate' or 'InterfaceOptionsCheckButtonTemplate'
local SMALL_CHECK_TEMPLATE = ns.isVanilla and 'OptionsCheckButtonTemplate' or 'InterfaceOptionsSmallCheckButtonTemplate'

function Panel:New(name, title, subtitle, parent)
    local f = self:Bind(CreateFrame('Frame', name, UIParent))
    f.name = title
    f.parent = parent
    
    local text = f:CreateFontString(nil, 'ARTWORK', 'GameFontNormalLarge')
    text:SetPoint('TOPLEFT', 16, -16)
    text:SetText(title)

    local subtext = f:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
    subtext:SetHeight(32)
    subtext:SetPoint('TOPLEFT', text, 'BOTTOMLEFT', 0, -8)
    subtext:SetPoint('RIGHT', f, -32, 0)
    subtext:SetNonSpaceWrap(true)
    subtext:SetJustifyH('LEFT')
    subtext:SetJustifyV('TOP')
    subtext:SetText(subtitle)
    
    InterfaceOptions_AddCategory(f)

    return f
end

function Panel:NewCheckButton(id, text)
    local b = CreateFrame('CheckButton', self:GetName() .. 'Check' .. id, self, CHECK_TEMPLATE)
    _G[b:GetName() .. 'Text']:SetText(text)

    local prev = self.lastControl
    if prev then
        b:SetPoint('TOPLEFT', prev, 'BOTTOMLEFT', 0, -8)
    else
        b:SetPoint('TOPLEFT', 16, -80)
    end
    self.lastControl = b

    return b
end

function Panel:NewSmallCheckButton(id, text)
    local b = CreateFrame('CheckButton', self:GetName() .. 'CheckSmall' .. id, self, SMALL_CHECK_TEMPLATE)
    _G[b:GetName() .. 'Text']:SetText(text)

    local prev = self.lastControl
    if prev then
        b:SetPoint('TOPLEFT', prev, 'BOTTOMLEFT', 0, -4)
    else
        b:SetPoint('TOPLEFT', 24, -80)
    end
    self.lastControl = b

    return b
end

function Panel:NewSecureCheckButton(id, text, template)
    local fullTemplate = ns.isVanilla and CHECK_TEMPLATE or (CHECK_TEMPLATE .. ',' .. template)
    local b = CreateFrame('CheckButton', self:GetName() .. 'SecureCheck' .. id, self, fullTemplate)
    _G[b:GetName() .. 'Text']:SetText(text)

    local prev = self.lastControl
    if prev then
        b:SetPoint('TOPLEFT', prev, 'BOTTOMLEFT', 0, -8)
    else
        b:SetPoint('TOPLEFT', 16, -80)
    end
    self.lastControl = b

    return b
end

function Panel:NewDropdown(id, text)
    local f = CreateFrame('Frame', self:GetName() .. 'Drop' .. id, self, 'UIDropDownMenuTemplate')

    local displayLabel = f:CreateFontString(nil, 'BACKGROUND', 'GameFontNormalSmall')
    displayLabel:SetPoint('BOTTOMLEFT', f, 'TOPLEFT', 21, 0)
    displayLabel:SetText(text)

    local prev = self.lastControl
    if prev then
        f:SetPoint('TOPLEFT', prev, 'BOTTOMLEFT', -14, -20)
    else
        f:SetPoint('TOPLEFT', 2, -100)
    end
    self.lastControl = f

    return f
end

function Panel:NewButton(text, width, height)
    local id = tostring(text):gsub('[^%w]', '')
    local b = CreateFrame('Button', self:GetName() .. 'Btn' .. id, self, 'UIPanelButtonTemplate')
    b:SetText(text)
    b:SetWidth(width)
    b:SetHeight(height or width)

    return b
end

do
    local name, desc = select(2, GetAddOnInfo('CleanBars'))
    CleanBars.Options = Panel:New('CleanBarsOptions', name, desc, nil)
end