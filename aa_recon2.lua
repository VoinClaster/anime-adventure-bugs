-- Anime Adventures recon pass 2: endpoints & client source tree
local RS = game:GetService("ReplicatedStorage")
local out = {}
local function w(s) out[#out + 1] = tostring(s) end

local function compact(list, perLine)
    local lines, buf = {}, {}
    for i, s in ipairs(list) do
        buf[#buf + 1] = s
        if #buf >= perLine then
            lines[#lines + 1] = table.concat(buf, ", ")
            buf = {}
        end
    end
    if #buf > 0 then lines[#lines + 1] = table.concat(buf, ", ") end
    return lines
end

local function dumpFolder(path, label)
    local f = RS
    for _, seg in ipairs(path) do
        f = f and f:FindFirstChild(seg)
    end
    if not f then w("!! no " .. label) return nil end
    local items = {}
    for _, c in ipairs(f:GetChildren()) do
        items[#items + 1] = c.Name .. "/" .. c.ClassName
    end
    w("== " .. label .. " (" .. #items .. ")")
    for _, ln in ipairs(compact(items, 6)) do w(ln) end
    return f
end

dumpFolder({ "endpoints", "client_to_server" }, "C2S")
dumpFolder({ "endpoints", "server_to_client" }, "S2C")

local function tree(inst, prefix, depth, cap)
    local n = 0
    for _, c in ipairs(inst:GetChildren()) do
        n = n + 1
        if n > cap then w(prefix .. "...many") break end
        local tag = c:IsA("ModuleScript") and "M" or c:IsA("LocalScript") and "L" or c:IsA("Script") and "S" or c:IsA("RemoteEvent") and "RE" or c:IsA("RemoteFunction") and "RF" or c:IsA("Folder") and "D" or c.ClassName:sub(1, 3)
        w(prefix .. c.Name .. "/" .. tag)
        if depth > 0 and (c:IsA("Folder") or c:IsA("Model")) then
            tree(c, prefix .. "  ", depth - 1, 60)
        end
    end
end

local src = RS:FindFirstChild("src")
if src then
    for _, part in ipairs({ "client", "core" }) do
        local p = src:FindFirstChild(part)
        if p then
            w("== src." .. part)
            tree(p, " ", 2, 200)
        end
    end
end

local evRoot = RS:FindFirstChild("endpoints")
local c2s = evRoot and evRoot:FindFirstChild("client_to_server")
if c2s then
    local byClass = {}
    for _, c in ipairs(c2s:GetChildren()) do
        byClass[c.ClassName] = (byClass[c.ClassName] or 0) + 1
    end
    for k, v in pairs(byClass) do w("class " .. k .. " = " .. v) end
    local first = c2s:GetChildren()[1]
    if first then
        w("sample path " .. first:GetFullName())
        for k, v in pairs(first:GetAttributes()) do w("  attr " .. tostring(k) .. " = " .. tostring(v)) end
    end
end

local t = table.concat(out, "\n")
pcall(writefile, "aa_recon2.txt", t)
pcall(setclipboard, t)
print(t)
