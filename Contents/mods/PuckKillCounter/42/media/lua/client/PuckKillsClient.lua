-- Puck Kill Counter - client side
-- Keeps the vanilla "Zombies Killed" display in sync with the server total.
if not isClient() then return end

Events.OnServerCommand.Add(function(module, command, args)
    if module ~= "PuckKillCounter" or command ~= "SetKills" then return end
    if type(args) ~= "table" or args.n == nil then return end
    local p = getPlayer()
    if not p then return end
    pcall(function() p:setZombieKills(tonumber(args.n) or 0) end)
end)