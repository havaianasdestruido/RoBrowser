-- Run with the Luau CLI via tests/run.luau.
local HTMLParser = require("../src/shared/parsers/HTMLParser")

-- The original attribute parser, retained as a behavioral reference.
local function referenceAttributes(attrString)
	local attrs = {}
	for key, value in string.gmatch(attrString, '(%w+)[%s]*=[%s]*["\'](.-)["\']') do
		attrs[key] = value
	end
	for key in string.gmatch(attrString, "(%w+)[%s/>]") do
		if not attrs[key] then
			attrs[key] = true
		end
	end
	return attrs
end

local function check(attrString)
	local actual = HTMLParser.parse("<div" .. attrString .. "></div>").children[1].attrs
	-- The parser strips a trailing slash from a self-closing tag first.
	local parsedAttrs = if string.sub(attrString, -1) == "/" then string.sub(attrString, 1, -2) else attrString
	local expected = referenceAttributes(parsedAttrs)
	for key, value in pairs(expected) do
		assert(actual[key] == value, `missing or different attribute {key} in {attrString}`)
	end
	for key, value in pairs(actual) do
		assert(expected[key] == value, `unexpected attribute {key} in {attrString}`)
	end
end

return function()
	for _, attrs in ipairs({
		"", " ", " disabled ", " disabled", " disabled/", " a='x'", ' a="x" a="y"',
		' a="" a ', ' a="hello world"', ' a="foo/bar"', " a='x\"y'", " a = 'x' b\t",
		' data-id="abc" checked ', " a=unquoted foo", ' a="' .. string.rep("a", 8192) .. '"',
	}) do
		check(attrs)
	end

	-- Exercise mixed punctuation, whitespace, quotes, and duplicate words deterministically.
	local chars = { "a", "b", "0", "_", "-", " ", "\t", "/", "=", "'", '"' }
	local state = 7
	for _ = 1, 2000 do
		local parts = { " " }
		state = (state * 48271) % 2147483647
		for _ = 1, state % 60 do
			state = (state * 48271) % 2147483647
			table.insert(parts, chars[state % #chars + 1])
		end
		check(table.concat(parts))
	end
end
