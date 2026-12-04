require 'origin.services.baseservice'

local HardModeNuzlocke = Class('HardModeNuzlocke', BaseService)

function HardModeNuzlocke:initialize()

end

function HardModeNuzlocke:OnDungeonEnd()
	if SV.Hard_Mode_Settings.NuzlockeRecruitLimit ~= 0 then
        SV.hard_mode_nuzlocke = SV.hard_mode_nuzlocke or {}
        SV.hard_mode_nuzlocke[_ZONE.CurrentZoneID] = true
    end
end

function HardModeNuzlocke:Subscribe(med)
    med:Subscribe("HardModeNuzlocke", EngineServiceEvents.DungeonSegmentEnd, function(_) self:OnDungeonEnd() end)
end

SCRIPT:AddService("HardModeNuzlocke", HardModeNuzlocke:new())
return HardModeNuzlocke