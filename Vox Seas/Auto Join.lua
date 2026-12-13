-- [[ Auto Join ]] --

if not Code or Code == "" then
    return warn("[Auto-Join] Please SET a code")
end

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
local RemoteFunctions   = WaitForInstance(NetworkInstances, "RemoteFunctions")
local Event             = WaitForInstance(RemoteFunctions, "ServerList")

Event:InvokeServer(
    "JoinPrivateServer",
    Code
)
