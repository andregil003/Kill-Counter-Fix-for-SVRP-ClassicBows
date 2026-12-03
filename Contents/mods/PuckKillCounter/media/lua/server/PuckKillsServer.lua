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
    if not zombie or not zombie.getKiller then return nil end
    local ok, killer = pcall(function() return zombie:getKiller() end)
    if not ok or not killer then return nil end
    local name = killer.getUsername and killer:getUsername() or nil
    if not name or name == "" then return nil end
    for _, p in ipairs(getPlayerList()) do
        if p.getUsername and p:getUsername() == name then return p end
    end
    return nil
end

local function onZombieDead(zombie)
    local p = killerPlayer(zombie)
    if not p then return end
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
Events.OnTick.Add(onTick)
