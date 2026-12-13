-- [[ Auto Play ]] --

-- WaitForChild but on zaza? Perfection
function WaitForInstance(Path: Instance, Name: string)
    local Timer = 0

    while task.wait(.5) do
        if Path and Path:FindFirstChild(Name) then 
            return Path[Name]
        else
            Timer += 1
        end

        if Timer == 60 then return false end
    end
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetworkInstances  = WaitForInstance(ReplicatedStorage, "NetworkInstances")
local RemoteEvents      = WaitForInstance(NetworkInstances, "RemoteEvents")
local Event             = WaitForInstance(RemoteEvents, "StartGame")

Event:FireServer()
