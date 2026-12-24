local ZOOM_THRESHOLD = 12
local ZOOM_IN_STEPS = 8
local ZOOM_OUT_STEPS = 7

local BEAR_ID = 2237
local DRAKE_ID = 1563
local CRADLE_ID = 1397
local ASCENT_ID = 372610

local DISMOUNT_MACRO = "/dismount [mod:ctrl,mounted]"

_G["BINDING_NAME_CLICK MountAndCameraButton:LeftButton"] = "Mount / Camera"

local lastZoomIn

local function ResetZoomRequest()
    lastZoomIn = nil
end

hooksecurefunc("CameraZoomIn", ResetZoomRequest)
hooksecurefunc("CameraZoomOut", ResetZoomRequest)
hooksecurefunc("SetView", ResetZoomRequest)

local function SetZoomState(wantIn)
    local zoomedIn = GetCameraZoom() <= ZOOM_THRESHOLD
    if zoomedIn == wantIn then
        lastZoomIn = nil
        return
    end
    if lastZoomIn == wantIn then
        return
    end

    if wantIn then
        CameraZoomIn(ZOOM_IN_STEPS)
    else
        CameraZoomOut(ZOOM_OUT_STEPS)
    end
    -- Record the request after the hook runs. GetCameraZoom can lag while moving.
    lastZoomIn = wantIn
end

local function MountCast(mountID, conditions)
    local name, _, _, active, _, _, _, _, _, _, collected = C_MountJournal.GetMountInfoByID(mountID)
    if name and collected and not active then
        return "/cast [" .. conditions .. "] !" .. name
    end
end

local button = CreateFrame("Button", "MountAndCameraButton", UIParent, "SecureActionButtonTemplate")
button:RegisterForClicks("AnyUp")
button:SetAttribute("useOnKeyDown", false)
button:SetAttribute("type", "macro")
button:SetAttribute("macrotext", DISMOUNT_MACRO)

button:SetScript("PreClick", function(self)
    local mounted = IsMounted()
    local bearActive = mounted and select(4, C_MountJournal.GetMountInfoByID(BEAR_ID))
    local useAscent
    local mountID
    local conditions

    if IsControlKeyDown() then
        SetZoomState(false)
    elseif IsShiftKeyDown() then
        if not bearActive then
            SetZoomState(false)
            mountID = BEAR_ID
            conditions = "mod:shift,nomod:ctrl,nocombat,noflying"
        end
    elseif IsAltKeyDown() then
        SetZoomState(true)
        mountID = DRAKE_ID
        conditions = "mod:alt,nomod:ctrl,nomod:shift,nocombat,noflying"
    elseif not mounted then
        SetZoomState(true)
        mountID = CRADLE_ID
        conditions = "nomod,nomounted,nocombat,noflying"
    elseif not bearActive then
        useAscent = true
    end

    if InCombatLockdown() then
        return
    end

    local cast
    if mountID or useAscent then
        local isGliding, canGlide = C_PlayerInfo.GetGlidingInfo()
        if mountID and not (IsFlying() or IsFalling() or isGliding) then
            cast = MountCast(mountID, conditions)
        elseif useAscent and canGlide then
            local name = C_Spell.GetSpellName(ASCENT_ID)
            if name then
                local subtext = C_Spell.GetSpellSubtext(ASCENT_ID)
                if subtext and subtext ~= "" then
                    name = name .. "(" .. subtext .. ")"
                end
                cast = "/cast [nomod,mounted,nocombat] " .. name
            end
        end
    end

    self:SetAttribute("macrotext", cast and (DISMOUNT_MACRO .. "\n" .. cast) or DISMOUNT_MACRO)
end)
