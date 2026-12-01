local RestrictCharLevel = function(character, level)
    character.Level = math.min(level, character.Level)
    if character.Level == level then
        character.EXP = 0
    end
    character.MaxHPBonus = 0
    character.AtkBonus = 0
    character.DefBonus = 0
    character.MAtkBonus = 0
    character.MDefBonus = 0
    character.SpeedBonus = 0
    if not character.Dead then
        character.HP = character.MaxHP
    end
end

function ZONE_RULE_NAME_SCRIPT.LevelCapRuleName(zoneID, zoneSummary, showRestrict, args)
    if not showRestrict or SV.Hard_Mode_Settings.PermanentLevelCap == 0 or zoneSummary.LevelCap then return "" end
    return STRINGS:FormatKey("HARD_MODE_LEVEL_CAP")
end

function ZONE_RULE_SCRIPT.LevelCapRuleEffect(zoneID, zoneSummary, args)
    if SV.Hard_Mode_Settings.PermanentLevelCap == 0 or zoneSummary.LevelCap then return end

    _DATA.Save.StartLevel = zoneSummary.Level
    _DATA.Save.ActiveTeam.BackupList:Clear()
    --[[try
    {]]
        for i = 0, _DATA.Save.ActiveTeam.Players.Count-1, 1 do
            _DATA.Save.ActiveTeam:MakeBackup(false, i)
            RestrictCharLevel(_DATA.Save.ActiveTeam.Players[i], zoneSummary.Level)
        end
        for i = 0, _DATA.Save.ActiveTeam.Guests.Count-1, 1 do
            RestrictCharLevel(_DATA.Save.ActiveTeam.Guests[i], zoneSummary.Level)
        end
        for i = 0, _DATA.Save.ActiveTeam.Assembly.Count-1, 1 do
            _DATA.Save.ActiveTeam.MakeBackup(true, i)
            RestrictCharLevel(_DATA.Save.ActiveTeam.Assembly[i], zoneSummary.Level)
        end
    --[[}
    catch (Exception ex)
    {
        DiagManager.Instance.LogError(ex)
    }]]
    TASK:StartScriptLocalCoroutine(TASK:WaitTask(_MENU:SetDialogue(STRINGS:FormatKey("DLG_RESTRICT_LEVEL", zoneSummary.Level))))
    
end
