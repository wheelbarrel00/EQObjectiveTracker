local _, ns = ...

local Masque = ns:RegisterModule("Masque", {})
local L      = ns.L

-- The static ids keep a player's skin choice when the client's language changes the group names.
local GROUPS = {
    item  = { id = "QuestItems",  name = L["Quest Item Buttons"] },
    spell = { id = "StepSpells",  name = L["Delve and Scenario Spells"] },
}

local groups  = {}
local pending = {}
local added   = 0
local lastError

local function group(kind)
    if groups[kind] ~= nil then return groups[kind] or nil end
    local lib = LibStub and LibStub("Masque", true)
    local g = lib and lib:Group("EQ Objective Tracker", GROUPS[kind].name, GROUPS[kind].id) or nil
    groups[kind] = g or false
    return g
end

local function add(b, kind)
    local g = group(kind)
    if not g then return end
    g:AddButton(b, {
        Icon      = b.icon,
        Cooldown  = b.cd,
        Count     = b.count,
        Highlight = b:GetHighlightTexture(),
    }, "Item")
    added = added + 1
end

-- The queue is swapped out first, so a button Masque raises on is dropped rather than retried on every build.
local function flush()
    local list = pending
    pending = {}
    for i = 1, #list, 2 do
        local okAdd, err = pcall(add, list[i], list[i + 1])
        if not okAdd then lastError = tostring(err) end
    end
end

-- A skin sizes and anchors the button's regions, so a button built in a fight waits for its end.
function Masque:Skin(b, kind)
    if not (GROUPS[kind] and LibStub and LibStub("Masque", true)) then return end
    if ns:IsModuleDisabled("Masque") or ns:SafeMode() then return end
    pending[#pending + 1] = b
    pending[#pending + 1] = kind
    ns:GetModule("Events"):RunWhenOutOfCombat("eqot.masque", flush)
end

function Masque:DebugLine()
    local lib = LibStub and LibStub("Masque", true)
    return ("masque: %s | %d buttons skinned, %d waiting | last error %s"):format(
        lib and "loaded" or "not loaded", added, #pending / 2, lastError or "none")
end
