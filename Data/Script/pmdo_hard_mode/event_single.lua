require 'origin.common'

local SingleCharScriptEventType = luanet.import_type('RogueEssence.Dungeon.SingleCharScriptEvent')
local ExplorerTeamType = luanet.import_type('RogueEssence.Dungeon.ExplorerTeam')
local DataItemIndex = nil

function SINGLE_CHAR_SCRIPT.HardModeProcessCharacter(owner, ownerChar, context, args)
	if not context.User then return end
	if HARD_MODE.isPermadeath() and context.User.LuaData.NUZLOCKE_DEAD then
		TASK:WaitTask(context.User:InflictDamage(math.max(1, context.User.MaxHP)))
        _DUNGEON:LogMsg(STRINGS:Format(RogueEssence.StringKey("MSG_HARD_MODE_PERMADEATH_REMOVE"):ToLocal(), context.User:GetDisplayName(false)))
	end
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
		if not context.User.Unrecruitable and SV.Hard_Mode_Settings.NuzlockeRecruitLimit ~= 0 and SV.hard_mode_nuzlocke[_ZONE.CurrentZoneID] and
			(SV.Hard_Mode_Settings.NuzlockeShinyClause == 0 or context.User.BaseForm.Skin == "normal") then
			context.User.Unrecruitable = true
		end
	end
end

function SINGLE_CHAR_SCRIPT.PermadeathCleanup(owner, ownerChar, context, args)
	if HARD_MODE.isPermadeath() then
		local currIndex = _ZONE.CurrentMap.CurrentTurnMap:GetCurrentTurnChar()
		for i = 0, _DATA.Save.ActiveTeam.Players.Count - 1, 1 do
			if _DATA.Save.ActiveTeam.Players.Count <= 1 then return end

			local char = GAME:GetPlayerPartyMember(i)
			if char.Dead and char.MemberTeam.MapFaction == RogueEssence.Dungeon.Faction.Player then
				char.LuaData.NUZLOCKE_DEAD = true
				if currIndex.Faction ~= RogueEssence.Dungeon.Faction.Player or currIndex.Guest or currIndex.Char ~= i then
					GAME:RemovePlayerTeam(i)
					GAME:AddPlayerAssembly(char)
				end
			end
		end
	end
end

function SINGLE_CHAR_SCRIPT.HardModePermadeath(owner, ownerChar, context, args)
	if not context.User then return end
	if HARD_MODE.isPermadeath() and context.User.Dead and context.User.MemberTeam.MapFaction == RogueEssence.Dungeon.Faction.Player then
		context.User.LuaData.NUZLOCKE_DEAD = true
		if _DATA.Save.ActiveTeam.Players.Count > 1 then
			for i = 0, _DATA.Save.ActiveTeam.Players.Count - 1, 1 do
				if context.User == GAME:GetPlayerPartyMember(i) then
					local currIndex = _ZONE.CurrentMap.CurrentTurnMap:GetCurrentTurnChar()
					if currIndex.Faction ~= RogueEssence.Dungeon.Faction.Player or currIndex.Guest or currIndex.Char ~= i then
						GAME:RemovePlayerTeam(i)
						GAME:AddPlayerAssembly(context.User)
					end
					break
				end
			end
		end
	end
end

function SINGLE_CHAR_SCRIPT.AutoReviveCheck(owner, ownerChar, context, args)
	DataItemIndex = DataItemIndex or _DATA.DataIndices[RogueEssence.Data.DataManager.DataType.Item]
	local isAutoReviveItem = function(itemId)
		local entry = _DATA:GetItem(itemId)

		for effect in luanet.each(LUA_ENGINE:MakeList(entry.OnDeaths:EnumerateInOrder())) do
			if LUA_ENGINE:TypeOf(effect) == luanet.ctype(SingleCharScriptEventType) then
				if (effect.Script == "AutoReviveCheck") then
					return true;
				end
			end
		end
		return false;
	end


	if not context.User.Dead then return end
	if HARD_MODE.isPermadeath() and context.User.MemberTeam.MapFaction == RogueEssence.Dungeon.Faction.Player then
		return
	end

	local useIndex = ""
	local useSlot = RogueEssence.Dungeon.BattleContext.NO_ITEM_SLOT;

	if LUA_ENGINE:TypeOf(context.User.MemberTeam) == luanet.ctype(ExplorerTeamType) then
		local team = context.User.MemberTeam
		---@type string[]
		local candKeys = {}
		---@type table<string, integer>
		local candidateItems = {}

		if context.User.EquippedItem.ID and context.User.EquippedItem.ID ~= "" and not context.User.EquippedItem.Cursed then
			if isAutoReviveItem(context.User.EquippedItem.ID) then
				table.insert(candKeys, context.User.EquippedItem.ID)
				candidateItems[context.User.EquippedItem.ID] = RogueEssence.Dungeon.BattleContext.EQUIP_ITEM_SLOT
			end
		end

		-- iterate over the inventory, get a list of the lowest/highest-costing eligible items
		for i = 0, team:GetInvCount() - 1, 1 do
			local item = team:GetInv(i)
			if not candidateItems[item.ID] then
				if not item.Cursed and isAutoReviveItem(item.ID) then
					table.insert(candKeys, item.ID)
					candidateItems[item.ID] = i
				end
			end
		end

		if context.User.MemberTeam == _DUNGEON.ActiveTeam then
			if #candKeys > 0 then
				if _DATA.CurrentReplay then
					local uiIndex = _DATA.CurrentReplay:ReadUI();
					if uiIndex > -1 then
						useIndex = candKeys[uiIndex];
						useSlot = candidateItems[useIndex];
					end
				else
					local uiIndex = -1
					local choices = {}
					for _, itemId in ipairs(candKeys) do
						local entry = DataItemIndex:Get(itemId);
						table.insert(choices, entry:GetIconName())
					end
					table.insert(choices, STRINGS:FormatKey("MENU_CANCEL"))

					UI:BeginChoiceMenu(STRINGS:Format(RogueEssence.StringKey("DLG_ASK_REVIVE"):ToLocal()), choices, 1, #choices)
					UI:WaitForChoice()
					uiIndex = UI:ChoiceResult()
					if uiIndex < #choices then
						local itemId = candKeys[uiIndex]
						useIndex = itemId
						useSlot = candidateItems[itemId]
					else
						uiIndex = -1
						useIndex = "";
						useSlot = -1;
					end
					_DATA:LogUIPlay(uiIndex);
				end
			end
		else
			-- use the reviver if the monster is an item master
			local plan = context.User.Tactic.Plans[0]
			if (LUA_ENGINE:EnumToNumeric(plan.IQ) & LUA_ENGINE:EnumToNumeric(PMDC.Dungeon.AIFlags.ItemMaster)) ~= 0 then
				for itemId in pairs(candidateItems) do
					useIndex = itemId
					useSlot = candidateItems[itemId]
					break
				end
			end
		end
	else
		local plan = context.User.Tactic.Plans[0]
		if (LUA_ENGINE:EnumToNumeric(plan.IQ) & LUA_ENGINE:EnumToNumeric(PMDC.Dungeon.AIFlags.ItemMaster)) ~= 0 then
			if context.User.EquippedItem.ID and context.User.EquippedItem.ID ~= "" and not context.User.EquippedItem.Cursed then
				if isAutoReviveItem(context.User.EquippedItem.ID) then
					useIndex = context.User.EquippedItem.ID
					useSlot = RogueEssence.Dungeon.BattleContext.EQUIP_ITEM_SLOT
				end
			end
		end
	end
	if useIndex and useIndex ~= "" then
		context.User:OnRemove()
		context.User.HP = math.max(1, context.User.MaxHP)
		context.User.Dead = false
		context.User.DefeatAt = ""
		_GAME:BattleSE("DUN_Send_Home")

		local emitter = RogueEssence.Content.SingleEmitter(RogueEssence.Content.BeamAnimData("Column_Yellow", 3))
		emitter.Layer = RogueEssence.Content.DrawLayer.Front
		emitter:SetupEmit(context.User.MapLoc, context.User.MapLoc, context.User.CharDir)
		_DUNGEON:CreateAnim(emitter, RogueEssence.Content.DrawLayer.NoDraw)

		_DUNGEON:LogMsg(STRINGS:Format(RogueEssence.StringKey("MSG_REVIVE"):ToLocal(), context.User:GetDisplayName(false)))

		local changeTo = "seed_plain"
		-- change the revival item to a plain item
		-- find the first one not sticky
		-- if target has a held item, and it's eligible, use it
		if useSlot == RogueEssence.Dungeon.BattleContext.EQUIP_ITEM_SLOT then
			if changeTo and changeTo ~= "" then
				context.User.EquippedItem.ID = changeTo
				TASK:WaitTask(context.User:EquipItem(context.User.EquippedItem))
			else
				TASK:WaitTask(context.User:DequipItem())
			end
		elseif LUA_ENGINE:TypeOf(context.User.MemberTeam) == luanet.ctype(ExplorerTeamType) then
			local team = context.User.MemberTeam
			if changeTo and changeTo ~= "" then
				local oldItem = RogueEssence.Dungeon.InvItem(team:GetInv(useSlot).ID)
				team:GetInv(useSlot).ID = changeTo
				team:UpdateInv(oldItem, team:GetInv(useSlot))
			else
				team:RemoveFromInv(useSlot)
			end
		end
	end
end
