-- Anime Adventures trace v3 (skips obfuscated hex remotes): filtered + deduped, safe under errors
local LINES = {}
local IDX = {}
local COUNT = 0
local MAX = 2000
local SKIP = { look_server = true, request_update_leaderboard = true, request_infinite_tower_leaderboard = true, get_tournament_leaderboard = true, get_guild_tournament_leaderboard = true, request_infinite_leaderboard = true }

local function sval(v, depth)
    depth = type(depth) == "number" and depth or 0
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
            if n > 14 then parts[#parts + 1] = "..." break end
            parts[#parts + 1] = tostring(k) .. "=" .. sval(x, depth + 1)
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    elseif t == "Instance" then
        return v.ClassName .. ":" .. v.Name
    end
    return "<" .. t .. ">"
end

local function logLine(m, self, ...)
    local nm = self.Name
    if SKIP[nm] or (type(nm) == "string" and (#nm == 12 and nm:match("^%x+$"))) then return end
    local parts = {}
    for i = 1, select("#", ...) do
        local v = select(i, ...)
        parts[#parts + 1] = sval(v)
    end
    local line = ("%s %s(%s)"):format(self.Name, m == "FireServer" and "Fire" or "Invoke", table.concat(parts, ", "))
    local k = IDX[line]
    if k then
        local e = LINES[k]
        e.n = e.n + 1
    elseif #LINES < MAX then
        LINES[#LINES + 1] = { text = line, n = 1 }
        IDX[line] = #LINES
        COUNT = COUNT + 1
        if COUNT <= 15 then print("[TRACE " .. COUNT .. "] " .. string.sub(line, 1, 300)) end
    end
end

local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
    local m = getnamecallmethod()
    if not getgenv().AA_TRACE_OFF and (m == "InvokeServer" or m == "FireServer" or m == "InvokeServerAsync") then
        pcall(logLine, m, self, ...)
    end
    return oldNamecall(self, ...)
end))

getgenv().AA_TRACE_OFF = false
getgenv().AA_DUMP = function()
    local out = {}
    for _, e in ipairs(LINES) do
        out[#out + 1] = e.text .. (e.n > 1 and ("  x" .. e.n) or "")
    end
    local text = table.concat(out, "\n")
    pcall(writefile, "aa_trace2.txt", text)
    pcall(setclipboard, text)
    print("[TRACE] auto-dumped " .. #LINES .. " lines")
end
local lastDumped = 0
task.spawn(function()
    while true do
        task.wait(8)
        if #LINES > lastDumped then
            lastDumped = #LINES
            getgenv().AA_DUMP()
        end
    end
end)
print("[TRACE] on. Авто-дамп каждые 8с в буфер и aa_trace2.txt")
