# Datacircle tools for avante.nvim

Find the best GTM APIs. We benchmark all the GTM APIs and we put the results on our website.

Our website: https://datacircle.dev

This plugin gives [avante.nvim](https://github.com/yetone/avante.nvim) four tools that call Datacircle's open API, https://api.datacircle.dev/v1. You add them to avante's `custom_tools`, and avante's agent calls them when you ask about GTM APIs in its sidebar. You need no key and no account.

| Tool | What the tool gives | Call |
| --- | --- | --- |
| `datacircle_list_apis` | Every GTM API on Datacircle, with the API's slug, number of plans, number of providers and best plan | `GET /apis` |
| `datacircle_best_plans` | One API's plans, sorted by score out of 100, best first. Each plan comes with a rank and a price per 1,000 calls | `GET /apis/{slug}/best` |
| `datacircle_search_plans` | Plans that match a provider or plan name, on all APIs or on one API. You can sort them by score, provider or price | `GET /plans` |
| `datacircle_provider` | The APIs a provider sells, and the provider's rank on each API | `GET /providers/{slug}` |

## Install

With [lazy.nvim](https://github.com/folke/lazy.nvim), add the plugin to avante's dependencies and the tools to its `custom_tools`:

```lua
{
  "yetone/avante.nvim",
  build = "make",
  event = "VeryLazy",
  version = false,
  dependencies = {
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    "waynehamadi/avante-datacircle.nvim",
  },
  opts = {
    -- your provider and other options
    custom_tools = function()
      return require("avante-datacircle").tools()
    end,
  },
}
```

With another plugin manager, install `waynehamadi/avante-datacircle.nvim` and set `custom_tools` the same way in `require("avante").setup({...})`.

It needs `curl`, which avante needs too. It works with avante.nvim 0.4.0 and later.

## Use the tools

Ask avante a question about GTM APIs, for example:

- Which email finder API is best, and what does its best plan cost per 1,000 emails?
- On which APIs does Bright Data rank best?
- Give me the 3 cheapest plans of the email-finder API.

The agent calls the tools it needs and answers with the plans, their scores and their prices.

## Keep your own tools

`tools()` gives a list, so you can add it to your own tools:

```lua
custom_tools = function()
  return vim.list_extend({ my_tool }, require("avante-datacircle").tools())
end,
```

To give the agent only some of the tools, filter them by name:

```lua
custom_tools = function()
  return vim.tbl_filter(function(tool)
    return tool.name ~= "datacircle_provider"
  end, require("avante-datacircle").tools())
end,
```

`tools()` takes two options: `base_url`, the API's address (https://api.datacircle.dev/v1 when left out), and `timeout`, the seconds a call may take (30 when left out).

## Make each call yourself

Each tool's `func` runs without the agent too. Called without a callback, it waits and returns the answer as JSON text:

```lua
local tools = require("avante-datacircle").tools()
local answer = tools[2].func({ slug = "email-finder", limit = 3 }, {})
print(answer)
```

## What the agent reads

Each tool gives the agent a JSON object as text. Each plan comes with a rank, provider, plan, score, price per 1,000 (`perThousand`, in dollars) and a page on datacircle.dev. That page lists every field.

When the API gives no data, for example for an unknown slug, the tool returns `{"error": "..."}` with the API's message, and a hint to the tool that has the data. The agent can then call again.

Each call runs `curl` in the background, so Neovim never waits for the API. If the network fails, the tool fails with curl's message. The API takes 60 calls a minute from one address. After a 429 answer, the call waits once, as long as the API asks, and tries again.

## Test

`tests/live.lua` calls each tool on the live API:

```bash
nvim --headless -u NONE --cmd "set rtp+=." -l tests/live.lua
```

## License

MIT. The API's data is under CC BY 4.0: https://datacircle.dev
