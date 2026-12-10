local snippets = {}

local joint_acc = "Assets:TradeRepublic:Joint"
local personal_acc = "Assets:TradeRepublic:Personal"
local investment_acc = "Assets:Investment:ETF:SP500"

local function genSnippets(trigger, transaction)
	return s(trigger, transaction)
end

local function gentransaction(payee, expense_account, asset_account, amount)
	amount = amount or "0.0"
	return fmt(
		[[
  {} * "{}"
    {}
    {}              {} EUR
  ]],
		{
			d(1, function()
				return sn(nil, { i(1, os.date("%Y-%m-%d")) })
			end, {}), -- Date
			t(payee), -- Payee
			t(asset_account),
			t(expense_account),
			i(2, amount),
		}
	)
end

-- Groceries store
local function groceries(store)
	local trigger = string.lower(store)
	local trans = gentransaction(store, "Expenses:Shared:Groceries", joint_acc)
	return genSnippets(trigger, trans)
end

local stores = { "Aldi", "Lidl", "Rewe", "Kaufland", "HIT", "Joybuy", "go-asia", "Rossmann", "Netto" }

for _, store in ipairs(stores) do
	table.insert(snippets, groceries(store))
end
-- Groceries store end
--
-- Investment weekly
local inv_tran = gentransaction("S&P 500", investment_acc, personal_acc, "100")
local inv_sni = genSnippets("sp500", inv_tran)
table.insert(snippets, inv_sni)

--GPT
table.insert(
	snippets,
	genSnippets("gpt", gentransaction("OpenAI", "Expenses:Shared:Utility:Subscription", joint_acc, "18"))
)

--Mensa Garching
table.insert(snippets, genSnippets("mensa", gentransaction("Mensa-Garching", "Expenses:Shared:DineOut", joint_acc)))

--Deutschland ticket
table.insert(
	snippets,
	genSnippets("dlt", gentransaction("MVG", "Expenses:Personal:PublicTransport ", personal_acc, "43"))
)
return snippets
