AddCSLuaFile()

ENT.Type = "anim"

ENT.PrintName		= "drop_vulture"
ENT.Author			= "Zet0r"
ENT.Contact			= "Don't"
ENT.Purpose			= ""
ENT.Instructions	= ""

function ENT:SetupDataTables()

	self:NetworkVar( "String", 0, "DropType" )

end

local vulturedrops = {
	["points"] =  {
		id = "points",
		model = Model("models/props_junk/garbage_bag001a.mdl"),
		effect = function(ply)
			ply:GivePoints(math.random(5,20))
			return true
		end,
		timer = 30,
		draw = function(self)
			self:DrawModel()
		end,
		initialize = function(self)

		end,
	},
	["ammo"] = {
		id = "ammo",
		model = Model("models/items/357ammo.mdl"),
		effect = function(ply)
			local wep = ply:GetActiveWeapon()
			if IsValid(wep) then
				local max = nzWeps:CalculateMaxAmmo(wep:GetClass())
				local give = max/math.Rand(9,11)
				local ammo = wep.Primary.Ammo
				local cur = ply:GetAmmoCount(ammo)

				--print(give, max, cur)

				if cur + give > max then give = max - cur end
				if give <= 0 then return false end
				ply:GiveAmmo(give, ammo)
				return true
			end
		end,
		timer = 30,
		draw = function(self)
			self:DrawModel()
		end,
		initialize = function(self)

		end,
	},
	["gas"] = {
		id = "gas",
		model = Model(""),
		effect = function(ply)
			ply:SetTargetPriority(TARGET_PRIORITY_NONE)
			timer.Simple(3, function()
				if IsValid(ply) then
					ply:SetDefaultTargetPriority()
				end
			end)
		end,
		timer = 5,
		draw = function(self)

		end,
		initialize = function(self)
			local sfx = EffectData()
			sfx:SetOrigin(self:GetPos())
			util.Effect("vulture_gascloud",sfx)
		end,
	},
}

function ENT:Initialize()

	-- Random chance of any
	if SERVER then
		self:SetDropType(table.Random(vulturedrops).id)
	end
	self:SetModel(vulturedrops[self:GetDropType()].model)

	self:PhysicsInitSphere(60, "default_silent")
	self:SetMoveType(MOVETYPE_NONE)
	self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
	self:SetSolid(SOLID_NONE)
	if SERVER then
		self:SetTrigger(true)
		self:SetUseType(SIMPLE_USE)
	end
	self:UseTriggerBounds(true, 0)
	self:SetMaterial("models/shiny.vtf")
	self:SetColor( Color(255,200,0) )
	self:DrawShadow(false)
	self.DeathTimer = 30

	--[[timer.Create( self:EntIndex().."_deathtimer", vulturedrops[self:GetDropType()].timer, 1, function()
		if IsValid(self) then
			timer.Destroy(self:EntIndex().."_deathtimer")
			if SERVER then
				self:Remove()
			end
		end
	end)]]
	
	self.RemoveTime = CurTime() + vulturedrops[self:GetDropType()].timer

	vulturedrops[self:GetDropType()].initialize(self)
	
	local nearest = self:FindNearestPlayer(self:GetPos())
	
	if IsValid(nearest) then
		self:OOBTest(nearest)
	end
end

if SERVER then
	function ENT:StartTouch(hitEnt)
		if (hitEnt:IsValid() and hitEnt:IsPlayer()) then
			if hitEnt:HasPerk("vulture") then
				-- The return value indicate whether to consume the drop or not
				if vulturedrops[self:GetDropType()].effect(hitEnt) then
					self:Remove()
				end
			end
		end
	end
	
	function ENT:Think()
		if self.RemoveTime and CurTime() > self.RemoveTime then
			self:Remove()
		end
	end
end

-- From nZR
function ENT:OOBTest(ply)
	if CLIENT then return end
	if not IsValid(ply) then return end

	local size = Vector(2, 2, 2)
	local entpos = ply:WorldSpaceCenter()
	local pos = self:WorldSpaceCenter()

	local tr = util.TraceLine({
		start = pos,
		endpos = entpos,
		filter = {self, ply},
		mask = MASK_SOLID_BRUSHONLY
	})

	-- Check 1, trace to player, if interrupted by world, teleport infront of a barricade closest to player
	if tr.HitWorld then
		local barricade = self:FindNearestBarricade(entpos)
		if barricade and IsValid(barricade) then
			--print('Powerup1, Trace to player blocked by world')
			local normal = (ply:GetPos() - barricade:GetPos()):GetNormalized()
			local fwd = barricade:GetForward()
			local dot = fwd:Dot(normal)

			if 0 < dot then
				self:SetPos(barricade:GetPos() + vector_up*5 + fwd*50)
			else
				self:SetPos(barricade:GetPos() + vector_up*5 + fwd*-50)
			end
			return
		end
	end

	-- Check 2, raycast to player, if interrupted by a barricade, teleport infront of that barricade
	for k, v in pairs(ents.FindAlongRay(pos, entpos, -size, size)) do
		if v:GetClass() == "breakable_entry" then
			--print('Powerup2, Barricade blocking raycast to player')
			local normal = (ply:GetPos() - v:GetPos()):GetNormalized()
			local fwd = v:GetForward()
			local dot = fwd:Dot(normal)

			if 0 < dot then
				self:SetPos(v:GetPos() + vector_up*5 + fwd*50)
			else
				self:SetPos(v:GetPos() + vector_up*5 + fwd*-50)
			end
			return
		end
	end

	-- Check 3, if theres a barricade next to us at all, place on side with player
	for k, v in pairs(ents.FindInSphere(pos, 60)) do
		if v:GetClass() == "breakable_entry" then
			--print('Powerup3, Barricade too close')
			local ply2 = self:FindNearestPlayer(v:GetPos())
			if ply2 and IsValid(ply2) then
				local normal = (self:GetPos() - v:GetPos()):GetNormalized()
				local normal2 = (ply2:GetPos() - v:GetPos()):GetNormalized()
				local fwd = v:GetForward()
				local dot = fwd:Dot(normal)
				local dot2 = fwd:Dot(normal2)

				if 0 < dot2 and dot > 0 then
					self:SetPos(v:GetPos() + vector_up*50 + fwd*50)
				elseif 0 > dot2 and dot < 0 then
					self:SetPos(v:GetPos() + vector_up*50 + fwd*-50)
				end
				return
			end
		end
	end
end

-- From nZR
function ENT:FindNearestPlayer(pos)
	if not pos then
		pos = self:GetPos()
	end

	local nearbyents = {}
	for k, v in player.Iterator() do
		if v:Alive() then
			table.insert(nearbyents, v)
		end
	end

	if table.IsEmpty(nearbyents) then return end
	if #nearbyents > 1 then
		table.sort(nearbyents, function(a, b) return tobool(a:GetPos():DistToSqr(pos) < b:GetPos():DistToSqr(pos)) end)
	end
	return nearbyents[1]
end

-- From nZR
function ENT:FindNearestBarricade(pos)
	if not pos then
		pos = self:GetPos()
	end

	local nearbyents = {}
	for k, v in pairs(ents.FindInSphere(pos, 2048)) do
		if v:GetClass() == "breakable_entry" then
			table.insert(nearbyents, v)
		end
	end

	if table.IsEmpty(nearbyents) then return end
	if #nearbyents > 1 then
		table.sort(nearbyents, function(a, b) return tobool(a:GetPos():DistToSqr(pos) < b:GetPos():DistToSqr(pos)) end)
	end
	return nearbyents[1]
end

if CLIENT then
	function ENT:Draw()
		vulturedrops[self:GetDropType()].draw(self)
	end

	function ENT:Think()
		if !self:GetRenderAngles() then self:SetRenderAngles(self:GetAngles()) end
		self:SetRenderAngles(self:GetRenderAngles()+(Angle(0,50,0)*FrameTime()))
	end

	hook.Add( "PreDrawHalos", "drop_powerups_halos", function()
		halo.Add( ents.FindByClass( "drop_powerup" ), Color( 0, 255, 0 ), 2, 2, 2 )
	end )
end
