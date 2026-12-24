-- Anime Adventures recon 8: dump client data tables (banners, shops, traits, items)
local RS = game:GetService("ReplicatedStorage")
local out = {}
local function w(s) out[#out + 1] = tostring(s) end

local function rq(...)
    local cur = RS
    for i = 1, select("#", ...) do
        if not cur then return nil end
        local name = select(i, ...)
        cur = cur:FindFirstChild(name)
    end
    if not cur then return nil end
    local ok, m = pcall(require, cur)
    if ok and type(m) == "table" then return m end
    return nil
end

local function val(v, depth)
    depth = depth or 0
    local t = type(v)
    if t == "string" then
        if #v > 70 then return '"' .. string.sub(v, 1, 70) .. '"..' .. #v end
        return '"' .. v .. '"'
    elseif t == "number" or t == "boolean" or t == "nil" then
        return tostring(v)
    elseif t == "table" then
        if depth >= 2 then return "{..}" end
        local parts, n = {}, 0
        for k, x in pairs(v) do
            n = n + 1
            if n > 25 then parts[#parts + 1] = "...+" .. (n) break end
            parts[#parts + 1] = tostring(k) .. "=" .. val(x, depth + 1)
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    end
    return "<" .. t .. ">"
end

local function dumpMod(path, label, maxDepth)
    local okr, m = pcall(rq, unpack(path))
    if not okr or type(m) ~= "table" then w("== " .. label .. " (no table: " .. tostring(m) .. ")"); return end
    w("== " .. label)
    local n = 0
    for k, v in pairs(m) do
        n = n + 1
        if n > 80 then w("  ... more"); break end
        if type(v) == "table" then
            local clean = {}
            for k2, v2 in pairs(v) do
                if type(v2) ~= "table" then clean[#clean + 1] = tostring(k2) .. "=" .. val(v2) end
            end
            w("  " .. tostring(k) .. " {" .. table.concat(clean, ", ") .. "}")
        else
            w("  " .. tostring(k) .. " = " .. val(v))
        end
    end
end

dumpMod({ "src", "Data", "Banners" }, "Banners")
dumpMod({ "src", "Data", "ItemsForSale" }, "ItemsForSale")
dumpMod({ "src", "Data", "ShopItems" }, "ShopItems")
dumpMod({ "src", "Data", "StatRerollOdds" }, "StatRerollOdds")
dumpMod({ "src", "Data", "Traits" }, "Traits")

local text = table.concat(out, "\n")
pcall(writefile, "aa_data8.txt", text)
pcall(setclipboard, text)
print(text)
