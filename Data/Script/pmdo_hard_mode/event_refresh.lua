function REFRESH_SCRIPT.PermadeathNoRescue(owner, ownerChar, character, args)
    if SV.Hard_Mode_Settings.NuzlockePermadeath ~= 0 then
            _ZONE.CurrentMap.NoRescue = true;
    end
end