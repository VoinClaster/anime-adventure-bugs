-- AA state reader: calls read-only getters and prints compact results
local RS = game:GetService("ReplicatedStorage")
local c2s = RS.endpoints.client_to_server
local out = {}
local function w(s) out[#out + 1] = tostring(s) end

local function sval(v, depth)
    depth = depth or 0
    local t = type(v)
    if t == "string" then
        if #v > 90 then return '"' .. string.sub(v, 1, 90) .. '"..' .. #v end
        return '"' .. v .. '"'
    elseif t == "number" or t == "boolean" or t == "nil" then
        return tostring(v)
    elseif t == "table" then
        if depth >= 2 then return "{..}" end
        local parts, n = {}, 0
        for k, x in pairs(v) do
            n = n + 1
            if n > 30 then parts[#parts + 1] = "...+" .. tostring(n) break end
            parts[#parts + 1] = tostring(k) .. "=" .. sval(x, depth + 1)
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    end
    return "<" .. t .. ">"
end

local function call(name, ...)
    local fn = c2s:FindFirstChild(name)
    if not fn then w("!! no remote " .. name) return nil end
    local args = { ... }
    local ok, res = pcall(fn.InvokeServer, fn, unpack(args))
    w("== " .. name .. " ok=" .. tostring(ok) .. " -> " .. (ok and sval(res, 0) or tostring(res):sub(1, 300)))
    return ok and res or nil
end

call("get_player_session")
call("get_lobby_more_params")
call("get_hatch_setup_data")
call("get_hatch_setup_data", "EventClover")
call("get_evolve_ready_units")
call("get_auto_state")
call("get_player_team")
call("get_current_event")
call("get_dm_ref")
call("hub_get_state")
call("get_arena_auto")
call("get_auto_mode_data")

w("-- profile attrs")
local pl = game:GetService("Players").LocalPlayer
for k, v in pairs(pl:GetAttributes()) do w("  pl." .. tostring(k) .. " = " .. sval(v)) end

local text = table.concat(out, "\n")
pcall(writefile, "aa_state.txt", text)
pcall(setclipboard, text)
print(text)
