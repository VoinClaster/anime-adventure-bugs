-- AA buy_from_banner arg fuzz (one call per case)
local RS = game:GetService("ReplicatedStorage")
local c2s = RS:FindFirstChild("endpoints") and RS.endpoints:FindFirstChild("client_to_server")
local fn = c2s and c2s:FindFirstChild("buy_from_banner", true)
local out = {}
local function w(s) out[#out + 1] = tostring(s) end

local function sval(v, depth)
    depth = depth or 0
    local t = type(v)
    if t == "string" then
        if #v > 120 then return '"' .. string.sub(v, 1, 120) .. '"..' .. #v end
        return '"' .. v .. '"'
    elseif t == "number" or t == "boolean" or t == "nil" then
        return tostring(v)
    elseif t == "table" then
        if depth >= 3 then return "{..}" end
        local parts, n = {}, 0
        for k, x in pairs(v) do
            n = n + 1
            if n > 12 then parts[#parts + 1] = "..." break end
            parts[#parts + 1] = tostring(k) .. "=" .. sval(x, depth + 1)
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    end
    return "<" .. t .. ">"
end

local function T(label, ...)
    if not fn then w(label .. " -> NO REMOTE") return end
    local n = select("#", ...)
    local args = { ... }
    local t0 = os.clock()
    local ok, res = pcall(fn.InvokeServer, fn, unpack(args, 1, n))
    local dt = math.floor((os.clock() - t0) * 1000)
    w(label .. " -> ok=" .. tostring(ok) .. " (" .. dt .. "ms) " .. (ok and sval(res) or tostring(res)))
end

w("remote=" .. tostring(fn) .. " parent=" .. tostring(fn and fn.Parent))
T("baseline EventClover, gems", "EventClover", "gems")
T("Halloween2026, gems", "Halloween2026", "gems")
T("Summer2026, gems", "Summer2026", "gems")
T("MistyVillage, gems", "MistyVillage", "gems")
T("Legacy, gems", "Legacy", "gems")
T("EventClover, ticket", "EventClover", "ticket")
T("EventClover, tickets", "EventClover", "tickets")
T("EventClover, summon_ticket", "EventClover", "summon_ticket")
T("EventClover, free", "EventClover", "free")
T("EventClover, empty str", "EventClover", "")
T("EventClover, nil", "EventClover", nil)
T("EventClover, no args", "EventClover")
T("BogusBanner, gems", "BogusBanner", "gems")
T("EventClover, gems, 999", "EventClover", "gems", 999)
T("EventClover, {}, 1", "EventClover", {}, 1)

local text = table.concat(out, "\n")
pcall(writefile, "aa_banner_test.txt", text)
pcall(setclipboard, text)
print(text)
