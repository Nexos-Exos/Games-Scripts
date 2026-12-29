-- [[ Modules ]] --

local Methods = loadstring(game:HttpGet("https://raw.githubusercontent.com/Nexos-Exos/Returns/refs/heads/main/Modules/Methods.lua"))()
local SpeedSpoofer = loadstring(game:HttpGet("https://raw.githubusercontent.com/Nexos-Exos/Reuploads/refs/heads/main/WalkSpeed%20Spoofer.lua"))()

genv.IDS = {
  ["Main"] = 1730877806,
  ["TradeHub"] = 6811831486,
  ["FishHub"] = 116480749200627
}
genv.Positions = {
  ["Fish"] = NewVector3(92, 12, -1290),
  ["Trade"] = NewVector3(162, 9, -53)
}
genv.LegFishes = {
  "Anglerfish",
  "Golden Polka Puffer",
  "Golden Ribbon Angelfish",
  "Golden Tigerfin"
}

-- [[ Env Functions ]] --

function genv.IsSupported()
  genv.Supported = false

  for i, v in next, IDS do
    if placeId == v then
      Supported = true 
      return Supported
    end
  end
  
  return Supported
end

function genv.Notify(Info: table)
  CoreGui:SetCore("SendNotification", {
    Title = Info.Title;
    Text = Info.Description;
    Duration = Info.Duration;
  })
end

if IsSupported() == false then
  Notify({
    Title = "WARNING";
    Description = "Place isn't supported";
    Duration = 5
  })
  return warn("Only GPO (GrandSlopOnline) is la supported")
  else
  Notify({
    Title = "WARNING";
    Description = "Place is supported";
    Duration = 5
  })
end

-- [[ Main Variables ]] --

local PlayerGui = Player.PlayerGui
local UIService = game:GetService("GuiService")
local VirtualInput = game:GetService("VirtualInputManager")

local Pathfinding_Service = FindFirstChildOfClass(game, "PathfindingService")

local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character.Humanoid
local RootPart = Character.HumanoidRootPart

-- [[ Main Functions ]] --

local RejectSitting = {}

function RejectSitting:Init()
  genv.RejectSitting = true
  
  tspawn(function()
    while twait(.5) do
      if genv.RejectSitting == false then return end
      
      if Humanoid and Humanoid.Sit then
        print("Sitting la state:", Humanoid.Sit)
        Humanoid.Sit = false
      end
    end
  end)
end

function RejectSitting:Stop()
  genv.RejectSitting = false
  warn("RejectSitting have been stopped (w larps)")
end

function WaitForInstance(Path, Name)
  while twait() do
    if Path and Path:FindFirstChild(Name) then return Path[Name] end
  end
end

function FireClick(Object)
  firesignal(Object.MouseButton1Click)
  warn("La Cicked on:", Object)
end

function JoinGame(Bool)
  if not Bool then return end
  if not placeId == IDS["Menu"] then return warn("gubby OVER") end
  
  if not genv.Server or not genv.Place then
    return warn("Join Ga(y)me Protocol Ended due to Server/Place being false")
  end
  
  if genv.Server then
    tspawn(function()
      local Events = WaitForInstance(ReplicatedStorage, "Events")
      local Reserved = WaitForInstance(Events, "reserved")
      local args = { genv.Server }

      Reserved:InvokeServer(unpack(args))
    end)
  end

  if genv.Place then
    tspawn(function()
      if genv.Place == "Sea 1" or genv.Place == "Sea 2" then
        local Types   = WaitForInstance(PlayerGui, "chooseType")
        local Frame   = WaitForInstance(Types, "Frame")
        local Options = WaitForInstance(Frame, "Options")
        local Button  = Options["Regular"]

        FireClick(Button)
      else
        local Types   = WaitForInstance(PlayerGui, "chooseType")
        local Frame   = WaitForInstance(Types, "Frame")
        local Options = WaitForInstance(Frame, "Options")
        local Button  = Options[genv.Place]

        FireClick(Button)
      end

      --[[if genv.Sea2 then
        local ConfirmationPrompt = WaitForInstance(PlayerGui, "ConfirmationPrompt")
        local Main = WaitForInstance(ConfirmationPrompt, "Main")
        local Frame = WaitForInstance(Main, "OptionsFrame")
        local Button = WaitForInstance(Frame, "Second Sea")

        FireClick(Button)
        else
          local Main = WaitForInstance(ConfirmationPrompt, "Main")
          local Frame = WaitForInstance(Main, "OptionsFrame")
          local Button = WaitForInstance(Frame, "Second Sea")

          FireClick(Button)
      end]]
    end)
  end
end

function OpenInventory()
  local HUD = WaitForInstance(PlayerGui, "HUD")
  if not HUD then return end
  local Main = WaitForInstance(HUD, "Main")
  if not Main then return end
  local Buttons = WaitForInstance(Main, "Buttons")
  if not Buttons then return end
  local Menu = WaitForInstance(Buttons, "Menu")
  if not Menu then return end

  FireClick(Menu)

  twait(.5)

  local MenuWheel = WaitForInstance(PlayerGui, "MenuWheel")
  if not MenuWheel then return end
  local WheelMain = WaitForInstance(MenuWheel, "Main")
  if not WheelMain then return end
  local WheelButtons = WaitForInstance(WheelMain, "Buttons")
  if not WheelButtons then return end
  local Inventory = WaitForInstance(WheelButtons, "Inventory")
  if not Inventory then return end

  FireClick(Inventory)
end

function GetRandomLegFish()
  local Inventory = WaitForInstance(PlayerGui, "Inventory")
  if not Inventory then return end
  local Main = WaitForInstance(Inventory, "Main")
  if not Main then return end
  local MainInventory = WaitForInstance(Main, "Inventory")
  if not MainInventory then return end
  Main.Visible = true
  local List = WaitForInstance(MainInventory, "List")
  if not List then return end

  print("Inventory:", Inventory, " | ", "Main:", Main, " | ", "MainInventory:", MainInventory, " | ", "Items List:", List)

  for i, v in next, List:GetChildren() do
    if table.find(LegFishes, v.Name) then return v end
  end

  return false
end

function WalkToPath(Position)
  genv.Completed = false
  RejectSitting:Init()
  
  local Path = Pathfinding_Service:CreatePath({
    AgentRadius = 5,
    AgentHeight = 5,
    AgentCanJump = true,
    AgentCanClimb = true
  })

  local waypoints
  local nextWaypointIndex
  local reachedConnection
  local blockedConnection

  local success, errorMsg = pcall(function()
    Path:ComputeAsync(RootPart.CFrame.Position, Position)
  end)
  
  if success and Path.Status == Enum.PathStatus.Success then
    waypoints = Path:GetWaypoints()
    
    blockedConnection = Path.Blocked:Connect(function(blockedWaypointIndex)
      if blockedWaypointIndex >= nextWaypointIndex then
        blockedConnection:Disconnect()
        WalkToPath(Position)
      end
    end)
    
    if not reachedConnection then
      reachedConnection = Humanoid.MoveToFinished:Connect(function(reached)
        if reached and nextWaypointIndex < #waypoints then
          nextWaypointIndex += 1
          Humanoid:MoveTo(waypoints[nextWaypointIndex].Position)
          else
            reachedConnection:Disconnect()
            blockedConnection:Disconnect()
            genv.Completed = true
            RejectSitting:Stop()
        end
      end)
    end
        
    nextWaypointIndex = 2
    Humanoid:MoveTo(waypoints[nextWaypointIndex].Position)
    else
      warn("Path not computed!", errorMsg)
  end
end

function CraftLegFishBait()
  local CraftingRemote = WaitForInstance(ReplicatedStorage, "CraftingRemote")
  SpeedSpoofer:SetWalkSpeed(40)

  if placeId == IDS["TradeHub"] then
    WalkToPath(Positions.Trade)
  elseif placeId == IDS["FishHub"] then
    WalkToPath(Positions.Fish)
  end
  while not genv.Completed do twait() end

  SpeedSpoofer:SetWalkSpeed(25)

  OpenInventory()
  
  twait(3)

  warn("Initializing Crafting Protocol")

  for fish = 1, #LegFishes do
    local Name = GetRandomLegFish()
    if not Name then return warn("Crafting Protocol Ended - No Legendary Fish Found!") end
    local Amount = WaitForInstance(Name, "Amount")
    if not Amount then return warn("Crafting Protocol Ended - No amount found in said Legendary Fish?") end
    Amount = Amount.Text:gsub("x", "")
    
    local args = {
      {
        BlueprintItem = "Legendary Fish Bait",
        Method = "Craft",
        ExtraData = {
          ["Legendary Fish"] = tostring(Name)
        },
        Count = tonumber(Amount)
      }
    }
    
    CraftingRemote:InvokeServer(unpack(args))
    twait(.5)
  end
  genv.Completed = false

  warn("Finished Crafting Protocol")
end

-- [[ UI Library ]] --

local repo = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

local Options = Library.Options
local Toggles = Library.Toggles

Library.ForceCheckbox = false
Library.ShowToggleFrameInKeybinds = true

local Window = Library:CreateWindow({
	Title = "Rye Hub";
	Footer = "version: 0.6";
	Icon = 0;
	NotifySide = "Right";
	ShowCustomCursor = true;
})

genv.WindowState = false
local ToggleButton = Library:AddDraggableButton("Toggle UI", function(self)
	if not genv.WindowState then
		warn("[WindowState] invisible")
		Window:Toggle(false)
		genv.WindowState = true
	else
		warn("[WindowState] visible")
		Window:Toggle(true)
		genv.WindowState = false
	end
end)

local Tabs = {
  ["Main"] = Window:AddTab("Main", "main");
  ["Fishing"] = Window:AddTab("Fishing", "fishing");
  ["Private Server"] = Window:AddTab("Private Server", "private server");
  ["UI Settings"] = Window:AddTab("UI Settings", "settings");
}

local Boxes = {
  ["Crafting Menu"] = Tabs["Fishing"]:AddGroupbox({
    Side = "Left"; --// (Case-insensitive),
    Name = "Crafting Menu";
    -- Description = "Crafts";
    -- IconName = "boxes";
    -- Collapsed = false,
    -- DisableCollapsing = false,
  }),
  ["Fishing Menu"] = Tabs["Fishing"]:AddGroupbox({
    Side = "Right"; --// (Case-insensitive),
    Name = "Fishing Menu";
    -- Description = "idk",
    -- IconName = "boxes",
    -- Collapsed = false,
    -- DisableCollapsing = false,
  }),
  ["Server Menu"] = Tabs["Private Server"]:AddGroupbox({
    Side = "Left"; --// (Case-insensitive),
    Name = "Settings";
    -- Description = "idk",
    -- IconName = "boxes",
    -- Collapsed = false,
    -- DisableCollapsing = false,
  }),
}

local FishingMenuObjects = {
  ["Craft Leg Bait"] = Boxes["Crafting Menu"]:AddButton({
    Text = "Craft Legendary Fish Bait";
    Callback = function()
      Notify({
        Title = "WARNING";
        Description = "Please wait some secs";
        Duration = 5;
      })
      CraftLegFishBait()
    end
  }),
}

local ServerMenuObjects = {
  ["Places Dropdown"] = Boxes["Server Menu"]:AddDropdown("Places Dropdown", {
    Values = { "Sea 1", "Sea 2", "Trade", "Fish", "Universal" };
    Default = "None";
    Multi = false;

    Text = "Place";
    Tooltip = "Is that la place";
    Searchable = false;

    Disabled = false;
    Visible = true;

    Callback = function(Value)
      warn("Place changed to:", Value)
      genv.Place = Value
    end,
  }),
  ["Code TextBox"] = Boxes["Server Menu"]:AddInput("Code Input", {
    Default = "";
    Numeric = false;
    Finished = false;
    ClearTextOnFocus = true;

    Text = "Server Code";
    Tooltip = "Insert PS code here";
    Placeholder = "Code...";

    Callback = function(Value)
      warn("Code changed to:", Value)
      genv.Server = Value
    end
  }),
  ["Auto Join Private Server"] = Boxes["Server Menu"]:AddToggle("Join Toggle", {
    Text = "Auto Join";
    Callback = function(Value)
      warn("Auto Join changed to:", Value)
      while not genv.Server or not genv.Place do twait() end
      JoinGame(Value)
    end
  }),
}

-- [[ Library Managers ]] --
do
  Library.ToggleKeybind = Options.MenuKeybind -- Allows you to have a custom keybind for the menu

  -- Addons:
  -- SaveManager (Allows you to have a configuration system)
  -- ThemeManager (Allows you to have a menu theme system)

  -- Hand the library over to our managers
  ThemeManager:SetLibrary(Library)
  SaveManager:SetLibrary(Library)

  -- Ignore keys that are used by ThemeManager.
  -- (we dont want configs to save themes, do we?)
  SaveManager:IgnoreThemeSettings()

  -- Adds our MenuKeybind to the ignore list
  -- (do you want each config to have a different menu key? probably not.)
  SaveManager:SetIgnoreIndexes({ "MenuKeybind" })

  -- use case for doing it this way:
  -- a script hub could have themes in a global folder
  -- and game configs in a separate folder per game
  ThemeManager:SetFolder("Rye Hub")
  SaveManager:SetFolder("Rye Hub/GPO")
  --SaveManager:SetSubFolder("specific-place") -- if the game has multiple places inside of it (for example: DOORS)
  -- you can use this to save configs for those places separately
  -- The path in this script would be: MyScriptHub/specific-game/settings/specific-place
  -- [ This is optional ]

  -- Builds our config menu on the right side of our tab
  SaveManager:BuildConfigSection(Tabs["UI Settings"])

  -- Builds our theme menu (with plenty of built in themes) on the left side
  -- NOTE: you can also call ThemeManager:ApplyToGroupbox to add it to a specific groupbox
  ThemeManager:ApplyToTab(Tabs["UI Settings"])

  -- You can use the SaveManager:LoadAutoloadConfig() to load a config
  -- which has been marked to be one that auto loads!
  SaveManager:LoadAutoloadConfig()
end
