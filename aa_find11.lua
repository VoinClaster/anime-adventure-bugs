-- AA find hashed RemoteEvents by intercepting FireServer
local out = {}
local seen = {}
local function w(s) out[#out + 1] = tostring(s) end

local function isHex12(n)
    return type(n) == "string" and #n == 12 and n:match("^%x+$") ~= nil
end

local function pathOf(inst)
    local parts = {}
    local cur = inst
    for _ = 1, 8 do
        if not cur then break end
        parts[#parts + 1] = cur.Name .. " [" .. cur.ClassName .. "]"
        cur = cur.Parent
    end
    return table.concat(parts, " <- ")
end

local old
old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
    local m = getnamecallmethod()
    if m == "FireServer" and isHex12(self.Name) and not seen[self.Name] then
        seen[self.Name] = true
        w("FOUND " .. self.Name)
        w("  path: " .. pathOf(self))
        local okp, par = pcall(function() return self.Parent end)
        if okp and par then
            local names = {}
            for _, c in ipairs(par:GetChildren()) do
                names[#names + 1] = c.Name .. "/" .. c.ClassName:sub(1, 3)
                if #names >= 25 then break end
            end
            w("  siblings: " .. table.concat(names, ", "))
            local a = {}
            for k, v in pairs(par:GetAttributes()) do a[#a + 1] = tostring(k) .. "=" .. tostring(v) end
            w("  parent attrs: " .. table.concat(a, ", "))
        end
        pcall(function()
            local txt = table.concat(out, "\n")
            writefile("aa_find11.txt", txt)
            setclipboard(txt)
        end)
    end
    return old(self, ...)
end))

getgenv().AA_FIND_DUMP = function()
    local txt = table.concat(out, "\n")
    pcall(writefile, "aa_find11.txt", txt)
    pcall(setclipboard, txt)
    print(txt)
end
print("[FIND11] hook on")
