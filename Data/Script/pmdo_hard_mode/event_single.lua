require 'origin.common'

local SingleCharScriptEventType = luanet.import_type('RogueEssence.Dungeon.SingleCharScriptEvent')
local ExplorerTeamType = luanet.import_type('RogueEssence.Dungeon.ExplorerTeam')
local DataItemIndex = nil

function SINGLE_CHAR_SCRIPT.HardModeProcessCharacter(owner, ownerChar, context, args)
	if not context.User then return end
	if context.User.MemberTeam.MapFaction == RogueEssence.Dungeon.Faction.Player and context.User.LuaData.HARD_MODE then
		if SV.Hard_Mode_Settings.NuzlockeRecruitLimit ~= 0 then
			SV.hard_mode_nuzlocke = SV.hard_mode_nuzlocke or {}
			SV.hard_mode_nuzlocke[_ZONE.CurrentZoneID] = true
		end
		context.User.ProxyAtk = -1;
		context.User.ProxyDef = -1;
		context.User.ProxyMAtk = -1;
		context.User.ProxyMDef = -1;
		context.User.ProxySpeed = -1;
		context.User.LuaData.HARD_MODE = nil
	elseif context.User.MemberTeam.MapFaction == RogueEssence.Dungeon.Faction.Foe then
		if not context.User.LuaData.HARD_MODE then
			HARD_MODE.applySpawnEffects(context.User)
			context.User.LuaData.HARD_MODE = true

			--[[print("Recruit Limit Active: "..tostring(SV.Hard_Mode_Settings.NuzlockeRecruitLimit~=0))
			print("Dungeon spent: "..tostring(SV.hard_mode_nuzlocke[_ZONE.CurrentZoneID]))
			print("Shiny Clause: "..tostring(SV.Hard_Mode_Settings.NuzlockeShinyClause ~=0))
			print("Shiny: "..tostring(context.User.BaseForm.Skin ~= "normal"))
			print("Recruitable: "..tostring(not context.User.Unrecruitable))]]
		end
		SV.hard_mode_nuzlocke = SV.hard_mode_nuzlocke or {}
		if not context.User.Unrecruitable and SV.Hard_Mode_Settings.NuzlockeRecruitLimit ~= 0 and SV.hard_mode_nuzlocke[_ZONE.CurrentZoneID] then
			context.User.Unrecruitable = true
		end
	end
end
