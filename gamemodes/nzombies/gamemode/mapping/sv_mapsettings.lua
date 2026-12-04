
function nzMapping:LoadMapSettings(data)
	if !data then return end
	
	if data.startwep and weapons.Get(data.startwep) then
		nzMapping.Settings.startwep = data.startwep
	else
		nzMapping.Settings.startwep = nzConfig.BaseStartingWeapons[1]
	end
	nzMapping.Settings.startpoints = (data.startpoints and tonumber(data.startpoints)) or 500
	nzMapping.Settings.eeurl = data.eeurl or nil
	nzMapping.Settings.script = data.script or nil
	nzMapping.Settings.scriptinfo = data.scriptinfo or nil
	if data.rboxweps and table.Count(data.rboxweps) > 0 then
		local tbl = {}
		for k,v in pairs(data.rboxweps) do
		local wep = weapons.Get(k)
			if wep and !wep.NZTotalBlacklist and !wep.NZPreventBox then -- Weapons are keys
				tbl[k] = tonumber(v) or 10 -- Set weight to value or 10
			else
				wep = weapons.Get(v) -- Weapons are values (old format)
				if wep and !wep.NZTotalBlacklist and !wep.NZPreventBox then
					tbl[v] = 10 -- Set weight to 10
				else
					-- No valid weapon on either key or value
					if tonumber(k) == nil then -- For every key that isn't a number (new format keys are classes)
						tbl[k] = 10
					end
					if tonumber(v) == nil then -- Or for every value that isn't a number (old format values are classes)
						tbl[v] = 10 -- Insert them anyway to make use of mismatch
					end
				end
			end
		end
		nzMapping.Settings.rboxweps = tbl
	else
		nzMapping.Settings.rboxweps = nil
	end
	if data.wunderfizzperks and table.Count(data.wunderfizzperks) > 0 then
		nzMapping.Settings.wunderfizzperks = data.wunderfizzperks
	else
		nzMapping.Settings.wunderfizzperks = nil
	end
	nzMapping.Settings.gamemodeentities = data.gamemodeentities or nil
	nzMapping.Settings.zombietype = data.zombietype or "nz_zombie_walker"
	if data.zombietype then
		if nzConfig.ValidEnemies[data.zombietype]
			and isstring(nzConfig.ValidEnemies[data.zombietype].ConfigTailoredMapName)
			and nzConfig.ValidEnemies[data.zombietype].ConfigTailoredMapName ~= game.GetMap()
		then
			PrintMessage(HUD_PRINTTALK, "WARNING: Selected zombie type was tailored for a config using map "..nzConfig.ValidEnemies[data.zombietype].ConfigTailoredMapName..". Certain features of this zombie may not work. Proceed with caution.")
		end
	end
	nzMapping.Settings.specialroundtype = data.specialroundtype or "Hellhounds"
	nzMapping.Settings.bosstype = data.bosstype or "None"

	nzMapping:SendMapData()
end