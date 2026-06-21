--[[
ActionCooldownCount
A small, focused addon for unmodified WoW 1.12.1: shows a 1-decimal-place
countdown number (e.g. "5.3", "1.5") on action bar buttons, counting down
to when the spell/item is ready again.

Unlike OmniCC, this does NOT override the shared global
CooldownFrame_SetTimer -- it only hooks ActionButton_UpdateCooldown(),
which is the function vanilla's real action bar code calls (confirmed
against the 1.12.1 client's own ActionButton.lua) whenever a button's
cooldown needs refreshing, including from the ACTIONBAR_UPDATE_COOLDOWN
event. That keeps this addon scoped strictly to action bar buttons, so it
won't add a second/duplicate number to non-action-bar cooldown swipes
from other addons (e.g. VanillaAuraDurations' target debuff swipes) the
way a global override would.

Note: this hook covers Blizzard's stock action bars and the many old
action-bar-replacement addons that are visual skins built on top of
Blizzard's own ActionButton.lua functions (the vast majority back then).
A fully custom action bar addon that reimplements its own cooldown update
function from scratch wouldn't be covered -- let me know if that turns
out to be your setup and this isn't showing up.
]]

ACC = ACC or {}
ACC.MinDuration = 1.6 -- cooldowns at/under this (e.g. the ~1.5s global cooldown) never show text
ACC.Size = 16
ACC.ActiveTexts = {} -- list of {cooldown=, text=} pairs, polled by the ticker below

--------------------------------------------------------------------------
-- Formatting
--------------------------------------------------------------------------

local function ACC_FormatTime(remaining)
    if remaining >= 3600 then
        return math.floor(remaining / 3600 + 0.5) .. "h", 0.8, 0.8, 0.9
    elseif remaining >= 60 then
        return math.floor(remaining / 60 + 0.5) .. "m", 0.8, 0.8, 0.9
    elseif remaining > 5 then
        return string.format("%.1f", remaining), 1, 1, 0.4
    else
        return string.format("%.1f", remaining), 1, 0.2, 0.2
    end
end

--------------------------------------------------------------------------
-- Text creation + the periodic update that drives it
--------------------------------------------------------------------------

local function ACC_GetOrCreateText(cooldown)
    if cooldown.accText then
        return cooldown.accText
    end

    local parent = cooldown:GetParent()
    local text = parent:CreateFontString(nil, "OVERLAY")
    text:SetFont(STANDARD_TEXT_FONT, ACC.Size, "OUTLINE")
    text:SetPoint("CENTER", parent, "CENTER", 0, 1)
    text:Hide()

    cooldown.accText = text
    table.insert(ACC.ActiveTexts, { cooldown = cooldown, text = text })
    return text
end

-- Reads cooldown.start/cooldown.duration directly -- CooldownFrame_SetTimer
-- (a real vanilla API) already stores those fields on the frame itself,
-- so there's no separate bookkeeping needed here.
function ACC_UpdateAllTexts()
    local now = GetTime()
    local n = table.getn(ACC.ActiveTexts)
    for i = 1, n do
        local entry = ACC.ActiveTexts[i]
        local cooldown, text = entry.cooldown, entry.text
        if cooldown:IsShown() and cooldown.start and cooldown.duration and cooldown.duration > ACC.MinDuration then
            local remaining = (cooldown.start + cooldown.duration) - now
            if remaining > 0 then
                local formatted, r, g, b = ACC_FormatTime(remaining)
                text:SetText(formatted)
                text:SetTextColor(r, g, b)
                text:Show()
            else
                text:Hide()
            end
        else
            text:Hide()
        end
    end
end

local ACCTicker = CreateFrame("Frame")
local ACCTickerElapsed = 0
ACCTicker:SetScript("OnUpdate", function()
    ACCTickerElapsed = ACCTickerElapsed + (arg1 or 0)
    if ACCTickerElapsed < 0.05 then
        return
    end
    ACCTickerElapsed = 0
    ACC_UpdateAllTexts()
end)

--------------------------------------------------------------------------
-- The one hook
--------------------------------------------------------------------------

local Orig_ActionButton_UpdateCooldown = ActionButton_UpdateCooldown
ActionButton_UpdateCooldown = function()
    local button = this
    Orig_ActionButton_UpdateCooldown()
    local cooldown = getglobal(button:GetName() .. "Cooldown")
    if cooldown then
        ACC_GetOrCreateText(cooldown)
    end
end

--------------------------------------------------------------------------
-- Slash commands
--------------------------------------------------------------------------

SLASH_ACTIONCOOLDOWNCOUNT1 = "/acc"
SlashCmdList["ACTIONCOOLDOWNCOUNT"] = function(msg)
    local _, _, command, value = string.find(msg, "^(%S*)%s*(.-)$")

    if command == "size" and tonumber(value) then
        ACC.Size = tonumber(value)
        DEFAULT_CHAT_FRAME:AddMessage("ActionCooldownCount: font size set to " .. ACC.Size)
    elseif command == "min" and tonumber(value) then
        ACC.MinDuration = tonumber(value)
        DEFAULT_CHAT_FRAME:AddMessage("ActionCooldownCount: minimum duration set to " .. ACC.MinDuration .. "s")
    else
        DEFAULT_CHAT_FRAME:AddMessage("ActionCooldownCount commands:")
        DEFAULT_CHAT_FRAME:AddMessage("/acc size <value> - font size (default 16)")
        DEFAULT_CHAT_FRAME:AddMessage("/acc min <value> - minimum cooldown duration to show text for, in seconds (default 1.6, set just above the global cooldown so it doesn't flash on every cast)")
    end
end
