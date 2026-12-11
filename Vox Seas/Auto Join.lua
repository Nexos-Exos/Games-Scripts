-- [[ Auto Join ]] --

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetworkInstances  = ReplicatedStorage.NetworkInstances
local RemoteFunctions   = NetworkInstances.RemoteFunctions
local Event             = RemoteFunctions.ServerList


Event:InvokeServer(
    "JoinPrivateServer",
    Code
)
