function InZone(z, p)
    if z.minZ and p.z < z.minZ then return false end
    if z.maxZ and p.z > z.maxZ then return false end
    if z.radius then return #(p - z.center) <= z.radius end
    if z.points then
        local inside, j = false, #z.points
        for i = 1, #z.points do
            local a, b = z.points[i], z.points[j]
            if (a.y > p.y) ~= (b.y > p.y) and p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x then inside = not inside end
            j = i
        end
        return inside
    end
    local r = math.rad(-(z.heading or 0.0))
    local dx, dy = p.x - z.center.x, p.y - z.center.y
    local x = dx * math.cos(r) - dy * math.sin(r)
    local y = dx * math.sin(r) + dy * math.cos(r)
    return math.abs(x) <= z.width / 2 and math.abs(y) <= z.length / 2
end

local box = { center = vector3(0, 0, 0), length = 4.0, width = 2.0, heading = 90.0, minZ = -1.0, maxZ = 1.0 }
assert(InZone(box, vector3(1.5, 0, 0)) and not InZone(box, vector3(0, 1.5, 0)) and not InZone(box, vector3(0, 0, 2)))
assert(InZone({ radius = 1.0, center = vector3(0, 0, 0) }, vector3(0.5, 0.5, 0)))
local tri = { points = { vector2(0, 0), vector2(4, 0), vector2(0, 4) } }
assert(InZone(tri, vector3(1, 1, 0)) and not InZone(tri, vector3(3, 3, 0)))
