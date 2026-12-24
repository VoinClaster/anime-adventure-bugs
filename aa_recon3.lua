-- Anime Adventures recon pass 3: find client code calling target remotes
local RS = game:GetService("ReplicatedStorage")
local out = {}
local function w(s) out[#out + 1] = tostring(s) end

local TARGETS = {
    "buy_from_banner", "redeem_loot", "use_item", "craft_item",
    "buy_item_generic", "redeem_code", "exchange_legacy_gems",
}
local CTX = 7
local MAXSCRIPTS = 1500

local roots = { RS, game:GetService("StarterPlayer"), game:GetService("StarterGui"), game:GetService("ReplicatedFirst") }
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
w("scanned=" .. scanned .. " bcOk=" .. bcOk .. " bcFail=" .. bcFail .. " decompile=" .. type(decompile))

local function showContext(inst, word)
    local ok, src = pcall(decompile, inst)
    if not ok or type(src) ~= "string" then
        w("   decompile fail: " .. tostring(src))
        return
    end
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
            w("   " .. string.sub(ls[i], 1, 180))
        end
        from = b + 1
    end
    if n == 0 then w("   (bytecode match only, no text after decompile)") end
end

for _, t in ipairs(TARGETS) do
    w("")
    w("==== " .. t .. " (" .. #hits[t] .. ")")
    for i, inst in ipairs(hits[t]) do
        if i == 1 then showContext(inst, t) else w("   also: " .. inst:GetFullName()) end
    end
end

local text = table.concat(out, "\n")
pcall(writefile, "aa_recon3.txt", text)
pcall(setclipboard, text)
print(text)
