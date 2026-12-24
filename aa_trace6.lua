-- Anime Adventures recon 6: trace remote calls made by the client (args + caller)
-- read-only: observes namecalls, does not alter behaviour
local LINES = {}
local COUNT = 0
local MAX = 600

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
            if n > 14 then parts[#parts + 1] = "..." break end
            parts[#parts + 1] = tostring(k) .. "=" .. sval(x, depth + 1)
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    elseif t == "Instance" then
        return v.ClassName .. ":" .. v.Name
    elseif t == "Vector2" or t == "Vector3" then
        return t .. "(" .. tostring(math.floor(v.X * 100) / 100) .. "," .. tostring(math.floor(v.Y * 100) / 100) .. ")"
    end
    return "<" .. t .. ">"
end

local function callerLoc()
    for lvl = 2, 9 do
        local ok, src, line = pcall(debug.info, lvl, "sl")
        if ok and type(src) == "string" and src ~= "" and src ~= "=[C]" then
            return string.sub(src, -70) .. ":" .. tostring(line)
        end
    end
    return "?"
end

local function logLine(m, self, where, ...)
    COUNT = COUNT + 1
    if COUNT > MAX then return end
    local parts = {}
    for i = 1, select("#", ...) do
        parts[#parts + 1] = sval(select(i, ...))
    end
    local line = ("%s %s.%s(%s) @ %s"):format(m, self.ClassName, self.Name, table.concat(parts, ", "), where)
    LINES[#LINES + 1] = line
    if COUNT <= 12 or COUNT % 25 == 0 then print("[TRACE " .. COUNT .. "] " .. string.sub(line, 1, 400)) end
    pcall(writefile, "aa_trace.txt", table.concat(LINES, "\n"))
end

local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
    local m = getnamecallmethod()
    if not getgenv().AA_TRACE_OFF and (m == "InvokeServer" or m == "FireServer" or m == "InvokeServerAsync") then
        logLine(m, self, callerLoc(), ...)
    end
    return oldNamecall(self, ...)
end))

getgenv().AA_TRACE_OFF = false
getgenv().AA_DUMP = function()
    local text = table.concat(LINES, "\n")
    pcall(writefile, "aa_trace.txt", text)
    pcall(setclipboard, text)
    print("[TRACE] dumped " .. #LINES .. " lines")
end
print("[TRACE] on. тапай действия в игре. Стоп: getgenv().AA_TRACE_OFF = true. Дамп в буфер: getgenv().AA_DUMP()")
