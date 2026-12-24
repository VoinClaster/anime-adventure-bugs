-- Anime Adventures recon 5: where does client code live?
local out = {}
local function w(s) out[#out + 1] = tostring(s) end
local PL = game:GetService("Players").LocalPlayer
local PG = PL:FindFirstChild("PlayerGui")
local PScr = PL:FindFirstChild("PlayerScripts")
local SP = game:GetService("StarterPlayer")

local function count(root, label)
    local c = 0
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("LuaSourceContainer") then c = c + 1 end
    end
    w(label .. " scripts=" .. c)
end
if PScr then count(PScr, "PlayerScripts") end
if PG then count(PG, "PlayerGui") end
local sg = game:GetService("StarterGui")
count(sg, "StarterGui")
local maxDepth = 0

local function list(root, label, cap)
    local n = 0
    for _, c in ipairs(root:GetChildren()) do
        n = n + 1
        if n <= cap then w(label .. " " .. c.ClassName .. " " .. c.Name) end
    end
    w(label .. " total children = " .. n)
end
if PScr then list(PScr, "PS", 40) end
if PG then list(PG, "PG", 30) end
list(sg, "SG", 30)

local T = { "buy_from_banner", "buy_item_generic", "redeem_loot", "exchange_legacy_gems" }
local scanned, hits = 0, {}
for _, t in ipairs(T) do hits[t] = {} end

local function scanRoot(root, label)
    if not root then return end
    local n = 0
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("LuaSourceContainer") then
            n = n + 1
            scanned = scanned + 1
            if scanned <= 6000 then
                local ok, bc = pcall(getscriptbytecode, d)
                if ok and type(bc) == "string" then
                    for _, t in ipairs(T) do
                        if #hits[t] < 3 and string.find(bc, t, 1, true) then
                            hits[t][#hits[t] + 1] = label .. ":" .. d:GetFullName()
                        end
                    end
                end
            end
        end
    end
    w(label .. " lua scripts=" .. n)
end
local svcs = { "ReplicatedStorage", "ReplicatedFirst", "StarterPlayer", "StarterGui", "Workspace" }
for _, sn in ipairs(svcs) do
    local ok, svc = pcall(game.GetService, game, sn)
    if ok and svc then scanRoot(svc, sn) end
end
scanRoot(PScr, "PlayerScripts")
scanRoot(PG, "PlayerGui")
for _, t in ipairs(T) do
    w("HITS " .. t .. " -> " .. table.concat(hits[t], " | "))
end

local main = SP:FindFirstChild("StarterPlayerScripts") and SP.StarterPlayerScripts:FindFirstChild("main")
if main then
    local ok, src = pcall(decompile, main)
    if ok and type(src) == "string" then
        local i = 0
        for line in string.gmatch(src, "[^\n]*") do
            i = i + 1
            if i <= 60 then w("MAIN " .. string.sub(line, 1, 170)) end
        end
        w("MAIN total lines=" .. i)
    else w("MAIN decompile fail " .. tostring(src)) end
else w("no StarterPlayerScripts.main") end

local text = table.concat(out, "\n")
pcall(writefile, "aa_recon5.txt", text)
pcall(setclipboard, text)
print(text)
