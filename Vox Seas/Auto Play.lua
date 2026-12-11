-- [[ Auto Play ]] --

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetworkInstances  = ReplicatedStorage.NetworkInstances
local RemoteEvents      = NetworkInstances.RemoteEvents
local Event             = RemoteEvents.StartGame

Event:FireServer()
