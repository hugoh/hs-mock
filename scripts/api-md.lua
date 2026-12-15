-- Turns LuaLS's doc.md into the API page: the module first, then the controls,
-- then the objects, with a kind badge and anchor on each member; drops the empty
-- section LuaLS adds for itself and the `__index` entries of metatable-backed
-- classes.
-- Usage: lua scripts/api-md.lua <doc.md> <out.md>

local ORDER = { "hs_mock", "HsMockCtl", "HsMockTask", "HsMockMenubar" }

local input, output = arg[1], arg[2]
local text = assert(io.open(input)):read("a")

local sections = {}
for section in (text .. "\n---\n"):gmatch("(.-)\n%-%-%-\n") do
	local name = section:match("^%s*# ([%w_]+)")
	if name then sections[name] = section:gsub("^%s+", ""):gsub("%s+$", "") end
end

local function kindOf(body)
	local target = body:match("```lua\nfunction ([%w_.:]+)")
	if not target then return "var", "" end
	return target:match("^hs_mock%.") and "func" or "meth", "()"
end

local function trim(block) return (block:gsub("^%s+", ""):gsub("%s+$", "")) end

local function render(section, class)
	local intro, members = {}, {}
	for line in (section .. "\n"):gmatch("(.-)\n") do
		local name = line:match("^## ([%w_]+)$")
		if name then
			table.insert(members, { name = name, lines = {} })
		elseif not line:match("^# ") then
			table.insert(members[#members] and members[#members].lines or intro, line)
		end
	end

	local parts = { "## " .. class, trim(table.concat(intro, "\n")) }
	for _, member in ipairs(members) do
		if member.name ~= "__index" then
			local body = trim(table.concat(member.lines, "\n"))
			local kind, call = kindOf(body)
			local heading = '### <span class="badge badge-%s"></span> %s%s { #%s-%s }'
			table.insert(parts, heading:format(kind, member.name, call, class, member.name))
			table.insert(parts, body .. "\n\n---")
		end
	end
	return table.concat(parts, "\n\n")
end

local parts = { "# API" }
for _, name in ipairs(ORDER) do
	table.insert(parts, render(assert(sections[name], "missing section: " .. name), name))
end

local out = assert(io.open(output, "w"))
-- LuaLS writes `@*param*` / `@*return*` tags.
local body = table.concat(parts, "\n\n"):gsub("\n@%*(%w+)%*", "\n**%1**")
out:write(body, "\n")
out:close()
