-- Standalone Luau CLI runner. The existing layout tests are placeholders.
for _, path in ipairs({
	"./test_css_layout",
	"./test_native_layout",
	"./test_stylesheet",
	"./test_html_attributes",
}) do
	local test = require(path)
	test()
	print(`PASS {path}`)
end
