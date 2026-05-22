--!strict

local Wall = {}

export type WallOptions = {
	Name: string?,
	Parent: Instance?,
	Position: Vector3?,
	Size: Vector3?,
	Color: Color3?,
	Material: Enum.Material?,
	Transparency: number?,
	CanCollide: boolean?,
	Anchored: boolean?,
}

export type LineOptions = WallOptions & {
	Start: Vector3,
	End: Vector3,
	Height: number?,
	Thickness: number?,
}

local DEFAULT_SIZE = Vector3.new(12, 8, 1)
local DEFAULT_COLOR = Color3.fromRGB(120, 120, 120)
local DEFAULT_MATERIAL = Enum.Material.Concrete

local function applyCommonOptions(part: Part, options: WallOptions)
	part.Name = options.Name or "Wall"
	part.Anchored = if options.Anchored == nil then true else options.Anchored
	part.CanCollide = if options.CanCollide == nil then true else options.CanCollide
	part.Material = options.Material or DEFAULT_MATERIAL
	part.Color = options.Color or DEFAULT_COLOR
	part.Transparency = options.Transparency or 0

	if options.Parent then
		part.Parent = options.Parent
	end
end

function Wall.create(options: WallOptions?): Part
	local resolvedOptions = options or {}
	local part = Instance.new("Part")

	part.Size = resolvedOptions.Size or DEFAULT_SIZE
	part.Position = resolvedOptions.Position or Vector3.zero
	applyCommonOptions(part, resolvedOptions)

	return part
end

function Wall.createLine(options: LineOptions): Part
	assert(options.Start, "Wall.createLine requires Start")
	assert(options.End, "Wall.createLine requires End")

	local startPosition = options.Start
	local endPosition = options.End
	local midpoint = (startPosition + endPosition) / 2
	local direction = endPosition - startPosition
	local length = direction.Magnitude

	assert(length > 0, "Wall.createLine Start and End must be different")

	local height = options.Height or 8
	local thickness = options.Thickness or 1
	local part = Wall.create({
		Name = options.Name,
		Parent = options.Parent,
		Position = midpoint + Vector3.new(0, height / 2, 0),
		Size = Vector3.new(thickness, height, length),
		Color = options.Color,
		Material = options.Material,
		Transparency = options.Transparency,
		CanCollide = options.CanCollide,
		Anchored = options.Anchored,
	})

	part.CFrame = CFrame.lookAt(part.Position, part.Position + direction)

	return part
end

function Wall.createRoom(parent: Instance, center: Vector3, width: number, depth: number, height: number?, thickness: number?): { Part }
	assert(width > 0, "Wall.createRoom width must be positive")
	assert(depth > 0, "Wall.createRoom depth must be positive")

	local resolvedHeight = height or 8
	local resolvedThickness = thickness or 1
	local halfWidth = width / 2
	local halfDepth = depth / 2

	return {
		Wall.createLine({
			Name = "WallNorth",
			Parent = parent,
			Start = center + Vector3.new(-halfWidth, 0, -halfDepth),
			End = center + Vector3.new(halfWidth, 0, -halfDepth),
			Height = resolvedHeight,
			Thickness = resolvedThickness,
		}),
		Wall.createLine({
			Name = "WallSouth",
			Parent = parent,
			Start = center + Vector3.new(halfWidth, 0, halfDepth),
			End = center + Vector3.new(-halfWidth, 0, halfDepth),
			Height = resolvedHeight,
			Thickness = resolvedThickness,
		}),
		Wall.createLine({
			Name = "WallEast",
			Parent = parent,
			Start = center + Vector3.new(halfWidth, 0, -halfDepth),
			End = center + Vector3.new(halfWidth, 0, halfDepth),
			Height = resolvedHeight,
			Thickness = resolvedThickness,
		}),
		Wall.createLine({
			Name = "WallWest",
			Parent = parent,
			Start = center + Vector3.new(-halfWidth, 0, halfDepth),
			End = center + Vector3.new(-halfWidth, 0, -halfDepth),
			Height = resolvedHeight,
			Thickness = resolvedThickness,
		}),
	}
end

return Wall
