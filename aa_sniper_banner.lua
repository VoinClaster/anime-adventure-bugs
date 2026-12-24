-- AA s2c sniffer + buy_from_banner cases
local RS = game:GetService("ReplicatedStorage")
local s2c = RS.endpoints.server_to_client
local c2s = RS.endpoints.client_to_server
local fn = c2s:FindFirstChild("buy_from_banner")
local out = {}
local pending = {}
local function w(s) out[#out + 1] = tostring(s) end

local SKIP = {
    look_client = true, fx_start = true, fx_stop = true, start_persistent_effect = true,
    stop_persistent_effect = true, play_ui_sfx = true, level_time_remaining_changed = true,
    hatch_refresh_remaining_time_changed = true, unit_primary_cooldown_sync = true,
}

local function sval(v, depth)
    depth = depth or 0
    local t = type(v)
    if t == "string" then
        if #v > 110 then return '"' .. string.sub(v, 1, 110) .. '"..' .. #v end
        return '"' .. v .. '"'
    elseif t == "number" or t == "boolean" or t == "nil" then
        return tostring(v)
    elseif t == "table" then
        if depth >= 2 then return "{..}" end
        local parts, n = {}, 0
        for k, x in pairs(v) do
            n = n + 1
            if n > 10 then parts[#parts + 1] = "..." break end
            parts[#parts + 1] = tostring(k) .. "=" .. sval(x, depth + 1)
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    end
    return "<" .. t .. ">"
end

local seen = {}
for _, ev in ipairs(s2c:GetChildren()) do
    if ev:IsA("RemoteEvent") or ev:IsA("UnreliableRemoteEvent") then
        local name = ev.Name
        if not SKIP[name] then
            local ok = pcall(function()
                ev.OnClientEvent:Connect(function(...)
                    local parts = {}
                    for i = 1, select("#", ...) do
                        parts[#parts + 1] = sval(select(i, ...))
                    end
                    pending[#pending + 1] = "   <- " .. name .. "(" .. table.concat(parts, ", ") .. ")"
                end)
            end)
            if ok then seen[#seen + 1] = name end
        end
    end
end
w("watching " .. #seen .. " events")

local function case(label, ...)
    local n = select("#", ...)
    local args = { ... }
    w("=== " .. label)
    pending = {}
    local t0 = os.clock()
    local ok, res = pcall(fn.InvokeServer, fn, unpack(args, 1, n))
    local dt = math.floor((os.clock() - t0) * 1000)
    task.wait(0.9)
    w("    call ok=" .. tostring(ok) .. " " .. dt .. "ms ret=" .. (ok and sval(res) or tostring(res)))
    for i = 1, math.min(#pending, 14) do w(pending[i]) end
    if #pending > 14 then w("    ... +" .. (#pending - 14) .. " events") end
end

case("EventClover gems [baseline]", "EventClover", "gems")
case("EventClover ticket", "EventClover", "ticket")
case("EventClover free", "EventClover", "free")
case("EventClover empty str", "EventClover", "")
case("EventClover no args", "EventClover")
case("Halloween2026 gems", "Halloween2026", "gems")
case("Summer2026 gems", "Summer2026", "gems")
case("MistyVillage gems", "MistyVillage", "gems")
case("Legacy gems", "Legacy", "gems")
case("BogusBanner gems", "BogusBanner", "gems")
case("EventClover {}, 1", "EventClover", {}, 1)

local text = table.concat(out, "\n")
pcall(writefile, "aa_sniff.txt", text)
pcall(setclipboard, text)
print(text)
