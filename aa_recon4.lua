-- Anime Adventures recon 4: scan client scripts only
local RS = game:GetService("ReplicatedStorage")
local out = {}
local function w(s) out[#out + 1] = tostring(s) end

local TARGETS = {
    "buy_from_banner", "redeem_loot", "buy_item_generic", "redeem_code",
    "exchange_legacy_gems", "request_buy_trait_reroll", "buy_gold_shop_item",
    "use_item", "craft_item", "client_to_server",
}
local CTX = 7
local MAXSCRIPTS = 900

local roots = {}
local src = RS:FindFirstChild("src")
if src and src:FindFirstChild("client") then roots[#roots + 1] = src.client end
roots[#roots + 1] = game:GetService("StarterPlayer")
roots[#roots + 1] = game:GetService("StarterGui")
roots[#roots + 1] = game:GetService("ReplicatedFirst")

local scanned, bcOk, bcFail = 0, 0, 0
local hits = {}
for _, t in ipairs(TARGETS) do hits[t] = {} end

local function getBc(inst)
    local ok, b = pcall(function() return getscriptbytecode(inst) end)
    if ok and type(b) == "string" and #b > 0 then return b end
    return nil
end

for _, root in ipairs(roots) do
    for _, d in ipairs(root:GetDescendants()) do
        if scanned >= MAXSCRIPTS then break end
        if d:IsA("LuaSourceContainer") then
            scanned = scanned + 1
            local bc = getBc(d)
            if bc then
                bcOk = bcOk + 1
                for _, t in ipairs(TARGETS) do
                    if #hits[t] < 2 and string.find(bc, t, 1, true) then
                        hits[t][#hits[t] + 1] = d
                    end
                end
            else
                bcFail = bcFail + 1
            end
        end
    end
end
w("scanned=" .. scanned .. " bcOk=" .. bcOk .. " bcFail=" .. bcFail)

local cache = {}
local function getSrc(inst)
    local key = tostring(inst)
    if cache[key] ~= nil then return cache[key] end
    local ok, res = pcall(decompile, inst)
    cache[key] = ok and type(res) == "string" and res or false
    return cache[key]
end

local function showContext(inst, word)
    local src = getSrc(inst)
    if not src then w("   decompile fail"); return end
    local ls = {}
    for line in string.gmatch(src, "[^\n]*") do ls[#ls + 1] = line end
    local from, n = 1, 0
    while n < 2 do
        local a, b = string.find(src, word, from, true)
        if not a then break end
        n = n + 1
        local ln = 1
        for _ in string.gmatch(string.sub(src, 1, a), "\n") do ln = ln + 1 end
        w("   " .. inst:GetFullName() .. " :" .. ln)
        for i = math.max(1, ln - CTX), math.min(#ls, ln + CTX) do
            w("   " .. string.sub(ls[i], 1, 190))
        end
        from = b + 1
    end
    if n == 0 then w("   (no textual match after decompile)") end
end

for _, t in ipairs(TARGETS) do
    w("")
    w("==== " .. t .. " (" .. #hits[t] .. ")")
    for i, inst in ipairs(hits[t]) do
        if i == 1 then showContext(inst, t) else w("   also: " .. inst:GetFullName()) end
    end
end

local text = table.concat(out, "\n")
pcall(writefile, "aa_recon4.txt", text)
pcall(setclipboard, text)
print(text)
