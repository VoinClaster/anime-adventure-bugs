-- Meme Defense freeze vector probe. Run in Lobby.
local RS = game:GetService("ReplicatedStorage")
local out = {}
local function w(s) out[#out + 1] = tostring(s) end

local function reqAt(...)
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

local function profile()
    local s = reqAt("Lobby", "Shared", "UI", "Stores", "Store")
    if not s or type(s.getData) ~= "function" then return nil end
    local ok, d = pcall(s.getData)
    return ok and type(d) == "table" and d or nil
end

local BAD = string.char(255, 254)
local function scanBad(t, depth, seen)
    if type(t) ~= "table" or depth > 7 then return nil end
    if seen[t] then return nil end
    seen[t] = true
    for k, v in pairs(t) do
        if type(k) == "string" and utf8.len(k) == nil then return "key:" .. tostring(k) end
        if type(v) == "string" then
            if utf8.len(v) == nil then return "val:" .. (type(k) == "string" and k or tostring(k)) end
        elseif type(v) == "table" then
            local hit = scanBad(v, depth + 1, seen)
            if hit then return hit end
        end
    end
    return nil
end

local function isFrozen()
    local p = profile()
    if not p then return false, "no profile" end
    local hit = scanBad(p, 0, {})
    return hit ~= nil, hit
end

local evRoot = reqAt("Shared", "Events", "settings")
local ev = evRoot and evRoot.adjust
w("settings.adjust = " .. tostring(ev))

local function fire(k, v)
    if not ev then return false end
    local ok, err = pcall(function() ev:FireServer(k, v) end)
    if not ok then w("fire err " .. tostring(err)) end
    return ok
end

local function clone(v)
    if type(v) ~= "table" then return v end
    local t = {}
    for a, b in pairs(v) do t[a] = clone(b) end
    return t
end

local function waitFrozen(sec)
    local t0 = os.clock()
    repeat task.wait(0.08) until os.clock() - t0 > sec or isFrozen()
    local f, why = isFrozen()
    return f, why
end

local function testCand(c)
    local cur = profile()
    local sc = cur and cur.settings
    if type(sc) ~= "table" then w("skip " .. c.label .. " no settings") return false end
    local orig = sc[c.k]
    local badVal
    if c.kind == "str" then
        badVal = BAD
    else
        if type(orig) ~= "table" then w("skip " .. c.label) return false end
        badVal = clone(orig)
        badVal[c.sub] = BAD
    end
    fire(c.k, badVal)
    local f, why = waitFrozen(1.6)
    w(c.label .. " -> frozen=" .. tostring(f) .. " " .. tostring(why or ""))
    if f then
        fire(c.k, orig)
        task.wait(0.3)
        local t0 = os.clock()
        while isFrozen() and os.clock() - t0 < 2.5 do task.wait(0.1) end
        w("   restored frozen=" .. tostring((isFrozen())))
    end
    return f
end

local p = profile()
if not p then w("NO PROFILE (wait for lobby load)") else
    local blocked, why0 = isFrozen()
    w("start frozen=" .. tostring(blocked) .. " " .. tostring(why0))
    if blocked then
        fire("pinnedEvolution", "")
        task.wait(1.2)
        w("cleanup start: frozen=" .. tostring((isFrozen())))
    end

    local s = profile().settings or {}
    local cands = {}
    if type(s) == "table" then
        cands[#cands + 1] = { k = "pinnedEvolution", kind = "str", label = "pinnedEvolution" }
        for k, v in pairs(s) do
            if type(k) == "string" then
                if type(v) == "string" then
                    if k ~= "pinnedEvolution" and #v <= 64 then
                        cands[#cands + 1] = { k = k, kind = "str", label = k }
                    end
                elseif type(v) == "table" then
                    for k2, v2 in pairs(v) do
                        if type(v2) == "string" and #v2 <= 64 then
                            if type(k2) == "string" then
                                cands[#cands + 1] = { k = k, sub = k2, kind = "tbl", label = k .. "." .. k2 }
                            elseif type(k2) == "number" then
                                cands[#cands + 1] = { k = k, sub = k2, kind = "arr", label = k .. "[" .. k2 .. "]" }
                            end
                        end
                    end
                end
            end
        end
    end
    w("candidates " .. #cands)

    for _, c in ipairs(cands) do
        testCand(c)
    end
    w("done frozen=" .. tostring((isFrozen())) .. " " .. tostring(select(2, isFrozen())))
end

local text = table.concat(out, "\n")
pcall(writefile, "md_freeze_probe.txt", text)
pcall(setclipboard, text)
print(text)
