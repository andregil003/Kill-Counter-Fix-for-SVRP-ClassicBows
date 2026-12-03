-- Puck Kill Counter - server side
-- Credits the vanilla "Zombies Killed" stat for kills the engine misses
-- (crossbow bolts, arrows and other projectile kills in Build 42 MP).
-- The counter is kept in the player's ModData and written back to the
-- vanilla stat, so the character screen shows the real number.

if isClient() then return end

local function getPlayerList()
    local out = {}
    local online = getOnlinePlayers()
    if online then
        for i = 0, online:size() - 1 do
            local p = online:get(i)
            if p then out[#out + 1] = p end
        end
    else
        -- Singleplayer fallback.
        local p = getPlayer()
        if p then out[1] = p end
    end
    return out
end

local function killerPlayer(zombie)
    if not zombie then return nil end
    -- B42 exposes the last hitter as a public int field, not getKiller().
    local ok, hitter = pcall(function() return zombie.lastPlayerHit end)
    if not ok or hitter == nil then return nil end
    for _, p in ipairs(getPlayerList()) do
        if p.getOnlineID and p:getOnlineID() == hitter then return p end
    end
    -- Singleplayer: credit the local player.
    if not isClient() then
        local p = getPlayer()
        if p then return p end
    end
    return nil
end

-- Arrow kills do not set IsoZombie.lastPlayerHit on the server. The bow mod
-- sends the shooter in a "HitZombie" command; remember who shot each zombie.
local ARROW_SHOOTER = {}

local function rememberArrowShooter(module, command, playerObj, args)
    if module ~= "MandelaBowAndArrow" or command ~= "HitZombie" then return end
    if not playerObj or type(args) ~= "table" then return end
    local zid = tonumber(args.zombieID)
    if zid then ARROW_SHOOTER[zid] = playerObj end
    print("[PuckKC] cmd " .. tostring(command) .. " zid=" .. tostring(zid) .. " shooter=" .. tostring(playerObj and playerObj.getUsername and playerObj:getUsername() or "?"))
end

local function onZombieDead(zombie)
    local dz = zombie and zombie.getOnlineID and zombie:getOnlineID() or -1
    print("[PuckKC] dead zid=" .. tostring(dz) .. " hitter=" .. tostring(zombie and zombie.lastPlayerHit or nil) .. " arrowTable=" .. tostring(ARROW_SHOOTER[dz] ~= nil))
    local p = nil
    local source = "none"
    local zid = zombie and zombie.getOnlineID and zombie:getOnlineID() or -1
    if zid and ARROW_SHOOTER[zid] then
        p = ARROW_SHOOTER[zid]
        source = "arrow"
        ARROW_SHOOTER[zid] = nil
    end
    if not p then
        p = killerPlayer(zombie)
        if p then source = "lastPlayerHit" end
    end
    if not p then
        print("[PuckKC] dead with no attribution (lastPlayerHit=" .. tostring(zombie and zombie.lastPlayerHit or nil) .. ")")
        return
    end
    local name = p.getUsername and p:getUsername() or "?"
    print("[PuckKC] kill credited to " .. name .. " via " .. source)
    local md = p:getModData()
    md.PuckPending = (md.PuckPending or 0) + 1
end

local function sync()
    for _, p in ipairs(getPlayerList()) do
        local md = p:getModData()
        local cur = p:getZombieKills() or 0

        if md.PuckTotal == nil then
            md.PuckTotal = cur
            md.PuckLast = cur
            md.PuckPending = 0
        end

        local delta = cur - (md.PuckLast or cur)
        if delta > 0 then
            -- The vanilla engine already counted these kills: absorb the
            -- increase and drop the same amount of our pending credits.
            md.PuckTotal = md.PuckTotal + delta
            md.PuckPending = math.max(0, (md.PuckPending or 0) - delta)
        elseif (md.PuckPending or 0) > 0 then
            -- Vanilla did not count them (projectile kills): credit them.
            md.PuckTotal = md.PuckTotal + md.PuckPending
            md.PuckPending = 0
        end

        if p.setZombieKills then
            pcall(function() p:setZombieKills(md.PuckTotal) end)
        end
        if md.PuckSent ~= md.PuckTotal then
            md.PuckSent = md.PuckTotal
            if sendServerCommand then
                pcall(function() sendServerCommand(p, "PuckKillCounter", "SetKills", { n = md.PuckTotal }) end)
            end
        end
        -- Keep our written value as the baseline so we never double count.
        md.PuckLast = md.PuckTotal
    end
end

local ticks = 0
local function onTick()
    ticks = ticks + 1
    if ticks < 10 then return end
    ticks = 0
    sync()
end

Events.OnZombieDead.Add(onZombieDead)
Events.OnClientCommand.Add(rememberArrowShooter)
Events.EveryOneMinute.Add(function() ARROW_SHOOTER = {} end)
Events.OnTick.Add(onTick)
print("[PuckKC] loaded server, OnClientCommand registered")
