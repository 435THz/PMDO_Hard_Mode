require 'origin.services.baseservice'

local HardModeNuzlocke = Class('HardModeNuzlocke', BaseService)

function HardModeNuzlocke:initialize()

end

function HardModeNuzlocke:OnAddMenu(menu)
    if HARD_MODE.isPermadeath() and menu:HasLabel() and menu.Label == RogueEssence.Menu.MenuLabel.SUMMARY_MENU_FEATS then
        local chara = RogueEssence.Menu.MemberFeaturesMenu.GetPresentedPlayer(menu.team, menu.teamSlot, menu.assembly, menu.guest)
        if chara.LuaData.NUZLOCKE_DEAD then
            menu.HPLabel.Color = Color.Red
            menu.HP.Color = Color.Red
            menu.HP:SetText("0/0")
        end
    end
end

function HardModeNuzlocke:OnDungeonEnd()
	if SV.Hard_Mode_Settings.NuzlockeRecruitLimit ~= 0 then
        SV.hard_mode_nuzlocke = SV.hard_mode_nuzlocke or {}
        SV.hard_mode_nuzlocke[_ZONE.CurrentZoneID] = true
    end
end

function HardModeNuzlocke:Subscribe(med)
    med:Subscribe("HardModeNuzlocke", EngineServiceEvents.AddMenu,           function(_, args) self:OnAddMenu(args[0]) end )
    med:Subscribe("HardModeNuzlocke", EngineServiceEvents.DungeonSegmentEnd, function(_) self:OnDungeonEnd() end)
end

SCRIPT:AddService("HardModeNuzlocke", HardModeNuzlocke:new())
return HardModeNuzlocke