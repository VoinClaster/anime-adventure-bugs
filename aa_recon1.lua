-- Anime Adventures recon pass 1: remotes, script caps
local RS = game:GetService("ReplicatedStorage")
local out = {}
local function w(s) out[#out + 1] = tostring(s) end
w("place " .. game.PlaceId .. " job " .. game.JobId)
w("caps disasm=" .. type(disassemble) .. " decomp=" .. type(decompile) .. " bytecode=" .. type(getscriptbytecode) .. " gc=" .. type(getgc) .. " hook=" .. type(hookmetamethod) .. " namecall=" .. type(hookfunction))
w("place " .. game.PlaceId .. " job " .. tostring(game.JobId) .. " user " .. game:GetService("Players").LocalPlayer.Name)

local function walk(root, path, depth, maxDepth)
    if depth > maxDepth then return end
    local n = 0
    for _, c in ipairs(root:GetChildren()) do
        local p = path .. "." .. c.Name
        if c:IsA("RemoteEvent") or c:IsA("RemoteFunction") or c:IsA("UnreliableRemoteEvent") then
            w("R " .. c.ClassName:sub(1, 3) .. " " .. p)
            n = n + 1
        elseif c:IsA("ModuleScript") or c:IsA("Script") or c:IsA("LocalScript") then
            w("S " .. c.ClassName:sub(1, 3) .. " " .. p)
        elseif c:IsA("Folder") or c:IsA("Model") then
            local sub = 0
            for _ in ipairs(c:GetChildren()) do sub = sub + 1 end
            if sub > 0 and sub < 60 and depth < maxDepth then
                w("D " .. p .. " (" .. sub .. ")")
                walk(c, p, depth + 1, maxDepth)
            elseif sub >= 60 then
                w("D " .. p .. " (" .. sub .. " big)")
            end
        end
    end
end
walk(RS, "RS", 0, 3)

local function listScripts(root, path, cap)
    local n = 0
    for _, c in ipairs(root:GetDescendants()) do
        if c:IsA("LuaSourceContainer") then
            n = n + 1
            if n <= cap then w("SC " .. c.ClassName:sub(1, 4) .. " " .. c:GetFullName()) end
        end
    end
    w("total scripts in " .. path .. " = " .. n)
end
listScripts(game:GetService("StarterPlayer"), "StarterPlayer", 80)
listScripts(game:GetService("ReplicatedFirst"), "ReplicatedFirst", 20)

local pg = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
if pg then
    local names = {}
    for _, c in ipairs(pg:GetChildren()) do names[#names + 1] = c.Name .. ":" .. c.ClassName end
    w("PG: " .. table.concat(names, ", "))
end

local t = table.concat(out, "\n")
pcall(writefile, "aa_recon1.txt", t)
pcall(setclipboard, t)
print(t)
