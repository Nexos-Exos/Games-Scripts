-- [[ Auto Join ]] --

if not Code or Code == "" then
    return warn("[Auto-Join] Please SET a code")
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetworkInstances  = ReplicatedStorage.NetworkInstances
local RemoteFunctions   = NetworkInstances.RemoteFunctions
local Event             = RemoteFunctions.ServerList

Event:InvokeServer(
    "JoinPrivateServer",
    Code
)
