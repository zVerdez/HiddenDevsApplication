-- Connected Discord-GitHub dc: zverdezzz roblox: @menisij

-- This code is part of the logic that handles the projectile and its part of a modular and scalable system
local Projectile = {}
Projectile.__index = Projectile

function Projectile.new(Context)

	local self = setmetatable({}, Projectile)

	--------------------------------------------------
	-- Ownership
	--------------------------------------------------

	self.Player = Context.Player
	self.SpellId = Context.SpellId

	--------------------------------------------------
	-- Transform
	--------------------------------------------------

	self._Position = Context.Origin
	self._PreviousPosition = Context.Origin

	self.Direction = Context.Direction

	--------------------------------------------------
	-- Movement
	--------------------------------------------------

	self.Movement = {
		Speed = 0,
		Range = math.huge,
	}

	--------------------------------------------------
	-- Collision
	--------------------------------------------------

	self.Collision = {
		Type = "Ray",
		Radius = 1,
		DestroyOnHit = true,

		RaycastParams = nil,
	}

	--------------------------------------------------
	-- Physics
	--------------------------------------------------

	self.Physics = {
		Gravity = Vector3.zero,
		Acceleration = 0,

		Homing = false,
		MaxTurnRate = 0,
	}

	--------------------------------------------------
	-- Visuals
	--------------------------------------------------

	self.Visuals = {}

	--------------------------------------------------
	-- Runtime
	--------------------------------------------------


	self._Velocity = Vector3.zero

	self.DistanceTravelled = 0

	self._Alive = true
	--------------------------------------------------
	-- Events
	--------------------------------------------------

	self.Events = {

		PositionChanged = Instance.new("BindableEvent"),

		Hit = Instance.new("BindableEvent"),

		Destroyed = Instance.new("BindableEvent"),

	}

	self.PositionChanged = self.Events.PositionChanged.Event
	self.Hit = self.Events.Hit.Event
	self.Destroyed = self.Events.Destroyed.Event

	return self

end

--------------------------------------------------
-- Transform
--------------------------------------------------

function Projectile:GetPosition()

	return self._Position

end

function Projectile:GetPreviousPosition()

	return self._PreviousPosition

end

--------------------------------------------------
-- Runtime
--------------------------------------------------

function Projectile:GetVelocity()

	return self._Velocity

end

function Projectile:IsAlive()

	return self._Alive

end

--------------------------------------------------
-- Movement
--------------------------------------------------

function Projectile:GetSpeed()

	return self.Movement.Speed

end

function Projectile:GetRange()

	return self.Movement.Range

end

--------------------------------------------------
-- Collision
--------------------------------------------------

function Projectile:GetCollisionType()

	return self.Collision.Type

end

function Projectile:GetCollisionRadius()

	return self.Collision.Radius

end

function Projectile:GetRaycastParams()

	return self.Collision.RaycastParams

end

function Projectile:ShouldDestroyOnHit()

	return self.Collision.DestroyOnHit

end

--------------------------------------------------
-- Physics
--------------------------------------------------

function Projectile:GetGravity()

	return self.Physics.Gravity

end

function Projectile:GetAcceleration()

	return self.Physics.Acceleration

end

function Projectile:IsHoming()

	return self.Physics.Homing

end

function Projectile:GetMaxTurnRate()

	return self.Physics.MaxTurnRate

end

--------------------------------------------------
-- Visuals
--------------------------------------------------

function Projectile:GetVisuals()

	return self.Visuals

end

function Projectile:AddVisual(Visual)

	table.insert(self.Visuals, Visual)

end

function Projectile:RemoveVisual(Visual)

	local Index = table.find(self.Visuals, Visual)

	if Index then

		table.remove(self.Visuals, Index)

	end

end

function Projectile:ClearVisuals()

	table.clear(self.Visuals)

end

--------------------------------------------------
-- Configure
--------------------------------------------------

function Projectile:ConfigureMovement(
	Speed,
	Range
)

	self.Movement.Speed = Speed or 100
	self.Movement.Range = Range or math.huge

	self._Velocity = self.Direction * self.Movement.Speed

end

function Projectile:ConfigureCollision(
	Type,
	Radius,
	DestroyOnHit,
	RaycastParams
)

	self.Collision.Type = Type or "Ray"
	self.Collision.Radius = Radius or 1
	self.Collision.DestroyOnHit = DestroyOnHit ~= false

	self.Collision.RaycastParams = RaycastParams

end

function Projectile:ConfigurePhysics(
	Gravity,
	Acceleration,
	Homing,
	MaxTurnRate
)

	self.Physics.Gravity = Gravity or Vector3.zero
	self.Physics.Acceleration = Acceleration or 0

	self.Physics.Homing = Homing or false
	self.Physics.MaxTurnRate = MaxTurnRate or 0

end

--------------------------------------------------
-- Runtime
--------------------------------------------------

function Projectile:SetPosition(Position)
	print("[Projectile] Position:", Position)
	if not self._Alive then
		return
	end

	self._PreviousPosition = self._Position
	self._Position = Position

	self.Events.PositionChanged:Fire(Position)

end

function Projectile:SetDirection(Direction)

	self.Direction = Direction.Unit
	self._Velocity = self.Direction * self.Movement.Speed

end

function Projectile:SetSpeed(Speed)

	self.Movement.Speed = Speed
	self._Velocity = self.Direction * self.Movement.Speed

end

function Projectile:SetVelocity(Velocity)

	self._Velocity = Velocity

end

--------------------------------------------------
-- Simulation
--------------------------------------------------

function Projectile:Step(dt)

	if not self._Alive then
		return self._Position
	end

	--------------------------------------------------
	-- Physics
	--------------------------------------------------

	self._Velocity += self.Physics.Gravity * dt

	if self.Physics.Acceleration ~= 0 then

		self:SetSpeed(
			self.Movement.Speed + self.Physics.Acceleration * dt
		)

	end

	--------------------------------------------------
	-- Movement
	--------------------------------------------------

	local Delta = self._Velocity * dt

	self:AddDistance(
		Delta.Magnitude
	)

	local NewPosition = self._Position + Delta

	self:SetPosition(NewPosition)

	return NewPosition

end

--------------------------------------------------
-- Distance
--------------------------------------------------

function Projectile:AddDistance(Distance)

	self.DistanceTravelled += Distance

end

function Projectile:IsFinished()

	return self.DistanceTravelled >= self.Movement.Range

end

--------------------------------------------------
-- Hit
--------------------------------------------------

function Projectile:OnHit(Result)

	if not self._Alive then
		return
	end

	self.Events.Hit:Fire(Result)

end

function Projectile:HandleHit(Result)

	self:OnHit(Result)

	if self:ShouldDestroyOnHit() then
		self:Destroy()
	end

end

--------------------------------------------------
-- Cleanup
--------------------------------------------------

function Projectile:Destroy()

	if not self._Alive then
		return
	end

	self._Alive = false


	self.Events.Destroyed:Fire()

	self.Events.PositionChanged:Destroy()
	self.Events.Hit:Destroy()
	self.Events.Destroyed:Destroy()

	for _, Visual in ipairs(self.Visuals) do

		if Visual and Visual.Parent then
			Visual:Destroy()
		end

	end

	table.clear(self.Visuals)

end

return Projectile