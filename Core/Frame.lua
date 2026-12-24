local _, ns = ...
local Frame = CleanBars:CreateClass('Frame')
CleanBars.Frame = Frame

local FadeManager = CleanBars.FadeManager
local active = {}
local unused = {}

function Frame:New(id, tooltipText)
    local id = tonumber(id) or id
    local f = self:Restore(id) or self:Create(id)
    f:LoadSettings()
    f.buttons = {}
    f:SetTooltipText(tooltipText)

    active[id] = f
    return f
end

function Frame:Create(id)
    local f = self:Bind(CreateFrame('Frame', nil, UIParent))
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f.id = id

    if ns.isVanilla then
        f.header = CreateFrame('Frame', nil, f)
    else
        f.header = CreateFrame('Frame', nil, f, 'SecureHandlerStateTemplate')
        f.header:SetAttribute('_onstate-display', [[
            local newstate = newstate or 'show'
            if newstate == 'hide' then
                self:SetAttribute('frame-alpha', nil)
                self:Hide()
            else
                local stateAlpha = tonumber(newstate)
                if stateAlpha then
                    self:SetAttribute('frame-alpha', stateAlpha/100)
                else
                    self:SetAttribute('frame-alpha', nil)
                end
                self:Show()
            end
        ]])
    end
    f.header:SetAllPoints(f)

    f.drag = CleanBars.DragFrame:New(f)

    return f
end

function Frame:Restore(id)
    local f = unused[id]
    if f then
        unused[id] = nil
        return f
    end
end

function Frame:Free()
    active[self.id] = nil

    if not InCombatLockdown() and not ns.isVanilla then
        UnregisterStateDriver(self.header, 'display')
    end
    FadeManager:Remove(self)

    for i in pairs(self.buttons) do
        self:RemoveButton(i)
    end
    self.buttons = nil
    self.docked = nil

    self:ClearAllPoints()
    self:SetUserPlaced(nil)
    self.drag:Hide()
    self:Hide()

    unused[self.id] = self
end

function Frame:Delete()
    self:Free()
    CleanBars:SetFrameSets(self.id, nil)
end

function Frame:GetDefaults()
    return {}
end

function Frame:LoadSettings()
    local sets = CleanBars:GetFrameSets(self.id)
    
    if not sets then
        local defaults = self:GetDefaults()
        sets = {}
        if type(defaults) == 'table' then
            for k, v in pairs(defaults) do
                if type(v) == 'table' then
                    sets[k] = {}
                    for subK, subV in pairs(v) do
                        sets[k][subK] = subV
                    end
                else
                    sets[k] = v
                end
            end
        end
        sets = CleanBars:SetFrameSets(self.id, sets)
    end
    
    self.sets = sets
    self:Reposition()

    if self.sets.hidden then
        self:HideFrame()
    else
        self:ShowFrame()
    end

    if CleanBars:Locked() then
        self:Lock()
    else
        self:Unlock()
    end

    self:UpdateShowStates()
    self:UpdateAlpha()
    self:UpdateFader()
end

function Frame:LoadButtons()
    for i = 1, self:NumButtons() do
        self:AddButton(i)
    end
end

function Frame:AddButton(i)
    
end

function Frame:RemoveButton(i)
    local b = self.buttons and self.buttons[i]
    if b and b.Free then
        b:Free()
        self.buttons[i] = nil
    end
end

function Frame:UpdateButtonCount(numButtons)
    for i = numButtons + 1, #self.buttons do
        self:RemoveButton(i)
    end

    for i = #self.buttons + 1, numButtons do
        self:AddButton(i)
    end
end

function Frame:SetNumButtons(numButtons)
    self.sets.numButtons = numButtons
    self:UpdateButtonCount(self:NumButtons())
    self:Layout()
end

function Frame:NumButtons()
    return self.sets.numButtons or 0
end

function Frame:SetColumns(columns)
    self.sets.columns = columns ~= self:NumButtons() and columns or nil
    self:Layout()
end

function Frame:NumColumns()
    return self.sets.columns or self:NumButtons()
end

function Frame:SetSpacing(spacing)
    self.sets.spacing = spacing
    self:Layout()
end

function Frame:GetSpacing()
    return self.sets.spacing or 0
end

function Frame:SetPadding(w, h)
    self.sets.padW = w
    self.sets.padH = h or w
    self:Layout()
end

function Frame:GetPadding()
    return self.sets.padW or 0, self.sets.padH or self.sets.padW or 0
end

-- Layout direction assignment settings loops
function Frame:SetLeftToRight(isLeftToRight)
    local isRightToLeft = not isLeftToRight

    self.sets.isRightToLeft = isRightToLeft and true or nil
    self:Layout()
end

function Frame:GetLeftToRight()
    return not self.sets.isRightToLeft
end

function Frame:SetTopToBottom(isTopToBottom)
    local isBottomToTop = not isTopToBottom

    self.sets.isBottomToTop = isBottomToTop and true or nil
    self:Layout()
end

function Frame:GetTopToBottom()
    return not self.sets.isBottomToTop
end

function Frame:Layout()
    local width, height
    if #self.buttons > 0 then
        local cols = min(self:NumColumns(), #self.buttons)
        local rows = ceil(#self.buttons / cols)
        local pW, pH = self:GetPadding()
        local spacing = self:GetSpacing()
        local isLeftToRight = self:GetLeftToRight()
        local isTopToBottom = self:GetTopToBottom()

        local b = self.buttons[1]
        local w = b:GetWidth() + spacing
        local h = b:GetHeight() + spacing

        for i,b in pairs(self.buttons) do
            local col
            local row
            if isLeftToRight then
                col = (i-1) % cols
            else
                col = (cols-1) - (i-1) % cols
            end

            if isTopToBottom then
                row = ceil(i / cols) - 1
            else
                row = rows - ceil(i / cols)
            end

            b:ClearAllPoints()
            b:SetPoint('TOPLEFT', w*col + pW, -(h*row + pH))
        end

        width = w*cols - spacing + pW*2
        height = h*ceil(#self.buttons/cols) - spacing + pH*2
    else
        width = 30
        height = 30
    end

    self:SetWidth(max(width, 8))
    self:SetHeight(max(height, 8))
end

function Frame:GetScaledCoords(scale)
    local ratio = self:GetScale() / scale
    return (self:GetLeft() or 0) * ratio, (self:GetTop() or 0) * ratio
end

function Frame:SetFrameScale(scale, scaleAnchored)
    local x, y =  self:GetScaledCoords(scale)

    self.sets.scale = scale
    self:Rescale()

    if not self.sets.anchor then
        self:ClearAllPoints()
        self:SetPoint('TOPLEFT', self:GetParent(), 'BOTTOMLEFT', x, y)
        self:SavePosition()
    end

    if scaleAnchored then
        for _,f in self:GetAll() do
            if f:GetAnchor() == self then
                f:SetFrameScale(scale, true)
            end
        end
    end
end

function Frame:Rescale()
    self:SetScale(self:GetScale())
    self.drag:SetScale(self:GetScale())
end

function Frame:GetScale()
    return self.sets.scale or 1
end

function Frame:SetFrameAlpha(alpha)
    if alpha == 1 then
        self.sets.alpha = nil
    else
        self.sets.alpha = alpha
    end
    self:UpdateAlpha()
end

function Frame:GetFrameAlpha()
    return self.sets.alpha or 1
end

function Frame:SetFadeMultiplier(alpha)
    local alpha = alpha or 1
    if alpha == 1 then
        self.sets.fadeAlpha = nil
    else
        self.sets.fadeAlpha = alpha
    end
    self:UpdateAlpha()
    self:UpdateFader()
end

function Frame:GetFadeMultiplier()
    return self.sets.fadeAlpha or 1
end

function Frame:UpdateAlpha()
    self:SetAlpha(self:GetExpectedAlpha())
end

function Frame:GetExpectedAlpha()
    if CleanBars:IsLinkedOpacityEnabled() then
        local anchor = (self:GetAnchor())
        if anchor then
            return anchor:GetExpectedAlpha()
        end
    end

    local stateAlpha = self.header.GetAttribute and self.header:GetAttribute('frame-alpha')
    if stateAlpha then
        return stateAlpha
    end

    local alpha = self:GetFrameAlpha()
    local fadeMultiplier = self:GetFadeMultiplier()
    if fadeMultiplier >= 1 or self:IsFocus() then
        return alpha
    end
    return alpha * fadeMultiplier
end

local function isChildFocus(parent, focus)
    while focus do
        if focus == parent then
            return true
        end
        focus = focus:GetParent()
    end
    return false
end

if Frame.IsMouseOver then
    function Frame:IsFocus()
        if self:IsMouseOver(1, -1, -1, 1) then
            local focus = GetMouseFocus()
            return (focus == _G['WorldFrame']) or isChildFocus(self, focus)
        end
        return CleanBars:IsLinkedOpacityEnabled() and self:IsDockedFocus()
    end
else
    function Frame:IsFocus()
        if MouseIsOver(self, 1, -1, -1, 1) then
            local focus = GetMouseFocus()
            return (focus == _G['WorldFrame']) or isChildFocus(self, focus)
        end
        return CleanBars:IsLinkedOpacityEnabled() and self:IsDockedFocus()
    end
end

function Frame:IsDockedFocus()
    local docked = self.docked
    if docked then
        for _,f in pairs(docked) do
            if f:IsFocus()  then
                return true
            end
        end
    end
    return false
end

function Frame:ShowFrame()
    self.sets.hidden = nil
    self:Show()
    self:UpdateFader()
    self.drag:UpdateColor()
end

function Frame:HideFrame()
    self.sets.hidden = true
    self:Hide()
    self:UpdateFader()
    self.drag:UpdateColor()
end

function Frame:ToggleFrame()
    if self:FrameIsShown() then
        self:HideFrame()
    else
        self:ShowFrame()
    end
end

function Frame:FrameIsShown()
    return not self.sets.hidden
end

function Frame:SetShowStates(states)
    self.sets.showstates = states
    self:UpdateShowStates()
end

function Frame:GetShowStates()
    local states = self.sets.showstates

    if states then
        if states:sub(#states) == ']' then
            states = states .. 'show;hide'
            self.sets.showstates = states
        end
    end

    return states
end

function Frame:UpdateShowStates()
    if InCombatLockdown() then return end
    local showstates = self:GetShowStates()
    if showstates then
        if not ns.isVanilla then
            RegisterStateDriver(self.header, 'display', showstates)
        end
    else
        if not ns.isVanilla then
            UnregisterStateDriver(self.header, 'display')
        end
        self.header:Show()
    end
end

function Frame:Lock()
    self.drag:Hide()
end

function Frame:Unlock()
    self.drag:Show()
end

Frame.stickyTolerance = 16

function Frame:StickToEdge()
    local point, x, y = self:GetRelPosition()
    local s = self:GetScale()
    local w = self:GetParent():GetWidth()/s
    local h = self:GetParent():GetHeight()/s
    local rTolerance = self.stickyTolerance/s
    local changed = false

    if abs(x) <= rTolerance then
        x = 0
        changed = true
    end

    if abs(y) <= rTolerance then
        y = 0
        changed = true
    end

    local cX, cY = self:GetCenter()
    if y == 0 then
        if abs(cX - w/2) <= rTolerance*2 then
            if point == 'TOPLEFT' or point == 'TOPRIGHT' then
                point = 'TOP'
            else
                point = 'BOTTOM'
            end

            x = 0
            changed = true
        end
    elseif x == 0 then
        if abs(cY - h/2) <= rTolerance*2 then
            if point == 'TOPLEFT' or point == 'BOTTOMLEFT' then
                point = 'LEFT'
            else
                point = 'RIGHT'
            end

            y = 0
            changed = true
        end
    end

    if changed then
        self.sets.point = point
        self.sets.x = x
        self.sets.y = y

        self:ClearAllPoints()
        self:SetPoint(point, x, y)
    end
end

function Frame:ClearAnchor()
    local anchor, point = self:GetAnchor()
    if anchor and anchor.docked then
        for i,f in pairs(anchor.docked) do
            if f == self then
                tremove(anchor.docked, i)
                break
            end
        end
        if not next(anchor.docked) then
            anchor.docked = nil
        end
    end

    self.sets.anchor = nil
    self:UpdateFader()
end

function Frame:SetAnchor(anchor, point)
    self:ClearAnchor()

    if anchor.docked then
        local found = false
        for i,f in pairs(anchor.docked) do
            if f == self then
                found = i
                break
            end
        end
        if not found then
            tinsert(anchor.docked, self)
        end
    else
        anchor.docked = {self}
    end

    self.sets.anchor = anchor.id .. point
    self:UpdateFader()
end

function Frame:Stick()
    self:ClearAnchor()

    if CleanBars:Sticky() and not IsAltKeyDown() then
        for _, f in self:GetAll() do
            if f ~= self then
                local point = FlyPaper.Stick(self, f, self.stickyTolerance)
                if point then
                    self:SetAnchor(f, point)
                    break
                end
            end
        end

        if not self.sets.anchor then
            self:StickToEdge()
        end
    end

    self:SavePosition()
    self.drag:UpdateColor()
end

function Frame:Reanchor()
    local f, point = self:GetAnchor()
    if not(f and FlyPaper.StickToPoint(self, f, point)) then
        self:ClearAnchor()
        if not self:Reposition() then
            self:ClearAllPoints()
            self:SetPoint('CENTER')
        end
    else
        self:SetAnchor(f, point)
    end
    self.drag:UpdateColor()
end

function Frame:GetAnchor()
    local anchorString = self.sets.anchor
    if anchorString then
        local pointStart = #anchorString - 1
        return self:Get(anchorString:sub(1, pointStart - 1)), anchorString:sub(pointStart)
    end
end

function Frame:GetRelPosition()
    local parent = self:GetParent()
    local w, h = parent:GetWidth(), parent:GetHeight()
    local x, y = self:GetCenter()
    local s = self:GetScale()
    w = w/s h = h/s

    local dx, dy
    local hHalf = (x > w/2) and 'RIGHT' or 'LEFT'
    if hHalf == 'RIGHT' then
        dx = self:GetRight() - w
    else
        dx = self:GetLeft()
    end

    local vHalf = (y > h/2) and 'TOP' or 'BOTTOM'
    if vHalf == 'TOP' then
        dy = self:GetTop() - h
    else
        dy = self:GetBottom()
    end

    return vHalf..hHalf, dx, dy
end

function Frame:SavePosition()
    local point, x, y = self:GetRelPosition()
    local sets = self.sets

    sets.point = point
    sets.x = x
    sets.y = y
end

function Frame:Reposition()
    self:Rescale()

    local sets = self.sets
    local point, x, y = sets.point, sets.x, sets.y

    if point then
        self:ClearAllPoints()
        self:SetPoint(point, x, y)
        self:SetUserPlaced(true)
        return true
    end
end

function Frame:SetFramePoint(...)
    self:ClearAllPoints()
    self:SetPoint(...)
    self:SavePosition()
end

function Frame:CreateMenu()
    self.menu = CleanBars:NewMenu(self.id)
    self.menu:AddLayoutPanel()
    self.menu:AddAdvancedPanel()
end

function Frame:ShowMenu()
    if CleanBars.Menu then
        if not self.menu then
            self:CreateMenu()
        end

        local menu = self.menu
        if menu then
            menu:Hide()
            menu:SetOwner(self)
            menu:ShowPanel(ns.ConfigLocale.Layout)
            menu:Show()
        end
    end
end

function Frame:SetTooltipText(text)
    self.tooltipText = text
end

function Frame:GetTooltipText()
    return self.tooltipText
end

function Frame:UpdateFader()
    if self.sets.hidden then
        FadeManager:Remove(self)
    elseif self:GetFadeMultiplier() < 1 or self.sets.showstates or CleanBars:IsLinkedOpacityEnabled() then
        FadeManager:Add(self)
    else
        FadeManager:Remove(self)
        self:UpdateAlpha()
    end
end

function Frame:Get(id)
    return active[tonumber(id) or id]
end

function Frame:GetAll()
    return pairs(active)
end

function Frame:ForAll(method, ...)
    for _,f in self:GetAll() do
        local action = f[method]
        if action then
            action(f, ...)
        end
    end
end

function Frame:ForFrame(id, method, ...)
    if id == 'all' then
        self:ForAll(method, ...)
    else
        local startID, endID = tostring(id):match('(%d+)-(%d+)')
        startID = tonumber(startID)
        endID = tonumber(endID)

        if startID and endID then
            if startID > endID then
                local t = startID
                startID = endID
                endID = t
            end

            for i = startID, endID do
                local f = self:Get(i)
                if f then
                    local action = f[method]
                    if action then
                        action(f, ...)
                    end
                end
            end
        else
            local f = self:Get(id)
            if f then
                local action = f[method]
                if action then
                    action(f, ...)
                end
            end
        end
    end
end