local ADDON_NAME, addonTable = ...
addonTable = addonTable or WoWTranslatorNS -- clientes < 3.0 no pasan argumentos
local L = addonTable.L

-- ==========================================
-- AUTOCOMPLETAR EN INGLÉS (como el de Emoji & React)
-- ==========================================
-- Al escribir ";" y alguna letra en la caja del chat sale, encima, la lista de
-- términos y frases del idioma destino que casan (";gra" -> "Gracias a todos."),
-- cada una con su inglés. Al elegir una, ";gra" se cambia por el inglés y el
-- jugador sigue escribiendo o pulsa Intro: el addon nunca envía nada.
-- Las sugerencias salen de addonTable.SuggestMatches (Core/Outgoing.lua).
--
-- Teclas: Tab completa y las flechas cambian de fila (atajos temporales mientras
-- se ve la lista). Ratón: pasar por encima elige, clic completa, rueda desplaza.
-- Intro NO se toca: el OnEnterPressed del chat es de Blizzard y cambiarlo
-- contaminaría el envío. Tab va por ChatEdit_CustomTabPressed, el gancho que
-- Blizzard deja para los addons.

local ROWS, ROW_H, WIDTH = 8, 22, 420

local list, header, track, thumb
local results, selected, offset, box, at, cursorEnd = {}, 1, 0, nil, nil, nil
local rows = {}
local arrowsBound

local function Complete(index)
    local e = results[index]
    if not e or not box then return end
    local target = box
    -- Se marca ";consulta" y se escribe el inglés encima
    target:SetFocus()
    target:HighlightText(at - 1, cursorEnd)
    target:Insert(e.out .. " ")
    list:Hide()
end

local function Paint()
    local shown = math.min(#results, ROWS)
    for i, row in ipairs(rows) do
        local e = results[offset + i]
        if e then
            row.text:SetText(e.text .. "  |cff888888>|r  |cffffd200" .. e.out .. "|r")
            addonTable.SetShown(row.sel, offset + i == selected)
            row:Show()
        else
            row:Hide()
        end
    end
    list:SetHeight(30 + shown * ROW_H)
    local scrolls = #results > ROWS
    addonTable.SetShown(track, scrolls)
    addonTable.SetShown(thumb, scrolls)
    if scrolls then
        local height = shown * ROW_H
        local size = math.max(12, height * ROWS / #results)
        track:SetHeight(height)
        thumb:SetHeight(size)
        thumb:ClearAllPoints()
        thumb:SetPoint("TOPRIGHT", track, "TOPRIGHT", 0, -(height - size) * offset / (#results - ROWS))
    end
end

local function Select(index)
    if #results == 0 then return end
    selected = (index - 1) % #results + 1
    if selected <= offset then offset = selected - 1 end
    if selected > offset + ROWS then offset = selected - ROWS end
    Paint()
end

-- Flechas: con la lista a la vista, arriba y abajo son atajos temporales que la
-- recorren (si no, la caja recorre su historial). En combate no se pueden
-- cambiar atajos: queda la rueda y el ratón.
local function BindArrows(on)
    if on == arrowsBound or InCombatLockdown() then return end
    if on then
        SetOverrideBindingClick(list, true, "UP", "WoWTranslatorAutocompleteUp")
        SetOverrideBindingClick(list, true, "DOWN", "WoWTranslatorAutocompleteDown")
    else
        ClearOverrideBindings(list)
    end
    arrowsBound = on
end

local function Update(editBox)
    if not WoWTranslatorDB.settings.autocomplete then list:Hide() return end
    local text = editBox:GetText() or ""
    local cursor = editBox.GetCursorPosition and editBox:GetCursorPosition() or #text
    local query, semicolon = addonTable.SuggestQuery(text, cursor)
    results = query and addonTable.SuggestMatches(query) or {}
    if #results == 0 then list:Hide() return end
    if box ~= editBox then list:Hide() end
    box = editBox
    at, cursorEnd = semicolon, cursor
    selected, offset = 1, 0
    header:SetText(format(L["AC_HEADER"], ";" .. query))
    list:ClearAllPoints()
    list:SetPoint("BOTTOMLEFT", editBox, "TOPLEFT", 0, 2)
    Paint()
    list:Show()
    BindArrows(true)
end

local function CreateList()
    local template = BackdropTemplateMixin and "BackdropTemplate" or nil
    list = CreateFrame("Frame", "WoWTranslatorAutocomplete", UIParent, template)
    list:SetWidth(WIDTH)
    list:SetHeight(30 + ROWS * ROW_H)
    list:SetFrameStrata("FULLSCREEN_DIALOG")
    list:SetClampedToScreen(true)
    list:EnableMouse(true)
    list:EnableMouseWheel(true)
    if list.SetBackdrop then
        list:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true, tileSize = 16, edgeSize = 16,
            insets = { left = 4, right = 4, top = 4, bottom = 4 },
        })
        list:SetBackdropColor(0, 0, 0, 0.92)
        list:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)
    end
    list:Hide()

    header = list:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    header:SetPoint("TOPLEFT", 10, -9)
    header:SetJustifyH("LEFT")
    local hint = list:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    hint:SetPoint("TOPRIGHT", -10, -9)
    hint:SetText(L["AC_HINT"])

    -- Barra de desplazamiento (solo indica: se mueve con la rueda y las flechas)
    track = list:CreateTexture(nil, "ARTWORK")
    addonTable.SetSolidColor(track, 1, 1, 1, 0.06)
    track:SetWidth(4)
    track:SetPoint("TOPRIGHT", -6, -26)
    thumb = list:CreateTexture(nil, "OVERLAY")
    addonTable.SetSolidColor(thumb, 1, 1, 1, 0.35)
    thumb:SetWidth(4)

    for i = 1, ROWS do
        local row = CreateFrame("Button", nil, list)
        row:SetWidth(WIDTH - 20)
        row:SetHeight(ROW_H)
        row:SetPoint("TOPLEFT", 6, -24 - (i - 1) * ROW_H)
        row.sel = row:CreateTexture(nil, "BACKGROUND")
        row.sel:SetAllPoints()
        addonTable.SetSolidColor(row.sel, 1, 1, 1, 0.12)
        row.text = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        row.text:SetPoint("LEFT", 6, 0)
        row.text:SetPoint("RIGHT", -4, 0)
        row.text:SetJustifyH("LEFT")
        if row.text.SetWordWrap then row.text:SetWordWrap(false) end
        row:SetScript("OnEnter", function() Select(offset + i) end)
        row:SetScript("OnClick", function() Complete(offset + i) end)
        rows[i] = row
    end

    list:SetScript("OnMouseWheel", function(_, delta)
        offset = math.max(0, math.min(offset - delta, #results - ROWS))
        -- La selección sigue a la vista, para que Tab complete lo que se ve
        if selected <= offset then selected = offset + 1 end
        if selected > offset + ROWS then selected = offset + ROWS end
        Paint()
    end)

    local up = CreateFrame("Button", "WoWTranslatorAutocompleteUp", list)
    up:SetScript("OnClick", function() Select(selected - 1) end)
    local down = CreateFrame("Button", "WoWTranslatorAutocompleteDown", list)
    down:SetScript("OnClick", function() Select(selected + 1) end)

    -- Al entrar en combate se sueltan las flechas (luego ya no se podría)
    list:RegisterEvent("PLAYER_REGEN_DISABLED")
    list:RegisterEvent("PLAYER_REGEN_ENABLED")
    list:SetScript("OnEvent", function(self, event)
        if event == "PLAYER_REGEN_DISABLED" then
            if arrowsBound then ClearOverrideBindings(self) arrowsBound = false end
        elseif self:IsShown() then
            BindArrows(true)
        end
    end)
    list:SetScript("OnHide", function()
        BindArrows(false)
        box = nil
    end)
end

local hooked = {}
local function Hook(editBox)
    if not editBox or hooked[editBox] then return end
    hooked[editBox] = true
    editBox:HookScript("OnTextChanged", function(self) Update(self) end)
    -- Al hacer clic en la lista la caja pierde el foco: entonces no se cierra
    editBox:HookScript("OnEditFocusLost", function(self)
        if box == self and not MouseIsOver(list) then list:Hide() end
    end)
    editBox:HookScript("OnHide", function(self) if box == self then list:Hide() end end)
    -- Cajas sin el gancho de Tab de Blizzard. En las del chat
    -- ChatEdit_CustomTabPressed ya completó y cerró la lista: aquí no hace nada.
    editBox:HookScript("OnTabPressed", function(self)
        if box == self and list:IsShown() then Complete(selected) end
    end)
end

function addonTable.InitAutocomplete()
    CreateList()
    for i = 1, (NUM_CHAT_WINDOWS or 10) do Hook(_G["ChatFrame" .. i .. "EditBox"]) end
    -- Tab: el gancho de Blizzard para addons; se encadena con el que hubiera
    local previous = ChatEdit_CustomTabPressed
    function ChatEdit_CustomTabPressed(editBox, ...)
        if list:IsShown() and box == editBox then
            Complete(selected)
            return true
        end
        if previous then return previous(editBox, ...) end
    end
end
