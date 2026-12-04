function BATTLE_SCRIPT.MultiplyHitChance(owner, ownerChar, context, args)
    if not context.Data.SkillStates:Contains(luanet.ctype(HARD_MODE.globals.ctypes.ContactState))
        and context.Data.Category ~= RogueEssence.Data.BattleData.SkillCategory.Status then
        context.Data.HitRate = context.Data.HitRate*args.rate/100
    end
end

function BATTLE_SCRIPT.NuzlockePreventEscape(owner, ownerChar, context, args)
	if SV.Hard_Mode_Settings.NuzlockeAllowEscape ~= 0 then return end

    if context.Item.ID == "orb_escape" and context.ActionType == RogueEssence.Dungeon.BattleActionType.Item then
        _DUNGEON:LogMsg(STRINGS:Format(RogueEssence.StringKey("MSG_ITEM_BAN"):ToLocal(), context.User:GetDisplayName(false)))
        context.CancelState.Cancel = true
    end
end
