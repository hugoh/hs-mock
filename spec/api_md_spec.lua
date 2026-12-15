local DOC = [==[
# HsMockCtl

Test controls.

## alerts


```lua
table[]
```

One entry per alert.

## flush


```lua
function HsMockCtl.flush()
```

---

# hs_mock

The module.

## new


```lua
function hs_mock.new()
```

---

# HsMockTask

## __index


```lua
HsMockTask
```

## start


```lua
function HsMockTask.start(self: HsMockTask)
```

---

# HsMockMenubar

## delete


```lua
function HsMockMenubar.delete(self: HsMockMenubar)
```
]==]

local function render(doc)
	local input, output = os.tmpname(), os.tmpname()
	local file = assert(io.open(input, "w"))
	file:write(doc)
	file:close()
	assert(os.execute(("lua scripts/api-md.lua %q %q"):format(input, output)))
	local rendered = assert(io.open(output)):read("a")
	os.remove(input)
	os.remove(output)
	return rendered
end

describe("api-md", function()
	local page

	before_each(function() page = render(DOC) end)

	local function has(text) assert.is_truthy(page:find(text, 1, true), "missing: " .. text) end

	it("puts the module first under one page title", function()
		assert.equals(1, page:find("# API\n\n## hs_mock", 1, true))
		has("\n## HsMockCtl\n")
	end)

	it("badges each member by kind, with its own anchor", function()
		has('### <span class="badge badge-func"></span> new() { #hs_mock-new }')
		has('### <span class="badge badge-var"></span> alerts { #HsMockCtl-alerts }')
		has('### <span class="badge badge-meth"></span> flush() { #HsMockCtl-flush }')
	end)

	it("drops __index", function() assert.is_falsy(page:find("__index", 1, true)) end)
end)
