-- AA find mystery RemoteEvents by name
local NAMES = { "180087532a44", "b372b9aa7ee2", "664c241a7e5c" }
local out = {}
local function w(s) out[#out + 1] = tostring(s) end
local want = {}
for _, n in ipairs(NAMES) do want[n] = true end

local found = {}
local ok, desc = pcall(function() return game:GetDescendants() end)
if ok then
    for _, d in ipairs(desc) do
        if want[d.Name] and d:IsA("RemoteEvent") then
            found[#found + 1] = d
            w("FOUND " .. d:GetFullName() .. " parentClass=" .. d.Parent.ClassName)
        end
    end
else
    w("GetDescendants failed: " .. tostring(desc))
end
w("found " .. #found)

local function dumpSiblings(parent)
    local names = {}
    for _, c in ipairs(parent:GetChildren()) do
        names[#names + 1] = c.Name .. "/" .. c.ClassName:sub(1, 3)
    end
    return table.concat(names, ", ")
end
if found[1] then
    w("SIBLINGS of " .. found[1].Parent:GetFullName() .. ":")
    w(dumpSiblings(found[1].Parent))
end

local text = table.concat(out, "\n")
pcall(writefile, "aa_find10.txt", text)
pcall(setclipboard, text)
print(text)
