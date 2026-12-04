//Main Tables
nzTools = nzTools or AddNZModule("Tools")
nzTools.ToolData = nzTools.ToolData or {}

//Variables
if CLIENT then
	nzTools.Advanced = nzTools.Advanced or false
	nzTools.SavedData = nzTools.SavedData or {}
	
	if not ConVarExists("nz_hide_config_tailored_zombies") then 
		CreateClientConVar("nz_hide_config_tailored_zombies", 1, true, false, "Hides zombies tailored for a certain config from being selectable in the settings if not on the same map the config uses.", 0, 1)
	end
end