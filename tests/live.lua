-- Calls each tool on the live API, as a script calls it (no callback), and checks its answer.
-- nvim --headless -u NONE --cmd "set rtp+=." -l tests/live.lua
local tools = require("avante-datacircle").tools()
local by_name = {}
for _, tool in ipairs(tools) do
  by_name[tool.name] = tool
end

local failed = 0
local function call(name, input)
  local result, err = by_name[name].func(input, {})
  if err then return nil, err end
  return vim.json.decode(result)
end
local function check(label, ok)
  print((ok and "ok   " or "FAIL ") .. label)
  if not ok then failed = failed + 1 end
end

local apis = call("datacircle_list_apis", { query = "email" })
check("datacircle_list_apis", apis and apis.total > 0 and apis.apis[1].slug ~= nil)
local best = call("datacircle_best_plans", { slug = "email-finder", limit = 3 })
check("datacircle_best_plans", best and #best.plans == 3 and best.plans[1].rank == 1)
local plans = call("datacircle_search_plans", { query = "bright data", sort = "price", limit = 3 })
check("datacircle_search_plans", plans and plans.total > 0 and #plans.plans <= 3)
local provider = call("datacircle_provider", { slug = "Bright Data" })
check("datacircle_provider", provider and provider.total > 0 and provider.apis[1].api ~= nil)
local unknown = call("datacircle_best_plans", { slug = "no-such-api" })
check("an unknown slug gives the API's error", unknown and type(unknown.error) == "string")
local _, down = require("avante-datacircle").tools({ base_url = "http://127.0.0.1:9" })[1].func({}, {})
check("a failed call gives curl's error", type(down) == "string")

print(failed == 0 and "all passed" or (failed .. " failed"))
os.exit(failed == 0 and 0 or 1)
