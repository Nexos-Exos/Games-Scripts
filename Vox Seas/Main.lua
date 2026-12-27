--[[if getgenv["Rye Hub"] then
    warn("Rye Hub already loaded! Bozo")
end]]

local Dependencies      = {}
local Events            = {}

function Dependencies:Init()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/Nexos-Exos/Returns/refs/heads/main/Modules/Methods.lua"))()
end

function Events:Init()
    local self = setmetatable({}, self)

    return self
end

Dependencies:Init()
Events:Init()

local function WaitForInstance(Path: Instance, Name: string)
    local Timer = 0

    while twait(.5) do
        if Path and Path:FindFirstChild(Name) then 
            return Path[Name]
        else
            Timer += 1
        end

        if Timer == 60 then return false end
    end
end

local function FireButton(Button: GuiObject)
    if Button == nil or not Button then
        return warn("Button is either nil or false")
    end

    GuiService.SelectedObject = Button

    VirtualInput:SendKeyEvent(true, Enum.KeyCode.Return, false, game)
    VirtualInput:SendKeyEvent(false, Enum.KeyCode.Return, false, game)

    task.wait(0.1)
    GuiService.SelectedObject = nil
end

function Events:JoinServer()
    local NetworkInstances  = WaitForInstance(ReplicatedStorage, "NetworkInstances")
    local RemoteFunctions   = WaitForInstance(NetworkInstances, "RemoteFunctions")
    local Event             = WaitForInstance(RemoteFunctions, "ServerList")

    Event:InvokeServer(
        "JoinPrivateServer",
        genv.ServerCode
    )
end

function Events:EnterGame()
    local NetworkInstances  = WaitForInstance(ReplicatedStorage, "NetworkInstances")
    local RemoteEvents      = WaitForInstance(NetworkInstances, "RemoteEvents")
    local Event             = WaitForInstance(RemoteEvents, "StartGame")

    Event:FireServer()
end

function Events:AutoAcceptParty()
    local ScreenGuis    = WaitForInstance(Player.PlayerGui, "ScreenGuis")
    local MainUI        = WaitForInstance(ScreenGuis, "MainUI")
    local InviteHud     = WaitForInstance(MainUI, "PartyInviteHUD")
    if not InviteHud.visible then return end

    for i, ImgButton in next, InviteHud:QueryDescendants("ImageButton") do
        if ImgButton.Name == "AcceptButton" then
            FireButton(ImgButton)
            break
        end
    end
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
	Title = "Rye Hub | Vox Seas";
	Footer = "version: 1.0";
	Icon = 0;
	NotifySide = "Right";
	ShowCustomCursor = true;
})

getgenv().WindowState = false
local ToggleButton = Library:AddDraggableButton("Toggle UI", function(self)
	if not getgenv().WindowState then
		warn("[WindowState] invisible")
		Window:Toggle(false)
		getgenv().WindowState = true
	else
		warn("[WindowState] visible")
		Window:Toggle(true)
		getgenv().WindowState = false
	end
end)

local Tabs = {
  ["Main"]          = Window:AddTab("Main", "Unnamed");
  ["Items"]         = Window:AddTab("Items", "Unnamed");
  ["Misc"]          = Window:AddTab("Misc", "Unnamed");
  ["UI Settings"]   = Window:AddTab("UI Settings", "settings");
}

local Boxes = {
  ["Farm Menu"] = Tabs["Main"]:AddGroupbox({
    Side = "Left"; --// (Case-insensitive),
    Name = "Farm Menu";
    -- Description = "Crafts";
    -- IconName = "boxes";
    -- Collapsed = false,
    -- DisableCollapsing = false,
  }),
  ["Items Menu"] = Tabs["Items"]:AddGroupbox({
    Side = "Left"; --// (Case-insensitive),
    Name = "Items Menu";
    -- Description = "idk",
    -- IconName = "boxes",
    -- Collapsed = false,
    -- DisableCollapsing = false,
  }),
  ["Misc Menu"] = Tabs["Misc"]:AddGroupbox({
    Side = "Left"; --// (Case-insensitive),
    Name = "Misc Menu";
    -- Description = "idk",
    -- IconName = "boxes",
    -- Collapsed = false,
    -- DisableCollapsing = false,
  }),
}

local Unnamed1MenuObjects = {
  ["Unnamed Button"] = Boxes["Farm Menu"]:AddButton({
    Text = "";
    Callback = function()
        --// Code here
    end
  }),
}

local Unnamed2MenuObjects = {
  ["Unnamed Dropdown"] = Boxes["Items Menu"]:AddDropdown("Unnamed Dropdown", {
    Values = {"Hello", "Goodbye"};
    Default = "None";
    Multi = false;

    Text = "";
    Tooltip = "???";
    Searchable = false;

    Disabled = false;
    Visible = true;

    Callback = function(Value)
        --// Code here
    end,
  }),
  ["Unnamed TextBox"] = Boxes["Items Menu"]:AddInput("Unnamed Input", {
    Default = "";
    Numeric = false;
    Finished = false;
    ClearTextOnFocus = true;

    Text = "";
    Tooltip = "???";
    Placeholder = "??";

    Callback = function(Value)
      --// Code here
    end
  }),
  ["Unnamed Toggle"] = Boxes["Items Menu"]:AddToggle("Join Toggle", {
    Text = "";
    Callback = function(Value)
        --// Code here
    end
  }),
}

local MiscMenuObjects = {
    genv.ServerCode;
    ["Server CodeBox"] = Boxes["Misc Menu"]:AddInput("Unnamed Input", {
        Default = "";
        Numeric = false;
        Finished = false;
        ClearTextOnFocus = true;

        Text = "Server Code";
        Tooltip = "Please insert your desired server code here, or else gtfo";
        Placeholder = "Example: EX67HYG";

        Callback = function(Value)
            genv.ServerCode = Value
        end
    }),
    ["Auto Join Toggle"] = Boxes["Misc Menu"]:AddToggle("Join Toggle", {
        Text = "Auto Join";
        Callback = function(Value)
            if Value then
                Events:JoinServer()
            end
        end
    }),
    ["Auto Enter Game Toggle"] = Boxes["Misc Menu"]:AddToggle("Enter Toggle", {
        Text = "Auto Play";
        Callback = function(Value)
            if Value then
                Events:EnterGame()
            end
        end
    }),
    genv.AcceptParty;
    ["Auto Accept Party"] = Boxes["Misc Menu"]:AddToggle("Accept Party", {
        Text = "Auto Accept Party";
        Callback = function(Value)
            genv.AcceptParty = Value
        end
    }),
}

-- [[ Loops ]] --

task.spawn(function()
    while twait(1) do
        if genv.AcceptParty then
            Events:AutoAcceptParty()
        end
    end
end)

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
  SaveManager:SetFolder("Rye Hub/Vox Seas")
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
