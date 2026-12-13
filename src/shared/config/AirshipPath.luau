--!strict
-- Flugbahn des Luftschiffs: Server und Client rechnen mit derselben Serverzeit.

local AirshipPath = {}

AirshipPath.RADIUS = 165
AirshipPath.HEIGHT = 62
AirshipPath.PERIOD = 100

-- Ort und Blickrichtung zur Serverzeit t
function AirshipPath.at(t: number): CFrame
	local angle = (t / AirshipPath.PERIOD) * math.pi * 2
	local position = Vector3.new(
		math.cos(angle) * AirshipPath.RADIUS,
		AirshipPath.HEIGHT + math.sin(t * 0.6) * 2,
		math.sin(angle) * AirshipPath.RADIUS
	)
	local forward = Vector3.new(-math.sin(angle), 0, math.cos(angle))
	return CFrame.lookAt(position, position + forward)
end

return AirshipPath
