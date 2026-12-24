-- AA buy_from_banner paced probe (4s between calls, rate limit safe)
local RS = game:GetService("ReplicatedStorage")
local s2c = RS.endpoints.server_to_client
local fn = RS.endpoints.client_to_server:FindFirstChild("buy_from_banner")
local out, pending = {}, {}
local function w(s) out[#out + 1] = tostring(s) end

local SKIP = {
    look_client = true, fx_start = true, fx_stop = true, start_persistent_effect = true,
    stop_persistent_effect = true, play_ui_sfx = true, unit_primary_cooldown_sync = true,
    pet_spawned = true, show_chat_message = true,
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
        local skip = SKIP[name] or string.sub(name, -22) == "_remaining_time_changed"
        if not skip then
            local ok = pcall(function()
                ev.OnClientEvent:Connect(function(...)
                    local parts = {}
                    for i = 1, select("#", ...) do parts[#parts + 1] = sval(select(i, ...)) end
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
    task.wait(1.0)
    w("    call ok=" .. tostring(ok) .. " " .. dt .. "ms ret=" .. (ok and sval(res) or tostring(res)))
    for i = 1, math.min(#pending, 12) do w(pending[i]) end
    if #pending > 12 then w("    ... +" .. (#pending - 12) .. " events") end
end

task.wait(5)
case("EventClover Gold", "EventClover", "Gold")
task.wait(4.5)
case("EventClover ticket", "EventClover", "ticket")
task.wait(4.5)
case("EventClover free", "EventClover", "free")
task.wait(4.5)
case("EventClover gems [control]", "EventClover", "gems")
task.wait(4.5)
case("Legacy Gold", "Legacy", "Gold")
task.wait(4.5)
case("Summer2026 Gold", "Summer2026", "Gold")
task.wait(4.5)
case("EventClover summon_ticket", "EventClover", "summon_ticket")
task.wait(4.5)
case("EventClover 0", "EventClover", 0)

local text = table.concat(out, "\n")
pcall(writefile, "aa_sniff_paced.txt", text)
pcall(setclipboard, text)
print(text)
