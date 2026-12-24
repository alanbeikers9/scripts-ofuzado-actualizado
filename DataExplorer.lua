--[[
	AlanUIdex+
	by AlanbeikersFF

	Basado en Dex++ v3.0 de Chillz, revival del Dex de Moon.
	Terceros: xmlparser (jonathanpoelen), StringTrim (lua-users.org),
	Function Dumper (King.Kevin), decompilador (lovrewe).
]]

local sharedEnv = (getgenv and getgenv()) or _G
local instance = {Loading = true}
do
	local previous = sharedEnv.AlanUIdexInstance
	if previous then
		local ok, alive = pcall(previous.IsAlive)
		if ok and alive then
			warn("AlanUIdex+: ya se est\u{00e1} ejecutando.")
			pcall(function()
				game:GetService("StarterGui"):SetCore("SendNotification", {
					Title = "AlanUIdex+",
					Text = "Ya se est\u{00e1} ejecutando. Usa el bot\u{00f3}n de la parte superior.",
					Duration = 5
				})
			end)
			return
		end
		pcall(previous.Release)
	end

	function instance.IsAlive()
		if instance.Loading then return true end
		local main = instance.Main
		if not main then return false end
		return main.Reiniting == true or (main.MainGui ~= nil and main.MainGui.Parent ~= nil)
	end
	sharedEnv.AlanUIdexInstance = instance
end

local selection
local nodes = {}

local Resources = {Items = {}, Generation = 0, Hooks = {}}

function Resources.OnRelease(handler)
	table.insert(Resources.Hooks, handler)
end

local function collectDescendants(root, cap)
	local out, stack = {}, {root}
	while #stack > 0 do
		local item = table.remove(stack)
		local ok, kids = pcall(item.GetChildren, item)
		if ok then
			for i = 1, #kids do
				if #out >= cap then return out, true end
				out[#out + 1] = kids[i]
				stack[#stack + 1] = kids[i]
			end
		end
	end
	return out, false
end

function Resources.Connect(signal, handler)
	local items = Resources.Items
	if #items > 100 then
		for i = #items, 1, -1 do
			if not items[i].Connected then table.remove(items, i) end
		end
	end
	local connection = signal:Connect(handler)
	items[#items + 1] = connection
	return connection
end

function Resources.Release()
	Resources.Generation += 1
	for _, connection in ipairs(Resources.Items) do
		pcall(function() connection:Disconnect() end)
	end
	table.clear(Resources.Items)
	for _, handler in ipairs(Resources.Hooks) do pcall(handler) end
	table.clear(Resources.Hooks)
end

local oldgame = game
local game = workspace.Parent

local cloneref = cloneref or function(ref) return ref end

local Skin = {}
Skin.Names = {"Alan", "Negro", "Neon", "Verde", "Morado", "Rojo", "Oceano", "Ambar", "Medianoche"}
Skin.Themes = {
		Alan = {Entrada = Color3.fromRGB(11,13,22), Panel = Color3.fromRGB(15,18,30), PanelClaro = Color3.fromRGB(23,27,44), Fila = Color3.fromRGB(19,23,38), Background = Color3.fromRGB(33,39,62), BackgroundDark = Color3.fromRGB(24,28,46), BackgroundLight = Color3.fromRGB(48,56,86), Highlight = Color3.fromRGB(170,245,225), Accent = Color3.fromRGB(46,196,160), AccentLight = Color3.fromRGB(110,232,200), Text = Color3.fromRGB(238,242,250), Peligro = Color3.fromRGB(240,92,104), Exito = Color3.fromRGB(82,214,130), Aviso = Color3.fromRGB(246,204,80), Info = Color3.fromRGB(96,170,240)},
		Negro = {Entrada = Color3.fromRGB(15,16,19), Panel = Color3.fromRGB(18,19,22), PanelClaro = Color3.fromRGB(26,28,32), Fila = Color3.fromRGB(32,34,38), Background = Color3.fromRGB(45,48,53), BackgroundDark = Color3.fromRGB(32,34,38), BackgroundLight = Color3.fromRGB(55,58,64), Highlight = Color3.fromRGB(180,200,230), Accent = Color3.fromRGB(90,140,210), AccentLight = Color3.fromRGB(130,175,230), Text = Color3.fromRGB(240,240,240), Peligro = Color3.fromRGB(235,87,87), Exito = Color3.fromRGB(82,210,115), Aviso = Color3.fromRGB(242,201,76), Info = Color3.fromRGB(90,160,230)},
		Neon = {Entrada = Color3.fromRGB(8,8,8), Panel = Color3.fromRGB(12,12,12), PanelClaro = Color3.fromRGB(20,20,20), Fila = Color3.fromRGB(22,22,24), Background = Color3.fromRGB(10,10,10), BackgroundDark = Color3.fromRGB(6,6,6), BackgroundLight = Color3.fromRGB(22,22,22), Highlight = Color3.fromRGB(255,160,170), Accent = Color3.fromRGB(255,35,60), AccentLight = Color3.fromRGB(255,95,115), Text = Color3.fromRGB(250,250,250), Peligro = Color3.fromRGB(255,60,80), Exito = Color3.fromRGB(82,210,115), Aviso = Color3.fromRGB(242,201,76), Info = Color3.fromRGB(90,160,230)},
		Verde = {Entrada = Color3.fromRGB(20,34,22), Panel = Color3.fromRGB(24,40,27), PanelClaro = Color3.fromRGB(32,52,36), Fila = Color3.fromRGB(28,46,31), Background = Color3.fromRGB(58,122,68), BackgroundDark = Color3.fromRGB(42,92,50), BackgroundLight = Color3.fromRGB(72,145,82), Highlight = Color3.fromRGB(170,230,185), Accent = Color3.fromRGB(90,190,120), AccentLight = Color3.fromRGB(130,215,155), Text = Color3.fromRGB(240,240,240), Peligro = Color3.fromRGB(235,87,87), Exito = Color3.fromRGB(82,210,115), Aviso = Color3.fromRGB(242,201,76), Info = Color3.fromRGB(90,160,230)},
		Morado = {Entrada = Color3.fromRGB(22,17,32), Panel = Color3.fromRGB(26,20,36), PanelClaro = Color3.fromRGB(34,27,46), Fila = Color3.fromRGB(30,24,42), Background = Color3.fromRGB(78,55,120), BackgroundDark = Color3.fromRGB(58,40,92), BackgroundLight = Color3.fromRGB(98,72,145), Highlight = Color3.fromRGB(205,185,240), Accent = Color3.fromRGB(140,105,210), AccentLight = Color3.fromRGB(175,145,230), Text = Color3.fromRGB(240,240,240), Peligro = Color3.fromRGB(235,87,87), Exito = Color3.fromRGB(82,210,115), Aviso = Color3.fromRGB(242,201,76), Info = Color3.fromRGB(90,160,230)},
		Rojo = {Entrada = Color3.fromRGB(28,17,17), Panel = Color3.fromRGB(34,20,20), PanelClaro = Color3.fromRGB(44,27,27), Fila = Color3.fromRGB(38,24,24), Background = Color3.fromRGB(214,70,60), BackgroundDark = Color3.fromRGB(164,45,40), BackgroundLight = Color3.fromRGB(230,110,100), Highlight = Color3.fromRGB(234,160,160), Accent = Color3.fromRGB(163,45,60), AccentLight = Color3.fromRGB(204,94,100), Text = Color3.fromRGB(255,255,255), Peligro = Color3.fromRGB(235,87,87), Exito = Color3.fromRGB(82,210,115), Aviso = Color3.fromRGB(242,201,76), Info = Color3.fromRGB(90,160,230)},
		Oceano = {Entrada = Color3.fromRGB(10,19,26), Panel = Color3.fromRGB(13,24,32), PanelClaro = Color3.fromRGB(19,34,44), Fila = Color3.fromRGB(17,30,40), Background = Color3.fromRGB(22,40,52), BackgroundDark = Color3.fromRGB(15,29,39), BackgroundLight = Color3.fromRGB(30,52,67), Highlight = Color3.fromRGB(160,225,240), Accent = Color3.fromRGB(38,166,196), AccentLight = Color3.fromRGB(90,200,225), Text = Color3.fromRGB(238,245,248), Peligro = Color3.fromRGB(235,87,87), Exito = Color3.fromRGB(82,210,115), Aviso = Color3.fromRGB(242,201,76), Info = Color3.fromRGB(90,160,230)},
		Ambar = {Entrada = Color3.fromRGB(17,14,10), Panel = Color3.fromRGB(22,19,15), PanelClaro = Color3.fromRGB(30,26,20), Fila = Color3.fromRGB(27,23,18), Background = Color3.fromRGB(46,40,32), BackgroundDark = Color3.fromRGB(34,29,23), BackgroundLight = Color3.fromRGB(60,52,42), Highlight = Color3.fromRGB(250,215,150), Accent = Color3.fromRGB(230,160,40), AccentLight = Color3.fromRGB(245,190,90), Text = Color3.fromRGB(245,240,230), Peligro = Color3.fromRGB(235,87,87), Exito = Color3.fromRGB(82,210,115), Aviso = Color3.fromRGB(242,201,76), Info = Color3.fromRGB(90,160,230)},
		Medianoche = {Entrada = Color3.fromRGB(11,12,20), Panel = Color3.fromRGB(14,15,25), PanelClaro = Color3.fromRGB(21,23,37), Fila = Color3.fromRGB(18,19,31), Background = Color3.fromRGB(28,30,46), BackgroundDark = Color3.fromRGB(19,20,32), BackgroundLight = Color3.fromRGB(38,41,62), Highlight = Color3.fromRGB(200,205,252), Accent = Color3.fromRGB(118,128,240), AccentLight = Color3.fromRGB(160,168,250), Text = Color3.fromRGB(240,242,250), Peligro = Color3.fromRGB(235,87,87), Exito = Color3.fromRGB(82,210,115), Aviso = Color3.fromRGB(242,201,76), Info = Color3.fromRGB(90,160,230)},
}
Skin.Cache = {}
Skin.Roles = {Main1 = 52, Main2 = 45, Outline1 = 33, Outline2 = 55, Outline3 = 30, TextBox = 38, Menu = 32, Button = 60, ButtonHover = 68, ButtonPress = 40, Highlight = 75, PlaceholderText = 100}

function Skin.Build(name)
	local T = Skin.Themes[name] or Skin.Themes.Negro
	Skin.Active = Skin.Themes[name] and name or "Negro"
	Skin.Cache = {}
	Skin.Accent, Skin.AccentLight, Skin.Text, Skin.Danger = T.Accent, T.AccentLight, T.Text, T.Peligro
	Skin.Panel, Skin.Entrada = T.Panel, T.Entrada
	Skin.Anchors = {
		{20, T.Entrada}, {32, T.Panel}, {45, T.PanelClaro}, {52, T.Fila},
		{60, T.Background}, {75, T.BackgroundLight}, {128, T.BackgroundLight:Lerp(T.Highlight, 0.5)}
	}
end

function Skin.C(level)
	local c = Skin.Cache[level]
	if c then return c end
	local a = Skin.Anchors
	if level <= a[1][1] then
		c = a[1][2]
	elseif level >= a[#a][1] then
		c = a[#a][2]
	else
		for i = 1, #a - 1 do
			local lo, hi = a[i], a[i + 1]
			if level >= lo[1] and level <= hi[1] then
				c = lo[2]:Lerp(hi[2], (level - lo[1]) / (hi[1] - lo[1]))
				break
			end
		end
	end
	Skin.Cache[level] = c
	return c
end

function Skin.Apply(theme, name)
	Skin.Build(name)
	for role, level in pairs(Skin.Roles) do theme[role] = Skin.C(level) end
	theme.ListSelection = Skin.Accent
	theme.Important = Skin.Danger
	theme.Text = Skin.Text
	if theme.Syntax then
		theme.Syntax.Background = Skin.C(36)
		theme.Syntax.SelectionBack = Skin.Accent
	end
end

Skin.Build("Negro")
local SK = Skin.C

local Device = {Type = "PC", IsTouch = false, IsDesktop = true, Viewport = Vector2.new(1280, 720), RowHeight = 20, Listeners = {}, LayoutListeners = {}}

function Device.Refresh()
	local ok, UIS = pcall(game.GetService, game, "UserInputService")
	if not ok or not UIS then return Device.Type end
	local cam = workspace.CurrentCamera
	local before = Device.Viewport
	if cam then Device.Viewport = cam.ViewportSize end
	Device.HasTouch, Device.HasMouse, Device.HasKeyboard = UIS.TouchEnabled, UIS.MouseEnabled, UIS.KeyboardEnabled
	Device.Landscape = Device.Viewport.X >= Device.Viewport.Y

	local platform
	pcall(function() platform = UIS:GetPlatform() end)
	local handheld = platform == Enum.Platform.Android or platform == Enum.Platform.IOS

	local kind
	if handheld or (UIS.TouchEnabled and not (UIS.MouseEnabled and UIS.KeyboardEnabled)) then
		kind = (Device.Viewport.Y < 500 or Device.Viewport.X < 600) and "Movil" or "Tablet"
	elseif UIS.MouseEnabled or UIS.KeyboardEnabled then
		kind = "PC"
	else
		kind = "Desconocido"
	end
	local changed = kind ~= Device.Type
	Device.Type = kind
	Device.IsTouch = (kind == "Movil" or kind == "Tablet")
	Device.IsDesktop = not Device.IsTouch
	Device.RowHeight = Device.IsTouch and 26 or 20
	if changed then
		for _, fn in ipairs(Device.Listeners) do pcall(fn, kind) end
	end
	if changed or math.abs(before.X - Device.Viewport.X) > 1 or math.abs(before.Y - Device.Viewport.Y) > 1 then
		for _, fn in ipairs(Device.LayoutListeners) do pcall(fn, Device.Viewport) end
	end
	return kind
end

function Device.OnChange(fn)
	table.insert(Device.Listeners, fn)
end

function Device.OnLayoutChange(fn)
	table.insert(Device.LayoutListeners, fn)
end

Device.Refresh()
local unwatchCamera
do
	local cameraConnection, workspaceConnection
	unwatchCamera = function()
		if cameraConnection then cameraConnection:Disconnect() cameraConnection = nil end
		if workspaceConnection then workspaceConnection:Disconnect() workspaceConnection = nil end
	end
	local function watchCamera()
		if cameraConnection then cameraConnection:Disconnect() cameraConnection = nil end
		local cam = workspace.CurrentCamera
		if cam then cameraConnection = cam:GetPropertyChangedSignal("ViewportSize"):Connect(Device.Refresh) end
	end
	pcall(watchCamera)
	pcall(function()
		workspaceConnection = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
			watchCamera()
			Device.Refresh()
		end)
	end)
end

local EmbeddedModules = {
["Console"] = function()
local Main,Lib,Apps,Settings
local Explorer, Properties, ScriptViewer, Notebook
local API,RMD,env,service,plr,create,createSimple

local function initDeps(data)
	Main = data.Main
	Lib = data.Lib
	Apps = data.Apps
	Settings = data.Settings

	API = data.API
	RMD = data.RMD
	env = data.env
	service = data.service
	plr = data.plr
	create = data.create
	createSimple = data.createSimple
end

local function initAfterMain()
	Explorer = Apps.Explorer
	Properties = Apps.Properties
	ScriptViewer = Apps.ScriptViewer
	Notebook = Apps.Notebook
end

local function main()
	local Console = {}

	local window,ConsoleFrame

	local OutputLimit = 500


	local G2L = {};

	window = Lib.Window.new()
	window:SetTitle("Console")
	window:Resize(500,400)
	Console.Window = window

	ConsoleFrame = Instance.new("ImageButton", window.GuiElems.Content);
	ConsoleFrame["BorderSizePixel"] = 0;
	ConsoleFrame["AutoButtonColor"] = false;
	ConsoleFrame["BackgroundTransparency"] = 1;
	ConsoleFrame["BackgroundColor3"] = SK(47);
	ConsoleFrame["Selectable"] = false;
	ConsoleFrame["Size"] = UDim2.new(1,0,1,0);
	ConsoleFrame["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	ConsoleFrame["Name"] = [[Console]];
	ConsoleFrame["Position"] = UDim2.new(0,0,0,0);


	G2L["3"] = Lib.Frame.new().Gui
	G2L["3"].Parent = ConsoleFrame
	G2L["3"]["BorderSizePixel"] = 0;
	G2L["3"]["BackgroundColor3"] = SK(37);
	G2L["3"]["AnchorPoint"] = Vector2.new(0.5, 1);
	G2L["3"]["ClipsDescendants"] = true;
	G2L["3"]["Size"] = UDim2.new(1, -8, 0, 22);
	G2L["3"]["Position"] = UDim2.new(0.5, 0, 1, -5);
	G2L["3"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["3"]["Name"] = [[CommandLine]];


	G2L["4"] = Instance.new("UIStroke", G2L["3"]);
	G2L["4"]["Transparency"] = 0.65;
	G2L["4"]["Thickness"] = 1.25;


	G2L["5"] = Instance.new("ScrollingFrame", G2L["3"]);
	G2L["5"]["Active"] = true;
	G2L["5"]["ScrollingDirection"] = Enum.ScrollingDirection.X;
	G2L["5"]["BorderSizePixel"] = 0;
	G2L["5"]["CanvasSize"] = UDim2.new(0, 0, 0, 0);
	G2L["5"]["ElasticBehavior"] = Enum.ElasticBehavior.Never;
	G2L["5"]["TopImage"] = [[rbxasset://textures/ui/Scroll/scroll-middle.png]];
	G2L["5"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["5"]["HorizontalScrollBarInset"] = Enum.ScrollBarInset.Always;
	G2L["5"]["BottomImage"] = [[rbxasset://textures/ui/Scroll/scroll-middle.png]];
	G2L["5"]["AutomaticCanvasSize"] = Enum.AutomaticSize.X;
	G2L["5"]["Size"] = UDim2.new(1, 0, 1, 0);
	G2L["5"]["ScrollBarImageColor3"] = SK(57);
	G2L["5"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["5"]["ScrollBarThickness"] = 2;
	G2L["5"]["BackgroundTransparency"] = 1;

	G2L["6"] = Instance.new("TextBox", G2L["5"]);
	G2L["6"]["CursorPosition"] = -1;
	G2L["6"]["TextXAlignment"] = Enum.TextXAlignment.Left;
	G2L["6"]["PlaceholderColor3"] = Color3.fromRGB(211, 211, 211);
	G2L["6"]["BorderSizePixel"] = 0;
	G2L["6"]["TextSize"] = 13;
	G2L["6"]["TextColor3"] = Color3.fromRGB(211, 211, 211);
	G2L["6"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["6"]["FontFace"] = Font.new([[rbxasset://fonts/families/Inconsolata.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	G2L["6"]["AutomaticSize"] = Enum.AutomaticSize.X;
	G2L["6"]["ClearTextOnFocus"] = false;
	G2L["6"]["PlaceholderText"] = [[Ejecutar un comando]];
	G2L["6"]["Size"] = UDim2.new(0, 246, 0, 22);
	G2L["6"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["6"]["Text"] = [[]];
	G2L["6"]["BackgroundTransparency"] = 1;


	G2L["7"] = Instance.new("UIPadding", G2L["6"]);
	G2L["7"]["PaddingLeft"] = UDim.new(0, 7);


	G2L["8"] = Instance.new("TextLabel", G2L["5"]);
	G2L["8"]["Interactable"] = false;
	G2L["8"]["ZIndex"] = 2;
	G2L["8"]["BorderSizePixel"] = 0;
	G2L["8"]["TextSize"] = 13;
	G2L["8"]["TextXAlignment"] = Enum.TextXAlignment.Left;
	G2L["8"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["8"]["FontFace"] = Font.new([[rbxasset://fonts/families/Inconsolata.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	G2L["8"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["8"]["BackgroundTransparency"] = 1;
	G2L["8"]["RichText"] = true;
	G2L["8"]["Size"] = UDim2.new(0, 246, 0, 22);
	G2L["8"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["8"]["Text"] = [[]];
	G2L["8"]["Selectable"] = true;
	G2L["8"]["AutomaticSize"] = Enum.AutomaticSize.X;
	G2L["8"]["Name"] = [[Highlight]];


	G2L["9"] = Instance.new("UIPadding", G2L["8"]);
	G2L["9"]["PaddingLeft"] = UDim.new(0, 7);

	G2L["backgroundOutput"] = Instance.new("Frame", ConsoleFrame);
	G2L["backgroundOutput"]["BorderSizePixel"] = 0;
	G2L["backgroundOutput"]["BackgroundColor3"] = SK(36);
	G2L["backgroundOutput"]["Name"] = [[BackgroundOutput]];
	G2L["backgroundOutput"]["AnchorPoint"] = Vector2.new(0, 0);
	G2L["backgroundOutput"]["Size"] = UDim2.new(1, -8, 1, -75);
	G2L["backgroundOutput"]["Position"] = UDim2.new(0, 4, 0, 43);
	G2L["backgroundOutput"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["backgroundOutput"]["ZIndex"] = 1;

	local scrollbar = Lib.ScrollBar.new()
	scrollbar.Gui.Parent = ConsoleFrame
	scrollbar.Gui.Size = UDim2.new(0, 16, 1, -75);
	scrollbar.Gui.Position = UDim2.new(1, -20,0, 43);
	scrollbar.Gui.Up.ZIndex = 3
	scrollbar.Gui.Down.ZIndex = 3

	G2L["a"] = Instance.new("ScrollingFrame", ConsoleFrame);
	G2L["a"]["Active"] = true;
	G2L["a"]["BorderSizePixel"] = 0;
	G2L["a"]["CanvasSize"] = UDim2.new(0, 0, 0, 0);
	G2L["a"]["TopImage"] = '';
	G2L["a"]["BackgroundColor3"] = SK(36);
	G2L["a"].BackgroundTransparency = 1
	G2L["a"]["Name"] = [[Output]];
	G2L["a"]["ScrollBarImageTransparency"] = 0;
	G2L["a"]["BottomImage"] = '';
	G2L["a"]["AnchorPoint"] = Vector2.new(0, 0);
	G2L["a"]["AutomaticCanvasSize"] = Enum.AutomaticSize.Y;
	G2L["a"]["Size"] = UDim2.new(1, -8, 1, -55);
	G2L["a"]["Position"] = UDim2.new(0, 4, 0, 23);
	G2L["a"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["a"].ScrollBarImageColor3 = SK(70)
	G2L["a"]["ScrollBarThickness"] = 16;
	G2L["a"]["ZIndex"] = 1;

	G2L["a"]:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
		if G2L["a"].AbsoluteCanvasSize ~= G2L["a"].AbsoluteWindowSize then
			scrollbar.Gui.Visible = true
		else
			scrollbar.Gui.Visible = false
		end
	end)

	G2L["b"] = Instance.new("UIListLayout", G2L["a"]);
	G2L["b"]["SortOrder"] = Enum.SortOrder.LayoutOrder;


	G2L["c"] = Instance.new("UIStroke", G2L["a"]);
	G2L["c"]["Transparency"] = 0.7;
	G2L["c"]["Thickness"] = 1.25;
	G2L["c"]["Color"] = Color3.fromRGB(12, 12, 12);


	G2L["d"] = Instance.new("NumberValue", G2L["a"]);
	G2L["d"]["Name"] = [[OutputTextSize]];
	G2L["d"]["Value"] = 15;


	G2L["e"] = Instance.new("NumberValue", G2L["a"]);
	G2L["e"]["Name"] = [[OutputLimit]];
	G2L["e"]["Value"] = OutputLimit;


	G2L["f"] = Instance.new("UIPadding", G2L["a"]);
	G2L["f"]["PaddingTop"] = UDim.new(0, 2);


	G2L["10"] = Instance.new("Frame", ConsoleFrame);
	G2L["10"]["BorderSizePixel"] = 0;
	G2L["10"]["BackgroundColor3"] = SK(37);
	G2L["10"]["ClipsDescendants"] = true;
	G2L["10"]["Size"] = UDim2.new(0, 37, 0, 15);
	G2L["10"]["Position"] = UDim2.new(0, 4, 0, 4);
	G2L["10"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["10"]["Name"] = [[TextSizeBox]];


	G2L["11"] = Instance.new("TextBox", G2L["10"]);
	G2L["11"]["PlaceholderColor3"] = SK(108);
	G2L["11"]["BorderSizePixel"] = 0;
	G2L["11"]["TextWrapped"] = true;
	G2L["11"]["TextSize"] = 15;
	G2L["11"]["TextColor3"] = Color3.fromRGB(211, 211, 211);
	G2L["11"]["TextScaled"] = true;
	G2L["11"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["11"]["FontFace"] = Font.new([[rbxasset://fonts/families/Inconsolata.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	G2L["11"]["PlaceholderText"] = [[Tamaño]];
	G2L["11"]["Size"] = UDim2.new(1, 0, 1, 0);
	G2L["11"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["11"]["Text"] = [[]];
	G2L["11"]["BackgroundTransparency"] = 1;


	G2L["12"] = Instance.new("UIPadding", G2L["11"]);
	G2L["12"]["PaddingTop"] = UDim.new(0, 2);
	G2L["12"]["PaddingRight"] = UDim.new(0, 5);
	G2L["12"]["PaddingLeft"] = UDim.new(0, 5);
	G2L["12"]["PaddingBottom"] = UDim.new(0, 2);


	G2L["13"] = Instance.new("UIStroke", G2L["10"]);
	G2L["13"]["Transparency"] = 0.65;
	G2L["13"]["Thickness"] = 1.25;


	G2L["14"] = Instance.new("ImageButton", ConsoleFrame);
	G2L["14"]["BorderSizePixel"] = 0;
	G2L["14"]["BackgroundColor3"] = SK(57);
	G2L["14"]["Size"] = UDim2.new(0, 37, 0, 15);
	G2L["14"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["14"]["Name"] = [[Clear]];
	G2L["14"]["Position"] = UDim2.new(1, -42, 0, 4);


	G2L["15"] = Instance.new("TextLabel", G2L["14"]);
	G2L["15"]["TextWrapped"] = true;
	G2L["15"]["Interactable"] = false;
	G2L["15"]["BorderSizePixel"] = 0;
	G2L["15"]["TextSize"] = 20;
	G2L["15"]["TextScaled"] = true;
	G2L["15"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["15"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	G2L["15"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["15"]["BackgroundTransparency"] = 1;
	G2L["15"]["Size"] = UDim2.new(1, 0, 1, 0);
	G2L["15"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["15"]["Text"] = [[Limpiar]];


	G2L["16"] = Instance.new("UIPadding", G2L["14"]);
	G2L["16"]["PaddingTop"] = UDim.new(0, 1);
	G2L["16"]["PaddingBottom"] = UDim.new(0, 1);


	G2L["17"] = Instance.new("TextBox", ConsoleFrame);
	G2L["17"]["Visible"] = false;
	G2L["17"]["Active"] = false;
	G2L["17"]["Name"] = [[OutputTemplate]];
	G2L["17"]["TextXAlignment"] = Enum.TextXAlignment.Left;
	G2L["17"]["BorderSizePixel"] = 0;
	G2L["17"]["TextEditable"] = false;
	G2L["17"]["TextWrapped"] = true;
	G2L["17"]["TextSize"] = 15;
	G2L["17"]["TextColor3"] = Color3.fromRGB(171, 171, 171);
	G2L["17"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["17"]["RichText"] = true;
	G2L["17"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	G2L["17"]["AutomaticSize"] = Enum.AutomaticSize.Y;
	G2L["17"]["Selectable"] = false;
	G2L["17"]["ClearTextOnFocus"] = false;
	G2L["17"]["Size"] = UDim2.new(1, 0, 0, 1);
	G2L["17"]["Position"] = UDim2.new(0, 20, 0, 0);
	G2L["17"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["17"]["Text"] = [[(timestamp) <font color="rgb(255, 255, 255)">Output</font>]];
	G2L["17"]["BackgroundTransparency"] = 1;


	G2L["18"] = Instance.new("UIPadding", G2L["17"]);
	G2L["18"]["PaddingRight"] = UDim.new(0, 6);
	G2L["18"]["PaddingLeft"] = UDim.new(0, 6);


	G2L["19"] = Instance.new("ImageButton", ConsoleFrame);
	G2L["19"]["BorderSizePixel"] = 0;
	G2L["19"]["BackgroundColor3"] = SK(57);
	G2L["19"]["Size"] = UDim2.new(0, 60, 0, 15);
	G2L["19"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["19"]["Name"] = [[CtrlScroll]];
	G2L["19"]["Position"] = UDim2.new(0, 46, 0, 4);


	G2L["1a"] = Instance.new("TextLabel", G2L["19"]);
	G2L["1a"]["TextWrapped"] = true;
	G2L["1a"]["Interactable"] = false;
	G2L["1a"]["BorderSizePixel"] = 0;
	G2L["1a"]["TextSize"] = 20;
	G2L["1a"]["TextScaled"] = true;
	G2L["1a"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["1a"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	G2L["1a"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["1a"]["BackgroundTransparency"] = 1;
	G2L["1a"]["Size"] = UDim2.new(1, 0, 1, 0);
	G2L["1a"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["1a"]["Text"] = [[Ctrl + rueda]];


	G2L["1b"] = Instance.new("UIPadding", G2L["19"]);
	G2L["1b"]["PaddingTop"] = UDim.new(0, 1);
	G2L["1b"]["PaddingBottom"] = UDim.new(0, 1);

	G2L["20"] = Instance.new("ImageButton", ConsoleFrame);
	G2L["20"]["BorderSizePixel"] = 0;
	G2L["20"]["BackgroundColor3"] = SK(57);
	G2L["20"]["Size"] = UDim2.new(0, 60, 0, 15);
	G2L["20"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["20"]["Name"] = [[AutoScroll]];
	G2L["20"]["Position"] = UDim2.new(0, 110, 0, 4);


	G2L["1e"] = Instance.new("TextLabel", G2L["20"]);
	G2L["1e"]["TextWrapped"] = true;
	G2L["1e"]["Interactable"] = false;
	G2L["1e"]["BorderSizePixel"] = 0;
	G2L["1e"]["TextSize"] = 20;
	G2L["1e"]["TextScaled"] = true;
	G2L["1e"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["1e"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	G2L["1e"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["1e"]["BackgroundTransparency"] = 1;
	G2L["1e"]["Size"] = UDim2.new(1, 0, 1, 0);
	G2L["1e"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["1e"]["Text"] = [[Auto desplazar]];


	G2L["1f"] = Instance.new("UIPadding", G2L["20"]);
	G2L["1f"]["PaddingTop"] = UDim.new(0, 1);
	G2L["1f"]["PaddingBottom"] = UDim.new(0, 1);


	G2L["1c"] = Instance.new("LocalScript", G2L["1"]);
	G2L["1c"]["Name"] = [[ConsoleHandler]];


	G2L["1d"] = Instance.new("ModuleScript", G2L["1c"]);
	G2L["1d"]["Name"] = [[SyntaxHighlighter]];


	local G2L_REQUIRE = require;
	local G2L_MODULES = {};
	local function require(Module)
		local ModuleState = G2L_MODULES[Module];
		if ModuleState then
			if not ModuleState.Required then
				ModuleState.Required = true;
				ModuleState.Value = ModuleState.Closure();
			end
			return ModuleState.Value;
		end;
		return G2L_REQUIRE(Module);
	end

	G2L_MODULES[G2L["1d"]] = {
		Closure = function()
			local script = G2L["1d"];local highlighter = {}
			local keywords = {
				lua = {
					"and", "break", "or", "else", "elseif", "if", "then", "until", "repeat", "while", "do", "for", "in", "end",
					"local", "return", "function", "export"
				},
				rbx = {
					"game", "workspace", "script", "math", "string", "table", "task", "wait", "select", "next", "Enum",
					"error", "warn", "tick", "assert", "shared", "loadstring", "tonumber", "tostring", "type",
					"typeof", "unpack", "print", "Instance", "CFrame", "Vector3", "Vector2", "Color3", "UDim", "UDim2", "Ray", "BrickColor",
					"OverlapParams", "RaycastParams", "Axes", "Random", "Region3", "Rect", "TweenInfo",
					"collectgarbage", "not", "utf8", "pcall", "xpcall", "_G", "setmetatable", "getmetatable", "os", "pairs", "ipairs"
				},
				exploit = {
					"hookmetamethod", "hookfunction", "getgc", "filtergc", "Drawing", "getgenv", "getsenv", "getrenv", "getfenv", "setfenv",
					"decompile", "saveinstance", "getrawmetatable", "setrawmetatable", "checkcaller", "cloneref", "clonefunction",
					"iscclosure", "islclosure", "isexecutorclosure", "newcclosure", "getfunctionhash", "crypt", "writefile", "appendfile", "loadfile", "readfile", "listfiles",
					"makefolder", "isfolder", "isfile", "delfile", "delfolder", "getcustomasset", "fireclickdetector", "firetouchinterest", "fireproximityprompt"
				},
				operators = {
					"#", "+", "-", "*", "%", "/", "^", "=", "~", "=", "<", ">", ",", ".", "(", ")", "{", "}", "[", "]", ";", ":"
				}
			}

			local colors = {
				numbers = Color3.fromRGB(255, 198, 0),
				boolean = Color3.fromRGB(255, 198, 0),
				operator = Color3.fromRGB(204, 204, 204),
				lua = Color3.fromRGB(132, 214, 247),
				exploit = Color3.fromRGB(171, 84, 247),
				rbx = Color3.fromRGB(248, 109, 124),
				str = Color3.fromRGB(173, 241, 132),
				comment = SK(102),
				null = Color3.fromRGB(255, 198, 0),
				call = Color3.fromRGB(253, 251, 172),
				self_call = Color3.fromRGB(253, 251, 172),
				local_color = Color3.fromRGB(248, 109, 115),
				function_color = Color3.fromRGB(248, 109, 115),
				self_color = Color3.fromRGB(248, 109, 115),
				local_property = Color3.fromRGB(97, 161, 241),
			}

			local function createKeywordSet(keywords)
				local keywordSet = {}
				for _, keyword in ipairs(keywords) do
					keywordSet[keyword] = true
				end
				return keywordSet
			end

			local luaSet = createKeywordSet(keywords.lua)
			local exploitSet = createKeywordSet(keywords.exploit)
			local rbxSet = createKeywordSet(keywords.rbx)
			local operatorsSet = createKeywordSet(keywords.operators)

			local function getHighlight(tokens, index)
				local token = tokens[index]

				if colors[token .. "_color"] then
					return colors[token .. "_color"]
				end

				if tonumber(token) then
					return colors.numbers
				elseif token == "nil" then
					return colors.null
				elseif token:sub(1, 2) == "--" then
					return colors.comment
				elseif operatorsSet[token] then
					return colors.operator
				elseif luaSet[token] then
					return colors.rbx
				elseif rbxSet[token] then
					return colors.lua
				elseif exploitSet[token] then
					return colors.exploit
				elseif token:sub(1, 1) == "\"" or token:sub(1, 1) == "\'" then
					return colors.str
				elseif token == "true" or token == "false" then
					return colors.boolean
				end

				if tokens[index + 1] == "(" then
					if tokens[index - 1] == ":" then
						return colors.self_call
					end

					return colors.call
				end

				if tokens[index - 1] == "." then
					if tokens[index - 2] == "Enum" then
						return colors.rbx
					end

					return colors.local_property
				end
			end

			local function escape(text)
				return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
			end

			function highlighter.run(source)
				if #source > 8000 then return escape(source) end
				local tokens = {}
				local currentToken = ""

				local inString = false
				local inComment = false
				local commentPersist = false

				for i = 1, #source do
					local character = source:sub(i, i)

					if inComment then
						if character == "\n" and not commentPersist then
							table.insert(tokens, currentToken)
							table.insert(tokens, character)
							currentToken = ""

							inComment = false
						elseif source:sub(i - 1, i) == "]]" and commentPersist then
							currentToken ..= "]"

							table.insert(tokens, currentToken)
							currentToken = ""

							inComment = false
							commentPersist = false
						else
							currentToken = currentToken .. character
						end
					elseif inString then
						if character == inString and source:sub(i-1, i-1) ~= "\\" or character == "\n" then
							currentToken = currentToken .. character
							inString = false
						else
							currentToken = currentToken .. character
						end
					else
						if source:sub(i, i + 1) == "--" then
							table.insert(tokens, currentToken)
							currentToken = "-"
							inComment = true
							commentPersist = source:sub(i + 2, i + 3) == "[["
						elseif character == "\"" or character == "\'" then
							table.insert(tokens, currentToken)
							currentToken = character
							inString = character
						elseif operatorsSet[character] then
							table.insert(tokens, currentToken)
							table.insert(tokens, character)
							currentToken = ""
						elseif character:match("[%w_]") then
							currentToken = currentToken .. character
						else
							table.insert(tokens, currentToken)
							table.insert(tokens, character)
							currentToken = ""
						end
					end
				end

				table.insert(tokens, currentToken)

				local highlighted = {}

				for i, token in ipairs(tokens) do
					local highlight = getHighlight(tokens, i)

					if highlight then
						local syntax = string.format("<font color = \"#%s\">%s</font>", highlight:ToHex(), escape(token))

						table.insert(highlighted, syntax)
					else
						table.insert(highlighted, escape(token))
					end
				end

				return table.concat(highlighted)
			end

			return highlighter
		end;
	};

	Console.Init = function()

		local CtrlScroll = false
		local AutoScroll = false

		local LogService = game:GetService("LogService")
		local Players = game:GetService("Players")
		local LocalPlayer = Players.LocalPlayer
		local Mouse = LocalPlayer:GetMouse()
		local UserInputService = game:GetService("UserInputService")
		local RunService = game:GetService("RunService")

		local Console = ConsoleFrame
		local SyntaxHighlightingModule = require(G2L["1c"].SyntaxHighlighter)
		local OutputTextSize = Console.Output.OutputTextSize

		if CtrlScroll == true then
			Console.CtrlScroll.BackgroundColor3 = Skin.Accent
		elseif CtrlScroll == false then
			Console.CtrlScroll.BackgroundColor3 = SK(56)
		end
		Console.CtrlScroll.MouseButton1Click:Connect(function()
			CtrlScroll = not CtrlScroll
			if CtrlScroll == true then
				Console.CtrlScroll.BackgroundColor3 = Skin.Accent
			elseif CtrlScroll == false then
				Console.CtrlScroll.BackgroundColor3 = SK(56)
			end
		end)

		local IsHoldingCTRL = false
		Resources.Connect(UserInputService.InputBegan, function(input, gameproc)
			if not gameproc then
				if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
					IsHoldingCTRL = true
				end
			end
		end)
		Resources.Connect(UserInputService.InputEnded, function(input, gameproc)
			if not gameproc then
				if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
					IsHoldingCTRL = false
				end
			end
		end)

		if AutoScroll == true then
			Console.AutoScroll.BackgroundColor3 = Skin.Accent
		elseif AutoScroll == false then
			Console.AutoScroll.BackgroundColor3 = SK(56)
		end
		Console.AutoScroll.MouseButton1Click:Connect(function()
			AutoScroll = not AutoScroll
			if AutoScroll == true then
				Console.AutoScroll.BackgroundColor3 = Skin.Accent
				Console.Output.CanvasPosition = Vector2.new(0, 9e9)
			elseif AutoScroll == false then
				Console.AutoScroll.BackgroundColor3 = SK(56)
			end
		end)

		local displayedOutput = {}
		local OutputLimit = Console.Output.OutputLimit

		Console.TextSizeBox.TextBox.Text = tostring(OutputTextSize.Value)

		Console.TextSizeBox.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
			local tonum = tonumber(Console.TextSizeBox.TextBox.Text)
			if tonum then
				OutputTextSize.Value = tonum
			end
		end)
		OutputTextSize:GetPropertyChangedSignal("Value"):Connect(function()
			Console.TextSizeBox.TextBox.Text = tostring(OutputTextSize.Value)
		end)

		local scrollConsoleInput
		Console.Output.MouseEnter:Connect(function()
			scrollConsoleInput = Resources.Connect(UserInputService.InputChanged, function(input)
				if CtrlScroll and input.UserInputType == Enum.UserInputType.MouseWheel and IsHoldingCTRL == true then
					Console.Output.ScrollingEnabled = false
					local newTextSize = OutputTextSize.Value + input.Position.Z
					if newTextSize >= 1 then
						OutputTextSize.Value = newTextSize
					end
				else
					Console.Output.ScrollingEnabled = true
				end
			end)
		end)
		Console.Output.MouseLeave:Connect(function()
			if scrollConsoleInput then
				scrollConsoleInput:Disconnect()
				scrollConsoleInput = nil
			end
		end)


		Console.Output.Position = UDim2.new(0, 4, 0, 43)
		Console.Output.Size = UDim2.new(1, -8, 1, -75)

		local filters = {
			{"Todo"},
			{"Errores", "MessageError"},
			{"Avisos", "MessageWarning"},
			{"Info", "MessageInfo"},
			{"Mensajes", "MessageOutput"},
		}
		local filterIndex, filterText = 1, ""

		local filterButton = Instance.new("TextButton")
		filterButton.Position = UDim2.new(0, 4, 0, 22)
		filterButton.Size = UDim2.new(0, 90, 0, 19)
		filterButton.BackgroundColor3 = SK(52)
		filterButton.BorderSizePixel = 0
		filterButton.Font = Enum.Font.SourceSans
		filterButton.TextSize = 14
		filterButton.TextColor3 = Skin.Text
		filterButton.Text = "Ver: Todo"
		filterButton.ZIndex = 3
		filterButton.Parent = Console

		local searchBox = Instance.new("TextBox")
		searchBox.Position = UDim2.new(0, 98, 0, 22)
		searchBox.Size = UDim2.new(1, -152, 0, 19)
		searchBox.BackgroundColor3 = SK(45)
		searchBox.BorderSizePixel = 0
		searchBox.ClearTextOnFocus = false
		searchBox.Font = Enum.Font.SourceSans
		searchBox.TextSize = 14
		searchBox.TextColor3 = Skin.Text
		searchBox.PlaceholderText = "Buscar en la consola"
		searchBox.Text = ""
		searchBox.ZIndex = 3
		searchBox.Parent = Console

		local paused, held = false, 0
		local commandHistory = {}

		local moreButton = Instance.new("TextButton")
		moreButton.AnchorPoint = Vector2.new(1, 0)
		moreButton.Position = UDim2.new(1, -4, 0, 22)
		moreButton.Size = UDim2.new(0, 46, 0, 19)
		moreButton.BackgroundColor3 = SK(52)
		moreButton.BorderSizePixel = 0
		moreButton.Font = Enum.Font.SourceSans
		moreButton.TextSize = 14
		moreButton.TextColor3 = Skin.Text
		moreButton.Text = "M\u{00e1}s \u{25bc}"
		moreButton.ZIndex = 3
		moreButton.Parent = Console

		local function matches(log)
			if log:GetAttribute("Held") then return false end
			local wanted = filters[filterIndex][2]
			if wanted and log:GetAttribute("Kind") ~= wanted then return false end
			return filterText == "" or string.find(log:GetAttribute("Raw") or "", filterText, 1, true) ~= nil
		end

		local function applyFilters()
			for _, log in ipairs(displayedOutput) do
				log.Visible = matches(log)
			end
		end

		filterButton.Activated:Connect(function()
			filterIndex = filterIndex % #filters + 1
			filterButton.Text = "Ver: " .. filters[filterIndex][1]
			applyFilters()
		end)

		local function togglePause()
			paused = not paused
			if not paused then
				for _, log in ipairs(displayedOutput) do log:SetAttribute("Held", nil) end
				held = 0
				applyFilters()
			end
			moreButton.BackgroundColor3 = paused and Skin.Accent or SK(52)
			moreButton.Text = paused and "Pausa" or "M\u{00e1}s \u{25bc}"
		end

		local function copyVisible()
			if not env.setclipboard then return Main.Notify("Tu ejecutor no permite copiar.") end
			local lines = {}
			for _, log in ipairs(displayedOutput) do
				if log.Visible then lines[#lines + 1] = log:GetAttribute("Original") end
			end
			env.setclipboard(table.concat(lines, "\n"))
			Main.Notify("Copiados " .. #lines .. " mensajes.", "ok")
		end

		local function showHistory()
			if #commandHistory == 0 then return Main.Notify("Todav\u{00ed}a no has ejecutado comandos.") end
			local rows = {}
			for i = #commandHistory, 1, -1 do rows[#rows + 1] = {Text = commandHistory[i]} end
			Explorer.ShowListPopup({
				Title = "Historial de comandos",
				Rows = rows,
				OnPick = function(row)
					Console.CommandLine.ScrollingFrame.TextBox.Text = row.Text
				end
			})
		end

		moreButton.Activated:Connect(function()
			local pos = moreButton.AbsolutePosition
			Explorer.ShowListPopup({
				Title = "Consola",
				Anchor = Vector2.new(pos.X - 220, pos.Y + 22),
				Rows = {
					{Text = paused and ("Seguir (" .. held .. " en espera)") or "Pausar mensajes", Run = togglePause},
					{Text = "Copiar mensajes visibles", Run = copyVisible},
					{Text = "Historial de comandos", Run = showHistory},
				},
				OnPick = function(row) row.Run() end
			})
		end)

		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			filterText = string.lower(searchBox.Text)
			applyFilters()
		end)

		OutputTextSize:GetPropertyChangedSignal("Value"):Connect(function()
			for _, log in pairs(Console.Output:GetChildren()) do
				if log:IsA("TextBox") then
					log.TextSize = OutputTextSize.Value
				end
			end
		end)

		Console.Clear.MouseButton1Click:Connect(function()
			table.clear(displayedOutput)
			held = 0
			for _, log in pairs(Console.Output:GetChildren()) do
				if log:IsA("TextBox") then
					log:Destroy()
				end
			end
		end)

		local focussedOutput

		Resources.Connect(LogService.MessageOut, function(msg, msgtype)
			local formattedText = ""
			local unformattedText = ""
			local newOutputText = Console.OutputTemplate:Clone()
			table.insert(displayedOutput, newOutputText)

			if #displayedOutput > OutputLimit.Value then
				local oldest = table.remove(displayedOutput, 1)
				if oldest and typeof(oldest) == "Instance" then
					oldest:Destroy()
				end
			end

			unformattedText = os.date("%H:%M:%S")..'   '..msg
			msg = msg:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
			if msgtype == Enum.MessageType.MessageOutput then
				formattedText = os.date("%H:%M:%S")..'   <font color="rgb(204, 204, 204)">'..msg..'</font>'
				newOutputText.Text = formattedText
			elseif msgtype == Enum.MessageType.MessageWarning then
				formattedText = os.date("%H:%M:%S")..'   <b><font color="rgb(255, 142, 60)">'..msg..'</font></b>'
				newOutputText.Text = formattedText
			elseif msgtype == Enum.MessageType.MessageError then
				formattedText = os.date("%H:%M:%S")..'   <b><font color="rgb(255, 68, 68)">'..msg..'</font></b>'
				newOutputText.Text = formattedText
			elseif msgtype == Enum.MessageType.MessageInfo then
				formattedText = os.date("%H:%M:%S")..'   <font color="rgb(128, 215, 255)">'..msg..'</font>'
				newOutputText.Text = formattedText
			end

			newOutputText.TextSize = OutputTextSize.Value
			newOutputText.Focused:Connect(function()
				focussedOutput = newOutputText
				newOutputText.RichText = false
				newOutputText.Text = unformattedText
			end)
			newOutputText.FocusLost:Connect(function()
				focussedOutput = nil
				newOutputText.RichText = true
				newOutputText.Text = formattedText
			end)

			newOutputText:SetAttribute("Kind", msgtype.Name)
			newOutputText:SetAttribute("Raw", string.lower(unformattedText))
			newOutputText:SetAttribute("Original", unformattedText)
			if paused then
				held += 1
				newOutputText:SetAttribute("Held", true)
			end
			newOutputText.Parent = Console.Output
			newOutputText.Visible = matches(newOutputText)

			if AutoScroll then
				Console.Output.CanvasPosition = Vector2.new(0, 9e9)
			end
		end)

		Console.Output.MouseLeave:Connect(function()
			if focussedOutput then
				focussedOutput:ReleaseFocus()
			end
		end)

		Console.CommandLine.ScrollingFrame.TextBox:GetPropertyChangedSignal("Text"):Connect(function()

			local oneliner = string.gsub(Console.CommandLine.ScrollingFrame.TextBox.Text, "\n", "    ")
			Console.CommandLine.ScrollingFrame.TextBox.Text = oneliner

			Console.CommandLine.ScrollingFrame.Highlight.Text = SyntaxHighlightingModule.run(Console.CommandLine.ScrollingFrame.TextBox.Text)
		end)



		Console.CommandLine.ScrollingFrame.TextBox.FocusLost:Connect(function(enterPressed)
			if enterPressed and Console.CommandLine.ScrollingFrame.TextBox.Text ~= "" then
				local command = Console.CommandLine.ScrollingFrame.TextBox.Text
				local at = table.find(commandHistory, command)
				if at then table.remove(commandHistory, at) end
				table.insert(commandHistory, command)
				if #commandHistory > 20 then table.remove(commandHistory, 1) end
				print("> "..command)
				local compile = env.loadstring
				if type(compile) ~= "function" then
					Main.Notify("Tu ejecutor no permite ejecutar c\u{00f3}digo desde la consola.", "error")
					return
				end
				local compiled, compileError = compile(command)
				if not compiled then
					Main.Notify("El comando no es v\u{00e1}lido: " .. tostring(compileError):sub(1, 120), "error")
					return
				end
				local ran, runError = pcall(compiled)
				if not ran then Main.Notify("El comando fall\u{00f3}: " .. tostring(runError):sub(1, 120), "error") end
			end
		end)
	end

	return Console
end

return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end,
["Explorer"] = function()

local Main,Lib,Apps,Settings
local Explorer, Properties, ScriptViewer, ModelViewer, Notebook
local API,RMD,env,service,plr,create,createSimple

local function initDeps(data)
	Main = data.Main
	Lib = data.Lib
	Apps = data.Apps
	Settings = data.Settings

	API = data.API
	RMD = data.RMD
	env = data.env
	service = data.service
	plr = data.plr
	create = data.create
	createSimple = data.createSimple
end

local function initAfterMain()
	Explorer = Apps.Explorer
	Properties = Apps.Properties
	ScriptViewer = Apps.ScriptViewer
	ModelViewer = Apps.ModelViewer
	Notebook = Apps.Notebook
end

local function main()
	local Explorer = {}
	local tree,listEntries,explorerOrders,searchResults,specResults = {},{},{},{},{}
	local expanded
	local entryTemplate,treeFrame,toolBar,descendantAddedCon,descendantRemovingCon,itemChangedCon
	local ffa = game.FindFirstAncestorWhichIsA
	local getDescendants = game.GetDescendants
	local getTextSize = service.TextService.GetTextSize
	local updateDebounce,refreshDebounce = false,false
	local nilNode = {Obj = Instance.new("Folder")}
	local idCounter = 0
	local scrollV,scrollH,clipboard
	local renameBox,renamingNode,searchFunc
	local sortingEnabled,autoUpdateSearch
	local table,math = table,math
	local nilMap,nilCons = {},{}
	Resources.OnRelease(function()
		local disconnectCon = Instance.new("Folder").ChildAdded:Connect(function() end).Disconnect
		for _,v in next,nilCons do
			pcall(disconnectCon,v[1])
			pcall(disconnectCon,v[2])
		end
		table.clear(nilCons)
		table.clear(nilMap)
	end)
	local connectSignal = game.DescendantAdded.Connect
	local addObject,removeObject,moveObject = nil,nil,nil

	local iconData
	local blockState = sharedEnv.AlanUIdexBlocks
	if not blockState then
		blockState = {list = {}, installed = false}
		sharedEnv.AlanUIdexBlocks = blockState
	end
	local remote_blocklist = blockState.list
	Resources.OnRelease(function()
		table.clear(remote_blocklist)
	end)

	local function installBlockHook()
		if blockState.installed then return true end
		local old
		local ok = pcall(function()
			old = env.hookmetamethod(game, "__namecall", function(self, ...)
				local method = remote_blocklist[self]
				if method and getnamecallmethod() == method then return nil end
				return old(self, ...)
			end)
		end)
		blockState.installed = ok
		return ok
	end
	nodes = nodes or {}

	local function insertChild(par, node)
		if not (sortingEnabled and expanded[par] and par.Sorted) then
			par[#par+1] = node
			par.Sorted = nil
			return
		end
		local sorter = Explorer.NodeSorter
		local left,right = 1,#par
		while left <= right do
			local mid = (left+right)//2
			if sorter(node,par[mid]) then
				right = mid-1
			else
				left = mid+1
			end
		end
		table.insert(par,left,node)
	end

	addObject = function(root)
		if nodes[root] then return end

		local isNil = false
		local rootParObj = ffa(root,"Instance")
		local par = nodes[rootParObj]

		if not par then
			if nilMap[root] then
				nilCons[root] = nilCons[root] or {
					connectSignal(root.ChildAdded,addObject),
					connectSignal(root.AncestryChanged,moveObject),
				}
				par = nilNode
				isNil = true
			else
				return
			end
		elseif nilMap[rootParObj] or par == nilNode then
			nilMap[root] = true
			nilCons[root] = nilCons[root] or {
				connectSignal(root.ChildAdded,addObject),
				connectSignal(root.AncestryChanged,moveObject),
			}
			isNil = true
		end

		local newNode = {Obj = root, Parent = par}
		nodes[root] = newNode

		insertChild(par, newNode)

		local insts = getDescendants(root)
		for i = 1,#insts do
			local obj = insts[i]
			if nodes[obj] then continue end

			local par = nodes[ffa(obj,"Instance")]
			if not par then continue end
			local newNode = {Obj = obj, Parent = par}
			nodes[obj] = newNode
			par[#par+1] = newNode

			if isNil then
				nilMap[obj] = true
				nilCons[obj] = nilCons[obj] or {
					connectSignal(obj.ChildAdded,addObject),
					connectSignal(obj.AncestryChanged,moveObject),
				}
			end
		end

		if searchFunc and autoUpdateSearch then
			searchFunc({newNode})
		end

		if not updateDebounce and Explorer.IsNodeVisible(par) then
			if expanded[par] then
				Explorer.PerformUpdate()
			elseif not refreshDebounce then
				Explorer.PerformRefresh()
			end
		end
	end

	removeObject = function(root)
		local node = nodes[root]
		if not node then return end

		if nilMap[node.Obj] then
			moveObject(node.Obj)
			return
		end

		local par = node.Parent
		if par then
			par.HasDel = true
			Explorer.DelQueue[par] = true
		end

		local function recur(root)
			for i = 1,#root do
				local node = root[i]
				if not node.Del then
					nodes[node.Obj] = nil
					if #node > 0 then recur(node) end
				end
			end
		end
		recur(node)
		node.Del = true
		nodes[root] = nil

		if selection and selection.Map[node] then
			task.defer(function()
				if not selection or not selection.Map[node] then return end
				local ok, alive = pcall(function() return node.Obj:IsDescendantOf(game) end)
				if ok and alive then return end
				selection:Remove(node)
				if tick() - (Explorer.LastOwnChange or 0) > 1.5 and not Explorer.DestroyNoticeBusy then
					Explorer.DestroyNoticeBusy = true
					Main.Notify("Un objeto que ten\u{00ed}as seleccionado ya no existe.")
					task.delay(1.5, function() Explorer.DestroyNoticeBusy = false end)
				end
			end)
		end

		if par and not updateDebounce and Explorer.IsNodeVisible(par) then
			if expanded[par] then
				Explorer.PerformUpdate()
			elseif not refreshDebounce then
				Explorer.PerformRefresh()
			end
		end
	end

	moveObject = function(obj)
		local node = nodes[obj]
		if not node then return end

		local oldPar = node.Parent
		local newPar = nodes[ffa(obj,"Instance")]
		if oldPar == newPar then return end

		if not newPar then
			if nilMap[obj] then
				newPar = nilNode
			else
				return
			end
		elseif nilMap[newPar.Obj] or newPar == nilNode then
			nilMap[obj] = true
			nilCons[obj] = nilCons[obj] or {
				connectSignal(obj.ChildAdded,addObject),
				connectSignal(obj.AncestryChanged,moveObject),
			}
		end

		if oldPar then
			local parPos = table.find(oldPar,node)
			if parPos then table.remove(oldPar,parPos) end
		end

		node.Id = nil
		node.Parent = newPar

		insertChild(newPar, node)

		if searchFunc and searchResults[node] then
			local currentNode = node.Parent
			while currentNode and (not searchResults[currentNode] or expanded[currentNode] == 0) do
				expanded[currentNode] = true
				searchResults[currentNode] = true
				currentNode = currentNode.Parent
			end
		end

		if not updateDebounce and (Explorer.IsNodeVisible(newPar) or Explorer.IsNodeVisible(oldPar)) then
			if expanded[newPar] or expanded[oldPar] then
				Explorer.PerformUpdate()
			elseif not refreshDebounce then
				Explorer.PerformRefresh()
			end
		end
	end

	Explorer.ViewWidth = 0
	Explorer.Index = 0
	Explorer.EntryIndent = 20
	Explorer.FreeWidth = 32
	Explorer.GuiElems = {}

	Explorer.MultiSelect = false
	Explorer.History = {Undo = {}, Redo = {}}
	Explorer.DelQueue = {}

	Explorer.CtrlDown = function()
		return Explorer.MultiSelect or Lib.IsCtrlDown()
	end

	Explorer.PushHistory = function(entry)
		local h = Explorer.History
		table.insert(h.Undo, entry)
		h.Redo = {}
		if #h.Undo > 50 then table.remove(h.Undo, 1) end
		if Explorer.UpdateActionBar then Explorer.UpdateActionBar() end
	end

	local function stepHistory(from, to, action, failureText)
		local entry = from[#from]
		if not entry then return end
		local ok, failed = pcall(entry[action])
		failed = ok and (failed or 0) or (entry.Count or 1)
		local total = entry.Count or 1
		table.remove(from)
		if failed >= total then
			Main.Notify(failureText .. " Esa operaci\u{00f3}n se descart\u{00f3} del historial.", "error")
		else
			table.insert(to, entry)
			if failed > 0 then Main.Notify("Solo se pudo una parte: " .. failed .. " cambio(s) no se pudieron aplicar.") end
		end
		if Explorer.UpdateActionBar then Explorer.UpdateActionBar() end
	end

	Explorer.UndoAction = function()
		Explorer.LastOwnChange = tick()
		local h = Explorer.History
		stepHistory(h.Undo, h.Redo, "Undo", "No se pudo deshacer.")
	end

	Explorer.RedoAction = function()
		Explorer.LastOwnChange = tick()
		local h = Explorer.History
		stepHistory(h.Redo, h.Undo, "Redo", "No se pudo rehacer.")
	end

	Explorer.RestoreParents = function(moves, from, to, step, index)
		Explorer.LastOwnChange = tick()
		local failed = 0
		for i = from, to, step do
			local obj, target = moves[i][1], moves[i][index]
			local usable = target == nil or target == game
			if not usable then
				local ok, inside = pcall(function() return target:IsDescendantOf(game) end)
				usable = ok and inside == true
			end
			if not (usable and pcall(function() obj.Parent = target end)) then failed += 1 end
		end
		return failed
	end

	Explorer.TopSelection = function()
		local set, list = {}, {}
		for _, node in ipairs(selection.List) do set[node.Obj] = true end
		for _, node in ipairs(selection.List) do
			local parent, nested = node.Obj.Parent, false
			while parent do
				if set[parent] then nested = true break end
				parent = parent.Parent
			end
			if not nested then list[#list + 1] = node.Obj end
		end
		return list
	end

	Explorer.MoveInstance = function(moves,obj,newParent)
		Explorer.LastOwnChange = tick()
		local ok,oldParent = pcall(function() return obj.Parent end)
		if not ok then return false end
		if not pcall(function() obj.Parent = newParent end) then return false end
		moves[#moves+1] = {obj,oldParent,newParent}
		return true
	end

	Explorer.RecordMoves = function(moves,afterUndo)
		if #moves == 0 then return end
		Explorer.PushHistory({
			Count = #moves,
			Undo = function()
				local failed = Explorer.RestoreParents(moves, #moves, 1, -1, 2)
				if afterUndo then afterUndo() end
				return failed
			end,
			Redo = function()
				return Explorer.RestoreParents(moves, 1, #moves, 1, 3)
			end
		})
	end

	Explorer.RunRegistered = function(name)
		local context = Explorer.RightClickContext
		local item = context and context.Registered[name]
		if item and item.OnClick then pcall(item.OnClick) end
	end

	Explorer.InitRenameBox = function()
		renameBox = create({{1,"TextBox",{BackgroundColor3=SK(45),BorderColor3=Color3.new(0.062745101749897,0.51764708757401,1),BorderMode=2,ClearTextOnFocus=false,Font=3,Name="RenameBox",PlaceholderColor3=Color3.new(0.69803923368454,0.69803923368454,0.69803923368454),Position=UDim2.new(0,26,0,2),Size=UDim2.new(0,200,0,16),Text="",TextColor3=Skin.Text,TextSize=14,TextXAlignment=0,Visible=false,ZIndex=2}}})

		renameBox.Parent = Explorer.Window.GuiElems.Content.List

		renameBox.FocusLost:Connect(function()
			if not renamingNode then return end

			local obj = renamingNode.Obj
			local oldName = obj.Name
			local newName = renameBox.Text
			local ok = pcall(function() obj.Name = newName end)
			if ok and oldName ~= newName then
				Explorer.PushHistory({
					Count = 1,
					Undo = function() return pcall(function() obj.Name = oldName end) and 0 or 1 end,
					Redo = function() return pcall(function() obj.Name = newName end) and 0 or 1 end
				})
			end
			renamingNode = nil
			Explorer.Refresh()
		end)

		renameBox.Focused:Connect(function()
			renameBox.SelectionStart = 1
			renameBox.CursorPosition = #renameBox.Text + 1
		end)
	end

	Explorer.SetRenamingNode = function(node)
		renamingNode = node
		renameBox.Text = tostring(node.Obj)
		renameBox:CaptureFocus()
		Explorer.Refresh()
	end

	Explorer.SetSortingEnabled = function(val)
		sortingEnabled = val
		Settings.Explorer.Sorting = val
	end

	Explorer.UpdateView = function()
		local maxNodes = math.ceil(treeFrame.AbsoluteSize.Y / Device.RowHeight)
		local maxX = treeFrame.AbsoluteSize.X
		local totalWidth = Explorer.ViewWidth + Explorer.FreeWidth

		scrollV.VisibleSpace = maxNodes
		scrollV.TotalSpace = #tree + 1
		scrollH.VisibleSpace = maxX
		scrollH.TotalSpace = totalWidth

		scrollV.Gui.Visible = #tree + 1 > maxNodes
		scrollH.Gui.Visible = totalWidth > maxX

		local oldSize = treeFrame.Size
		treeFrame.Size = UDim2.new(1,(scrollV.Gui.Visible and -16 or 0),1,(scrollH.Gui.Visible and -39 or -23) - (Explorer.NavHeight or 0))
		if oldSize ~= treeFrame.Size then
			Explorer.UpdateView()
		else
			scrollV:Update()
			scrollH:Update()

			renameBox.Size = UDim2.new(0,maxX-100,0,16)

			if scrollV.Gui.Visible and scrollH.Gui.Visible then
				scrollV.Gui.Size = UDim2.new(0,16,1,-39)
				scrollH.Gui.Size = UDim2.new(1,-16,0,16)
				Explorer.Window.GuiElems.Content.ScrollCorner.Visible = true
			else
				scrollV.Gui.Size = UDim2.new(0,16,1,-23)
				scrollH.Gui.Size = UDim2.new(1,0,0,16)
				Explorer.Window.GuiElems.Content.ScrollCorner.Visible = false
			end

			Explorer.Index = scrollV.Index
		end
	end

	Explorer.NodeSorter = function(a,b)
		if a.Del or b.Del then return false end

		local aClass = a.Class
		local bClass = b.Class
		if not aClass then aClass = a.Obj.ClassName a.Class = aClass end
		if not bClass then bClass = b.Obj.ClassName b.Class = bClass end

		local aOrder = explorerOrders[aClass]
		local bOrder = explorerOrders[bClass]
		if not aOrder then aOrder = RMD.Classes[aClass] and tonumber(RMD.Classes[aClass].ExplorerOrder) or 9999 explorerOrders[aClass] = aOrder end
		if not bOrder then bOrder = RMD.Classes[bClass] and tonumber(RMD.Classes[bClass].ExplorerOrder) or 9999 explorerOrders[bClass] = bOrder end

		if aOrder ~= bOrder then
			return aOrder < bOrder
		else
			local aName,bName = tostring(a.Obj),tostring(b.Obj)
			if aName ~= bName then
				return aName < bName
			elseif aClass ~= bClass then
				return aClass < bClass
			else
				local aId = a.Id if not aId then aId = idCounter idCounter = (idCounter+0.001)%999999999 a.Id = aId end
				local bId = b.Id if not bId then bId = idCounter idCounter = (idCounter+0.001)%999999999 b.Id = bId end
				return aId < bId
			end
		end
	end

	Explorer.Update = function()
		table.clear(tree)
		local maxNameWidth,maxDepth,count = 0,1,1
		local nameCache = {}
		local font = Enum.Font.SourceSans
		local size = Vector2.new(math.huge,20)
		local useNameWidth = Settings.Explorer.UseNameWidth
		local tSort = table.sort
		local sortFunc = Explorer.NodeSorter
		local isSearching = (expanded == Explorer.SearchExpanded)
		local textServ = service.TextService
		local hidden = Explorer.Data().HiddenServices
		local gameNode = nodes[game]

		local function recur(root,depth)
			if depth > maxDepth then maxDepth = depth end
			depth = depth + 1
			if sortingEnabled and not root.Sorted then
				tSort(root,sortFunc)
				root.Sorted = true
			end
			for i = 1,#root do
				local n = root[i]

				if (isSearching and not searchResults[n]) or n.Del then continue end
				if root == gameNode and not isSearching and hidden[n.Obj.ClassName] then continue end

				if useNameWidth then
					local nameWidth = n.NameWidth
					if not nameWidth then
						local objName = tostring(n.Obj)
						nameWidth = nameCache[objName]
						if not nameWidth then
							nameWidth = getTextSize(textServ,objName,14,font,size).X
							nameCache[objName] = nameWidth
						end
						n.NameWidth = nameWidth
					end
					if nameWidth > maxNameWidth then
						maxNameWidth = nameWidth
					end
				end

				tree[count] = n
				count = count + 1
				if expanded[n] and #n > 0 then
					recur(n,depth)
				end
			end
		end

		recur(nodes[game],1)

		if env.getnilinstances then
			if not (isSearching and not searchResults[nilNode]) then
				tree[count] = nilNode
				count = count + 1
				if expanded[nilNode] then
					recur(nilNode,2)
				end
			end
		end

		Explorer.MaxNameWidth = maxNameWidth
		Explorer.MaxDepth = maxDepth
		Explorer.ViewWidth = useNameWidth and Explorer.EntryIndent*maxDepth + maxNameWidth + 26 or Explorer.EntryIndent*maxDepth + 226
		Explorer.UpdateView()
	end

	Explorer.StartDrag = function(offX,offY)
		if Explorer.Dragging then return end
		for i,v in next, selection.List do
			local Obj = v.Obj
			if Obj.Parent == game or Obj:IsA("Player") then
				return
			end
		end
		Explorer.Dragging = true

		local dragTree = treeFrame:Clone()
		dragTree:ClearAllChildren()

		for i,v in pairs(listEntries) do
			local node = tree[i + Explorer.Index]
			if node and selection.Map[node] then
				local clone = v:Clone()
				clone.Active = false
				clone.Indent.Expand.Visible = false
				clone.Parent = dragTree
			end
		end

		local newGui = Instance.new("ScreenGui")
		newGui.DisplayOrder = Main.DisplayOrders.Menu
		dragTree.Parent = newGui
		Lib.ShowGui(newGui)

		local dragOutline = create({
			{1,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="DragSelect",Size=UDim2.new(1,0,1,0),}},
			{2,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Name="Line",Parent={1},Size=UDim2.new(1,0,0,1),ZIndex=2,}},
			{3,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Name="Line",Parent={1},Position=UDim2.new(0,0,1,-1),Size=UDim2.new(1,0,0,1),ZIndex=2,}},
			{4,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Name="Line",Parent={1},Size=UDim2.new(0,1,1,0),ZIndex=2,}},
			{5,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Name="Line",Parent={1},Position=UDim2.new(1,-1,0,0),Size=UDim2.new(0,1,1,0),ZIndex=2,}},
		})
		dragOutline.Parent = treeFrame

		local mouse = Main.Mouse or service.Players.LocalPlayer:GetMouse()
		local function move()
			local posX = mouse.X - offX
			local posY = mouse.Y - offY
			dragTree.Position = UDim2.new(0,posX,0,posY)

			for i = 1,#listEntries do
				local entry = listEntries[i]
				if Lib.CheckMouseInGui(entry) then
					dragOutline.Position = UDim2.new(0,entry.Indent.Position.X.Offset-scrollH.Index,0,entry.Position.Y.Offset)
					dragOutline.Size = UDim2.new(0,entry.Size.X.Offset-entry.Indent.Position.X.Offset,0,Device.RowHeight)
					dragOutline.Visible = true
					return
				end
			end
			dragOutline.Visible = false
		end
		move()

		local input = service.UserInputService
		local mouseEvent,releaseEvent

		mouseEvent = input.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				move()
			end
		end)

		releaseEvent = input.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				releaseEvent:Disconnect()
				mouseEvent:Disconnect()
				newGui:Destroy()
				dragOutline:Destroy()
				Explorer.Dragging = false

				for i = 1,#listEntries do
					if Lib.CheckMouseInGui(listEntries[i]) then
						local node = tree[i + Explorer.Index]
						if node then
							if selection.Map[node] then return end
							local newPar = node.Obj
							local sList = selection.List
							local moved = {}
							for i = 1,#sList do
								local n = sList[i]
								local oldParent = n.Obj.Parent
								local ok = pcall(function() n.Obj.Parent = newPar end)
								if ok and oldParent ~= newPar then table.insert(moved, {n.Obj, oldParent, newPar}) end
							end
							Explorer.RecordMoves(moved)
							Explorer.ViewNode(sList[1])
						end
						break
					end
				end
			end
		end)
	end

	local seenKeys, seenCache, seenLoaded, seenSaving = {}, setmetatable({}, {__mode = "k"}), false, false
	local function seenKey(obj)
		return obj:GetFullName() .. "|" .. obj.ClassName
	end
	local function seenFile()
		return Lib.GameFolder(false) .. "/referencias.json"
	end
	Explorer.LoadSeen = function()
		seenKeys = {}
		table.clear(seenCache)
		seenLoaded = true
		pcall(function()
			if not env.isfile or not env.isfile(seenFile()) then return end
			local text = Lib.ReadFile(seenFile())
			if not text then return end
			local ok, data = pcall(service.HttpService.JSONDecode, service.HttpService, text)
			if ok and type(data) == "table" and type(data.Seen) == "table" then
				for key, time in pairs(data.Seen) do
					if type(key) == "string" and type(time) == "number" then seenKeys[key] = time end
				end
			end
		end)
	end
	Explorer.IsSeen = function(obj)
		local cached = seenCache[obj]
		if cached ~= nil then return cached end
		if not seenLoaded then Explorer.LoadSeen() end
		local ok, key = pcall(seenKey, obj)
		local result = ok and seenKeys[key] ~= nil
		seenCache[obj] = result
		return result
	end
	local function saveSeenSoon()
		if seenSaving or not env.writefile then return end
		seenSaving = true
		task.delay(2, function()
			seenSaving = false
			local count = 0
			for _ in pairs(seenKeys) do count += 1 end
			if count > 3000 then
				local list = {}
				for key, time in pairs(seenKeys) do list[#list + 1] = {key, time} end
				table.sort(list, function(a, b) return a[2] > b[2] end)
				seenKeys = {}
				table.clear(seenCache)
				for i = 1, 2500 do seenKeys[list[i][1]] = list[i][2] end
			end
			local folder = Lib.GameFolder(true)
			if not folder then return end
			local ok, encoded = pcall(service.HttpService.JSONEncode, service.HttpService, {Version = 1, PlaceId = game.PlaceId, Seen = seenKeys})
			if ok then pcall(env.writefile, folder .. "/referencias.json", encoded) end
		end)
	end
	Explorer.MarkSeen = function(obj, manual)
		if not manual and not Settings.Explorer.ShowSeen then return end
		if not seenLoaded then Explorer.LoadSeen() end
		local ok, key = pcall(seenKey, obj)
		if not ok then return end
		local isNew = seenKeys[key] == nil
		seenKeys[key] = os.time()
		seenCache[obj] = true
		if isNew then
			saveSeenSoon()
			task.defer(function() pcall(Explorer.PerformRefresh) end)
		end
	end
	Explorer.UnmarkSeen = function(obj)
		if not seenLoaded then Explorer.LoadSeen() end
		local ok, key = pcall(seenKey, obj)
		if not ok then return end
		seenKeys[key] = nil
		seenCache[obj] = false
		saveSeenSoon()
		task.defer(function() pcall(Explorer.PerformRefresh) end)
	end
	Explorer.ClearSeen = function()
		seenKeys = {}
		table.clear(seenCache)
		seenLoaded = true
		pcall(function()
			if env.writefile and env.isfile and env.isfile(seenFile()) then
				env.writefile(seenFile(), '{"Version":1,"Seen":{}}')
			end
		end)
		pcall(Explorer.PerformRefresh)
	end

	Explorer.NewListEntry = function(index)
		local newEntry = entryTemplate:Clone()
		newEntry.Position = UDim2.new(0,0,0,Device.RowHeight*(index-1))

		local rowCorner = Instance.new("UICorner")
		rowCorner.CornerRadius = UDim.new(0, 5)
		rowCorner.Parent = newEntry.Indent

		local isRenaming = false

		newEntry.InputBegan:Connect(function(input)
			local node = tree[index + Explorer.Index]
			if not node or selection.Map[node] or (input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch) then return end

			newEntry.Indent.BackgroundColor3 = Settings.Theme.Button
			newEntry.Indent.BorderSizePixel = 0
			newEntry.Indent.BackgroundTransparency = 0
		end)

		newEntry.InputEnded:Connect(function(input)
			local node = tree[index + Explorer.Index]
			if not node or selection.Map[node] or (input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch) then return end

			newEntry.Indent.BackgroundTransparency = 1
		end)

		newEntry.MouseButton1Down:Connect(function()

		end)

		newEntry.MouseButton1Up:Connect(function()

		end)

		newEntry.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local releaseEvent, mouseEvent

				local mouse = Main.Mouse or plr:GetMouse()
				local startX, startY

				if input.UserInputType == Enum.UserInputType.Touch then
					startX = input.Position.X
					startY = input.Position.Y
				else
					startX = mouse.X
					startY = mouse.Y
				end

				local listOffsetX = startX - treeFrame.AbsolutePosition.X
				local listOffsetY = startY - treeFrame.AbsolutePosition.Y

				local isTouch = input.UserInputType == Enum.UserInputType.Touch
				local ownsList = isTouch and Lib.ClaimGesture("list")
				local startIndex, startHIndex = scrollV.Index, scrollH.Index
				local scrolling = false

				releaseEvent = Resources.Connect(service.UserInputService.InputEnded, function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						releaseEvent:Disconnect()
						mouseEvent:Disconnect()
						Explorer.TouchScrolling = false
					end
				end)

				mouseEvent = Resources.Connect(service.UserInputService.InputChanged, function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						local currentX, currentY

						if input.UserInputType == Enum.UserInputType.Touch then
							currentX = input.Position.X
							currentY = input.Position.Y
						else
							currentX = mouse.X
							currentY = mouse.Y
						end

						local deltaX = currentX - startX
						local deltaY = currentY - startY
						local dist = math.sqrt(deltaX^2 + deltaY^2)

						if isTouch then
							if dist > 10 and ownsList then scrolling = true Explorer.TouchScrolling = true end
							if scrolling then
								isRenaming = false
								scrollV:ScrollTo(startIndex - math.floor(deltaY / Device.RowHeight + 0.5))
								scrollH:ScrollTo(startHIndex - math.floor(deltaX))
							end
						elseif dist > 5 then
							releaseEvent:Disconnect()
							mouseEvent:Disconnect()
							isRenaming = false
							Explorer.StartDrag(listOffsetX, listOffsetY)
						end
					end
				end)
			end
		end)

		newEntry.MouseButton2Down:Connect(function()

		end)

		newEntry.Indent.Expand.InputBegan:Connect(function(input)
			local node = tree[index + Explorer.Index]
			if not node or (input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch) then return end

			if input.UserInputType == Enum.UserInputType.Touch then
				Explorer.MiscIcons:DisplayByKey(newEntry.Indent.Expand.Icon, expanded[node] and "Collapse_Over" or "Expand_Over")
			elseif input.UserInputType == Enum.UserInputType.MouseMovement then
				Explorer.MiscIcons:DisplayByKey(newEntry.Indent.Expand.Icon, expanded[node] and "Collapse_Over" or "Expand_Over")
			end
		end)

		newEntry.Indent.Expand.InputEnded:Connect(function(input)
			local node = tree[index + Explorer.Index]
			if not node or (input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch) then return end

			if input.UserInputType == Enum.UserInputType.Touch then
				Explorer.MiscIcons:DisplayByKey(newEntry.Indent.Expand.Icon, expanded[node] and "Collapse" or "Expand")
			elseif input.UserInputType == Enum.UserInputType.MouseMovement then
				Explorer.MiscIcons:DisplayByKey(newEntry.Indent.Expand.Icon, expanded[node] and "Collapse" or "Expand")
			end
		end)

		newEntry.Indent.Expand.MouseButton1Down:Connect(function()
			local node = tree[index + Explorer.Index]
			if not node or #node == 0 then return end

			expanded[node] = not expanded[node]
			Explorer.Update()
			Explorer.Refresh()
		end)

		newEntry.Parent = treeFrame
		return newEntry
	end

	Explorer.Refresh = function()
		local maxNodes = math.max(math.ceil((treeFrame.AbsoluteSize.Y) / Device.RowHeight), 0)	
		local renameNodeVisible = false
		local isa = game.IsA

		for i = 1,maxNodes do
			local entry = listEntries[i]
			if not listEntries[i] then entry = Explorer.NewListEntry(i) listEntries[i] = entry Explorer.ClickSystem:Add(entry) end

			local node = tree[i + Explorer.Index]
			if node then
				local obj = node.Obj
				local depth = Explorer.EntryIndent*Explorer.NodeDepth(node)

				entry.Visible = true
				entry.Position = UDim2.new(0,-scrollH.Index,0,Device.RowHeight*(i-1))
				entry.Size = UDim2.new(0,Explorer.ViewWidth,0,Device.RowHeight)
				entry.Indent.EntryName.Text = tostring(node.Obj)
				entry.Indent.Position = UDim2.new(0,depth,0,0)
				entry.Indent.Size = UDim2.new(1,-depth,1,0)

				entry.Indent.EntryName.TextTruncate = (Settings.Explorer.UseNameWidth and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd)

				Explorer.MiscIcons:DisplayExplorerIcons(entry.Indent.Icon, obj.ClassName)

				local seenMark = entry.Indent:FindFirstChild("Seen")
				local seenNow = Settings.Explorer.ShowSeen and isa(obj, "LuaSourceContainer") and Explorer.IsSeen(obj)
				if seenNow then
					if not seenMark then
						seenMark = Instance.new("Frame")
						seenMark.Name = "Seen"
						seenMark.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
						seenMark.BorderSizePixel = 0
						seenMark.AnchorPoint = Vector2.new(0.5, 0.5)
						seenMark.Position = UDim2.new(0, 19, 0.5, -6)
						seenMark.Size = UDim2.fromOffset(9, 9)
						seenMark.ZIndex = 4
						local corner = Instance.new("UICorner")
						corner.CornerRadius = UDim.new(1, 0)
						corner.Parent = seenMark
						local ring = Instance.new("UIStroke")
						ring.Color = Color3.fromRGB(255, 255, 255)
						ring.Thickness = 1.5
						ring.Parent = seenMark
						seenMark.Parent = entry.Indent
					end
					seenMark.Visible = true
				elseif seenMark then
					seenMark.Visible = false
				end
				entry.Indent.EntryName.TextColor3 = (seenNow and not selection.Map[node]) and Color3.fromRGB(0, 190, 255) or Settings.Theme.Text

				if selection.Map[node] then
					entry.Indent.BackgroundColor3 = Settings.Theme.ListSelection
					entry.Indent.BorderSizePixel = 0
					entry.Indent.BackgroundTransparency = 0
				else
					if Lib.CheckMouseInGui(entry) then
						entry.Indent.BackgroundColor3 = Settings.Theme.Button
					else
						entry.Indent.BackgroundTransparency = 1
					end
				end

				if node == renamingNode then
					renameNodeVisible = true
					renameBox.Position = UDim2.new(0,depth+25-scrollH.Index,0,entry.Position.Y.Offset+math.floor((Device.RowHeight-16)/2))
					renameBox.Visible = true
				end

				if #node > 0 and expanded[node] ~= 0 then
					if Lib.CheckMouseInGui(entry.Indent.Expand) then
						Explorer.MiscIcons:DisplayByKey(entry.Indent.Expand.Icon, expanded[node] and "Collapse_Over" or "Expand_Over")
					else
						Explorer.MiscIcons:DisplayByKey(entry.Indent.Expand.Icon, expanded[node] and "Collapse" or "Expand")
					end
					entry.Indent.Expand.Visible = true
				else
					entry.Indent.Expand.Visible = false
				end
			else
				entry.Visible = false
			end
		end

		if not renameNodeVisible then
			renameBox.Visible = false
		end

		for i = maxNodes+1, #listEntries do
			Explorer.ClickSystem:Remove(listEntries[i])
			listEntries[i]:Destroy()
			listEntries[i] = nil
		end
	end

	Explorer.PerformUpdate = function(instant)
		updateDebounce = true
		Lib.FastWait(not instant and 0.1)
		if not updateDebounce then return end
		updateDebounce = false
		if not Explorer.Window:IsVisible() then return end
		Explorer.Update()
		Explorer.Refresh()
	end

	Explorer.ForceUpdate = function(norefresh)
		updateDebounce = false
		Explorer.Update()
		if not norefresh then Explorer.Refresh() end
	end

	Explorer.PerformRefresh = function()
		refreshDebounce = true
		Lib.FastWait(0.1)
		refreshDebounce = false
		if updateDebounce or not Explorer.Window:IsVisible() then return end
		Explorer.Refresh()
	end

	Explorer.IsNodeVisible = function(node)
		if not node then return end

		local curNode = node.Parent
		while curNode do
			if not expanded[curNode] then return false end
			curNode = curNode.Parent
		end
		return true
	end

	Explorer.NodeDepth = function(node)
		local depth = 0

		if node == nilNode then
			return 1
		end

		local curNode = node.Parent
		while curNode do
			if curNode == nilNode then depth = depth + 1 end
			curNode = curNode.Parent
			depth = depth + 1
		end
		return depth
	end

	Explorer.SetupConnections = function()
		if descendantAddedCon then descendantAddedCon:Disconnect() end
		if descendantRemovingCon then descendantRemovingCon:Disconnect() end
		if itemChangedCon then itemChangedCon:Disconnect() end

		if Main.Elevated then
			descendantAddedCon = Resources.Connect(game.DescendantAdded, addObject)
			descendantRemovingCon = Resources.Connect(game.DescendantRemoving, removeObject)
		else
			descendantAddedCon = Resources.Connect(game.DescendantAdded, function(obj) pcall(addObject,obj) end)
			descendantRemovingCon = Resources.Connect(game.DescendantRemoving, function(obj) pcall(removeObject,obj) end)
		end

		local useNameWidth = Settings.Explorer.UseNameWidth
		itemChangedCon = Resources.Connect(game.ItemChanged, function(obj,prop)
			if prop == "Parent" then
				if nodes[obj] then moveObject(obj) end
			elseif useNameWidth and prop == "Name" then
				local node = nodes[obj]
				if node then node.NameWidth = nil end
			end
		end)
	end

	Explorer.ViewNode = function(node)
		if not node then return end

		local top = node
		while top.Parent and top.Parent ~= nodes[game] do top = top.Parent end
		if top.Parent then Explorer.Data().HiddenServices[top.Obj.ClassName] = nil end

		Explorer.MakeNodeVisible(node)
		Explorer.ForceUpdate(true)
		local visibleSpace = scrollV.VisibleSpace

		for i,v in next,tree do
			if v == node then
				local relative = i - 1
				if Explorer.Index > relative then
					scrollV.Index = relative
				elseif Explorer.Index + visibleSpace - 1 <= relative then
					scrollV.Index = relative - visibleSpace + 2
				end
			end
		end

		scrollV:Update() Explorer.Index = scrollV.Index
		Explorer.Refresh()
	end

	Explorer.MakeNodeVisible = function(node,expandRoot)
		if not node then return end

		local hasExpanded = false

		if expandRoot and not expanded[node] then
			expanded[node] = true
			hasExpanded = true
		end

		local currentNode = node.Parent
		while currentNode do
			hasExpanded = true
			expanded[currentNode] = true
			currentNode = currentNode.Parent
		end

		if hasExpanded and not updateDebounce then
			coroutine.wrap(Explorer.PerformUpdate)(true)
		end
	end

	Explorer.ShowRightClick = function(MousePos, classic)
		if Device.IsTouch and not classic then
			return Explorer.ShowQuickActions(MousePos or Main.Mouse)
		end
		local Mouse = MousePos or Main.Mouse
		local context = Explorer.RightClickContext
		local absoluteSize = context.Gui.AbsoluteSize
		context.MaxHeight = (absoluteSize.Y <= 600 and (absoluteSize.Y - 40)) or nil
		context:Clear()

		local sList = selection.List
		local sMap = selection.Map
		local emptyClipboard = #clipboard == 0
		local presentClasses = {}
		local apiClasses = API.Classes

		for i = 1, #sList do
			local node = sList[i]
			local class = node.Class
			local obj = node.Obj

			if not presentClasses.isViableDecompileScript then
				presentClasses.isViableDecompileScript = env.isViableDecompileScript(obj)
			end
			if not class then
				class = obj.ClassName
				node.Class = class
			end

			local curClass = apiClasses[class]
			while curClass and not presentClasses[curClass.Name] do
				presentClasses[curClass.Name] = true
				curClass = curClass.Superclass
			end
		end

		context:AddRegistered("CUT")
		context:AddRegistered("COPY")
		context:AddRegistered("PASTE", emptyClipboard)
		context:AddRegistered("DUPLICATE")
		context:AddRegistered("DELETE")
		context:AddRegistered("DELETE_CHILDREN", #sList ~= 1)
		context:AddRegistered("RENAME", #sList ~= 1)

		context:AddDivider()
		context:AddRegistered("GROUP")
		context:AddRegistered("UNGROUP")
		context:AddRegistered("SELECT_CHILDREN")
		context:AddRegistered("JUMP_TO_PARENT")
		context:AddRegistered("EXPAND_ALL")
		context:AddRegistered("COLLAPSE_ALL")

		context:AddDivider()

		if expanded == Explorer.SearchExpanded then context:AddRegistered("CLEAR_SEARCH_AND_JUMP_TO") end
		if env.setclipboard then context:AddRegistered("COPY_PATH") end
		context:AddRegistered("INSERT_OBJECT")
		context:AddRegistered("SAVE_INST")
		context:AddRegistered("COPY_API_PAGE")

		context:QueueDivider()

		if presentClasses["BasePart"] or presentClasses["Model"] then
			context:AddRegistered("TELEPORT_TO")
			context:AddRegistered("VIEW_OBJECT")
			context:AddRegistered("3DVIEW_MODEL")
		elseif presentClasses["Player"] or presentClasses["Folder"] or presentClasses["Tool"] or presentClasses["Accessory"] then
			context:AddRegistered("3DVIEW_MODEL")
		end
		if presentClasses["Tween"] then context:AddRegistered("PLAY_TWEEN") end
		if presentClasses["Animation"] then
			context:AddRegistered("LOAD_ANIMATION")
			context:AddRegistered("STOP_ANIMATION")
		end

		if presentClasses["TouchTransmitter"] then context:AddRegistered("FIRE_TOUCHTRANSMITTER", firetouchinterest == nil) end
		if presentClasses["ClickDetector"] then context:AddRegistered("FIRE_CLICKDETECTOR", fireclickdetector == nil) end
		if presentClasses["ProximityPrompt"] then context:AddRegistered("FIRE_PROXIMITYPROMPT", fireproximityprompt == nil) end
		
		
		if presentClasses["RemoteEvent"] or presentClasses["RemoteFunction"] or presentClasses["UnreliableRemoteEvent"]
			or presentClasses["BindableEvent"] or presentClasses["BindableFunction"] then
			local unsupported = env.hookmetamethod == nil or getnamecallmethod == nil
			context:AddRegistered("BLOCK_REMOTE", unsupported)
			context:AddRegistered("UNBLOCK_REMOTE", unsupported)
		end
		
		
		
		if presentClasses["Player"] then context:AddRegistered("SELECT_CHARACTER")context:AddRegistered("VIEW_PLAYER") end
		if presentClasses["Players"] then
			context:AddRegistered("SELECT_LOCAL_PLAYER")
			context:AddRegistered("SELECT_ALL_CHARACTERS")
		end

		if presentClasses["LuaSourceContainer"] then
			local viable = presentClasses.isViableDecompileScript
			local function why(otherReason)
				local text = not viable and "Este script corre en el servidor; tu cliente no puede leerlo." or otherReason
				return function() Main.Notify(text) end
			end
			context:AddRegistered("VIEW_SCRIPT", not viable or not env.isdecompile, why("Tu ejecutor no permite descompilar."))
			context:AddRegistered("DUMP_FUNCTIONS", not viable or env.getupvalues == nil or env.getconstants == nil, why("Tu ejecutor no permite listar funciones."))
			context:AddRegistered("SAVE_SCRIPT", not viable or not env.isdecompile or env.writefile == nil, why(env.writefile == nil and "Tu ejecutor no permite guardar archivos." or "Tu ejecutor no permite descompilar."))
			local anySeen, anyUnseen = false, false
			for _, node in ipairs(selection.List) do
				if node.Obj:IsA("LuaSourceContainer") then
					if Explorer.IsSeen(node.Obj) then anySeen = true else anyUnseen = true end
				end
			end
			if anyUnseen then context:AddRegistered("MARK_SEEN") end
			if anySeen then context:AddRegistered("UNMARK_SEEN") end
			context:AddRegistered("SAVE_BYTECODE", not viable or env.getscriptbytecode == nil or env.writefile == nil, why(env.writefile == nil and "Tu ejecutor no permite guardar archivos." or "Tu ejecutor no entrega el bytecode del script."))

		end

		if sMap[nilNode] then
			context:AddRegistered("REFRESH_NIL")
			context:AddRegistered("HIDE_NIL")
		end

		Explorer.LastRightClickX, Explorer.LastRightClickY = Mouse.X, Mouse.Y
		context:Show(Mouse.X, Mouse.Y)
	end

	Explorer.InitRightClick = function()
		local context = Lib.ContextMenu.new()

		context:Register("CUT",{Name = "Cortar", IconMap = Explorer.MiscIcons, Icon = "Cut", DisabledIcon = "Cut_Disabled", Shortcut = "Ctrl+X", OnClick = function()
			local clone = game.Clone
			local sList,newClipboard,moves = Explorer.TopSelection(),{},{}
			local failed = 0
			for i = 1,#sList do
				local inst = sList[i]
				local s,cloned = pcall(clone,inst)
				if s and cloned and Explorer.MoveInstance(moves,inst,nil) then
					newClipboard[#newClipboard+1] = cloned
				else
					failed = failed + 1
				end
			end
			if #newClipboard > 0 then
				clipboard = newClipboard
				selection:Clear()
			end
			Explorer.RecordMoves(moves)
			if failed > 0 then Main.Notify("No se pudo cortar " .. failed .. " objeto(s). No se borraron.", "error") end
		end})

		context:Register("COPY",{Name = "Copiar", IconMap = Explorer.MiscIcons, Icon = "Copy", DisabledIcon = "Copy_Disabled", Shortcut = "Ctrl+C", OnClick = function()
			local clone = game.Clone
			local sList,newClipboard = selection.List,{}
			local count = 1
			for i = 1,#sList do
				local inst = sList[i].Obj
				local s,cloned = pcall(clone,inst)
				if s and cloned then
					newClipboard[count] = cloned
					count = count + 1
				end
			end
			clipboard = newClipboard
		end})

		context:Register("PASTE",{Name = "Pegar dentro", IconMap = Explorer.MiscIcons, Icon = "Paste", DisabledIcon = "Paste_Disabled", Shortcut = "Ctrl+Shift+V", OnClick = function()
			local sList = selection.List
			local newSelection,moves = {},{}
			local failed = 0
			for i = 1,#sList do
				local node = sList[i]
				local inst = node.Obj
				Explorer.MakeNodeVisible(node,true)
				for c = 1,#clipboard do
					local ok,cloned = pcall(game.Clone,clipboard[c])
					if ok and cloned and Explorer.MoveInstance(moves,cloned,inst) then
						local clonedNode = nodes[cloned]
						if clonedNode then newSelection[#newSelection+1] = clonedNode end
					else
						failed = failed + 1
					end
				end
			end
			Explorer.RecordMoves(moves)
			selection:SetTable(newSelection)

			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			end
			if failed > 0 then Main.Notify("No se pudo pegar " .. failed .. " objeto(s).", "error") end
		end})

		context:Register("DUPLICATE",{Name = "Duplicar", IconMap = Explorer.MiscIcons, Icon = "Copy", DisabledIcon = "Copy_Disabled", Shortcut = "Ctrl+D", OnClick = function()
			local sList = Explorer.TopSelection()
			local newSelection,moves = {},{}
			local failed = 0
			for i = 1,#sList do
				local inst = sList[i]
				local node = nodes[inst]
				local instPar = inst.Parent
				if node then Explorer.MakeNodeVisible(node) end
				local ok,cloned = pcall(game.Clone,inst)
				if ok and cloned and instPar and Explorer.MoveInstance(moves,cloned,instPar) then
					local clonedNode = nodes[cloned]
					if clonedNode then newSelection[#newSelection+1] = clonedNode end
				else
					failed = failed + 1
				end
			end
			Explorer.RecordMoves(moves)

			selection:SetTable(newSelection)
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			end
			if failed > 0 then Main.Notify("No se pudo duplicar " .. failed .. " objeto(s).", "error") end
		end})

		context:Register("DELETE",{Name = "Borrar", IconMap = Explorer.MiscIcons, Icon = "Delete", DisabledIcon = "Delete_Disabled", Shortcut = "Del", OnClick = function()
			local moves = {}
			for _, obj in ipairs(Explorer.TopSelection()) do
				Explorer.MoveInstance(moves, obj, nil)
			end
			selection:Clear()
			Explorer.RecordMoves(moves)
		end})

		context:Register("DELETE_CHILDREN",{Name = "Borrar hijos", IconMap = Explorer.MiscIcons, Icon = "Delete", DisabledIcon = "Delete_Disabled", Shortcut = "Shift+Del", OnClick = function()
			local sList = selection.List
			local moves = {}
			for i = 1,#sList do
				local ok,children = pcall(game.GetChildren,sList[i].Obj)
				if ok then
					for _,child in ipairs(children) do
						Explorer.MoveInstance(moves,child,nil)
					end
				end
			end
			Explorer.RecordMoves(moves)
			selection:Clear()
		end})
		context:Register("RENAME",{Name = "Renombrar", IconMap = Explorer.MiscIcons, Icon = "Rename", DisabledIcon = "Rename_Disabled", Shortcut = "F2", OnClick = function()
			local sList = selection.List
			if sList[1] then
				Explorer.SetRenamingNode(sList[1])
			end
		end})

		context:Register("GROUP",{Name = "Agrupar", IconMap = Explorer.MiscIcons, Icon = "Group", DisabledIcon = "Group_Disabled", Shortcut = "Ctrl+G", OnClick = function()
			local objects = Explorer.TopSelection()
			if #objects == 0 then return end

			local model = Instance.new("Model")
			local moves = {}
			if not Explorer.MoveInstance(moves,model,objects[#objects].Parent) then
				Main.Notify("No se pudo crear el grupo en este lugar.", "error")
				return
			end
			local failed = 0
			for i = 1,#objects do
				if not Explorer.MoveInstance(moves,objects[i],model) then failed += 1 end
			end

			if failed > 0 then
				Explorer.RestoreParents(moves, #moves, 1, -1, 2)
				pcall(function() model:Destroy() end)
				Main.Notify("No se pudo agrupar: " .. failed .. " objeto(s) no se pueden mover. No se hizo ning\u{00fa}n cambio.", "error")
				return
			end
			Explorer.RecordMoves(moves)

			if nodes[model] then
				selection:Set(nodes[model])
				Explorer.ViewNode(nodes[model])
			end
		end})

		context:Register("UNGROUP",{Name = "Desagrupar", IconMap = Explorer.MiscIcons, Icon = "Ungroup", DisabledIcon = "Ungroup_Disabled", Shortcut = "Ctrl+U", OnClick = function()
			local models,moved,moves,primaries = {},{},{},{}
			local kept = 0

			for _,v in ipairs(selection.List) do
				if v.Obj:IsA("Model") and v.Obj.Parent then models[#models+1] = v.Obj end
			end

			for _,model in ipairs(models) do
				local par = model.Parent
				if par then
					primaries[model] = model.PrimaryPart
					for _,child in ipairs(model:GetChildren()) do
						if Explorer.MoveInstance(moves,child,par) then moved[#moved+1] = child end
					end
					if #model:GetChildren() > 0 or not Explorer.MoveInstance(moves,model,nil) then
						kept = kept + 1
					end
				end
			end
			Explorer.RecordMoves(moves,function()
				for model,part in pairs(primaries) do pcall(function() model.PrimaryPart = part end) end
			end)

			local newSelection = {}
			for _,child in ipairs(moved) do
				if nodes[child] then newSelection[#newSelection+1] = nodes[child] end
			end
			selection:SetTable(newSelection)
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			end
			if kept > 0 then Main.Notify("Algunos grupos se conservaron porque no se pudo sacar todo.") end
		end})

		context:Register("SELECT_CHILDREN",{Name = "Seleccionar hijos", IconMap = Explorer.MiscIcons, Icon = "SelectChildren", DisabledIcon = "SelectChildren_Disabled", OnClick = function()
			local newSelection = {}
			local count = 1
			local sList = selection.List

			for i = 1,#sList do
				local node = sList[i]
				for ind = 1,#node do
					local cNode = node[ind]
					if ind == 1 then Explorer.MakeNodeVisible(cNode) end

					newSelection[count] = cNode
					count = count + 1
				end
			end

			selection:SetTable(newSelection)
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			else
				Explorer.Refresh()
			end
		end})

		context:Register("JUMP_TO_PARENT",{Name = "Ir al padre", IconMap = Explorer.MiscIcons, Icon = "JumpToParent", OnClick = function()
			local newSelection = {}
			local count = 1
			local sList = selection.List

			for i = 1,#sList do
				local node = sList[i]
				if node.Parent then
					newSelection[count] = node.Parent
					count = count + 1
				end
			end

			selection:SetTable(newSelection)
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			else
				Explorer.Refresh()
			end
		end})

		context:Register("TELEPORT_TO",{Name = "Teletransportarse", IconMap = Explorer.MiscIcons, Icon = "TeleportTo", OnClick = function()
			local sList = selection.List
			local plrRP = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")

			if not plrRP then return end

			for _,node in next, sList do
				local Obj = node.Obj

				if Obj:IsA("BasePart") then
					if Obj.CanCollide then
						plr.Character:MoveTo(Obj.Position)
					else
						plrRP.CFrame = CFrame.new(Obj.Position + Settings.Explorer.TeleportToOffset)
					end
					break
				elseif Obj:IsA("Model") then
					if Obj.PrimaryPart then
						if Obj.PrimaryPart.CanCollide then
							plr.Character:MoveTo(Obj.PrimaryPart.Position)
						else
							plrRP.CFrame = CFrame.new(Obj.PrimaryPart.Position + Settings.Explorer.TeleportToOffset)
						end
						break
					else
						local part = Obj:FindFirstChildWhichIsA("BasePart", true)
						if part and nodes[part] then
							if part.CanCollide then
								plr.Character:MoveTo(part.Position)
							else
								plrRP.CFrame = CFrame.new(part.Position + Settings.Explorer.TeleportToOffset)
							end
							break
						elseif Obj.WorldPivot then
							plrRP.CFrame = Obj.WorldPivot
						end
					end
				end
			end
		end})

		context:Register("PLAY_TWEEN",{Name = "Reproducir Tween", IconMap = Explorer.MiscIcons, Icon = "Play", OnClick = function()
			local sList = selection.List

			for i = 1, #sList do
				local node = sList[i]
				local Obj = node.Obj

				if Obj:IsA("Tween") then Obj:Play() end
			end
		end})

		local OldAnimation
		context:Register("LOAD_ANIMATION",{Name = "Cargar animación", IconMap = Explorer.MiscIcons, Icon = "Play", OnClick = function()
			local sList = selection.List

			local Humanoid = plr.Character and plr.Character:FindFirstChild("Humanoid")
			if not Humanoid then return end

			for i = 1, #sList do
				local node = sList[i]
				local Obj = node.Obj

				if Obj:IsA("Animation") then
					if OldAnimation then OldAnimation:Stop() end
					local animator = Humanoid:FindFirstChildOfClass("Animator")
					if not animator then
						animator = Instance.new("Animator")
						animator.Parent = Humanoid
					end
					OldAnimation = animator:LoadAnimation(Obj)
					OldAnimation:Play()
					break
				end
			end
		end})

		context:Register("STOP_ANIMATION",{Name = "Detener animación", IconMap = Explorer.MiscIcons, Icon = "Pause", OnClick = function()
			local sList = selection.List

			local Humanoid = plr.Character and plr.Character:FindFirstChild("Humanoid")
			if not Humanoid then return end

			for i = 1, #sList do
				local node = sList[i]
				local Obj = node.Obj

				if Obj:IsA("Animation") then
					if OldAnimation then OldAnimation:Stop() OldAnimation = nil end
					break
				end
			end
		end})

		context:Register("EXPAND_ALL",{Name = "Expandir todo", OnClick = function()
			Explorer.ExpandToken = (Explorer.ExpandToken or 0) + 1
			local token = Explorer.ExpandToken
			local target = expanded
			local queue = {}
			for i,node in ipairs(selection.List) do queue[i] = node end

			task.spawn(function()
				local i = 1
				while i <= #queue do
					local node = queue[i]
					if not node.Del then
						target[node] = true
						for c = 1,#node do
							if #node[c] > 0 then queue[#queue+1] = node[c] end
						end
					end
					if i % 300 == 0 then
						if i == 300 then Main.Notify("Expandiendo por bloques… «Collapse All» lo detiene.", "info") end
						if i % 3000 == 0 then Explorer.ForceUpdate() end
						task.wait()
						if token ~= Explorer.ExpandToken then return end
					end
					i += 1
				end
				Explorer.ForceUpdate()
			end)
		end})

		context:Register("COLLAPSE_ALL",{Name = "Contraer todo", OnClick = function()
			Explorer.ExpandToken = (Explorer.ExpandToken or 0) + 1
			local sList = selection.List

			local function expand(node)
				expanded[node] = nil
				for i = 1,#node do
					if #node[i] > 0 then
						expand(node[i])
					end
				end
			end

			for i = 1,#sList do
				expand(sList[i])
			end

			Explorer.ForceUpdate()
		end})

		context:Register("CLEAR_SEARCH_AND_JUMP_TO",{Name = "Borrar búsqueda e ir al objeto", OnClick = function()
			local newSelection = {}
			local count = 1
			local sList = selection.List

			for i = 1,#sList do
				newSelection[count] = sList[i]
				count = count + 1
			end

			selection:SetTable(newSelection)
			Explorer.ClearSearch()
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			end
		end})

		local clth = function(str)
			if str:sub(1, 28) == "game:GetService(\"Workspace\")" then str = str:gsub("game:GetService%(\"Workspace\"%)", "workspace", 1) end
			if str:sub(1, 27 + #plr.Name) == "game:GetService(\"Players\")." .. plr.Name then str = str:gsub("game:GetService%(\"Players\"%)." .. plr.Name, "game:GetService(\"Players\").LocalPlayer", 1) end
			return str
		end

		context:Register("COPY_PATH",{Name = "Copiar ruta", IconMap = Explorer.LegacyClassIcons, Icon = 50, OnClick = function()
			local sList = selection.List
			if #sList == 1 then
				env.setclipboard(clth(Explorer.GetInstancePath(sList[1].Obj)))
			elseif #sList > 1 then
				local resList = {"{"}
				local count = 2
				for i = 1,#sList do
					local path = "\t"..clth(Explorer.GetInstancePath(sList[i].Obj))..","
					if #path > 0 then
						resList[count] = path
						count = count+1
					end
				end
				resList[count] = "}"
				env.setclipboard(table.concat(resList,"\n"))
			end
		end})

		context:Register("INSERT_OBJECT",{Name = "Insertar objeto", IconMap = Explorer.MiscIcons, Icon = "InsertObject", OnClick = function()
			local mouse = Main.Mouse
			local x,y = Explorer.LastRightClickX or mouse.X, Explorer.LastRightClickY or mouse.Y
			Explorer.InsertObjectContext:Show(x,y)
		end})


		context:Register("SAVE_INST",{Name = "Guardar en archivo", IconMap = Explorer.MiscIcons, Icon = "Save", OnClick = function()
			local sList = selection.List
			if #sList == 1 then
				Lib.SaveAsPrompt("Place_"..game.PlaceId.."_"..sList[1].Obj.ClassName.."_"..sList[1].Obj.Name.."_"..os.time(), function(filename)
					Main.Notify("Guardando… puede tardar.", "info")
					env.saveinstance(sList[1].Obj, filename, Apps.SaveInstance.BuildArgs({RemovePlayerCharacters = false}))
					Main.Notify("Guardado: " .. filename, "ok")
				end)
			elseif #sList > 1 then
				Main.Notify("Guardando " .. #sList .. " objetos, uno por archivo…", "info")
				task.spawn(function()
					local saved, failed = 0, 0
					for i = 1,#sList do
						local obj = sList[i].Obj
						local filename = ("Place_%s_%s_%s_%d"):format(game.PlaceId, obj.ClassName, obj.Name, os.time() + i)
						local ok = pcall(env.saveinstance, obj, filename, Apps.SaveInstance.BuildArgs({RemovePlayerCharacters = false}))
						if ok then saved += 1 else failed += 1 end
					end
					Main.Notify("Guardados " .. saved .. " objetos" .. (failed > 0 and (", " .. failed .. " fallaron.") or "."), failed > 0 and "error" or "ok")
				end)
			end
		end})

		local ClassFire = {
			RemoteEvent = "FireServer",
			RemoteFunction = "InvokeServer",
			UnreliableRemoteEvent = "FireServer",

			BindableEvent = "Fire",
			BindableFunction = "Invoke",
		}
		context:Register("BLOCK_REMOTE",{Name = "Bloquear disparos", IconMap = Explorer.MiscIcons, Icon = "Delete", DisabledIcon = "Empty", OnClick = function()
			if not installBlockHook() then
				Main.Notify("Tu ejecutor no permiti\u{00f3} instalar el bloqueo.", "error")
				return
			end
			for _, list in selection.List do
				local obj = list.Obj
				local method = ClassFire[obj.ClassName]
				if method and not remote_blocklist[obj] then
					remote_blocklist[obj] = method
					if Settings.RemoteBlockWriteAttribute then
						obj:SetAttribute("IsBlocked", true)
					end
				end
			end
		end})
		
		context:Register("UNBLOCK_REMOTE",{Name = "Desbloquear", IconMap = Explorer.MiscIcons, Icon = "Play", DisabledIcon = "Empty", OnClick = function()
			local sList = selection.List
			for i, list in sList do
				local obj = list.Obj
				if remote_blocklist[obj] then
					remote_blocklist[obj] = nil
					if Settings.RemoteBlockWriteAttribute then
						list.Obj:SetAttribute("IsBlocked", false)
					end
				end
			end
		end})

		context:Register("COPY_API_PAGE",{Name = "Copiar enlace de la API", IconMap = Explorer.MiscIcons, Icon = "Reference", OnClick = function()
			local sList = selection.List
			if #sList == 1 then
				env.setclipboard(
					"https://create.roblox.com/docs/reference/engine/classes/"..sList[1].Obj.ClassName
				)
			end
		end})

		context:Register("3DVIEW_MODEL",{Name = "Ver en el visor 3D", IconMap = Explorer.LegacyClassIcons, Icon = 54, OnClick = function()
			local sList = selection.List
			local isa = game.IsA
			
			if #sList == 1 then
				ModelViewer.ViewModel(sList[1].Obj)
			end
		end})
		
		context:Register("VIEW_OBJECT",{Name = "Ver objeto (clic derecho para reiniciar)", IconMap = Explorer.LegacyClassIcons, Icon = 5, OnClick = function()
			local sList = selection.List
			local isa = game.IsA

			for i = 1,#sList do
				local node = sList[i]

				if isa(node.Obj,"BasePart") or isa(node.Obj,"Model") then
					workspace.CurrentCamera.CameraSubject = node.Obj
					break
				end
			end
		end, OnRightClick = function()
			workspace.CurrentCamera.CameraSubject = plr.Character
		end})

		context:Register("MARK_SEEN",{Name = "Marcar como visto", IconMap = Explorer.MiscIcons, Icon = "Reference", DisabledIcon = "Empty", OnClick = function()
			local count = 0
			for _, node in ipairs(selection.List) do
				if node.Obj:IsA("LuaSourceContainer") and not Explorer.IsSeen(node.Obj) then
					Explorer.MarkSeen(node.Obj, true)
					count += 1
				end
			end
			if count > 0 then
				Main.Notify(count == 1 and "Marcado como visto." or ("Marcados como vistos: " .. count .. "."), "ok")
				if not Settings.Explorer.ShowSeen then Main.Notify("Las marcas están ocultas. Actívalas en Ajustes, Explorer.") end
			end
		end})
		context:Register("UNMARK_SEEN",{Name = "Quitar la marca de visto", IconMap = Explorer.MiscIcons, Icon = "Delete", DisabledIcon = "Empty", OnClick = function()
			local count = 0
			for _, node in ipairs(selection.List) do
				if node.Obj:IsA("LuaSourceContainer") and Explorer.IsSeen(node.Obj) then
					Explorer.UnmarkSeen(node.Obj)
					count += 1
				end
			end
			if count > 0 then Main.Notify(count == 1 and "Se quitó la marca." or ("Se quitaron " .. count .. " marcas."), "ok") end
		end})
		context:Register("DUMP_FUNCTIONS",{Name = "Listar funciones", IconMap = Explorer.MiscIcons, Icon = "SelectChildren", DisabledIcon = "Empty", OnClick = function()
			local scr = selection.List[1] and selection.List[1].Obj
			if scr then ScriptViewer.DumpFunctions(scr) end
		end})

		context:Register("FIRE_TOUCHTRANSMITTER",{Name = "Activar TouchTransmitter", OnClick = function()
			local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			if not hrp then return end
			for _, v in ipairs(selection.List) do if v.Obj and v.Obj:IsA("TouchTransmitter") then
				local part = v.Obj.Parent
				task.spawn(function()
					firetouchinterest(hrp, part, 0)
					task.wait()
					firetouchinterest(hrp, part, 1)
				end)
			end end
		end})

		context:Register("FIRE_CLICKDETECTOR",{Name = "Activar ClickDetector", OnClick = function()
			local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			if not hrp then return end
			for _, v in ipairs(selection.List) do if v.Obj and v.Obj:IsA("ClickDetector") then fireclickdetector(v.Obj) end end
		end})

		context:Register("FIRE_PROXIMITYPROMPT",{Name = "Activar ProximityPrompt", OnClick = function()
			local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			if not hrp then return end
			for _, v in ipairs(selection.List) do if v.Obj and v.Obj:IsA("ProximityPrompt") then fireproximityprompt(v.Obj) end end
		end})

		context:Register("VIEW_SCRIPT",{Name = "Ver script", IconMap = Explorer.MiscIcons, Icon = "ViewScript", DisabledIcon = "Empty", OnClick = function()
			local scr = selection.List[1] and selection.List[1].Obj
			if scr then ScriptViewer.ViewScript(scr) end
		end})

		context:Register("SAVE_SCRIPT",{Name = "Guardar script", IconMap = Explorer.MiscIcons, Icon = "Save", DisabledIcon = "Empty", OnClick = function()
			local scripts = {}
			for _, v in next, selection.List do
				if v.Obj:IsA("LuaSourceContainer") and env.isViableDecompileScript(v.Obj) then scripts[#scripts + 1] = v.Obj end
			end
			if #scripts == 0 then return end
			local function sourceOf(scr)
				local success, source = pcall(env.decompile, scr)
				if not success or not source then source = ("-- AlanUIdex+ - %s no pudo descompilar %s"):format(tostring(env.executor), scr.ClassName) end
				return source
			end
			if #scripts == 1 then
				Lib.SaveAsPrompt(scripts[1].Name, sourceOf(scripts[1]), "txt", scripts[1].ClassName)
				return
			end
			Main.Notify("Guardando " .. #scripts .. " scripts…", "info")
			task.spawn(function()
				local saved, lastProblem = 0, nil
				for _, scr in ipairs(scripts) do
					local path, problem = Lib.SaveToGame(scr.Name, scr.ClassName, sourceOf(scr), "txt")
					if path then saved += 1 else lastProblem = problem end
				end
				if saved > 0 then
					Main.Notify("Guardados " .. saved .. " de " .. #scripts .. " scripts en " .. Lib.GameFolder(false), saved == #scripts and "ok" or "aviso")
				else
					Main.Notify(lastProblem or "No se pudo guardar.", "error")
				end
			end)
		end})

		context:Register("SAVE_BYTECODE",{Name = "Guardar bytecode del script", IconMap = Explorer.MiscIcons, Icon = "Save", DisabledIcon = "Empty", OnClick = function()
			local scripts = {}
			for _, v in next, selection.List do
				if v.Obj:IsA("LuaSourceContainer") and env.isViableDecompileScript(v.Obj) then
					local success, bytecode = pcall(env.getscriptbytecode, v.Obj)
					if success and type(bytecode) == "string" then scripts[#scripts + 1] = {v.Obj, bytecode} end
				end
			end
			if #scripts == 0 then return Main.Notify("No se pudo leer el bytecode de lo seleccionado.", "error") end
			if #scripts == 1 then
				Lib.SaveAsPrompt(scripts[1][1].Name .. "_bytecode", scripts[1][2], "txt", scripts[1][1].ClassName)
				return
			end
			local saved, lastProblem = 0, nil
			for _, item in ipairs(scripts) do
				local path, problem = Lib.SaveToGame(item[1].Name .. "_bytecode", item[1].ClassName, item[2], "txt")
				if path then saved += 1 else lastProblem = problem end
			end
			if saved > 0 then
				Main.Notify("Guardados " .. saved .. " de " .. #scripts .. " en " .. Lib.GameFolder(false), saved == #scripts and "ok" or "aviso")
			else
				Main.Notify(lastProblem or "No se pudo guardar.", "error")
			end
		end})

		context:Register("SELECT_CHARACTER",{Name = "Seleccionar personaje", IconMap = Explorer.LegacyClassIcons, Icon = 9, OnClick = function()
			local newSelection = {}
			local count = 1
			local sList = selection.List
			local isa = game.IsA

			for i = 1,#sList do
				local node = sList[i]
				if isa(node.Obj,"Player") and nodes[node.Obj.Character] then
					newSelection[count] = nodes[node.Obj.Character]
					count = count + 1
				end
			end

			selection:SetTable(newSelection)
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			else
				Explorer.Refresh()
			end
		end})

		context:Register("VIEW_PLAYER",{Name = "Ver jugador", IconMap = Explorer.LegacyClassIcons, Icon = 5, OnClick = function()
			local newSelection = {}
			local count = 1
			local sList = selection.List
			local isa = game.IsA

			for i = 1,#sList do
				local node = sList[i]
				local Obj = node.Obj
				if Obj:IsA("Player") and Obj.Character then
					workspace.CurrentCamera.CameraSubject = Obj.Character
					break
				end
			end
		end})

		context:Register("SELECT_LOCAL_PLAYER",{Name = "Seleccionar tu jugador", IconMap = Explorer.LegacyClassIcons, Icon = 9, OnClick = function()
			pcall(function() if nodes[plr] then selection:Set(nodes[plr]) Explorer.ViewNode(nodes[plr]) end end)
		end})

		context:Register("SELECT_ALL_CHARACTERS",{Name = "Seleccionar todos los personajes", IconMap = Explorer.LegacyClassIcons, Icon = 2, OnClick = function()
			local newSelection = {}
			local sList = selection.List

			for i,v in next, service.Players:GetPlayers() do
				if v.Character and nodes[v.Character] then
					if i == 1 then Explorer.MakeNodeVisible(v.Character) end
					table.insert(newSelection, nodes[v.Character])
				end
			end

			selection:SetTable(newSelection)
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			else
				Explorer.Refresh()
			end
		end})

		context:Register("REFRESH_NIL",{Name = "Actualizar instancias nil", OnClick = function()
			Explorer.RefreshNilInstances()
		end})

		context:Register("HIDE_NIL",{Name = "Ocultar instancias nil", OnClick = function()
			Explorer.HideNilInstances()
		end})

		Explorer.RightClickContext = context
	end

	Explorer.HideNilInstances = function()
		table.clear(nilMap)

		local disconnectCon = Instance.new("Folder").ChildAdded:Connect(function() end).Disconnect
		for i,v in next,nilCons do
			disconnectCon(v[1])
			disconnectCon(v[2])
		end
		table.clear(nilCons)

		for i = 1,#nilNode do
			coroutine.wrap(removeObject)(nilNode[i].Obj)
		end

		Explorer.Update()
		Explorer.Refresh()
	end

	Explorer.RefreshNilInstances = function()
		if not env.getnilinstances then return end

		local nilInsts = env.getnilinstances()
		local game = game
		local getDescs = game.GetDescendants

		for i = 1,#nilInsts do
			local obj = nilInsts[i]
			if obj ~= game then
				nilMap[obj] = true

				local descs = getDescs(obj)
				for j = 1,#descs do
					nilMap[descs[j]] = true
				end
			end
		end



		for i = 1,#nilInsts do
			local obj = nilInsts[i]
			local node = nodes[obj]
			if not node then coroutine.wrap(addObject)(obj) end
		end



		Explorer.Update()
		Explorer.Refresh()
	end

	Explorer.GetInstancePath = function(obj)
		local ffc = game.FindFirstChild
		local getCh = game.GetChildren
		local path = ""
		local curObj = obj
		local ts = tostring
		local match = string.match
		local gsub = string.gsub
		local tableFind = table.find
		local useGetCh = Settings.Explorer.CopyPathUseGetChildren
		local formatLuaString = Lib.FormatLuaString

		while curObj do
			if curObj == game then
				path = "game"..path
				break
			end

			local className = curObj.ClassName
			local curName = ts(curObj)
			local indexName
			if match(curName,"^[%a_][%w_]*$") then
				indexName = "."..curName
			else
				local cleanName = formatLuaString(curName)
				indexName = '["'..cleanName..'"]'
			end

			local parObj = curObj.Parent
			if parObj then
				local fc = ffc(parObj,curName)
				if useGetCh and fc and fc ~= curObj then
					local parCh = getCh(parObj)
					local fcInd = tableFind(parCh,curObj)
					indexName = ":GetChildren()["..fcInd.."]"
				elseif parObj == game and API.Classes[className] and API.Classes[className].Tags.Service then
					indexName = ':GetService("'..className..'")'
				end
			elseif parObj == nil then
				local getnil = "local getNil = function(name, class) for _, v in next, getnilinstances() do if v.ClassName == class and v.Name == name then return v end end end"
				local gotnil = "\n\ngetNil(\"%s\", \"%s\")"
				indexName = getnil .. gotnil:format(curObj.Name, className)
			end

			path = indexName..path
			curObj = parObj
		end

		return path
	end

	Explorer.DefaultProps = {
		["BasePart"] = {
			Position = function(Obj)
				local Player = service.Players.LocalPlayer
				if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
					Obj.Position = (Player.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, -10)).p
				end
				return Obj.Position
			end,
			Anchored = true
		},
		["GuiObject"] = {
			Position = function(Obj) return (Obj.Parent:IsA("ScreenGui") and UDim2.new(0.5, 0, 0.5, 0)) or Obj.Position end,
			Active = true
		}
	}

	Explorer.InitInsertObject = function()
		local context = Lib.ContextMenu.new()
		context.SearchEnabled = true
		context.MaxHeight = 400
		context:ApplyTheme({
			ContentColor = Settings.Theme.Main2,
			OutlineColor = Settings.Theme.Outline1,
			DividerColor = Settings.Theme.Outline1,
			TextColor = Settings.Theme.Text,
			HighlightColor = Settings.Theme.ButtonHover
		})

		local classes = {}
		for i,class in next,API.Classes do
			local tags = class.Tags
			if not tags.NotCreatable and not tags.Service then
				local rmdEntry = RMD.Classes[class.Name]
				classes[#classes+1] = {class,rmdEntry and rmdEntry.ClassCategory or "Uncategorized"}
			end
		end
		table.sort(classes,function(a,b)
			if a[2] ~= b[2] then
				return a[2] < b[2]
			else
				return a[1].Name < b[1].Name
			end
		end)

		local function defaultProps(obj)
			for class, props in pairs(Explorer.DefaultProps) do
				if obj:IsA(class) then
					for prop, value in pairs(props) do
						obj[prop] = (type(value) == "function" and value(obj)) or value
					end
				end
			end
		end

		local function onClick(className)
			local sList = selection.List
			local instNew = Instance.new
			for i = 1,#sList do
				local node = sList[i]
				local obj = node.Obj
				Explorer.MakeNodeVisible(node, true)
				local success, obj = pcall(instNew, className, obj)
				if success and obj then defaultProps(obj) end
			end
		end

		local lastCategory = ""
		for i = 1,#classes do
			local class = classes[i][1]
			local rmdEntry = RMD.Classes[class.Name]
			local iconInd = rmdEntry and tonumber(rmdEntry.ExplorerImageIndex) or 0
			local category = classes[i][2]

			if lastCategory ~= category then
				context:AddDivider(category)
				lastCategory = category
			end
			
			local icon
			if iconData then
				icon = iconData.Icons[class.Name] or iconData.Icons.Placeholder
			else
				icon = iconInd
			end
			context:Add({Name = class.Name, IconMap = Explorer.ClassIcons, Icon = icon, OnClick = onClick})
		end

		Explorer.InsertObjectContext = context
	end
	
	Explorer.SearchFilters = {
		Comparison = {
			["isa"] = function(argString)
				local lower = string.lower
				local find = string.find
				local classQuery = string.split(argString)[1]
				if not classQuery then return end
				classQuery = lower(classQuery)

				local className
				for class,_ in pairs(API.Classes) do
					local cName = lower(class)
					if cName == classQuery then
						className = class
						break
					elseif find(cName,classQuery,1,true) then
						className = class
					end
				end
				if not className then return end

				return {
					Headers = {"local isa = game.IsA"},
					Predicate = "isa(obj,'"..className.."')"
				}
			end,
			["remotes"] = function(argString)
				return {
					Headers = {"local isa = game.IsA"},
					Predicate = "isa(obj,'RemoteEvent') or isa(obj,'RemoteFunction') or isa(obj,'UnreliableRemoteEvent')"
				}
			end,
			["bindables"] = function(argString)
				return {
					Headers = {"local isa = game.IsA"},
					Predicate = "isa(obj,'BindableEvent') or isa(obj,'BindableFunction')"
				}
			end,
			["rad"] = function(argString)
				local num = tonumber(argString)
				if not num then return end

				if not service.Players.LocalPlayer.Character or not service.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") or not service.Players.LocalPlayer.Character.HumanoidRootPart:IsA("BasePart") then return end

				return {
					Headers = {"local isa = game.IsA", "local hrp = service.Players.LocalPlayer.Character.HumanoidRootPart"},
					Setups = {"local hrpPos = hrp.Position"},
					ObjectDefs = {"local isBasePart = isa(obj,'BasePart')"},
					Predicate = "(isBasePart and (obj.Position-hrpPos).Magnitude <= "..num..")"
				}
			end,
		},
		Specific = {
			["players"] = function()
				return function() return service.Players:GetPlayers() end
			end,
			["loadedmodules"] = function()
				return env.getloadedmodules
			end,
		},
		Default = function(argString,caseSensitive)
			local cleanString = argString:gsub("\"","\\\""):gsub("\n","\\n")
			if caseSensitive then
				return {
					Headers = {"local find = string.find"},
					ObjectDefs = {"local objName = tostring(obj)"},
					Predicate = "find(objName,\"" .. cleanString .. "\",1,true)"
				}
			else
				return {
					Headers = {"local lower = string.lower","local find = string.find","local tostring = tostring"},
					ObjectDefs = {"local lowerName = lower(tostring(obj))"},
					Predicate = "find(lowerName,\"" .. cleanString:lower() .. "\",1,true)"
				}
			end
		end,
		SpecificDefault = function(n)
			return {
				Headers = {},
				ObjectDefs = {"local isSpec"..n.." = specResults["..n.."][node]"},
				Predicate = "isSpec"..n
			}
		end,
	}

	Explorer.BuildSearchFunc = function(query)
		local specFilterList,specMap = {},{}
		local finalPredicate = ""
		local rep = string.rep
		local formatQuery = query:gsub("\\.","  "):gsub('".-"',function(str) return rep(" ",#str) end)
		local headers = {}
		local objectDefs = {}
		local setups = {}
		local find = string.find
		local sub = string.sub
		local lower = string.lower
		local match = string.match
		local ops = {
			["("] = "(",
			[")"] = ")",
			["||"] = " or ",
			["&&"] = " and "
		}
		local filterCount = 0
		local compFilters = Explorer.SearchFilters.Comparison
		local specFilters = Explorer.SearchFilters.Specific
		local init = 1
		local lastOp = nil

		local function processFilter(dat)
			if dat.Headers then
				local t = dat.Headers
				for i = 1,#t do
					headers[t[i]] = true
				end
			end

			if dat.ObjectDefs then
				local t = dat.ObjectDefs
				for i = 1,#t do
					objectDefs[t[i]] = true
				end
			end

			if dat.Setups then
				local t = dat.Setups
				for i = 1,#t do
					setups[t[i]] = true
				end
			end

			finalPredicate = finalPredicate..dat.Predicate
		end

		local found = {}
		local foundData = {}
		local find = string.find
		local sub = string.sub

		local function findAll(str,pattern)
			local count = #found+1
			local init = 1
			local sz = #pattern
			local x,y,extra = find(str,pattern,init,true)
			while x do
				found[count] = x
				foundData[x] = {sz,pattern}

				count = count+1
				init = y+1
				x,y,extra = find(str,pattern,init,true)
			end
		end
		local start = tick()
		findAll(formatQuery,'&&')
		findAll(formatQuery,"||")
		findAll(formatQuery,"(")
		findAll(formatQuery,")")
		table.sort(found)
		table.insert(found,#formatQuery+1)

		local function inQuotes(str)
			local len = #str
			if sub(str,1,1) == '"' and sub(str,len,len) == '"' then
				return sub(str,2,len-1)
			end
		end

		for i = 1,#found do
			local nextInd = found[i]
			local nextData = foundData[nextInd] or {1}
			local op = ops[nextData[2]]
			local term = sub(query,init,nextInd-1)
			term = match(term,"^%s*(.-)%s*$") or ""

			if #term > 0 then
				if sub(term,1,1) == "!" then
					term = sub(term,2)
					finalPredicate = finalPredicate.."not "
				end

				local qTerm = inQuotes(term)
				if qTerm then
					processFilter(Explorer.SearchFilters.Default(qTerm,true))
				else
					local x,y = find(term,"%S+")
					if x then
						local first = sub(term,x,y)
						local specifier = sub(first,1,1) == "/" and lower(sub(first,2))
						local compFunc = specifier and compFilters[specifier]
						local specFunc = specifier and specFilters[specifier]

						if compFunc then
							local argStr = sub(term,y+2)
							local ret = compFunc(inQuotes(argStr) or argStr)
							if ret then
								processFilter(ret)
							else
								finalPredicate = finalPredicate.."false"
							end
						elseif specFunc then
							local argStr = sub(term,y+2)
							local ret = specFunc(inQuotes(argStr) or argStr)
							if ret then
								if not specMap[term] then
									specFilterList[#specFilterList + 1] = ret
									specMap[term] = #specFilterList
								end
								processFilter(Explorer.SearchFilters.SpecificDefault(specMap[term]))
							else
								finalPredicate = finalPredicate.."false"
							end
						else
							processFilter(Explorer.SearchFilters.Default(term))
						end
					end
				end				
			end

			if op then
				finalPredicate = finalPredicate..op
				if op == "(" and (#term > 0 or lastOp == ")") then
					return
				else
					lastOp = op
				end
			end
			init = nextInd+nextData[1]
		end

		local finalSetups = ""
		local finalHeaders = ""
		local finalObjectDefs = ""

		for setup,_ in next,setups do finalSetups = finalSetups..setup.."\n" end
		for header,_ in next,headers do finalHeaders = finalHeaders..header.."\n" end
		for oDef,_ in next,objectDefs do finalObjectDefs = finalObjectDefs..oDef.."\n" end

		local template = [==[
local searchResults = searchResults
local nodes = nodes
local expandTable = Explorer.SearchExpanded
local specResults = specResults
local service = service

%s
local function search(root)	
%s
	
	local expandedpar = false
	for i = 1,#root do
		local node = root[i]
		local obj = node.Obj
		
%s
		
		if %s then
			expandTable[node] = 0
			searchResults[node] = true
			if not expandedpar then
				local parnode = node.Parent
				while parnode and (not searchResults[parnode] or expandTable[parnode] == 0) do
					expandTable[parnode] = true
					searchResults[parnode] = true
					parnode = parnode.Parent
				end
				expandedpar = true
			end
		end
		
		if #node > 0 then search(node) end
	end
end
return search]==]

		local funcStr = template:format(finalHeaders,finalSetups,finalObjectDefs,finalPredicate)
		local s,func = pcall(loadstring,funcStr)
		if not s or not func then return nil,specFilterList end

		local env = setmetatable({["searchResults"] = searchResults, ["nodes"] = nodes, ["Explorer"] = Explorer, ["specResults"] = specResults,
			["service"] = service},{__index = getfenv()})
		setfenv(func,env)

		return func(),specFilterList
	end

	Explorer.DoSearch = function(query)
		table.clear(Explorer.SearchExpanded)
		table.clear(searchResults)
		expanded = (#query == 0 and Explorer.Expanded or Explorer.SearchExpanded)
		searchFunc = nil

		if #query > 0 then	
			local expandTable = Explorer.SearchExpanded
			local specFilters

			local lower = string.lower
			local find = string.find
			local tostring = tostring

			local lowerQuery = lower(query)

			local function defaultSearch(root)
				local expandedpar = false
				for i = 1,#root do
					local node = root[i]
					local obj = node.Obj

					if find(lower(tostring(obj)),lowerQuery,1,true) then
						expandTable[node] = 0
						searchResults[node] = true
						if not expandedpar then
							local parnode = node.Parent
							while parnode and (not searchResults[parnode] or expandTable[parnode] == 0) do
								expanded[parnode] = true
								searchResults[parnode] = true
								parnode = parnode.Parent
							end
							expandedpar = true
						end
					end

					if #node > 0 then defaultSearch(node) end
				end
			end

			if Main.Elevated then
				local start = tick()
				searchFunc,specFilters = Explorer.BuildSearchFunc(query)
			else
				searchFunc = defaultSearch
			end

			if specFilters then
				table.clear(specResults)
				for i = 1,#specFilters do
					local resMap = {}
					specResults[i] = resMap
					local objs = specFilters[i]()
					for c = 1,#objs do
						local node = nodes[objs[c]]
						if node then
							resMap[node] = true
						end
					end
				end
			end

			if searchFunc then
				local start = tick()
				searchFunc(nodes[game])
				searchFunc(nilNode)
			end
		end

		Explorer.ForceUpdate()
	end

	Explorer.ClearSearch = function()
		Explorer.GuiElems.SearchBar.Text = ""
		expanded = Explorer.Expanded
		searchFunc = nil
	end

	Explorer.InitSearch = function()
		local searchBox = Explorer.GuiElems.ToolBar.SearchFrame.SearchBox
		Explorer.GuiElems.SearchBar = searchBox

		Lib.ViewportTextBox.convert(searchBox)

		local lastQuery = ""
		local token = 0

		local function runSearch()
			local text = searchBox.Text
			if text == lastQuery then return end
			lastQuery = text
			Explorer.DoSearch(text)
		end

		Explorer.SetSearchText = function(text)
			searchBox.Text = text
		end

		local function showHistory()
			local history = Explorer.Data().SearchHistory
			if #history == 0 then return end
			local rows = {}
			for _, q in ipairs(history) do table.insert(rows, {Text = q}) end
			local pos, size = searchBox.AbsolutePosition, searchBox.AbsoluteSize
			Explorer.ShowListPopup({
				Title = "Búsquedas recientes",
				Anchor = Vector2.new(pos.X, pos.Y + size.Y + 4),
				Rows = rows,
				OnPick = function(row)
					searchBox.Text = row.Text
					runSearch()
					Explorer.AddSearchHistory(row.Text)
				end,
				OnRemove = function(row) Explorer.RemoveSearchHistory(row.Text) end,
				Reopen = showHistory,
				Footer = {Text = "Borrar historial", OnClick = Explorer.ClearSearchHistory}
			})
		end

		local chips
		local commands = {"/isa ", "/remotes", "/bindables", "/rad ", "/players", "/loadedmodules"}

		local function hideChips()
			if chips then chips.Visible = false end
		end

		local function collect(text)
			local head, token = text:match("^(.*[&|%(!]%s*)(.*)$")
			if not head then head, token = "", text end
			local results, seen = {}, {}
			local function add(label, value)
				if #results < 10 and not seen[value] and head .. value ~= text then
					seen[value] = true
					results[#results + 1] = {label, head .. value}
				end
			end
			local function classes(partial, limit)
				local found = {}
				for class in pairs(API and API.Classes or {}) do
					local at = class:lower():find(partial, 1, true)
					if at then found[#found + 1] = {class, at} end
				end
				table.sort(found, function(a, b)
					if a[2] ~= b[2] then return a[2] < b[2] end
					if #a[1] ~= #b[1] then return #a[1] < #b[1] end
					return a[1] < b[1]
				end)
				for i = 1, math.min(#found, limit) do add(found[i][1], "/isa " .. found[i][1]) end
			end

			local lower = token:lower()
			local partial = lower:match("^/isa%s+(.*)$")
			if partial then
				classes(partial, 10)
			elseif lower:sub(1, 1) == "/" then
				for _, command in ipairs(commands) do
					if command:sub(1, #lower) == lower then add(command, command) end
				end
			elseif #lower >= 2 then
				for _, node in ipairs(nodes[game]) do
					local name = tostring(node.Obj)
					if name:lower():find(lower, 1, true) == 1 then add(name, name) end
				end
				classes(lower, 6)
			end
			return results
		end

		local function showChips()
			local results = collect(searchBox.Text)
			if #results == 0 then return hideChips() end

			if not chips then
				chips = Instance.new("ScrollingFrame")
				chips.Name = "Suggestions"
				chips.Position = UDim2.new(0, 0, 0, 22)
				chips.Size = UDim2.new(1, -16, 0, 26)
				chips.BackgroundColor3 = Skin.Panel
				chips.BorderSizePixel = 0
				chips.ScrollBarThickness = 2
				chips.ScrollingDirection = Enum.ScrollingDirection.X
				chips.ZIndex = 10
				chips.Parent = Explorer.Window.GuiElems.Content
			end
			for _, child in ipairs(chips:GetChildren()) do child:Destroy() end

			local x = 2
			local function chip(label, action)
				local width = service.TextService:GetTextSize(label, 12, Enum.Font.Gotham, Vector2.new(9999, 20)).X + 16
				local b = Instance.new("TextButton")
				b.Position = UDim2.new(0, x, 0, 2)
				b.Size = UDim2.new(0, width, 0, 22)
				b.BackgroundColor3 = SK(52)
				b.BorderSizePixel = 0
				b.Font = Enum.Font.Gotham
				b.TextSize = 12
				b.TextColor3 = Skin.Text
				b.Text = label
				b.ZIndex = 11
				local corner = Instance.new("UICorner")
				corner.CornerRadius = UDim.new(0, 4)
				corner.Parent = b
				b.Activated:Connect(action)
				b.Parent = chips
				x += width + 4
			end

			chip("×", hideChips)
			for _, item in ipairs(results) do
				chip(item[1], function()
					local value = item[2]
					searchBox.Text = value
					if value:sub(-1) == " " then
						searchBox:CaptureFocus()
						searchBox.CursorPosition = #value + 1
					else
						hideChips()
						runSearch()
						Explorer.AddSearchHistory(value)
					end
				end)
			end
			chips.CanvasSize = UDim2.new(0, x, 0, 0)
			chips.CanvasPosition = Vector2.new(0, 0)
			chips.Visible = true
		end

		selection.Changed:Connect(hideChips)

		searchBox.FocusLost:Connect(function(enter)
			runSearch()
			if enter then hideChips() end
			local text = searchBox.Text
			task.delay(0.3, function()
				if searchBox.Text == text then Explorer.AddSearchHistory(text) end
			end)
		end)

		searchBox.Focused:Connect(function()
			if searchBox.Text == "" then showHistory() end
		end)

		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			token = token + 1
			local mine = token
			local len = #searchBox.Text
			if len > 0 then Explorer.HidePopup() end
			if len == 0 then
				hideChips()
			elseif searchBox:IsFocused() then
				showChips()
			end
			if len == 1 then return end
			task.delay(0.35, function()
				if mine == token then runSearch() end
			end)
		end)
	end

	Explorer.InitEntryTemplate = function()
		entryTemplate = create({
			{1,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=1,BorderColor3=Color3.new(0,0,0),Font=3,Name="Entry",Position=UDim2.new(0,1,0,1),Size=UDim2.new(0,250,0,20),Text="",TextSize=14,}},
			{2,"Frame",{BackgroundColor3=Skin.Accent,BackgroundTransparency=1,BorderColor3=Skin.AccentLight,BorderSizePixel=0,Name="Indent",Parent={1},Position=UDim2.new(0,20,0,0),Size=UDim2.new(1,-20,1,0),}},
			{3,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="EntryName",Parent={2},Position=UDim2.new(0,26,0,0),Size=UDim2.new(1,-26,1,0),Text="Workspace",TextColor3=Skin.Text,TextSize=14,TextXAlignment=0,}},
			{4,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,ClipsDescendants=true,Font=3,Name="Expand",Parent={2},Position=UDim2.new(0,-20,0,0),Size=UDim2.new(0,20,1,0),Text="",TextSize=14,}},
			{5,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5642383285",AnchorPoint=Vector2.new(0,0.5),ImageRectOffset=Vector2.new(144,16),ImageRectSize=Vector2.new(16,16),Name="Icon",Parent={4},Position=UDim2.new(0,2,0.5,0),ScaleType=4,Size=UDim2.new(0,16,0,16),}},
			{6,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,AnchorPoint=Vector2.new(0,0.5),ImageRectOffset=Vector2.new(304,0),ImageRectSize=Vector2.new(16,16),Name="Icon",Parent={2},Position=UDim2.new(0,4,0.5,0),ScaleType=4,Size=UDim2.new(0,16,0,16),}},
		})

		local sys = Lib.ClickSystem.new()
		sys.AllowedButtons = {1,2}
		sys.OnDown:Connect(function(item,combo,button)
			local ind = table.find(listEntries,item)
			if not ind then return end
			local node = tree[ind + Explorer.Index]
			if not node then return end

			local entry = listEntries[ind]

			if button == 1 then
				if combo == 2 then
					if node.Obj:IsA("LuaSourceContainer") then
						ScriptViewer.ViewScript(node.Obj)
					elseif #node > 0 and expanded[node] ~= 0 then
						expanded[node] = not expanded[node]
						Explorer.Update()
					end
				end

				if Properties.SelectObject(node.Obj) then
					sys.IsRenaming = false
					return
				end

				sys.IsRenaming = selection.Map[node]

				if Lib.IsShiftDown() then
					if not selection.Piviot then return end

					local fromIndex = table.find(tree,selection.Piviot)
					local toIndex = table.find(tree,node)
					if not fromIndex or not toIndex then return end
					fromIndex,toIndex = math.min(fromIndex,toIndex),math.max(fromIndex,toIndex)

					local sList = selection.List
					for i = #sList,1,-1 do
						local elem = sList[i]
						if selection.ShiftSet[elem] then
							selection.Map[elem] = nil
							table.remove(sList,i)
						end
					end
					selection.ShiftSet = {}
					for i = fromIndex,toIndex do
						local elem = tree[i]
						if not selection.Map[elem] then
							selection.ShiftSet[elem] = true
							selection.Map[elem] = true
							sList[#sList+1] = elem
						end
					end
					selection.Changed:Fire()
				elseif Explorer.CtrlDown() then
					selection.ShiftSet = {}
					if selection.Map[node] then selection:Remove(node) else selection:Add(node) end
					selection.Piviot = node
					sys.IsRenaming = false
				elseif not selection.Map[node] then
					selection.ShiftSet = {}
					selection:Set(node)
					selection.Piviot = node
				end
			elseif button == 2 then
				if Properties.SelectObject(node.Obj) then
					return
				end

				if not Explorer.CtrlDown() and not selection.Map[node] then
					selection.ShiftSet = {}
					selection:Set(node)
					selection.Piviot = node
					Explorer.Refresh()
				end
			end

			Explorer.Refresh()
		end)

		sys.OnRelease:Connect(function(item,combo,button,position)
			local ind = table.find(listEntries,item)
			if not ind then return end
			local node = tree[ind + Explorer.Index]
			if not node then return end

			if button == 1 then
				if selection.Map[node] and not Lib.IsShiftDown() and not Explorer.CtrlDown() then
					selection.ShiftSet = {}
					selection:Set(node)
					selection.Piviot = node
					Explorer.Refresh()
				end

				local id = sys.ClickId
				Lib.FastWait(sys.ComboTime)
				if combo == 1 and id == sys.ClickId and sys.IsRenaming and selection.Map[node] then
					Explorer.SetRenamingNode(node)
				end
			elseif button == 2 then
				Explorer.ShowRightClick(position)
			end
		end)
		Explorer.ClickSystem = sys
	end

	Explorer.InitDelCleaner = function()
		coroutine.wrap(function()
			local fw = Lib.FastWait
			local generation = Resources.Generation
			while generation == Resources.Generation do
				local processed = false
				local c = 0
				local queue = Explorer.DelQueue
				Explorer.DelQueue = {}
				for node in next,queue do
					if node.HasDel then
						local delInd
						for i = 1,#node do
							if node[i].Del then
								delInd = i
								break
							end
						end
						if delInd then
							for i = delInd+1,#node do
								local cn = node[i]
								if not cn.Del then
									node[delInd] = cn
									delInd = delInd+1
								end
							end
							for i = delInd,#node do
								node[i] = nil
							end
						end
						node.HasDel = false
						processed = true
						fw()
					end
					c = c + 1
					if c > 10000 then
						c = 0
						fw()
					end
				end
				if processed and not refreshDebounce then Explorer.PerformRefresh() end
				fw(0.5)
			end
		end)()
	end

	Explorer.UpdateSelectionVisuals = function()
		local holder = Explorer.SelectionVisualsHolder
		local isa = game.IsA
		local clone = game.Clone
		if not holder then
			holder = Instance.new("ScreenGui")
			holder.Name = "ExplorerSelections"
			holder.DisplayOrder = Main.DisplayOrders.Core
			Lib.ShowGui(holder)
			Explorer.SelectionVisualsHolder = holder
			Explorer.SelectionVisualCons = {}

			local guiTemplate = create({
				{1,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Size=UDim2.new(0,100,0,100),}},
				{2,"Frame",{BackgroundColor3=Skin.Accent,BorderSizePixel=0,Parent={1},Position=UDim2.new(0,-1,0,-1),Size=UDim2.new(1,2,0,1),}},
				{3,"Frame",{BackgroundColor3=Skin.Accent,BorderSizePixel=0,Parent={1},Position=UDim2.new(0,-1,1,0),Size=UDim2.new(1,2,0,1),}},
				{4,"Frame",{BackgroundColor3=Skin.Accent,BorderSizePixel=0,Parent={1},Position=UDim2.new(0,-1,0,0),Size=UDim2.new(0,1,1,0),}},
				{5,"Frame",{BackgroundColor3=Skin.Accent,BorderSizePixel=0,Parent={1},Position=UDim2.new(1,0,0,0),Size=UDim2.new(0,1,1,0),}},
			})
			Explorer.SelectionVisualGui = guiTemplate

			local boxTemplate = Instance.new("SelectionBox")
			boxTemplate.LineThickness = 0.03
			boxTemplate.Color3 = Color3.fromRGB(0, 170, 255)
			Explorer.SelectionVisualBox = boxTemplate
			Resources.OnRelease(function()
				for _, connection in ipairs(Explorer.SelectionVisualCons or {}) do pcall(connection.Destroy) end
				table.clear(Explorer.SelectionVisualCons or {})
			end)
		end
		holder:ClearAllChildren()

		for i,v in pairs(Explorer.SelectionVisualGui:GetChildren()) do
			v.BackgroundColor3 = Skin.Accent
		end
		Explorer.SelectionVisualBox.Color3 = Skin.Accent

		local attachCons = Explorer.SelectionVisualCons
		for i = 1,#attachCons do
			attachCons[i].Destroy()
		end
		table.clear(attachCons)

		local partEnabled = Settings.Explorer.PartSelectionBox
		local guiEnabled = Settings.Explorer.GuiSelectionBox
		if not partEnabled and not guiEnabled then return end

		local svg = Explorer.SelectionVisualGui
		local svb = Explorer.SelectionVisualBox
		local attachTo = Lib.AttachTo
		local sList = selection.List
		local count = 1
		local boxCount = 0
		local workspaceNode = nodes[workspace]
		local function alive(item)
			local ok, inside = pcall(item.IsDescendantOf, item, game)
			return ok and inside
		end
		for i = 1,#sList do
			if boxCount > 1000 then break end
			local node = sList[i]
			local obj = node.Obj

			if node ~= workspaceNode and alive(obj) then
				if isa(obj,"GuiObject") and guiEnabled then
					local newVisual = clone(svg)
					attachCons[count] = attachTo(newVisual,{Target = obj, Resize = true})
					count = count + 1
					newVisual.Parent = holder
					boxCount = boxCount + 1
				elseif isa(obj,"PVInstance") and partEnabled and not isa(obj,"Terrain") then
					local newBox = clone(svb)
					newBox.Adornee = obj
					newBox.Parent = holder
					boxCount = boxCount + 1
				end
			end
		end
	end

	Explorer.HideQuickActions = function()
		local qa = Explorer.QuickActions
		if not qa then return end
		Explorer.QuickActions = nil
		if qa.CloseEvent then qa.CloseEvent:Disconnect() end
		qa.Gui:Destroy()
	end

	Explorer.ShowQuickActions = function(pos)
		Explorer.HideQuickActions()
		local sList = selection.List
		if #sList == 0 then return end
		local first = sList[1].Obj

		local entries = {
			{"Copiar", function() Explorer.RunRegistered("COPY") end},
			{"Cortar", function() Explorer.RunRegistered("CUT") end},
			{"Pegar", function() Explorer.RunRegistered("PASTE") end},
			{"Duplicar", function() Explorer.RunRegistered("DUPLICATE") end},
			{"Borrar", function() Explorer.RunRegistered("DELETE") end},
			{"Renombrar", function() Explorer.RunRegistered("RENAME") end},
			{"Copiar props", function() Explorer.CopyProperties() end},
			{"Pegar props", function() task.defer(Explorer.PasteProperties) end},
			{"Agrupar", function() Explorer.RunRegistered("GROUP") end},
			{"Copiar ruta", function() Explorer.RunRegistered("COPY_PATH") end},
			{"Deshacer", function() Explorer.UndoAction() end},
			{"Rehacer", function() Explorer.RedoAction() end},
			{Explorer.MultiSelect and "Sel. múltiple ✓" or "Sel. múltiple", function()
				Explorer.MultiSelect = not Explorer.MultiSelect
				Explorer.UpdateActionBar()
			end},
		}
		local okS, isScript = pcall(function() return #sList == 1 and first:IsA("LuaSourceContainer") end)
		if okS and isScript then
			table.insert(entries, {"Ver script", function() Explorer.RunRegistered("VIEW_SCRIPT") end})
		end
		if #sList == 1 then
			table.insert(entries, {"Ir al padre", function() Explorer.RunRegistered("JUMP_TO_PARENT") end})
		end
		if #sList == 1 then
			local fav = Explorer.IsFavorite(first)
			table.insert(entries, {fav and "Quitar ★" or "★ Favorito", function() Explorer.ToggleFavorite(first) end})
		end
		if #sList == 1 then
			table.insert(entries, {"Ver en visor", function() Explorer.RunRegistered("3DVIEW_MODEL") end})
		end
		table.insert(entries, {"Estad\u{00ed}sticas", function() task.defer(Explorer.ShowStats) end})
		table.insert(entries, {"Ver API", function() task.defer(Explorer.ShowApi) end})
		table.insert(entries, {"Relaciones", function() task.defer(Explorer.ShowRelations) end})
		table.insert(entries, {"Exportar", function() task.defer(Explorer.ShowExport) end})
		table.insert(entries, {"Favoritos…", function() Explorer.OpenFavorites() end})
		table.insert(entries, {"Información", function() Explorer.SetPropertiesView("info") end})
		table.insert(entries, {"Dentro", function() Explorer.SetPropertiesView("inside") end})
		if #sList == 1 then
			table.insert(entries, {Explorer.Monitor.IsWatched(first) and "Dejar de vigilar" or "Vigilar", function()
				Explorer.Monitor.Toggle(first)
				Explorer.SetPropertiesView("watch")
			end})
			table.insert(entries, {"Guardar estado", function()
				Explorer.Snaps.Capture(first)
				Explorer.SetPropertiesView("compare")
			end})
		end
		table.insert(entries, {"Más…", function() Explorer.ShowRightClick(pos, true) end})

		local W = 262
		local rows = math.ceil(#entries / 3)
		local H = math.min(46 + rows * 40 + 6, math.max(130, Main.Mouse.ViewSizeY - 20))

		local gui = Instance.new("ScreenGui")
		gui.Name = "QuickActions"
		gui.ResetOnSpawn = false
		gui.DisplayOrder = Main.DisplayOrders.Menu

		local card = Instance.new("Frame")
		card.Name = "Main"
		card.Size = UDim2.new(0, W, 0, H)
		card.BackgroundColor3 = Skin.Panel
		card.BorderSizePixel = 0
		card.Parent = gui

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 10)
		corner.Parent = card

		local stroke = Instance.new("UIStroke")
		stroke.Color = SK(60)
		stroke.Parent = card

		local function makeLabel(text, font, size, color, y, h)
			local l = Instance.new("TextLabel")
			l.BackgroundTransparency = 1
			l.Font = font
			l.Text = text
			l.TextSize = size
			l.TextColor3 = color
			l.TextXAlignment = Enum.TextXAlignment.Left
			l.TextTruncate = Enum.TextTruncate.AtEnd
			l.Position = UDim2.new(0, 12, 0, y)
			l.Size = UDim2.new(1, -24, 0, h)
			l.Parent = card
		end

		makeLabel("Acciones rápidas", Enum.Font.GothamBold, 11, Skin.AccentLight, 6, 14)
		local title = #sList == 1 and (first.Name .. "  ·  " .. first.ClassName) or (#sList .. " objetos")
		makeLabel(title, Enum.Font.Gotham, 13, Skin.Text, 21, 18)

		local grid = Instance.new("ScrollingFrame")
		grid.BackgroundTransparency = 1
		grid.BorderSizePixel = 0
		grid.Position = UDim2.new(0, 8, 0, 44)
		grid.Size = UDim2.new(1, -12, 1, -50)
		grid.CanvasSize = UDim2.new(0, 0, 0, rows * 40 - 6)
		grid.ScrollingDirection = Enum.ScrollingDirection.Y
		grid.ScrollBarThickness = 4
		grid.Parent = card

		local layout = Instance.new("UIGridLayout")
		layout.CellSize = UDim2.new(0, 78, 0, 34)
		layout.CellPadding = UDim2.new(0, 6, 0, 6)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = grid

		for i, entry in ipairs(entries) do
			local b = Instance.new("TextButton")
			b.LayoutOrder = i
			b.BackgroundColor3 = SK(60)
			b.BorderSizePixel = 0
			b.AutoButtonColor = true
			b.Font = Enum.Font.Gotham
			b.Text = entry[1]
			b.TextSize = 12
			b.TextColor3 = Skin.Text
			b.TextTruncate = Enum.TextTruncate.AtEnd
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, 6)
			c.Parent = b
			b.Activated:Connect(function()
				Explorer.HideQuickActions()
				task.defer(entry[2])
			end)
			b.Parent = grid
		end

		local viewX, viewY = Main.Mouse.ViewSizeX, Main.Mouse.ViewSizeY
		local x = math.clamp(pos.X - W / 2, 6, math.max(6, viewX - W - 6))
		local y = (pos.Y + 14 + H <= viewY - 6) and (pos.Y + 14) or (pos.Y - 14 - H)
		y = math.clamp(y, 6, math.max(6, viewY - H - 6))
		card.Position = UDim2.new(0, x, 0, y + 10)

		Lib.ShowGui(gui)
		card:TweenPosition(UDim2.new(0, x, 0, y), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.12, true)

		local qa = {Gui = gui}
		Explorer.QuickActions = qa
		local closable = false
		qa.CloseEvent = Resources.Connect(service.UserInputService.InputBegan, function(input)
			if not closable then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				if not Lib.CheckMouseInGui(card) then Explorer.HideQuickActions() end
			end
		end)
		task.delay(0.2, function() closable = true end)
	end

	Explorer.InitActionBar = function()
		local content = Explorer.Window.GuiElems.Content

		local chip = Instance.new("TextButton")
		chip.Name = "MultiSelectChip"
		chip.AnchorPoint = Vector2.new(1, 1)
		chip.Position = UDim2.new(1, -22, 1, -42)
		chip.Size = UDim2.new(0, 132, 0, 22)
		chip.BackgroundColor3 = Skin.Accent
		chip.BorderSizePixel = 0
		chip.Font = Enum.Font.GothamBold
		chip.Text = "Selección múltiple ✕"
		chip.TextSize = 11
		chip.TextColor3 = Skin.Text
		chip.ZIndex = 5
		chip.Visible = false
		local chipCorner = Instance.new("UICorner")
		chipCorner.CornerRadius = UDim.new(0, 11)
		chipCorner.Parent = chip
		chip.Activated:Connect(function()
			Explorer.MultiSelect = false
			Explorer.UpdateActionBar()
		end)
		chip.Parent = content

		Explorer.UpdateActionBar = function()
			chip.Visible = Explorer.MultiSelect
		end

		Resources.Connect(service.UserInputService.InputBegan, function(input, processed)
			if processed or service.UserInputService:GetFocusedTextBox() then return end
			if not Explorer.Active or not Lib.IsCtrlDown() then return end
			if input.KeyCode == Enum.KeyCode.Z then
				Explorer.UndoAction()
			elseif input.KeyCode == Enum.KeyCode.Y then
				Explorer.RedoAction()
			end
		end)

		Explorer.UpdateActionBar()
	end

	Explorer.Data = function()
		local e = Settings.Explorer
		e.SearchHistory = e.SearchHistory or {}
		e.Favorites = e.Favorites or {}
		e.HiddenServices = e.HiddenServices or {}
		return e
	end

	Explorer.AddSearchHistory = function(text)
		if not text or text:match("^%s*$") then return end
		local history = Explorer.Data().SearchHistory
		for i = #history, 1, -1 do
			if history[i] == text then table.remove(history, i) end
		end
		table.insert(history, 1, text)
		while #history > 8 do table.remove(history) end
	end

	Explorer.RemoveSearchHistory = function(text)
		local history = Explorer.Data().SearchHistory
		for i = #history, 1, -1 do
			if history[i] == text then table.remove(history, i) end
		end
	end

	Explorer.ClearSearchHistory = function()
		local history = Explorer.Data().SearchHistory
		for i = #history, 1, -1 do table.remove(history, i) end
	end

	Explorer.HidePopup = function()
		local pp = Explorer.Popup
		if not pp then return end
		Explorer.Popup = nil
		if pp.CloseEvent then pp.CloseEvent:Disconnect() end
		pp.Gui:Destroy()
	end

	Explorer.ShowListPopup = function(opts)
		Explorer.HidePopup()
		local rows = opts.Rows
		if #rows == 0 then return end

		local hasDesc = false
		for _, row in ipairs(rows) do if row.Desc then hasDesc = true end end
		local W = hasDesc and 290 or 270
		local rowH = hasDesc and 42 or (Device.IsTouch and 34 or 26)
		local visible = math.min(#rows, 7)
		local footerH = opts.Footer and 34 or 0
		local H = 36 + visible * rowH + footerH + 8

		local gui = Instance.new("ScreenGui")
		gui.Name = "ListPopup"
		gui.ResetOnSpawn = false
		gui.DisplayOrder = Main.DisplayOrders.Menu

		local card = Instance.new("Frame")
		card.Name = "Main"
		card.Size = UDim2.new(0, W, 0, H)
		card.BackgroundColor3 = Skin.Panel
		card.BorderSizePixel = 0
		card.Parent = gui

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 10)
		corner.Parent = card

		local stroke = Instance.new("UIStroke")
		stroke.Color = SK(60)
		stroke.Parent = card

		local title = Instance.new("TextLabel")
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBold
		title.Text = opts.Title
		title.TextSize = 11
		title.TextColor3 = Skin.AccentLight
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Position = UDim2.new(0, 12, 0, 8)
		title.Size = UDim2.new(1, -24, 0, 16)
		title.Parent = card

		local list = Instance.new("ScrollingFrame")
		list.BackgroundTransparency = 1
		list.BorderSizePixel = 0
		list.Position = UDim2.new(0, 6, 0, 30)
		list.Size = UDim2.new(1, -12, 0, visible * rowH)
		list.CanvasSize = UDim2.new(0, 0, 0, 0)
		list.AutomaticCanvasSize = Enum.AutomaticSize.Y
		list.ScrollBarThickness = 3
		list.Parent = card

		local layout = Instance.new("UIListLayout")
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = list

		local function reopen()
			Explorer.HidePopup()
			if opts.Reopen then opts.Reopen() end
		end

		for i, row in ipairs(rows) do
			local holder = Instance.new("Frame")
			holder.LayoutOrder = i
			holder.BackgroundTransparency = 1
			holder.Size = UDim2.new(1, 0, 0, rowH)
			holder.Parent = list

			local main = Instance.new("TextButton")
			main.BackgroundColor3 = SK(52)
			main.BorderSizePixel = 0
			main.AutoButtonColor = true
			main.Font = Enum.Font.Gotham
			main.Text = "  " .. row.Text
			main.TextSize = 12
			main.TextColor3 = Skin.Text
			main.TextXAlignment = Enum.TextXAlignment.Left
			main.TextTruncate = Enum.TextTruncate.AtEnd
			main.Size = UDim2.new(1, opts.OnRemove and -(rowH + 2) or 0, 1, -2)
			local c1 = Instance.new("UICorner")
			c1.CornerRadius = UDim.new(0, 6)
			c1.Parent = main
			main.Activated:Connect(function()
				Explorer.HidePopup()
				if opts.OnPick then task.defer(opts.OnPick, row) end
			end)
			main.Parent = holder

			if row.Desc then
				main.Text = ""
				local function line(text, y, size, font, color)
					local label = Instance.new("TextLabel")
					label.BackgroundTransparency = 1
					label.Font = font
					label.Text = text
					label.TextSize = size
					label.TextColor3 = color
					label.TextXAlignment = Enum.TextXAlignment.Left
					label.TextTruncate = Enum.TextTruncate.AtEnd
					label.Position = UDim2.new(0, 10, 0, y)
					label.Size = UDim2.new(1, -20, 0, size + 3)
					label.Parent = main
				end
				line(row.Text, 5, 13, Enum.Font.GothamMedium, Skin.Text)
				line(row.Desc, 22, 11, Enum.Font.Gotham, SK(150))
			end

			if row.Sub then				local sub = Instance.new("TextLabel")
				sub.BackgroundTransparency = 1
				sub.Font = Enum.Font.Gotham
				sub.Text = row.Sub
				sub.TextSize = 10
				sub.TextColor3 = SK(100)
				sub.TextXAlignment = Enum.TextXAlignment.Right
				sub.Position = UDim2.new(0.55, 0, 0, 0)
				sub.Size = UDim2.new(0.45, -8, 1, 0)
				sub.Parent = main
			end

			if opts.OnRemove then
				local rm = Instance.new("TextButton")
				rm.BackgroundColor3 = SK(52)
				rm.BorderSizePixel = 0
				rm.Font = Enum.Font.GothamBold
				rm.Text = "×"
				rm.TextSize = 16
				rm.TextColor3 = Skin.Danger
				rm.Position = UDim2.new(1, -rowH, 0, 0)
				rm.Size = UDim2.new(0, rowH, 1, -2)
				local c2 = Instance.new("UICorner")
				c2.CornerRadius = UDim.new(0, 6)
				c2.Parent = rm
				rm.Activated:Connect(function()
					opts.OnRemove(row)
					reopen()
				end)
				rm.Parent = holder
			end
		end

		if opts.Footer then
			local foot = Instance.new("TextButton")
			foot.BackgroundColor3 = SK(60)
			foot.BorderSizePixel = 0
			foot.Font = Enum.Font.Gotham
			foot.Text = opts.Footer.Text
			foot.TextSize = 12
			foot.TextColor3 = Skin.Text
			foot.Position = UDim2.new(0, 8, 1, -34)
			foot.Size = UDim2.new(1, -16, 0, 28)
			local c3 = Instance.new("UICorner")
			c3.CornerRadius = UDim.new(0, 6)
			c3.Parent = foot
			foot.Activated:Connect(function()
				Explorer.HidePopup()
				opts.Footer.OnClick()
			end)
			foot.Parent = card
		end

		local viewX, viewY = Main.Mouse.ViewSizeX, Main.Mouse.ViewSizeY
		local anchor = opts.Anchor
		if not anchor then
			local win = Explorer.Window.GuiElems.Main
			anchor = Vector2.new(win.AbsolutePosition.X + win.AbsoluteSize.X / 2 - W / 2, win.AbsolutePosition.Y + 40)
		end
		local x = math.clamp(anchor.X, 6, math.max(6, viewX - W - 6))
		local y = math.clamp(anchor.Y, 6, math.max(6, viewY - H - 6))
		card.Position = UDim2.new(0, x, 0, y)

		Lib.ShowGui(gui)

		local pp = {Gui = gui}
		Explorer.Popup = pp
		local closable = false
		pp.CloseEvent = Resources.Connect(service.UserInputService.InputBegan, function(input)
			if not closable then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				if not Lib.CheckMouseInGui(card) then Explorer.HidePopup() end
			end
		end)
		task.delay(0.2, function() closable = true end)
	end

	local function pathOf(obj)
		local names,indexes,classes = {},{},{}
		local cur = obj
		while cur and cur ~= game do
			local position = 0
			if cur.Parent then
				for _, sibling in ipairs(cur.Parent:GetChildren()) do
					if sibling.Name == cur.Name and sibling.ClassName == cur.ClassName then
						position += 1
						if sibling == cur then break end
					end
				end
			end
			table.insert(names, 1, cur.Name)
			table.insert(indexes, 1, position)
			table.insert(classes, 1, cur.ClassName)
			cur = cur.Parent
		end
		if cur ~= game then return nil end
		return names,indexes,classes
	end

	local function resolvePath(names,indexes,classes)
		local cur = game
		for depth, n in ipairs(names) do
			local found
			if indexes and classes then
				local position = 0
				for _, child in ipairs(cur:GetChildren()) do
					if child.Name == n and child.ClassName == classes[depth] then
						position += 1
						if position == indexes[depth] then found = child break end
					end
				end
			else
				found = cur:FindFirstChild(n)
			end
			if not found then return nil, cur, depth end
			cur = found
		end
		return cur
	end

	local function favoriteKey(names,indexes)
		local key = table.concat(names, "\1")
		if indexes then key = key .. "\2" .. table.concat(indexes, ",") end
		return key
	end

	Explorer.GoToInstance = function(inst)
		local node = nodes[inst]
		if not node then return false end
		Explorer.ViewNode(node)
		selection:Set(node)
		selection.Piviot = node
		return true
	end

	local function findFavorite(obj)
		local names,indexes = pathOf(obj)
		if not names then return nil end
		local key,plain = favoriteKey(names,indexes),favoriteKey(names)
		local favs = Explorer.Data().Favorites
		for i = #favs, 1, -1 do
			local fav = favs[i]
			if favoriteKey(fav.Path,fav.Index) == (fav.Index and key or plain) then return i end
		end
		return nil
	end

	Explorer.IsFavorite = function(obj)
		return findFavorite(obj) ~= nil
	end

	Explorer.ToggleFavorite = function(obj)
		local names,indexes,classes = pathOf(obj)
		if not names then return end
		local favs = Explorer.Data().Favorites
		local existing = findFavorite(obj)
		if existing then
			table.remove(favs, existing)
			return
		end
		table.insert(favs, {Name = obj.Name, Class = obj.ClassName, Path = names, Index = indexes, Classes = classes})
	end

	Explorer.OpenFavorites = function()
		local favs = Explorer.Data().Favorites
		if #favs == 0 then
			Main.Notify("Aún no tienes favoritos. Usa ★ Favorito en Acciones rápidas.")
			return
		end
		local rows = {}
		for _, fav in ipairs(favs) do
			table.insert(rows, {Text = fav.Name, Sub = fav.Class, Fav = fav})
		end
		Explorer.ShowListPopup({
			Title = "Favoritos",
			Rows = rows,
			OnPick = function(row)
				local inst, container, depth = resolvePath(row.Fav.Path,row.Fav.Index,row.Fav.Classes)
				if inst then
					Explorer.GoToInstance(inst)
					return
				end
				local wantedName = row.Fav.Path[depth]
				local wantedClass = row.Fav.Classes and row.Fav.Classes[depth]
				local candidates = {}
				for _, child in ipairs(container:GetChildren()) do
					if #candidates < 12 and (child.Name == wantedName or child.ClassName == wantedClass) then
						candidates[#candidates + 1] = {Text = child.Name, Sub = child.ClassName, Inst = child}
					end
				end
				if #candidates == 0 then
					Main.Notify("El favorito \u{00ab}" .. row.Fav.Name .. "\u{00bb} ya no existe.")
				else
					task.defer(Explorer.ShowListPopup, {
						Title = "No est\u{00e1} exacto \u{00b7} \u{00bf}es alguno de estos?",
						Rows = candidates,
						OnPick = function(candidate) Explorer.GoToInstance(candidate.Inst) end
					})
				end
			end,
			OnRemove = function(row)
				for i = #favs, 1, -1 do
					if favs[i] == row.Fav then table.remove(favs, i) end
				end
			end,
			Reopen = Explorer.OpenFavorites
		})
	end

	local preset
	local presetSkip = {
		Name = true, Parent = true, Archivable = true, CFrame = true, Position = true, Orientation = true,
		Rotation = true, WorldCFrame = true, WorldPosition = true, WorldOrientation = true, WorldPivot = true,
		PivotOffset = true, Origin = true, BrickColor = true, brickColor = true
	}

	Explorer.CopyProperties = function()
		local list = selection.List
		if #list ~= 1 then return Main.Notify("Elige un solo objeto para copiar sus propiedades.") end
		local obj = list[1].Obj
		local values, count = {}, 0
		local class = API.Classes[obj.ClassName]
		while class do
			local ok, props = pcall(Properties.GetIndexableProps, obj, class)
			if ok and props then
				for _, prop in ipairs(props) do
					local tags, name = prop.Tags, prop.Name
					if not (tags.ReadOnly or tags.Hidden or tags.NotScriptable or tags.Deprecated or presetSkip[name])
						and prop.ValueType.Category ~= "Class" and name:match("^%u") and not values[name] then
						local got, value = pcall(function() return obj[name] end)
						if got and value ~= nil then
							values[name] = {value}
							count += 1
						end
					end
				end
			end
			class = class.Superclass
		end
		preset = {From = obj.Name, Values = values, Excluded = {}}
		Main.Notify("Copiadas " .. count .. " propiedades de " .. obj.Name .. ".", "ok")
	end

	local function planProperties(targets)
		local plan = {}
		for name, box in pairs(preset.Values) do
			local value = box[1]
			local changes = {}
			for _, obj in ipairs(targets) do
				local ok, old = pcall(function() return obj[name] end)
				if ok and typeof(old) == typeof(value) and old ~= value then
					changes[#changes + 1] = {obj, old}
				end
			end
			if #changes > 0 then plan[#plan + 1] = {Name = name, Value = value, Changes = changes} end
		end
		table.sort(plan, function(a, b) return a.Name < b.Name end)
		return plan
	end

	local function applyProperties(plan)
		local done, failed = {}, 0
		for _, entry in ipairs(plan) do
			if not preset.Excluded[entry.Name] then
				for _, change in ipairs(entry.Changes) do
					local obj = change[1]
					if pcall(function() obj[entry.Name] = entry.Value end) then
						done[#done + 1] = {obj, entry.Name, change[2], entry.Value}
					else
						failed += 1
					end
				end
			end
		end
		if #done > 0 then
			local function write(index, from, to, step)
				local failedWrites = 0
				for i = from, to, step do
					if not pcall(function() done[i][1][done[i][2]] = done[i][index] end) then failedWrites += 1 end
				end
				Properties.Refresh()
				return failedWrites
			end
			Explorer.PushHistory({
				Count = #done,
				Undo = function() return write(3, #done, 1, -1) end,
				Redo = function() return write(4, 1, #done, 1) end
			})
			Properties.Refresh()
		end
		Main.Notify("Aplicados " .. #done .. " cambios" .. (failed > 0 and (", " .. failed .. " no se pudieron") or "") .. ".", "ok")
	end

	Explorer.PasteProperties = function()
		if not preset then return Main.Notify("Primero usa \u{00ab}Copiar props\u{00bb} en un objeto.") end
		local targets = {}
		for _, node in ipairs(selection.List) do targets[#targets + 1] = node.Obj end
		if #targets == 0 then return end
		local plan = planProperties(targets)
		if #plan == 0 then return Main.Notify("No hay nada distinto que aplicar.") end

		local function show()
			local rows = {}
			for _, entry in ipairs(plan) do
				rows[#rows + 1] = {
					Text = (preset.Excluded[entry.Name] and "[no] " or "[s\u{00ed}] ") .. entry.Name,
					Sub = tostring(entry.Value) .. " \u{00b7} " .. #entry.Changes .. " obj.",
					Key = entry.Name
				}
			end
			Explorer.ShowListPopup({
				Title = "Cambios desde " .. preset.From,
				Rows = rows,
				OnPick = function(row)
					preset.Excluded[row.Key] = (not preset.Excluded[row.Key]) or nil
					task.defer(show)
				end,
				Footer = {Text = "Aplicar", OnClick = function()
					Explorer.HidePopup()
					applyProperties(plan)
				end}
			})
		end
		show()
	end

	Explorer.ShowStats = function()
		local list = selection.List
		if #list == 0 then return end
		local root = list[1].Obj
		local all, cut = collectDescendants(root, 50000)
		if #all == 0 then return Main.Notify("No hay nada dentro para contar.") end

		local byClass = {}
		for _, obj in ipairs(all) do
			local got, class = pcall(function() return obj.ClassName end)
			if got then
				byClass[class] = byClass[class] or {}
				table.insert(byClass[class], obj)
			end
		end
		local rows = {}
		for class, objects in pairs(byClass) do
			rows[#rows + 1] = {Text = class, Sub = tostring(#objects), Objects = objects}
		end
		table.sort(rows, function(a, b)
			if #a.Objects ~= #b.Objects then return #a.Objects > #b.Objects end
			return a.Text < b.Text
		end)

		Explorer.ShowListPopup({
			Title = (cut and "M\u{00e1}s de " or "") .. #all .. " objetos en " .. tostring(root),
			Rows = rows,
			OnPick = function(row)
				local picked = {}
				for _, obj in ipairs(row.Objects) do
					if nodes[obj] then picked[#picked + 1] = nodes[obj] end
					if #picked >= 200 then break end
				end
				if #picked == 0 then return end
				Explorer.ViewNode(picked[1])
				selection:SetTable(picked)
				Main.Notify("Seleccionados " .. #picked .. " de " .. #row.Objects .. " " .. row.Text .. ".", "ok")
			end
		})
	end

	Explorer.ShowApi = function(mode)
		local list = selection.List
		if #list == 0 then return end
		local obj = list[1].Obj
		local first = API and API.Classes[obj.ClassName]
		if not first then return Main.Notify("No tengo datos de la API para esta clase.") end
		mode = mode or 1

		local kinds = {{"Properties", "Propiedades"}, {"Functions", "M\u{00e9}todos"}, {"Events", "Eventos"}}
		local field, label = kinds[mode][1], kinds[mode][2]
		local rows, seen, chain = {}, {}, {}
		local class = first
		while class do
			chain[#chain + 1] = class.Name
			for _, member in ipairs(class[field] or {}) do
				if not seen[member.Name] then
					seen[member.Name] = true
					local text, info = member.Name, {}
					if mode == 1 then
						info[1] = member.ValueType and member.ValueType.Name or "?"
					else
						local params = {}
						for _, p in ipairs(member.Parameters or {}) do params[#params + 1] = p.Name .. ": " .. p.Type end
						text = member.Name .. "(" .. table.concat(params, ", ") .. ")"
						if mode == 2 then info[1] = "devuelve " .. tostring(member.ReturnType) end
					end
					info[#info + 1] = "de " .. class.Name
					local tags = member.Tags or {}
					if tags.ReadOnly then info[#info + 1] = "solo lectura" end
					if tags.Deprecated then info[#info + 1] = "obsoleto" end
					if tags.Hidden then info[#info + 1] = "oculto" end
					if tags.Yields then info[#info + 1] = "espera" end
					rows[#rows + 1] = {Text = text, Desc = table.concat(info, " \u{00b7} "), Name = member.Name}
				end
			end
			class = class.Superclass
		end
		table.sort(rows, function(a, b) return a.Name < b.Name end)

		local nextMode = mode % #kinds + 1
		if #rows == 0 then rows[1] = {Text = "Sin " .. label:lower(), Desc = table.concat(chain, " > ")} end
		Explorer.ShowListPopup({
			Title = first.Name .. " \u{00b7} " .. label .. " (" .. #rows .. ")",
			Rows = rows,
			OnPick = function(row)
				if row.Name and env.setclipboard then
					env.setclipboard(row.Name)
					Main.Notify("Copiado: " .. row.Name, "ok")
				end
			end,
			Footer = {Text = "Ver " .. kinds[nextMode][2]:lower(), OnClick = function()
				Explorer.HidePopup()
				task.defer(Explorer.ShowApi, nextMode)
			end}
		})
	end

	Explorer.PlanProperties = planProperties
	Explorer.ApplyProperties = applyProperties

	local function relationsOf(inst)
		local out = {}
		local function is(class)
			local ok, result = pcall(inst.IsA, inst, class)
			return ok and result
		end
		local function add(prop, optional)
			local ok, target = pcall(function() return inst[prop] end)
			if ok and not (optional and target == nil) then out[#out + 1] = {Prop = prop, Target = target} end
		end
		if is("ObjectValue") then add("Value") end
		if is("WeldConstraint") or is("JointInstance") then add("Part0") add("Part1") end
		if is("Constraint") or is("Beam") or is("Trail") then add("Attachment0") add("Attachment1") end
		if is("Model") then add("PrimaryPart", true) end
		return out
	end

	local function isBroken(target)
		if target == nil then return true end
		local ok, inside = pcall(function() return target:IsDescendantOf(game) end)
		return not ok or not (inside or nilMap[target])
	end

	Explorer.RelationsOf = relationsOf
	Explorer.IsBroken = isBroken

	Explorer.ShowRelations = function(mode)
		local list = selection.List
		if #list ~= 1 then return Main.Notify("Elige un solo objeto para ver sus relaciones.") end
		local obj = list[1].Obj
		mode = mode or 1
		local titles = {"Dentro de la selecci\u{00f3}n", "Qui\u{00e9}n apunta a este objeto", "Solo relaciones rotas"}

		local scope = obj
		if mode == 2 then
			while scope.Parent and scope.Parent ~= game and scope.Parent.Parent ~= game do scope = scope.Parent end
		end
		local items, cut = collectDescendants(scope, mode == 2 and 8000 or 3000)
		table.insert(items, 1, scope)

		local rows = {}
		for _, inst in ipairs(items) do
			for _, relation in ipairs(relationsOf(inst)) do
				local broken = isBroken(relation.Target)
				local wanted = (mode == 1) or (mode == 2 and relation.Target == obj) or (mode == 3 and broken)
				if wanted and #rows < 200 then
					local target = relation.Target and relation.Target.Name or "nada"
					rows[#rows + 1] = {
						Text = inst.Name .. " \u{00b7} " .. relation.Prop,
						Desc = "apunta a " .. target .. (broken and " \u{00b7} roto o vac\u{00ed}o" or ""),
						From = inst
					}
				end
			end
		end
		if #rows == 0 then rows[1] = {Text = "No encontr\u{00e9} relaciones", Desc = titles[mode]} end

		local nextMode = mode % #titles + 1
		Explorer.ShowListPopup({
			Title = titles[mode] .. " (" .. #rows .. (cut and ", parcial" or "") .. ")",
			Rows = rows,
			OnPick = function(row) if row.From then Explorer.GoToInstance(row.From) end end,
			Footer = {Text = "Ver: " .. titles[nextMode]:lower(), OnClick = function()
				Explorer.HidePopup()
				task.defer(Explorer.ShowRelations, nextMode)
			end}
		})
	end

	local exportKinds = {
		{"Rutas de la selecci\u{00f3}n", "rutas"},
		{"Propiedades del objeto", "propiedades"},
		{"Atributos del objeto", "atributos"},
		{"Resultados de la b\u{00fa}squeda", "busqueda"},
		{"Estados guardados", "estados"},
	}

	local function buildExport(kind, asJson)
		local lines, data = {}, {}
		local first = selection.List[1] and selection.List[1].Obj
		if kind == "rutas" then
			for _, obj in ipairs(Explorer.TopSelection()) do
				local ok, path = pcall(obj.GetFullName, obj)
				if ok then lines[#lines + 1] = path data[#data + 1] = path end
			end
		elseif kind == "propiedades" and first then
			local class = API.Classes[first.ClassName]
			while class do
				local ok, props = pcall(Properties.GetIndexableProps, first, class)
				if ok and props then
					for _, prop in ipairs(props) do
						if not (prop.Tags.Hidden or prop.Tags.NotScriptable) and not data[prop.Name] then
							local got, value = pcall(function() return first[prop.Name] end)
							if got then
								data[prop.Name] = tostring(value)
								lines[#lines + 1] = prop.Name .. " = " .. typeof(value) .. ": " .. tostring(value)
							end
						end
					end
				end
				class = class.Superclass
			end
			table.sort(lines)
		elseif kind == "atributos" and first then
			local ok, attributes = pcall(first.GetAttributes, first)
			if ok then
				for name, value in pairs(attributes) do
					data[name] = tostring(value)
					lines[#lines + 1] = name .. " = " .. typeof(value) .. ": " .. tostring(value)
				end
				table.sort(lines)
			end
		elseif kind == "busqueda" then
			for node in pairs(searchResults) do
				if #lines < 5000 and node.Obj and node.Obj ~= game then
					local ok, path = pcall(node.Obj.GetFullName, node.Obj)
					if ok then lines[#lines + 1] = path data[#data + 1] = path end
				end
			end
			table.sort(lines)
			table.sort(data)
		elseif kind == "estados" and Explorer.Snaps and Explorer.Snaps.Export then
			lines = Explorer.Snaps.Export()
			data = lines
		end

		if asJson then
			local ok, encoded = pcall(service.HttpService.JSONEncode, service.HttpService, data)
			return ok and encoded or "[]", #lines
		end
		return table.concat(lines, "\n"), #lines
	end

	Explorer.BuildExport = buildExport

	Explorer.ShowExport = function(kind, asJson)
		if not kind then
			local rows = {}
			for _, item in ipairs(exportKinds) do rows[#rows + 1] = {Text = item[1], Kind = item[2]} end
			return Explorer.ShowListPopup({
				Title = "\u{00bf}Qu\u{00e9} quieres exportar?",
				Rows = rows,
				OnPick = function(row) task.defer(Explorer.ShowExport, row.Kind, false) end
			})
		end

		local text, count = buildExport(kind, asJson)
		if count == 0 then return Main.Notify("No hay nada que exportar de eso.") end
		local trimmed = false
		if #text > 2000000 then
			text = text:sub(1, 2000000)
			trimmed = true
		end
		local kilobytes = math.max(1, math.floor(#text / 1024))

		local rows = {
			{Text = "Copiar al portapapeles", Run = function()
				if not env.setclipboard then return Main.Notify("Tu ejecutor no permite copiar.") end
				env.setclipboard(text)
				Main.Notify("Copiado: " .. count .. " l\u{00ed}neas.", "ok")
			end},
			{Text = "Guardar archivo", Desc = "Carpeta de este juego", Run = function()
				local path, problem, renamed = Lib.SaveToGame(kind .. "_" .. os.date("%H%M%S"), "Exportar", text, asJson and "json" or "txt")
				if path then
					Main.Notify("Guardado en " .. path .. (renamed and " (se a\u{00f1}adi\u{00f3} un n\u{00fa}mero)" or ""), "ok")
				else
					Main.Notify(problem or "No se pudo guardar el archivo.", "error")
				end
			end},
			{Text = "Formato: " .. (asJson and "JSON" or "texto") .. " (toca para cambiar)", Run = function()
				task.defer(Explorer.ShowExport, kind, not asJson)
			end},
		}
		local shown = 0
		for line in text:gmatch("[^\n]+") do
			shown += 1
			if shown > 8 then break end
			rows[#rows + 1] = {Text = line:sub(1, 90)}
		end

		Explorer.ShowListPopup({
			Title = "Vista previa \u{00b7} " .. count .. " l\u{00ed}neas \u{00b7} " .. kilobytes .. " KB" .. (kilobytes > 200 and " (grande)" or "") .. (trimmed and " (recortado)" or ""),
			Rows = rows,
			OnPick = function(row) if row.Run then row.Run() end end
		})
	end

	Explorer.ShowServiceFilter = function()
		local hidden = Explorer.Data().HiddenServices
		local rows = {}
		for _, node in ipairs(nodes[game]) do
			if not node.Del then
				local class = node.Obj.ClassName
				rows[#rows + 1] = {Text = (hidden[class] and "[oculto] " or "[visible] ") .. class, Class = class}
			end
		end
		table.sort(rows, function(a, b) return a.Class < b.Class end)
		Explorer.ShowListPopup({
			Title = "Servicios del árbol",
			Rows = rows,
			OnPick = function(row)
				hidden[row.Class] = (not hidden[row.Class]) or nil
				Explorer.ForceUpdate()
				task.defer(Explorer.ShowServiceFilter)
			end,
			Footer = {Text = "Mostrar todos", OnClick = function()
				table.clear(hidden)
				Explorer.ForceUpdate()
			end}
		})
	end

	Explorer.StartPickUI = function()
		if Explorer.PickGui then return end
		Explorer.HideQuickActions()
		Explorer.HidePopup()

		local gui = Instance.new("ScreenGui")
		gui.ResetOnSpawn = false
		gui.DisplayOrder = Main.DisplayOrders.Menu
		Explorer.PickGui = gui

		local catcher = Instance.new("TextButton")
		catcher.BackgroundTransparency = 1
		catcher.Text = ""
		catcher.Size = UDim2.new(1, 0, 1, 0)
		catcher.Parent = gui

		local cancel = Instance.new("TextButton")
		cancel.AnchorPoint = Vector2.new(0.5, 0)
		cancel.Position = UDim2.new(0.5, 0, 0, 8)
		cancel.Size = UDim2.new(0, 300, 0, 34)
		cancel.BackgroundColor3 = Skin.Accent
		cancel.BorderSizePixel = 0
		cancel.Font = Enum.Font.GothamBold
		cancel.TextSize = 12
		cancel.TextColor3 = Color3.new(1, 1, 1)
		cancel.Text = "Toca un elemento de la pantalla (aquí: cancelar)"
		cancel.ZIndex = 2
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = cancel
		cancel.Parent = gui

		local function close()
			Explorer.PickGui = nil
			gui:Destroy()
		end
		cancel.Activated:Connect(close)

		local function isOwn(obj)
			local screen = obj:FindFirstAncestorWhichIsA("LayerCollector")
			return screen ~= nil and screen.Name:sub(1, 5) == "_DPP_"
		end

		catcher.Activated:Connect(function(input)
			if not input then return end
			local x, y = input.Position.X, input.Position.Y
			close()

			local visibleOnes, containers = {}, {}
			local function collect(getContainer)
				pcall(function()
					for _, obj in ipairs(getContainer():GetGuiObjectsAtPosition(x, y)) do
						if not isOwn(obj) and nodes[obj] then
							local drawn = obj.BackgroundTransparency < 1 or obj:IsA("ImageLabel") or obj:IsA("ImageButton")
								or ((obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) and obj.Text ~= "")
							table.insert(drawn and visibleOnes or containers, obj)
						end
					end
				end)
			end
			collect(function() return service.Players.LocalPlayer:FindFirstChildOfClass("PlayerGui") end)
			collect(function() return service.CoreGui end)

			local rows = {}
			for _, group in ipairs({visibleOnes, containers}) do
				for _, obj in ipairs(group) do
					if #rows < 12 then table.insert(rows, {Text = obj.Name, Sub = obj.ClassName, Inst = obj}) end
				end
			end
			if #rows == 0 then
				Main.Notify("No se encontró ninguna interfaz en ese punto.")
				return
			end
			Explorer.GoToInstance(rows[1].Inst)
			Main.Notify("Elegido: " .. rows[1].Text .. " (" .. rows[1].Sub .. ")", "ok")
			if #rows > 1 then
				Explorer.ShowListPopup({
					Title = "Lo que hay en ese punto",
					Rows = rows,
					OnPick = function(row) Explorer.GoToInstance(row.Inst) end
				})
			end
		end)

		Lib.ShowGui(gui)
	end

	Explorer.InitNavigation = function()
		local content = Explorer.Window.GuiElems.Content

		Explorer.NavHeight = 22

		local strip = Instance.new("Frame")
		strip.Name = "Navigation"
		strip.AnchorPoint = Vector2.new(0, 1)
		strip.Position = UDim2.new(0, 0, 1, -16)
		strip.Size = UDim2.new(1, -16, 0, 22)
		strip.BackgroundColor3 = Skin.Panel
		strip.BorderSizePixel = 0
		strip.ZIndex = 4
		strip.Parent = content

		local function navButton(text, x, width, action)
			local b = Instance.new("TextButton")
			b.BackgroundColor3 = SK(52)
			b.BorderSizePixel = 0
			b.Font = Enum.Font.GothamBold
			b.Text = text
			b.TextSize = 11
			b.TextColor3 = Skin.Text
			b.Position = UDim2.new(0, x, 0, 1)
			b.Size = UDim2.new(0, width, 1, -2)
			b.ZIndex = 5
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 4)
			corner.Parent = b
			b.Activated:Connect(action)
			b.Parent = strip
			return b
		end

		local visited, position = {}, 0
		local back, forward

		local function paint()
			back.TextTransparency = position > 1 and 0 or 0.6
			forward.TextTransparency = position < #visited and 0 or 0.6
		end

		Explorer.NavStep = function(direction)
			local target = position + direction
			while visited[target] do
				if nodes[visited[target]] then
					position = target
					Explorer.GoToInstance(visited[target])
					break
				end
				target += direction
			end
			paint()
		end

		back = navButton("<", 2, 28, function() Explorer.NavStep(-1) end)
		forward = navButton(">", 32, 28, function() Explorer.NavStep(1) end)
		navButton("Servicios", 62, 68, function() Explorer.ShowServiceFilter() end)
		paint()

		selection.Changed:Connect(function()
			local list = selection.List
			if #list ~= 1 then return end
			local obj = list[1].Obj
			if visited[position] == obj then return end
			for i = #visited, position + 1, -1 do visited[i] = nil end
			table.insert(visited, obj)
			if #visited > 50 then table.remove(visited, 1) end
			position = #visited
			paint()
		end)

		local bar = Instance.new("ScrollingFrame")
		bar.Name = "Breadcrumb"
		bar.AnchorPoint = Vector2.new(0, 1)
		bar.Position = UDim2.new(0, 134, 1, -1)
		bar.Size = UDim2.new(1, -134, 0, 20)
		bar.BackgroundColor3 = Skin.Panel
		bar.BackgroundTransparency = 0.1
		bar.BorderSizePixel = 0
		bar.ScrollBarThickness = 0
		bar.ScrollingDirection = Enum.ScrollingDirection.X
		bar.CanvasSize = UDim2.new(0, 0, 0, 0)
		bar.AutomaticCanvasSize = Enum.AutomaticSize.X
		bar.ZIndex = 4
		bar.Visible = false
		bar.Parent = strip

		local layout = Instance.new("UIListLayout")
		layout.FillDirection = Enum.FillDirection.Horizontal
		layout.VerticalAlignment = Enum.VerticalAlignment.Center
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = bar

		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, 4)
		padding.PaddingRight = UDim.new(0, 4)
		padding.Parent = bar

		Explorer.UpdateBreadcrumb = function()
			for _, child in ipairs(bar:GetChildren()) do
				if child:IsA("GuiObject") then child:Destroy() end
			end
			local sList = selection.List
			if Settings.Explorer.Breadcrumb == false or #sList ~= 1 then
				bar.Visible = false
				return
			end

			local chain = {}
			local cur = sList[1].Obj
			while cur and #chain < 14 do
				table.insert(chain, 1, cur)
				if cur == game then break end
				cur = cur.Parent
			end

			local order = 0
			for i, inst in ipairs(chain) do
				if i > 1 then
					order = order + 1
					local sep = Instance.new("TextLabel")
					sep.LayoutOrder = order
					sep.BackgroundTransparency = 1
					sep.Font = Enum.Font.Gotham
					sep.Text = "›"
					sep.TextSize = 12
					sep.TextColor3 = SK(100)
					sep.ZIndex = 5
					sep.Size = UDim2.new(0, 8, 1, 0)
					sep.Parent = bar
				end
				order = order + 1
				local b = Instance.new("TextButton")
				b.LayoutOrder = order
				b.BackgroundTransparency = 1
				b.AutomaticSize = Enum.AutomaticSize.X
				b.Size = UDim2.new(0, 0, 1, 0)
				b.Font = Enum.Font.Gotham
				b.Text = inst == game and "game" or inst.Name
				b.TextSize = 11
				b.TextColor3 = (i == #chain) and Skin.AccentLight or Skin.Text
				b.ZIndex = 5
				local pad = Instance.new("UIPadding")
				pad.PaddingLeft = UDim.new(0, 3)
				pad.PaddingRight = UDim.new(0, 3)
				pad.Parent = b
				b.Activated:Connect(function() Explorer.GoToInstance(inst) end)
				b.Parent = bar
			end

			bar.Visible = true
			task.defer(function()
				bar.CanvasPosition = Vector2.new(bar.AbsoluteCanvasSize.X, 0)
			end)
		end

		selection.Changed:Connect(Explorer.UpdateBreadcrumb)
		Explorer.UpdateBreadcrumb()
	end

	local function fmt(v)
		local t = typeof(v)
		if t == "number" then
			if v % 1 == 0 then return tostring(v) end
			local str = string.format("%.3f", v)
			str = str:gsub("0+$", "")
			str = str:gsub("%.$", "")
			return str
		elseif t == "Vector3" then
			return fmt(v.X) .. ", " .. fmt(v.Y) .. ", " .. fmt(v.Z)
		elseif t == "Vector2" then
			return fmt(v.X) .. ", " .. fmt(v.Y)
		elseif t == "UDim2" then
			return "{" .. fmt(v.X.Scale) .. ", " .. fmt(v.X.Offset) .. "}, {" .. fmt(v.Y.Scale) .. ", " .. fmt(v.Y.Offset) .. "}"
		elseif t == "Color3" then
			return math.floor(v.R * 255 + 0.5) .. ", " .. math.floor(v.G * 255 + 0.5) .. ", " .. math.floor(v.B * 255 + 0.5)
		elseif t == "CFrame" then
			return "pos " .. fmt(v.Position)
		elseif t == "Instance" then
			return v:GetFullName()
		elseif t == "string" then
			return #v > 90 and (v:sub(1, 90) .. "…") or v
		elseif t == "nil" then
			return "nil"
		end
		return tostring(v)
	end

	local function make(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props or {}) do o[k] = v end
		if parent then o.Parent = parent end
		return o
	end

	local function round(inst, r)
		return make("UICorner", {CornerRadius = UDim.new(0, r or 8)}, inst)
	end

	local function outline(inst, color, transparency)
		return make("UIStroke", {Color = color or SK(70), Transparency = transparency or 0.4, Thickness = 1}, inst)
	end

	local function pad(inst, l, r, t, b)
		return make("UIPadding", {PaddingLeft = UDim.new(0, l), PaddingRight = UDim.new(0, r), PaddingTop = UDim.new(0, t), PaddingBottom = UDim.new(0, b)}, inst)
	end

	local function plural(n, one, many)
		return n == 1 and one or many
	end

	local function commas(n)
		local s = tostring(math.floor(n))
		local r = s:reverse():gsub("(%d%d%d)", "%1,")
		r = r:reverse()
		r = r:gsub("^,", "")
		return r
	end

	local friendlyClasses = {
		Part = "Parte", MeshPart = "Parte con forma", UnionOperation = "Unión de partes", WedgePart = "Parte en cuña",
		TrussPart = "Escalera de metal", SpawnLocation = "Punto de aparición", Seat = "Asiento", VehicleSeat = "Asiento de vehículo",
		Model = "Modelo", Folder = "Carpeta", Script = "Script", LocalScript = "Script local", ModuleScript = "Módulo de código",
		RemoteEvent = "Mensaje cliente-servidor", RemoteFunction = "Pregunta cliente-servidor", UnreliableRemoteEvent = "Mensaje rápido cliente-servidor",
		BindableEvent = "Mensaje interno", BindableFunction = "Pregunta interna", Humanoid = "Humanoide (personaje)", Sound = "Sonido",
		Animation = "Animación", Decal = "Calcomanía", Texture = "Textura", ScreenGui = "Pantalla de interfaz", Frame = "Marco de interfaz",
		TextLabel = "Texto de interfaz", TextButton = "Botón de texto", TextBox = "Cuadro de texto", ImageLabel = "Imagen de interfaz",
		ImageButton = "Botón de imagen", ScrollingFrame = "Marco con scroll", UIListLayout = "Lista automática", UIGridLayout = "Cuadrícula automática",
		UICorner = "Esquinas redondeadas", UIPadding = "Margen", UIStroke = "Contorno", UIGradient = "Degradado",
		StringValue = "Valor de texto", IntValue = "Valor entero", NumberValue = "Valor numérico", BoolValue = "Valor sí o no",
		ObjectValue = "Valor de objeto", Color3Value = "Valor de color", Vector3Value = "Valor de posición", CFrameValue = "Valor de posición y giro",
		Tool = "Herramienta", Accessory = "Accesorio", Camera = "Cámara", Lighting = "Iluminación", Players = "Jugadores", Player = "Jugador",
		Workspace = "Mundo del juego", ReplicatedStorage = "Almacén compartido", ServerStorage = "Almacén del servidor", StarterGui = "Interfaz inicial",
		StarterPack = "Mochila inicial", SoundService = "Servicio de sonido", Teams = "Equipos", Team = "Equipo", Weld = "Soldadura",
		WeldConstraint = "Soldadura", Attachment = "Punto de anclaje", ParticleEmitter = "Partículas", Fire = "Fuego", Smoke = "Humo",
		Sparkles = "Destellos", PointLight = "Luz puntual", SpotLight = "Luz de foco", SurfaceLight = "Luz de superficie",
		BillboardGui = "Cartel flotante", SurfaceGui = "Pantalla en superficie", ClickDetector = "Detector de clic",
		ProximityPrompt = "Aviso de cercanía", TouchTransmitter = "Sensor de toque", Explosion = "Explosión", ForceField = "Escudo",
		Configuration = "Configuración", Highlight = "Resaltado", Beam = "Rayo", Trail = "Estela", Terrain = "Terreno",
		BodyVelocity = "Empuje", BodyPosition = "Fuerza hacia un punto", BodyGyro = "Estabilizador", Motor6D = "Articulación",
		Shirt = "Camisa", Pants = "Pantalón", Animator = "Animador", CoreGui = "Interfaz de Roblox", CorePackages = "Paquetes de Roblox",
	}

	local function friendlyClass(cn)
		return friendlyClasses[cn] or cn
	end

	local friendlyProps = {
		Position = "Posición", Size = "Tamaño", Transparency = "Transparencia", Anchored = "Anclado", CanCollide = "Choca con cosas",
		Color = "Color", Visible = "Visible", BackgroundTransparency = "Transparencia del fondo", Value = "Valor", Enabled = "Activado",
		Disabled = "Desactivado", Name = "Nombre", Parent = "Ubicación", Health = "Vida", MaxHealth = "Vida máxima", WalkSpeed = "Velocidad",
		JumpPower = "Salto", Text = "Texto", Material = "Material", Reflectance = "Reflejo", Volume = "Volumen", Playing = "Reproduciendo",
		TimePosition = "Momento del audio", Brightness = "Brillo", Range = "Alcance", CFrame = "Posición y giro", Rotation = "Giro",
		Orientation = "Orientación", Massless = "Sin peso", CanTouch = "Detecta toques", CanQuery = "Detectable", Locked = "Bloqueado",
		BrickColor = "Color de ladrillo", Shape = "Forma", ZIndex = "Capa", Active = "Activo", TextColor3 = "Color del texto",
	}

	local function friendlyProp(p)
		if p:sub(1, 1) == "@" then return "dato extra «" .. p:sub(2) .. "»" end
		return friendlyProps[p] or p
	end

	local function friendlyValue(v)
		if v == "true" then return "sí" elseif v == "false" then return "no" elseif v == "nil" then return "nada" end
		return v
	end

	local function whereIs(obj)
		local names, cur = {}, obj
		while cur and cur ~= game do
			table.insert(names, 1, cur.Name)
			cur = cur.Parent
		end
		if cur ~= game then return "Fuera del juego (sin padre)" end
		return table.concat(names, " › ")
	end

	local function textLabel(text, color, size, bold)
		return make("TextLabel", {
			BackgroundTransparency = 1, Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham, Text = text, TextSize = size,
			TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y
		})
	end

	local function softButton(text, kind)
		local primary = kind == "primary"
		local b = make("TextButton", {
			BackgroundColor3 = primary and Skin.Accent or SK(60), BorderSizePixel = 0, AutoButtonColor = true,
			Font = Enum.Font.GothamMedium, Text = text, TextSize = 13, TextColor3 = Skin.Text, TextWrapped = true
		})
		round(b, 8)
		return b
	end

	local function newScroll(parent, spacing)
		local scroll = make("ScrollingFrame", {
			BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, 0), CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4
		}, parent)
		make("UIListLayout", {Padding = UDim.new(0, spacing or 8), SortOrder = Enum.SortOrder.LayoutOrder}, scroll)
		pad(scroll, 10, 12, 10, 12)
		return scroll
	end

	local function newCard(scroll, nextOrder)
		local c = make("Frame", {
			LayoutOrder = nextOrder(), BackgroundColor3 = SK(52), BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y
		}, scroll)
		round(c, 10)
		outline(c)
		pad(c, 12, 12, 10, 10)
		make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, c)
		local n = 0
		local function push(child)
			n = n + 1
			child.LayoutOrder = n
			child.Parent = c
			return child
		end
		return c, push
	end

	Explorer.BuildInfo = function(win, parent)
		local theme = Skin.Themes[Skin.Active]
		local scroll = newScroll(parent, 8)
		local live, order = {}, 0
		local showTech = false
		local rebuild

		local function nextOrder() order = order + 1 return order end
		local function active() return parent.Visible and win:IsContentVisible() end
		local function clear()
			for _, child in ipairs(scroll:GetChildren()) do
				if child:IsA("GuiObject") then child:Destroy() end
			end
			live, order = {}, 0
		end

		local function addRow(push, key, getter, static)
			local row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y})
			make("TextLabel", {
				BackgroundTransparency = 1, Font = Enum.Font.Gotham, Text = key, TextSize = 12, TextColor3 = SK(100),
				TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(0, 92, 0, 18)
			}, row)
			local v = make("TextLabel", {
				BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = Skin.Text, TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
				Position = UDim2.new(0, 96, 0, 0), Size = UDim2.new(1, -96, 0, 18), AutomaticSize = Enum.AutomaticSize.Y
			}, row)
			local ok, text = pcall(getter)
			text = ok and text or "—"
			v.Text = text
			if not static then table.insert(live, {Label = v, Get = getter, Last = text}) end
			push(row)
		end

		local function positionOf(o)
			local ok, pos = pcall(function()
				if o:IsA("BasePart") then return o.Position end
				if o:IsA("Model") then return o:GetPivot().Position end
			end)
			return ok and pos or nil
		end

		local function countClasses(list)
			local counts, names = {}, {}
			for _, d in ipairs(list) do
				local cn = d.ClassName
				if not counts[cn] then counts[cn] = 0 table.insert(names, cn) end
				counts[cn] = counts[cn] + 1
			end
			table.sort(names, function(a, b) return counts[a] > counts[b] end)
			return counts, names
		end

		rebuild = function()
			clear()
			local sList = selection.List
			if #sList == 0 then
				local _, push = newCard(scroll, nextOrder)
				push(textLabel("Selecciona algo en el Explorer", Skin.Text, 15, true))
				push(textLabel("Aquí verás qué es, dónde está y qué contiene.", SK(100), 13))
				return
			end
			if #sList > 1 then
				local _, push = newCard(scroll, nextOrder)
				push(textLabel(#sList .. " objetos seleccionados", Skin.Text, 16, true))
				local objs = {}
				for _, node in ipairs(sList) do table.insert(objs, node.Obj) end
				local counts, names = countClasses(objs)
				for i = 1, math.min(#names, 8) do
					addRow(push, friendlyClass(names[i]), function() return tostring(counts[names[i]]) end, true)
				end
				return
			end

			local obj = sList[1].Obj
			local _, headerPush = newCard(scroll, nextOrder)
			headerPush(textLabel(obj.Name, Skin.Text, 18, true))
			local pill = make("TextLabel", {
				BackgroundColor3 = Skin.Accent, BorderSizePixel = 0, Font = Enum.Font.GothamMedium, Text = friendlyClass(obj.ClassName),
				TextSize = 12, TextColor3 = Skin.Text, AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.new(0, 0, 0, 0)
			})
			round(pill, 10)
			pad(pill, 10, 10, 3, 3)
			headerPush(pill)
			local okW, whereText = pcall(whereIs, obj)
			headerPush(textLabel("Dónde está: " .. (okW and whereText or "—"), SK(100), 12))

			local _, factsPush = newCard(scroll, nextOrder)
			factsPush(textLabel("Datos clave", Skin.AccentLight, 12, true))
			addRow(factsPush, "Tiene dentro", function()
				local n = #obj:GetChildren()
				if n == 0 then return "Nada, está vacío" end
				return n == 1 and "1 cosa directamente" or (commas(n) .. " cosas directamente")
			end)
			addRow(factsPush, "En total", function()
				local desc, cut = collectDescendants(obj, 5000)
				if #desc == 0 then return "Nada" end
				local counts, names = countClasses(desc)
				local parts = {}
				for i = 1, math.min(#names, 4) do
					table.insert(parts, friendlyClass(names[i]) .. " (" .. commas(counts[names[i]]) .. ")")
				end
				return (cut and "M\u{00e1}s de " or "") .. commas(#desc) .. " " .. plural(#desc, "cosa", "cosas") .. ". Lo más común: " .. table.concat(parts, ", ")
			end, true)
			if positionOf(obj) then
				addRow(factsPush, "Distancia a ti", function()
					local char = plr.Character
					local root = char and char:FindFirstChild("HumanoidRootPart")
					local pos = positionOf(obj)
					if not root or not pos then return "—" end
					return fmt(math.floor((pos - root.Position).Magnitude * 10) / 10) .. " studs (unidades de Roblox)"
				end)
			end
			local okM, isModel = pcall(function() return obj:IsA("Model") end)
			if okM and isModel then
				addRow(factsPush, "Tamaño total", function() return fmt(obj:GetExtentsSize()) .. " studs (ancho, alto, largo)" end, true)
			end

			local _, shortPush = newCard(scroll, nextOrder)
			shortPush(textLabel("¿Qué quieres hacer?", Skin.AccentLight, 12, true))
			local rowFrame = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34)})
			make("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6)}, rowFrame)
			local function shortcut(text, fn)
				local b = softButton(text)
				b.Size = UDim2.new(1 / 3, -4, 1, 0)
				b.Activated:Connect(fn)
				b.Parent = rowFrame
			end
			shortcut("Ver lo de dentro", function() Explorer.SetPropertiesView("inside") end)
			shortcut("Vigilar cambios", function() Explorer.Monitor.Toggle(obj) Explorer.SetPropertiesView("watch") end)
			shortcut("Guardar estado", function() Explorer.Snaps.Capture(obj) Explorer.SetPropertiesView("compare") end)
			shortPush(rowFrame)

			local toggle = softButton(showTech and "Ocultar detalles técnicos" or "Mostrar detalles técnicos")
			toggle.LayoutOrder = nextOrder()
			toggle.Size = UDim2.new(1, 0, 0, 30)
			toggle.Activated:Connect(function() showTech = not showTech rebuild() end)
			toggle.Parent = scroll

			if showTech then
				local _, techPush = newCard(scroll, nextOrder)
				techPush(textLabel("Detalles técnicos", Skin.AccentLight, 12, true))
				addRow(techPush, "Clase interna", function() return obj.ClassName end, true)
				addRow(techPush, "Hereda de", function()
					local chain, c = {}, API.Classes[obj.ClassName]
					while c do
						table.insert(chain, c.Name)
						c = c.Superclass
					end
					return table.concat(chain, " › ")
				end, true)
				addRow(techPush, "Ruta completa", function() return obj:GetFullName() end, true)
				addRow(techPush, "Etiquetas", function()
					local tags = service.CollectionService:GetTags(obj)
					return #tags > 0 and table.concat(tags, ", ") or "ninguna"
				end)
			end
		end

		selection.Changed:Connect(function()
			if active() then pcall(rebuild) end
		end)
		win.OnActivate:Connect(function() if parent.Visible then pcall(rebuild) end end)
		win.OnRestore:Connect(function() if parent.Visible then pcall(rebuild) end end)

		task.spawn(function()
			local generation = Resources.Generation
			while generation == Resources.Generation do
				task.wait(0.5)
				if active() then
					for _, r in ipairs(live) do
						local ok, text = pcall(r.Get)
						text = ok and text or "—"
						if text ~= r.Last then
							r.Last = text
							r.Label.Text = text
						end
					end
				end
			end
		end)

		return {Rebuild = function() pcall(rebuild) end}
	end

	Explorer.BuildInside = function(win, parent)
		local rowH = Device.IsTouch and 28 or 24
		local mode, sortKey, sortAsc, chipIndex = "children", "Name", true, 1
		local data = {}

		local function active() return parent.Visible and win:IsContentVisible() end

		local filterBox = make("TextBox", {
			BackgroundColor3 = Skin.Entrada, BorderSizePixel = 0, Font = Enum.Font.Gotham, PlaceholderText = "Buscar por nombre o tipo",
			PlaceholderColor3 = SK(100), Text = "", TextSize = 13, TextColor3 = Skin.Text, TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false, Position = UDim2.new(0, 8, 0, 8), Size = UDim2.new(1, -16, 0, 30)
		}, parent)
		round(filterBox, 8)
		outline(filterBox)
		pad(filterBox, 10, 10, 0, 0)

		local segment = make("Frame", {BackgroundColor3 = SK(52), BorderSizePixel = 0, Position = UDim2.new(0, 8, 0, 44), Size = UDim2.new(0, 214, 0, 28)}, parent)
		round(segment, 8)
		local segButtons = {}
		local function makeSegment(text, x, w, key)
			local b = make("TextButton", {
				BackgroundColor3 = SK(52), BorderSizePixel = 0, Font = Enum.Font.GothamMedium, Text = text, TextSize = 12,
				TextColor3 = Skin.Text, Position = UDim2.new(0, x, 0, 2), Size = UDim2.new(0, w, 1, -4)
			}, segment)
			round(b, 6)
			segButtons[key] = b
		end
		makeSegment("Primer nivel", 2, 100, "children")
		makeSegment("Todo lo de adentro", 104, 108, "all")

		local reloadButton = softButton("Actualizar")
		reloadButton.AnchorPoint = Vector2.new(1, 0)
		reloadButton.Position = UDim2.new(1, -8, 0, 44)
		reloadButton.Size = UDim2.new(0, 84, 0, 28)
		reloadButton.TextSize = 12
		reloadButton.Parent = parent

		local chipsBar = make("ScrollingFrame", {
			BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.new(0, 0, 0, 78), Size = UDim2.new(1, 0, 0, 28),
			CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollBarThickness = 0,
			ScrollingDirection = Enum.ScrollingDirection.X
		}, parent)
		make("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Center}, chipsBar)
		pad(chipsBar, 8, 8, 0, 0)
		local chips = {
			{"Todo"}, {"Partes", "BasePart"}, {"Modelos", "Model"}, {"Scripts", "LuaSourceContainer"},
			{"Carpetas", "Folder"}, {"Interfaz", "GuiObject"}, {"Sonidos", "Sound"},
		}
		local chipButtons = {}
		for i, chip in ipairs(chips) do
			local b = make("TextButton", {
				BackgroundColor3 = SK(52), BorderSizePixel = 0, Font = Enum.Font.Gotham, Text = chip[1], TextSize = 12,
				TextColor3 = Skin.Text, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 0, 24), LayoutOrder = i
			}, chipsBar)
			round(b, 12)
			pad(b, 12, 12, 0, 0)
			chipButtons[i] = b
		end

		local header = make("Frame", {BackgroundColor3 = SK(52), BorderSizePixel = 0, Position = UDim2.new(0, 0, 0, 110), Size = UDim2.new(1, 0, 0, 24)}, parent)
		local cols = {{"Name", "Nombre", 0, 0.44}, {"Class", "Tipo", 0.44, 0.32}, {"Parent", "Está en", 0.76, 0.24}}
		local headerButtons = {}
		for _, col in ipairs(cols) do
			local b = make("TextButton", {
				BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Skin.Text,
				TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.new(col[3], 0, 0, 0), Size = UDim2.new(col[4], 0, 1, 0)
			}, header)
			pad(b, 10, 0, 0, 0)
			headerButtons[col[1]] = {Button = b, Title = col[2]}
		end

		local list = make("ScrollingFrame", {
			BackgroundColor3 = Skin.Panel, BorderSizePixel = 0, Position = UDim2.new(0, 0, 0, 134), Size = UDim2.new(1, 0, 1, -156),
			ScrollBarThickness = 5, CanvasSize = UDim2.new(0, 0, 0, 0)
		}, parent)

		local footer = make("TextLabel", {
			BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = SK(100), TextXAlignment = Enum.TextXAlignment.Left,
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -2), Size = UDim2.new(1, -20, 0, 18)
		}, parent)

		local pool = {}
		local function getRow(i)
			local r = pool[i]
			if r then return r end
			r = {}
			r.Button = make("TextButton", {BorderSizePixel = 0, AutoButtonColor = true, Text = "", Size = UDim2.new(1, 0, 0, rowH)}, list)
			r.Labels = {}
			for index, col in ipairs(cols) do
				r.Labels[index] = make("TextLabel", {
					BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = index == 1 and Skin.Text or SK(100),
					TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
					Position = UDim2.new(col[3], 10, 0, 0), Size = UDim2.new(col[4], -12, 1, 0)
				}, r.Button)
			end
			r.Button.Activated:Connect(function()
				if r.Item then Explorer.GoToInstance(r.Item.Inst) end
			end)
			pool[i] = r
			return r
		end

		local function render()
			local viewH = list.AbsoluteSize.Y
			local first = math.floor(list.CanvasPosition.Y / rowH) + 1
			local need = math.max(math.ceil(viewH / rowH) + 2, 0)
			for i = 1, need do
				local item = data[first + i - 1]
				local r = getRow(i)
				if item then
					r.Item = item
					r.Button.Visible = true
					r.Button.Position = UDim2.new(0, 0, 0, (first + i - 2) * rowH)
					r.Button.BackgroundColor3 = ((first + i) % 2 == 0) and SK(32) or SK(38)
					r.Labels[1].Text = item.Name
					r.Labels[2].Text = friendlyClass(item.Class)
					r.Labels[3].Text = item.Parent
				else
					r.Item = nil
					r.Button.Visible = false
				end
			end
			for i = need + 1, #pool do pool[i].Button.Visible = false end
		end

		local function updateControls()
			for key, b in pairs(segButtons) do
				b.BackgroundColor3 = key == mode and Skin.Accent or SK(52)
			end
			for i, b in ipairs(chipButtons) do
				b.BackgroundColor3 = i == chipIndex and Skin.Accent or SK(52)
			end
			for key, h in pairs(headerButtons) do
				local on = key == sortKey
				h.Button.Text = h.Title .. (on and (sortAsc and " ▲" or " ▼") or "")
				h.Button.TextColor3 = on and Skin.AccentLight or Skin.Text
			end
		end

		local descendantCache = {}

		local function refresh()
			if not active() then return end
			local sList = selection.List
			local root = (#sList == 1 and sList[1].Obj) or workspace
			local ok, items = pcall(function()
				if mode == "children" then return root:GetChildren() end
				if descendantCache.Root == root and os.clock() - descendantCache.Time < 3 then return descendantCache.Items end
				local list = collectDescendants(root, 20001)
				descendantCache = {Root = root, Time = os.clock(), Items = list}
				return list
			end)
			items = ok and items or {}

			local filter = filterBox.Text:lower()
			local chipClass = chips[chipIndex][2]
			data = {}
			for i, inst in ipairs(items) do
				if i > 20000 then break end
				local name, class = inst.Name, inst.ClassName
				local passChip = true
				if chipClass then
					local okIs, isA = pcall(function() return inst:IsA(chipClass) end)
					passChip = okIs and isA
				end
				if passChip and (filter == "" or name:lower():find(filter, 1, true) or friendlyClass(class):lower():find(filter, 1, true) or class:lower():find(filter, 1, true)) then
					table.insert(data, {Name = name, Class = class, Parent = inst.Parent and inst.Parent.Name or "nada", Inst = inst})
				end
			end

			table.sort(data, function(a, b)
				local x, y = a[sortKey]:lower(), b[sortKey]:lower()
				if x == y then return a.Name < b.Name end
				if sortAsc then return x < y end
				return x > y
			end)

			list.CanvasSize = UDim2.new(0, 0, 0, #data * rowH)
			footer.Text = commas(#data) .. (#data == 1 and " resultado" or " resultados") .. " dentro de «" .. root.Name .. "»" .. (#items > 20000 and " (solo los primeros 20,000)" or "")
			updateControls()
			render()
		end

		local token = 0
		local function refreshLater()
			token = token + 1
			local mine = token
			task.delay(0.35, function()
				if mine == token then refresh() end
			end)
		end

		for key, h in pairs(headerButtons) do
			h.Button.Activated:Connect(function()
				if sortKey == key then sortAsc = not sortAsc else sortKey, sortAsc = key, true end
				refresh()
			end)
		end
		for key, b in pairs(segButtons) do
			b.Activated:Connect(function() mode = key refresh() end)
		end
		for i, b in ipairs(chipButtons) do
			b.Activated:Connect(function() chipIndex = i refresh() end)
		end
		reloadButton.Activated:Connect(refresh)
		filterBox:GetPropertyChangedSignal("Text"):Connect(refreshLater)
		list:GetPropertyChangedSignal("CanvasPosition"):Connect(render)
		list:GetPropertyChangedSignal("AbsoluteSize"):Connect(render)
		selection.Changed:Connect(function()
			if active() then refreshLater() end
		end)
		win.OnActivate:Connect(function() if parent.Visible then refresh() end end)
		win.OnRestore:Connect(function() if parent.Visible then refresh() end end)
		updateControls()

		return {Refresh = refresh}
	end

	Explorer.BuildWatcher = function(win, parent)
		local theme = Skin.Themes[Skin.Active]
		local watched, order = {}, {}
		local paused, logCount = false, 0
		local recent, rows = {}, {}
		local MAX_LOG, MAX_WATCH = math.clamp(tonumber(Settings.Performance and Settings.Performance.WatchLimit) or 150, 30, 500), 8
		local refreshUI

		local bar = make("Frame", {BackgroundTransparency = 1, Position = UDim2.new(0, 8, 0, 8), Size = UDim2.new(1, -16, 0, 32)}, parent)
		make("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6)}, bar)
		local watchButton = softButton("Vigilar selección", "primary")
		watchButton.Size = UDim2.new(0.5, -4, 1, 0)
		watchButton.Parent = bar
		local pauseButton = softButton("Pausar")
		pauseButton.Size = UDim2.new(0.25, -4, 1, 0)
		pauseButton.Parent = bar
		local clearButton = softButton("Limpiar")
		clearButton.Size = UDim2.new(0.25, -4, 1, 0)
		clearButton.Parent = bar

		local info = make("TextLabel", {
			BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = SK(100), TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.new(0, 12, 0, 46), Size = UDim2.new(1, -24, 0, 18)
		}, parent)

		local list = make("ScrollingFrame", {
			BackgroundColor3 = Skin.Panel, BorderSizePixel = 0, Position = UDim2.new(0, 0, 0, 70), Size = UDim2.new(1, 0, 1, -70),
			CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4
		}, parent)
		make("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4)}, list)
		pad(list, 8, 8, 8, 8)

		local empty = make("TextLabel", {
			BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = SK(100), TextWrapped = true,
			Text = "Aquí aparecerá cada cambio.\n\nElige un objeto en el Explorer y toca «Vigilar selección». Por ejemplo, una puerta o una luz: verás cuándo cambia su color, su posición o lo que tiene dentro.",
			Position = UDim2.new(0, 16, 0, 90), Size = UDim2.new(1, -32, 0, 120), TextYAlignment = Enum.TextYAlignment.Top,
			TextXAlignment = Enum.TextXAlignment.Left
		}, parent)

		local kindColor = {good = theme.Exito, bad = theme.Peligro, warn = theme.Aviso, change = Skin.AccentLight}

		local function addLog(text, kind, key, firstOld)
			if paused then return end
			local now = os.clock()
			local stamp = os.date("%H:%M:%S")
			local r = key and recent[key]
			if r and r.Row.Parent and now - r.Time < 0.6 then
				r.Count = r.Count + 1
				r.Time = now
				r.Label.Text = stamp .. "  (×" .. r.Count .. ")  " .. text
				return
			end
			logCount = logCount + 1
			local row = make("Frame", {
				LayoutOrder = -logCount, BackgroundColor3 = SK(52), BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y
			}, list)
			round(row, 6)
			make("Frame", {BackgroundColor3 = kindColor[kind or "change"], BorderSizePixel = 0, Size = UDim2.new(0, 3, 1, 0)}, row)
			local label = make("TextLabel", {
				BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Skin.Text, TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left, Text = stamp .. "  " .. text,
				Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -14, 0, 0), AutomaticSize = Enum.AutomaticSize.Y
			}, row)
			pad(label, 0, 0, 6, 6)
			table.insert(rows, row)
			if #rows > MAX_LOG then
				table.remove(rows, 1):Destroy()
				for recentKey, item in pairs(recent) do
					if not item.Row.Parent then recent[recentKey] = nil end
				end
			end
			if key then recent[key] = {Row = row, Label = label, Time = now, Count = 1, FirstOld = firstOld} end
			empty.Visible = false
		end

		local function attrText(obj, name)
			local ok, v = pcall(function() return obj:GetAttribute(name) end)
			return ok and fmt(v) or "nil"
		end

		local function unwatch(obj, silent)
			local entry = watched[obj]
			if not entry then return end
			for _, c in ipairs(entry.Conns) do c:Disconnect() end
			watched[obj] = nil
			for i, o in ipairs(order) do
				if o == obj then table.remove(order, i) break end
			end
			for recentKey, item in pairs(recent) do
				if not item.Row.Parent then recent[recentKey] = nil end
			end
			if not silent then addLog("Dejaste de vigilar «" .. entry.Name .. "»", "warn") end
			refreshUI()
		end

		local function watch(obj)
			if watched[obj] then return end
			if #order >= MAX_WATCH then
				addLog("Solo se pueden vigilar " .. MAX_WATCH .. " objetos a la vez", "warn")
				return
			end
			local entry = {Name = obj.Name, Cache = {}, Attrs = {}, Conns = {}}
			watched[obj] = entry
			table.insert(order, obj)

			local c = API.Classes[obj.ClassName]
			while c do
				local okP, props = pcall(Properties.GetIndexableProps, obj, c)
				if okP and props then
					for _, prop in ipairs(props) do
						if entry.Cache[prop.Name] == nil then
							local okV, v = pcall(function() return obj[prop.Name] end)
							if okV then entry.Cache[prop.Name] = fmt(v) end
						end
					end
				end
				c = c.Superclass
			end
			local okAttr, attrs = pcall(function() return obj:GetAttributes() end)
			if okAttr then
				for name in pairs(attrs) do entry.Attrs[name] = attrText(obj, name) end
			end

			local id = tostring(#order) .. tostring(os.clock())
			local isValue = false
			pcall(function() isValue = obj:IsA("ValueBase") end)

			table.insert(entry.Conns, obj.Changed:Connect(function(arg)
				local propName = type(arg) == "string" and not isValue and arg or "Value"
				local okV, v = pcall(function() return obj[propName] end)
				if not okV then return end
				local new = fmt(v)
				local old = entry.Cache[propName]
				if old == new then return end
				entry.Cache[propName] = new
				local key = id .. propName
			local prior = recent[key]
			local shownOld = (prior and prior.Row.Parent and os.clock() - prior.Time < 0.6) and prior.FirstOld or old
			addLog("«" .. entry.Name .. "»: " .. friendlyProp(propName) .. " pasó de " .. friendlyValue(shownOld or "?") .. " a " .. friendlyValue(new), "change", key, shownOld)
			end))
			table.insert(entry.Conns, obj.AttributeChanged:Connect(function(name)
				local new = attrText(obj, name)
				local old = entry.Attrs[name]
				entry.Attrs[name] = new
				addLog("«" .. entry.Name .. "»: el dato extra «" .. name .. "» pasó de " .. friendlyValue(old or "nil") .. " a " .. friendlyValue(new), "warn", id .. "@" .. name)
			end))
			table.insert(entry.Conns, obj.ChildAdded:Connect(function(child)
				addLog("«" .. entry.Name .. "» recibió algo nuevo: «" .. child.Name .. "» (" .. friendlyClass(child.ClassName) .. ")", "good")
			end))
			table.insert(entry.Conns, obj.ChildRemoved:Connect(function(child)
				addLog("«" .. entry.Name .. "» perdió: «" .. child.Name .. "» (" .. friendlyClass(child.ClassName) .. ")", "bad")
			end))
			table.insert(entry.Conns, obj.AncestryChanged:Connect(function(child, parentNow)
				if child ~= obj then return end
				addLog("«" .. entry.Name .. "» se movió a «" .. (parentNow and parentNow.Name or "ninguna parte") .. "»", "warn")
			end))
			table.insert(entry.Conns, obj.Destroying:Connect(function()
				addLog("«" .. entry.Name .. "» fue borrado", "bad")
				task.defer(unwatch, obj, true)
			end))

			addLog("Empecé a vigilar «" .. entry.Name .. "» (" .. friendlyClass(obj.ClassName) .. ")", "good")
			refreshUI()
		end

		refreshUI = function()
			local names = {}
			for _, o in ipairs(order) do table.insert(names, watched[o].Name) end
			info.Text = #order == 0 and "Nada vigilado todavía" or ("Vigilando (" .. #order .. "): " .. table.concat(names, ", "))
			local sList = selection.List
			local single = #sList == 1 and sList[1].Obj
			watchButton.Text = (single and watched[single]) and "Dejar de vigilar" or "Vigilar selección"
			pauseButton.Text = paused and "Seguir" or "Pausar"
			empty.Visible = #rows == 0
		end

		watchButton.Activated:Connect(function()
			local sList = selection.List
			if #sList ~= 1 then
				addLog("Elige un solo objeto en el Explorer para vigilarlo", "warn")
				return
			end
			local obj = sList[1].Obj
			if watched[obj] then unwatch(obj) else watch(obj) end
		end)
		pauseButton.Activated:Connect(function()
			paused = not paused
			refreshUI()
		end)
		clearButton.Activated:Connect(function()
			for _, r in ipairs(rows) do r:Destroy() end
			rows, recent = {}, {}
			refreshUI()
		end)
		selection.Changed:Connect(function()
			if parent.Visible then refreshUI() end
		end)

		refreshUI()
		return {
			Watch = watch,
			Unwatch = unwatch,
			LogCount = function() return #rows end,
			Refresh = refreshUI,
			Toggle = function(obj) if watched[obj] then unwatch(obj) else watch(obj) end end,
			Stop = function()
				for _, entry in pairs(watched) do
					for _, c in ipairs(entry.Conns) do c:Disconnect() end
				end
				table.clear(watched)
				table.clear(order)
			end,
			IsWatched = function(obj) return watched[obj] ~= nil end
		}
	end

	Explorer.BuildCompare = function(win, parent)
		local theme = Skin.Themes[Skin.Active]
		local snapshots, result = {}, nil
		local MAX_SNAPS, MAX_NODES, MAX_ROWS = 5, 3000, 300
		local render

		local function basicProps(o)
			local map = {}
			local function add(name, getter)
				local ok, v = pcall(getter)
				if ok and v ~= nil then map[name] = fmt(v) end
			end
			local function isA(cn)
				local ok, r = pcall(function() return o:IsA(cn) end)
				return ok and r
			end
			if isA("BasePart") then
				add("Position", function() return o.Position end)
				add("Size", function() return o.Size end)
				add("Transparency", function() return o.Transparency end)
				add("Anchored", function() return o.Anchored end)
				add("CanCollide", function() return o.CanCollide end)
				add("Color", function() return o.Color end)
			elseif isA("GuiObject") then
				add("Position", function() return o.Position end)
				add("Size", function() return o.Size end)
				add("Visible", function() return o.Visible end)
				add("BackgroundTransparency", function() return o.BackgroundTransparency end)
			end
			if isA("ValueBase") then add("Value", function() return o.Value end) end
			if isA("LuaSourceContainer") then
				add("Enabled", function() return o.Enabled end)
				add("Disabled", function() return o.Disabled end)
			end
			local okA, attrs = pcall(function() return o:GetAttributes() end)
			if okA then
				for name, v in pairs(attrs) do map["@" .. name] = fmt(v) end
			end
			local keys = {}
			for k in pairs(map) do table.insert(keys, k) end
			table.sort(keys)
			local parts = {}
			for _, k in ipairs(keys) do table.insert(parts, k .. "=" .. map[k]) end
			return map, table.concat(parts, ";")
		end

		local function capture(root)
			local entries, count, truncated = {}, 0, false
			local function visit(inst, path, parentPath, siblingIndex)
				if count >= MAX_NODES then truncated = true return end
				count = count + 1
				local map, key = basicProps(inst)
				entries[path] = {Name = inst.Name, Class = inst.ClassName, Map = map, Key = key, Parent = parentPath, Inst = inst, Index = siblingIndex}
				local seen = {}
				for position, child in ipairs(inst:GetChildren()) do
					local n = child.Name .. "|" .. child.ClassName
					seen[n] = (seen[n] or 0) + 1
					visit(child, path .. "/" .. n .. "#" .. seen[n], path, position)
				end
			end
			visit(root, "root", nil, 1)
			return entries, count, truncated
		end

		local function compare(snap)
			local okRoot = pcall(function() return snap.Root.Parent end)
			if not okRoot or (snap.Root.Parent == nil and snap.Root ~= game) then
				return {Error = "Ese objeto ya no existe en el juego, así que no se puede comparar."}
			end
			local cur, _, curTruncated = capture(snap.Root)
			local added, removed, changed, renamed = {}, {}, {}, {}
			for path, e in pairs(cur) do
				local old = snap.Entries[path]
				if not old then
					table.insert(added, {Path = path, E = e})
				elseif old.Key ~= e.Key then
					local diffs = {}
					for k, v in pairs(e.Map) do
						if old.Map[k] ~= v then table.insert(diffs, friendlyProp(k) .. ": antes " .. friendlyValue(old.Map[k] or "nil") .. ", ahora " .. friendlyValue(v)) end
					end
					for k, v in pairs(old.Map) do
						if e.Map[k] == nil then table.insert(diffs, friendlyProp(k) .. ": antes " .. friendlyValue(v) .. ", ahora nada") end
					end
					table.sort(diffs)
					table.insert(changed, {Path = path, E = e, Diffs = diffs})
				end
			end
			for path, e in pairs(snap.Entries) do
				if not cur[path] then table.insert(removed, {Path = path, E = e}) end
			end
			local usedAdded, stillRemoved = {}, {}
			for _, r in ipairs(removed) do
				local match
				for i, a in ipairs(added) do
					if not usedAdded[i] and a.E.Parent == r.E.Parent and a.E.Class == r.E.Class and a.E.Key == r.E.Key and a.E.Index == r.E.Index and a.E.Name ~= r.E.Name then
						match = i
						break
					end
				end
				if match then
					usedAdded[match] = true
					table.insert(renamed, {Old = r.E, E = added[match].E})
				else
					table.insert(stillRemoved, r)
				end
			end
			local stillAdded = {}
			for i, a in ipairs(added) do
				if not usedAdded[i] then table.insert(stillAdded, a) end
			end
			local partial = snap.Truncated or curTruncated
			if curTruncated then stillRemoved = {} end
			if snap.Truncated then stillAdded = {} end
			local byPath = function(x, y) return x.Path < y.Path end
			table.sort(stillAdded, byPath)
			table.sort(stillRemoved, byPath)
			table.sort(changed, byPath)
			return {Name = snap.Label, Added = stillAdded, Removed = stillRemoved, Changed = changed, Renamed = renamed, Partial = partial}
		end

		local scroll = newScroll(parent, 8)
		local order = 0
		local function nextOrder() order = order + 1 return order end

		local function sectionHeader(push, text, color, count)
			local row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22)})
			make("Frame", {BackgroundColor3 = color, BorderSizePixel = 0, Size = UDim2.new(0, 3, 1, -4), Position = UDim2.new(0, 0, 0, 2)}, row)
			make("TextLabel", {
				BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Skin.Text, Text = text .. " (" .. count .. ")",
				TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -10, 1, 0)
			}, row)
			push(row)
		end

		local function resultLine(push, text, color, onTap)
			local l = make(onTap and "TextButton" or "TextLabel", {
				BackgroundTransparency = 1, Font = Enum.Font.Gotham, Text = text, TextSize = 13, TextColor3 = color or Skin.Text,
				TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y
			})
			if onTap then l.Activated:Connect(onTap) end
			push(l)
		end

		local function takeSnapshot(obj)
			if #snapshots >= MAX_SNAPS then table.remove(snapshots, 1) end
			local entries, count, truncated = capture(obj)
			table.insert(snapshots, {Root = obj, Entries = entries, Count = count, Truncated = truncated, Label = obj.Name .. " · " .. os.date("%H:%M:%S")})
			result = nil
			for _, entry in pairs(entries) do entry.Inst = nil end
			render()
		end

		render = function()
			for _, child in ipairs(scroll:GetChildren()) do
				if child:IsA("GuiObject") then child:Destroy() end
			end
			order = 0

			local _, stepPush = newCard(scroll, nextOrder)
			stepPush(textLabel("Antes y después", Skin.Text, 16, true))
			stepPush(textLabel("1. Elige un modelo o carpeta en el Explorer.\n2. Toca «Guardar estado».\n3. Haz cambios en el juego y toca «Comparar con ahora» para ver qué cambió.", SK(100), 12))
			local btnRow = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34)})
			make("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6)}, btnRow)
			local saveBtn = softButton("Guardar estado", "primary")
			saveBtn.Size = UDim2.new(0.62, -3, 1, 0)
			saveBtn.Parent = btnRow
			local clrBtn = softButton("Borrar todo")
			clrBtn.Size = UDim2.new(0.38, -3, 1, 0)
			clrBtn.Parent = btnRow
			stepPush(btnRow)
			saveBtn.Activated:Connect(function()
				local sList = selection.List
				if #sList ~= 1 then
					result = {Error = "Primero elige un solo objeto en el Explorer."}
					render()
					return
				end
				takeSnapshot(sList[1].Obj)
			end)
			clrBtn.Activated:Connect(function()
				snapshots, result = {}, nil
				render()
			end)

			if #snapshots > 0 then
				local _, listPush = newCard(scroll, nextOrder)
				listPush(textLabel("Estados guardados (" .. #snapshots .. " de " .. MAX_SNAPS .. ")", Skin.AccentLight, 12, true))
				for i, snap in ipairs(snapshots) do
					local row = make("Frame", {BackgroundColor3 = SK(60), BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 46)})
					round(row, 8)
					make("TextLabel", {
						BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Skin.Text, TextXAlignment = Enum.TextXAlignment.Left,
						TextTruncate = Enum.TextTruncate.AtEnd,
						Text = snap.Label .. "\n" .. commas(snap.Count) .. " objetos guardados" .. (snap.Truncated and " (parcial)" or ""),
						Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -170, 1, 0)
					}, row)
					local cmp = softButton("Comparar con ahora", "primary")
					cmp.TextSize = 12
					cmp.Position = UDim2.new(1, -156, 0, 8)
					cmp.Size = UDim2.new(0, 116, 0, 30)
					cmp.Activated:Connect(function()
						result = compare(snap)
						render()
					end)
					cmp.Parent = row
					local del = softButton("×")
					del.TextColor3 = Skin.Danger
					del.Position = UDim2.new(1, -34, 0, 8)
					del.Size = UDim2.new(0, 28, 0, 30)
					del.Activated:Connect(function()
						table.remove(snapshots, i)
						result = nil
						render()
					end)
					del.Parent = row
					listPush(row)
				end
			end

			if result then
				local _, resPush = newCard(scroll, nextOrder)
				if result.Error then
					resPush(textLabel(result.Error, theme.Aviso, 13))
					return
				end
				resPush(textLabel("Qué cambió desde «" .. result.Name .. "»", Skin.Text, 14, true))
				if result.Partial then
					resPush(textLabel("Comparaci\u{00f3}n parcial: el objeto tiene demasiadas partes y solo se revis\u{00f3} una porci\u{00f3}n. Los nuevos o borrados pueden estar incompletos.", theme.Aviso, 12))
				end
				local total = #result.Added + #result.Removed + #result.Renamed + #result.Changed
				if total == 0 then
					resPush(textLabel("Todo sigue igual: no hay diferencias.", theme.Exito, 13))
					return
				end
				resPush(textLabel(#result.Added .. " " .. plural(#result.Added, "nuevo", "nuevos") .. " · " .. #result.Removed .. " " .. plural(#result.Removed, "borrado", "borrados") .. " · " .. #result.Renamed .. " con otro nombre · " .. #result.Changed .. " " .. plural(#result.Changed, "modificado", "modificados"), SK(100), 12))
				local shown = 0
				local function room() shown = shown + 1 return shown <= MAX_ROWS end
				if #result.Added > 0 then
					sectionHeader(resPush, "Nuevos", theme.Exito, #result.Added)
					for _, a in ipairs(result.Added) do
						if not room() then break end
						resultLine(resPush, a.E.Name .. " (" .. friendlyClass(a.E.Class) .. ")", theme.Exito, function() Explorer.GoToInstance(a.E.Inst) end)
					end
				end
				if #result.Removed > 0 then
					sectionHeader(resPush, "Borrados", theme.Peligro, #result.Removed)
					for _, r in ipairs(result.Removed) do
						if not room() then break end
						resultLine(resPush, r.E.Name .. " (" .. friendlyClass(r.E.Class) .. ")", theme.Peligro)
					end
				end
				if #result.Renamed > 0 then
					sectionHeader(resPush, "Con otro nombre", theme.Aviso, #result.Renamed)
					for _, r in ipairs(result.Renamed) do
						if not room() then break end
						resultLine(resPush, "Antes «" .. r.Old.Name .. "», ahora «" .. r.E.Name .. "»", theme.Aviso, function() Explorer.GoToInstance(r.E.Inst) end)
					end
				end
				if #result.Changed > 0 then
					sectionHeader(resPush, "Modificados", Skin.AccentLight, #result.Changed)
					for _, c in ipairs(result.Changed) do
						if not room() then break end
						resultLine(resPush, c.E.Name .. "\n    " .. table.concat(c.Diffs, "\n    "), Skin.Text, function() Explorer.GoToInstance(c.E.Inst) end)
					end
				end
				if shown > MAX_ROWS then resultLine(resPush, "Hay más resultados que no se muestran.", SK(100)) end
			end
		end

		render()
		local function exportSnapshots()
			local lines = {}
			for index, snap in ipairs(snapshots) do
				lines[#lines + 1] = "# " .. index .. " " .. snap.Label .. (snap.Truncated and " (parcial)" or "")
				local paths = {}
				for path in pairs(snap.Entries) do paths[#paths + 1] = path end
				table.sort(paths)
				for _, path in ipairs(paths) do
					local entry = snap.Entries[path]
					lines[#lines + 1] = path .. " | " .. entry.Class .. " | " .. tostring(entry.Key)
				end
			end
			return lines
		end
		return {
			Refresh = render,
			Capture = takeSnapshot,
			Export = exportSnapshots,
			Count = function() return #snapshots end,
			DropLast = function() table.remove(snapshots) render() end
		}
	end


	Explorer.InitSelfTest = function()
		local window = Lib.Window.new()
		window:SetTitle("Prueba automática")
		window:Resize(360, 340)
		Explorer.TestWindow = window
		local content = window.GuiElems.Content

		local summary = Instance.new("TextLabel")
		summary.BackgroundTransparency = 1
		summary.Font = Enum.Font.SourceSansBold
		summary.TextSize = 15
		summary.TextColor3 = Skin.Text
		summary.TextXAlignment = Enum.TextXAlignment.Left
		summary.Text = " Toca «Empezar» para revisar las funciones con lo que tenga este juego."
		summary.TextTruncate = Enum.TextTruncate.AtEnd
		summary.Size = UDim2.new(1, 0, 0, 22)
		summary.Parent = content

		local list = Instance.new("ScrollingFrame")
		list.BackgroundTransparency = 1
		list.BorderSizePixel = 0
		list.Position = UDim2.new(0, 0, 0, 24)
		list.Size = UDim2.new(1, 0, 1, -54)
		list.CanvasSize = UDim2.new(0, 0, 0, 0)
		list.AutomaticCanvasSize = Enum.AutomaticSize.Y
		list.ScrollBarThickness = 6
		list.Parent = content

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 2)
		layout.Parent = list

		local bar = Instance.new("Frame")
		bar.BackgroundTransparency = 1
		bar.Position = UDim2.new(0, 0, 1, -28)
		bar.Size = UDim2.new(1, 0, 0, 28)
		bar.Parent = content

		local function barButton(text, x, width)
			local button = Instance.new("TextButton")
			button.BackgroundColor3 = Settings.Theme.Button
			button.BorderSizePixel = 0
			button.Font = Enum.Font.SourceSansBold
			button.TextSize = 15
			button.TextColor3 = Skin.Text
			button.Text = text
			button.Position = UDim2.new(0, x, 0, 3)
			button.Size = UDim2.new(0, width, 0, 22)
			button.Parent = bar
			return button
		end
		local startButton = barButton("Empezar", 4, 110)
		startButton.BackgroundColor3 = Skin.Accent
		startButton.TextColor3 = Color3.new(1, 1, 1)
		local copyButton = barButton("Copiar informe", 118, 120)

		local colors = {ok = Color3.fromRGB(90, 200, 120), skip = Color3.fromRGB(160, 160, 175), fail = Color3.fromRGB(235, 95, 95)}
		local tags = {ok = "[OK] ", skip = "[--] ", fail = "[X] "}
		local results, running = {}, false
		local sandbox

		local function addResult(status, name, detail)
			results[#results + 1] = {Status = status, Name = name, Detail = detail or ""}
			local row = Instance.new("TextLabel")
			row.BackgroundTransparency = 1
			row.Font = Enum.Font.SourceSans
			row.TextSize = 14
			row.TextWrapped = true
			row.TextXAlignment = Enum.TextXAlignment.Left
			row.TextYAlignment = Enum.TextYAlignment.Top
			row.TextColor3 = colors[status]
			row.AutomaticSize = Enum.AutomaticSize.Y
			row.Size = UDim2.new(1, -10, 0, 0)
			row.Text = tags[status] .. name .. (detail and detail ~= "" and (" — " .. detail) or "")
			row.LayoutOrder = #results
			row.Parent = list
			list.CanvasPosition = Vector2.new(0, 100000)
		end

		local function sandboxFolder()
			if not sandbox or not sandbox.Parent then
				sandbox = Instance.new("Folder")
				sandbox.Name = "_AlanUIdexPrueba"
				sandbox.Parent = workspace
			end
			return sandbox
		end

		local function newPart(name, parent)
			local part = Instance.new("Part")
			part.Name = name
			part.Anchored = true
			part.Size = Vector3.new(2, 2, 2)
			part.Position = Vector3.new(0, 500, 0)
			part.Parent = parent or sandboxFolder()
			return part
		end

		local function waitNode(obj)
			for _ = 1, 30 do
				if nodes[obj] then return nodes[obj] end
				task.wait(0.1)
			end
			error("el árbol no mostró el objeto nuevo")
		end

		local function select(...)
			local picked = {}
			for _, obj in ipairs({...}) do picked[#picked + 1] = waitNode(obj) end
			selection:SetTable(picked)
		end

		local function check(condition, message)
			if not condition then error(message, 0) end
		end

		local function findFirst(roots, predicate, cap)
			for _, root in ipairs(roots) do
				if root then
					local items = collectDescendants(root, cap or 5000)
					for _, item in ipairs(items) do
						local ok, matches = pcall(predicate, item)
						if ok and matches then return item end
					end
				end
			end
		end

		local function discover()
			local samples = {}
			local player = service.Players.LocalPlayer
			local gui = player and player:FindFirstChildOfClass("PlayerGui")
			local character = player and player.Character
			samples.character = character
			samples.part = findFirst({workspace}, function(i)
				return i:IsA("BasePart") and not i:IsA("Terrain") and not i:IsDescendantOf(sandbox or workspace.Terrain) and not (character and i:IsDescendantOf(character))
			end, 8000)
			samples.model = findFirst({workspace}, function(i)
				return i:IsA("Model") and i ~= character and not i:IsDescendantOf(sandbox or workspace.Terrain) and i:FindFirstChildWhichIsA("BasePart", true) ~= nil
			end, 8000)
			samples.gui = findFirst({gui}, function(i)
				if not i:IsA("GuiObject") or not i.Visible or i.AbsoluteSize.X < 4 then return false end
				local screen = i:FindFirstAncestorWhichIsA("LayerCollector")
				return screen and screen.Name:sub(1, 5) ~= "_DPP_" and screen.Enabled
			end, 4000)
			samples.script = findFirst({gui, game:GetService("ReplicatedStorage"), game:GetService("ReplicatedFirst"), player and player:FindFirstChild("PlayerScripts")}, function(i)
				return i:IsA("LocalScript") or i:IsA("ModuleScript")
			end, 4000)
			samples.rig = (character and character:FindFirstChildWhichIsA("Humanoid") and character)
				or findFirst({workspace}, function(i) return i:IsA("Humanoid") end, 8000)
			if samples.rig and samples.rig:IsA("Humanoid") then samples.rig = samples.rig.Parent end
			if samples.rig then
				samples.animation = findFirst({samples.rig}, function(i) return i:IsA("Animation") and i.AnimationId ~= "" end, 3000)
			end
			return samples
		end

		local steps = {}
		local function step(name, run) steps[#steps + 1] = {Name = name, Run = run} end

		step("Ejecutor", function()
			local wanted = {"decompile", "saveinstance", "setclipboard", "writefile", "readfile", "listfiles", "loadstring", "getnilinstances"}
			local have, missing = {}, {}
			local genv = (getgenv and getgenv()) or {}
			for _, name in ipairs(wanted) do
				if genv[name] ~= nil or env[name] ~= nil then have[#have + 1] = name else missing[#missing + 1] = name end
			end
			return "ok", "tiene " .. #have .. " de " .. #wanted .. (#missing > 0 and (" · faltan: " .. table.concat(missing, ", ")) or "")
		end)

		step("Árbol y selección", function(samples)
			if not samples.part then return "skip", "no encontré ninguna parte en el juego" end
			Explorer.GoToInstance(samples.part)
			check(selection.List[1] and selection.List[1].Obj == samples.part, "no pude seleccionar " .. samples.part.Name)
			return "ok", "seleccioné «" .. samples.part.Name .. "»"
		end)

		step("Atrás y adelante", function(samples)
			if not samples.part then return "skip", "necesita una parte" end
			Explorer.GoToInstance(samples.part)
			Explorer.GoToInstance(workspace)
			Explorer.NavStep(-1)
			check(selection.List[1] and selection.List[1].Obj == samples.part, "no volvió al objeto anterior")
			return "ok", ""
		end)

		step("Historial con objetos temporales", function()
			local folderA, folderB = Instance.new("Folder"), Instance.new("Folder")
			folderA.Name, folderB.Name = "A", "B"
			folderA.Parent, folderB.Parent = sandboxFolder(), sandboxFolder()
			local p1, p2 = newPart("P1", folderA), newPart("P2", folderA)
			waitNode(p1) waitNode(p2) waitNode(folderB)

			local moves = {}
			check(Explorer.MoveInstance(moves, p1, folderB), "no se pudo mover")
			Explorer.RecordMoves(moves)
			check(p1.Parent == folderB, "el movimiento no se aplicó")
			Explorer.UndoAction()
			check(p1.Parent == folderA, "deshacer no devolvió el objeto")
			Explorer.RedoAction()
			check(p1.Parent == folderB, "rehacer no volvió a mover")
			Explorer.UndoAction()

			select(p1, p2)
			Explorer.RunRegistered("GROUP")
			local group = folderA:FindFirstChildOfClass("Model")
			check(group and p1.Parent == group and p2.Parent == group, "agrupar no creó el grupo")
			Explorer.UndoAction()
			check(p1.Parent == folderA and p2.Parent == folderA, "deshacer agrupar falló")

			select(p1)
			local before = #folderA:GetChildren()
			Explorer.RunRegistered("DUPLICATE")
			check(#folderA:GetChildren() == before + 1, "duplicar no creó una copia")
			Explorer.UndoAction()
			check(#folderA:GetChildren() == before, "deshacer duplicar falló")

			select(p1)
			Explorer.RunRegistered("DELETE")
			check(p1.Parent == nil, "borrar no quitó el objeto")
			Explorer.UndoAction()
			check(p1.Parent == folderA, "deshacer borrar falló")
			return "ok", "mover, agrupar, duplicar y borrar con deshacer y rehacer"
		end)

		step("Copiar y pegar propiedades", function()
			local source, target = newPart("Origen"), newPart("Destino")
			source.Transparency = 0.35
			select(source)
			Explorer.CopyProperties()
			local plan = Explorer.PlanProperties({target})
			check(#plan > 0, "no encontró diferencias")
			Explorer.ApplyProperties(plan)
			check(math.abs(target.Transparency - 0.35) < 0.001, "no aplicó la transparencia")
			Explorer.UndoAction()
			check(target.Transparency == 0, "deshacer no restauró el valor")
			return "ok", #plan .. " propiedades distintas"
		end)

		step("Relaciones", function()
			local part1, part2 = newPart("R1"), newPart("R2")
			local value = Instance.new("ObjectValue")
			value.Value = part1
			value.Parent = sandboxFolder()
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1 = part1, part2
			weld.Parent = sandboxFolder()
			local related = Explorer.RelationsOf(value)
			check(#related == 1 and related[1].Target == part1 and not Explorer.IsBroken(part1), "ObjectValue mal leído")
			check(#Explorer.RelationsOf(weld) == 2, "WeldConstraint mal leído")
			value.Value = nil
			check(Explorer.IsBroken(Explorer.RelationsOf(value)[1].Target), "no detectó la relación vacía")
			return "ok", "valores, soldaduras y relaciones rotas"
		end)

		step("Exportar", function()
			local part = newPart("Exportable")
			part:SetAttribute("Prueba", "valor")
			select(part)
			local paths, count = Explorer.BuildExport("rutas", false)
			check(count == 1 and paths:find("Exportable", 1, true), "las rutas no incluyen el objeto")
			local json, propCount = Explorer.BuildExport("propiedades", true)
			check(propCount > 10 and pcall(service.HttpService.JSONDecode, service.HttpService, json), "las propiedades no se exportaron")
			local _, attrCount = Explorer.BuildExport("atributos", false)
			check(attrCount == 1, "el atributo no se exportó")
			return "ok", propCount .. " propiedades, " .. attrCount .. " atributo"
		end)

		step("Estadísticas y API", function()
			local items = collectDescendants(sandboxFolder(), 1000)
			check(#items == #sandboxFolder():GetDescendants(), "el conteo no coincide")
			local class = API.Classes.Part
			check(class and #class.Properties > 0 and #class.Functions > 0 and #class.Events > 0, "faltan datos de la API de Part")
			return "ok", #items .. " objetos contados"
		end)

		step("Propiedades+", function()
			local part = newPart("Props")
			local props = Properties.GetIndexableProps(part, API.Classes.Part)
			check(props and #props > 0, "no se encontraron propiedades")
			return "ok", #props .. " propiedades de Part"
		end)

		step("Vigilante", function()
			if not Explorer.Monitor or not Explorer.Monitor.Watch then return "skip", "la vista no está disponible" end
			local part = newPart("Vigilado")
			local before = Explorer.Monitor.LogCount()
			Explorer.Monitor.Watch(part)
			part.Transparency = 0.5
			task.wait(0.8)
			local after = Explorer.Monitor.LogCount()
			Explorer.Monitor.Unwatch(part)
			check(after > before, "no registró el cambio")
			return "ok", ""
		end)

		step("Antes y después", function()
			if not (Explorer.Snaps and Explorer.Snaps.Count) then return "skip", "la vista no está disponible" end
			local folder = sandboxFolder()
			local before = Explorer.Snaps.Count()
			Explorer.Snaps.Capture(folder)
			check(Explorer.Snaps.Count() == before + 1, "no guardó la captura")
			check(#Explorer.Snaps.Export() > 0, "la exportación quedó vacía")
			Explorer.Snaps.DropLast()
			return "ok", ""
		end)

		step("Vista 3D", function(samples)
			local target = samples.model or samples.part
			if not target then return "skip", "no encontré modelos ni partes" end
			check(ModelViewer.CanView(target), "no reconoce «" .. target.Name .. "» como compatible")
			local archivable = target.Archivable
			ModelViewer.ViewModel(target, false, true)
			check(ModelViewer.IsViewing, "el visor no mostró nada")
			check(target.Archivable == archivable, "cambió Archivable del original")
			ModelViewer.StopViewModel()
			return "ok", "probé con «" .. target.Name .. "»"
		end)

		step("Vista previa de interfaz", function(samples)
			if not samples.gui then return "skip", "no encontré una interfaz visible" end
			check(ModelViewer.CanView(samples.gui), "no reconoce la interfaz")
			ModelViewer.ViewModel(samples.gui, false, true)
			check(ModelViewer.IsViewing, "el visor no mostró la interfaz")
			ModelViewer.StopViewModel()
			return "ok", "probé con «" .. samples.gui.Name .. "»"
		end)

		step("Animaciones", function(samples)
			if not (samples.rig and samples.animation) then return "skip", "no encontré un personaje con animaciones" end
			ModelViewer.ViewModel(samples.rig, false, true)
			local rows = ModelViewer.ListAnimations(samples.rig)
			check(#rows > 0, "no listó animaciones")
			ModelViewer.PlayAnimation(rows[1].Id)
			task.wait(0.3)
			local playing = ModelViewer.IsAnimating()
			ModelViewer.StopAnimation()
			ModelViewer.StopViewModel()
			check(playing, "la animación no empezó")
			return "ok", #rows .. " animaciones"
		end)

		step("Buscar UI", function(samples)
			if not samples.gui then return "skip", "no encontré una interfaz visible" end
			local center = samples.gui.AbsolutePosition + samples.gui.AbsoluteSize / 2
			local gui = service.Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
			local found = gui:GetGuiObjectsAtPosition(center.X, center.Y)
			check(#found > 0, "no encontró nada en ese punto")
			return "ok", #found .. " elementos en el punto"
		end)

		step("Notepad", function(samples)
			if not samples.script then return "skip", "no encontré un script local" end
			if not env.decompile then return "skip", "tu ejecutor no descompila" end
			ScriptViewer.ViewScript(samples.script, true)
			local waited = 0
			while ScriptViewer.IsBusy() and waited < 20 do task.wait(0.2) waited += 0.2 end
			local frame = ScriptViewer.GetCodeFrame()
			check(not ScriptViewer.IsBusy(), "tardó demasiado en descompilar")
			check(#frame:GetText() > 0 and frame.Editable == false, "el visor no quedó en solo lectura")
			return "ok", "«" .. samples.script.Name .. "» en solo lectura"
		end)

		step("Guardar instancia", function()
			if not env.saveinstance then return "skip", "tu ejecutor no tiene saveinstance" end
			local args = Apps.SaveInstance.BuildArgs()
			check(type(args) == "table" and type(args.Decompile) == "boolean" and type(args.DecompileIgnore) == "table", "las opciones no se armaron bien")
			return "ok", "solo verificación; no se guardó nada"
		end)

		step("Ajustes y perfiles", function()
			local data = Main.ExportSettings()
			check(data and pcall(service.HttpService.JSONDecode, service.HttpService, data), "los ajustes no se exportan")
			check(Main.CleanProfileName("a/b!") == "ab", "el nombre del perfil no se limpia")
			if not env.writefile then return "ok", "ajustes bien; sin archivos no probé perfiles" end
			local ok = Main.SaveProfile("_prueba")
			check(ok, "no guardó el perfil")
			local found = table.find(Main.ListProfiles(), "_prueba") ~= nil
			Main.DeleteProfile("_prueba")
			check(found, "el perfil no apareció en la lista")
			return "ok", "ajustes y perfiles de archivo"
		end)

		step("Dispositivo", function()
			return "ok", tostring(Device.Type) .. " · " .. math.floor(Device.Viewport.X) .. "x" .. math.floor(Device.Viewport.Y)
		end)

		local function cleanup()
			if sandbox then pcall(function() sandbox:Destroy() end) sandbox = nil end
			pcall(function() selection:Clear() end)
		end

		local function finish()
			local ok, skipped, failed = 0, 0, 0
			for _, item in ipairs(results) do
				if item.Status == "ok" then ok += 1 elseif item.Status == "skip" then skipped += 1 else failed += 1 end
			end
			summary.Text = " " .. ok .. " bien · " .. skipped .. " omitidas · " .. failed .. " con fallo"
			summary.TextColor3 = failed > 0 and colors.fail or colors.ok
		end

		startButton.Activated:Connect(function()
			if running then return end
			running = true
			table.clear(results)
			for _, child in ipairs(list:GetChildren()) do
				if child:IsA("TextLabel") then child:Destroy() end
			end
			startButton.Text = "Probando..."
			summary.Text = " Probando..."
			summary.TextColor3 = Skin.Text

			task.spawn(function()
				local samples = {}
				local found, problem = pcall(function() samples = discover() end)
				if not found then addResult("fail", "Buscar objetos de ejemplo", tostring(problem)) end
				for _, item in ipairs(steps) do
					local ran, status, detail = pcall(item.Run, samples)
					if ran then
						addResult(status or "ok", item.Name, detail)
					else
						addResult("fail", item.Name, tostring(status))
					end
					task.wait(0.05)
				end
				cleanup()
				finish()
				startButton.Text = "Empezar"
				running = false
			end)
		end)

		copyButton.Activated:Connect(function()
			if #results == 0 then return Main.Notify("Primero toca «Empezar».") end
			if not env.setclipboard then return Main.Notify("Tu ejecutor no permite copiar.") end
			local lines = {"AlanUIdex+ " .. tostring(Main.Version) .. " · " .. tostring(game.PlaceId) .. " · " .. tostring(Device.Type)}
			for _, item in ipairs(results) do
				lines[#lines + 1] = tags[item.Status] .. item.Name .. (item.Detail ~= "" and (" - " .. item.Detail) or "")
			end
			env.setclipboard(table.concat(lines, "\n"))
			Main.Notify("Informe copiado.", "ok")
		end)
	end

	Explorer.InitPropertiesPlus = function()
		local win = Properties.Window
		local toolBar = Properties.GuiElems.ToolBar
		local searchFrame = toolBar:FindFirstChild("SearchFrame")
		win:SetTitle("Propiedades+")

		local function newPanel()
			local f = make("Frame", {
				BackgroundColor3 = SK(45), BorderSizePixel = 0, Active = true, Position = UDim2.new(0, 0, 0, 22),
				Size = UDim2.new(1, 0, 1, -22), ZIndex = 20, Visible = false
			}, win.GuiElems.Content)
			f.DescendantAdded:Connect(function(d)
				if d:IsA("GuiObject") then d.ZIndex = 21 end
			end)
			return f
		end

		local infoPanel, insidePanel, watchPanel, comparePanel = newPanel(), newPanel(), newPanel(), newPanel()
		local info = Explorer.BuildInfo(win, infoPanel)
		local inside = Explorer.BuildInside(win, insidePanel)
		local watcher = Explorer.BuildWatcher(win, watchPanel)
		local compareView = Explorer.BuildCompare(win, comparePanel)
		Explorer.Monitor = watcher
		Explorer.Snaps = compareView

		for _, panel in ipairs({infoPanel, insidePanel, watchPanel, comparePanel}) do
			for _, d in ipairs(panel:GetDescendants()) do
				if d:IsA("GuiObject") then d.ZIndex = 21 end
			end
		end

		local views = {
			{Key = "props", Text = "Propiedades", Short = "Propiedades", Desc = "Los datos del objeto, para verlos y editarlos"},
			{Key = "info", Text = "Información", Short = "Información", Desc = "Qué es, dónde está y qué contiene", Panel = infoPanel, Run = info.Rebuild},
			{Key = "inside", Text = "Dentro", Short = "Dentro", Desc = "Lista de lo que hay dentro, con buscador", Panel = insidePanel, Run = inside.Refresh},
			{Key = "watch", Text = "Vigilante", Short = "Vigilante", Desc = "Te avisa cuando algo cambia", Panel = watchPanel, Run = watcher.Refresh},
			{Key = "compare", Text = "Antes y después", Short = "Comparar", Desc = "Guarda un estado y compáralo después", Panel = comparePanel, Run = compareView.Refresh},
		}

		local viewButton = make("TextButton", {
			Name = "ViewButton", BackgroundColor3 = SK(60), BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 12,
			TextColor3 = Skin.Text, Position = UDim2.new(1, -118, 0, 1), Size = UDim2.new(0, 114, 0, 20)
		}, toolBar)
		round(viewButton, 6)
		outline(viewButton, Skin.Accent, 0.3)
		if searchFrame then searchFrame.Size = UDim2.new(1, -126, 0, 18) end

		local current = views[1]
		local function setView(key)
			for _, v in ipairs(views) do
				if v.Key == key then current = v end
				if v.Panel then v.Panel.Visible = v.Key == key end
			end
			Properties.ViewKey = current.Key
			viewButton.Text = current.Short .. " ▼"
			if searchFrame then searchFrame.Visible = current.Key == "props" end
			if current.Run then current.Run() end
		end

		viewButton.Activated:Connect(function()
			local rows = {}
			for _, v in ipairs(views) do table.insert(rows, {Text = v.Text, Desc = v.Desc, Key = v.Key}) end
			local pos = viewButton.AbsolutePosition
			Explorer.ShowListPopup({
				Title = "Cambiar vista",
				Anchor = Vector2.new(pos.X - 160, pos.Y + 24),
				Rows = rows,
				OnPick = function(row) setView(row.Key) end
			})
		end)

		Explorer.SetPropertiesView = function(key)
			win:Show()
			setView(key)
		end
		setView("props")
	end


	Explorer.Init = function()
		Explorer.LegacyClassIcons = Lib.IconMap.newLinear("rbxasset://textures/ClassImages.PNG", 16,16)
		if Settings.ClassIcon ~= nil and Settings.ClassIcon ~= "Old" then
			iconData = Lib.IconMap.getIconDataFromName(Settings.ClassIcon)
			
			Explorer.ClassIcons = Lib.IconMap.new("rbxassetid://"..tostring(iconData.MapId), iconData.IconSize * iconData.Witdh, iconData.IconSize * iconData.Height,iconData.IconSize,iconData.IconSize)
			local fixed = {}
			for i,v in pairs(iconData.Icons) do
				fixed[i] = v - 1
			end
			
			iconData.Icons = fixed
			Explorer.ClassIcons:SetDict(fixed)
		else
			Explorer.ClassIcons = Lib.IconMap.newLinear("rbxasset://textures/ClassImages.PNG", 16,16)
		end
		
		Explorer.MiscIcons = Main.MiscIcons

		clipboard = {}

		selection = Lib.Set.new()
		selection.ShiftSet = {}
		selection.Changed:Connect(Properties.ShowExplorerProps)
		Explorer.Selection = selection
		Device.OnChange(function() Explorer.UpdateView() Explorer.Refresh() end)
		Device.OnLayoutChange(function() Explorer.UpdateView() Explorer.Refresh() end)

		Explorer.InitRightClick()
		Explorer.InitInsertObject()
		Explorer.SetSortingEnabled(Settings.Explorer.Sorting)
		Explorer.Expanded = setmetatable({},{__mode = "k"})
		Explorer.SearchExpanded = setmetatable({},{__mode = "k"})
		expanded = Explorer.Expanded

		nilNode.Obj.Name = "Nil Instances"
		nilNode.Locked = true

		local explorerItems = create({
			{1,"Folder",{Name="ExplorerItems",}},
			{2,"Frame",{BackgroundColor3=SK(52),BorderSizePixel=0,Name="ToolBar",Parent={1},Size=UDim2.new(1,0,0,22),}},
			{3,"Frame",{BackgroundColor3=SK(38),BorderColor3=SK(30),BorderSizePixel=0,Name="SearchFrame",Parent={2},Position=UDim2.new(0,3,0,1),Size=UDim2.new(1,-6,0,18),}},
			{4,"TextBox",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,ClearTextOnFocus=false,Font=3,Name="SearchBox",Parent={3},PlaceholderColor3=SK(100),PlaceholderText="Buscar en el juego",Position=UDim2.new(0,4,0,0),Size=UDim2.new(1,-24,0,18),Text="",TextColor3=Skin.Text,TextSize=14,TextXAlignment=0,}},
			{5,"UICorner",{CornerRadius=UDim.new(0,2),Parent={3},}},
			{6,"UIStroke",{Thickness=1.4,Parent={3},Color=SK(42)}},
			{7,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(32),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Reset",Parent={3},Position=UDim2.new(1,-17,0,1),Size=UDim2.new(0,16,0,16),Text="",TextColor3=Skin.Text,TextSize=14,}},
			{8,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5034718129",ImageColor3=SK(100),Parent={7},Size=UDim2.new(0,16,0,16),}},
			{9,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(32),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Refresh",Parent={2},Position=UDim2.new(1,-20,0,1),Size=UDim2.new(0,18,0,18),Text="",TextColor3=Skin.Text,TextSize=14,Visible=false,}},
			{10,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5642310344",Parent={9},Position=UDim2.new(0,3,0,3),Size=UDim2.new(0,12,0,12),}},
			{11,"Frame",{BackgroundColor3=SK(40),BorderSizePixel=0,Name="ScrollCorner",Parent={1},Position=UDim2.new(1,-16,1,-16),Size=UDim2.new(0,16,0,16),Visible=false,}},
			{12,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,ClipsDescendants=true,Name="List",Parent={1},Position=UDim2.new(0,0,0,23),Size=UDim2.new(1,0,1,-23),}}
		})

		toolBar = explorerItems.ToolBar
		treeFrame = explorerItems.List

		Explorer.GuiElems.ToolBar = toolBar
		Explorer.GuiElems.TreeFrame = treeFrame

		scrollV = Lib.ScrollBar.new()		
		scrollV.WheelIncrement = 3
		scrollV.Gui.Position = UDim2.new(1,-16,0,23)
		scrollV:SetScrollFrame(treeFrame)
		scrollV.Scrolled:Connect(function()
			Explorer.Index = scrollV.Index
			Explorer.Refresh()
		end)

		scrollH = Lib.ScrollBar.new(true)
		scrollH.Increment = 5
		scrollH.WheelIncrement = Explorer.EntryIndent
		scrollH.Gui.Position = UDim2.new(0,0,1,-16)
		scrollH.Scrolled:Connect(function()
			Explorer.Refresh()
		end)

		local window = Lib.Window.new()
		Explorer.Window = window
		window:SetTitle("Explorador")
		window.GuiElems.Line.Position = UDim2.new(0,0,0,22)

		Explorer.InitEntryTemplate()
		toolBar.Parent = window.GuiElems.Content
		treeFrame.Parent = window.GuiElems.Content
		explorerItems.ScrollCorner.Parent = window.GuiElems.Content
		scrollV.Gui.Parent = window.GuiElems.Content
		scrollH.Gui.Parent = window.GuiElems.Content

		Explorer.InitRenameBox()
		Explorer.InitSearch()
		Explorer.InitActionBar()
		Explorer.InitNavigation()
		Explorer.InitDelCleaner()
		selection.Changed:Connect(Explorer.UpdateSelectionVisuals)

		window.GuiElems.Main:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if Explorer.Active then
				Explorer.UpdateView()
				Explorer.Refresh()
			end
		end)
		window.OnActivate:Connect(function()
			Explorer.Active = true
			Explorer.UpdateView()
			Explorer.Update()
			Explorer.Refresh()
		end)
		window.OnRestore:Connect(function()
			Explorer.Active = true
			Explorer.UpdateView()
			Explorer.Update()
			Explorer.Refresh()
		end)
		window.OnDeactivate:Connect(function() Explorer.Active = false end)
		window.OnMinimize:Connect(function() Explorer.Active = false end)

		autoUpdateSearch = Settings.Explorer.AutoUpdateSearch

		nodes[game] = {Obj = game}
		expanded[nodes[game]] = true

		if env.getnilinstances then
			nodes[nilNode.Obj] = nilNode
		end

		Explorer.SetupConnections()

		local insts = getDescendants(game)
		if Main.Elevated then
			for i = 1,#insts do
				local obj = insts[i]
				local par = nodes[ffa(obj,"Instance")]
				if not par then continue end
				local newNode = {
					Obj = obj,
					Parent = par,
				}
				nodes[obj] = newNode
				par[#par+1] = newNode
			end
		else
			for i = 1,#insts do
				local obj = insts[i]
				local s,parObj = pcall(ffa,obj,"Instance")
				local par = nodes[parObj]
				if not par then continue end
				local newNode = {
					Obj = obj,
					Parent = par,
				}
				nodes[obj] = newNode
				par[#par+1] = newNode
			end
		end
	end

	return Explorer
end

return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end,
["Lib"] = function()

local Main,Lib,Apps,Settings
local Explorer, Properties, ScriptViewer, Notebook
local API,RMD,env,service,plr,create,createSimple

local function initDeps(data)
	Main = data.Main
	Lib = data.Lib
	Apps = data.Apps
	Settings = data.Settings

	API = data.API
	RMD = data.RMD
	env = data.env
	service = data.service
	plr = data.plr
	create = data.create
	createSimple = data.createSimple
end

local function initAfterMain()
	Explorer = Apps.Explorer
	Properties = Apps.Properties
	ScriptViewer = Apps.ScriptViewer
	Notebook = Apps.Notebook
end

local function main()
	local Lib = {}

	Lib.Gesture = {Owner = nil}

	Lib.ClaimGesture = function(name)
		local g = Lib.Gesture
		if g.Owner and g.Owner ~= name then return false end
		g.Owner = name
		return true
	end

	Lib.OwnsGesture = function(name)
		return Lib.Gesture.Owner == name
	end

	Resources.Connect(service.UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			task.defer(function() Lib.Gesture.Owner = nil end)
		end
	end)

	local renderStepped = service.RunService.RenderStepped
	local signalWait = renderStepped.wait
	local PH = newproxy()
	local SIGNAL = newproxy()

	local function initObj(props,mt)
		local type = type
		local function copy(t)
			local res = {}
			for i,v in pairs(t) do
				if v == SIGNAL then
					res[i] = Lib.Signal.new()
				elseif type(v) == "table" then
					res[i] = copy(v)
				else
					res[i] = v
				end
			end		
			return res
		end

		local newObj = copy(props)
		return setmetatable(newObj,mt)
	end

	local function getGuiMT(props,funcs)
		return {__index = function(self,ind) if not props[ind] then return funcs[ind] or self.Gui[ind] end end,
		__newindex = function(self,ind,val) if not props[ind] then self.Gui[ind] = val else rawset(self,ind,val) end end}
	end


	Lib.FormatLuaString = (function()
		local string = string
		local gsub = string.gsub
		local format = string.format
		local char = string.char
		local cleanTable = {['"'] = '\\"', ['\\'] = '\\\\'}
		for i = 0,31 do
			cleanTable[char(i)] = "\\"..format("%03d",i)
		end
		for i = 127,255 do
			cleanTable[char(i)] = "\\"..format("%03d",i)
		end

		return function(str)
			return gsub(str,"[\"\\\0-\31\127-\255]",cleanTable)
		end
	end)()

	Lib.CheckMouseInGui = function(gui)
		if gui == nil then return false end
		local mouse = Main.Mouse
		local guiPosition = gui.AbsolutePosition
		local guiSize = gui.AbsoluteSize	

		return mouse.X >= guiPosition.X and mouse.X < guiPosition.X + guiSize.X and mouse.Y >= guiPosition.Y and mouse.Y < guiPosition.Y + guiSize.Y
	end

	Lib.IsShiftDown = function()
		return service.UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or service.UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
	end

	Lib.IsCtrlDown = function()
		return service.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or service.UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
	end

	Lib.CreateArrow = function(size,num,dir)
		local max = num
		local arrowFrame = createSimple("Frame",{
			BackgroundTransparency = 1,
			Name = "Arrow",
			Size = UDim2.new(0,size,0,size)
		})
		if dir == "up" then
			for i = 1,num do
				local newLine = createSimple("Frame",{
					BackgroundColor3 = Color3.new(220/255,220/255,220/255),
					BorderSizePixel = 0,
					Position = UDim2.new(0,math.floor(size/2)-(i-1),0,math.floor(size/2)+i-math.floor(max/2)-1),
					Size = UDim2.new(0,i+(i-1),0,1),
					Parent = arrowFrame
				})
			end
			return arrowFrame
		elseif dir == "down" then
			for i = 1,num do
				local newLine = createSimple("Frame",{
					BackgroundColor3 = Color3.new(220/255,220/255,220/255),
					BorderSizePixel = 0,
					Position = UDim2.new(0,math.floor(size/2)-(i-1),0,math.floor(size/2)-i+math.floor(max/2)+1),
					Size = UDim2.new(0,i+(i-1),0,1),
					Parent = arrowFrame
				})
			end
			return arrowFrame
		elseif dir == "left" then
			for i = 1,num do
				local newLine = createSimple("Frame",{
					BackgroundColor3 = Color3.new(220/255,220/255,220/255),
					BorderSizePixel = 0,
					Position = UDim2.new(0,math.floor(size/2)+i-math.floor(max/2)-1,0,math.floor(size/2)-(i-1)),
					Size = UDim2.new(0,1,0,i+(i-1)),
					Parent = arrowFrame
				})
			end
			return arrowFrame
		elseif dir == "right" then
			for i = 1,num do
				local newLine = createSimple("Frame",{
					BackgroundColor3 = Color3.new(220/255,220/255,220/255),
					BorderSizePixel = 0,
					Position = UDim2.new(0,math.floor(size/2)-i+math.floor(max/2)+1,0,math.floor(size/2)-(i-1)),
					Size = UDim2.new(0,1,0,i+(i-1)),
					Parent = arrowFrame
				})
			end
			return arrowFrame
		end
		error("r u ok")
	end

	Lib.ParseXML = (function()
		local func = function()

			local string, print, pairs = string, print, pairs

			local trim = function(s)
				local from = s:match"^%s*()"
				return from > #s and "" or s:match(".*%S", from)
			end

			local gtchar = string.byte('>', 1)
			local slashchar = string.byte('/', 1)
			local D = string.byte('D', 1)
			local E = string.byte('E', 1)

			local parse, parseText, defaultEntityTable, replaceEntities, createEntityTable

			function parse(s, evalEntities)
				s = s:gsub('<!%-%-(.-)%-%->', '')

				local entities, tentities = {}

				if evalEntities then
					local pos = s:find('<[_%w]')
					if pos then
						s:sub(1, pos):gsub('<!ENTITY%s+([_%w]+)%s+(.)(.-)%2', function(name, q, entity)
							entities[#entities+1] = {name=name, value=entity}
						end)
						tentities = createEntityTable(entities)
						s = replaceEntities(s:sub(pos), tentities)
					end
				end

				local t, l = {}, {}

				local addtext = function(txt)
					txt = txt:match'^%s*(.*%S)' or ''
					if #txt ~= 0 then
						t[#t+1] = {text=txt}
					end		
				end

				s:gsub('<([?!/]?)([-:_%w]+)%s*(/?>?)([^<]*)', function(type, name, closed, txt)
					if #type == 0 then
						local a = {}
						if #closed == 0 then
							local len = 0
							for all,aname,_,value,starttxt in string.gmatch(txt, "(.-([-_%w]+)%s*=%s*(.)(.-)%3%s*(/?>?))") do
								len = len + #all
								a[aname] = value
								if #starttxt ~= 0 then
									txt = txt:sub(len+1)
									closed = starttxt
									break
								end
							end
						end
						t[#t+1] = {tag=name, attrs=a, children={}}

						if closed:byte(1) ~= slashchar then
							l[#l+1] = t
							t = t[#t].children
						end

						addtext(txt)
					elseif '/' == type then
						t = l[#l]
						l[#l] = nil

						addtext(txt)
					elseif '!' == type then
						if E == name:byte(1) then
							txt:gsub('([_%w]+)%s+(.)(.-)%2', function(name, q, entity)
								entities[#entities+1] = {name=name, value=entity}
							end, 1)
						end
					end
				end)

				return {children=t, entities=entities, tentities=tentities}
			end

			function parseText(txt)
				return parse(txt)
			end

			function defaultEntityTable()
				return { quot='"', apos='\'', lt='<', gt='>', amp='&', tab='\t', nbsp=' ', }
			end

			function replaceEntities(s, entities)
				return s:gsub('&([^;]+);', entities)
			end

			function createEntityTable(docEntities, resultEntities)
				local entities = resultEntities or defaultEntityTable()
				for _,e in pairs(docEntities) do
					e.value = replaceEntities(e.value, entities)
					entities[e.name] = e.value
				end
				return entities
			end

			return parseText
		end
		local newEnv = setmetatable({},{__index = getfenv()})
		setfenv(func,newEnv)
		return func()
	end)()

	Lib.FastWait = function(s)
		if not s then return signalWait(renderStepped) end
		local start = tick()
		while tick() - start < s do signalWait(renderStepped) end
	end

	Lib.ButtonAnim = function(button,data)
		local holding = false
		local disabled = false
		local mode = data and data.Mode or 1
		local control = {}

		if mode == 2 then
			local lerpTo = data.LerpTo or Color3.new(0,0,0)
			local delta = data.LerpDelta or 0.2
			control.StartColor = data.StartColor or button.BackgroundColor3
			control.PressColor = data.PressColor or control.StartColor:lerp(lerpTo,delta)
			control.HoverColor = data.HoverColor or control.StartColor:lerp(control.PressColor,0.6)
			control.OutlineColor = data.OutlineColor
		end

		button.InputBegan:Connect(function(input)
			if disabled then return end

			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				if not holding then
					if mode == 1 then
						button.BackgroundTransparency = 0.4
					elseif mode == 2 then
						button.BackgroundColor3 = control.HoverColor
					end
				end
			elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				holding = true
				if mode == 1 then
					button.BackgroundTransparency = 0
				elseif mode == 2 then
					button.BackgroundColor3 = control.PressColor
					if control.OutlineColor then button.BorderColor3 = control.PressColor end
				end
			end
		end)

		button.InputEnded:Connect(function(input)
			if disabled then return end

			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				if not holding then
					if mode == 1 then
						button.BackgroundTransparency = 1
					elseif mode == 2 then
						button.BackgroundColor3 = control.StartColor
					end
				end
			elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				holding = false
				if mode == 1 then
					button.BackgroundTransparency = Lib.CheckMouseInGui(button) and 0.4 or 1
				elseif mode == 2 then
					button.BackgroundColor3 = Lib.CheckMouseInGui(button) and control.HoverColor or control.StartColor
					if control.OutlineColor then button.BorderColor3 = control.OutlineColor end
				end
			end
		end)

		control.Disable = function()
			disabled = true
			holding = false

			if mode == 1 then
				button.BackgroundTransparency = 1
			elseif mode == 2 then
				button.BackgroundColor3 = control.StartColor
			end
		end

		control.Enable = function()
			disabled = false
		end

		return control
	end

	Lib.FindAndRemove = function(t,item)
		local pos = table.find(t,item)
		if pos then table.remove(t,pos) end
	end

	Lib.AttachTo = function(obj,data)
		local target,posOffX,posOffY,sizeOffX,sizeOffY,resize,con
		local disabled = false

		local function update()
			if not obj or not target then return end

			local targetPos = target.AbsolutePosition
			local targetSize = target.AbsoluteSize
			obj.Position = UDim2.new(0,targetPos.X + posOffX,0,targetPos.Y + posOffY)
			if resize then obj.Size = UDim2.new(0,targetSize.X + sizeOffX,0,targetSize.Y + sizeOffY) end
		end

		local function setup(o,data)
			obj = o
			data = data or {}
			target = data.Target
			posOffX = data.PosOffX or 0
			posOffY = data.PosOffY or 0
			sizeOffX = data.SizeOffX or 0
			sizeOffY = data.SizeOffY or 0
			resize = data.Resize or false

			if con then con:Disconnect() con = nil end
			if target then
				con = target.Changed:Connect(function(prop)
					if not disabled and prop == "AbsolutePosition" or prop == "AbsoluteSize" then
						update()
					end
				end)
			end

			update()
		end
		setup(obj,data)

		return {
			SetData = function(obj,data)
				setup(obj,data)
			end,
			Enable = function()
				disabled = false
				update()
			end,
			Disable = function()
				disabled = true
			end,
			Destroy = function()
				if con then con:Disconnect() con = nil end
			end,
		}
	end

	Lib.ProtectedGuis = {}

	Lib.ShowGui = Main.SecureGui

	Lib.ColorToBytes = function(col)
		local round = math.round
		return string.format("%d, %d, %d",round(col.r*255),round(col.g*255),round(col.b*255))
	end

	Lib.ReadFile = function(filename)
		if not env.readfile then return end

		local s,contents = pcall(env.readfile,filename)
		if s and contents then return contents end
	end

	Lib.DeferFunc = function(f,...)
		signalWait(renderStepped)
		return f(...)
	end

	Lib.LoadCustomAsset = function(filepath)
		if not env.getcustomasset or not env.isfile or not env.isfile(filepath) then return end

		return env.getcustomasset(filepath)
	end

	
	Lib.CleanName = function(text, limit)
		text = tostring(text or "")
		text = text:gsub("[%c\\/:*?\"<>|]", "_")
		text = text:gsub("[\240-\247][\128-\191]*", "")
		text = text:gsub("[\224-\239][\128-\191]*", "")
		text = text:gsub("%s+", " "):gsub("_+", "_")
		text = text:gsub("^[%s%.]+", ""):gsub("[%s%.]+$", "")
		if limit and #text > limit then
			local ok, offset = pcall(utf8.offset, text, limit + 1)
			text = text:sub(1, ok and offset and offset - 1 or limit)
			text = text:gsub("[%s%.]+$", "")
		end
		return text
	end

	Lib.GameFolder = function(create)
		local ok, placeName = pcall(function() return game.Name end)
		local clean = Lib.CleanName(ok and placeName or "", 40)
		if game.PlaceId == 0 and clean == "" then clean = "Estudio" end
		local folderName = tostring(game.PlaceId) .. (clean ~= "" and ("_" .. clean) or "")
		local path = "DataExplorer/saved/" .. folderName
		if not create then return path end
		if not env.makefolder then return nil end
		for _, level in ipairs({"DataExplorer", "DataExplorer/saved", path}) do
			if not (env.isfolder and env.isfolder(level)) then pcall(env.makefolder, level) end
		end
		if env.isfolder and not env.isfolder(path) then return nil end
		return path
	end

	Lib.PlanFileName = function(base, kind)
		local name = Lib.CleanName(base, 60)
		if name == "" then name = "archivo" end
		if kind and kind ~= "" then
			local tag = "(" .. Lib.CleanName(kind, 30) .. ")"
			if tag ~= "()" and name:sub(-#tag) ~= tag then name = name .. tag end
		end
		return name
	end

	Lib.SaveToGame = function(base, kind, content, extension)
		if not env.writefile then return nil, "Tu ejecutor no permite guardar archivos." end
		extension = tostring(extension or "txt"):lower():gsub("[^%w]", "")
		if extension == "" then extension = "txt" end
		local name = Lib.PlanFileName(base, kind)
		local folder = Lib.GameFolder(true)
		local prefix = folder and (folder .. "/") or ("Place_" .. game.PlaceId .. "_")
		local path = prefix .. name .. "." .. extension
		local renamed = false
		if env.isfile and env.isfile(path) then
			local counter = 2
			while counter < 100 and env.isfile(prefix .. name .. "_" .. counter .. "." .. extension) do counter += 1 end
			path = prefix .. name .. "_" .. counter .. "." .. extension
			renamed = true
		end
		local ok, problem = pcall(env.writefile, path, content or "")
		if not ok then return nil, "No se pudo escribir el archivo: " .. tostring(problem):sub(1, 120) end
		return path, nil, renamed
	end

	local saveState = {}
	local function resolveSave(win)
		local typed = win.Elements.NameBox.TextBox.Text
		local base = typed ~= "" and typed or saveState.Default or ""
		local extension = saveState.Ext or base:match("%.([%w]+)$") or "txt"
		base = (base:gsub("%.[%w]+$", ""))
		return base, extension
	end
	local function updateSavePreview()
		local win = ScriptViewer.SaveAsWindow
		if not win then return end
		if type(saveState.Code) == "string" then
			local base, extension = resolveSave(win)
			win.Elements.Preview.Text = "Se guardar\u{00e1} como: " .. Lib.PlanFileName(base, saveState.Kind) .. "." .. extension
		else
			win.Elements.Preview.Text = ""
		end
	end
	local function doSave(win)
		local base, extension = resolveSave(win)
		if type(saveState.Code) == "string" then
			local path, problem, renamed = Lib.SaveToGame(base, saveState.Kind, saveState.Code, extension)
			if not path then
				win.Elements.Error.Text = problem
				Main.Notify(problem, "error")
				return
			end
			Main.Notify("Guardado en " .. path .. (renamed and " (ya hab\u{00ed}a uno igual, se a\u{00f1}adi\u{00f3} un n\u{00fa}mero)" or ""), "ok")
		elseif type(saveState.Code) == "function" then
			local ok, problem = pcall(saveState.Code, base .. "." .. extension)
			if not ok then
				win.Elements.Error.Text = "Error: " .. tostring(problem):sub(1, 120)
				Main.Notify("No se pudo guardar: " .. tostring(problem):sub(1, 120), "error")
				return
			end
		end
		win:Close()
	end

	Lib.SaveAsPrompt = function(filename, codeToSave, ext, kind)
		local win = ScriptViewer.SaveAsWindow
		if not win then
			win = Lib.Window.new()
			win.Alignable = false
			win.Resizable = false
			win:SetTitle("Guardar como")
			win:SetSize(300,117)

			local saveButton = Lib.Button.new()
			local nameLabel = Lib.Label.new()
			nameLabel.Text = "Nombre"
			nameLabel.Position = UDim2.new(0,30,0,10)
			nameLabel.Size = UDim2.new(0,40,0,20)
			win:Add(nameLabel)

			local nameBox = Lib.ViewportTextBox.new()
			nameBox.Position = UDim2.new(0,75,0,10)
			nameBox.Size = UDim2.new(0,220,0,20)
			win:Add(nameBox,"NameBox")

			nameBox.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
				saveButton:SetDisabled(#nameBox:GetText() == 0 and (saveState.Default or "") == "")
				updateSavePreview()
			end)

			local previewLabel = Lib.Label.new()
			previewLabel.Text = ""
			previewLabel.Position = UDim2.new(0,5,0,34)
			previewLabel.Size = UDim2.new(1,-10,0,20)
			previewLabel.TextColor3 = Color3.fromRGB(150,150,150)
			win:Add(previewLabel,"Preview")

			local errorLabel = Lib.Label.new()
			errorLabel.Text = ""
			errorLabel.Position = UDim2.new(0,5,1,-45)
			errorLabel.Size = UDim2.new(1,-10,0,20)
			errorLabel.TextColor3 = Settings.Theme.Important
			win.ErrorLabel = errorLabel
			win:Add(errorLabel,"Error")

			local cancelButton = Lib.Button.new()
			cancelButton.AnchorPoint = Vector2.new(1,1)
			cancelButton.Text = "Cancelar"
			cancelButton.Position = UDim2.new(1,-5,1,-5)
			cancelButton.Size = UDim2.new(0.5,-10,0,20)
			cancelButton.OnClick:Connect(function()
				win:Close()
			end)
			win:Add(cancelButton)

			saveButton.Text = "Guardar"
			saveButton.AnchorPoint = Vector2.new(0,1)
			saveButton.Position = UDim2.new(0,5,1,-5)
			saveButton.Size = UDim2.new(0.5,-5,0,20)
			saveButton.OnClick:Connect(function()
				doSave(win)
			end)

			win:Add(saveButton,"SaveButton")

			ScriptViewer.SaveAsWindow = win
		end

		saveState.Default = filename or ""
		saveState.Code = codeToSave
		saveState.Ext = ext
		saveState.Kind = kind

		win:SetTitle("Guardar como")
		win.Elements.Error.Text = ""
		win.Elements.NameBox:SetText(filename or "")
		win.Elements.SaveButton:SetDisabled((filename or "") == "")
		updateSavePreview()

		win:Show()
	end

	Lib.Signal = (function()
		local funcs = {}

		local disconnect = function(con)
			local pos = table.find(con.Signal.Connections,con)
			if pos then table.remove(con.Signal.Connections,pos) end
		end

		funcs.Connect = function(self,func)
			if type(func) ~= "function" then error("Attempt to connect a non-function") end		
			local con = {
				Signal = self,
				Func = func,
				Disconnect = disconnect
			}
			self.Connections[#self.Connections+1] = con
			return con
		end

		funcs.Fire = function(self,...)
			for i,v in next,self.Connections do
				xpcall(coroutine.wrap(v.Func),function(e) warn(e.."\n"..debug.traceback()) end,...)
			end
		end

		local mt = {
			__index = funcs,
			__tostring = function(self)
				return "Signal: " .. tostring(#self.Connections) .. " Connections"
			end
		}

		local function new()
			local obj = {}
			obj.Connections = {}

			return setmetatable(obj,mt)
		end

		return {new = new}
	end)()

	Lib.Set = (function()
		local funcs = {}

		funcs.Add = function(self,obj)
			if self.Map[obj] then return end

			local list = self.List
			list[#list+1] = obj
			self.Map[obj] = true
			self.Changed:Fire()
		end

		funcs.AddTable = function(self,t)
			local changed
			local list,map = self.List,self.Map
			for i = 1,#t do
				local elem = t[i]
				if not map[elem] then
					list[#list+1] = elem
					map[elem] = true
					changed = true
				end
			end
			if changed then self.Changed:Fire() end
		end

		funcs.Remove = function(self,obj)
			if not self.Map[obj] then return end

			local list = self.List
			local pos = table.find(list,obj)
			if pos then table.remove(list,pos) end
			self.Map[obj] = nil
			self.Changed:Fire()
		end

		funcs.RemoveTable = function(self,t)
			local changed
			local list,map = self.List,self.Map
			local removeSet = {}
			for i = 1,#t do
				local elem = t[i]
				map[elem] = nil
				removeSet[elem] = true
			end

			for i = #list,1,-1 do
				local elem = list[i]
				if removeSet[elem] then
					table.remove(list,i)
					changed = true
				end
			end
			if changed then self.Changed:Fire() end
		end

		funcs.Set = function(self,obj)
			if #self.List == 1 and self.List[1] == obj then return end

			self.List = {obj}
			self.Map = {[obj] = true}
			self.Changed:Fire()
		end

		funcs.SetTable = function(self,t)
			local newList,newMap = {},{}
			self.List,self.Map = newList,newMap
			table.move(t,1,#t,1,newList)
			for i = 1,#t do
				newMap[t[i]] = true
			end
			self.Changed:Fire()
		end

		funcs.Clear = function(self)
			if #self.List == 0 then return end
			self.List = {}
			self.Map = {}
			self.Changed:Fire()
		end

		local mt = {__index = funcs}

		local function new()
			local obj = setmetatable({
				List = {},
				Map = {},
				Changed = Lib.Signal.new()
			},mt)

			return obj
		end

		return {new = new}
	end)()
	
	Lib.IconMap = (function()
		local funcs = {}
		local IconList = {
			Old = {
				MapId = 483448923,
				IconSize = 16,
				Witdh = 16,
				Height = 16,
				Icons = {
					["Accessory"] = 32;
					["Accoutrement"] = 32;
					["AdService"] = 73;
					["Animation"] = 60;
					["AnimationController"] = 60;
					["AnimationTrack"] = 60;
					["Animator"] = 60;
					["ArcHandles"] = 56;
					["AssetService"] = 72;
					["Attachment"] = 34;
					["Backpack"] = 20;
					["BadgeService"] = 75;
					["BallSocketConstraint"] = 89;
					["BillboardGui"] = 64;
					["BinaryStringValue"] = 4;
					["BindableEvent"] = 67;
					["BindableFunction"] = 66;
					["BlockMesh"] = 8;
					["BloomEffect"] = 90;
					["BlurEffect"] = 90;
					["BodyAngularVelocity"] = 14;
					["BodyForce"] = 14;
					["BodyGyro"] = 14;
					["BodyPosition"] = 14;
					["BodyThrust"] = 14;
					["BodyVelocity"] = 14;
					["BoolValue"] = 4;
					["BoxHandleAdornment"] = 54;
					["BrickColorValue"] = 4;
					["Camera"] = 5;
					["CFrameValue"] = 4;
					["CharacterMesh"] = 60;
					["Chat"] = 33;
					["ClickDetector"] = 41;
					["CollectionService"] = 30;
					["Color3Value"] = 4;
					["ColorCorrectionEffect"] = 90;
					["ConeHandleAdornment"] = 54;
					["Configuration"] = 58;
					["ContentProvider"] = 72;
					["ContextActionService"] = 41;
					["CoreGui"] = 46;
					["CoreScript"] = 18;
					["CornerWedgePart"] = 1;
					["CustomEvent"] = 4;
					["CustomEventReceiver"] = 4;
					["CylinderHandleAdornment"] = 54;
					["CylinderMesh"] = 8;
					["CylindricalConstraint"] = 89;
					["Debris"] = 30;
					["Decal"] = 7;
					["Dialog"] = 62;
					["DialogChoice"] = 63;
					["DoubleConstrainedValue"] = 4;
					["Explosion"] = 36;
					["FileMesh"] = 8;
					["Fire"] = 61;
					["Flag"] = 38;
					["FlagStand"] = 39;
					["FloorWire"] = 4;
					["Folder"] = 70;
					["ForceField"] = 37;
					["Frame"] = 48;
					["GamePassService"] = 19;
					["Glue"] = 34;
					["GuiButton"] = 52;
					["GuiMain"] = 47;
					["GuiService"] = 47;
					["Handles"] = 53;
					["HapticService"] = 84;
					["Hat"] = 45;
					["HingeConstraint"] = 89;
					["Hint"] = 33;
					["HopperBin"] = 22;
					["HttpService"] = 76;
					["Humanoid"] = 9;
					["ImageButton"] = 52;
					["ImageLabel"] = 49;
					["InsertService"] = 72;
					["IntConstrainedValue"] = 4;
					["IntValue"] = 4;
					["JointInstance"] = 34;
					["JointsService"] = 34;
					["Keyframe"] = 60;
					["KeyframeSequence"] = 60;
					["KeyframeSequenceProvider"] = 60;
					["Lighting"] = 13;
					["LineHandleAdornment"] = 54;
					["LocalScript"] = 18;
					["LogService"] = 87;
					["MarketplaceService"] = 46;
					["Message"] = 33;
					["Model"] = 2;
					["ModuleScript"] = 71;
					["Motor"] = 34;
					["Motor6D"] = 34;
					["MoveToConstraint"] = 89;
					["NegateOperation"] = 78;
					["NetworkClient"] = 16;
					["NetworkReplicator"] = 29;
					["NetworkServer"] = 15;
					["NumberValue"] = 4;
					["ObjectValue"] = 4;
					["Pants"] = 44;
					["ParallelRampPart"] = 1;
					["Part"] = 1;
					["ParticleEmitter"] = 69;
					["PartPairLasso"] = 57;
					["PathfindingService"] = 37;
					["Platform"] = 35;
					["Player"] = 12;
					["PlayerGui"] = 46;
					["Players"] = 21;
					["PlayerScripts"] = 82;
					["PointLight"] = 13;
					["PointsService"] = 83;
					["Pose"] = 60;
					["PrismaticConstraint"] = 89;
					["PrismPart"] = 1;
					["PyramidPart"] = 1;
					["RayValue"] = 4;
					["ReflectionMetadata"] = 86;
					["ReflectionMetadataCallbacks"] = 86;
					["ReflectionMetadataClass"] = 86;
					["ReflectionMetadataClasses"] = 86;
					["ReflectionMetadataEnum"] = 86;
					["ReflectionMetadataEnumItem"] = 86;
					["ReflectionMetadataEnums"] = 86;
					["ReflectionMetadataEvents"] = 86;
					["ReflectionMetadataFunctions"] = 86;
					["ReflectionMetadataMember"] = 86;
					["ReflectionMetadataProperties"] = 86;
					["ReflectionMetadataYieldFunctions"] = 86;
					["RemoteEvent"] = 80;
					["RemoteFunction"] = 79;
					["ReplicatedFirst"] = 72;
					["ReplicatedStorage"] = 72;
					["RightAngleRampPart"] = 1;
					["RocketPropulsion"] = 14;
					["RodConstraint"] = 89;
					["RopeConstraint"] = 89;
					["Rotate"] = 34;
					["RotateP"] = 34;
					["RotateV"] = 34;
					["RunService"] = 66;
					["ScreenGui"] = 47;
					["Script"] = 6;
					["ScrollingFrame"] = 48;
					["Seat"] = 35;
					["Selection"] = 55;
					["SelectionBox"] = 54;
					["SelectionPartLasso"] = 57;
					["SelectionPointLasso"] = 57;
					["SelectionSphere"] = 54;
					["ServerScriptService"] = 0;
					["ServerStorage"] = 74;
					["Shirt"] = 43;
					["ShirtGraphic"] = 40;
					["SkateboardPlatform"] = 35;
					["Sky"] = 28;
					["SlidingBallConstraint"] = 89;
					["Smoke"] = 59;
					["Snap"] = 34;
					["Sound"] = 11;
					["SoundService"] = 31;
					["Sparkles"] = 42;
					["SpawnLocation"] = 25;
					["SpecialMesh"] = 8;
					["SphereHandleAdornment"] = 54;
					["SpotLight"] = 13;
					["SpringConstraint"] = 89;
					["StarterCharacterScripts"] = 82;
					["StarterGear"] = 20;
					["StarterGui"] = 46;
					["StarterPack"] = 20;
					["StarterPlayer"] = 88;
					["StarterPlayerScripts"] = 82;
					["Status"] = 2;
					["StringValue"] = 4;
					["SunRaysEffect"] = 90;
					["SurfaceGui"] = 64;
					["SurfaceLight"] = 13;
					["SurfaceSelection"] = 55;
					["Team"] = 24;
					["Teams"] = 23;
					["TeleportService"] = 81;
					["Terrain"] = 65;
					["TerrainRegion"] = 65;
					["TestService"] = 68;
					["TextBox"] = 51;
					["TextButton"] = 51;
					["TextLabel"] = 50;
					["Texture"] = 10;
					["TextureTrail"] = 4;
					["Tool"] = 17;
					["TouchTransmitter"] = 37;
					["TrussPart"] = 1;
					["UnionOperation"] = 77;
					["UserInputService"] = 84;
					["Vector3Value"] = 4;
					["VehicleSeat"] = 35;
					["VelocityMotor"] = 34;
					["WedgePart"] = 1;
					["Weld"] = 34;
					["Workspace"] = 19;

				}
			},
			Vanilla3 = {
				MapId = (114851699900089),
				IconSize = 32,
				Witdh = 25,
				Height = 25,
				Icons = {
					Accessory = 1,
					Accoutrement = 2,
					Actor = 3,
					AdGui = 4,
					AdPortal = 5,
					AdService = 6,
					AdvancedDragger = 7,
					AirController = 8,
					AlignOrientation = 9,
					AlignPosition = 10,
					AnalysticsService = 11,
					AnalysticsSettings = 12,
					AnalyticsService = 13,
					AngularVelocity = 14,
					Animation = 15,
					AnimationClip = 16,
					AnimationClipProvider = 17,
					AnimationController = 18,
					AnimationFromVideoCreatorService = 19,
					AnimationFromVideoCreatorStudioService = 20,
					AnimationRigData = 21,
					AnimationStreamTrack = 22,
					AnimationTrack = 23,
					Animator = 24,
					AppStorageService = 25,
					AppUpdateService = 26,
					ArcHandles = 27,
					AssetCounterService = 28,
					AssetDeliveryProxy = 29,
					AssetImportService = 30,
					AssetImportSession = 31,
					AssetManagerService = 32,
					AssetService = 33,
					AssetSoundEffect = 34,
					Atmosphere = 35,
					Attachment = 36,
					AvatarEditorService = 37,
					AvatarImportService = 38,
					Backpack = 39,
					BackpackItem = 40,
					BadgeService = 41,
					BallSocketConstraint = 42,
					BasePart = 43,
					BasePlayerGui = 44,
					BaseScript = 45,
					BaseWrap = 46,
					Beam = 47,
					BevelMesh = 48,
					BillboardGui = 49,
					BinaryStringValue = 50,
					BindableEvent = 51,
					BindableFunction = 52,
					BlockMesh = 53,
					BloomEffect = 54,
					BlurEffect = 55,
					BodyAngularVelocity = 56,
					BodyColors = 57,
					BodyForce = 58,
					BodyGyro = 59,
					BodyMover = 60,
					BodyPosition = 61,
					BodyThrust = 62,
					BodyVelocity = 63,
					Bone = 64,
					BoolValue = 65,
					BoxHandleAdornment = 66,
					Breakpoint = 67,
					BreakpointManager = 68,
					BrickColorValue = 69,
					BrowserService = 70,
					BubbleChatConfiguration = 71,
					BulkImportService = 72,
					CacheableContentProvider = 73,
					CalloutService = 74,
					Camera = 75,
					CanvasGroup = 76,
					CatalogPages = 77,
					CFrameValue = 78,
					ChangeHistoryService = 79,
					ChannelSelectorSoundEffect = 80,
					CharacterAppearance = 81,
					CharacterMesh = 82,
					Chat = 83,
					ChatInputBarConfiguration = 84,
					ChatWindowConfiguration = 85,
					ChorusSoundEffect = 86,
					ClickDetector = 87,
					ClientReplicator = 88,
					ClimbController = 89,
					Clothing = 90,
					Clouds = 91,
					ClusterPacketCache = 92,
					CollectionService = 93,
					Color3Value = 94,
					ColorCorrectionEffect = 95,
					CommandInstance = 96,
					CommandService = 97,
					CompressorSoundEffect = 98,
					ConeHandleAdornment = 99,
					Configuration = 100,
					ConfigureServerService = 101,
					Constraint = 102,
					ContentProvider = 103,
					ContextActionService = 104,
					Controller = 105,
					ControllerBase = 106,
					ControllerManager = 107,
					ControllerService = 108,
					CookiesService = 109,
					CoreGui = 110,
					CorePackages = 111,
					CoreScript = 112,
					CoreScriptSyncService = 113,
					CornerWedgePart = 114,
					CrossDMScriptChangeListener = 115,
					CSGDictionaryService = 116,
					CurveAnimation = 117,
					CustomEvent = 118,
					CustomEventReceiver = 119,
					CustomSoundEffect = 120,
					CylinderHandleAdornment = 121,
					CylinderMesh = 122,
					CylindricalConstraint = 123,
					DataModel = 124,
					DataModelMesh = 125,
					DataModelPatchService = 126,
					DataModelSession = 127,
					DataStore = 128,
					DataStoreIncrementOptions = 129,
					DataStoreInfo = 130,
					DataStoreKey = 131,
					DataStoreKeyInfo = 132,
					DataStoreKeyPages = 133,
					DataStoreListingPages = 134,
					DataStoreObjectVersionInfo = 135,
					DataStoreOptions = 136,
					DataStorePages = 137,
					DataStoreService = 138,
					DataStoreSetOptions = 139,
					DataStoreVersionPages = 140,
					Debris = 141,
					DebuggablePluginWatcher = 142,
					DebuggerBreakpoint = 143,
					DebuggerConnection = 144,
					DebuggerConnectionManager = 145,
					DebuggerLuaResponse = 146,
					DebuggerManager = 147,
					DebuggerUIService = 148,
					DebuggerVariable = 149,
					DebuggerWatch = 150,
					DebugSettings = 151,
					Decal = 152,
					DepthOfFieldEffect = 153,
					DeviceIdService = 154,
					Dialog = 155,
					DialogChoice = 156,
					DistortionSoundEffect = 157,
					DockWidgetPluginGui = 158,
					DoubleConstrainedValue = 159,
					DraftsService = 160,
					Dragger = 161,
					DraggerService = 162,
					DynamicRotate = 163,
					EchoSoundEffect = 164,
					EmotesPages = 165,
					EqualizerSoundEffect = 166,
					EulerRotationCurve = 167,
					EventIngestService = 168,
					Explosion = 169,
					FaceAnimatorService = 170,
					FaceControls = 171,
					FaceInstance = 172,
					FacialAnimationRecordingService = 173,
					FacialAnimationStreamingService = 174,
					Feature = 175,
					File = 176,
					FileMesh = 177,
					Fire = 178,
					Flag = 179,
					FlagStand = 180,
					FlagStandService = 181,
					FlangeSoundEffect = 182,
					FloatCurve = 183,
					FloorWire = 184,
					FlyweightService = 185,
					Folder = 186,
					ForceField = 187,
					FormFactorPart = 188,
					Frame = 189,
					FriendPages = 190,
					FriendService = 191,
					FunctionalTest = 192,
					GamepadService = 193,
					GamePassService = 194,
					GameSettings = 195,
					GenericSettings = 196,
					Geometry = 197,
					GetTextBoundsParams = 198,
					GlobalDataStore = 199,
					GlobalSettings = 200,
					Glue = 201,
					GoogleAnalyticsConfiguration = 202,
					GroundController = 203,
					GroupService = 204,
					GuiBase = 205,
					GuiBase2d = 206,
					GuiBase3d = 207,
					GuiButton = 208,
					GuidRegistryService = 209,
					GuiLabel = 210,
					GuiMain = 211,
					GuiObject = 212,
					GuiService = 213,
					HandleAdornment = 214,
					Handles = 215,
					HandlesBase = 216,
					HapticService = 217,
					Hat = 218,
					HeightmapImporterService = 219,
					HiddenSurfaceRemovalAsset = 220,
					Highlight = 221,
					HingeConstraint = 222,
					Hint = 223,
					Hole = 224,
					Hopper = 225,
					HopperBin = 226,
					HSRDataContentProvider = 227,
					HttpRbxApiService = 228,
					HttpRequest = 229,
					HttpService = 230,
					Humanoid = 231,
					HumanoidController = 232,
					HumanoidDescription = 233,
					IKControl = 234,
					ILegacyStudioBridge = 235,
					ImageButton = 236,
					ImageHandleAdornment = 237,
					ImageLabel = 238,
					ImporterAnimationSettings = 239,
					ImporterBaseSettings = 240,
					ImporterFacsSettings = 241,
					ImporterGroupSettings = 242,
					ImporterJointSettings = 243,
					ImporterMaterialSettings = 244,
					ImporterMeshSettings = 245,
					ImporterRootSettings = 246,
					IncrementalPatchBuilder = 247,
					InputObject = 248,
					InsertService = 249,
					Instance = 250,
					InstanceAdornment = 251,
					IntConstrainedValue = 252,
					IntValue = 253,
					InventoryPages = 254,
					IXPService = 255,
					JointInstance = 256,
					JointsService = 257,
					KeyboardService = 258,
					Keyframe = 259,
					KeyframeMarker = 260,
					KeyframeSequence = 261,
					KeyframeSequenceProvider = 262,
					LanguageService = 263,
					LayerCollector = 264,
					LegacyStudioBridge = 265,
					Light = 266,
					Lighting = 267,
					LinearVelocity = 268,
					LineForce = 269,
					LineHandleAdornment = 270,
					LocalDebuggerConnection = 271,
					LocalizationService = 272,
					LocalizationTable = 273,
					LocalScript = 274,
					LocalStorageService = 275,
					LodDataEntity = 276,
					LodDataService = 277,
					LoginService = 278,
					LogService = 279,
					LSPFileSyncService = 280,
					LuaSettings = 281,
					LuaSourceContainer = 282,
					LuauScriptAnalyzerService = 283,
					LuaWebService = 284,
					ManualGlue = 285,
					ManualSurfaceJointInstance = 286,
					ManualWeld = 287,
					MarkerCurve = 288,
					MarketplaceService = 289,
					MaterialService = 290,
					MaterialVariant = 291,
					MemoryStoreQueue = 292,
					MemoryStoreService = 293,
					MemoryStoreSortedMap = 294,
					MemStorageConnection = 295,
					MemStorageService = 296,
					MeshContentProvider = 297,
					MeshPart = 298,
					Message = 299,
					MessageBusConnection = 300,
					MessageBusService = 301,
					MessagingService = 302,
					MetaBreakpoint = 303,
					MetaBreakpointContext = 304,
					MetaBreakpointManager = 305,
					Model = 306,
					ModuleScript = 307,
					Motor = 308,
					Motor6D = 309,
					MotorFeature = 310,
					Mouse = 311,
					MouseService = 312,
					MultipleDocumentInterfaceInstance = 313,
					NegateOperation = 314,
					NetworkClient = 315,
					NetworkMarker = 316,
					NetworkPeer = 317,
					NetworkReplicator = 318,
					NetworkServer = 319,
					NetworkSettings = 320,
					NoCollisionConstraint = 321,
					NonReplicatedCSGDictionaryService = 322,
					NotificationService = 323,
					NumberPose = 324,
					NumberValue = 325,
					ObjectValue = 326,
					OrderedDataStore = 327,
					OutfitPages = 328,
					PackageLink = 329,
					PackageService = 330,
					PackageUIService = 331,
					Pages = 332,
					Pants = 333,
					ParabolaAdornment = 334,
					Part = 335,
					PartAdornment = 336,
					ParticleEmitter = 337,
					PartOperation = 338,
					PartOperationAsset = 339,
					PatchMapping = 340,
					Path = 341,
					PathfindingLink = 342,
					PathfindingModifier = 343,
					PathfindingService = 344,
					PausedState = 345,
					PausedStateBreakpoint = 346,
					PausedStateException = 347,
					PermissionsService = 348,
					PhysicsService = 349,
					PhysicsSettings = 350,
					PitchShiftSoundEffect = 351,
					Plane = 352,
					PlaneConstraint = 353,
					Platform = 354,
					Player = 355,
					PlayerEmulatorService = 356,
					PlayerGui = 357,
					PlayerMouse = 358,
					Players = 359,
					PlayerScripts = 360,
					Plugin = 361,
					PluginAction = 362,
					PluginDebugService = 363,
					PluginDragEvent = 364,
					PluginGui = 365,
					PluginGuiService = 366,
					PluginManagementService = 367,
					PluginManager = 368,
					PluginManagerInterface = 369,
					PluginMenu = 370,
					PluginMouse = 371,
					PluginPolicyService = 372,
					PluginToolbar = 373,
					PluginToolbarButton = 374,
					PointLight = 375,
					PointsService = 376,
					PolicyService = 377,
					Pose = 378,
					PoseBase = 379,
					PostEffect = 380,
					PrismaticConstraint = 381,
					ProcessInstancePhysicsService = 382,
					ProximityPrompt = 383,
					ProximityPromptService = 384,
					PublishService = 385,
					PVAdornment = 386,
					PVInstance = 387,
					QWidgetPluginGui = 388,
					RayValue = 389,
					RbxAnalyticsService = 390,
					ReflectionMetadata = 391,
					ReflectionMetadataCallbacks = 392,
					ReflectionMetadataClass = 393,
					ReflectionMetadataClasses = 394,
					ReflectionMetadataEnum = 395,
					ReflectionMetadataEnumItem = 396,
					ReflectionMetadataEnums = 397,
					ReflectionMetadataEvents = 398,
					ReflectionMetadataFunctions = 399,
					ReflectionMetadataItem = 400,
					ReflectionMetadataMember = 401,
					ReflectionMetadataProperties = 402,
					ReflectionMetadataYieldFunctions = 403,
					RemoteDebuggerServer = 404,
					RemoteEvent = 405,
					RemoteFunction = 406,
					RenderingTest = 407,
					RenderSettings = 408,
					ReplicatedFirst = 409,
					ReplicatedStorage = 410,
					ReverbSoundEffect = 411,
					RigidConstraint = 412,
					RobloxPluginGuiService = 413,
					RobloxReplicatedStorage = 414,
					RocketPropulsion = 415,
					RodConstraint = 416,
					RopeConstraint = 417,
					Rotate = 418,
					RotateP = 419,
					RotateV = 420,
					RotationCurve = 421,
					RtMessagingService = 422,
					RunningAverageItemDouble = 423,
					RunningAverageItemInt = 424,
					RunningAverageTimeIntervalItem = 425,
					RunService = 426,
					RuntimeScriptService = 427,
					ScreenGui = 428,
					ScreenshotHud = 429,
					Script = 430,
					ScriptChangeService = 431,
					ScriptCloneWatcher = 432,
					ScriptCloneWatcherHelper = 433,
					ScriptContext = 434,
					ScriptDebugger = 435,
					ScriptDocument = 436,
					ScriptEditorService = 437,
					ScriptRegistrationService = 438,
					ScriptService = 439,
					ScrollingFrame = 440,
					Seat = 441,
					Selection = 442,
					SelectionBox = 443,
					SelectionLasso = 444,
					SelectionPartLasso = 445,
					SelectionPointLasso = 446,
					SelectionSphere = 447,
					ServerReplicator = 448,
					ServerScriptService = 449,
					ServerStorage = 450,
					ServiceProvider = 451,
					SessionService = 452,
					Shirt = 453,
					ShirtGraphic = 454,
					SkateboardController = 455,
					SkateboardPlatform = 456,
					Skin = 457,
					Sky = 458,
					SlidingBallConstraint = 459,
					Smoke = 460,
					Snap = 461,
					SnippetService = 462,
					SocialService = 463,
					SolidModelContentProvider = 464,
					Sound = 465,
					SoundEffect = 466,
					SoundGroup = 467,
					SoundService = 468,
					Sparkles = 469,
					SpawnerService = 470,
					SpawnLocation = 471,
					Speaker = 472,
					SpecialMesh = 473,
					SphereHandleAdornment = 474,
					SpotLight = 475,
					SpringConstraint = 476,
					StackFrame = 477,
					StandalonePluginScripts = 478,
					StandardPages = 479,
					StarterCharacterScripts = 480,
					StarterGear = 481,
					StarterGui = 482,
					StarterPack = 483,
					StarterPlayer = 484,
					StarterPlayerScripts = 485,
					Stats = 486,
					StatsItem = 487,
					Status = 488,
					StopWatchReporter = 489,
					StringValue = 490,
					Studio = 491,
					StudioAssetService = 492,
					StudioData = 493,
					StudioDeviceEmulatorService = 494,
					StudioHighDpiService = 495,
					StudioPublishService = 496,
					StudioScriptDebugEventListener = 497,
					StudioService = 498,
					StudioTheme = 499,
					SunRaysEffect = 500,
					SurfaceAppearance = 501,
					SurfaceGui = 502,
					SurfaceGuiBase = 503,
					SurfaceLight = 504,
					SurfaceSelection = 505,
					SwimController = 506,
					TaskScheduler = 507,
					Team = 508,
					TeamCreateService = 509,
					Teams = 510,
					TeleportAsyncResult = 511,
					TeleportOptions = 512,
					TeleportService = 513,
					TemporaryCageMeshProvider = 514,
					TemporaryScriptService = 515,
					Terrain = 516,
					TerrainDetail = 517,
					TerrainRegion = 518,
					TestService = 519,
					TextBox = 520,
					TextBoxService = 521,
					TextButton = 522,
					TextChannel = 523,
					TextChatCommand = 524,
					TextChatConfigurations = 525,
					TextChatMessage = 526,
					TextChatMessageProperties = 527,
					TextChatService = 528,
					TextFilterResult = 529,
					TextLabel = 530,
					TextService = 531,
					TextSource = 532,
					Texture = 533,
					ThirdPartyUserService = 534,
					ThreadState = 535,
					TimerService = 536,
					ToastNotificationService = 537,
					Tool = 538,
					ToolboxService = 539,
					Torque = 540,
					TorsionSpringConstraint = 541,
					TotalCountTimeIntervalItem = 542,
					TouchInputService = 543,
					TouchTransmitter = 544,
					TracerService = 545,
					TrackerStreamAnimation = 546,
					Trail = 547,
					Translator = 548,
					TremoloSoundEffect = 549,
					TriangleMeshPart = 550,
					TrussPart = 551,
					Tween = 552,
					TweenBase = 553,
					TweenService = 554,
					UGCValidationService = 555,
					UIAspectRatioConstraint = 556,
					UIBase = 557,
					UIComponent = 558,
					UIConstraint = 559,
					UICorner = 560,
					UIGradient = 561,
					UIGridLayout = 562,
					UIGridStyleLayout = 563,
					UILayout = 564,
					UIListLayout = 565,
					UIPadding = 566,
					UIPageLayout = 567,
					UIScale = 568,
					UISizeConstraint = 569,
					UIStroke = 570,
					UITableLayout = 571,
					UITextSizeConstraint = 572,
					UnionOperation = 573,
					UniversalConstraint = 574,
					UnvalidatedAssetService = 575,
					UserGameSettings = 576,
					UserInputService = 577,
					UserService = 578,
					UserSettings = 579,
					UserStorageService = 580,
					ValueBase = 581,
					Vector3Curve = 582,
					Vector3Value = 583,
					VectorForce = 584,
					VehicleController = 585,
					VehicleSeat = 586,
					VelocityMotor = 587,
					VersionControlService = 588,
					VideoCaptureService = 589,
					VideoFrame = 590,
					ViewportFrame = 591,
					VirtualInputManager = 592,
					VirtualUser = 593,
					VisibilityService = 594,
					Visit = 595,
					VoiceChannel = 596,
					VoiceChatInternal = 597,
					VoiceChatService = 598,
					VoiceSource = 599,
					VRService = 600,
					WedgePart = 601,
					Weld = 602,
					WeldConstraint = 603,
					WireframeHandleAdornment = 604,
					Workspace = 605,
					WorldModel = 606,
					WorldRoot = 607,
					WrapLayer = 608,
					WrapTarget = 609,

				}
			},
			NewDark = {
				MapId = 135148380892747,
				Icons = {
					Accessory = 1,
					Actor = 2,
					AdGui = 3,
					AdPortal = 4,
					AirController = 5,
					AlignOrientation = 6,
					AlignPosition = 7,
					AngularVelocity = 8,
					Animation = 9,
					AnimationConstraint = 10,
					AnimationController = 11,
					AnimationFromVideoCreatorService = 12,
					Animator = 13,
					ArcHandles = 14,
					Atmosphere = 15,
					Attachment = 16,
					AudioAnalyzer = 17,
					AudioChannelMixer = 18,
					AudioChannelSplitter = 19,
					AudioChorus = 20,
					AudioCompressor = 21,
					AudioDeviceInput = 22,
					AudioDeviceOutput = 23,
					AudioDistortion = 24,
					AudioEcho = 25,
					AudioEmitter = 26,
					AudioEqualizer = 27,
					AudioFader = 28,
					AudioFilter = 29,
					AudioFlanger = 30,
					AudioGate = 31,
					AudioLimiter = 32,
					AudioListener = 33,
					AudioPitchShifter = 34,
					AudioPlayer = 35,
					AudioRecorder = 36,
					AudioReverb = 37,
					AudioTextToSpeech = 38,
					AuroraScript = 39,
					AvatarEditorService = 40,
					AvatarSettings = 41,
					Backpack = 42,
					BallSocketConstraint = 43,
					BasePlate = 44,
					Beam = 45,
					BillboardGui = 46,
					BindableEvent = 47,
					BindableFunction = 48,
					BlockMesh = 49,
					BloomEffect = 50,
					BlurEffect = 51,
					BodyAngularVelocity = 52,
					BodyColors = 53,
					BodyForce = 54,
					BodyGyro = 55,
					BodyPosition = 56,
					BodyThrust = 57,
					BodyVelocity = 58,
					Bone = 59,
					BoolValue = 60,
					BoxHandleAdornment = 61,
					Breakpoint = 62,
					BrickColorValue = 63,
					BubbleChatConfiguration = 64,
					Buggaroo = 65,
					Camera = 66,
					CanvasGroup = 67,
					CFrameValue = 68,
					ChannelTabsConfiguration = 69,
					CharacterControllerManager = 70,
					CharacterMesh = 71,
					Chat = 72,
					ChatInputBarConfiguration = 73,
					ChatWindowConfiguration = 74,
					ChorusSoundEffect = 75,
					Class = 76,
					Cleanup = 77,
					ClickDetector = 78,
					ClientReplicator = 79,
					ClimbController = 80,
					Clouds = 81,
					Color = 82,
					ColorCorrectionEffect = 83,
					CompressorSoundEffect = 84,
					ConeHandleAdornment = 85,
					Configuration = 86,
					Constant = 87,
					Constructor = 88,
					Controller = 89,
					CoreGui = 90,
					CornerWedgePart = 91,
					CylinderHandleAdornment = 92,
					CylindricalConstraint = 93,
					Decal = 94,
					DepthOfFieldEffect = 95,
					Dialog = 96,
					DialogChoice = 97,
					DistortionSoundEffect = 98,
					DragDetector = 99,
					EchoSoundEffect = 100,
					EditableImage = 101,
					EditableMesh = 102,
					Enum = 103,
					EnumMember = 104,
					EqualizerSoundEffect = 105,
					Event = 106,
					Explosion = 107,
					FaceControls = 108,
					Field = 109,
					File = 110,
					Fire = 111,
					FlangeSoundEffect = 112,
					Folder = 113,
					ForceField = 114,
					Frame = 115,
					Function = 116,
					GameSettings = 117,
					GroundController = 118,
					Handles = 119,
					HapticEffect = 120,
					HapticService = 121,
					HeightmapImporterService = 122,
					Highlight = 123,
					HingeConstraint = 124,
					Humanoid = 125,
					HumanoidDescription = 126,
					IKControl = 127,
					ImageButton = 128,
					ImageHandleAdornment = 129,
					ImageLabel = 130,
					InputAction = 131,
					InputBinding = 132,
					InputContext = 133,
					Interface = 134,
					IntersectOperation = 135,
					Keyword = 136,
					Lighting = 137,
					LinearVelocity = 138,
					LineForce = 139,
					LineHandleAdornment = 140,
					LocalFile = 141,
					LocalizationService = 142,
					LocalizationTable = 143,
					LocalScript = 144,
					MaterialService = 145,
					MaterialVariant = 146,
					MemoryStoreService = 147,
					MeshPart = 148,
					Meshparts = 149,
					MessagingService = 150,
					Method = 151,
					Model = 152,
					Modelgroups = 153,
					Module = 154,
					ModuleScript = 155,
					Motor6D = 156,
					NegateOperation = 157,
					NetworkClient = 158,
					NoCollisionConstraint = 159,
					Operator = 160,
					PackageLink = 161,
					Pants = 162,
					Part = 163,
					ParticleEmitter = 164,
					Path2D = 165,
					PathfindingLink = 166,
					PathfindingModifier = 167,
					PathfindingService = 168,
					PitchShiftSoundEffect = 169,
					Place = 170,
					Placeholder = 171,
					Plane = 172,
					PlaneConstraint = 173,
					Player = 174,
					Players = 175,
					PluginGuiService = 176,
					PointLight = 177,
					PrismaticConstraint = 178,
					Property = 179,
					ProximityPrompt = 180,
					PublishService = 181,
					Reference = 182,
					RemoteEvent = 183,
					RemoteFunction = 184,
					RenderingTest = 185,
					ReplicatedFirst = 186,
					ReplicatedScriptService = 187,
					ReplicatedStorage = 188,
					ReverbSoundEffect = 189,
					RigidConstraint = 190,
					RobloxPluginGuiService = 191,
					RocketPropulsion = 192,
					RodConstraint = 193,
					RopeConstraint = 194,
					Rotate = 195,
					ScreenGui = 196,
					Script = 197,
					ScrollingFrame = 198,
					Seat = 199,
					Selected_Workspace = 200,
					SelectionBox = 201,
					SelectionSphere = 202,
					ServerScriptService = 203,
					ServerStorage = 204,
					Service = 205,
					Shirt = 206,
					ShirtGraphic = 207,
					SkinnedMeshPart = 208,
					Sky = 209,
					Smoke = 210,
					Snap = 211,
					Snippet = 212,
					SocialService = 213,
					Sound = 214,
					SoundEffect = 215,
					SoundGroup = 216,
					SoundService = 217,
					Sparkles = 218,
					SpawnLocation = 219,
					SpecialMesh = 220,
					SphereHandleAdornment = 221,
					SpotLight = 222,
					SpringConstraint = 223,
					StandalonePluginScripts = 224,
					StarterCharacterScripts = 225,
					StarterGui = 226,
					StarterPack = 227,
					StarterPlayer = 228,
					StarterPlayerScripts = 229,
					Struct = 230,
					StyleDerive = 231,
					StyleLink = 232,
					StyleRule = 233,
					StyleSheet = 234,
					SunRaysEffect = 235,
					SurfaceAppearance = 236,
					SurfaceGui = 237,
					SurfaceLight = 238,
					SurfaceSelection = 239,
					SwimController = 240,
					TaskScheduler = 241,
					Team = 242,
					Teams = 243,
					Terrain = 244,
					TerrainDetail = 245,
					TestService = 246,
					TextBox = 247,
					TextBoxService = 248,
					TextButton = 249,
					TextChannel = 250,
					TextChatCommand = 251,
					TextChatService = 252,
					TextLabel = 253,
					TextString = 254,
					Texture = 255,
					Tool = 256,
					Torque = 257,
					TorsionSpringConstraint = 258,
					Trail = 259,
					TremoloSoundEffect = 260,
					TrussPart = 261,
					TypeParameter = 262,
					UGCValidationService = 263,
					UIAspectRatioConstraint = 264,
					UICorner = 265,
					UIDragDetector = 266,
					UIFlexItem = 267,
					UIGradient = 268,
					UIGridLayout = 269,
					UIListLayout = 270,
					UIPadding = 271,
					UIPageLayout = 272,
					UIScale = 273,
					UISizeConstraint = 274,
					UIStroke = 275,
					UITableLayout = 276,
					UITextSizeConstraint = 277,
					UnionOperation = 278,
					Unit = 279,
					UniversalConstraint = 280,
					UnreliableRemoteEvent = 281,
					UpdateAvailable = 282,
					UserService = 283,
					Value = 284,
					Variable = 285,
					VectorForce = 286,
					VehicleSeat = 287,
					VideoDisplay = 288,
					VideoFrame = 289,
					VideoPlayer = 290,
					ViewportFrame = 291,
					VirtualUser = 292,
					VoiceChannel = 293,
					Voicechat = 294,
					VoiceChatService = 295,
					VRService = 296,
					WedgePart = 297,
					Weld = 298,
					WeldConstraint = 299,
					Wire = 300,
					WireframeHandleAdornment = 301,
					Workspace = 302,
					WorldModel = 303,
					WrapDeformer = 304,
					WrapLayer = 305,
					WrapTarget = 306,
					
					Color3Value = 284,
					IntValue = 284,
					NumberValue = 284,
					ObjectValue = 284,
					RayValue = 284,
					StringValue = 284,
					Vector3Value = 284,
				},
				IconSize = 32,
				Witdh = 18,
				Height = 18,
			},
			NewLight = {
				MapId = "",
				Icons = {
					Class = "rbxasset://studio_svg_textures/Shared/InsertableObjects/Light/Standard/",
				},
				IconSize = 16,
				Witdh = 18,
				Height = 18,
			}
		}
		if Settings.ClassIcon and IconList[Settings.ClassIcon] then
			funcs.ExplorerIcons = {
				["MapId"] = IconList[Settings.ClassIcon].MapId,
				["Icons"] = IconList[Settings.ClassIcon].Icons,
				["IconSize"] = IconList[Settings.ClassIcon].IconSize,
				["Witdh"] = IconList[Settings.ClassIcon].Witdh,
				["Height"] = IconList[Settings.ClassIcon].Height}
		else
			funcs.ExplorerIcons = { ["MapId"] = IconList.Old.MapId, ["Icons"] = IconList.Old.Icons, ["IconSize"] = IconList.Old.IconSize }
		end
		
		

		funcs.GetLabel = function(self)
			local label = Instance.new("ImageLabel")
			self:SetupLabel(label)
			return label
		end

		funcs.SetupLabel = function(self,obj)
			obj.BackgroundTransparency = 1
			obj.ImageRectOffset = Vector2.new(0, 0)
			obj.ImageRectSize = Vector2.new(self.IconSizeX, self.IconSizeY)
			obj.ScaleType = Enum.ScaleType.Crop
			obj.Size = UDim2.new(0, self.IconSizeX, 0, self.IconSizeY)
		end

		funcs.Display = function(self,obj,index)
			obj.Image = self.MapId
			obj.ImageRectSize = Vector2.new(self.IconSizeX, self.IconSizeY)
			if not self.NumX then
				obj.ImageRectOffset = Vector2.new(self.IconSizeX*index, 0)
			else
				obj.ImageRectOffset = Vector2.new(self.IconSizeX*(index % self.NumX), self.IconSizeY*math.floor(index / self.NumX))
			end
		end

		funcs.DisplayByKey = function(self, obj, key)
			if self.IndexDict[key] then
				self:Display(obj, self.IndexDict[key])
			else
				local rmdEntry = RMD.Classes[obj.ClassName]
				Explorer.ClassIcons:Display(obj, rmdEntry and rmdEntry.ExplorerImageIndex or 0)
			end
		end

		funcs.IconDehash = function(self, _id)
			return math.floor(_id / 14 % 14), math.floor(_id % 14)
		end
		
		local ClassNameNoImage = {}
		funcs.GetExplorerIcon = function(self, obj, index)
			if Settings.ClassIcon == "Vanilla3" then
				obj.Size = UDim2.fromOffset(16, 16)

				index = (self.ExplorerIcons.Icons[index] or 250) - 1
				obj.ImageRectOffset = Vector2.new(funcs.ExplorerIcons.IconSize * (index % funcs.ExplorerIcons.Height), funcs.ExplorerIcons.IconSize * math.floor(index / funcs.ExplorerIcons.Height))
				obj.ImageRectSize = Vector2.new(funcs.ExplorerIcons.IconSize, funcs.ExplorerIcons.IconSize)
			elseif Settings.ClassIcon == "Old" then
				index = (self.ExplorerIcons.Icons[index] or 0)
				local row, col = self:IconDehash(index)
				local MapSize = Vector2.new(256, 256)
				local pad, border = 2, 1

				obj.Position = UDim2.new(-col - (pad * (col + 1) + border) / funcs.ExplorerIcons.IconSize, 0, -row - (pad * (row + 1) + border) / funcs.ExplorerIcons.IconSize, 0)
				obj.Size = UDim2.new(MapSize.X / funcs.ExplorerIcons.IconSize, 0, MapSize.Y / funcs.ExplorerIcons.IconSize, 0)
			elseif Settings.ClassIcon == "NewLight" or Settings.ClassIcon == "NewDark" then
				local isService = string.find(index, "Service") and game:GetService(index)
				
				obj.Size = UDim2.fromOffset(16, 16)
				index = (self.ExplorerIcons.Icons[index] or (isService and self.ExplorerIcons.Icons.Service) or self.ExplorerIcons.Icons.Placeholder) - 1
				obj.ImageRectOffset = Vector2.new(funcs.ExplorerIcons.IconSize * (index % funcs.ExplorerIcons.Height), funcs.ExplorerIcons.IconSize * math.floor(index / funcs.ExplorerIcons.Height))
				obj.ImageRectSize = Vector2.new(funcs.ExplorerIcons.IconSize, funcs.ExplorerIcons.IconSize)
			else
				index = (self.ExplorerIcons.Icons[index] or 0)
				local row, col = self:IconDehash(index)
				local MapSize = Vector2.new(256, 256)
				local pad, border = 2, 1

				obj.Position = UDim2.new(-col - (pad * (col + 1) + border) / funcs.ExplorerIcons.IconSize, 0, -row - (pad * (row + 1) + border) / funcs.ExplorerIcons.IconSize, 0)
				obj.Size = UDim2.new(MapSize.X / funcs.ExplorerIcons.IconSize, 0, MapSize.Y / funcs.ExplorerIcons.IconSize, 0)
			end
			
		end

		funcs.DisplayExplorerIcons = function(self, Frame, index)
			if Frame:FindFirstChild("IconMap") then
				self:GetExplorerIcon(Frame.IconMap, index)
			else
				Frame.ClipsDescendants = true

				local obj = Instance.new("ImageLabel", Frame)
				obj.BackgroundTransparency = 1
				obj.Image = ("http://www.roblox.com/asset/?id=" .. (self.ExplorerIcons.MapId))
				obj.Name = "IconMap"
				self:GetExplorerIcon(obj, index)
			end
		end

		funcs.SetDict = function(self,dict)
			self.IndexDict = dict
		end

		local mt = {}
		mt.__index = funcs

		local function new(mapId,mapSizeX,mapSizeY,iconSizeX,iconSizeY)
			local obj = setmetatable({
				MapId = mapId,
				MapSizeX = mapSizeX,
				MapSizeY = mapSizeY,
				IconSizeX = iconSizeX,
				IconSizeY = iconSizeY,
				NumX = mapSizeX/iconSizeX,
				IndexDict = {}
			}, mt)
			return obj
		end

		local function newLinear(mapId,iconSizeX,iconSizeY)
			local obj = setmetatable({
				MapId = mapId,
				IconSizeX = iconSizeX,
				IconSizeY = iconSizeY,
				IndexDict = {}
			},mt)
			return obj
		end
		
		local function getIconDataFromName(name)
			return IconList[name] or error("Name not found")
		end

		return {new = new, newLinear = newLinear, getIconDataFromName = getIconDataFromName}
	end)()

	Lib.ScrollBar = (function()
		local funcs = {}
		local user = service.UserInputService
		local mouse = plr:GetMouse()
		local checkMouseInGui = Lib.CheckMouseInGui
		local createArrow = Lib.CreateArrow

		local function drawThumb(self)
			local total = self.TotalSpace
			local visible = self.VisibleSpace
			local index = self.Index
			local scrollThumb = self.GuiElems.ScrollThumb
			local scrollThumbFrame = self.GuiElems.ScrollThumbFrame

			if not (self:CanScrollUp()	or self:CanScrollDown()) then
				scrollThumb.Visible = false
			else
				scrollThumb.Visible = true
			end

			if self.Horizontal then
				scrollThumb.Size = UDim2.new(visible/total,0,1,0)
				if scrollThumb.AbsoluteSize.X < 16 then
					scrollThumb.Size = UDim2.new(0,16,1,0)
				end
				local fs = scrollThumbFrame.AbsoluteSize.X
				local bs = scrollThumb.AbsoluteSize.X
				scrollThumb.Position = UDim2.new(self:GetScrollPercent()*(fs-bs)/fs,0,0,0)
			else
				scrollThumb.Size = UDim2.new(1,0,visible/total,0)
				if scrollThumb.AbsoluteSize.Y < 16 then
					scrollThumb.Size = UDim2.new(1,0,0,16)
				end
				local fs = scrollThumbFrame.AbsoluteSize.Y
				local bs = scrollThumb.AbsoluteSize.Y
				scrollThumb.Position = UDim2.new(0,0,self:GetScrollPercent()*(fs-bs)/fs,0)
			end
		end

		local function createFrame(self)
			local newFrame = createSimple("Frame",{Style=0,Active=true,AnchorPoint=Vector2.new(0,0),BackgroundColor3=SK(90),BackgroundTransparency=0,BorderColor3=Color3.new(0.10588236153126,0.16470588743687,0.20784315466881),BorderSizePixel=0,ClipsDescendants=false,Draggable=false,Position=UDim2.new(1,-16,0,0),Rotation=0,Selectable=false,Size=UDim2.new(0,16,1,0),SizeConstraint=0,Visible=true,ZIndex=1,Name="ScrollBar",})
			local button1, button2

			if self.Horizontal then
				newFrame.Size = UDim2.new(1,0,0,16)
				button1 = createSimple("ImageButton",{
					Parent = newFrame,
					Name = "Left",
					Size = UDim2.new(0,16,0,16),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					AutoButtonColor = false
				})
				createArrow(16,4,"left").Parent = button1
				button2 = createSimple("ImageButton",{
					Parent = newFrame,
					Name = "Right",
					Position = UDim2.new(1,-16,0,0),
					Size = UDim2.new(0,16,0,16),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					AutoButtonColor = false
				})
				createArrow(16,4,"right").Parent = button2
			else
				newFrame.Size = UDim2.new(0,16,1,0)
				button1 = createSimple("ImageButton",{
					Parent = newFrame,
					Name = "Up",
					Size = UDim2.new(0,16,0,16),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					AutoButtonColor = false
				})
				createArrow(16,4,"up").Parent = button1
				button2 = createSimple("ImageButton",{
					Parent = newFrame,
					Name = "Down",
					Position = UDim2.new(0,0,1,-16),
					Size = UDim2.new(0,16,0,16),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					AutoButtonColor = false
				})
				createArrow(16,4,"down").Parent = button2
			end

			local scrollThumbFrame = createSimple("ImageButton", {
				BackgroundTransparency = 1,
				Parent = newFrame
			})
			if self.Horizontal then
				scrollThumbFrame.Position = UDim2.new(0,16,0,0)
				scrollThumbFrame.Size = UDim2.new(1,-32,1,0)
			else
				scrollThumbFrame.Position = UDim2.new(0,0,0,16)
				scrollThumbFrame.Size = UDim2.new(1,0,1,-32)
			end

			local scrollThumb = createSimple("Frame", {
				BackgroundColor3 = Color3.new(120/255, 120/255, 120/255),
				BorderSizePixel = 0,
				Parent = scrollThumbFrame
			})

			local markerFrame = createSimple("Frame", {
				BackgroundTransparency = 1,
				Name = "Markers",
				Size = UDim2.new(1, 0, 1, 0),
				Parent = scrollThumbFrame
			})

			local buttonPress = false
			local thumbPress = false
			local thumbFramePress = false

			local function handleButtonPress(button, scrollDirection)
				if not Lib.ClaimGesture("scroll") then buttonPress = false return end
				if self:CanScroll(scrollDirection) then
					button.BackgroundTransparency = 0.5
					self:ScrollToDirection(scrollDirection)
					self.Scrolled:Fire()
					local buttonTick = tick()
					local releaseEvent
					releaseEvent = user.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							releaseEvent:Disconnect()
							button.BackgroundTransparency = checkMouseInGui(button) and 0.8 or 1
							buttonPress = false
						end
					end)
					while buttonPress do
						if tick() - buttonTick >= 0.25 and self:CanScroll(scrollDirection) then
							self:ScrollToDirection(scrollDirection)
							self.Scrolled:Fire()
						end
						task.wait()
					end
				end
			end

			button1.MouseButton1Down:Connect(function(input)
				buttonPress = true
				handleButtonPress(button1, "Up")
			end)

			button1.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					button1.BackgroundTransparency = 1
				end
			end)

			button2.MouseButton1Down:Connect(function(input)
				buttonPress = true
				handleButtonPress(button2, "Down")
			end)

			button2.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					button2.BackgroundTransparency = 1
				end
			end)

			scrollThumb.InputBegan:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
					if not Lib.ClaimGesture("scroll") then return end
					local dir = self.Horizontal and "X" or "Y"
					local lastThumbPos = nil
					thumbPress = true
					scrollThumb.BackgroundTransparency = 0
					local mouseOffset = mouse[dir] - scrollThumb.AbsolutePosition[dir]
					local releaseEvent
					local mouseEvent

					releaseEvent = user.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							releaseEvent:Disconnect()
							if mouseEvent then mouseEvent:Disconnect() end
							scrollThumb.BackgroundTransparency = 0.2
							thumbPress = false
						end
					end)

					mouseEvent = user.InputChanged:Connect(function(input)
						if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and thumbPress and Lib.OwnsGesture("scroll") then
							local thumbFrameSize = scrollThumbFrame.AbsoluteSize[dir] - scrollThumb.AbsoluteSize[dir]
							local pos = mouse[dir] - scrollThumbFrame.AbsolutePosition[dir] - mouseOffset
							if pos > thumbFrameSize then pos = thumbFrameSize
							elseif pos < 0 then pos = 0 end
							if lastThumbPos ~= pos then
								lastThumbPos = pos
								self:ScrollTo(math.floor(0.5 + pos / thumbFrameSize * (self.TotalSpace - self.VisibleSpace)))
							end
						end
					end)
				end
			end)

			scrollThumb.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
					scrollThumb.BackgroundTransparency = 0
				end
			end)

			scrollThumbFrame.InputBegan:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and not checkMouseInGui(scrollThumb) then
					if not Lib.ClaimGesture("scroll") then return end
					local dir = self.Horizontal and "X" or "Y"
					local scrollDir = (mouse[dir] >= scrollThumb.AbsolutePosition[dir] + scrollThumb.AbsoluteSize[dir]) and 1 or 0
					local function doTick()
						local scrollSize = self.VisibleSpace - 1
						if scrollDir == 0 and mouse[dir] < scrollThumb.AbsolutePosition[dir] then
							self:ScrollTo(self.Index - scrollSize)
						elseif scrollDir == 1 and mouse[dir] >= scrollThumb.AbsolutePosition[dir] + scrollThumb.AbsoluteSize[dir] then
							self:ScrollTo(self.Index + scrollSize)
						end
					end

					thumbPress = false
					thumbFramePress = true
					doTick()
					local thumbFrameTick = tick()
					local releaseEvent
					releaseEvent = user.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							releaseEvent:Disconnect()
							thumbFramePress = false
						end
					end)

					while thumbFramePress do
						if tick() - thumbFrameTick >= 0.3 and checkMouseInGui(scrollThumbFrame) then
							doTick()
						end
						task.wait()
					end
				end
			end)

			newFrame.MouseWheelForward:Connect(function()
				self:ScrollTo(self.Index - self.WheelIncrement)
			end)

			newFrame.MouseWheelBackward:Connect(function()
				self:ScrollTo(self.Index + self.WheelIncrement)
			end)

			self.GuiElems.ScrollThumb = scrollThumb
			self.GuiElems.ScrollThumbFrame = scrollThumbFrame
			self.GuiElems.Button1 = button1
			self.GuiElems.Button2 = button2
			self.GuiElems.MarkerFrame = markerFrame

			return newFrame
		end

		funcs.Update = function(self,nocallback)
			local total = self.TotalSpace
			local visible = self.VisibleSpace
			local index = self.Index
			local button1 = self.GuiElems.Button1
			local button2 = self.GuiElems.Button2

			self.Index = math.clamp(self.Index, 0, math.max(0, total - visible))

			if self.LastTotalSpace ~= self.TotalSpace then
				self.LastTotalSpace = self.TotalSpace
				self:UpdateMarkers()
			end

			if self:CanScrollUp() then
				for i,v in pairs(button1.Arrow:GetChildren()) do
					v.BackgroundTransparency = 0
				end
			else
				button1.BackgroundTransparency = 1
				for i,v in pairs(button1.Arrow:GetChildren()) do
					v.BackgroundTransparency = 0.5
				end
			end
			if self:CanScrollDown() then
				for i,v in pairs(button2.Arrow:GetChildren()) do
					v.BackgroundTransparency = 0
				end
			else
				button2.BackgroundTransparency = 1
				for i,v in pairs(button2.Arrow:GetChildren()) do
					v.BackgroundTransparency = 0.5
				end
			end

			drawThumb(self)
		end

		funcs.UpdateMarkers = function(self)
			local markerFrame = self.GuiElems.MarkerFrame
			markerFrame:ClearAllChildren()

			for i,v in pairs(self.Markers) do
				if i < self.TotalSpace then
					createSimple("Frame", {
						BackgroundTransparency = 0,
						BackgroundColor3 = v,
						BorderSizePixel = 0,
						Position = self.Horizontal and UDim2.new(i/self.TotalSpace,0,1,-6) or UDim2.new(1,-6,i/self.TotalSpace,0),
						Size = self.Horizontal and UDim2.new(0,1,0,6) or UDim2.new(0,6,0,1),
						Name = "Marker"..tostring(i),
						Parent = markerFrame
					})
				end
			end
		end

		funcs.AddMarker = function(self,ind,color)
			self.Markers[ind] = color or Color3.new(0,0,0)
		end
		funcs.ScrollTo = function(self, ind, nocallback)
			self.Index = ind
			self:Update()
			if not nocallback then
				self.Scrolled:Fire()
			end
		end
		funcs.ScrollUp = function(self)
			self.Index = self.Index - self.Increment
			self:Update()
		end
		funcs.CanScroll = function(self, direction)
			if direction == "Up" then
				return self:CanScrollUp()
			elseif direction == "Down" then
				return self:CanScrollDown()
			end
			return false
		end
		funcs.ScrollDown = function(self)
			self.Index = self.Index + self.Increment
			self:Update()
		end
		funcs.CanScrollUp = function(self)
			return self.Index > 0
		end
		funcs.CanScrollDown = function(self)
			return self.Index + self.VisibleSpace < self.TotalSpace
		end
		funcs.GetScrollPercent = function(self)
			return self.Index/(self.TotalSpace-self.VisibleSpace)
		end
		funcs.SetScrollPercent = function(self,perc)
			self.Index = math.floor(perc*(self.TotalSpace-self.VisibleSpace))
			self:Update()
		end
		funcs.ScrollToDirection = function(self, Direaction)
			if Direaction == "Up" then
				self:ScrollUp()
			elseif Direaction == "Down" then
				self:ScrollDown()
			end
		end

		funcs.Texture = function(self,data)
			self.ThumbColor = data.ThumbColor or Color3.new(0,0,0)
			self.ThumbSelectColor = data.ThumbSelectColor or Color3.new(0,0,0)
			self.GuiElems.ScrollThumb.BackgroundColor3 = data.ThumbColor or Color3.new(0,0,0)
			self.Gui.BackgroundColor3 = data.FrameColor or Color3.new(0,0,0)
			self.GuiElems.Button1.BackgroundColor3 = data.ButtonColor or Color3.new(0,0,0)
			self.GuiElems.Button2.BackgroundColor3 = data.ButtonColor or Color3.new(0,0,0)
			for i,v in pairs(self.GuiElems.Button1.Arrow:GetChildren()) do
				v.BackgroundColor3 = data.ArrowColor or Color3.new(0,0,0)
			end
			for i,v in pairs(self.GuiElems.Button2.Arrow:GetChildren()) do
				v.BackgroundColor3 = data.ArrowColor or Color3.new(0,0,0)
			end
		end

		funcs.SetScrollFrame = function(self,frame)
			if self.ScrollUpEvent then self.ScrollUpEvent:Disconnect() self.ScrollUpEvent = nil end
			if self.ScrollDownEvent then self.ScrollDownEvent:Disconnect() self.ScrollDownEvent = nil end
			self.ScrollUpEvent = frame.MouseWheelForward:Connect(function() self:ScrollTo(self.Index - self.WheelIncrement) end)
			self.ScrollDownEvent = frame.MouseWheelBackward:Connect(function() self:ScrollTo(self.Index + self.WheelIncrement) end)
		end

		local mt = {}
		mt.__index = funcs

		local function new(hor)
			local obj = setmetatable({
				Index = 0,
				VisibleSpace = 0,
				TotalSpace = 0,
				Increment = 1,
				WheelIncrement = 1,
				Markers = {},
				GuiElems = {},
				Horizontal = hor,
				LastTotalSpace = 0,
				Scrolled = Lib.Signal.new()
			},mt)
			obj.Gui = createFrame(obj)
			obj:Texture({
				ThumbColor = SK(60),
				ThumbSelectColor = SK(75),
				ArrowColor = Color3.new(1,1,1),
				FrameColor = SK(40),
				ButtonColor = SK(75)
			})
			return obj
		end

		return {new = new}
	end)()

	Lib.AnimTime = function(seconds)
		if Settings.Performance and Settings.Performance.ReduceAnimations then return 0.001 end
		return seconds
	end

	Lib.Window = (function()
		local funcs = {}
		local static = {MinWidth = 200, FreeWidth = 200}
		local TOP = Device.IsTouch and 28 or 20
		local BTN = TOP - 4
		local mouse = plr:GetMouse()
		local sidesGui,alignIndicator
		local visibleWindows = {}

		local function topWindowAt(x, y)
			for _, candidate in ipairs(visibleWindows) do
				if not candidate.Closed then
					local main = candidate.GuiElems.Main
					local position, size = main.AbsolutePosition, main.AbsoluteSize
					if x >= position.X and x <= position.X + size.X and y >= position.Y and y <= position.Y + size.Y then
						return candidate
					end
				end
			end
		end
		local leftSide = {Width = 300, Windows = {}, ResizeCons = {}, Hidden = true}
		local rightSide = {Width = 300, Windows = {}, ResizeCons = {}, Hidden = true}

		local displayOrderStart
		local sideDisplayOrder
		local sideTweenInfo = TweenInfo.new(0.3,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
		local tweens = {}
		local isA = game.IsA

		local theme = {
			MainColor1 = SK(52),
			MainColor2 = SK(45),
			Button = SK(60)
		}

		local function stopTweens()
			for i = 1,#tweens do
				tweens[i]:Cancel()
			end
			tweens = {}
		end

		local function resizeHook(self,resizer,dir)
			local pressing = false
			
			local guiMain = self.GuiElems.Main
			
			resizer.MouseEnter:Connect(function() resizer.BackgroundTransparency = 0.5 end)
			resizer.MouseButton1Down:Connect(function() pressing = true resizer.BackgroundTransparency = 0.5 end)
			resizer.MouseButton1Up:Connect(function() pressing = false resizer.BackgroundTransparency = 1 end)
			
			
			
			resizer.InputBegan:Connect(function(input)
				if not self.Dragging and not self.Resizing and self.Resizable and self.ResizableInternal then
					local isH = dir:find("[WE]") and true
					local isV = dir:find("[NS]") and true
					local signX = dir:find("W",1,true) and -1 or 1
					local signY = dir:find("N",1,true) and -1 or 1

					if self.Minimized and isV then return end
					
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						local top = topWindowAt(input.Position.X, input.Position.Y)
						if top and top ~= self then return end
						if not Lib.ClaimGesture("resize") then return end

						local releaseEvent, mouseEvent

						local offX = input.Position.X - resizer.AbsolutePosition.X
						local offY = input.Position.Y - resizer.AbsolutePosition.Y

						self.Resizing = resizer
						
						releaseEvent = Resources.Connect(service.UserInputService.InputEnded, function(input)
							if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
								releaseEvent:Disconnect()
								if mouseEvent then mouseEvent:Disconnect() end
								self.Resizing = false
								resizer.BackgroundTransparency = 1
							end
						end)

						mouseEvent = Resources.Connect(service.UserInputService.InputChanged, function(input)
							if Lib.OwnsGesture("resize") and self.Resizable and self.ResizableInternal and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
								self:StopTweens()
								local deltaX = input.Position.X - resizer.AbsolutePosition.X - offX
								local deltaY = input.Position.Y - resizer.AbsolutePosition.Y - offY

								if guiMain.AbsoluteSize.X + deltaX * signX < self.MinX then deltaX = signX * (self.MinX - guiMain.AbsoluteSize.X) end
								if guiMain.AbsoluteSize.Y + deltaY * signY < self.MinY then deltaY = signY * (self.MinY - guiMain.AbsoluteSize.Y) end
								local insetY = math.clamp(math.max(0, workspace.CurrentCamera.ViewportSize.Y - sidesGui.AbsoluteSize.Y), 0, 100)
								if signY < 0 and guiMain.AbsolutePosition.Y + deltaY < -insetY then deltaY = -insetY - guiMain.AbsolutePosition.Y end

								guiMain.Position = guiMain.Position + UDim2.new(0, (signX < 0 and deltaX or 0), 0, (signY < 0 and deltaY or 0))
								self.SizeX = self.SizeX + (isH and deltaX * signX or 0)
								self.SizeY = self.SizeY + (isV and deltaY * signY or 0)
								guiMain.Size = UDim2.new(0, self.SizeX, 0, self.Minimized and TOP or self.SizeY)
							end
						end)
					end
				end
			end)

			resizer.InputEnded:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and self.Resizing ~= resizer then
					resizer.BackgroundTransparency = 1
				end
			end)
		end

		local updateWindows

		local function moveToTop(window)
			local found = table.find(visibleWindows,window)
			if found then
				table.remove(visibleWindows,found)
				table.insert(visibleWindows,1,window)
				updateWindows()
			end
		end

		local function sideHasRoom(side,neededSize)
			local maxY = sidesGui.AbsoluteSize.Y - (math.max(0,#side.Windows - 1) * 4)
			local inc = 0
			for i,v in pairs(side.Windows) do
				inc = inc + (v.MinY or 100)
				if inc > maxY - neededSize then return false end
			end

			return true
		end

		local function getSideInsertPos(side,curY)
			local pos = #side.Windows + 1
			local range = {0,sidesGui.AbsoluteSize.Y}

			for i,v in pairs(side.Windows) do
				local midPos = v.PosY + v.SizeY/2
				if curY <= midPos then
					pos = i
					range[2] = midPos
					break
				else
					range[1] = midPos
				end
			end

			return pos,range
		end

		local function focusInput(self,obj)
			if isA(obj,"GuiButton") then
				obj.MouseButton1Down:Connect(function()
					moveToTop(self)
				end)
			elseif isA(obj,"TextBox") then
				obj.Focused:Connect(function()
					moveToTop(self)
				end)
			end
		end

		local createGui = function(self)
			local EDGE = Device.IsTouch and 20 or 8
			local CORNER = Device.IsTouch and 10 or 8
			local gui = create({
				{1,"ScreenGui",{Name="Window",}},
				{2,"Frame",{Active=true,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="Main",Parent={1},Position=UDim2.new(0.40000000596046,0,0.40000000596046,0),Size=UDim2.new(0,300,0,300),}},
	{3,"Frame",{BackgroundColor3=SK(45),BorderSizePixel=0,Name="Content",Parent={2},Position=UDim2.new(0,0,0,TOP),Size=UDim2.new(1,0,1,-TOP),ClipsDescendants=true}},
				{4,"Frame",{BackgroundColor3=SK(33),BorderSizePixel=0,Name="Line",Parent={3},Size=UDim2.new(1,0,0,1),}},
				{5,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(52),BorderSizePixel=0,Name="TopBar",Parent={2},Size=UDim2.new(1,0,0,TOP),Text = ""}},
				{6,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={5},Position=UDim2.new(0,8,0,0),Size=UDim2.new(1,-(BTN*2+16),0,TOP),Text="Window",TextColor3=Skin.Text,TextSize=14,TextXAlignment=0}},
				{7,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(32),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Close",Parent={5},Position=UDim2.new(1,-(BTN+2),0,2),Size=UDim2.new(0,BTN,0,BTN),Text="",TextColor3=Skin.Text,TextSize=14,}},
				{8,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5054663650",Parent={7},AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0,BTN-6,0,BTN-6),}},
				{9,"UICorner",{CornerRadius=UDim.new(0,4),Parent={7},}},
	{9,"UICorner",{CornerRadius=UDim.new(0,4),Parent={2},}},
				{10,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(32),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Minimize",Parent={5},Position=UDim2.new(1,-(BTN*2+4),0,2),Size=UDim2.new(0,BTN,0,BTN),Text="",TextColor3=Skin.Text,TextSize=14,}},
				{11,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5034768003",Parent={10},AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0,BTN-6,0,BTN-6),}},
				{12,"UICorner",{CornerRadius=UDim.new(0,4),Parent={10},}},
				{13,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Image="rbxassetid://1427967925",Name="Outlines",Parent={2},Position=UDim2.new(0,-5,0,-5),ScaleType=1,Size=UDim2.new(1,10,1,10),SliceCenter=Rect.new(6,6,25,25),TileSize=UDim2.new(0,20,0,20),}},
				{14,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="ResizeControls",Parent={2},Position=UDim2.new(0,-EDGE,0,-EDGE),Size=UDim2.new(1,EDGE*2,1,EDGE*2),}},
				{15,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(70),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="North",Parent={14},Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0,EDGE),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{16,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(70),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="South",Parent={14},Position=UDim2.new(0,0,1,-EDGE),Size=UDim2.new(1,0,0,EDGE),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{17,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(70),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="NorthEast",Parent={14},Position=UDim2.new(1,-CORNER,0,0),Size=UDim2.new(0,CORNER,0,CORNER),ZIndex=3,Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{18,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(70),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="East",Parent={14},Position=UDim2.new(1,-EDGE,0,0),Size=UDim2.new(0,EDGE,1,0),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{19,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(70),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="West",Parent={14},Position=UDim2.new(0,0,0,0),Size=UDim2.new(0,EDGE,1,0),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{20,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(70),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="SouthEast",Parent={14},Position=UDim2.new(1,-CORNER,1,-CORNER),Size=UDim2.new(0,CORNER,0,CORNER),ZIndex=3,Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{21,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(70),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="NorthWest",Parent={14},Size=UDim2.new(0,CORNER,0,CORNER),ZIndex=3,Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{22,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(70),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="SouthWest",Parent={14},Position=UDim2.new(0,0,1,-CORNER),Size=UDim2.new(0,CORNER,0,CORNER),ZIndex=3,Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
			})

			local guiMain = gui.Main
			local guiTopBar = guiMain.TopBar
			local guiResizeControls = guiMain.ResizeControls

			self.GuiElems.Main = guiMain
			self.GuiElems.TopBar = guiMain.TopBar
			self.GuiElems.Content = guiMain.Content
			self.GuiElems.Line = guiMain.Content.Line
			self.GuiElems.Outlines = guiMain.Outlines
			self.GuiElems.Title = guiTopBar.Title
			self.GuiElems.Close = guiTopBar.Close
			self.GuiElems.Minimize = guiTopBar.Minimize
			self.GuiElems.ResizeControls = guiResizeControls
			local activeLine = Instance.new("Frame")
			activeLine.Name = "ActiveLine"
			activeLine.BackgroundColor3 = Skin.Accent
			activeLine.BorderSizePixel = 0
			activeLine.Size = UDim2.new(1,0,0,2)
			activeLine.Visible = false
			activeLine.Parent = guiTopBar
			self.GuiElems.ActiveLine = activeLine
			self.ContentPane = guiMain.Content
			

			
			local ButtonDown = false
			guiTopBar.MouseButton1Down:Connect(function() ButtonDown = true end)
			guiTopBar.MouseButton1Up:Connect(function() ButtonDown = false end)

			if Settings.Window.TitleOnMiddle then
				self.GuiElems.Title.TextXAlignment = 2
				self.GuiElems.Title.Position = UDim2.new(0,BTN*2+8,0,0)
				self.GuiElems.Title.Size = UDim2.new(1,-(BTN*4+16),0,TOP)
			end

			if Settings.Window.Transparency then
				self.GuiElems.Content.BackgroundTransparency = Settings.Window.Transparency
			end


			guiTopBar.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					if self.Draggable then
						local top = topWindowAt(input.Position.X, input.Position.Y)
						if top and top ~= self then return end
						if not Lib.ClaimGesture("move") then return end
						local releaseEvent, mouseEvent

						local maxX = sidesGui.AbsoluteSize.X
						local initX = guiMain.AbsolutePosition.X
						local initY = guiMain.AbsolutePosition.Y
						local offX = input.Position.X - initX
						local offY = input.Position.Y - initY

						local alignInsertPos, alignInsertSide

						releaseEvent = Resources.Connect(service.UserInputService.InputEnded, function(input)
							if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
								releaseEvent:Disconnect()
								if mouseEvent then mouseEvent:Disconnect() end
								alignIndicator.Parent = nil
								if alignInsertSide then
									local targetSide = (alignInsertSide == "left" and leftSide) or (alignInsertSide == "right" and rightSide)
									self:AlignTo(targetSide, alignInsertPos)
								end
							end
						end)

						mouseEvent = Resources.Connect(service.UserInputService.InputChanged, function(input)
							if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and self.Draggable and not self.Closed and Lib.OwnsGesture("move") then
								if self.Aligned then
									if leftSide.Resizing or rightSide.Resizing then return end
									local posX, posY = input.Position.X - offX, input.Position.Y - offY
									local delta = math.sqrt((posX - initX)^2 + (posY - initY)^2)
									if delta >= 5 then
										self:SetAligned(false)
									end
								else
									local inputX, inputY = input.Position.X, input.Position.Y
									local posX, posY = inputX - offX, inputY - offY
									local insetY = math.clamp(math.max(0, workspace.CurrentCamera.ViewportSize.Y - sidesGui.AbsoluteSize.Y), 0, 100)
									if posY < -insetY then posY = -insetY end
									local viewY = sidesGui.AbsoluteSize.Y
									if posY > viewY - 24 then posY = viewY - 24 end
									if posX < 60 - self.SizeX then posX = 60 - self.SizeX end
									if posX > maxX - 60 then posX = maxX - 60 end
									guiMain.Position = UDim2.new(0, posX, 0, posY)

									if self.Resizable and self.Alignable and (Settings.Window.Docking == nil and not Device.IsTouch or Settings.Window.Docking) then
										if inputX < 25 then
											if sideHasRoom(leftSide, self.MinY or 100) then
												local insertPos, range = getSideInsertPos(leftSide, inputY)
												alignIndicator.Indicator.Position = UDim2.new(0, -15, 0, range[1])
												alignIndicator.Indicator.Size = UDim2.new(0, 40, 0, range[2] - range[1])
												Lib.ShowGui(alignIndicator)
												alignInsertPos = insertPos
												alignInsertSide = "left"
												return
											end
										elseif inputX >= maxX - 25 then
											if sideHasRoom(rightSide, self.MinY or 100) then
												local insertPos, range = getSideInsertPos(rightSide, inputY)
												alignIndicator.Indicator.Position = UDim2.new(0, maxX - 25, 0, range[1])
												alignIndicator.Indicator.Size = UDim2.new(0, 40, 0, range[2] - range[1])
												Lib.ShowGui(alignIndicator)
												alignInsertPos = insertPos
												alignInsertSide = "right"
												return
											end
										end
									end
									alignIndicator.Parent = nil
									alignInsertPos = nil
									alignInsertSide = nil
								end
							end
						end)
					end
				end
			end)

			guiTopBar.Close.MouseButton1Click:Connect(function()
				if self.Closed then return end
				self:Close()
			end)

			guiTopBar.Minimize.MouseButton1Click:Connect(function()
				if self.Closed then return end
				if self.Aligned then
					self:SetAligned(false)
				else
					self:SetMinimized()
				end
			end)

			guiTopBar.Minimize.MouseButton2Click:Connect(function()
				if self.Closed then return end
				if not self.Aligned then
					self:SetMinimized(nil,2)
					guiTopBar.Minimize.BackgroundTransparency = 1
				end
			end)

			guiMain.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch and not self.Aligned and not self.Closed then
					moveToTop(self)
				end
			end)

			guiMain:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
				local absPos = guiMain.AbsolutePosition
				self.PosX = absPos.X
				self.PosY = absPos.Y
			end)

			resizeHook(self,guiResizeControls.North,"N")
			resizeHook(self,guiResizeControls.NorthEast,"NE")
			resizeHook(self,guiResizeControls.East,"E")
			resizeHook(self,guiResizeControls.SouthEast,"SE")
			resizeHook(self,guiResizeControls.South,"S")
			resizeHook(self,guiResizeControls.SouthWest,"SW")
			resizeHook(self,guiResizeControls.West,"W")
			resizeHook(self,guiResizeControls.NorthWest,"NW")

			guiMain.Size = UDim2.new(0,self.SizeX,0,self.SizeY)

			gui.DescendantAdded:Connect(function(obj) focusInput(self,obj) end)
			local descs = gui:GetDescendants()
			for i = 1,#descs do
				focusInput(self,descs[i])
			end

			self.MinimizeAnim = Lib.ButtonAnim(guiTopBar.Minimize)
			self.CloseAnim = Lib.ButtonAnim(guiTopBar.Close)

			return gui
		end

		local function updateSideFrames(noTween)
			stopTweens()
			leftSide.Frame.Size = UDim2.new(0,leftSide.Width,1,0)
			rightSide.Frame.Size = UDim2.new(0,rightSide.Width,1,0)
			leftSide.Frame.Resizer.Position = UDim2.new(0,leftSide.Width,0,0)
			rightSide.Frame.Resizer.Position = UDim2.new(0,-5,0,0)


			local leftHidden = #leftSide.Windows == 0 or leftSide.Hidden
			local rightHidden = #rightSide.Windows == 0 or rightSide.Hidden
			local leftPos = (leftHidden and UDim2.new(0,-leftSide.Width-10,0,0) or UDim2.new(0,0,0,0))
			local rightPos = (rightHidden and UDim2.new(1,10,0,0) or UDim2.new(1,-rightSide.Width,0,0))

			sidesGui.LeftToggle.Text = leftHidden and ">" or "<"
			sidesGui.RightToggle.Text = rightHidden and "<" or ">"

			if not noTween then
				local function insertTween(...)
					local tween = service.TweenService:Create(...)
					tweens[#tweens+1] = tween
					tween:Play()
				end
				insertTween(leftSide.Frame,sideTweenInfo,{Position = leftPos})
				insertTween(rightSide.Frame,sideTweenInfo,{Position = rightPos})
				insertTween(sidesGui.LeftToggle,sideTweenInfo,{Position = UDim2.new(0,#leftSide.Windows == 0 and -16 or 0,0,-36)})
				insertTween(sidesGui.RightToggle,sideTweenInfo,{Position = UDim2.new(1,#rightSide.Windows == 0 and 0 or -16,0,-36)})
			else
				leftSide.Frame.Position = leftPos
				rightSide.Frame.Position = rightPos
				sidesGui.LeftToggle.Position = UDim2.new(0,#leftSide.Windows == 0 and -16 or 0,0,-36)
				sidesGui.RightToggle.Position = UDim2.new(1,#rightSide.Windows == 0 and 0 or -16,0,-36)
			end
		end

		local function getSideFramePos(side)
			local leftHidden = #leftSide.Windows == 0 or leftSide.Hidden
			local rightHidden = #rightSide.Windows == 0 or rightSide.Hidden
			if side == leftSide then
				return (leftHidden and UDim2.new(0,-leftSide.Width-10,0,0) or UDim2.new(0,0,0,0))
			else
				return (rightHidden and UDim2.new(1,10,0,0) or UDim2.new(1,-rightSide.Width,0,0))
			end
		end

		local function sideResized(side)
			local currentPos = 0
			local sideFramePos = getSideFramePos(side)
			for i,v in pairs(side.Windows) do
				v.SizeX = side.Width
				v.GuiElems.Main.Size = UDim2.new(0,side.Width,0,v.SizeY)
				v.GuiElems.Main.Position = UDim2.new(sideFramePos.X.Scale,sideFramePos.X.Offset,0,currentPos)
				currentPos = currentPos + v.SizeY+4
			end
		end

		local function sideResizerHook(resizer,dir,side,pos)
			local pressing = false
			
			local mouse = Main.Mouse
			local windows = side.Windows

			resizer.MouseEnter:Connect(function() resizer.BackgroundColor3 = theme.MainColor2 end)
			resizer.MouseButton1Down:Connect(function() pressing = true resizer.BackgroundColor3 = theme.MainColor2 end)
			resizer.MouseButton1Up:Connect(function() pressing = false resizer.BackgroundColor3 = theme.Button end)


			resizer.InputBegan:Connect(function(input)
				if not side.Resizing and pressing then
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						resizer.BackgroundColor3 = theme.MainColor2
					end 
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						local releaseEvent,mouseEvent

						local offX = mouse.X - resizer.AbsolutePosition.X
						local offY = mouse.Y - resizer.AbsolutePosition.Y

						side.Resizing = resizer
						resizer.BackgroundColor3 = theme.MainColor2

						releaseEvent = Resources.Connect(service.UserInputService.InputEnded, function(input)
							if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
								releaseEvent:Disconnect()
								mouseEvent:Disconnect()
								side.Resizing = false
								resizer.BackgroundColor3 = theme.Button
							end
						end)

						mouseEvent = Resources.Connect(service.UserInputService.InputChanged, function(input)
							if not resizer.Parent then
								releaseEvent:Disconnect()
								mouseEvent:Disconnect()
								side.Resizing = false
								return
							end
							if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
								if dir == "V" then
									local delta = input.Position.Y - resizer.AbsolutePosition.Y - offY

									if delta > 0 then
										local neededSize = delta
										for i = pos+1,#windows do
											local window = windows[i]
											local newSize = math.max(window.SizeY-neededSize,(window.MinY or 100))
											neededSize = neededSize - (window.SizeY - newSize)
											window.SizeY = newSize
										end
										windows[pos].SizeY = windows[pos].SizeY + math.max(0,delta-neededSize)
									else
										local neededSize = -delta
										for i = pos,1,-1 do
											local window = windows[i]
											local newSize = math.max(window.SizeY-neededSize,(window.MinY or 100))
											neededSize = neededSize - (window.SizeY - newSize)
											window.SizeY = newSize
										end
										windows[pos+1].SizeY = windows[pos+1].SizeY + math.max(0,-delta-neededSize)
									end

									updateSideFrames()
									sideResized(side)
								elseif dir == "H" then
									local maxWidth = math.max(300,sidesGui.AbsoluteSize.X-static.FreeWidth)
									local otherSide = (side == leftSide and rightSide or leftSide)
									local delta = input.Position.X - resizer.AbsolutePosition.X - offX
									delta = (side == leftSide and delta or -delta)

									local proposedSize = math.max(static.MinWidth,side.Width + delta)
									if proposedSize + otherSide.Width <= maxWidth then
										side.Width = proposedSize
									else
										local newOtherSize = maxWidth - proposedSize
										if newOtherSize >= static.MinWidth then
											side.Width = proposedSize
											otherSide.Width = newOtherSize
										else
											side.Width = maxWidth - static.MinWidth
											otherSide.Width = static.MinWidth
										end
									end

									updateSideFrames(true)
									sideResized(side)
									sideResized(otherSide)
								end
							end
						end)
					end
				end
			end)

			resizer.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch and side.Resizing ~= resizer then
					resizer.BackgroundColor3 = theme.Button
				end
			end)
		end

		local function renderSide(side,noTween)
			local currentPos = 0
			local sideFramePos = getSideFramePos(side)
			local template = side.WindowResizer:Clone()
			for i,v in pairs(side.ResizeCons) do v:Disconnect() end
			for i,v in pairs(side.Frame:GetChildren()) do if v.Name == "WindowResizer" then v:Destroy() end end
			side.ResizeCons = {}
			side.Resizing = nil

			for i,v in pairs(side.Windows) do
				v.SidePos = i
				local isEnd = i == #side.Windows
				local size = UDim2.new(0,side.Width,0,v.SizeY)
				local pos = UDim2.new(sideFramePos.X.Scale,sideFramePos.X.Offset,0,currentPos)
				Lib.ShowGui(v.Gui)
				if noTween then
					v.GuiElems.Main.Size = size
					v.GuiElems.Main.Position = pos
				else
					local tween = service.TweenService:Create(v.GuiElems.Main,sideTweenInfo,{Size = size, Position = pos})
					tweens[#tweens+1] = tween
					tween:Play()
				end
				currentPos = currentPos + v.SizeY+4

				if not isEnd then
					local newTemplate = template:Clone()
					newTemplate.Position = UDim2.new(1,-side.Width,0,currentPos-4)
					side.ResizeCons[#side.ResizeCons+1] = v.Gui.Main:GetPropertyChangedSignal("Size"):Connect(function()
						newTemplate.Position = UDim2.new(1,-side.Width,0, v.GuiElems.Main.Position.Y.Offset + v.GuiElems.Main.Size.Y.Offset)
					end)
					side.ResizeCons[#side.ResizeCons+1] = v.Gui.Main:GetPropertyChangedSignal("Position"):Connect(function()
						newTemplate.Position = UDim2.new(1,-side.Width,0, v.GuiElems.Main.Position.Y.Offset + v.GuiElems.Main.Size.Y.Offset)
					end)
					sideResizerHook(newTemplate,"V",side,i)
					newTemplate.Parent = side.Frame
				end
			end

		end

		local function updateSide(side,noTween)
			local oldHeight = 0
			local currentPos = 0
			local neededSize = 0
			local windows = side.Windows
			local height = sidesGui.AbsoluteSize.Y - (math.max(0,#windows - 1) * 4)

			for i,v in pairs(windows) do oldHeight = oldHeight + v.SizeY end
			for i,v in pairs(windows) do
				if i == #windows then
					v.SizeY = height-currentPos
					neededSize = math.max(0,(v.MinY or 100)-v.SizeY)
				else
					v.SizeY = math.max(math.floor(v.SizeY/oldHeight*height),v.MinY or 100)
				end
				currentPos = currentPos + v.SizeY
			end

			if neededSize > 0 then
				for i = #windows-1,1,-1 do
					local window = windows[i]
					local newSize = math.max(window.SizeY-neededSize,(window.MinY or 100))
					neededSize = neededSize - (window.SizeY - newSize)
					window.SizeY = newSize
				end
				local lastWindow = windows[#windows]
				lastWindow.SizeY = (lastWindow.MinY or 100)-neededSize
			end
			renderSide(side,noTween)
		end

		updateWindows = function(noTween)
			updateSideFrames(noTween)
			updateSide(leftSide,noTween)
			updateSide(rightSide,noTween)
			local count = 0
			for i = #visibleWindows,1,-1 do
				visibleWindows[i].Gui.DisplayOrder = displayOrderStart + count
				visibleWindows[i].GuiElems.ActiveLine.Visible = i == 1
				Lib.ShowGui(visibleWindows[i].Gui)
				count = count + 1
			end

		end

		funcs.SetMinimized = function(self,set,mode)
			local oldVal = self.Minimized
			local newVal
			if set == nil then newVal = not self.Minimized else newVal = set end
			self.Minimized = newVal
			if not mode then mode = 1 end

			local resizeControls = self.GuiElems.ResizeControls
			local minimizeControls = {"North","NorthEast","NorthWest","South","SouthEast","SouthWest"}
			for i = 1,#minimizeControls do
				local control = resizeControls:FindFirstChild(minimizeControls[i])
				if control then control.Visible = not newVal end
			end

			if mode == 1 or mode == 2 then
				self:StopTweens()
				if mode == 1 then
					self.GuiElems.Main:TweenSize(UDim2.new(0,self.SizeX,0,newVal and TOP or self.SizeY),Enum.EasingDirection.Out,Enum.EasingStyle.Quart,Lib.AnimTime(0.25),true)
				else
					local maxY = sidesGui.AbsoluteSize.Y
					local newPos = UDim2.new(0,self.PosX,0,newVal and math.min(maxY-TOP,self.PosY + self.SizeY - TOP) or math.max(0,self.PosY - self.SizeY + TOP))

					self.GuiElems.Main:TweenPosition(newPos,Enum.EasingDirection.Out,Enum.EasingStyle.Quart,Lib.AnimTime(0.25),true)
					self.GuiElems.Main:TweenSize(UDim2.new(0,self.SizeX,0,newVal and TOP or self.SizeY),Enum.EasingDirection.Out,Enum.EasingStyle.Quart,Lib.AnimTime(0.25),true)
				end
				self.GuiElems.Minimize.ImageLabel.Image = newVal and "rbxassetid://5060023708" or "rbxassetid://5034768003"
			end

			if oldVal ~= newVal then
				if newVal then
					self.OnMinimize:Fire()
				else
					self.OnRestore:Fire()
				end
			end
		end

		funcs.Resize = function(self,sizeX,sizeY)
			self.SizeX = sizeX or self.SizeX
			if sizeY and not self.Resizable then sizeY += TOP - 20 end
			self.SizeY = sizeY or self.SizeY
			self.GuiElems.Main.Size = UDim2.new(0,self.SizeX,0,self.SizeY)
		end

		funcs.SetSize = funcs.Resize

		funcs.SetTitle = function(self,title)
			self.GuiElems.Title.Text = title
		end

		funcs.SetResizable = function(self,val)
			self.Resizable = val
			self.GuiElems.ResizeControls.Visible = self.Resizable and self.ResizableInternal
		end

		funcs.SetResizableInternal = function(self,val)
			self.ResizableInternal = val
			self.GuiElems.ResizeControls.Visible = self.Resizable and self.ResizableInternal
		end

		funcs.SetAligned = function(self,val)
			self.Aligned = val
			self:SetResizableInternal(not val)
			self.GuiElems.Main.Active = not val
			self.GuiElems.Main.Outlines.Visible = not val
			if not val then
				for i,v in pairs(leftSide.Windows) do if v == self then table.remove(leftSide.Windows,i) break end end
				for i,v in pairs(rightSide.Windows) do if v == self then table.remove(rightSide.Windows,i) break end end
				if not table.find(visibleWindows,self) then table.insert(visibleWindows,1,self) end
				self.GuiElems.Minimize.ImageLabel.Image = "rbxassetid://5034768003"
				self.Side = nil
				updateWindows()
			else
				self:SetMinimized(false,3)
				for i,v in pairs(visibleWindows) do if v == self then table.remove(visibleWindows,i) break end end
				self.GuiElems.Minimize.ImageLabel.Image = "rbxassetid://5448127505"
				self.GuiElems.ActiveLine.Visible = false
			end
		end

		funcs.Add = function(self,obj,name)
			if type(obj) == "table" and obj.Gui and obj.Gui:IsA("GuiObject") then
				obj.Gui.Parent = self.ContentPane
			else
				obj.Parent = self.ContentPane
			end
			if name then self.Elements[name] = obj end
		end

		funcs.GetElement = function(self,obj,name)
			return self.Elements[name]
		end

		funcs.AlignTo = function(self,side,pos,size,silent)
			if table.find(side.Windows,self) or self.Closed then return end

			size = size or self.SizeY
			if size > 0 and size <= 1 then
				local totalSideHeight = 0
				for i,v in pairs(side.Windows) do totalSideHeight = totalSideHeight + v.SizeY end
				self.SizeY = (totalSideHeight > 0 and totalSideHeight * size * 2) or size
			else
				self.SizeY = (size > 0 and size or 100)
			end

			self:SetAligned(true)
			self.Side = side
			self.SizeX = side.Width
			self.Gui.DisplayOrder = sideDisplayOrder + 1
			for i,v in pairs(side.Windows) do v.Gui.DisplayOrder = sideDisplayOrder end
			pos = math.min(#side.Windows+1, pos or 1)
			self.SidePos = pos
			table.insert(side.Windows, pos, self)

			if not silent then
				side.Hidden = false
			end
			updateWindows(silent)
		end

		funcs.Close = function(self)
			self.Closed = true
			self:SetResizableInternal(false)

			Lib.FindAndRemove(leftSide.Windows,self)
			Lib.FindAndRemove(rightSide.Windows,self)
			Lib.FindAndRemove(visibleWindows,self)

			self.MinimizeAnim.Disable()
			self.CloseAnim.Disable()
			self.ClosedSide = self.Side
			self.Side = nil
			self.OnDeactivate:Fire()

			if not self.Aligned then
				self:StopTweens()
				local ti = TweenInfo.new(0.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)

				local closeTime = tick()
				self.LastClose = closeTime

				self:DoTween(self.GuiElems.Main,ti,{Size = UDim2.new(0,self.SizeX,0,TOP)})
				self:DoTween(self.GuiElems.Title,ti,{TextTransparency = 1})
				self:DoTween(self.GuiElems.Minimize.ImageLabel,ti,{ImageTransparency = 1})
				self:DoTween(self.GuiElems.Close.ImageLabel,ti,{ImageTransparency = 1})
				Lib.FastWait(0.2)
				if closeTime ~= self.LastClose then return end

				self:DoTween(self.GuiElems.TopBar,ti,{BackgroundTransparency = 1})
				self:DoTween(self.GuiElems.Outlines,ti,{ImageTransparency = 1})
				Lib.FastWait(0.2)
				if closeTime ~= self.LastClose then return end
			end

			self.Aligned = false
			self.Gui.Parent = nil
			updateWindows(true)
		end
		
		funcs.Destroy = function(self)
			self.Closed = true
			self:SetResizableInternal(false)

			Lib.FindAndRemove(leftSide.Windows,self)
			Lib.FindAndRemove(rightSide.Windows,self)
			Lib.FindAndRemove(visibleWindows,self)

			self.MinimizeAnim.Disable()
			self.CloseAnim.Disable()
			self.ClosedSide = self.Side
			self.Side = nil
			self.OnDeactivate:Fire()

			if not self.Aligned then
				self:StopTweens()
				local ti = TweenInfo.new(0.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)

				local closeTime = tick()
				self.LastClose = closeTime

				self:DoTween(self.GuiElems.Main,ti,{Size = UDim2.new(0,self.SizeX,0,TOP)})
				self:DoTween(self.GuiElems.Title,ti,{TextTransparency = 1})
				self:DoTween(self.GuiElems.Minimize.ImageLabel,ti,{ImageTransparency = 1})
				self:DoTween(self.GuiElems.Close.ImageLabel,ti,{ImageTransparency = 1})
				Lib.FastWait(0.2)
				if closeTime ~= self.LastClose then return end

				self:DoTween(self.GuiElems.TopBar,ti,{BackgroundTransparency = 1})
				self:DoTween(self.GuiElems.Outlines,ti,{ImageTransparency = 1})
				Lib.FastWait(0.2)
				if closeTime ~= self.LastClose then return end
			end

			self.Aligned = false
			updateWindows(true)
			self.Gui:Destroy()
		end

		funcs.Hide = funcs.Close

		funcs.IsVisible = function(self)
			return not self.Closed and ((self.Side and not self.Side.Hidden) or not self.Side)
		end

		funcs.IsContentVisible = function(self)
			return self:IsVisible() and not self.Minimized
		end

		funcs.Focus = function(self)
			moveToTop(self)
		end

		funcs.MoveInBoundary = function(self)
			local posX,posY = self.PosX,self.PosY
			local maxX,maxY = sidesGui.AbsoluteSize.X,sidesGui.AbsoluteSize.Y
			posX = math.min(posX,maxX-self.SizeX)
			posY = math.min(posY,maxY-TOP)
			self.GuiElems.Main.Position = UDim2.new(0,posX,0,posY)
		end

		funcs.DoTween = function(self,...)
			local tween = service.TweenService:Create(...)
			self.Tweens[#self.Tweens+1] = tween
			tween:Play()
		end

		funcs.StopTweens = function(self)
			for i,v in pairs(self.Tweens) do
				v:Cancel()
			end
			self.Tweens = {}
		end

		funcs.Show = function(self,data)
			return static.ShowWindow(self,data)
		end

		funcs.ShowAndFocus = function(self,data)
			static.ShowWindow(self,data)
			service.RunService.RenderStepped:wait()
			self:Focus()
		end

		static.ShowWindow = function(window,data)
			data = data or {}
			local align = data.Align
			local pos = data.Pos
			local size = data.Size
			local targetSide = (align == "left" and leftSide) or (align == "right" and rightSide)

			if not window.Closed then
				if not window.Aligned then
					window:SetMinimized(false)
				elseif window.Side and not data.Silent then
					static.SetSideVisible(window.Side,true)
				end
				return
			end

			window.Closed = false
			window.LastClose = tick()
			window.GuiElems.Title.TextTransparency = 0
			window.GuiElems.Minimize.ImageLabel.ImageTransparency = 0
			window.GuiElems.Close.ImageLabel.ImageTransparency = 0
			window.GuiElems.TopBar.BackgroundTransparency = 0
			window.GuiElems.Outlines.ImageTransparency = 0
			window.GuiElems.Minimize.ImageLabel.Image = "rbxassetid://5034768003"
			window.GuiElems.Main.Active = true
			window.GuiElems.Main.Outlines.Visible = true
			window:SetMinimized(false,3)
			window:SetResizableInternal(true)
			window.MinimizeAnim.Enable()
			window.CloseAnim.Enable()

			if align then
				window:AlignTo(targetSide,pos,size,data.Silent)
			else
				if align == nil and window.ClosedSide then
					window:AlignTo(window.ClosedSide,window.SidePos,size,true)
					static.SetSideVisible(window.ClosedSide,true)
				else
					if table.find(visibleWindows,window) then return end

					window.GuiElems.Main.Size = UDim2.new(0,window.SizeX,0,TOP)
					local ti = TweenInfo.new(0.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
					window:StopTweens()
					window:DoTween(window.GuiElems.Main,ti,{Size = UDim2.new(0,window.SizeX,0,window.SizeY)})

					window.SizeY = size or window.SizeY
					table.insert(visibleWindows,1,window)
					updateWindows()
				end
			end

			window.ClosedSide = nil
			window.OnActivate:Fire()
		end

		static.ToggleSide = function(name)
			local side = (name == "left" and leftSide or rightSide)
			side.Hidden = not side.Hidden
			for i,v in pairs(side.Windows) do
				if side.Hidden then
					v.OnDeactivate:Fire()
				else
					v.OnActivate:Fire()
				end
			end
			updateWindows()
		end

		static.SetSideVisible = function(s,vis)
			local side = (type(s) == "table" and s) or (s == "left" and leftSide or rightSide)
			side.Hidden = not vis
			for i,v in pairs(side.Windows) do
				if side.Hidden then
					v.OnDeactivate:Fire()
				else
					v.OnActivate:Fire()
				end
			end
			updateWindows()
		end

		static.Init = function()
			displayOrderStart = Main.DisplayOrders.Window
			sideDisplayOrder = Main.DisplayOrders.SideWindow

			sidesGui = Instance.new("ScreenGui")
			local leftFrame = create({
				{1,"Frame",{Active=true,Name="LeftSide",BackgroundColor3=SK(45),BorderSizePixel=0,}},
				{2,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(65),BorderSizePixel=0,Font=3,Name="Resizer",Parent={1},Size=UDim2.new(0,5,1,0),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{3,"Frame",{BackgroundColor3=SK(36),BorderSizePixel=0,Name="Line",Parent={2},Position=UDim2.new(0,0,0,0),Size=UDim2.new(0,1,1,0),}},
				{4,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(65),BorderSizePixel=0,Font=3,Name="WindowResizer",Parent={1},Position=UDim2.new(1,-300,0,0),Size=UDim2.new(1,0,0,4),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{5,"Frame",{BackgroundColor3=SK(36),BorderSizePixel=0,Name="Line",Parent={4},Size=UDim2.new(1,0,0,1),}},
			})
			leftSide.Frame = leftFrame
			leftFrame.Position = UDim2.new(0,-leftSide.Width-10,0,0)
			leftSide.WindowResizer = leftFrame.WindowResizer
			leftFrame.WindowResizer.Parent = nil
			leftFrame.Parent = sidesGui

			local rightFrame = create({
				{1,"Frame",{Active=true,Name="RightSide",BackgroundColor3=SK(45),BorderSizePixel=0,}},
				{2,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(65),BorderSizePixel=0,Font=3,Name="Resizer",Parent={1},Size=UDim2.new(0,5,1,0),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{3,"Frame",{BackgroundColor3=SK(36),BorderSizePixel=0,Name="Line",Parent={2},Position=UDim2.new(0,4,0,0),Size=UDim2.new(0,1,1,0),}},
				{4,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(65),BorderSizePixel=0,Font=3,Name="WindowResizer",Parent={1},Position=UDim2.new(1,-300,0,0),Size=UDim2.new(1,0,0,4),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{5,"Frame",{BackgroundColor3=SK(36),BorderSizePixel=0,Name="Line",Parent={4},Size=UDim2.new(1,0,0,1),}},
			})
			rightSide.Frame = rightFrame
			rightFrame.Position = UDim2.new(1,10,0,0)
			rightSide.WindowResizer = rightFrame.WindowResizer
			rightFrame.WindowResizer.Parent = nil
			rightFrame.Parent = sidesGui

			if Settings.Window.Transparency and Settings.Window.Transparency > 0 then
				leftSide.BackgroundTransparency = 1
				rightSide.BackgroundTransparency = 1

				leftFrame.BackgroundTransparency = 1
				rightFrame.BackgroundTransparency = 1
			end

			sideResizerHook(leftFrame.Resizer,"H",leftSide)
			sideResizerHook(rightFrame.Resizer,"H",rightSide)

			alignIndicator = Instance.new("ScreenGui")
			alignIndicator.DisplayOrder = Main.DisplayOrders.Core
			local indicator = Instance.new("Frame",alignIndicator)
			indicator.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
			indicator.BorderSizePixel = 0
			indicator.BackgroundTransparency = 0.8
			indicator.Name = "Indicator"
			local corner = Instance.new("UICorner",indicator)
			corner.CornerRadius = UDim.new(0,10)

			local leftToggle = create({{1,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(52),BorderColor3=SK(36),BorderMode=2,Font=10,Name="LeftToggle",Position=UDim2.new(0,0,0,-36),Size=UDim2.new(0,16,0,36),Text="<",TextColor3=Skin.Text,TextSize=14,}}})
			local rightToggle = leftToggle:Clone()
			rightToggle.Name = "RightToggle"
			rightToggle.Position = UDim2.new(1,-16,0,-36)
			Lib.ButtonAnim(leftToggle,{Mode = 2,PressColor = SK(32)})
			Lib.ButtonAnim(rightToggle,{Mode = 2,PressColor = SK(32)})

			leftToggle.MouseButton1Click:Connect(function()
				static.ToggleSide("left")
			end)

			rightToggle.MouseButton1Click:Connect(function()
				static.ToggleSide("right")
			end)

			leftToggle.Parent = sidesGui
			rightToggle.Parent = sidesGui

			sidesGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				local maxWidth = math.max(300,sidesGui.AbsoluteSize.X-static.FreeWidth)
				leftSide.Width = math.max(static.MinWidth,math.min(leftSide.Width,maxWidth-rightSide.Width))
				rightSide.Width = math.max(static.MinWidth,math.min(rightSide.Width,maxWidth-leftSide.Width))
				for i = 1,#visibleWindows do
					visibleWindows[i]:MoveInBoundary()
				end
				updateWindows(true)
			end)

			sidesGui.DisplayOrder = sideDisplayOrder - 1
			Lib.ShowGui(sidesGui)
			updateSideFrames()
		end

		local mt = {__index = funcs}
		static.new = function()
			local obj = setmetatable({
				Minimized = false,
				Dragging = false,
				Resizing = false,
				Aligned = false,
				Draggable = true,
				Resizable = true,
				ResizableInternal = true,
				Alignable = true,
				Closed = true,
				SizeX = 300,
				SizeY = 300,
				MinX = 200,
				MinY = 200,
				PosX = 0,
				PosY = 0,
				GuiElems = {},
				Tweens = {},
				Elements = {},
				OnActivate = Lib.Signal.new(),
				OnDeactivate = Lib.Signal.new(),
				OnMinimize = Lib.Signal.new(),
				OnRestore = Lib.Signal.new()
			},mt)
			obj.Gui = createGui(obj)
			return obj
		end

		return static
	end)()

	Lib.ContextMenu = (function()
		local funcs = {}
		local mouse

		local function createGui(self)
			local contextGui = create({
				{1,"ScreenGui",{DisplayOrder=1000000,Name="Context",ZIndexBehavior=1,}},
				{2,"Frame",{Active=true,BackgroundColor3=SK(36),BorderColor3=SK(36),Name="Main",Parent={1},Position=UDim2.new(0.5,-100,0.5,-150),Size=UDim2.new(0,200,0,100),}},
				{3,"UICorner",{CornerRadius=UDim.new(0,4),Parent={2},}},
				{4,"Frame",{BackgroundColor3=SK(45),Name="Container",Parent={2},Position=UDim2.new(0,1,0,1),Size=UDim2.new(1,-2,1,-2),}},
				{5,"UICorner",{CornerRadius=UDim.new(0,4),Parent={4},}},
				{6,"ScrollingFrame",{Active=true,BackgroundColor3=SK(52),BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(0,0,0,0),Name="List",Parent={4},Position=UDim2.new(0,2,0,2),ScrollBarImageColor3=Color3.new(0,0,0),ScrollBarThickness=4,Size=UDim2.new(1,-4,1,-4),VerticalScrollBarInset=1,}},
				{7,"UIListLayout",{Parent={6},SortOrder=2,}},
				{8,"Frame",{BackgroundColor3=SK(52),BorderSizePixel=0,Name="SearchFrame",Parent={4},Size=UDim2.new(1,0,0,24),Visible=false,}},
				{9,"Frame",{BackgroundColor3=SK(38),BorderColor3=SK(30),BorderSizePixel=0,Name="SearchContainer",Parent={8},Position=UDim2.new(0,3,0,3),Size=UDim2.new(1,-6,0,18),}},
				{10,"TextBox",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="SearchBox",Parent={9},PlaceholderColor3=SK(100),PlaceholderText="Buscar",Position=UDim2.new(0,4,0,0),Size=UDim2.new(1,-8,0,18),Text="",TextColor3=Skin.Text,TextSize=14,TextXAlignment=0,}},
				{11,"UICorner",{CornerRadius=UDim.new(0,2),Parent={9},}},
				{12,"Frame",{BackgroundColor3=SK(36),BorderSizePixel=0,Name="Line",Parent={8},Position=UDim2.new(0,0,1,0),Size=UDim2.new(1,0,0,1),}},
				{13,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(52),BackgroundTransparency=1,BorderColor3=Skin.AccentLight,BorderSizePixel=0,Font=3,Name="Entry",Parent={1},Size=UDim2.new(1,0,0,22),Text="",TextSize=14,Visible=false,}},
				{14,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="EntryName",Parent={13},Position=UDim2.new(0,24,0,0),Size=UDim2.new(1,-24,1,0),Text="Duplicate",TextColor3=Skin.Text,TextSize=14,TextXAlignment=0,}},
				{15,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Shortcut",Parent={13},Position=UDim2.new(0,24,0,0),Size=UDim2.new(1,-30,1,0),Text="Ctrl+D",TextColor3=Skin.Text,TextSize=14,TextXAlignment=1,}},
				{16,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,ImageRectOffset=Vector2.new(304,0),ImageRectSize=Vector2.new(16,16),Name="Icon",Parent={13},Position=UDim2.new(0,2,0,3),ScaleType=4,Size=UDim2.new(0,16,0,16),}},
				{17,"UICorner",{CornerRadius=UDim.new(0,4),Parent={13},}},
				{18,"Frame",{BackgroundColor3=SK(55),BackgroundTransparency=1,BorderSizePixel=0,Name="Divider",Parent={1},Position=UDim2.new(0,0,0,20),Size=UDim2.new(1,0,0,7),Visible=false,}},
				{19,"Frame",{BackgroundColor3=SK(52),BorderSizePixel=0,Name="Line",Parent={18},Position=UDim2.new(0,0,0.5,0),Size=UDim2.new(1,0,0,1),}},
				{20,"TextLabel",{AnchorPoint=Vector2.new(0,0.5),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="DividerName",Parent={18},Position=UDim2.new(0,2,0.5,0),Size=UDim2.new(1,-4,1,0),Text="Objects",TextColor3=Skin.Text,TextSize=14,TextTransparency=0.60000002384186,TextXAlignment=0,Visible=false,}}
			})

			self.GuiElems.Main = contextGui.Main
			self.GuiElems.List = contextGui.Main.Container.List
			self.GuiElems.Entry = contextGui.Entry
			self.GuiElems.Divider = contextGui.Divider
			self.GuiElems.SearchFrame = contextGui.Main.Container.SearchFrame
			self.GuiElems.SearchBar = self.GuiElems.SearchFrame.SearchContainer.SearchBox
			Lib.ViewportTextBox.convert(self.GuiElems.SearchBar)

			self.GuiElems.SearchBar:GetPropertyChangedSignal("Text"):Connect(function()
				local lower,find = string.lower,string.find
				local searchText = lower(self.GuiElems.SearchBar.Text)
				local items = self.Items
				local map = self.ItemToEntryMap

				if searchText ~= "" then
					local results = {}
					local count = 1
					for i = 1,#items do
						local item = items[i]
						local entry = map[item]
						if entry then
							if not item.Divider and find(lower(item.Name),searchText,1,true) then
								results[count] = item
								count = count + 1
							else
								entry.Visible = false
							end
						end
					end
					table.sort(results,function(a,b) return a.Name < b.Name end)
					for i = 1,#results do
						local entry = map[results[i]]
						entry.LayoutOrder = i
						entry.Visible = true
					end
				else
					for i = 1,#items do
						local entry = map[items[i]]
						if entry then entry.LayoutOrder = i entry.Visible = true end
					end
				end

				local toSize = self.GuiElems.List.UIListLayout.AbsoluteContentSize.Y + 6
				self.GuiElems.List.CanvasSize = UDim2.new(0,0,0,toSize-6)
			end)

			return contextGui
		end

		funcs.Add = function(self,item)
			local newItem = {
				Name = item.Name or "Item",
				Icon = item.Icon or "",
				Shortcut = item.Shortcut or "",
				OnClick = item.OnClick,
				OnHover = item.OnHover,
				Disabled = item.Disabled or false,
				DisabledIcon = item.DisabledIcon or "",
				IconMap = item.IconMap,
				OnRightClick = item.OnRightClick
			}
			
			newItem.DisabledIcon = newItem.Icon

			if self.QueuedDivider then
				local text = self.QueuedDividerText and #self.QueuedDividerText > 0 and self.QueuedDividerText
				self:AddDivider(text)
			end
			self.Items[#self.Items+1] = newItem
			self.Updated = nil
		end

		funcs.AddRegistered = function(self,name,disabled,disabledClick)
			if not self.Registered[name] then error(name.." is not registered") end

			if self.QueuedDivider then
				local text = self.QueuedDividerText and #self.QueuedDividerText > 0 and self.QueuedDividerText
				self:AddDivider(text)
			end
			self.Registered[name].Disabled = disabled
			self.Registered[name].DisabledClick = disabled and disabledClick or nil
			self.Items[#self.Items+1] = self.Registered[name]
			self.Updated = nil
		end

		funcs.Register = function(self,name,item)
			self.Registered[name] = {
				Name = item.Name or "Item",
				Icon = item.Icon or "",
				Shortcut = item.Shortcut or "",
				OnClick = item.OnClick,
				OnHover = item.OnHover,
				DisabledIcon = item.DisabledIcon or "",
				IconMap = item.IconMap,
				OnRightClick = item.OnRightClick
			}
		end

		funcs.UnRegister = function(self,name)
			self.Registered[name] = nil
		end

		funcs.AddDivider = function(self,text)
			self.QueuedDivider = false
			local textWidth = text and service.TextService:GetTextSize(text,14,Enum.Font.SourceSans,Vector2.new(999999999,20)).X or nil
			table.insert(self.Items,{Divider = true, Text = text, TextSize = textWidth and textWidth+4})
			self.Updated = nil
		end

		funcs.QueueDivider = function(self,text)
			self.QueuedDivider = true
			self.QueuedDividerText = text or ""
		end

		funcs.Clear = function(self)
			self.Items = {}
			self.Updated = nil
		end

		funcs.Refresh = function(self)
			for i,v in pairs(self.GuiElems.List:GetChildren()) do
				if not v:IsA("UIListLayout") then
					v:Destroy()
				end
			end
			local map = {}
			self.ItemToEntryMap = map

			local dividerFrame = self.GuiElems.Divider
			local contextList = self.GuiElems.List
			local entryFrame = self.GuiElems.Entry
			local items = self.Items

			for i = 1,#items do
				local item = items[i]
				if item.Divider then
					local newDivider = dividerFrame:Clone()
					newDivider.Line.BackgroundColor3 = self.Theme.DividerColor
					if item.Text then
						newDivider.Size = UDim2.new(1,0,0,20)
						newDivider.Line.Position = UDim2.new(0,item.TextSize,0.5,0)
						newDivider.Line.Size = UDim2.new(1,-item.TextSize,0,1)
						newDivider.DividerName.TextColor3 = self.Theme.TextColor
						newDivider.DividerName.Text = item.Text
						newDivider.DividerName.Visible = true
					end
					newDivider.Visible = true
					map[item] = newDivider
					newDivider.Parent = contextList
				else
					local newEntry = entryFrame:Clone()
					newEntry.BackgroundColor3 = self.Theme.HighlightColor
					newEntry.EntryName.TextColor3 = self.Theme.TextColor
					newEntry.EntryName.Text = item.Name
					newEntry.Shortcut.Text = item.Shortcut
					if item.Disabled then
						newEntry.EntryName.TextColor3 = Color3.new(150/255,150/255,150/255)
						newEntry.Shortcut.TextColor3 = Color3.new(150/255,150/255,150/255)
					end

					if self.Iconless then
						newEntry.EntryName.Position = UDim2.new(0,2,0,0)
						newEntry.EntryName.Size = UDim2.new(1,-4,0,20)
						newEntry.Icon.Visible = false
					else			
						local iconIndex
						if item.Disabled and item.DisabledIcon then
							iconIndex = item.DisabledIcon
						elseif item.Icon then
							iconIndex =  item.Icon
						end
						
						if item.IconMap then
							if type(iconIndex) == "number" then
								item.IconMap:Display(newEntry.Icon, iconIndex)
							elseif type(iconIndex) == "string" then
								item.IconMap:DisplayByKey(newEntry.Icon, iconIndex)
							end
						elseif type(iconIndex) == "string" then
							newEntry.Icon.Image = iconIndex
						end
					end

					if not item.Disabled then
						if item.OnClick then
							newEntry.MouseButton1Click:Connect(function()
								item.OnClick(item.Name)
								if not item.NoHide then
									self:Hide()
								end
							end)
						end

						if item.OnRightClick then
							newEntry.MouseButton2Click:Connect(function()
								item.OnRightClick(item.Name)
								if not item.NoHide then
									self:Hide()
								end
							end)
						end
					elseif item.DisabledClick then
						newEntry.MouseButton1Click:Connect(function()
							item.DisabledClick()
							self:Hide()
						end)
					end

					newEntry.InputBegan:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
							newEntry.BackgroundTransparency = 0
						end
					end)

					newEntry.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
							newEntry.BackgroundTransparency = 1
						end
					end)

					newEntry.Visible = true
					map[item] = newEntry
					newEntry.Parent = contextList
				end
			end
			self.Updated = true
		end

		funcs.Show = function(self,x,y)
			local elems = self.GuiElems
			elems.SearchFrame.Visible = self.SearchEnabled
			elems.List.Position = UDim2.new(0,2,0,2 + (self.SearchEnabled and 24 or 0))
			elems.List.Size = UDim2.new(1,-4,1,-4 - (self.SearchEnabled and 24 or 0))
			if self.SearchEnabled and self.ClearSearchOnShow then elems.SearchBar.Text = "" end
			self.GuiElems.List.CanvasPosition = Vector2.new(0,0)

			if not self.Updated then
				self:Refresh()
			end

			local reverseY = false
			local x,y = x or mouse.X, y or mouse.Y
			local maxX,maxY = mouse.ViewSizeX,mouse.ViewSizeY

			if x + self.Width > maxX then
				x = self.ReverseX and x - self.Width or maxX - self.Width
			end
			elems.Main.Position = UDim2.new(0,x,0,y)
			elems.Main.Size = UDim2.new(0,self.Width,0,0)
			self.Gui.DisplayOrder = Main.DisplayOrders.Menu
			Lib.ShowGui(self.Gui)

			local toSize = elems.List.UIListLayout.AbsoluteContentSize.Y + 6
			if self.MaxHeight and toSize > self.MaxHeight then
				elems.List.CanvasSize = UDim2.new(0,0,0,toSize-6)
				toSize = self.MaxHeight
			else
				elems.List.CanvasSize = UDim2.new(0,0,0,0)
			end
			if y + toSize > maxY then reverseY = true end

			local closable
			if self.CloseEvent then self.CloseEvent:Disconnect() end
			self.CloseEvent = Resources.Connect(service.UserInputService.InputBegan, function(input)
				if not closable then return end

				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					if not Lib.CheckMouseInGui(elems.Main) then
						self.CloseEvent:Disconnect()
						self:Hide()
					end
				end
			end)

			if reverseY then
				elems.Main.Position = UDim2.new(0,x,0,y-(self.ReverseYOffset or 0))
				local newY = y - toSize - (self.ReverseYOffset or 0)
				y = newY >= 0 and newY or 0
				elems.Main:TweenSizeAndPosition(UDim2.new(0,self.Width,0,toSize),UDim2.new(0,x,0,y),Enum.EasingDirection.Out,Enum.EasingStyle.Quart,Lib.AnimTime(0.2),true)
			else
				elems.Main:TweenSize(UDim2.new(0,self.Width,0,toSize),Enum.EasingDirection.Out,Enum.EasingStyle.Quart,Lib.AnimTime(0.2),true)
			end

			Lib.FastWait()
			if self.SearchEnabled and self.FocusSearchOnShow then elems.SearchBar:CaptureFocus() end
			closable = true
		end

		funcs.Hide = function(self)
			self.Gui.Parent = nil
		end

		funcs.ApplyTheme = function(self,data)
			local theme = self.Theme
			theme.ContentColor = data.ContentColor or Settings.Theme.Menu
			theme.OutlineColor = data.OutlineColor or Settings.Theme.Menu
			theme.DividerColor = data.DividerColor or Settings.Theme.Outline2
			theme.TextColor = data.TextColor or Settings.Theme.Text
			theme.HighlightColor = data.HighlightColor or Settings.Theme.Main1

			self.GuiElems.Main.BackgroundColor3 = theme.OutlineColor
			self.GuiElems.Main.Container.BackgroundColor3 = theme.ContentColor
		end

		local mt = {__index = funcs}
		local function new()
			if not mouse then mouse = Main.Mouse or service.Players.LocalPlayer:GetMouse() end

			local obj = setmetatable({
				Width = 200,
				MaxHeight = nil,
				Iconless = false,
				SearchEnabled = false,
				ClearSearchOnShow = true,
				FocusSearchOnShow = true,
				Updated = false,
				QueuedDivider = false,
				QueuedDividerText = "",
				Items = {},
				Registered = {},
				GuiElems = {},
				Theme = {}
			},mt)
			obj.Gui = createGui(obj)
			obj:ApplyTheme({})
			return obj
		end

		return {new = new}
	end)()

	Lib.CodeFrame = (function()
		local funcs = {}

		local typeMap = {
			[1] = "String",
			[2] = "String",
			[3] = "String",
			[4] = "Comment",
			[5] = "Operator",
			[6] = "Number",
			[7] = "Keyword",
			[8] = "BuiltIn",
			[9] = "LocalMethod",
			[10] = "LocalProperty",
			[11] = "Nil",
			[12] = "Bool",
			[13] = "Function",
			[14] = "Local",
			[15] = "Self",
			[16] = "FunctionName",
			[17] = "Bracket"
		}

		local specialKeywordsTypes = {
			["nil"] = 11,
			["true"] = 12,
			["false"] = 12,
			["function"] = 13,
			["local"] = 14,
			["self"] = 15
		}

		local keywords = {
			["and"] = true,
			["break"] = true, 
			["do"] = true,
			["else"] = true,
			["elseif"] = true,
			["end"] = true,
			["false"] = true,
			["for"] = true,
			["function"] = true,
			["if"] = true,
			["in"] = true,
			["local"] = true,
			["nil"] = true,
			["not"] = true,
			["or"] = true,
			["repeat"] = true,
			["return"] = true,
			["then"] = true,
			["true"] = true,
			["until"] = true,
			["while"] = true,
			["plugin"] = true
		}

		local builtIns = {
			["delay"] = true,
			["elapsedTime"] = true,
			["require"] = true,
			["spawn"] = true,
			["tick"] = true,
			["time"] = true,
			["typeof"] = true,
			["UserSettings"] = true,
			["wait"] = true,
			["warn"] = true,
			["game"] = true,
			["shared"] = true,
			["script"] = true,
			["workspace"] = true,
			["assert"] = true,
			["collectgarbage"] = true,
			["error"] = true,
			["getfenv"] = true,
			["getmetatable"] = true,
			["ipairs"] = true,
			["loadstring"] = true,
			["newproxy"] = true,
			["next"] = true,
			["pairs"] = true,
			["pcall"] = true,
			["print"] = true,
			["rawequal"] = true,
			["rawget"] = true,
			["rawset"] = true,
			["select"] = true,
			["setfenv"] = true,
			["setmetatable"] = true,
			["tonumber"] = true,
			["tostring"] = true,
			["type"] = true,
			["unpack"] = true,
			["xpcall"] = true,
			["_G"] = true,
			["_VERSION"] = true,
			["coroutine"] = true,
			["debug"] = true,
			["math"] = true,
			["os"] = true,
			["string"] = true,
			["table"] = true,
			["bit32"] = true,
			["utf8"] = true,
			["Axes"] = true,
			["BrickColor"] = true,
			["CFrame"] = true,
			["Color3"] = true,
			["ColorSequence"] = true,
			["ColorSequenceKeypoint"] = true,
			["DockWidgetPluginGuiInfo"] = true,
			["Enum"] = true,
			["Faces"] = true,
			["Instance"] = true,
			["NumberRange"] = true,
			["NumberSequence"] = true,
			["NumberSequenceKeypoint"] = true,
			["PathWaypoint"] = true,
			["PhysicalProperties"] = true,
			["Random"] = true,
			["Ray"] = true,
			["Rect"] = true,
			["Region3"] = true,
			["Region3int16"] = true,
			["TweenInfo"] = true,
			["UDim"] = true,
			["UDim2"] = true,
			["Vector2"] = true,
			["Vector2int16"] = true,
			["Vector3"] = true,
			["Vector3int16"] = true,

			["getgenv"] = true,
			["getrenv"] = true,
			["getsenv"] = true,
			["getgc"] = true,
			["getreg"] = true,
			["filtergc"] = true,
			["saveinstave"] = true,
			["decompile"] = true,
			["syn"] = true,
			["getupvalue"] = true,
			["getupvalues"] = true,
			["setupvalue"] = true,
			["getstack"] = true,
			["setstack"] = true,
			["getconstants"] = true,
			["getconstant"] = true,
			["setconstant"] = true,
			["getproto"] = true,
			["getprotos"] = true,
			["checkcaller"] = true,
			["clonefunction"] = true,
			["cloneref"] = true,
			["getfunctionhash"] = true,
			["gethwid"] = true,
			["hookfunction"] = true,
			["hookmetamethod"] = true,
			["iscclosure"] = true,
			["islclosure"] = true,
			["newcclosure"] = true,
			["isexecutorclosure"] = true,
			["restorefunction"] = true,
			["crypt"] = true,
			["Drawing"] = true,

		}

		local builtInInited = false

		local richReplace = {
			["'"] = "&apos;",
			["\""] = "&quot;",
			["<"] = "&lt;",
			[">"] = "&gt;",
			["&"] = "&amp;"
		}

		local tabSub = "\205"
		local tabReplacement = (" %s%s "):format(tabSub,tabSub)

		local tabJumps = {
			[("[^%s] %s"):format(tabSub,tabSub)] = 0,
			[(" %s%s"):format(tabSub,tabSub)] = -1,
			[("%s%s "):format(tabSub,tabSub)] = 2,
			[("%s [^%s]"):format(tabSub,tabSub)] = 1,
		}

		local tweenService = service.TweenService
		local lineTweens = {}

		local function initBuiltIn()
			local env = getfenv()
			local type = type
			local tostring = tostring
			for name,_ in next,builtIns do
				local envVal = env[name]
				if type(envVal) == "table" then
					local items = {}
					for i,v in next,envVal do
						items[i] = true
					end
					builtIns[name] = items
				end
			end

			local enumEntries = {}
			local enums = Enum:GetEnums()
			for i = 1,#enums do
				enumEntries[tostring(enums[i])] = true
			end
			builtIns["Enum"] = enumEntries

			builtInInited = true
		end

		local function setupEditBox(obj)
			local editBox = obj.GuiElems.EditBox

			editBox.Focused:Connect(function()
				obj:ConnectEditBoxEvent()
				obj.Editing = true
			end)

			editBox.FocusLost:Connect(function()
				obj:DisconnectEditBoxEvent()
				obj.Editing = false
			end)

			editBox:GetPropertyChangedSignal("Text"):Connect(function()
				local text = editBox.Text
				if #text == 0 or obj.EditBoxCopying then return end
				editBox.Text = ""
				obj:AppendText(text)
			end)
		end

		local function startSwipe(obj, input)
			local userInput = service.UserInputService
			local lastPosition = input.Position
			local accumX, accumY = 0, 0
			local moveEvent, endEvent

			moveEvent = Resources.Connect(userInput.InputChanged, function(change)
				if change ~= input then return end
				local delta = change.Position - lastPosition
				lastPosition = change.Position
				accumX -= delta.X / math.ceil(obj.FontSize / 2)
				accumY -= delta.Y / obj.FontSize
				local stepX, stepY = math.modf(accumX), math.modf(accumY)
				if stepX ~= 0 or stepY ~= 0 then
					accumX -= stepX
					accumY -= stepY
					obj:ScrollDelta(stepX, stepY)
				end
			end)

			endEvent = Resources.Connect(userInput.InputEnded, function(ended)
				if ended ~= input then return end
				moveEvent:Disconnect()
				endEvent:Disconnect()
			end)
		end

		local function setupMouseSelection(obj)
			local mouse = plr:GetMouse()
			local codeFrame = obj.GuiElems.LinesFrame
			local lines = obj.Lines

			codeFrame.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.Touch and obj.Editable == false then
					startSwipe(obj, input)
					return
				end
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					local fontSizeX,fontSizeY = math.ceil(obj.FontSize/2),obj.FontSize

					local relX = mouse.X - codeFrame.AbsolutePosition.X
					local relY = mouse.Y - codeFrame.AbsolutePosition.Y
					local selX = math.round(relX / fontSizeX) + obj.ViewX
					local selY = math.floor(relY / fontSizeY) + obj.ViewY
					local releaseEvent,mouseEvent,scrollEvent
					local scrollPowerV,scrollPowerH = 0,0
					selY = math.min(#lines-1,selY)
					local relativeLine = lines[selY+1] or ""
					selX = math.min(#relativeLine, selX + obj:TabAdjust(selX,selY))

					obj.SelectionRange = {{-1,-1},{-1,-1}}
					obj:MoveCursor(selX,selY)
					obj.FloatCursorX = selX

					local function updateSelection()
						local relX = mouse.X - codeFrame.AbsolutePosition.X
						local relY = mouse.Y - codeFrame.AbsolutePosition.Y
						local sel2X = math.max(0,math.round(relX / fontSizeX) + obj.ViewX)
						local sel2Y = math.max(0,math.floor(relY / fontSizeY) + obj.ViewY)

						sel2Y = math.min(#lines-1,sel2Y)
						local relativeLine = lines[sel2Y+1] or ""
						sel2X = math.min(#relativeLine, sel2X + obj:TabAdjust(sel2X,sel2Y))

						if sel2Y < selY or (sel2Y == selY and sel2X < selX) then
							obj.SelectionRange = {{sel2X,sel2Y},{selX,selY}}
						else						
							obj.SelectionRange = {{selX,selY},{sel2X,sel2Y}}
						end

						obj:MoveCursor(sel2X,sel2Y)
						obj.FloatCursorX = sel2X
						obj:Refresh()
					end

					releaseEvent = Resources.Connect(service.UserInputService.InputEnded, function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							releaseEvent:Disconnect()
							mouseEvent:Disconnect()
							scrollEvent:Disconnect()
							obj:SetCopyableSelection()
						end
					end)

					mouseEvent = Resources.Connect(service.UserInputService.InputChanged, function(input)
						if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
							local upDelta = mouse.Y - codeFrame.AbsolutePosition.Y
							local downDelta = mouse.Y - codeFrame.AbsolutePosition.Y - codeFrame.AbsoluteSize.Y
							local leftDelta = mouse.X - codeFrame.AbsolutePosition.X
							local rightDelta = mouse.X - codeFrame.AbsolutePosition.X - codeFrame.AbsoluteSize.X
							scrollPowerV = 0
							scrollPowerH = 0
							if downDelta > 0 then
								scrollPowerV = math.floor(downDelta*0.05) + 1
							elseif upDelta < 0 then
								scrollPowerV = math.ceil(upDelta*0.05) - 1
							end
							if rightDelta > 0 then
								scrollPowerH = math.floor(rightDelta*0.05) + 1
							elseif leftDelta < 0 then
								scrollPowerH = math.ceil(leftDelta*0.05) - 1
							end
							updateSelection()
						end
					end)

					scrollEvent = game:GetService("RunService").RenderStepped:Connect(function()
						if scrollPowerV ~= 0 or scrollPowerH ~= 0 then
							obj:ScrollDelta(scrollPowerH,scrollPowerV)
							updateSelection()
						end
					end)

					obj:Refresh()
				end
			end)
		end

		local function makeFrame(obj)
			local frame = create({
				{1,"Frame",{BackgroundColor3=SK(40),BorderSizePixel = 0,Position=UDim2.new(0.5,-300,0.5,-200),Size=UDim2.new(0,600,0,400),}},
			})

			if Settings.Window.Transparency and Settings.Window.Transparency > 0 then
				frame.BackgroundTransparency = 0.5
			end

			local elems = {}

			local linesFrame = Instance.new("Frame")
			linesFrame.Name = "Lines"
			linesFrame.BackgroundTransparency = 1
			linesFrame.Size = UDim2.new(1,0,1,0)
			linesFrame.ClipsDescendants = true
			linesFrame.Parent = frame

			local lineNumbersLabel = Instance.new("TextLabel")
			lineNumbersLabel.Name = "LineNumbers"
			lineNumbersLabel.BackgroundTransparency = 1
			lineNumbersLabel.Font = Enum.Font.Code
			lineNumbersLabel.TextXAlignment = Enum.TextXAlignment.Right
			lineNumbersLabel.TextYAlignment = Enum.TextYAlignment.Top
			lineNumbersLabel.ClipsDescendants = true
			lineNumbersLabel.RichText = true
			lineNumbersLabel.Parent = frame

			local cursor = Instance.new("Frame")
			cursor.Name = "Cursor"
			cursor.BackgroundColor3 = Color3.fromRGB(220,220,220)
			cursor.BorderSizePixel = 0
			cursor.Parent = frame

			local editBox = Instance.new("TextBox")
			editBox.Name = "EditBox"
			editBox.MultiLine = true
			editBox.Visible = false
			editBox.Parent = frame

			lineTweens.Invis = tweenService:Create(cursor,TweenInfo.new(0.4,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{BackgroundTransparency = 1})
			lineTweens.Vis = tweenService:Create(cursor,TweenInfo.new(0.2,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{BackgroundTransparency = 0})

			elems.LinesFrame = linesFrame
			elems.LineNumbersLabel = lineNumbersLabel
			elems.Cursor = cursor
			elems.EditBox = editBox
			elems.ScrollCorner = create({{1,"Frame",{BackgroundColor3=SK(40),BorderSizePixel=0,Name="ScrollCorner",Position=UDim2.new(1,-16,1,-16),Size=UDim2.new(0,16,0,16),Visible=false,}}})

			elems.ScrollCorner.Parent = frame
			linesFrame.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.Touch and obj.Editable == false then return end
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					obj:SetEditing(true,input)
				end
			end)

			obj.Frame = frame
			obj.Gui = frame
			obj.GuiElems = elems
			setupEditBox(obj)
			setupMouseSelection(obj)

			return frame
		end

		funcs.GetSelectionText = function(self)
			if not self:IsValidRange() then return "" end

			local selectionRange = self.SelectionRange
			local selX,selY = selectionRange[1][1], selectionRange[1][2]
			local sel2X,sel2Y = selectionRange[2][1], selectionRange[2][2]
			local deltaLines = sel2Y-selY
			local lines = self.Lines

			if not lines[selY+1] or not lines[sel2Y+1] then return "" end

			if deltaLines == 0 then
				return self:ConvertText(lines[selY+1]:sub(selX+1,sel2X), false)
			end

			local leftSub = lines[selY+1]:sub(selX+1)
			local rightSub = lines[sel2Y+1]:sub(1,sel2X)

			local result = leftSub.."\n" 
			for i = selY+1,sel2Y-1 do
				result = result..lines[i+1].."\n"
			end
			result = result..rightSub

			return self:ConvertText(result,false)
		end

		funcs.SetCopyableSelection = function(self)
			local text = self:GetSelectionText()
			local editBox = self.GuiElems.EditBox

			self.EditBoxCopying = true
			editBox.Text = text
			editBox.SelectionStart = 1
			editBox.CursorPosition = #editBox.Text + 1
			self.EditBoxCopying = false
		end

		funcs.ConnectEditBoxEvent = function(self)
			if self.EditBoxEvent then
				self.EditBoxEvent:Disconnect()
			end

			self.EditBoxEvent = Resources.Connect(service.UserInputService.InputBegan, function(input)
				if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

				local keycodes = Enum.KeyCode
				local keycode = input.KeyCode

				local function setupMove(key,func)
					local endCon,finished
					endCon = Resources.Connect(service.UserInputService.InputEnded, function(input)
						if input.KeyCode ~= key then return end
						endCon:Disconnect()
						finished = true
					end)
					func()
					Lib.FastWait(0.5)
					while not finished do func() Lib.FastWait(0.03) end
				end

				if keycode == keycodes.Down then
					setupMove(keycodes.Down,function()
						self.CursorX = self.FloatCursorX
						self.CursorY = self.CursorY + 1
						self:UpdateCursor()
						self:JumpToCursor()
					end)
				elseif keycode == keycodes.Up then
					setupMove(keycodes.Up,function()
						self.CursorX = self.FloatCursorX
						self.CursorY = self.CursorY - 1
						self:UpdateCursor()
						self:JumpToCursor()
					end)
				elseif keycode == keycodes.Left then
					setupMove(keycodes.Left,function()
						local line = self.Lines[self.CursorY+1] or ""
						self.CursorX = self.CursorX - 1 - (line:sub(self.CursorX-3,self.CursorX) == tabReplacement and 3 or 0)
						if self.CursorX < 0 then
							self.CursorY = self.CursorY - 1
							local line2 = self.Lines[self.CursorY+1] or ""
							self.CursorX = #line2
						end
						self.FloatCursorX = self.CursorX
						self:UpdateCursor()
						self:JumpToCursor()
					end)
				elseif keycode == keycodes.Right then
					setupMove(keycodes.Right,function()
						local line = self.Lines[self.CursorY+1] or ""
						self.CursorX = self.CursorX + 1 + (line:sub(self.CursorX+1,self.CursorX+4) == tabReplacement and 3 or 0)
						if self.CursorX > #line then
							self.CursorY = self.CursorY + 1
							self.CursorX = 0
						end
						self.FloatCursorX = self.CursorX
						self:UpdateCursor()
						self:JumpToCursor()
					end)
				elseif keycode == keycodes.Backspace then
					setupMove(keycodes.Backspace,function()
						local startRange,endRange
						if self:IsValidRange() then
							startRange = self.SelectionRange[1]
							endRange = self.SelectionRange[2]
						else
							endRange = {self.CursorX,self.CursorY}
						end

						if not startRange then
							local line = self.Lines[self.CursorY+1] or ""
							self.CursorX = self.CursorX - 1 - (line:sub(self.CursorX-3,self.CursorX) == tabReplacement and 3 or 0)
							if self.CursorX < 0 then
								self.CursorY = self.CursorY - 1
								local line2 = self.Lines[self.CursorY+1] or ""
								self.CursorX = #line2
							end
							self.FloatCursorX = self.CursorX
							self:UpdateCursor()

							startRange = startRange or {self.CursorX,self.CursorY}
						end

						self:DeleteRange({startRange,endRange},false,true)
						self:ResetSelection(true)
						self:JumpToCursor()
					end)
				elseif keycode == keycodes.Delete then
					setupMove(keycodes.Delete,function()
						local startRange,endRange
						if self:IsValidRange() then
							startRange = self.SelectionRange[1]
							endRange = self.SelectionRange[2]
						else
							startRange = {self.CursorX,self.CursorY}
						end

						if not endRange then
							local line = self.Lines[self.CursorY+1] or ""
							local endCursorX = self.CursorX + 1 + (line:sub(self.CursorX+1,self.CursorX+4) == tabReplacement and 3 or 0)
							local endCursorY = self.CursorY
							if endCursorX > #line then
								endCursorY = endCursorY + 1
								endCursorX = 0
							end
							self:UpdateCursor()

							endRange = endRange or {endCursorX,endCursorY}
						end

						self:DeleteRange({startRange,endRange},false,true)
						self:ResetSelection(true)
						self:JumpToCursor()
					end)
				elseif service.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
					if keycode == keycodes.A then
						self.SelectionRange = {{0,0},{#self.Lines[#self.Lines],#self.Lines-1}}
						self:SetCopyableSelection()
						self:Refresh()
					end
				end
			end)
		end

		funcs.DisconnectEditBoxEvent = function(self)
			if self.EditBoxEvent then
				self.EditBoxEvent:Disconnect()
			end
		end

		funcs.ResetSelection = function(self,norefresh)
			self.SelectionRange = {{-1,-1},{-1,-1}}
			if not norefresh then self:Refresh() end
		end

		funcs.IsValidRange = function(self,range)
			local selectionRange = range or self.SelectionRange
			local selX,selY = selectionRange[1][1], selectionRange[1][2]
			local sel2X,sel2Y = selectionRange[2][1], selectionRange[2][2]

			if selX == -1 or (selX == sel2X and selY == sel2Y) then return false end

			return true
		end

		funcs.DeleteRange = function(self,range,noprocess,updatemouse)
			range = range or self.SelectionRange
			if not self:IsValidRange(range) then return end

			local lines = self.Lines
			local selX,selY = range[1][1], range[1][2]
			local sel2X,sel2Y = range[2][1], range[2][2]
			local deltaLines = sel2Y-selY

			if not lines[selY+1] or not lines[sel2Y+1] then return end

			local leftSub = lines[selY+1]:sub(1,selX)
			local rightSub = lines[sel2Y+1]:sub(sel2X+1)
			lines[selY+1] = leftSub..rightSub

			local remove = table.remove
			for i = 1,deltaLines do
				remove(lines,selY+2)
			end

			if range == self.SelectionRange then self.SelectionRange = {{-1,-1},{-1,-1}} end
			if updatemouse then
				self.CursorX = selX
				self.CursorY = selY
				self:UpdateCursor()
			end

			if not noprocess then
				self:ProcessTextChange()
			end
		end

		funcs.AppendText = function(self,text)
			self:DeleteRange(nil,true,true)
			local lines,cursorX,cursorY = self.Lines,self.CursorX,self.CursorY
			local line = lines[cursorY+1]
			local before = line:sub(1,cursorX)
			local after = line:sub(cursorX+1)

			text = text:gsub("\r\n","\n")
			text = self:ConvertText(text,true)

			local textLines = text:split("\n")
			local insert = table.insert

			for i = 1,#textLines do
				local linePos = cursorY+i
				if i > 1 then insert(lines,linePos,"") end

				local textLine = textLines[i]
				local newBefore = (i == 1 and before or "")
				local newAfter = (i == #textLines and after or "")

				lines[linePos] = newBefore..textLine..newAfter
			end

			if #textLines > 1 then cursorX = 0 end

			self:ProcessTextChange()
			self.CursorX = cursorX + #textLines[#textLines]
			self.CursorY = cursorY + #textLines-1
			self:UpdateCursor()
		end

		funcs.ScrollDelta = function(self,x,y)
			self.ScrollV:ScrollTo(self.ScrollV.Index + y)
			self.ScrollH:ScrollTo(self.ScrollH.Index + x)
		end

		funcs.TabAdjust = function(self,x,y)
			local lines = self.Lines
			local line = lines[y+1]
			x=x+1

			if line then
				local left = line:sub(x-1,x-1)
				local middle = line:sub(x,x)
				local right = line:sub(x+1,x+1)
				local selRange = (#left > 0 and left or " ") .. (#middle > 0 and middle or " ") .. (#right > 0 and right or " ")

				for i,v in pairs(tabJumps) do
					if selRange:find(i) then
						return v
					end
				end
			end
			return 0
		end

		funcs.SetEditing = function(self,on,input)			
			self:UpdateCursor(input)

			if on then
				if self.Editable then
					self.GuiElems.EditBox.Text = ""
					self.GuiElems.EditBox:CaptureFocus()
				end
			else
				self.GuiElems.EditBox:ReleaseFocus()
			end
		end

		funcs.CursorAnim = function(self,on)
			local cursor = self.GuiElems.Cursor
			local animTime = tick()
			self.LastAnimTime = animTime

			if not on then return end

			lineTweens.Invis:Cancel()
			lineTweens.Vis:Cancel()
			cursor.BackgroundTransparency = 0

			coroutine.wrap(function()
				while self.Editable do
					Lib.FastWait(0.5)
					if self.LastAnimTime ~= animTime then return end
					lineTweens.Invis:Play()
					Lib.FastWait(0.4)
					if self.LastAnimTime ~= animTime then return end
					lineTweens.Vis:Play()
					Lib.FastWait(0.2)
				end
			end)()
		end

		funcs.MoveCursor = function(self,x,y)
			self.CursorX = x
			self.CursorY = y
			self:UpdateCursor()
			self:JumpToCursor()
		end

		funcs.JumpToCursor = function(self)
			self:Refresh()
		end

		funcs.UpdateCursor = function(self,input)
			local linesFrame = self.GuiElems.LinesFrame
			local cursor = self.GuiElems.Cursor			
			local hSize = math.max(0,linesFrame.AbsoluteSize.X)
			local vSize = math.max(0,linesFrame.AbsoluteSize.Y)
			local maxLines = math.ceil(vSize / self.FontSize)
			local maxCols = math.ceil(hSize / math.ceil(self.FontSize/2))
			local viewX,viewY = self.ViewX,self.ViewY
			local totalLinesStr = tostring(#self.Lines)
			local fontWidth = math.ceil(self.FontSize / 2)
			local linesOffset = #totalLinesStr*fontWidth + 4*fontWidth

			if input then
				local linesFrame = self.GuiElems.LinesFrame
				local frameX,frameY = linesFrame.AbsolutePosition.X,linesFrame.AbsolutePosition.Y
				local mouseX,mouseY = input.Position.X,input.Position.Y
				local fontSizeX,fontSizeY = math.ceil(self.FontSize/2),self.FontSize

				self.CursorX = self.ViewX + math.round((mouseX - frameX) / fontSizeX)
				self.CursorY = self.ViewY + math.floor((mouseY - frameY) / fontSizeY)
			end

			local cursorX,cursorY = self.CursorX,self.CursorY

			local line = self.Lines[cursorY+1] or ""
			if cursorX > #line then cursorX = #line
			elseif cursorX < 0 then cursorX = 0 end

			if cursorY >= #self.Lines then
				cursorY = math.max(0,#self.Lines-1)
			elseif cursorY < 0 then
				cursorY = 0
			end

			cursorX = cursorX + self:TabAdjust(cursorX,cursorY)

			self.CursorX = cursorX
			self.CursorY = cursorY

			local cursorVisible = (cursorX >= viewX) and (cursorY >= viewY) and (cursorX <= viewX + maxCols) and (cursorY <= viewY + maxLines)
			if cursorVisible then
				local offX = (cursorX - viewX)
				local offY = (cursorY - viewY)
				cursor.Position = UDim2.new(0,linesOffset + offX*math.ceil(self.FontSize/2) - 1,0,offY*self.FontSize)
				cursor.Size = UDim2.new(0,1,0,self.FontSize+2)
				cursor.Visible = true
				self:CursorAnim(true)
			else
				cursor.Visible = false
			end
		end

		funcs.MapNewLines = function(self)
			local newLines = {}
			local count = 1
			local text = self.Text
			local find = string.find
			local init = 1

			local pos = find(text,"\n",init,true)
			while pos do
				newLines[count] = pos
				count = count + 1
				init = pos + 1
				pos = find(text,"\n",init,true)
			end

			self.NewLines = newLines
		end

		funcs.PreHighlight = function(self)
			local start = tick()
			local text = self.Text:gsub("\\\\","  ")
			local textLen = #text
			local found = {}
			local foundMap = {}
			local extras = {}
			local find = string.find
			local sub = string.sub
			self.ColoredLines = {}

			local function findAll(str,pattern,typ,raw)
				local count = #found+1
				local init = 1
				local x,y,extra = find(str,pattern,init,raw)
				while x do
					found[count] = x
					foundMap[x] = typ
					if extra then
						extras[x] = extra
					end

					count = count+1
					init = y+1
					x,y,extra = find(str,pattern,init,raw)
				end
			end
			local start = tick()
			findAll(text,'"',1,true)
			findAll(text,"'",2,true)
			findAll(text,"%[(=*)%[",3)
			findAll(text,"--",4,true)
			table.sort(found)

			local newLines = self.NewLines
			local curLine = 0
			local lineTableCount = 1
			local lineStart = 0
			local lineEnd = 0
			local lastEnding = 0
			local foundHighlights = {}

			for i = 1,#found do
				local pos = found[i]
				if pos <= lastEnding then continue end

				local ending = pos
				local typ = foundMap[pos]
				if typ == 1 then
					ending = find(text,'"',pos+1,true)
					while ending and sub(text,ending-1,ending-1) == "\\" do
						ending = find(text,'"',ending+1,true)
					end
					if not ending then ending = textLen end
				elseif typ == 2 then
					ending = find(text,"'",pos+1,true)
					while ending and sub(text,ending-1,ending-1) == "\\" do
						ending = find(text,"'",ending+1,true)
					end
					if not ending then ending = textLen end
				elseif typ == 3 then
					_,ending = find(text,"]"..extras[pos].."]",pos+1,true)
					if not ending then ending = textLen end
				elseif typ == 4 then
					local ahead = foundMap[pos+2]

					if ahead == 3 then
						_,ending = find(text,"]"..extras[pos+2].."]",pos+1,true)
						if not ending then ending = textLen end
					else
						ending = find(text,"\n",pos+1,true) or textLen
					end
				end

				while pos > lineEnd do
					curLine = curLine + 1
					lineEnd = newLines[curLine] or textLen+1
				end
				while true do
					local lineTable = foundHighlights[curLine]
					if not lineTable then lineTable = {} foundHighlights[curLine] = lineTable end
					lineTable[pos] = {typ,ending}

					if ending > lineEnd then
						curLine = curLine + 1
						lineEnd = newLines[curLine] or textLen+1
					else
						break
					end
				end

				lastEnding = ending
			end
			self.PreHighlights = foundHighlights
		end

		funcs.HighlightLine = function(self,line)
			local cached = self.ColoredLines[line]
			if cached then return cached end

			local sub = string.sub
			local find = string.find
			local match = string.match
			local highlights = {}
			local preHighlights = self.PreHighlights[line] or {}
			local lineText = self.Lines[line] or ""
			local lineLen = #lineText
			local lastEnding = 0
			local currentType = 0
			local lastWord = nil
			local wordBeginsDotted = false
			local funcStatus = 0
			local lineStart = self.NewLines[line-1] or 0

			local preHighlightMap = {}
			for pos,data in next,preHighlights do
				local relativePos = pos-lineStart
				if relativePos < 1 then
					currentType = data[1]
					lastEnding = data[2] - lineStart
				else
					preHighlightMap[relativePos] = {data[1],data[2]-lineStart}
				end
			end

			for col = 1,#lineText do
				if col <= lastEnding then highlights[col] = currentType continue end

				local pre = preHighlightMap[col]
				if pre then
					currentType = pre[1]
					lastEnding = pre[2]
					highlights[col] = currentType
					wordBeginsDotted = false
					lastWord = nil
					funcStatus = 0
				else
					local char = sub(lineText,col,col)
					if find(char,"[%a_]") then
						local word = match(lineText,"[%a%d_]+",col)
						local wordType = (keywords[word] and 7) or (builtIns[word] and 8)

						lastEnding = col+#word-1

						if wordType ~= 7 then
							if wordBeginsDotted then
								local prevBuiltIn = lastWord and builtIns[lastWord]
								wordType = (prevBuiltIn and type(prevBuiltIn) == "table" and prevBuiltIn[word] and 8) or 10
							end

							if wordType ~= 8 then
								local x,y,br = find(lineText,"^%s*([%({\"'])",lastEnding+1)
								if x then
									wordType = (funcStatus > 0 and br == "(" and 16) or 9
									funcStatus = 0
								end
							end
						else
							wordType = specialKeywordsTypes[word] or wordType
							funcStatus = (word == "function" and 1 or 0)
						end

						lastWord = word
						wordBeginsDotted = false
						if funcStatus > 0 then funcStatus = 1 end

						if wordType then
							currentType = wordType
							highlights[col] = currentType
						else
							currentType = nil
						end
					elseif find(char,"%p") then
						local isDot = (char == ".")
						local isNum = isDot and find(sub(lineText,col+1,col+1),"%d")
						highlights[col] = (isNum and 6 or 5)

						if not isNum then
							local dotStr = isDot and match(lineText,"%.%.?%.?",col)
							if dotStr and #dotStr > 1 then
								currentType = 5
								lastEnding = col+#dotStr-1
								wordBeginsDotted = false
								lastWord = nil
								funcStatus = 0
							else
								if isDot then
									if wordBeginsDotted then
										lastWord = nil
									else
										wordBeginsDotted = true
									end
								else
									wordBeginsDotted = false
									lastWord = nil
								end

								funcStatus = ((isDot or char == ":") and funcStatus == 1 and 2) or 0
							end
						end
					elseif find(char,"%d") then
						local _,endPos = find(lineText,"%x+",col)
						local endPart = sub(lineText,endPos,endPos+1)
						if (endPart == "e+" or endPart == "e-") and find(sub(lineText,endPos+2,endPos+2),"%d") then
							endPos = endPos + 1
						end
						currentType = 6
						lastEnding = endPos
						highlights[col] = 6
						wordBeginsDotted = false
						lastWord = nil
						funcStatus = 0
					else
						highlights[col] = currentType
						local _,endPos = find(lineText,"%s+",col)
						if endPos then
							lastEnding = endPos
						end
					end
				end
			end

			self.ColoredLines[line] = highlights
			return highlights
		end

		funcs.Refresh = function(self)
			local start = tick()

			local linesFrame = self.Frame.Lines
			local hSize = math.max(0,linesFrame.AbsoluteSize.X)
			local vSize = math.max(0,linesFrame.AbsoluteSize.Y)
			local maxLines = math.ceil(vSize / self.FontSize)
			local maxCols = math.ceil(hSize / math.ceil(self.FontSize/2))
			local gsub = string.gsub
			local sub = string.sub

			local viewX,viewY = self.ViewX,self.ViewY

			local lineNumberStr = ""

			for row = 1,maxLines do
				local lineFrame = self.LineFrames[row]
				if not lineFrame then
					lineFrame = Instance.new("Frame")
					lineFrame.Name = "Line"
					lineFrame.Position = UDim2.new(0,0,0,(row-1)*self.FontSize)
					lineFrame.Size = UDim2.new(1,0,0,self.FontSize)
					lineFrame.BorderSizePixel = 0
					lineFrame.BackgroundTransparency = 1

					local selectionHighlight = Instance.new("Frame")
					selectionHighlight.Name = "SelectionHighlight"
					selectionHighlight.BorderSizePixel = 0
					selectionHighlight.BackgroundColor3 = Settings.Theme.Syntax.SelectionBack
					selectionHighlight.Parent = lineFrame

					local label = Instance.new("TextLabel")
					label.Name = "Label"
					label.BackgroundTransparency = 1
					label.Font = Enum.Font.Code
					label.TextSize = self.FontSize
					label.Size = UDim2.new(1,0,0,self.FontSize)
					label.RichText = true
					label.TextXAlignment = Enum.TextXAlignment.Left
					label.TextColor3 = self.Colors.Text
					label.ZIndex = 2
					label.Parent = lineFrame

					lineFrame.Parent = linesFrame
					self.LineFrames[row] = lineFrame
				end

				local relaY = viewY + row
				local lineText = self.Lines[relaY] or ""
				local resText = ""
				local highlights = self:HighlightLine(relaY)
				local colStart = viewX + 1

				local richTemplates = self.RichTemplates
				local textTemplate = richTemplates.Text
				local selectionTemplate = richTemplates.Selection
				local curType = highlights[colStart]
				local curTemplate = richTemplates[typeMap[curType]] or textTemplate

				local selectionRange = self.SelectionRange
				local selPos1 = selectionRange[1]
				local selPos2 = selectionRange[2]
				local selRow,selColumn = selPos1[2],selPos1[1]
				local sel2Row,sel2Column = selPos2[2],selPos2[1]
				local selRelaX,selRelaY = viewX,relaY-1

				if selRelaY >= selPos1[2] and selRelaY <= selPos2[2] then
					local fontSizeX = math.ceil(self.FontSize/2)
					local posX = (selRelaY == selPos1[2] and selPos1[1] or 0) - viewX
					local sizeX = (selRelaY == selPos2[2] and selPos2[1]-posX-viewX or maxCols+viewX)

					lineFrame.SelectionHighlight.Position = UDim2.new(0,posX*fontSizeX,0,0)
					lineFrame.SelectionHighlight.Size = UDim2.new(0,sizeX*fontSizeX,1,0)
					lineFrame.SelectionHighlight.Visible = true
				else
					lineFrame.SelectionHighlight.Visible = false
				end

				local inSelection = selRelaY >= selRow and selRelaY <= sel2Row and (selRelaY == selRow and viewX >= selColumn or selRelaY ~= selRow) and (selRelaY == sel2Row and viewX < sel2Column or selRelaY ~= sel2Row)
				if inSelection then
					curType = -999
					curTemplate = selectionTemplate
				end

				for col = 2,maxCols do
					local relaX = viewX + col
					local selRelaX = relaX-1
					local posType = highlights[relaX]

					local inSelection = selRelaY >= selRow and selRelaY <= sel2Row and (selRelaY == selRow and selRelaX >= selColumn or selRelaY ~= selRow) and (selRelaY == sel2Row and selRelaX < sel2Column or selRelaY ~= sel2Row)
					if inSelection then
						posType = -999
					end

					if posType ~= curType then
						local template = (inSelection and selectionTemplate) or richTemplates[typeMap[posType]] or textTemplate

						if template ~= curTemplate then
							local nextText = gsub(sub(lineText,colStart,relaX-1),"['\"<>&]",richReplace)
							resText = resText .. (curTemplate ~= textTemplate and (curTemplate .. nextText .. "</font>") or nextText)
							colStart = relaX
							curTemplate = template
						end
						curType = posType
					end
				end

				local lastText = gsub(sub(lineText,colStart,viewX+maxCols),"['\"<>&]",richReplace)
				if #lastText > 0 then
					resText = resText .. (curTemplate ~= textTemplate and (curTemplate .. lastText .. "</font>") or lastText)
				end

				if self.Lines[relaY] then

					lineNumberStr = lineNumberStr .. (relaY == self.CursorY and ("<b>"..relaY.."</b>\n") or relaY .. "\n")
				end

				lineFrame.Label.Text = resText
			end

			for i = maxLines+1,#self.LineFrames do
				self.LineFrames[i]:Destroy()
				self.LineFrames[i] = nil
			end

			self.Frame.LineNumbers.Text = lineNumberStr
			self:UpdateCursor()

		end

		funcs.UpdateView = function(self)
			local totalLinesStr = tostring(#self.Lines)
			local fontWidth = math.ceil(self.FontSize / 2)
			local linesOffset = #totalLinesStr*fontWidth + 4*fontWidth

			local linesFrame = self.Frame.Lines
			local hSize = linesFrame.AbsoluteSize.X
			local vSize = linesFrame.AbsoluteSize.Y
			local maxLines = math.ceil(vSize / self.FontSize)
			local totalWidth = self.MaxTextCols*fontWidth
			local scrollV = self.ScrollV
			local scrollH = self.ScrollH

			scrollV.VisibleSpace = maxLines
			scrollV.TotalSpace = #self.Lines + 1
			scrollH.VisibleSpace = math.ceil(hSize/fontWidth)
			scrollH.TotalSpace = self.MaxTextCols + 1

			scrollV.Gui.Visible = #self.Lines + 1 > maxLines
			scrollH.Gui.Visible = totalWidth > hSize

			local oldOffsets = self.FrameOffsets
			self.FrameOffsets = Vector2.new(scrollV.Gui.Visible and -16 or 0, scrollH.Gui.Visible and -16 or 0)
			if oldOffsets ~= self.FrameOffsets then
				self:UpdateView()
			else
				scrollV:ScrollTo(self.ViewY,true)
				scrollH:ScrollTo(self.ViewX,true)

				if scrollV.Gui.Visible and scrollH.Gui.Visible then
					scrollV.Gui.Size = UDim2.new(0,16,1,-16)
					scrollH.Gui.Size = UDim2.new(1,-16,0,16)
					self.GuiElems.ScrollCorner.Visible = true
				else
					scrollV.Gui.Size = UDim2.new(0,16,1,0)
					scrollH.Gui.Size = UDim2.new(1,0,0,16)
					self.GuiElems.ScrollCorner.Visible = false
				end

				self.ViewY = scrollV.Index
				self.ViewX = scrollH.Index
				self.Frame.Lines.Position = UDim2.new(0,linesOffset,0,0)
				self.Frame.Lines.Size = UDim2.new(1,-linesOffset+oldOffsets.X,1,oldOffsets.Y)
				self.Frame.LineNumbers.Position = UDim2.new(0,fontWidth,0,0)
				self.Frame.LineNumbers.Size = UDim2.new(0,#totalLinesStr*fontWidth,1,oldOffsets.Y)
				self.Frame.LineNumbers.TextSize = self.FontSize
			end
		end

		funcs.ProcessTextChange = function(self)
			local maxCols = 0
			local lines = self.Lines

			for i = 1,#lines do
				local lineLen = #lines[i]
				if lineLen > maxCols then
					maxCols = lineLen
				end
			end

			self.MaxTextCols = maxCols
			self:UpdateView()	
			self.Text = table.concat(self.Lines,"\n")
			self:MapNewLines()
			self:PreHighlight()
			self:Refresh()
		end

		funcs.ConvertText = function(self,text,toEditor)
			if toEditor then
				return text:gsub("\t","    ")
			else
				return text:gsub((" %s%s "):format(tabSub,tabSub),"\t")
			end
		end

		funcs.GetText = function(self)
			local source = table.concat(self.Lines,"\n")
			return self:ConvertText(source,false)
		end

		funcs.SetText = function(self,txt)
			txt = self:ConvertText(txt,true)
			local lines = self.Lines
			table.clear(lines)
			local count = 1

			for line in txt:gmatch("([^\n\r]*)[\n\r]?") do
				local len = #line
				lines[count] = line
				count = count + 1
			end

			self:ProcessTextChange()
		end

		funcs.MakeRichTemplates = function(self)
			local floor = math.floor
			local templates = {}

			for name,color in pairs(self.Colors) do
				templates[name] = ('<font color="rgb(%s,%s,%s)">'):format(floor(color.r*255),floor(color.g*255),floor(color.b*255))
			end

			self.RichTemplates = templates
		end

		funcs.ApplyTheme = function(self)
			local colors = Settings.Theme.Syntax
			self.Colors = colors
			self.Frame.LineNumbers.TextColor3 = colors.Text
			self.Frame.BackgroundColor3 = colors.Background
		end

		local mt = {__index = funcs}

		local function new()
			if not builtInInited then initBuiltIn() end

			local scrollV = Lib.ScrollBar.new()
			local scrollH = Lib.ScrollBar.new(true)
			scrollH.Gui.Position = UDim2.new(0,0,1,-16)
			local obj = setmetatable({
				FontSize = 16,
				ViewX = 0,
				ViewY = 0,
				Colors = Settings.Theme.Syntax,
				ColoredLines = {},
				Lines = {""},
				LineFrames = {},
				Editable = true,
				Editing = false,
				CursorX = 0,
				CursorY = 0,
				FloatCursorX = 0,
				Text = "",
				PreHighlights = {},
				SelectionRange = {{-1,-1},{-1,-1}},
				NewLines = {},
				FrameOffsets = Vector2.new(0,0),
				MaxTextCols = 0,
				ScrollV = scrollV,
				ScrollH = scrollH
			},mt)

			scrollV.WheelIncrement = 3
			scrollH.Increment = 2
			scrollH.WheelIncrement = 7

			scrollV.Scrolled:Connect(function()
				obj.ViewY = scrollV.Index
				obj:Refresh()
			end)

			scrollH.Scrolled:Connect(function()
				obj.ViewX = scrollH.Index
				obj:Refresh()
			end)

			makeFrame(obj)
			obj:MakeRichTemplates()
			obj:ApplyTheme()
			scrollV:SetScrollFrame(obj.Frame.Lines)
			scrollV.Gui.Parent = obj.Frame
			scrollH.Gui.Parent = obj.Frame

			obj:UpdateView()
			obj.Frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				obj:UpdateView()
				obj:Refresh()
			end)

			return obj
		end

		return {new = new}
	end)()

	Lib.Checkbox = (function()
		local funcs = {}
		local c3 = Color3.fromRGB
		local v2 = Vector2.new
		local ud2s = UDim2.fromScale
		local ud2o = UDim2.fromOffset
		local ud = UDim.new
		local max = math.max
		local new = Instance.new
		local TweenSize = new("Frame").TweenSize
		local ti = TweenInfo.new
		local delay = delay

		local function ripple(object, color)
			local circle = new('Frame')
			circle.BackgroundColor3 = color
			circle.BackgroundTransparency = 0.75
			circle.BorderSizePixel = 0
			circle.AnchorPoint = v2(0.5, 0.5)
			circle.Size = ud2o()
			circle.Position = ud2s(0.5, 0.5)
			circle.Parent = object
			local rounding = new('UICorner')
			rounding.CornerRadius = ud(1)
			rounding.Parent = circle

			local abssz = object.AbsoluteSize
			local size = max(abssz.X, abssz.Y) * 5/3

			TweenSize(circle, ud2o(size, size), "Out", "Quart", 0.4)
			service.TweenService:Create(circle, ti(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {BackgroundTransparency = 1}):Play()

			service.Debris:AddItem(circle, 0.4)
		end

		local function initGui(self,frame)
			local checkbox = frame or create({
				{1,"ImageButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="Checkbox",Position=UDim2.new(0,3,0,3),Size=UDim2.new(0,16,0,16),}},
				{2,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="ripples",Parent={1},Size=UDim2.new(1,0,1,0),}},
				{3,"Frame",{BackgroundColor3=SK(26),BorderSizePixel=0,Name="outline",Parent={1},Size=UDim2.new(0,16,0,16),}},
				{4,"Frame",{BackgroundColor3=SK(36),BorderSizePixel=0,Name="filler",Parent={3},Position=UDim2.new(0,1,0,1),Size=UDim2.new(0,14,0,14),}},
				{5,"Frame",{BackgroundColor3=Color3.new(0.90196084976196,0.90196084976196,0.90196084976196),BorderSizePixel=0,Name="top",Parent={4},Size=UDim2.new(0,16,0,0),}},
				{6,"Frame",{AnchorPoint=Vector2.new(0,1),BackgroundColor3=Color3.new(0.90196084976196,0.90196084976196,0.90196084976196),BorderSizePixel=0,Name="bottom",Parent={4},Position=UDim2.new(0,0,0,14),Size=UDim2.new(0,16,0,0),}},
				{7,"Frame",{BackgroundColor3=Color3.new(0.90196084976196,0.90196084976196,0.90196084976196),BorderSizePixel=0,Name="left",Parent={4},Size=UDim2.new(0,0,0,16),}},
				{8,"Frame",{AnchorPoint=Vector2.new(1,0),BackgroundColor3=Color3.new(0.90196084976196,0.90196084976196,0.90196084976196),BorderSizePixel=0,Name="right",Parent={4},Position=UDim2.new(0,14,0,0),Size=UDim2.new(0,0,0,16),}},
				{9,"Frame",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,ClipsDescendants=true,Name="checkmark",Parent={4},Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0,0,0,20),}},
				{10,"ImageLabel",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Image="rbxassetid://6234266378",Parent={9},Position=UDim2.new(0.5,0,0.5,0),ScaleType=3,Size=UDim2.new(0,15,0,11),}},
				{11,"ImageLabel",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://6401617475",ImageColor3=Color3.new(0.20784313976765,0.69803923368454,0.98431372642517),Name="checkmark2",Parent={4},Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0,12,0,12),Visible=false,}},
				{12,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://6425281788",ImageTransparency=0.20000000298023,Name="middle",Parent={4},ScaleType=2,Size=UDim2.new(1,0,1,0),TileSize=UDim2.new(0,2,0,2),Visible=false,}},
				{13,"UICorner",{CornerRadius=UDim.new(0,2),Parent={3},}},
			})
			local outline = checkbox.outline
			local filler = outline.filler
			local checkmark = filler.checkmark
			local ripples_container = checkbox.ripples

			local top, bottom, left, right = filler.top, filler.bottom, filler.left, filler.right

			self.Gui = checkbox
			self.GuiElems = {
				Top = top,
				Bottom = bottom,
				Left = left,
				Right = right,
				Outline = outline,
				Filler = filler,
				Checkmark = checkmark,
				Checkmark2 = filler.checkmark2,
				Middle = filler.middle
			}
	
			
			checkbox.MouseButton1Up:Connect(function()
				if self.IgnoreIf and self.IgnoreIf() then return end
				if Lib.CheckMouseInGui(checkbox) then
					if self.Style == 0 then
						ripple(ripples_container, self.Disabled and self.Colors.Disabled or self.Colors.Primary)
					end

					if not self.Disabled then
						self:SetState(not self.Toggled,true)
					else
						self:Paint()
					end

					self.OnInput:Fire()
				end
			end)


			self:Paint()
		end

		funcs.Collapse = function(self,anim)
			local guiElems = self.GuiElems
			if anim then
				TweenSize(guiElems.Top, ud2o(14, 14), "In", "Quart", 4/15, true)
				TweenSize(guiElems.Bottom, ud2o(14, 14), "In", "Quart", 4/15, true)
				TweenSize(guiElems.Left, ud2o(14, 14), "In", "Quart", 4/15, true)
				TweenSize(guiElems.Right, ud2o(14, 14), "In", "Quart", 4/15, true)
			else
				guiElems.Top.Size = ud2o(14, 14)
				guiElems.Bottom.Size = ud2o(14, 14)
				guiElems.Left.Size = ud2o(14, 14)
				guiElems.Right.Size = ud2o(14, 14)
			end
		end

		funcs.Expand = function(self,anim)
			local guiElems = self.GuiElems
			if anim then
				TweenSize(guiElems.Top, ud2o(14, 0), "InOut", "Quart", 4/15, true)
				TweenSize(guiElems.Bottom, ud2o(14, 0), "InOut", "Quart", 4/15, true)
				TweenSize(guiElems.Left, ud2o(0, 14), "InOut", "Quart", 4/15, true)
				TweenSize(guiElems.Right, ud2o(0, 14), "InOut", "Quart", 4/15, true)
			else
				guiElems.Top.Size = ud2o(14, 0)
				guiElems.Bottom.Size = ud2o(14, 0)
				guiElems.Left.Size = ud2o(0, 14)
				guiElems.Right.Size = ud2o(0, 14)
			end
		end

		funcs.Paint = function(self)
			local guiElems = self.GuiElems

			if self.Style == 0 then
				local color_base = self.Disabled and self.Colors.Disabled
				guiElems.Outline.BackgroundColor3 = color_base or (self.Toggled and self.Colors.Primary) or self.Colors.Secondary
				local walls_color = color_base or self.Colors.Primary
				guiElems.Top.BackgroundColor3 = walls_color
				guiElems.Bottom.BackgroundColor3 = walls_color
				guiElems.Left.BackgroundColor3 = walls_color
				guiElems.Right.BackgroundColor3 = walls_color
			else
				guiElems.Outline.BackgroundColor3 = self.Disabled and self.Colors.Disabled or self.Colors.Secondary
				guiElems.Filler.BackgroundColor3 = self.Disabled and self.Colors.DisabledBackground or self.Colors.Background
				guiElems.Checkmark2.ImageColor3 = self.Disabled and self.Colors.DisabledCheck or self.Colors.Primary
			end
		end

		funcs.SetState = function(self,val,anim)
			self.Toggled = val

			if self.OutlineColorTween then self.OutlineColorTween:Cancel() end
			local setStateTime = tick()
			self.LastSetStateTime = setStateTime

			if self.Toggled then
				if self.Style == 0 then
					if anim then
						self.OutlineColorTween = service.TweenService:Create(self.GuiElems.Outline, ti(4/15, Enum.EasingStyle.Circular, Enum.EasingDirection.Out), {BackgroundColor3 = self.Colors.Primary})
						self.OutlineColorTween:Play()
						task.delay(0.15, function()
							if setStateTime ~= self.LastSetStateTime then return end
							self:Paint()
							TweenSize(self.GuiElems.Checkmark, ud2o(14, 20), "Out", "Bounce", 2/15, true)
						end)
					else
						self.GuiElems.Outline.BackgroundColor3 = self.Colors.Primary
						self:Paint()
						self.GuiElems.Checkmark.Size = ud2o(14, 20)
					end
					self:Collapse(anim)
				else
					self:Paint()
					self.GuiElems.Checkmark2.Visible = true
					self.GuiElems.Middle.Visible = false
				end
			else
				if self.Style == 0 then
					if anim then
						self.OutlineColorTween = service.TweenService:Create(self.GuiElems.Outline, ti(4/15, Enum.EasingStyle.Circular, Enum.EasingDirection.In), {BackgroundColor3 = self.Colors.Secondary})
						self.OutlineColorTween:Play()
						task.delay(0.15, function()
							if setStateTime ~= self.LastSetStateTime then return end
							self:Paint()
							TweenSize(self.GuiElems.Checkmark, ud2o(0, 20), "Out", "Quad", 1/15, true)
						end)
					else
						self.GuiElems.Outline.BackgroundColor3 = self.Colors.Secondary
						self:Paint()
						self.GuiElems.Checkmark.Size = ud2o(0, 20)
					end
					self:Expand(anim)
				else
					self:Paint()
					self.GuiElems.Checkmark2.Visible = false
					self.GuiElems.Middle.Visible = self.Toggled == nil
				end
			end
		end

		local mt = {__index = funcs}

		local function new(style)
			local obj = setmetatable({
				Toggled = false,
				Disabled = false,
				OnInput = Lib.Signal.new(),
				Style = style or 0,
				Colors = {
					Background = c3(36,36,36),
					Primary = c3(49,176,230),
					Secondary = c3(25,25,25),
					Disabled = c3(64,64,64),
					DisabledBackground = c3(52,52,52),
					DisabledCheck = c3(80,80,80)
				}
			},mt)
			initGui(obj)
			return obj
		end

		local function fromFrame(frame)
			local obj = setmetatable({
				Toggled = false,
				Disabled = false,
				Colors = {
					Background = c3(36,36,36),
					Primary = c3(49,176,230),
					Secondary = c3(25,25,25),
					Disabled = c3(64,64,64),
					DisabledBackground = c3(52,52,52)
				}
			},mt)
			initGui(obj,frame)
			return obj
		end

		return {new = new, fromFrame}
	end)()

	Lib.BrickColorPicker = (function()
		local funcs = {}
		local paletteCount = 0
		local mouse = service.Players.LocalPlayer:GetMouse()
		local hexStartX = 4
		local hexSizeX = 27
		local hexTriangleStart = 1
		local hexTriangleSize = 8

		local bottomColors = {
			Color3.fromRGB(17,17,17),
			Color3.fromRGB(99,95,98),
			Color3.fromRGB(163,162,165),
			Color3.fromRGB(205,205,205),
			Color3.fromRGB(223,223,222),
			Color3.fromRGB(237,234,234),
			Color3.fromRGB(27,42,53),
			Color3.fromRGB(91,93,105),
			Color3.fromRGB(159,161,172),
			Color3.fromRGB(202,203,209),
			Color3.fromRGB(231,231,236),
			Color3.fromRGB(248,248,248)
		}

		local function isMouseInHexagon(hex, touchPos)
			local relativeX = touchPos.X - hex.AbsolutePosition.X
			local relativeY = touchPos.Y - hex.AbsolutePosition.Y
			if relativeX >= hexStartX and relativeX < hexStartX + hexSizeX then
				relativeX = relativeX - 4
				local relativeWidth = (13 - math.min(relativeX, 26 - relativeX)) / 13
				if relativeY >= hexTriangleStart + hexTriangleSize * relativeWidth and relativeY < hex.AbsoluteSize.Y - hexTriangleStart - hexTriangleSize * relativeWidth then
					return true
				end
			end
			return false
		end

		local function hexInput(self, hex, color)
			hex.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					if isMouseInHexagon(hex, input.Position) then
						self.OnSelect:Fire(color)
						self:Close()
					end
				end
			end)

			hex.InputChanged:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
					if isMouseInHexagon(hex, input.Position) then
						self.OnPreview:Fire(color)
					end
				end
			end)
		end

		local function createGui(self)
			local gui = create({
				{1,"ScreenGui",{Name="BrickColor",}},
				{2,"Frame",{Active=true,BackgroundColor3=SK(45),BorderColor3=SK(33),Parent={1},Position=UDim2.new(0.40000000596046,0,0.40000000596046,0),Size=UDim2.new(0,337,0,380),}},
				{3,"TextButton",{BackgroundColor3=SK(60),BorderColor3=SK(55),BorderSizePixel=0,Font=3,Name="MoreColors",Parent={2},Position=UDim2.new(0,5,1,-30),Size=UDim2.new(1,-10,0,25),Text="More Colors",TextColor3=Skin.Text,TextSize=14,}},
				{4,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Image="rbxassetid://1281023007",ImageColor3=Color3.new(0.33333334326744,0.33333334326744,0.49803924560547),Name="Hex",Parent={2},Size=UDim2.new(0,35,0,35),Visible=false,}},
			})
			local colorFrame = gui.Frame
			local hex = colorFrame.Hex

			for row = 1,13 do
				local columns = math.min(row,14-row)+6
				for column = 1,columns do
					local nextColor = BrickColor.palette(paletteCount).Color
					local newHex = hex:Clone()
					newHex.Position = UDim2.new(0, (column-1)*25-(columns-7)*13+3*26 + 1, 0, (row-1)*23 + 4)
					newHex.ImageColor3 = nextColor
					newHex.Visible = true
					hexInput(self,newHex,nextColor)
					newHex.Parent = colorFrame
					paletteCount = paletteCount + 1
				end
			end

			for column = 1,12 do
				local nextColor = bottomColors[column]
				local newHex = hex:Clone()
				newHex.Position = UDim2.new(0, (column-1)*25-(12-7)*13+3*26 + 3, 0, 308)
				newHex.ImageColor3 = nextColor
				newHex.Visible = true
				hexInput(self,newHex,nextColor)
				newHex.Parent = colorFrame
				paletteCount = paletteCount + 1
			end

			colorFrame.MoreColors.MouseButton1Click:Connect(function()
				self.OnMoreColors:Fire()
				self:Close()
			end)

			self.Gui = gui
		end

		funcs.SetMoreColorsVisible = function(self,vis)
			local colorFrame = self.Gui.Frame
			colorFrame.Size = UDim2.new(0,337,0,380 - (not vis and 33 or 0))
			colorFrame.MoreColors.Visible = vis
		end

		funcs.Show = function(self,x,y,prevColor)
			self.PrevColor = prevColor or self.PrevColor

			local reverseY = false

			local x,y = x or mouse.X, y or mouse.Y
			local maxX,maxY = mouse.ViewSizeX,mouse.ViewSizeY
			Lib.ShowGui(self.Gui)
			local sizeX,sizeY = self.Gui.Frame.AbsoluteSize.X,self.Gui.Frame.AbsoluteSize.Y

			if x + sizeX > maxX then x = self.ReverseX and x - sizeX or maxX - sizeX end
			if y + sizeY > maxY then reverseY = true end

			local closable = false
			if self.CloseEvent then self.CloseEvent:Disconnect() end

			self.CloseEvent = Resources.Connect(service.UserInputService.InputBegan, function(input)
				if not closable or (input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch) then
					return
				end

				if not Lib.CheckMouseInGui(self.Gui.Frame) then
					self.CloseEvent:Disconnect()
					self:Close()
				end
			end)


			if reverseY then
				local newY = y - sizeY - (self.ReverseYOffset or 0)
				y = newY >= 0 and newY or 0
			end

			self.Gui.Frame.Position = UDim2.new(0,x,0,y)

			Lib.FastWait()
			closable = true
		end

		funcs.Close = function(self)
			self.Gui.Parent = nil
			self.OnCancel:Fire()
		end

		local mt = {__index = funcs}

		local function new()
			local obj = setmetatable({
				OnPreview = Lib.Signal.new(),
				OnSelect = Lib.Signal.new(),
				OnCancel = Lib.Signal.new(),
				OnMoreColors = Lib.Signal.new(),
				PrevColor = Color3.new(0,0,0)
			}, mt)
			createGui(obj)
			return obj
		end

		return {new = new}
	end)()

	Lib.ColorPicker = (function()
		local funcs = {}

		local function new()
			local newMt = setmetatable({},{})

			newMt.OnSelect = Lib.Signal.new()
			newMt.OnCancel = Lib.Signal.new()
			newMt.OnPreview = Lib.Signal.new()

			local guiContents = create({
				{1,"Frame",{BackgroundColor3=SK(45),BorderSizePixel=0,ClipsDescendants=true,Name="Content",Position=UDim2.new(0,0,0,20),Size=UDim2.new(1,0,1,-20),}},
				{2,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="BasicColors",Parent={1},Position=UDim2.new(0,5,0,5),Size=UDim2.new(0,180,0,200),}},
				{3,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={2},Position=UDim2.new(0,0,0,-5),Size=UDim2.new(1,0,0,26),Text="Basic Colors",TextColor3=Skin.Text,TextSize=14,TextXAlignment=0,}},
				{4,"Frame",{BackgroundColor3=SK(38),BorderColor3=SK(32),Name="Blue",Parent={1},Position=UDim2.new(1,-63,0,255),Size=UDim2.new(0,52,0,16),}},
				{5,"TextBox",{BackgroundColor3=SK(64),BackgroundTransparency=1,BorderColor3=SK(96),Font=3,Name="Input",Parent={4},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,50,0,16),Text="0",TextColor3=Skin.Text,TextSize=14,TextXAlignment=0,}},
				{6,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={5},Position=UDim2.new(1,-16,0,0),Size=UDim2.new(0,16,1,0),}},
				{7,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Up",Parent={6},Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{8,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={7},Size=UDim2.new(0,16,0,8),}},
				{9,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={8},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,1),}},
				{10,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={8},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{11,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={8},Position=UDim2.new(0,6,0,5),Size=UDim2.new(0,5,0,1),}},
				{12,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Down",Parent={6},Position=UDim2.new(0,0,0,8),Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{13,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={12},Size=UDim2.new(0,16,0,8),}},
				{14,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={13},Position=UDim2.new(0,8,0,5),Size=UDim2.new(0,1,0,1),}},
				{15,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={13},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{16,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={13},Position=UDim2.new(0,6,0,3),Size=UDim2.new(0,5,0,1),}},
				{17,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={4},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Blue:",TextColor3=Skin.Text,TextSize=14,TextXAlignment=1,}},
				{18,"Frame",{BackgroundColor3=SK(55),BorderSizePixel=0,ClipsDescendants=true,Name="ColorSpaceFrame",Parent={1},Position=UDim2.new(1,-261,0,4),Size=UDim2.new(0,222,0,202),}},
				{19,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BorderColor3=SK(96),BorderSizePixel=0,Image="rbxassetid://1072518406",Name="ColorSpace",Parent={18},Position=UDim2.new(0,1,0,1),Size=UDim2.new(0,220,0,200),}},
				{20,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="Scope",Parent={19},Position=UDim2.new(0,210,0,190),Size=UDim2.new(0,20,0,20),}},
				{21,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Name="Line",Parent={20},Position=UDim2.new(0,9,0,0),Size=UDim2.new(0,2,0,20),}},
				{22,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Name="Line",Parent={20},Position=UDim2.new(0,0,0,9),Size=UDim2.new(0,20,0,2),}},
				{23,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="CustomColors",Parent={1},Position=UDim2.new(0,5,0,210),Size=UDim2.new(0,180,0,90),}},
				{24,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={23},Size=UDim2.new(1,0,0,20),Text="Custom Colors (RC = Set)",TextColor3=Skin.Text,TextSize=14,TextXAlignment=0,}},
				{25,"Frame",{BackgroundColor3=SK(38),BorderColor3=SK(32),Name="Green",Parent={1},Position=UDim2.new(1,-63,0,233),Size=UDim2.new(0,52,0,16),}},
				{26,"TextBox",{BackgroundColor3=SK(64),BackgroundTransparency=1,BorderColor3=SK(96),Font=3,Name="Input",Parent={25},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,50,0,16),Text="0",TextColor3=Skin.Text,TextSize=14,TextXAlignment=0,}},
				{27,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={26},Position=UDim2.new(1,-16,0,0),Size=UDim2.new(0,16,1,0),}},
				{28,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Up",Parent={27},Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{29,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={28},Size=UDim2.new(0,16,0,8),}},
				{30,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={29},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,1),}},
				{31,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={29},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{32,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={29},Position=UDim2.new(0,6,0,5),Size=UDim2.new(0,5,0,1),}},
				{33,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Down",Parent={27},Position=UDim2.new(0,0,0,8),Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{34,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={33},Size=UDim2.new(0,16,0,8),}},
				{35,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={34},Position=UDim2.new(0,8,0,5),Size=UDim2.new(0,1,0,1),}},
				{36,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={34},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{37,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={34},Position=UDim2.new(0,6,0,3),Size=UDim2.new(0,5,0,1),}},
				{38,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={25},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Green:",TextColor3=Skin.Text,TextSize=14,TextXAlignment=1,}},
				{39,"Frame",{BackgroundColor3=SK(38),BorderColor3=SK(32),Name="Hue",Parent={1},Position=UDim2.new(1,-180,0,211),Size=UDim2.new(0,52,0,16),}},
				{40,"TextBox",{BackgroundColor3=SK(64),BackgroundTransparency=1,BorderColor3=SK(96),Font=3,Name="Input",Parent={39},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,50,0,16),Text="0",TextColor3=Skin.Text,TextSize=14,TextXAlignment=0,}},
				{41,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={40},Position=UDim2.new(1,-16,0,0),Size=UDim2.new(0,16,1,0),}},
				{42,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Up",Parent={41},Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{43,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={42},Size=UDim2.new(0,16,0,8),}},
				{44,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={43},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,1),}},
				{45,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={43},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{46,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={43},Position=UDim2.new(0,6,0,5),Size=UDim2.new(0,5,0,1),}},
				{47,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Down",Parent={41},Position=UDim2.new(0,0,0,8),Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{48,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={47},Size=UDim2.new(0,16,0,8),}},
				{49,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={48},Position=UDim2.new(0,8,0,5),Size=UDim2.new(0,1,0,1),}},
				{50,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={48},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{51,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={48},Position=UDim2.new(0,6,0,3),Size=UDim2.new(0,5,0,1),}},
				{52,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={39},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Hue:",TextColor3=Skin.Text,TextSize=14,TextXAlignment=1,}},
				{53,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderColor3=SK(55),Name="Preview",Parent={1},Position=UDim2.new(1,-260,0,211),Size=UDim2.new(0,35,1,-245),}},
				{54,"Frame",{BackgroundColor3=SK(38),BorderColor3=SK(32),Name="Red",Parent={1},Position=UDim2.new(1,-63,0,211),Size=UDim2.new(0,52,0,16),}},
				{55,"TextBox",{BackgroundColor3=SK(64),BackgroundTransparency=1,BorderColor3=SK(96),Font=3,Name="Input",Parent={54},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,50,0,16),Text="0",TextColor3=Skin.Text,TextSize=14,TextXAlignment=0,}},
				{56,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={55},Position=UDim2.new(1,-16,0,0),Size=UDim2.new(0,16,1,0),}},
				{57,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Up",Parent={56},Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{58,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={57},Size=UDim2.new(0,16,0,8),}},
				{59,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={58},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,1),}},
				{60,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={58},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{61,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={58},Position=UDim2.new(0,6,0,5),Size=UDim2.new(0,5,0,1),}},
				{62,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Down",Parent={56},Position=UDim2.new(0,0,0,8),Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{63,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={62},Size=UDim2.new(0,16,0,8),}},
				{64,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={63},Position=UDim2.new(0,8,0,5),Size=UDim2.new(0,1,0,1),}},
				{65,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={63},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{66,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={63},Position=UDim2.new(0,6,0,3),Size=UDim2.new(0,5,0,1),}},
				{67,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={54},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Red:",TextColor3=Skin.Text,TextSize=14,TextXAlignment=1,}},
				{68,"Frame",{BackgroundColor3=SK(38),BorderColor3=SK(32),Name="Sat",Parent={1},Position=UDim2.new(1,-180,0,233),Size=UDim2.new(0,52,0,16),}},
				{69,"TextBox",{BackgroundColor3=SK(64),BackgroundTransparency=1,BorderColor3=SK(96),Font=3,Name="Input",Parent={68},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,50,0,16),Text="0",TextColor3=Skin.Text,TextSize=14,TextXAlignment=0,}},
				{70,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={69},Position=UDim2.new(1,-16,0,0),Size=UDim2.new(0,16,1,0),}},
				{71,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Up",Parent={70},Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{72,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={71},Size=UDim2.new(0,16,0,8),}},
				{73,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={72},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,1),}},
				{74,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={72},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{75,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={72},Position=UDim2.new(0,6,0,5),Size=UDim2.new(0,5,0,1),}},
				{76,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Down",Parent={70},Position=UDim2.new(0,0,0,8),Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{77,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={76},Size=UDim2.new(0,16,0,8),}},
				{78,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={77},Position=UDim2.new(0,8,0,5),Size=UDim2.new(0,1,0,1),}},
				{79,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={77},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{80,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={77},Position=UDim2.new(0,6,0,3),Size=UDim2.new(0,5,0,1),}},
				{81,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={68},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Sat:",TextColor3=Skin.Text,TextSize=14,TextXAlignment=1,}},
				{82,"Frame",{BackgroundColor3=SK(38),BorderColor3=SK(32),Name="Val",Parent={1},Position=UDim2.new(1,-180,0,255),Size=UDim2.new(0,52,0,16),}},
				{83,"TextBox",{BackgroundColor3=SK(64),BackgroundTransparency=1,BorderColor3=SK(96),Font=3,Name="Input",Parent={82},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,50,0,16),Text="255",TextColor3=Skin.Text,TextSize=14,TextXAlignment=0,}},
				{84,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={83},Position=UDim2.new(1,-16,0,0),Size=UDim2.new(0,16,1,0),}},
				{85,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Up",Parent={84},Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{86,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={85},Size=UDim2.new(0,16,0,8),}},
				{87,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={86},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,1),}},
				{88,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={86},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{89,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={86},Position=UDim2.new(0,6,0,5),Size=UDim2.new(0,5,0,1),}},
				{90,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Down",Parent={84},Position=UDim2.new(0,0,0,8),Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{91,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={90},Size=UDim2.new(0,16,0,8),}},
				{92,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={91},Position=UDim2.new(0,8,0,5),Size=UDim2.new(0,1,0,1),}},
				{93,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={91},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{94,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={91},Position=UDim2.new(0,6,0,3),Size=UDim2.new(0,5,0,1),}},
				{95,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={82},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Val:",TextColor3=Skin.Text,TextSize=14,TextXAlignment=1,}},
				{96,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(60),BorderColor3=SK(55),Font=3,Name="Cancel",Parent={1},Position=UDim2.new(1,-105,1,-28),Size=UDim2.new(0,100,0,25),Text="Cancelar",TextColor3=Skin.Text,TextSize=14,}},
				{97,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(60),BorderColor3=SK(55),Font=3,Name="Ok",Parent={1},Position=UDim2.new(1,-210,1,-28),Size=UDim2.new(0,100,0,25),Text="OK",TextColor3=Skin.Text,TextSize=14,}},
				{98,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BorderColor3=SK(55),Image="rbxassetid://1072518502",Name="ColorStrip",Parent={1},Position=UDim2.new(1,-30,0,5),Size=UDim2.new(0,13,0,200),}},
				{99,"Frame",{BackgroundColor3=SK(80),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={1},Position=UDim2.new(1,-16,0,1),Size=UDim2.new(0,5,0,208),}},
				{100,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={99},Position=UDim2.new(0,-2,0,-4),Size=UDim2.new(0,8,0,16),}},
				{101,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Parent={100},Position=UDim2.new(0,2,0,8),Size=UDim2.new(0,1,0,1),}},
				{102,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Parent={100},Position=UDim2.new(0,3,0,7),Size=UDim2.new(0,1,0,3),}},
				{103,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Parent={100},Position=UDim2.new(0,4,0,6),Size=UDim2.new(0,1,0,5),}},
				{104,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Parent={100},Position=UDim2.new(0,5,0,5),Size=UDim2.new(0,1,0,7),}},
				{105,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Parent={100},Position=UDim2.new(0,6,0,4),Size=UDim2.new(0,1,0,9),}},
			})
			local window = Lib.Window.new()
			window.Resizable = false
			window.Alignable = false
			window:SetTitle("Color Picker")
			window:Resize(450,330)
			for i,v in pairs(guiContents:GetChildren()) do
				v.Parent = window.GuiElems.Content
			end
			newMt.Window = window
			newMt.Gui = window.Gui
			local pickerGui = window.Gui.Main
			local pickerTopBar = pickerGui.TopBar
			local pickerFrame = pickerGui.Content
			local colorSpace = pickerFrame.ColorSpaceFrame.ColorSpace
			local colorStrip = pickerFrame.ColorStrip
			local previewFrame = pickerFrame.Preview
			local basicColorsFrame = pickerFrame.BasicColors
			local customColorsFrame = pickerFrame.CustomColors
			local okButton = pickerFrame.Ok
			local cancelButton = pickerFrame.Cancel
			local closeButton = pickerTopBar.Close

			local colorScope = colorSpace.Scope
			local colorArrow = pickerFrame.ArrowFrame.Arrow

			local hueInput = pickerFrame.Hue.Input
			local satInput = pickerFrame.Sat.Input
			local valInput = pickerFrame.Val.Input

			local redInput = pickerFrame.Red.Input
			local greenInput = pickerFrame.Green.Input
			local blueInput = pickerFrame.Blue.Input

			local user = service.UserInputService
			local mouse = service.Players.LocalPlayer:GetMouse()

			local hue,sat,val = 0,0,1
			local red,green,blue = 1,1,1
			local chosenColor = Color3.new(0,0,0)

			local basicColors = {Color3.new(0,0,0),Color3.new(0.66666668653488,0,0),Color3.new(0,0.33333334326744,0),Color3.new(0.66666668653488,0.33333334326744,0),Color3.new(0,0.66666668653488,0),Color3.new(0.66666668653488,0.66666668653488,0),Color3.new(0,1,0),Color3.new(0.66666668653488,1,0),Color3.new(0,0,0.49803924560547),Color3.new(0.66666668653488,0,0.49803924560547),Color3.new(0,0.33333334326744,0.49803924560547),Color3.new(0.66666668653488,0.33333334326744,0.49803924560547),Color3.new(0,0.66666668653488,0.49803924560547),Color3.new(0.66666668653488,0.66666668653488,0.49803924560547),Color3.new(0,1,0.49803924560547),Color3.new(0.66666668653488,1,0.49803924560547),Color3.new(0,0,1),Color3.new(0.66666668653488,0,1),Color3.new(0,0.33333334326744,1),Color3.new(0.66666668653488,0.33333334326744,1),Color3.new(0,0.66666668653488,1),Color3.new(0.66666668653488,0.66666668653488,1),Color3.new(0,1,1),Color3.new(0.66666668653488,1,1),Color3.new(0.33333334326744,0,0),Color3.new(1,0,0),Color3.new(0.33333334326744,0.33333334326744,0),Color3.new(1,0.33333334326744,0),Color3.new(0.33333334326744,0.66666668653488,0),Color3.new(1,0.66666668653488,0),Color3.new(0.33333334326744,1,0),Color3.new(1,1,0),Color3.new(0.33333334326744,0,0.49803924560547),Color3.new(1,0,0.49803924560547),Color3.new(0.33333334326744,0.33333334326744,0.49803924560547),Color3.new(1,0.33333334326744,0.49803924560547),Color3.new(0.33333334326744,0.66666668653488,0.49803924560547),Color3.new(1,0.66666668653488,0.49803924560547),Color3.new(0.33333334326744,1,0.49803924560547),Color3.new(1,1,0.49803924560547),Color3.new(0.33333334326744,0,1),Color3.new(1,0,1),Color3.new(0.33333334326744,0.33333334326744,1),Color3.new(1,0.33333334326744,1),Color3.new(0.33333334326744,0.66666668653488,1),Color3.new(1,0.66666668653488,1),Color3.new(0.33333334326744,1,1),Color3.new(1,1,1)}
			local customColors = {}

			local function updateColor(noupdate)
				local relativeX, relativeY, relativeStripY = 219 - hue * 219, 199 - sat * 199, 199 - val * 199
				local hsvColor = Color3.fromHSV(hue, sat, val)

				if noupdate == 2 or not noupdate then
					hueInput.Text = tostring(math.ceil(359 * hue))
					satInput.Text = tostring(math.ceil(255 * sat))
					valInput.Text = tostring(math.floor(255 * val))
				end
				if noupdate == 1 or not noupdate then
					redInput.Text = tostring(math.floor(255 * red))
					greenInput.Text = tostring(math.floor(255 * green))
					blueInput.Text = tostring(math.floor(255 * blue))
				end

				chosenColor = Color3.new(red, green, blue)
				colorScope.Position = UDim2.new(0, (relativeX - 9), 0, (relativeY - 9))
				colorStrip.ImageColor3 = Color3.fromHSV(hue, sat, 1)
				colorArrow.Position = UDim2.new(0, -2, 0, (relativeStripY - 4))
				previewFrame.BackgroundColor3 = chosenColor

				newMt.Color = chosenColor
				newMt.OnPreview:Fire(chosenColor)
			end

			local function handleInputBegan(input, updateFunc)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					while user:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
						updateFunc()task.wait()
					end
				end
			end

			local function colorSpaceInput()
				local relativeX = mouse.X - colorSpace.AbsolutePosition.X
				local relativeY = mouse.Y - colorSpace.AbsolutePosition.Y

				if relativeX < 0 then relativeX = 0 elseif relativeX > 219 then relativeX = 219 end
				if relativeY < 0 then relativeY = 0 elseif relativeY > 199 then relativeY = 199 end

				hue = (219 - relativeX) / 219
				sat = (199 - relativeY) / 199

				local hsvColor = Color3.fromHSV(hue, sat, val)
				red, green, blue = hsvColor.R, hsvColor.G, hsvColor.B
				updateColor()
			end

			local function colorStripInput()
				local relativeY = mouse.Y - colorStrip.AbsolutePosition.Y

				if relativeY < 0 then relativeY = 0 elseif relativeY > 199 then relativeY = 199 end	

				val = (199 - relativeY) / 199

				local hsvColor = Color3.fromHSV(hue, sat, val)
				red, green, blue = hsvColor.R, hsvColor.G, hsvColor.B
				updateColor()
			end

			colorSpace.InputBegan:Connect(function(input) handleInputBegan(input, colorSpaceInput) end)
			colorStrip.InputBegan:Connect(function(input) handleInputBegan(input, colorStripInput) end)

			local function hookButtons(frame, func)
				frame.ArrowFrame.Up.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						local releaseEvent, runEvent
						local startTime = tick()
						local pressing = true
						local startNum = tonumber(frame.Text)

						if not startNum then return end

						releaseEvent = user.InputEnded:Connect(function(endInput)
							if endInput.UserInputType == Enum.UserInputType.MouseButton1 or endInput.UserInputType == Enum.UserInputType.Touch then
								releaseEvent:Disconnect()
								pressing = false
							end
						end)

						startNum = startNum + 1
						func(startNum)
						while pressing do
							if tick() - startTime > 0.3 then
								startNum = startNum + 1
								func(startNum)
								startTime = tick()
							end
							task.wait(0.1)
						end
					end
				end)

				frame.ArrowFrame.Down.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						local releaseEvent, runEvent
						local startTime = tick()
						local pressing = true
						local startNum = tonumber(frame.Text)

						if not startNum then return end

						releaseEvent = user.InputEnded:Connect(function(endInput)
							if endInput.UserInputType == Enum.UserInputType.MouseButton1 or endInput.UserInputType == Enum.UserInputType.Touch then
								releaseEvent:Disconnect()
								pressing = false
							end
						end)

						startNum = startNum - 1
						func(startNum)
						while pressing do
							if tick() - startTime > 0.3 then
								startNum = startNum - 1
								func(startNum)
								startTime = tick()
							end
							task.wait(0.1)
						end
					end
				end)
			end


			local function updateHue(str)
				local num = tonumber(str)
				if num then
					hue = math.clamp(math.floor(num),0,359)/359
					local hsvColor = Color3.fromHSV(hue,sat,val)
					red,green,blue = hsvColor.r,hsvColor.g,hsvColor.b

					hueInput.Text = tostring(hue*359)
					updateColor(1)
				end
			end
			hueInput.FocusLost:Connect(function() updateHue(hueInput.Text) end) hookButtons(hueInput, hueInput)

			local function updateSat(str)
				local num = tonumber(str)
				if num then
					sat = math.clamp(math.floor(num),0,255)/255
					local hsvColor = Color3.fromHSV(hue,sat,val)
					red,green,blue = hsvColor.r,hsvColor.g,hsvColor.b
					satInput.Text = tostring(sat*255)
					updateColor(1)
				end
			end
			satInput.FocusLost:Connect(function() updateSat(satInput.Text) end) hookButtons(satInput,updateSat)

			local function updateVal(str)
				local num = tonumber(str)
				if num then
					val = math.clamp(math.floor(num),0,255)/255
					local hsvColor = Color3.fromHSV(hue,sat,val)
					red,green,blue = hsvColor.r,hsvColor.g,hsvColor.b
					valInput.Text = tostring(val*255)
					updateColor(1)
				end
			end
			valInput.FocusLost:Connect(function() updateVal(valInput.Text) end) hookButtons(valInput,updateVal)

			local function updateRed(str)
				local num = tonumber(str)
				if num then
					red = math.clamp(math.floor(num),0,255)/255
					local newColor = Color3.new(red,green,blue)
					hue,sat,val = Color3.toHSV(newColor)
					redInput.Text = tostring(red*255)
					updateColor(2)
				end
			end
			redInput.FocusLost:Connect(function() updateRed(redInput.Text) end) hookButtons(redInput,updateRed)

			local function updateGreen(str)
				local num = tonumber(str)
				if num then
					green = math.clamp(math.floor(num),0,255)/255
					local newColor = Color3.new(red,green,blue)
					hue,sat,val = Color3.toHSV(newColor)
					greenInput.Text = tostring(green*255)
					updateColor(2)
				end
			end
			greenInput.FocusLost:Connect(function() updateGreen(greenInput.Text) end) hookButtons(greenInput,updateGreen)

			local function updateBlue(str)
				local num = tonumber(str)
				if num then
					blue = math.clamp(math.floor(num),0,255)/255
					local newColor = Color3.new(red,green,blue)
					hue,sat,val = Color3.toHSV(newColor)
					blueInput.Text = tostring(blue*255)
					updateColor(2)
				end
			end
			blueInput.FocusLost:Connect(function() updateBlue(blueInput.Text) end) hookButtons(blueInput,updateBlue)

			local colorChoice = Instance.new("TextButton")
			colorChoice.Name = "Choice"
			colorChoice.Size = UDim2.new(0,25,0,18)
			colorChoice.BorderColor3 = SK(55)
			colorChoice.Text = ""
			colorChoice.AutoButtonColor = false

			local row = 0
			local column = 0
			for i,v in pairs(basicColors) do
				local newColor = colorChoice:Clone()
				newColor.BackgroundColor3 = v
				newColor.Position = UDim2.new(0,1 + 30*column,0,21 + 23*row)

				newColor.MouseButton1Click:Connect(function()
					red,green,blue = v.r,v.g,v.b
					local newColor = Color3.new(red,green,blue)
					hue,sat,val = Color3.toHSV(newColor)
					updateColor()
				end)

				newColor.Parent = basicColorsFrame
				column = column + 1
				if column == 6 then row = row + 1 column = 0 end
			end

			row = 0
			column = 0
			for i = 1,12 do
				local color = customColors[i] or Color3.new(0,0,0)
				local newColor = colorChoice:Clone()
				newColor.BackgroundColor3 = color
				newColor.Position = UDim2.new(0,1 + 30*column,0,20 + 23*row)

				newColor.MouseButton1Click:Connect(function()
					local curColor = customColors[i] or Color3.new(0,0,0)
					red,green,blue = curColor.r,curColor.g,curColor.b
					hue,sat,val = Color3.toHSV(curColor)
					updateColor()
				end)

				newColor.MouseButton2Click:Connect(function()
					customColors[i] = chosenColor
					newColor.BackgroundColor3 = chosenColor
				end)

				newColor.Parent = customColorsFrame
				column = column + 1
				if column == 6 then row = row + 1 column = 0 end
			end

			okButton.MouseButton1Click:Connect(function() newMt.OnSelect:Fire(chosenColor) window:Close() end)
			okButton.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then okButton.BackgroundTransparency = 0.4 end end)
			okButton.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then okButton.BackgroundTransparency = 0 end end)


			cancelButton.MouseButton1Click:Connect(function() newMt.OnCancel:Fire() window:Close() end)
			cancelButton.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then cancelButton.BackgroundTransparency = 0.4 end end)
			cancelButton.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then cancelButton.BackgroundTransparency = 0 end end)

			updateColor()

			newMt.SetColor = function(self,color)
				red,green,blue = color.r,color.g,color.b
				hue,sat,val = Color3.toHSV(color)
				updateColor()
			end

			newMt.Show = function(self)
				self.Window:Show()
			end

			return newMt
		end

		return {new = new}
	end)()

	Lib.NumberSequenceEditor = (function()
		local function new()
			local newMt = setmetatable({},{})
			newMt.OnSelect = Lib.Signal.new()
			newMt.OnCancel = Lib.Signal.new()
			newMt.OnPreview = Lib.Signal.new()

			local guiContents = create({
				{1,"Frame",{BackgroundColor3=SK(45),BorderSizePixel=0,ClipsDescendants=true,Name="Content",Position=UDim2.new(0,0,0,20),Size=UDim2.new(1,0,1,-20),}},
				{2,"Frame",{BackgroundColor3=SK(38),BorderColor3=SK(32),Name="Time",Parent={1},Position=UDim2.new(0,40,0,210),Size=UDim2.new(0,60,0,20),}},
				{3,"TextBox",{BackgroundColor3=SK(64),BackgroundTransparency=1,BorderColor3=SK(96),ClipsDescendants=true,Font=3,Name="Input",Parent={2},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,58,0,20),Text="0",TextColor3=Skin.Text,TextSize=14,TextXAlignment=0,}},
				{4,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={2},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Time",TextColor3=Skin.Text,TextSize=14,TextXAlignment=1,}},
				{5,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(60),BorderColor3=SK(55),Font=3,Name="Close",Parent={1},Position=UDim2.new(1,-90,0,210),Size=UDim2.new(0,80,0,20),Text="Close",TextColor3=Skin.Text,TextSize=14,}},
				{6,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(60),BorderColor3=SK(55),Font=3,Name="Reset",Parent={1},Position=UDim2.new(1,-180,0,210),Size=UDim2.new(0,80,0,20),Text="Reset",TextColor3=Skin.Text,TextSize=14,}},
				{7,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(60),BorderColor3=SK(55),Font=3,Name="Delete",Parent={1},Position=UDim2.new(0,380,0,210),Size=UDim2.new(0,80,0,20),Text="Delete",TextColor3=Skin.Text,TextSize=14,}},
				{8,"Frame",{BackgroundColor3=SK(45),BorderColor3=SK(55),Name="NumberLineOutlines",Parent={1},Position=UDim2.new(0,10,0,20),Size=UDim2.new(1,-20,0,170),}},
				{9,"Frame",{BackgroundColor3=SK(64),BackgroundTransparency=1,BorderColor3=SK(96),Name="NumberLine",Parent={1},Position=UDim2.new(0,10,0,20),Size=UDim2.new(1,-20,0,170),}},
				{10,"Frame",{BackgroundColor3=SK(38),BorderColor3=SK(32),Name="Value",Parent={1},Position=UDim2.new(0,170,0,210),Size=UDim2.new(0,60,0,20),}},
				{11,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={10},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Value",TextColor3=Skin.Text,TextSize=14,TextXAlignment=1,}},
				{12,"TextBox",{BackgroundColor3=SK(64),BackgroundTransparency=1,BorderColor3=SK(96),ClipsDescendants=true,Font=3,Name="Input",Parent={10},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,58,0,20),Text="0",TextColor3=Skin.Text,TextSize=14,TextXAlignment=0,}},
				{13,"Frame",{BackgroundColor3=SK(38),BorderColor3=SK(32),Name="Envelope",Parent={1},Position=UDim2.new(0,300,0,210),Size=UDim2.new(0,60,0,20),}},
				{14,"TextBox",{BackgroundColor3=SK(64),BackgroundTransparency=1,BorderColor3=SK(96),ClipsDescendants=true,Font=3,Name="Input",Parent={13},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,58,0,20),Text="0",TextColor3=Skin.Text,TextSize=14,TextXAlignment=0,}},
				{15,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={13},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Envelope",TextColor3=Skin.Text,TextSize=14,TextXAlignment=1,}},
			})
			local window = Lib.Window.new()
			window.Resizable = false
			window:Resize(680,265)
			window:SetTitle("NumberSequence Editor")
			newMt.Window = window
			newMt.Gui = window.Gui
			for i,v in pairs(guiContents:GetChildren()) do
				v.Parent = window.GuiElems.Content
			end
			local gui = window.Gui
			local pickerGui = gui.Main
			local pickerTopBar = pickerGui.TopBar
			local pickerFrame = pickerGui.Content
			local numberLine = pickerFrame.NumberLine
			local numberLineOutlines = pickerFrame.NumberLineOutlines
			local timeBox = pickerFrame.Time.Input
			local valueBox = pickerFrame.Value.Input
			local envelopeBox = pickerFrame.Envelope.Input
			local deleteButton = pickerFrame.Delete
			local resetButton = pickerFrame.Reset
			local closeButton = pickerFrame.Close
			local topClose = pickerTopBar.Close

			local points = {{1,0,3},{8,0.05,1},{5,0.6,2},{4,0.7,4},{6,1,4}}
			local lines = {}
			local eLines = {}
			local beginPoint = points[1]
			local endPoint = points[#points]
			local currentlySelected = nil
			local currentPoint = nil
			local resetSequence = nil

			local user = service.UserInputService
			local mouse = service.Players.LocalPlayer:GetMouse()

			for i = 2,10 do
				local newLine = Instance.new("Frame")
				newLine.BackgroundTransparency = 0.5
				newLine.BackgroundColor3 = Color3.new(96/255,96/255,96/255)
				newLine.BorderSizePixel = 0
				newLine.Size = UDim2.new(0,1,1,0)
				newLine.Position = UDim2.new((i-1)/(11-1),0,0,0)
				newLine.Parent = numberLineOutlines
			end

			for i = 2,4 do
				local newLine = Instance.new("Frame")
				newLine.BackgroundTransparency = 0.5
				newLine.BackgroundColor3 = Color3.new(96/255,96/255,96/255)
				newLine.BorderSizePixel = 0
				newLine.Size = UDim2.new(1,0,0,1)
				newLine.Position = UDim2.new(0,0,(i-1)/(5-1),0)
				newLine.Parent = numberLineOutlines
			end

			local lineTemp = Instance.new("Frame")
			lineTemp.BackgroundColor3 = Color3.new(0,0,0)
			lineTemp.BorderSizePixel = 0
			lineTemp.Size = UDim2.new(0,1,0,1)

			local sequenceLine = Instance.new("Frame")
			sequenceLine.BackgroundColor3 = Color3.new(0,0,0)
			sequenceLine.BorderSizePixel = 0
			sequenceLine.Size = UDim2.new(0,1,0,0)

			for i = 1,numberLine.AbsoluteSize.X do
				local line = sequenceLine:Clone()
				eLines[i] = line
				line.Name = "E"..tostring(i)
				line.BackgroundTransparency = 0.5
				line.BackgroundColor3 = Color3.new(199/255,44/255,28/255)
				line.Position = UDim2.new(0,i-1,0,0)
				line.Parent = numberLine
			end

			for i = 1,numberLine.AbsoluteSize.X do
				local line = sequenceLine:Clone()
				lines[i] = line
				line.Name = tostring(i)
				line.Position = UDim2.new(0,i-1,0,0)
				line.Parent = numberLine
			end

			local envelopeDrag = Instance.new("Frame")
			envelopeDrag.BackgroundTransparency = 1
			envelopeDrag.BackgroundColor3 = Color3.new(0,0,0)
			envelopeDrag.BorderSizePixel = 0
			envelopeDrag.Size = UDim2.new(0,7,0,20)
			envelopeDrag.Visible = false
			envelopeDrag.ZIndex = 2
			local envelopeDragLine = Instance.new("Frame",envelopeDrag)
			envelopeDragLine.Name = "Line"
			envelopeDragLine.BackgroundColor3 = Color3.new(0,0,0)
			envelopeDragLine.BorderSizePixel = 0
			envelopeDragLine.Position = UDim2.new(0,3,0,0)
			envelopeDragLine.Size = UDim2.new(0,1,0,20)
			envelopeDragLine.ZIndex = 2

			local envelopeDragTop,envelopeDragBottom = envelopeDrag:Clone(),envelopeDrag:Clone()
			envelopeDragTop.Parent = numberLine
			envelopeDragBottom.Parent = numberLine

			local function buildSequence()
				local newPoints = {}
				for i,v in pairs(points) do
					table.insert(newPoints,NumberSequenceKeypoint.new(v[2],v[1],v[3]))
				end
				newMt.Sequence = NumberSequence.new(newPoints)
				newMt.OnSelect:Fire(newMt.Sequence)
			end

			local function round(num,places)
				local multi = 10^places
				return math.floor(num*multi + 0.5)/multi
			end

			local function updateInputs(point)
				if point then
					currentPoint = point
					local rawT,rawV,rawE = point[2],point[1],point[3]
					timeBox.Text = round(rawT,(rawT < 0.01 and 5) or (rawT < 0.1 and 4) or 3)
					valueBox.Text = round(rawV,(rawV < 0.01 and 5) or (rawV < 0.1 and 4) or (rawV < 1 and 3) or 2)
					envelopeBox.Text = round(rawE,(rawE < 0.01 and 5) or (rawE < 0.1 and 4) or (rawV < 1 and 3) or 2)

					local envelopeDistance = numberLine.AbsoluteSize.Y*(point[3]/10)
					envelopeDragTop.Position = UDim2.new(0,point[4].Position.X.Offset-1,0,point[4].Position.Y.Offset-envelopeDistance-17)
					envelopeDragTop.Visible = true
					envelopeDragBottom.Position = UDim2.new(0,point[4].Position.X.Offset-1,0,point[4].Position.Y.Offset+envelopeDistance+2)
					envelopeDragBottom.Visible = true
				end
			end

			envelopeDragTop.InputBegan:Connect(function(input)
				if (input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch) or not currentPoint or Lib.CheckMouseInGui(currentPoint[4].Select) then return end

				local mouseEvent, releaseEvent
				local maxSize = numberLine.AbsoluteSize.Y
				local mouseDelta = math.abs(envelopeDragTop.AbsolutePosition.Y - mouse.Y)

				envelopeDragTop.Line.Position = UDim2.new(0, 2, 0, 0)
				envelopeDragTop.Line.Size = UDim2.new(0, 3, 0, 20)

				releaseEvent = user.InputEnded:Connect(function(input)
					if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
					mouseEvent:Disconnect()
					releaseEvent:Disconnect()
					envelopeDragTop.Line.Position = UDim2.new(0, 3, 0, 0)
					envelopeDragTop.Line.Size = UDim2.new(0, 1, 0, 20)
				end)

				mouseEvent = user.InputChanged:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						local topDiff = (currentPoint[4].AbsolutePosition.Y + 2) - (mouse.Y - mouseDelta) - 19
						local newEnvelope = 10 * (math.max(topDiff, 0) / maxSize)
						local maxEnvelope = math.min(currentPoint[1], 10 - currentPoint[1])
						currentPoint[3] = math.min(newEnvelope, maxEnvelope)
						newMt:Redraw()
						buildSequence()
						updateInputs(currentPoint)
					end
				end)
			end)

			envelopeDragBottom.InputBegan:Connect(function(input)
				if (input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch) or not currentPoint or Lib.CheckMouseInGui(currentPoint[4].Select) then return end

				local mouseEvent, releaseEvent
				local maxSize = numberLine.AbsoluteSize.Y
				local mouseDelta = math.abs(envelopeDragBottom.AbsolutePosition.Y - mouse.Y)

				envelopeDragBottom.Line.Position = UDim2.new(0, 2, 0, 0)
				envelopeDragBottom.Line.Size = UDim2.new(0, 3, 0, 20)

				releaseEvent = user.InputEnded:Connect(function(input)
					if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
					mouseEvent:Disconnect()
					releaseEvent:Disconnect()
					envelopeDragBottom.Line.Position = UDim2.new(0, 3, 0, 0)
					envelopeDragBottom.Line.Size = UDim2.new(0, 1, 0, 20)
				end)

				mouseEvent = user.InputChanged:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						local bottomDiff = (mouse.Y + (20 - mouseDelta)) - (currentPoint[4].AbsolutePosition.Y + 2) - 19
						local newEnvelope = 10 * (math.max(bottomDiff, 0) / maxSize)
						local maxEnvelope = math.min(currentPoint[1], 10 - currentPoint[1])
						currentPoint[3] = math.min(newEnvelope, maxEnvelope)
						newMt:Redraw()
						buildSequence()
						updateInputs(currentPoint)
					end
				end)
			end)

			local function placePoint(point)
				local newPoint = Instance.new("Frame")
				newPoint.Name = "Point"
				newPoint.BorderSizePixel = 0
				newPoint.Size = UDim2.new(0,5,0,5)
				newPoint.Position = UDim2.new(0,math.floor((numberLine.AbsoluteSize.X-1) * point[2])-2,0,numberLine.AbsoluteSize.Y*(10-point[1])/10-2)
				newPoint.BackgroundColor3 = Color3.new(0,0,0)

				local newSelect = Instance.new("Frame")
				newSelect.Name = "Select"
				newSelect.BackgroundTransparency = 1
				newSelect.BackgroundColor3 = Color3.new(199/255,44/255,28/255)
				newSelect.Position = UDim2.new(0,-2,0,-2)
				newSelect.Size = UDim2.new(0,9,0,9)
				newSelect.Parent = newPoint

				newPoint.Parent = numberLine


				newSelect.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						for i, v in pairs(points) do 
							v[4].Select.BackgroundTransparency = 1 
						end

						newSelect.BackgroundTransparency = 0
						updateInputs(point)
					end

					if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and not currentlySelected then
						currentPoint = point
						local mouseEvent, releaseEvent
						currentlySelected = true
						newSelect.BackgroundColor3 = Color3.new(249/255, 191/255, 59/255)

						local oldEnvelope = point[3]

						releaseEvent = user.InputEnded:Connect(function(input)
							if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then	return end

							mouseEvent:Disconnect()
							releaseEvent:Disconnect()
							currentlySelected = nil
							newSelect.BackgroundColor3 = Color3.new(199/255, 44/255, 28/255)
						end)

						mouseEvent = user.InputChanged:Connect(function(input)
							if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
								local maxX = numberLine.AbsoluteSize.X - 1
								local relativeX = (input.Position.X - numberLine.AbsolutePosition.X)
								if relativeX < 0 then relativeX = 0 end
								if relativeX > maxX then relativeX = maxX end

								local maxY = numberLine.AbsoluteSize.Y - 1
								local relativeY = (input.Position.Y - numberLine.AbsolutePosition.Y)
								if relativeY < 0 then relativeY = 0 end
								if relativeY > maxY then relativeY = maxY end

								if point ~= beginPoint and point ~= endPoint then
									point[2] = relativeX / maxX
								end

								point[1] = 10 - (relativeY / maxY) * 10
								local maxEnvelope = math.min(point[1], 10 - point[1])
								point[3] = math.min(oldEnvelope, maxEnvelope)
								newMt:Redraw()
								updateInputs(point)

								for i, v in pairs(points) do 
									v[4].Select.BackgroundTransparency = 1 
								end

								newSelect.BackgroundTransparency = 0
								buildSequence()
							end
						end)
					end
				end)

				return newPoint
			end

			local function placePoints()
				for i,v in pairs(points) do
					v[4] = placePoint(v)
				end
			end

			local function redraw(self)
				local numberLineSize = numberLine.AbsoluteSize
				table.sort(points,function(a,b) return a[2] < b[2] end)
				for i,v in pairs(points) do
					v[4].Position = UDim2.new(0,math.floor((numberLineSize.X-1) * v[2])-2,0,(numberLineSize.Y-1)*(10-v[1])/10-2)
				end
				lines[1].Size = UDim2.new(0,1,0,0)
				for i = 1,#points-1 do
					local fromPoint = points[i]
					local toPoint = points[i+1]
					local deltaY = toPoint[4].Position.Y.Offset-fromPoint[4].Position.Y.Offset
					local deltaX = toPoint[4].Position.X.Offset-fromPoint[4].Position.X.Offset
					local slope = deltaY/deltaX

					local fromEnvelope = fromPoint[3]
					local nextEnvelope = toPoint[3]

					local currentRise = math.abs(slope)
					local totalRise = 0
					local maxRise = math.abs(toPoint[4].Position.Y.Offset-fromPoint[4].Position.Y.Offset)

					for lineCount = math.min(fromPoint[4].Position.X.Offset+1,toPoint[4].Position.X.Offset),toPoint[4].Position.X.Offset do
						if deltaX == 0 and deltaY == 0 then return end
						local riseNow = math.floor(currentRise)
						local line = lines[lineCount+3]
						if line then
							if totalRise+riseNow > maxRise then riseNow = maxRise-totalRise end
							if math.sign(slope) == -1 then
								line.Position = UDim2.new(0,lineCount+2,0,fromPoint[4].Position.Y.Offset + -(totalRise+riseNow)+2)
							else
								line.Position = UDim2.new(0,lineCount+2,0,fromPoint[4].Position.Y.Offset + totalRise+2)
							end
							line.Size = UDim2.new(0,1,0,math.max(riseNow,1))
						end
						totalRise = totalRise + riseNow
						currentRise = currentRise - riseNow + math.abs(slope)

						local envPercent = (lineCount-fromPoint[4].Position.X.Offset)/(toPoint[4].Position.X.Offset-fromPoint[4].Position.X.Offset)
						local envLerp = fromEnvelope+(nextEnvelope-fromEnvelope)*envPercent
						local relativeSize = (envLerp/10)*numberLineSize.Y						

						local line = eLines[lineCount + 3]
						if line then
							line.Position = UDim2.new(0,lineCount+2,0,lines[lineCount+3].Position.Y.Offset-math.floor(relativeSize))
							line.Size = UDim2.new(0,1,0,math.floor(relativeSize*2))
						end
					end
				end
			end
			newMt.Redraw = redraw



			local function loadSequence(self,seq)
				resetSequence = seq
				for i,v in pairs(points) do if v[4] then v[4]:Destroy() end end
				points = {}
				for i,v in pairs(seq.Keypoints) do
					local maxEnvelope = math.min(v.Value,10-v.Value)
					local newPoint = {v.Value,v.Time,math.min(v.Envelope,maxEnvelope)}
					newPoint[4] = placePoint(newPoint)
					table.insert(points,newPoint)
				end
				beginPoint = points[1]
				endPoint = points[#points]
				currentlySelected = nil
				redraw()
				envelopeDragTop.Visible = false
				envelopeDragBottom.Visible = false
			end
			newMt.SetSequence = loadSequence

			timeBox.FocusLost:Connect(function()
				local point = currentPoint
				local num = tonumber(timeBox.Text)
				if point and num and point ~= beginPoint and point ~= endPoint then
					num = math.clamp(num,0,1)
					point[2] = num
					redraw()
					buildSequence()
					updateInputs(point)
				end
			end)

			valueBox.FocusLost:Connect(function()
				local point = currentPoint
				local num = tonumber(valueBox.Text)
				if point and num then
					local oldEnvelope = point[3]
					num = math.clamp(num,0,10)
					point[1] = num
					local maxEnvelope = math.min(point[1],10-point[1])
					point[3] = math.min(oldEnvelope,maxEnvelope)
					redraw()
					buildSequence()
					updateInputs(point)
				end
			end)

			envelopeBox.FocusLost:Connect(function()
				local point = currentPoint
				local num = tonumber(envelopeBox.Text)
				if point and num then
					num = math.clamp(num,0,5)
					local maxEnvelope = math.min(point[1],10-point[1])
					point[3] = math.min(num,maxEnvelope)
					redraw()
					buildSequence()
					updateInputs(point)
				end
			end)

			local function buttonAnimations(button,inverse)
				button.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then button.BackgroundTransparency = (inverse and 0.5 or 0.4) end end)
				button.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then button.BackgroundTransparency = (inverse and 1 or 0) end end)
			end

			numberLine.InputBegan:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and #points < 20 then

					if Lib.CheckMouseInGui(envelopeDragTop) or Lib.CheckMouseInGui(envelopeDragBottom) then return end

					for i, v in pairs(points) do
						if Lib.CheckMouseInGui(v[4].Select) then
							return
						end
					end

					local maxX = numberLine.AbsoluteSize.X - 1
					local relativeX = (input.Position.X - numberLine.AbsolutePosition.X)
					if relativeX < 0 then relativeX = 0 end
					if relativeX > maxX then relativeX = maxX end

					local maxY = numberLine.AbsoluteSize.Y - 1
					local relativeY = (input.Position.Y - numberLine.AbsolutePosition.Y)
					if relativeY < 0 then relativeY = 0 end
					if relativeY > maxY then relativeY = maxY end

					local raw = relativeX / maxX
					local newPoint = {10 - (relativeY / maxY) * 10, raw, 0}
					newPoint[4] = placePoint(newPoint)
					table.insert(points, newPoint)
					redraw()
					buildSequence()
				end
			end)

			deleteButton.MouseButton1Click:Connect(function()
				if currentPoint and currentPoint ~= beginPoint and currentPoint ~= endPoint then
					for i,v in pairs(points) do
						if v == currentPoint then
							v[4]:Destroy()
							table.remove(points,i)
							break
						end
					end
					currentlySelected = nil
					redraw()
					buildSequence()
					updateInputs(points[1])
				end
			end)

			resetButton.MouseButton1Click:Connect(function()
				if resetSequence then
					newMt:SetSequence(resetSequence)
					buildSequence()
				end
			end)

			closeButton.MouseButton1Click:Connect(function()
				window:Close()
			end)

			buttonAnimations(deleteButton)
			buttonAnimations(resetButton)
			buttonAnimations(closeButton)

			placePoints()
			redraw()

			newMt.Show = function(self)
				window:Show()
			end

			return newMt
		end

		return {new = new}
	end)()

	Lib.ColorSequenceEditor = (function()
		local function new()
			local newMt = setmetatable({},{})
			newMt.OnSelect = Lib.Signal.new()
			newMt.OnCancel = Lib.Signal.new()
			newMt.OnPreview = Lib.Signal.new()
			newMt.OnPickColor = Lib.Signal.new()

			local guiContents = create({
				{1,"Frame",{BackgroundColor3=SK(45),BorderSizePixel=0,ClipsDescendants=true,Name="Content",Position=UDim2.new(0,0,0,20),Size=UDim2.new(1,0,1,-20),}},
				{2,"Frame",{BackgroundColor3=SK(45),BorderColor3=SK(55),Name="ColorLine",Parent={1},Position=UDim2.new(0,10,0,5),Size=UDim2.new(1,-20,0,70),}},
				{3,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Name="Gradient",Parent={2},Size=UDim2.new(1,0,1,0),}},
				{4,"UIGradient",{Parent={3},}},
				{5,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="Arrows",Parent={1},Position=UDim2.new(0,1,0,73),Size=UDim2.new(1,-2,0,16),}},
				{6,"Frame",{BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=0.5,BorderSizePixel=0,Name="Cursor",Parent={1},Position=UDim2.new(0,10,0,0),Size=UDim2.new(0,1,0,80),}},
				{7,"Frame",{BackgroundColor3=SK(38),BorderColor3=SK(32),Name="Time",Parent={1},Position=UDim2.new(0,40,0,95),Size=UDim2.new(0,100,0,20),}},
				{8,"TextBox",{BackgroundColor3=SK(64),BackgroundTransparency=1,BorderColor3=SK(96),ClipsDescendants=true,Font=3,Name="Input",Parent={7},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,98,0,20),Text="0",TextColor3=Skin.Text,TextSize=14,TextXAlignment=0,}},
				{9,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={7},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Time",TextColor3=Skin.Text,TextSize=14,TextXAlignment=1,}},
				{10,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderColor3=SK(55),Name="ColorBox",Parent={1},Position=UDim2.new(0,220,0,95),Size=UDim2.new(0,20,0,20),}},
				{11,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={10},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Color",TextColor3=Skin.Text,TextSize=14,TextXAlignment=1,}},
				{12,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(60),BorderColor3=SK(55),BorderSizePixel=0,Font=3,Name="Close",Parent={1},Position=UDim2.new(1,-90,0,95),Size=UDim2.new(0,80,0,20),Text="Close",TextColor3=Skin.Text,TextSize=14,}},
				{13,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(60),BorderColor3=SK(55),BorderSizePixel=0,Font=3,Name="Reset",Parent={1},Position=UDim2.new(1,-180,0,95),Size=UDim2.new(0,80,0,20),Text="Reset",TextColor3=Skin.Text,TextSize=14,}},
				{14,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(60),BorderColor3=SK(55),BorderSizePixel=0,Font=3,Name="Delete",Parent={1},Position=UDim2.new(0,280,0,95),Size=UDim2.new(0,80,0,20),Text="Delete",TextColor3=Skin.Text,TextSize=14,}},
				{15,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={1},Size=UDim2.new(0,16,0,16),Visible=false,}},
				{16,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={15},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,2),}},
				{17,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={15},Position=UDim2.new(0,7,0,5),Size=UDim2.new(0,3,0,2),}},
				{18,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={15},Position=UDim2.new(0,6,0,7),Size=UDim2.new(0,5,0,2),}},
				{19,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={15},Position=UDim2.new(0,5,0,9),Size=UDim2.new(0,7,0,2),}},
				{20,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={15},Position=UDim2.new(0,4,0,11),Size=UDim2.new(0,9,0,2),}},
			})
			local window = Lib.Window.new()
			window.Resizable = false
			window:Resize(650,150)
			window:SetTitle("ColorSequence Editor")
			newMt.Window = window
			newMt.Gui = window.Gui
			for i,v in pairs(guiContents:GetChildren()) do
				v.Parent = window.GuiElems.Content
			end
			local gui = window.Gui
			local pickerGui = gui.Main
			local pickerTopBar = pickerGui.TopBar
			local pickerFrame = pickerGui.Content
			local colorLine = pickerFrame.ColorLine
			local gradient = colorLine.Gradient.UIGradient
			local arrowFrame = pickerFrame.Arrows
			local arrow = pickerFrame.Arrow
			local cursor = pickerFrame.Cursor
			local timeBox = pickerFrame.Time.Input
			local colorBox = pickerFrame.ColorBox
			local deleteButton = pickerFrame.Delete
			local resetButton = pickerFrame.Reset
			local closeButton = pickerFrame.Close
			local topClose = pickerTopBar.Close

			local user = service.UserInputService
			local mouse = service.Players.LocalPlayer:GetMouse()

			local colors = {{Color3.new(1,0,1),0},{Color3.new(0.2,0.9,0.2),0.2},{Color3.new(0.4,0.5,0.9),0.7},{Color3.new(0.6,1,1),1}}
			local resetSequence = nil

			local beginPoint = colors[1]
			local endPoint = colors[#colors]

			local currentlySelected = nil
			local currentPoint = nil

			local sequenceLine = Instance.new("Frame")
			sequenceLine.BorderSizePixel = 0
			sequenceLine.Size = UDim2.new(0,1,1,0)

			newMt.Sequence = ColorSequence.new(Color3.new(1,1,1))
			local function buildSequence(noupdate)
				local newPoints = {}
				table.sort(colors,function(a,b) return a[2] < b[2] end)
				for i,v in pairs(colors) do
					table.insert(newPoints,ColorSequenceKeypoint.new(v[2],v[1]))
				end
				newMt.Sequence = ColorSequence.new(newPoints)
				if not noupdate then newMt.OnSelect:Fire(newMt.Sequence) end
			end

			local function round(num,places)
				local multi = 10^places
				return math.floor(num*multi + 0.5)/multi
			end

			local function updateInputs(point)
				if point then
					currentPoint = point
					local raw = point[2]
					timeBox.Text = round(raw,(raw < 0.01 and 5) or (raw < 0.1 and 4) or 3)
					colorBox.BackgroundColor3 = point[1]
				end
			end

			local function placeArrow(ind,point)
				local newArrow = arrow:Clone()
				newArrow.Position = UDim2.new(0,ind-1,0,0)
				newArrow.Visible = true
				newArrow.Parent = arrowFrame

				newArrow.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						cursor.Visible = true
						cursor.Position = UDim2.new(0, 9 + newArrow.Position.X.Offset, 0, 0)
					end

					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						updateInputs(point)
						if point == beginPoint or point == endPoint or currentlySelected then return end

						local mouseEvent, releaseEvent
						currentlySelected = true

						releaseEvent = user.InputEnded:Connect(function(input)
							if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
							mouseEvent:Disconnect()
							releaseEvent:Disconnect()
							currentlySelected = nil
							cursor.Visible = false
						end)

						mouseEvent = user.InputChanged:Connect(function(input)
							if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
								local maxSize = colorLine.AbsoluteSize.X - 1
								local relativeX = (input.Position.X - colorLine.AbsolutePosition.X)
								if relativeX < 0 then relativeX = 0 end
								if relativeX > maxSize then relativeX = maxSize end
								local raw = relativeX / maxSize
								point[2] = relativeX / maxSize
								updateInputs(point)
								cursor.Visible = true
								cursor.Position = UDim2.new(0, 9 + newArrow.Position.X.Offset, 0, 0)
								buildSequence()
								newMt:Redraw()
							end
						end)
					end
				end)

				newArrow.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						cursor.Visible = false
					end
				end)



				return newArrow
			end

			local function placeArrows()
				for i,v in pairs(colors) do
					v[3] = placeArrow(math.floor((colorLine.AbsoluteSize.X-1) * v[2]) + 1,v)
				end
			end

			local function redraw(self)
				gradient.Color = newMt.Sequence or ColorSequence.new(Color3.new(1,1,1))

				for i = 2,#colors do
					local nextColor = colors[i]
					local endPos = math.floor((colorLine.AbsoluteSize.X-1) * nextColor[2]) + 1
					nextColor[3].Position = UDim2.new(0,endPos,0,0)
				end		
			end
			newMt.Redraw = redraw

			local function loadSequence(self,seq)
				resetSequence = seq
				for i,v in pairs(colors) do if v[3] then v[3]:Destroy() end end
				colors = {}
				currentlySelected = nil
				for i,v in pairs(seq.Keypoints) do
					local newPoint = {v.Value,v.Time}
					newPoint[3] = placeArrow(v.Time,newPoint)
					table.insert(colors,newPoint)
				end
				beginPoint = colors[1]
				endPoint = colors[#colors]
				currentlySelected = nil
				updateInputs(colors[1])
				buildSequence(true)
				redraw()
			end
			newMt.SetSequence = loadSequence

			local function buttonAnimations(button,inverse)
				button.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then button.BackgroundTransparency = (inverse and 0.5 or 0.4) end end)
				button.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then button.BackgroundTransparency = (inverse and 1 or 0) end end)
			end

			colorLine.InputBegan:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and #colors < 20 then
					local maxSize = colorLine.AbsoluteSize.X - 1
					local relativeX = (input.Position.X - colorLine.AbsolutePosition.X)
					if relativeX < 0 then relativeX = 0 end
					if relativeX > maxSize then relativeX = maxSize end

					local raw = relativeX / maxSize
					local fromColor = nil
					local toColor = nil
					for i, col in pairs(colors) do
						if col[2] >= raw then
							fromColor = colors[math.max(i - 1, 1)]
							toColor = colors[i]
							break
						end
					end
					local lerpColor = fromColor[1]:lerp(toColor[1], (raw - fromColor[2]) / (toColor[2] - fromColor[2]))
					local newPoint = {lerpColor, raw}
					newPoint[3] = placeArrow(newPoint[2], newPoint)
					table.insert(colors, newPoint)
					updateInputs(newPoint)
					buildSequence()
					redraw()
				end
			end)

			colorLine.InputChanged:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					local maxSize = colorLine.AbsoluteSize.X - 1
					local relativeX = (input.Position.X - colorLine.AbsolutePosition.X)
					if relativeX < 0 then relativeX = 0 end
					if relativeX > maxSize then relativeX = maxSize end
					cursor.Visible = true
					cursor.Position = UDim2.new(0, 10 + relativeX, 0, 0)
				end
			end)

			colorLine.InputEnded:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					local inArrow = false
					for i, v in pairs(colors) do
						if Lib.CheckMouseInGui(v[3]) then
							inArrow = v[3]
						end
					end
					cursor.Visible = inArrow and true or false
					if inArrow then cursor.Position = UDim2.new(0, 9 + inArrow.Position.X.Offset, 0, 0) end
				end
			end)

			timeBox:GetPropertyChangedSignal("Text"):Connect(function()
				local point = currentPoint
				local num = tonumber(timeBox.Text)
				if point and num and point ~= beginPoint and point ~= endPoint then
					num = math.clamp(num,0,1)
					point[2] = num
					buildSequence()
					redraw()
				end
			end)

			colorBox.InputBegan:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
					local editor = newMt.ColorPicker
					if not editor then
						editor = Lib.ColorPicker.new()
						editor.Window:SetTitle("ColorSequence Color Picker")

						editor.OnSelect:Connect(function(col)
							if currentPoint then
								currentPoint[1] = col
							end
							buildSequence()
							redraw()
						end)

						newMt.ColorPicker = editor
					end

					editor.Window:ShowAndFocus()
				end
			end)

			deleteButton.MouseButton1Click:Connect(function()
				if currentPoint and currentPoint ~= beginPoint and currentPoint ~= endPoint then
					for i,v in pairs(colors) do
						if v == currentPoint then
							v[3]:Destroy()
							table.remove(colors,i)
							break
						end
					end
					currentlySelected = nil
					updateInputs(colors[1])
					buildSequence()
					redraw()
				end
			end)

			resetButton.MouseButton1Click:Connect(function()
				if resetSequence then
					newMt:SetSequence(resetSequence)
				end
			end)

			closeButton.MouseButton1Click:Connect(function()
				window:Close()
			end)

			topClose.MouseButton1Click:Connect(function()
				window:Close()
			end)

			buttonAnimations(deleteButton)
			buttonAnimations(resetButton)
			buttonAnimations(closeButton)

			placeArrows()
			redraw()

			newMt.Show = function(self)
				window:Show()
			end

			return newMt
		end

		return {new = new}
	end)()

	Lib.ViewportTextBox = (function()
		local textService = service.TextService

		local props = {
			OffsetX = 0,
			TextBox = PH,
			CursorPos = -1,
			Gui = PH,
			View = PH
		}
		local funcs = {}
		funcs.Update = function(self)
			local cursorPos = self.CursorPos or -1
			local text = self.TextBox.Text
			if text == "" then self.TextBox.Position = UDim2.new(0,0,0,0) return end
			if cursorPos == -1 then return end

			local cursorText = text:sub(1,cursorPos-1)
			local pos = nil
			local leftEnd = -self.TextBox.Position.X.Offset
			local rightEnd = leftEnd + self.View.AbsoluteSize.X

			local totalTextSize = textService:GetTextSize(text,self.TextBox.TextSize,self.TextBox.Font,Vector2.new(999999999,100)).X
			local cursorTextSize = textService:GetTextSize(cursorText,self.TextBox.TextSize,self.TextBox.Font,Vector2.new(999999999,100)).X

			if cursorTextSize > rightEnd then
				pos = math.max(-1,cursorTextSize - self.View.AbsoluteSize.X + 2)
			elseif cursorTextSize < leftEnd then
				pos = math.max(-1,cursorTextSize-2)
			elseif totalTextSize < rightEnd then
				pos = math.max(-1,totalTextSize - self.View.AbsoluteSize.X + 2)
			end

			if pos then
				self.TextBox.Position = UDim2.new(0,-pos,0,0)
				self.TextBox.Size = UDim2.new(1,pos,1,0)
			end
		end

		funcs.GetText = function(self)
			return self.TextBox.Text
		end

		funcs.SetText = function(self,text)
			self.TextBox.Text = text
		end

		local mt = getGuiMT(props,funcs)

		local function convert(textbox)
			local obj = initObj(props,mt)

			local view = Instance.new("Frame")
			view.BackgroundTransparency = textbox.BackgroundTransparency
			view.BackgroundColor3 = textbox.BackgroundColor3
			view.BorderSizePixel = textbox.BorderSizePixel
			view.BorderColor3 = textbox.BorderColor3
			view.Position = textbox.Position
			view.Size = textbox.Size
			view.ClipsDescendants = true
			view.Name = textbox.Name
			textbox.BackgroundTransparency = 1
			textbox.Position = UDim2.new(0,0,0,0)
			textbox.Size = UDim2.new(1,0,1,0)
			textbox.TextXAlignment = Enum.TextXAlignment.Left
			textbox.Name = "Input"

			obj.TextBox = textbox
			obj.View = view
			obj.Gui = view

			textbox.Changed:Connect(function(prop)
				if prop == "Text" or prop == "CursorPosition" or prop == "AbsoluteSize" then
					local cursorPos = obj.TextBox.CursorPosition
					if cursorPos ~= -1 then obj.CursorPos = cursorPos end
					obj:Update()
				end
			end)

			obj:Update()

			view.Parent = textbox.Parent
			textbox.Parent = view

			return obj
		end

		local function new()
			local textBox = Instance.new("TextBox")
			textBox.Active = true
			textBox.Size = UDim2.new(0,100,0,20)
			textBox.BackgroundColor3 = Settings.Theme.TextBox
			textBox.BorderColor3 = Settings.Theme.Outline3
			textBox.ClearTextOnFocus = false
			textBox.TextColor3 = Settings.Theme.Text
			textBox.Font = Enum.Font.SourceSans
			textBox.TextSize = 14
			textBox.Text = ""
			return convert(textBox)
		end

		return {new = new, convert = convert}
	end)()

	Lib.Label = (function()
		local props,funcs = {},{}

		local mt = getGuiMT(props,funcs)

		local function new()
			local label = Instance.new("TextLabel")
			label.BackgroundTransparency = 1
			label.TextXAlignment = Enum.TextXAlignment.Left
			label.TextColor3 = Settings.Theme.Text
			label.TextTransparency = 0.1
			label.Size = UDim2.new(0,100,0,20)
			label.Font = Enum.Font.SourceSans
			label.TextSize = 14

			local obj = setmetatable({
				Gui = label
			},mt)
			return obj
		end

		return {new = new}
	end)()

	Lib.Frame = (function()
		local props,funcs = {},{}

		local mt = getGuiMT(props,funcs)

		local function new()
			local fr = Instance.new("Frame")
			fr.BackgroundColor3 = Settings.Theme.Main1
			fr.BorderColor3 = Settings.Theme.Outline1
			fr.Size = UDim2.new(0,50,0,50)

			local obj = setmetatable({
				Gui = fr
			},mt)
			return obj
		end

		return {new = new}
	end)()

	Lib.Button = (function()
		local props = {
			Gui = PH,
			Anim = PH,
			Disabled = false,
			OnClick = SIGNAL,
			OnDown = SIGNAL,
			OnUp = SIGNAL,
			AllowedButtons = {1}
		}
		local funcs = {}
		local tableFind = table.find

		funcs.Trigger = function(self,event,button)
			if not self.Disabled and tableFind(self.AllowedButtons,button) then
				self["On"..event]:Fire(button)
			end
		end

		funcs.SetDisabled = function(self,dis)
			self.Disabled = dis

			if dis then
				self.Anim:Disable()
				self.Gui.TextTransparency = 0.5
			else
				self.Anim.Enable()
				self.Gui.TextTransparency = 0
			end
		end

		local mt = getGuiMT(props,funcs)

		local function new()
			local b = Instance.new("TextButton")
			b.AutoButtonColor = false
			b.TextColor3 = Settings.Theme.Text
			b.TextTransparency = 0.1
			b.Size = UDim2.new(0,100,0,20)
			b.Font = Enum.Font.SourceSans
			b.TextSize = 14
			b.BackgroundColor3 = Settings.Theme.Button
			b.BorderColor3 = Settings.Theme.Outline2

			local obj = initObj(props,mt)
			obj.Gui = b
			obj.Anim = Lib.ButtonAnim(b,{Mode = 2, StartColor = Settings.Theme.Button, HoverColor = Settings.Theme.ButtonHover, PressColor = Settings.Theme.ButtonPress, OutlineColor = Settings.Theme.Outline2})

			b.MouseButton1Click:Connect(function() obj:Trigger("Click",1) end)
			b.MouseButton1Down:Connect(function() obj:Trigger("Down",1) end)
			b.MouseButton1Up:Connect(function() obj:Trigger("Up",1) end)

			b.MouseButton2Click:Connect(function() obj:Trigger("Click",2) end)
			b.MouseButton2Down:Connect(function() obj:Trigger("Down",2) end)
			b.MouseButton2Up:Connect(function() obj:Trigger("Up",2) end)

			return obj
		end

		return {new = new}
	end)()

	Lib.DropDown = (function()
		local props = {
			Gui = PH,
			Anim = PH,
			Context = PH,
			Selected = PH,
			Disabled = false,
			CanBeEmpty = true,
			Options = {},
			GuiElems = {},
			OnSelect = SIGNAL
		}
		local funcs = {}

		funcs.Update = function(self)
			local options = self.Options

			if #options > 0 then
				if not self.Selected then
					if not self.CanBeEmpty then
						self.Selected = options[1]
						self.GuiElems.Label.Text = options[1]
					else
						self.GuiElems.Label.Text = "- Elegir -"
					end
				else
					self.GuiElems.Label.Text = self.Selected
				end
			else
				self.GuiElems.Label.Text = "- Elegir -"
			end
		end

		funcs.ShowOptions = function(self)
			local context = self.Context

			context.Width = self.Gui.AbsoluteSize.X
			context.ReverseYOffset = self.Gui.AbsoluteSize.Y
			context:Show(self.Gui.AbsolutePosition.X, self.Gui.AbsolutePosition.Y + context.ReverseYOffset)
		end

		funcs.SetOptions = function(self,opts)
			self.Options = opts

			local context = self.Context
			local options = self.Options
			context:Clear()

			local onClick = function(option) self.Selected = option self.OnSelect:Fire(option) self:Update() end

			if self.CanBeEmpty then
				context:Add({Name = "- Select -", function() self.Selected = nil self.OnSelect:Fire(nil) self:Update() end})
			end

			for i = 1,#options do
				context:Add({Name = options[i], OnClick = onClick})
			end

			self:Update()
		end

		funcs.SetSelected = function(self,opt)
			self.Selected = type(opt) == "number" and self.Options[opt] or opt
			self:Update()
		end

		local mt = getGuiMT(props,funcs)

		local function new()
			local f = Instance.new("TextButton")
			f.AutoButtonColor = false
			f.Text = ""
			f.Size = UDim2.new(0,100,0,20)
			f.BackgroundColor3 = Settings.Theme.TextBox
			f.BorderColor3 = Settings.Theme.Outline3

			local label = Lib.Label.new()
			label.Position = UDim2.new(0,2,0,0)
			label.Size = UDim2.new(1,-22,1,0)
			label.TextTruncate = Enum.TextTruncate.AtEnd
			label.Parent = f
			local arrow = create({
				{1,"Frame",{BackgroundTransparency=1,Name="EnumArrow",Position=UDim2.new(1,-16,0,2),Size=UDim2.new(0,16,0,16),}},
				{2,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={1},Position=UDim2.new(0,8,0,9),Size=UDim2.new(0,1,0,1),}},
				{3,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={1},Position=UDim2.new(0,7,0,8),Size=UDim2.new(0,3,0,1),}},
				{4,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={1},Position=UDim2.new(0,6,0,7),Size=UDim2.new(0,5,0,1),}},
			})
			arrow.Parent = f

			local obj = initObj(props,mt)
			obj.Gui = f
			obj.Anim = Lib.ButtonAnim(f,{Mode = 2, StartColor = Settings.Theme.TextBox, LerpTo = Settings.Theme.Button, LerpDelta = 0.15})
			obj.Context = Lib.ContextMenu.new()
			obj.Context.Iconless = true
			obj.Context.MaxHeight = 200
			obj.Selected = nil
			obj.GuiElems = {Label = label}
			f.MouseButton1Down:Connect(function() obj:ShowOptions() end)
			obj:Update()
			return obj
		end

		return {new = new}
	end)()

	Lib.ClickSystem = (function()
		local props = {
			LastItem = PH,
			OnDown = SIGNAL,
			OnRelease = SIGNAL,
			AllowedButtons = {1},
			Combo = 0,
			MaxCombo = 2,
			ComboTime = 0.5,
			Items = {},
			ItemCons = {},
			ClickId = -1,
			LastButton = ""
		}
		local funcs = {}
		local tostring = tostring

		local disconnect = function(con)
			local pos = table.find(con.Signal.Connections,con)
			if pos then table.remove(con.Signal.Connections,pos) end
		end

		funcs.Trigger = function(self, item, button, X, Y)
			if table.find(self.AllowedButtons, button) then
				if self.LastButton ~= button or self.LastItem ~= item or self.Combo == self.MaxCombo or tick() - self.ClickId > self.ComboTime then
					self.Combo = 0
					self.LastButton = button
					self.LastItem = item
				end

				self.Combo = self.Combo + 1
				self.ClickId = tick()

				task.spawn(function()
					if self.InputDown then
						self.InputDown = false
					else
						self.InputDown = tick()

						local Connection = item.MouseButton1Up:Once(function()
							self.InputDown = false
						end)

						while self.InputDown and not Explorer.Dragging do
							if Explorer.TouchScrolling then
								self.InputDown = false
								break
							end
							if (tick() - self.InputDown) >= (Device.IsTouch and 0.5 or 0.4) then
								self.InputDown = false
								self["OnRelease"]:Fire(item, self.Combo, 2, Vector2.new(X, Y))
								break
							end;task.wait()
						end
					end
				end)

				local release
				release = Resources.Connect(service.UserInputService.InputEnded, function(input)
					if input.UserInputType == Enum.UserInputType["MouseButton" .. button] then
						release:Disconnect()
						if Lib.CheckMouseInGui(item) and self.LastButton == button and self.LastItem == item then
							self.InputDown = false
							self["OnRelease"]:Fire(item,self.Combo,button)
						end
					end
				end)

				self["OnDown"]:Fire(item,self.Combo,button)
			end
		end

		funcs.Add = function(self,item)
			if table.find(self.Items,item) then return end

			local cons = {}
			cons[1] = item.MouseButton1Down:Connect(function(X, Y) self:Trigger(item, 1, X, Y) end)
			cons[2] = item.MouseButton2Down:Connect(function(X, Y) self:Trigger(item, 2, X, Y) end)

			self.ItemCons[item] = cons
			self.Items[#self.Items+1] = item
		end

		funcs.Remove = function(self,item)
			local ind = table.find(self.Items,item)
			if not ind then return end

			for i,v in pairs(self.ItemCons[item]) do
				v:Disconnect()
			end
			self.ItemCons[item] = nil
			table.remove(self.Items,ind)
		end

		local mt = {__index = funcs}

		local function new()
			local obj = initObj(props,mt)

			return obj
		end

		return {new = new}
	end)()

	return Lib
end

return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end,
["ModelViewer"] = function()

local Main,Lib,Apps,Settings
local Explorer, Properties, ScriptViewer, ModelViewer, Notebook
local API,RMD,env,service,plr,create,createSimple

local function initDeps(data)
	Main = data.Main
	Lib = data.Lib
	Apps = data.Apps
	Settings = data.Settings

	API = data.API
	RMD = data.RMD
	env = data.env
	service = data.service
	plr = data.plr
	create = data.create
	createSimple = data.createSimple
end

local function initAfterMain()
	Explorer = Apps.Explorer
	Properties = Apps.Properties
	ScriptViewer = Apps.ScriptViewer
	Notebook = Apps.Notebook
end

local function getPath(obj)
	if obj.Parent == nil then
		return "Nil parented"
	else
		return Explorer.GetInstancePath(obj)
	end
end

local function main()
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	
	local ModelViewer = {
		EnableInputCamera = true,
		IsViewing = false,
		AutoRefresh = false,
		ZoomMultiplier = 2,
		AutoRotate = true,
		RotationSpeed = 0.01,
		RefreshRate = 5
	}
	ModelViewer.ApplyRate = function()
		local rate = tonumber(Settings.Performance and Settings.Performance.ViewerRate)
		if rate then ModelViewer.RefreshRate = math.clamp(rate, 1, 10) end
	end
	
	local window, viewportFrame, pathLabel, settingsButton
	local model, camera, originalModel
	local modelCenter, fitDistance
	local viewGeneration = 0
	local emptyHint, statusLabel
	local flatHolder, flatShown
	local world, toolbar, pickInfo, pickGo
	local cloneMap, baseTransparency = {}, {}
	local panOffset, homeDistance, frontYaw = Vector3.zero, 10, 0
	local showXray, showBox, showAxes = false, false, false
	local pickedObject, ignoreSelect, playingSound, spectating
	local currentTrack, animationButton

	local function stopAnimation()
		if currentTrack then
			pcall(function() currentTrack:Stop(0) end)
			currentTrack = nil
		end
		if animationButton then animationButton.BackgroundColor3 = SK(60) end
	end

	local function playAnimation(id)
		if not model then return end
		stopAnimation()
		local rig = model:FindFirstChildWhichIsA("Humanoid", true) or model:FindFirstChildWhichIsA("AnimationController", true)
		if not rig then return Main.Notify("Este modelo no tiene esqueleto para animar.") end

		for _, part in ipairs(model:GetDescendants()) do
			if part:IsA("BasePart") then part.Anchored = part.Name == "HumanoidRootPart" end
		end
		local old = rig:FindFirstChildOfClass("Animator")
		if old then old:Destroy() end
		local animator = Instance.new("Animator")
		animator.Parent = rig

		local animation = Instance.new("Animation")
		animation.AnimationId = id
		local ok, track = pcall(animator.LoadAnimation, animator, animation)
		if not ok or not track then return Main.Notify("Roblox no dej\u{00f3} cargar esa animaci\u{00f3}n.", "error") end
		track.Looped = true
		track:Play()
		currentTrack = track
		if animationButton then animationButton.BackgroundColor3 = Skin.Accent end
	end

	local function listAnimations(item)
		local rows, seen = {}, {}
		local function add(animation, origin)
			local id = animation and animation.AnimationId
			if id and id ~= "" and not seen[id] then
				seen[id] = true
				rows[#rows + 1] = {Text = animation.Name, Sub = origin, Id = id}
			end
		end
		local animator = item:FindFirstChildWhichIsA("Animator", true)
		if animator then
			pcall(function()
				for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
					add(track.Animation, "sonando ahora")
				end
			end)
		end
		for _, child in ipairs(item:GetDescendants()) do
			if child:IsA("Animation") then add(child, child.Parent.Name) end
		end
		return rows
	end

	local function pairClones(source, copy)
		local kids = {}
		for _, child in ipairs(source:GetChildren()) do
			if child.Archivable then kids[#kids + 1] = child end
		end
		local copies = copy:GetChildren()
		if #kids ~= #copies then return end
		for i = 1, #kids do
			if kids[i].ClassName == copies[i].ClassName then
				cloneMap[copies[i]] = kids[i]
				pairClones(kids[i], copies[i])
			end
		end
	end

	local function helperPart(parent, size, cframe, color)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanQuery = false
		p.Material = Enum.Material.Neon
		p.Color = color
		p.Size = size
		p.CFrame = cframe
		p.Parent = parent
	end

	local function applyExtras()
		if not model or not world then return end
		for _, part in ipairs(model:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanQuery = true
				if baseTransparency[part] == nil then baseTransparency[part] = part.Transparency end
				local normal = baseTransparency[part]
				part.Transparency = showXray and (normal >= 1 and 0.5 or math.max(normal, 0.65)) or normal
			end
		end

		local old = world:FindFirstChild("DxHelpers")
		if old then old:Destroy() end
		if not (showBox or showAxes) then return end

		local helpers = Instance.new("Model")
		helpers.Name = "DxHelpers"
		local cf, size = model:GetBoundingBox()
		local thick = math.max(size.Magnitude * 0.004, 0.02)

		if showBox then
			local h = size / 2
			local color = Color3.fromRGB(255, 200, 40)
			for _, a in ipairs({-1, 1}) do
				for _, b in ipairs({-1, 1}) do
					helperPart(helpers, Vector3.new(size.X, thick, thick), cf * CFrame.new(0, a * h.Y, b * h.Z), color)
					helperPart(helpers, Vector3.new(thick, size.Y, thick), cf * CFrame.new(a * h.X, 0, b * h.Z), color)
					helperPart(helpers, Vector3.new(thick, thick, size.Z), cf * CFrame.new(a * h.X, b * h.Y, 0), color)
				end
			end
		end

		if showAxes then
			local span = math.max(size.X, size.Z, 4) * 1.5
			local base = CFrame.new(cf.Position - Vector3.new(0, size.Y / 2, 0))
			local gray = Color3.fromRGB(110, 110, 120)
			for i = -4, 4 do
				local at = i * span / 8
				helperPart(helpers, Vector3.new(span, thick / 2, thick / 2), base * CFrame.new(0, 0, at), gray)
				helperPart(helpers, Vector3.new(thick / 2, thick / 2, span), base * CFrame.new(at, 0, 0), gray)
			end
			local half = span / 2
			helperPart(helpers, Vector3.new(half, thick * 2, thick * 2), base * CFrame.new(half / 2, 0, 0), Color3.fromRGB(230, 60, 60))
			helperPart(helpers, Vector3.new(thick * 2, half, thick * 2), base * CFrame.new(0, half / 2, 0), Color3.fromRGB(60, 200, 80))
			helperPart(helpers, Vector3.new(thick * 2, thick * 2, half), base * CFrame.new(0, 0, half / 2), Color3.fromRGB(70, 130, 255))
		end
		helpers.Parent = world
	end

	local function hidePick()
		pickedObject = nil
		if pickInfo then pickInfo.Visible = false pickGo.Visible = false end
	end

	local function stopSound()
		if playingSound then playingSound:Destroy() playingSound = nil end
	end

	local function isFlat(item)
		return item:IsA("GuiObject") or item:IsA("LayerCollector") or item:IsA("Decal")
	end

	local function clearFlat()
		flatShown = false
		if flatHolder then flatHolder:ClearAllChildren() end
	end

	local function copyForPreview(source)
		local was = source.Archivable
		source.Archivable = true
		local ok, copy = pcall(source.Clone, source)
		source.Archivable = was
		if not ok or not copy then return nil end
		for _, child in ipairs(copy:GetDescendants()) do
			if child:IsA("LuaSourceContainer") then child:Destroy() end
		end
		return copy
	end

	local function showFlat(item)
		local size, copies = nil, {}
		if item:IsA("Decal") then
			local image = Instance.new("ImageLabel")
			image.BackgroundTransparency = 1
			image.Image = item.Texture
			image.ScaleType = Enum.ScaleType.Fit
			image.Size = UDim2.new(1, 0, 1, 0)
			size, copies[1] = Vector2.new(256, 256), image
		elseif item:IsA("GuiObject") then
			local copy = copyForPreview(item)
			if not copy then return false end
			size = item.AbsoluteSize
			if size.X < 1 or size.Y < 1 then size = Vector2.new(200, 100) end
			copy.AnchorPoint = Vector2.new(0.5, 0.5)
			copy.Position = UDim2.new(0.5, 0, 0.5, 0)
			copy.Size = UDim2.new(0, size.X, 0, size.Y)
			copy.Visible = true
			copies[1] = copy
		else
			size = item.AbsoluteSize
			if size.X < 1 or size.Y < 1 then size = workspace.CurrentCamera.ViewportSize end
			for _, child in ipairs(item:GetChildren()) do
				if not child:IsA("LuaSourceContainer") then
					copies[#copies + 1] = copyForPreview(child)
				end
			end
			if #copies == 0 then return false end
		end

		local canvas = Instance.new("Frame")
		canvas.BackgroundTransparency = 1
		canvas.AnchorPoint = Vector2.new(0.5, 0.5)
		canvas.Position = UDim2.new(0.5, 0, 0.5, 0)
		canvas.Size = UDim2.new(0, size.X, 0, size.Y)
		for _, copy in ipairs(copies) do
			pcall(function() copy.Parent = canvas end)
		end
		local scale = Instance.new("UIScale")
		local space = flatHolder.AbsoluteSize
		if space.X < 1 or space.Y < 1 then space = Vector2.new(350, 180) end
		scale.Scale = math.min(space.X / size.X, space.Y / size.Y, 3) * 0.9
		scale.Parent = canvas
		canvas.Parent = flatHolder
		return true
	end

	ModelViewer.ListAnimations = function(item) return listAnimations(item) end
	ModelViewer.PlayAnimation = function(id) playAnimation(id) end
	ModelViewer.StopAnimation = function() stopAnimation() end
	ModelViewer.IsAnimating = function() return currentTrack ~= nil end

	ModelViewer.CanView = function(item, auto)
		if item and isFlat(item) then
			if auto then
				local _, tooBig = collectDescendants(item, 1500)
				if tooBig then return false, "es muy grande; usa «Ver en visor»" end
			end
			return true
		end
		if item and item:IsA("Player") then
			item = item.Character
			if not item then return false, "no tiene personaje cargado" end
		end
		if not item then return false end
		if item == workspace then return false, "es el mundo entero; elige un objeto dentro" end
		if item:IsA("Terrain") then return false, "el terreno no se puede mostrar en 3D" end
		if item:IsA("BasePart") then return true end
		if item.Parent == game then return false, "es un servicio; elige un objeto dentro" end
		if auto then
			local _, tooBig = collectDescendants(item, 5000)
			if tooBig then return false, "es muy grande; usa «Ver en visor»" end
		end
		if item:FindFirstChildWhichIsA("BasePart", true) then return true end
		return false, "no tiene partes ni interfaz que mostrar"
	end

	ModelViewer.AutoPreview = function()
		if not window or window.Closed then return end
		if Settings.Performance and Settings.Performance.AutoPreview == false then return end
		local list = Explorer.Selection.List
		if #list > 1 then
			statusLabel.Text = "Hay " .. #list .. " objetos seleccionados; elige uno para verlo."
			statusLabel.Visible = true
			return
		end
		if #list ~= 1 then return end
		local item = list[1].Obj
		if item == ignoreSelect then return end
		ignoreSelect = nil
		if item == originalModel and (model or flatShown) then
			statusLabel.Visible = false
			return
		end
		local ok, can, reason = pcall(ModelViewer.CanView, item, true)
		if ok and can then
			ModelViewer.ViewModel(item, false, true)
		else
			statusLabel.Text = "«" .. item.Name .. "» " .. (reason or "no se puede ver en 3D")
			statusLabel.Visible = true
		end
	end
	
	
	ModelViewer.StopViewModel = function(updating)
		if updating then
			local previous = viewportFrame:FindFirstChildOfClass("WorldModel")
			if previous then previous:Destroy() end
		else
			if camera then camera = nil end
			if model then model = nil end
			world = nil
			viewportFrame:ClearAllChildren()
			hidePick()
			stopSound()
			stopAnimation()
			if toolbar then toolbar.Visible = false end
			clearFlat()
			if ModelViewer.ReleaseRender then ModelViewer.ReleaseRender() end
			
			ModelViewer.IsViewing = false
			window:SetTitle("Vista 3D")
			pathLabel.Gui.Text = ""
			if emptyHint then emptyHint.Visible = true end
		end
	end

	ModelViewer.ViewModel = function(item, updating, auto)
		if not item then return end
		if updating and (flatShown or currentTrack) then return end
		ModelViewer.StopViewModel(updating)
		if not updating then viewGeneration += 1 end

		if isFlat(item) then
			if not showFlat(item) then
				Main.Notify(item.Name .. " no tiene nada que mostrar.")
				return
			end
			flatShown = true
			originalModel = item
			emptyHint.Visible = false
			statusLabel.Visible = false
			window:SetTitle(item.Name .. " - Vista previa")
			pathLabel.Gui.Text = "path: " .. getPath(item)
			if not auto then window:Show() end
			ModelViewer.IsViewing = true
			return
		end

		local function cloneKeepingState(source)
			local wasArchivable = source.Archivable
			source.Archivable = true
			local ok, result = pcall(source.Clone, source)
			source.Archivable = wasArchivable
			return ok and result or nil
		end
		
		local target = item
		if item:IsA("Player") then target = item.Character end

		table.clear(cloneMap)
		table.clear(baseTransparency)
		local built
		if target and target ~= workspace and not target:IsA("Terrain") then
			if target:IsA("Model") then
				built = cloneKeepingState(target)
				if built then
					cloneMap[built] = target
					pairClones(target, built)
				end
			end
			if not built or not built:FindFirstChildWhichIsA("BasePart", true) then
				if built then built:Destroy() end
				built = Instance.new("Model")
				local sources = collectDescendants(target, 20000)
				table.insert(sources, 1, target)
				local copied = 0
				for _, source in ipairs(sources) do
					if copied >= 1500 then break end
					if source:IsA("BasePart") and not source:IsA("Terrain") then
						local above, nested = source.Parent, false
						while source ~= target and above do
							if above:IsA("BasePart") then nested = true break end
							if above == target then break end
							above = above.Parent
						end
						if not nested then
							local copy = cloneKeepingState(source)
							if copy then
								cloneMap[copy] = source
								pairClones(source, copy)
								copy.Parent = built
								copied += 1
							end
						end
					end
				end
			end
		end

		if not built or not built:FindFirstChildWhichIsA("BasePart", true) then
			if built then built:Destroy() end
			model = nil
			if not updating then
				if emptyHint then emptyHint.Visible = true end
				Main.Notify(item.Name .. " no tiene partes que se puedan ver en 3D.")
			elseif statusLabel then
				statusLabel.Text = "«" .. item.Name .. "» ya no se puede mostrar (cambió o se destruyó)."
				statusLabel.Visible = true
			end
			return
		end

		model = built
		world = Instance.new("WorldModel")
		model.Parent = world
		world.Parent = viewportFrame
		toolbar.Visible = true
		if ModelViewer.EnsureRender then ModelViewer.EnsureRender() end
		if not updating then
			hidePick()
			stopSound()
			panOffset = Vector3.zero
			local _, yaw = model:GetPivot():ToOrientation()
			frontYaw = yaw
		end
		if emptyHint then emptyHint.Visible = false end
		if statusLabel then statusLabel.Visible = false end
		
		originalModel = item
		
		if model then
			local ok, boxCFrame, boxSize = pcall(model.GetBoundingBox, model)
			if ok then
				modelCenter = boxCFrame.Position
				if not updating then
					fitDistance = math.max(boxSize.Magnitude / 2 / math.sin(math.rad(30)), 2)
					homeDistance = fitDistance
				end
			end
			applyExtras()
		end
		
		if ModelViewer.AutoRefresh and not updating then
			local generation = viewGeneration
			local released = Resources.Generation
			task.spawn(function()
				while model and ModelViewer.AutoRefresh and generation == viewGeneration and released == Resources.Generation do
					
					if not (window.Closed or window.Minimized) then
						ModelViewer.ViewModel(originalModel, true)
					end
					task.wait(1 / ModelViewer.RefreshRate)
				end
			end)
		end
		
		if not updating then
			camera = Instance.new("Camera")
			viewportFrame.CurrentCamera = camera

			camera.Parent = viewportFrame
			camera.FieldOfView = 60
			
			window:SetTitle(item.Name.." - Vista 3D")
			pathLabel.Gui.Text = "path: " .. getPath(originalModel)
			if not auto then window:Show() end
			ModelViewer.IsViewing = true
		end
	end

	ModelViewer.Init = function()
		ModelViewer.ApplyRate()
		window = Lib.Window.new()
		window:SetTitle("Vista 3D")
		window:Resize(350,200)
		ModelViewer.Window =  window
		
		viewportFrame = Instance.new("ViewportFrame")
		viewportFrame.Parent = window.GuiElems.Content
		viewportFrame.BackgroundTransparency = 1
		viewportFrame.Size = UDim2.new(1,0,1,0)

		emptyHint = Instance.new("TextLabel")
		emptyHint.BackgroundTransparency = 1
		emptyHint.Font = Enum.Font.Gotham
		emptyHint.TextSize = 13
		emptyHint.TextWrapped = true
		emptyHint.TextColor3 = Skin.Text
		emptyHint.Text = "Selecciona un modelo, parte, jugador, carpeta con partes, botón o imagen y se mostrará aquí."
		emptyHint.Position = UDim2.new(0,12,0,0)
		emptyHint.Size = UDim2.new(1,-24,1,0)
		emptyHint.Parent = window.GuiElems.Content

		flatHolder = Instance.new("Frame")
		flatHolder.Name = "FlatPreview"
		flatHolder.BackgroundTransparency = 1
		flatHolder.ClipsDescendants = true
		flatHolder.Size = UDim2.new(1,0,1,0)
		flatHolder.Parent = window.GuiElems.Content

		statusLabel = Instance.new("TextLabel")
		statusLabel.BackgroundColor3 = SK(38)
		statusLabel.BackgroundTransparency = 0.2
		statusLabel.BorderSizePixel = 0
		statusLabel.Font = Enum.Font.Gotham
		statusLabel.TextSize = 11
		statusLabel.TextColor3 = Skin.Text
		statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
		statusLabel.Size = UDim2.new(1,-24,0,18)
		statusLabel.Position = UDim2.new(0,2,0,2)
		statusLabel.ZIndex = 3
		statusLabel.Visible = false
		statusLabel.Parent = window.GuiElems.Content

		Explorer.Selection.Changed:Connect(function() ModelViewer.AutoPreview() end)
		window.OnActivate:Connect(function() ModelViewer.AutoPreview() end)
		
		pathLabel = Lib.Label.new()
		pathLabel.Gui.Parent = window.GuiElems.Content
		pathLabel.Gui.AnchorPoint = Vector2.new(0,1)
		pathLabel.Gui.Text = ""
		pathLabel.Gui.TextSize = 12
		pathLabel.Gui.TextTransparency = 0.8
		pathLabel.Gui.Position = UDim2.new(0,1,1,0)
		pathLabel.Gui.Size = UDim2.new(1,-1,0,15)
		pathLabel.Gui.BackgroundTransparency = 1
		
		settingsButton = Instance.new("ImageButton",window.GuiElems.Content)
		settingsButton.AnchorPoint = Vector2.new(1,0)
		settingsButton.BackgroundTransparency = 1
		settingsButton.Size = UDim2.new(0,15,0,15)
		settingsButton.Position = UDim2.new(1,-3,0,3)
		settingsButton.Image = "rbxassetid://6578871732"
		settingsButton.ImageTransparency = 0.5
		if UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
			settingsButton.Visible = true
		else
			settingsButton.Visible = false
		end

		local rotationX, rotationY = math.rad(-15), 0
		local distance = 10
		local dragging = false
		local hovering = false
		local lastpos = Vector2.zero
		local downpos, panMode = nil, false

		local function pick(position)
			if not (model and camera and world) then return end
			local corner, size = viewportFrame.AbsolutePosition, viewportFrame.AbsoluteSize
			local half = math.tan(math.rad(camera.FieldOfView / 2))
			local x = (position.X - corner.X - size.X / 2) / (size.Y / 2) * half
			local y = -(position.Y - corner.Y - size.Y / 2) / (size.Y / 2) * half
			local direction = camera.CFrame:VectorToWorldSpace(Vector3.new(x, y, -1).Unit)
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Include
			params.FilterDescendantsInstances = {model}
			local hit = world:Raycast(camera.CFrame.Position, direction * 15000, params)
			if not hit then return hidePick() end
			local copy = hit.Instance
			pickedObject = cloneMap[copy]
			local shown = pickedObject or copy
			pickInfo.Text = string.format(" %s \u{00b7} %s \u{00b7} Anchored: %s \u{00b7} CanCollide: %s",
				shown.Name, shown.ClassName, shown.Anchored and "s\u{00ed}" or "no", shown.CanCollide and "s\u{00ed}" or "no")
			pickInfo.Visible = true
			pickGo.Visible = pickedObject ~= nil
		end

		viewportFrame.InputBegan:Connect(function(input)
			if not ModelViewer.EnableInputCamera then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				lastpos = input.Position
				downpos = input.Position
			elseif input.KeyCode == Enum.KeyCode.LeftShift then
				ModelViewer.ZoomMultiplier = 10
			end
		end)
		

		viewportFrame.MouseEnter:Connect(function()
			hovering = true
		end)
		viewportFrame.MouseLeave:Connect(function()
			hovering = false
		end)

		viewportFrame.InputEnded:Connect(function(input)
			if not ModelViewer.EnableInputCamera then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
				if downpos and (input.Position - downpos).Magnitude < 8 then pick(input.Position) end
				downpos = nil
			elseif input.KeyCode == Enum.KeyCode.LeftShift then
				ModelViewer.ZoomMultiplier = 2
			end
		end)

		viewportFrame.InputChanged:Connect(function(input)
			if not ModelViewer.EnableInputCamera then return end
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local delta = input.Position - lastpos
				lastpos = input.Position

				if panMode and camera then
					local step = distance / 300
					panOffset += camera.CFrame.UpVector * (delta.Y * step) - camera.CFrame.RightVector * (delta.X * step)
				else
					rotationY -= delta.X * 0.01
					rotationX -= delta.Y * 0.01
					rotationX = math.clamp(rotationX, -math.pi/2 + 0.1, math.pi/2 - 0.1)
				end
			end

			if input.UserInputType == Enum.UserInputType.MouseWheel and hovering then
				distance = math.clamp(distance - (input.Position.Z * ModelViewer.ZoomMultiplier), 0.1, math.huge)
			end
		end)

		local renderConnection
		local function onRender(dt)
			if camera and model and modelCenter and not window.Closed then
				if fitDistance then
					distance = fitDistance
					fitDistance = nil
				end
				if not dragging and ModelViewer.AutoRotate then
					rotationY += ModelViewer.RotationSpeed * dt * 60
				end

				local center = modelCenter + panOffset
				local offset = CFrame.new(0, 0, distance)
				local rotation = CFrame.Angles(0, rotationY, 0) * CFrame.Angles(rotationX, 0, 0)
				local camCF = CFrame.new(center) * rotation * offset
				camera.CFrame = CFrame.lookAt(camCF.Position, center)
			end
		end

		ModelViewer.EnsureRender = function()
			if not renderConnection then
				renderConnection = Resources.Connect(RunService.RenderStepped, onRender)
			end
		end

		ModelViewer.ReleaseRender = function()
			if renderConnection then
				renderConnection:Disconnect()
				renderConnection = nil
			end
		end

		local context = Lib.ContextMenu.new()
		
		local absoluteSize = context.Gui.AbsoluteSize
		context.MaxHeight = (absoluteSize.Y <= 600 and (absoluteSize.Y - 40)) or nil

		context:Register("STOP",{Name = "Dejar de ver", OnClick = function()
			ModelViewer.StopViewModel()
		end})
		context:Register("EXIT",{Name = "Salir", OnClick = function()
			ModelViewer.StopViewModel()
			context:Hide()
			window:Hide()
		end})
		context:Register("COPY_PATH",{Name = "Copiar ruta", OnClick = function()
			if model then
				env.setclipboard(getPath(originalModel))
			end
		end})
		context:Register("REFRESH",{Name = "Actualizar", OnClick = function()
			if originalModel then
				ModelViewer.ViewModel(originalModel)
			end
		end})
		context:Register("ENABLE_AUTO_REFRESH",{Name = "Activar actualización automática", OnClick = function()
			if originalModel then
				ModelViewer.AutoRefresh = true
				ModelViewer.ViewModel(originalModel)
			end
		end})
		context:Register("DISABLE_AUTO_REFRESH",{Name = "Desactivar actualización automática", OnClick = function()
			if originalModel then
				ModelViewer.AutoRefresh = false
				ModelViewer.ViewModel(originalModel)
			end
		end})
		context:Register("SAVE_INST",{Name = "Guardar en archivo", OnClick = function()
			if model then
				Lib.SaveAsPrompt("Place_"..game.PlaceId.."_"..originalModel.Name.."_"..os.time(), function(filename)
					window:SetTitle(originalModel.Name.." - Vista 3D - Guardando")	
					
					local success, result = pcall(env.saveinstance,
					originalModel, filename,
						Apps.SaveInstance.BuildArgs({RemovePlayerCharacters = false})
					)
					
					if success then
						window:SetTitle(originalModel.Name.." - Vista 3D - Guardado")
						Main.Notify("Modelo guardado.", "ok")
						context:Hide()
						task.wait(5)
						if model then
							window:SetTitle(originalModel.Name.." - Vista 3D")
						end
					else
						window:SetTitle(originalModel.Name.." - Vista 3D - Error")
						Main.Notify("No se pudo guardar el modelo: " .. tostring(result):sub(1, 120), "error")
						context:Hide()
						task.wait(5)
						if model then
							window:SetTitle(originalModel.Name.." - Vista 3D")
						end
					end
				end)
			end
		end})
		
		context:Register("ENABLE_AUTO_ROTATE",{Name = "Activar giro automático", OnClick = function()
			ModelViewer.AutoRotate = true
			
		end})
		context:Register("DISABLE_AUTO_ROTATE",{Name = "Desactivar giro automático", OnClick = function()
			ModelViewer.AutoRotate = false
		end})
		context:Register("LOCK_CAM",{Name = "Bloquear cámara", OnClick = function()
			ModelViewer.EnableInputCamera = false
		end})
		context:Register("UNLOCK_CAM",{Name = "Desbloquear cámara", OnClick = function()
			ModelViewer.EnableInputCamera = true
		end})
		
		context:Register("ZOOM_IN",{Name = "Acercar", OnClick = function()
			distance = math.clamp(distance - (ModelViewer.ZoomMultiplier * 2), 2, math.huge)
		end})
		
		context:Register("ZOOM_OUT",{Name = "Alejar", OnClick = function()
			distance = math.clamp(distance + (ModelViewer.ZoomMultiplier * 2), 2, math.huge)
		end})
		
		viewportFrame.Size = UDim2.new(1, 0, 1, -30)
		flatHolder.Size = UDim2.new(1, 0, 1, -30)
		pathLabel.Gui.Position = UDim2.new(0, 1, 1, -30)

		toolbar = Instance.new("ScrollingFrame")
		toolbar.Name = "Tools"
		toolbar.Position = UDim2.new(0, 0, 1, -30)
		toolbar.Size = UDim2.new(1, 0, 0, 30)
		toolbar.BackgroundColor3 = SK(38)
		toolbar.BorderSizePixel = 0
		toolbar.ScrollBarThickness = 2
		toolbar.ScrollingDirection = Enum.ScrollingDirection.X
		toolbar.Visible = false
		toolbar.ZIndex = 4
		toolbar.Parent = window.GuiElems.Content

		local nextX = 3
		local function button(text, width, action)
			local b = Instance.new("TextButton")
			b.Position = UDim2.new(0, nextX, 0, 2)
			b.Size = UDim2.new(0, width, 0, 24)
			b.BackgroundColor3 = SK(60)
			b.BorderSizePixel = 0
			b.Font = Enum.Font.Gotham
			b.TextSize = 11
			b.TextColor3 = Skin.Text
			b.Text = text
			b.ZIndex = 5
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 5)
			corner.Parent = b
			b.Activated:Connect(function() action(b) end)
			b.Parent = toolbar
			nextX += width + 4
			toolbar.CanvasSize = UDim2.new(0, nextX, 0, 0)
			return b
		end

		local function paintToggle(b, on)
			b.BackgroundColor3 = on and Skin.Accent or SK(60)
		end

		local angle = 0
		button("Centrar", 54, function()
			panOffset = Vector3.zero
			distance = homeDistance
			rotationX, rotationY = math.rad(-15), frontYaw + math.pi
		end)
		button("\u{00c1}ngulo", 92, function(b)
			local views = {
				{"Frente", 0, math.pi},
				{"Lado", 0, math.pi / 2},
				{"Arriba", -(math.pi / 2 - 0.1), math.pi},
				{"Perspectiva", math.rad(-25), math.pi * 0.75},
			}
			angle = angle % #views + 1
			local view = views[angle]
			ModelViewer.AutoRotate = false
			rotationX, rotationY = view[2], frontYaw + view[3]
			b.Text = view[1]
		end)
		button("Girar", 56, function(b)
			panMode = not panMode
			if panMode then ModelViewer.AutoRotate = false end
			b.Text = panMode and "Mover" or "Girar"
			paintToggle(b, panMode)
		end)
		button("+", 30, function() distance = math.max(distance * 0.8, 0.5) end)
		button("-", 30, function() distance = distance * 1.25 end)
		button("Rayos X", 58, function(b) showXray = not showXray paintToggle(b, showXray) applyExtras() end)
		button("Caja", 40, function(b) showBox = not showBox paintToggle(b, showBox) applyExtras() end)
		button("Ejes", 40, function(b) showAxes = not showAxes paintToggle(b, showAxes) applyExtras() end)

		local background = 0
		button("Fondo", 48, function()
			local colors = {Color3.fromRGB(8, 8, 10), Color3.fromRGB(120, 120, 125), Color3.fromRGB(235, 235, 240)}
			background = (background + 1) % (#colors + 1)
			viewportFrame.BackgroundTransparency = background == 0 and 1 or 0
			if background > 0 then viewportFrame.BackgroundColor3 = colors[background] end
		end)
		local light = 1
		button("Luz", 38, function()
			local levels = {{200, 140}, {255, 255}, {90, 90}}
			light = light % #levels + 1
			local a, l = levels[light][1], levels[light][2]
			viewportFrame.Ambient = Color3.fromRGB(a, a, a)
			viewportFrame.LightColor = Color3.fromRGB(l, l, l)
		end)

		local function shownInstance()
			local item = originalModel
			if item and item:IsA("Player") then item = item.Character end
			return item
		end

		button("Ver en juego", 80, function(b)
			local gameCamera = workspace.CurrentCamera
			if spectating then
				local character = service.Players.LocalPlayer.Character
				local previous = spectating.Parent and spectating or (character and character:FindFirstChildOfClass("Humanoid"))
				if previous then gameCamera.CameraSubject = previous end
				spectating = nil
				paintToggle(b, false)
				return
			end
			local item = shownInstance()
			if not item then return end
			local subject = item:FindFirstChildOfClass("Humanoid") or (item:IsA("BasePart") and item) or item:FindFirstChildWhichIsA("BasePart", true)
			if not subject then return end
			spectating = gameCamera.CameraSubject
			gameCamera.CameraSubject = subject
			paintToggle(b, true)
		end)
		button("Ir all\u{00ed}", 46, function()
			local item = shownInstance()
			local character = service.Players.LocalPlayer.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if not (item and root and model and modelCenter) then return end
			local position
			if item:IsA("Model") then position = item:GetPivot().Position
			elseif item:IsA("BasePart") then position = item.Position
			else
				local part = item:FindFirstChildWhichIsA("BasePart", true)
				position = part and part.Position
			end
			if position then root.CFrame = CFrame.new(position + Vector3.new(0, 5, 0)) end
		end)
		button("Ruta", 40, function()
			if originalModel and env.setclipboard then
				env.setclipboard(getPath(originalModel))
				Main.Notify("Ruta copiada.", "ok")
			end
		end)
		button("Sonido", 50, function(b)
			if playingSound then stopSound() paintToggle(b, false) return end
			local item = shownInstance()
			local source = item and item:FindFirstChildWhichIsA("Sound", true)
			if not source then Main.Notify("Este objeto no tiene sonidos.") return end
			local ok, copy = pcall(source.Clone, source)
			if not ok or not copy then return end
			playingSound = copy
			copy.Parent = game:GetService("SoundService")
			copy:Play()
			paintToggle(b, true)
			copy.Ended:Connect(function() stopSound() paintToggle(b, false) end)
			copy.Destroying:Connect(function() paintToggle(b, false) end)
		end)
		animationButton = button("Animaci\u{00f3}n", 66, function()
			if currentTrack then return stopAnimation() end
			local item = shownInstance()
			if not item or not model then return end
			local rows = listAnimations(item)
			if #rows == 0 then return Main.Notify("No encontr\u{00e9} animaciones en este objeto.") end
			Explorer.ShowListPopup({
				Title = "Animaciones",
				Rows = rows,
				OnPick = function(row) playAnimation(row.Id) end
			})
		end)
		button("Guardar", 56, function()
			local item = context.Registered["SAVE_INST"]
			if item and env.saveinstance then item.OnClick() else Main.Notify("Tu ejecutor no permite guardar modelos.") end
		end)

		pickInfo = Instance.new("TextLabel")
		pickInfo.Position = UDim2.new(0, 0, 1, -54)
		pickInfo.Size = UDim2.new(1, -44, 0, 24)
		pickInfo.BackgroundColor3 = SK(38)
		pickInfo.BorderSizePixel = 0
		pickInfo.Font = Enum.Font.Gotham
		pickInfo.TextSize = 11
		pickInfo.TextColor3 = Skin.Text
		pickInfo.TextXAlignment = Enum.TextXAlignment.Left
		pickInfo.TextTruncate = Enum.TextTruncate.AtEnd
		pickInfo.ZIndex = 4
		pickInfo.Visible = false
		pickInfo.Parent = window.GuiElems.Content

		pickGo = Instance.new("TextButton")
		pickGo.Position = UDim2.new(1, -44, 1, -54)
		pickGo.Size = UDim2.new(0, 44, 0, 24)
		pickGo.BackgroundColor3 = Skin.Accent
		pickGo.BorderSizePixel = 0
		pickGo.Font = Enum.Font.GothamBold
		pickGo.TextSize = 11
		pickGo.TextColor3 = Color3.new(1, 1, 1)
		pickGo.Text = "Ir"
		pickGo.ZIndex = 4
		pickGo.Visible = false
		pickGo.Parent = window.GuiElems.Content
		pickGo.Activated:Connect(function()
			if not pickedObject then return end
			ignoreSelect = pickedObject
			if not Explorer.GoToInstance(pickedObject) then
				Main.Notify("Esa parte ya no est\u{00e1} en el \u{00e1}rbol.")
			end
		end)

		local function ShowContext()
			context:Clear()

			context:AddRegistered("STOP", not ModelViewer.IsViewing)	
			context:AddRegistered("REFRESH", not ModelViewer.IsViewing)
			context:AddRegistered("COPY_PATH", not ModelViewer.IsViewing)
			context:AddRegistered("SAVE_INST", not ModelViewer.IsViewing)
			context:AddDivider()
			
			if env.isonmobile then
				context:AddRegistered("ZOOM_IN")
				context:AddRegistered("ZOOM_OUT")
				context:AddDivider()
			end

			if ModelViewer.AutoRotate then
				context:AddRegistered("DISABLE_AUTO_ROTATE")
			else
				context:AddRegistered("ENABLE_AUTO_ROTATE")
			end
			if ModelViewer.AutoRefresh then
				context:AddRegistered("DISABLE_AUTO_REFRESH")
			else
				context:AddRegistered("ENABLE_AUTO_REFRESH")
			end
			if ModelViewer.EnableInputCamera then
				context:AddRegistered("LOCK_CAM")
			else
				context:AddRegistered("UNLOCK_CAM")
			end

			context:AddDivider()

			context:AddRegistered("EXIT")

			context:Show()
		end
		
		local function HideContext()
			context:Hide()
		end
		
		viewportFrame.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton2 then
				ShowContext()
			elseif input.UserInputType == Enum.UserInputType.MouseButton1 and Lib.CheckMouseInGui(context.Gui) then
				HideContext()
			end
		end)
		settingsButton.MouseButton1Click:Connect(function()
			ShowContext()
		end)
	end

	return ModelViewer
end

if gethsfuncs then
	_G.moduleData = {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
else
	return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end
end,
["Properties"] = function()

local Main,Lib,Apps,Settings
local Explorer, Properties, ScriptViewer, Notebook
local API,RMD,env,service,plr,create,createSimple

local function initDeps(data)
	Main = data.Main
	Lib = data.Lib
	Apps = data.Apps
	Settings = data.Settings

	API = data.API
	RMD = data.RMD
	env = data.env
	service = data.service
	plr = data.plr
	create = data.create
	createSimple = data.createSimple
end

local function initAfterMain()
	Explorer = Apps.Explorer
	Properties = Apps.Properties
	ScriptViewer = Apps.ScriptViewer
	Notebook = Apps.Notebook
end

local function main()
	local Properties = {}

	local window, toolBar, propsFrame
	local scrollV, scrollH
	local categoryOrder
	local props,viewList,expanded,indexableProps,propEntries,autoUpdateObjs = {},{},{},{},{},{}
	local inputBox,inputTextBox,inputProp
	local checkboxes,propCons = {},{}
	local table,string = table,string
	local getPropChangedSignal = game.GetPropertyChangedSignal
	local getAttributeChangedSignal = game.GetAttributeChangedSignal
	local isa = game.IsA
	local getAttribute = game.GetAttribute
	local setAttribute = game.SetAttribute

	Properties.GuiElems = {}
	Properties.Index = 0
	Properties.ViewWidth = 0
	Properties.MinInputWidth = 100
	Properties.EntryIndent = 16
	Properties.EntryOffset = 4
	Properties.NameWidthCache = {}
	Properties.SubPropCache = {}
	Properties.ClassLists = {}
	Properties.SearchText = ""

	Properties.AddAttributeProp = {Category = "Attributes", Class = "", Name = "", SpecialRow = "AddAttribute", Tags = {}}
	Properties.SoundPreviewProp = {Category = "Data", ValueType = {Name = "SoundPlayer"}, Class = "Sound", Name = "Preview", Tags = {}}

	Properties.IgnoreProps = {
		["DataModel"] = {
			["PrivateServerId"] = true,
			["PrivateServerOwnerId"] = true,
			["VIPServerId"] = true,
			["VIPServerOwnerId"] = true
		}
	}

	Properties.ExpandableTypes = {
		["Vector2"] = true,
		["Vector3"] = true,
		["UDim"] = true,
		["UDim2"] = true,
		["CFrame"] = true,
		["Rect"] = true,
		["PhysicalProperties"] = true,
		["Ray"] = true,
		["NumberRange"] = true,
		["Faces"] = true,
		["Axes"] = true,
	}

	Properties.ExpandableProps = {
		["Sound.SoundId"] = true
	}

	Properties.CollapsedCategories = {
		["Surface Inputs"] = true,
		["Surface"] = true
	}

	Properties.ConflictSubProps = {
		["Vector2"] = {"X","Y"},
		["Vector3"] = {"X","Y","Z"},
		["UDim"] = {"Scale","Offset"},
		["UDim2"] = {"X","X.Scale","X.Offset","Y","Y.Scale","Y.Offset"},
		["CFrame"] = {"Position","Position.X","Position.Y","Position.Z",
			"RightVector","RightVector.X","RightVector.Y","RightVector.Z",
			"UpVector","UpVector.X","UpVector.Y","UpVector.Z",
			"LookVector","LookVector.X","LookVector.Y","LookVector.Z"},
		["Rect"] = {"Min.X","Min.Y","Max.X","Max.Y"},
		["PhysicalProperties"] = {"Density","Elasticity","ElasticityWeight","Friction","FrictionWeight"},
		["Ray"] = {"Origin","Origin.X","Origin.Y","Origin.Z","Direction","Direction.X","Direction.Y","Direction.Z"},
		["NumberRange"] = {"Min","Max"},
		["Faces"] = {"Back","Bottom","Front","Left","Right","Top"},
		["Axes"] = {"X","Y","Z"}
	}

	Properties.ConflictIgnore = {
		["BasePart"] = {
			["ResizableFaces"] = true
		}
	}

	Properties.RoundableTypes = {
		["float"] = true,
		["double"] = true,
		["Color3"] = true,
		["UDim"] = true,
		["UDim2"] = true,
		["Vector2"] = true,
		["Vector3"] = true,
		["NumberRange"] = true,
		["Rect"] = true,
		["NumberSequence"] = true,
		["ColorSequence"] = true,
		["Ray"] = true,
		["CFrame"] = true
	}

	Properties.TypeNameConvert = {
		["number"] = "double",
		["boolean"] = "bool"
	}

	Properties.ToNumberTypes = {
		["int"] = true,
		["int64"] = true,
		["float"] = true,
		["double"] = true
	}

	Properties.DefaultPropValue = {
		string = "",
		bool = false,
		double = 0,
		UDim = UDim.new(0,0),
		UDim2 = UDim2.new(0,0,0,0),
		BrickColor = BrickColor.new("Medium stone grey"),
		Color3 = Color3.new(1,1,1),
		Vector2 = Vector2.new(0,0),
		Vector3 = Vector3.new(0,0,0),
		NumberSequence = NumberSequence.new(1),
		ColorSequence = ColorSequence.new(Color3.new(1,1,1)),
		NumberRange = NumberRange.new(0),
		Rect = Rect.new(0,0,0,0)
	}

	Properties.AllowedAttributeTypes = {"string","boolean","number","UDim","UDim2","BrickColor","Color3","Vector2","Vector3","NumberSequence","ColorSequence","NumberRange","Rect"}

	local function parseNumbers(str,count)
		local vals = str:gsub("[{}]",""):split(",")
		if #vals < count then return nil end
		for i = 1,#vals do
			vals[i] = tonumber(vals[i])
			if not vals[i] then return nil end
		end
		return vals
	end

	Properties.StringToValue = function(prop,str)
		local typeData = prop.ValueType
		local typeName = typeData.Name

		if typeName == "string" or typeName == "Content" then
			return str
		elseif Properties.ToNumberTypes[typeName] then
			return tonumber(str)
		elseif typeName == "Vector2" then
			local vals = str:split(",")
			local x,y = tonumber(vals[1]),tonumber(vals[2])
			if x and y and #vals >= 2 then return Vector2.new(x,y) end
		elseif typeName == "Vector3" then
			local vals = str:split(",")
			local x,y,z = tonumber(vals[1]),tonumber(vals[2]),tonumber(vals[3])
			if x and y and z and #vals >= 3 then return Vector3.new(x,y,z) end
		elseif typeName == "UDim" then
			local vals = str:split(",")
			local scale,offset = tonumber(vals[1]),tonumber(vals[2])
			if scale and offset and #vals >= 2 then return UDim.new(scale,offset) end
		elseif typeName == "UDim2" then
			local vals = str:gsub("[{}]",""):split(",")
			local xScale,xOffset,yScale,yOffset = tonumber(vals[1]),tonumber(vals[2]),tonumber(vals[3]),tonumber(vals[4])
			if xScale and xOffset and yScale and yOffset and #vals >= 4 then return UDim2.new(xScale,xOffset,yScale,yOffset) end
		elseif typeName == "CFrame" then
			local vals = parseNumbers(str,12)
			if vals then return CFrame.new(unpack(vals,1,12)) end
		elseif typeName == "Rect" then
			local vals = parseNumbers(str,4)
			if vals then return Rect.new(unpack(vals,1,4)) end
		elseif typeName == "Ray" then
			local vals = parseNumbers(str,6)
			if vals then return Ray.new(Vector3.new(unpack(vals,1,3)),Vector3.new(unpack(vals,4,6))) end
		elseif typeName == "NumberRange" then
			local vals = parseNumbers(str,1)
			if vals then
				local s,result = pcall(NumberRange.new,unpack(vals,1,2))
				if s then return result end
			end
		elseif typeName == "Color3" then
			local vals = parseNumbers(str,3)
			if vals then return Color3.fromRGB(unpack(vals,1,3)) end
		end

		return nil
	end

	Properties.ValueToString = function(prop,val)
		local typeData = prop.ValueType
		local typeName = typeData.Name

		if typeName == "Color3" then
			return Lib.ColorToBytes(val)
		elseif typeName == "NumberRange" then
			return val.Min..", "..val.Max
		end

		return tostring(val)
	end

	Properties.GetIndexableProps = function(obj,classData)
		if not Main.Elevated then
			if not pcall(function() return obj.ClassName end) then return nil end
		end

		local ignoreProps = Properties.IgnoreProps[classData.Name] or {}

		local result = {}
		local count = 1
		local props = classData.Properties
		for i = 1,#props do
			local prop = props[i]
			if not ignoreProps[prop.Name] then
				local s = pcall(function() return obj[prop.Name] end)
				if s then
					result[count] = prop
					count = count + 1
				end
			end
		end

		return result
	end

	Properties.FindFirstObjWhichIsA = function(class)
		local classList = Properties.ClassLists[class] or {}
		if classList and #classList > 0 then
			return classList[1]
		end

		return nil
	end

	Properties.ComputeConflicts = function(p)
		local maxConflictCheck = Settings.Properties.MaxConflictCheck
		local sList = Explorer.Selection.List
		local classLists = Properties.ClassLists
		local stringSplit = string.split
		local t_clear = table.clear
		local conflictIgnore = Properties.ConflictIgnore
		local conflictMap = {}
		local propList = p and {p} or props

		if p then
			local gName = p.Class.."."..p.Name
			autoUpdateObjs[gName] = nil
			local subProps = Properties.ConflictSubProps[p.ValueType.Name] or {}
			for i = 1,#subProps do
				autoUpdateObjs[gName.."."..subProps[i]] = nil
			end
		else
			table.clear(autoUpdateObjs)
		end

		if #sList > 0 then
			for i = 1,#propList do
				local prop = propList[i]
				local propName,propClass = prop.Name,prop.Class
				local typeData = prop.RootType or prop.ValueType
				local typeName = typeData.Name
				local attributeName = prop.AttributeName
				local gName = propClass.."."..propName

				local checked = 0
				local subProps = Properties.ConflictSubProps[typeName] or {}
				local subPropCount = #subProps
				local toCheck = subPropCount + 1
				local conflictsFound = 0
				local indexNames = {}
				local ignored = conflictIgnore[propClass] and conflictIgnore[propClass][propName]
				local truthyCheck = (typeName == "PhysicalProperties")
				local isAttribute = prop.IsAttribute
				local isMultiType = prop.MultiType

				t_clear(conflictMap)

				if not isMultiType then
					local firstVal,firstObj,firstSet
					local classList = classLists[prop.Class] or {}
					for c = 1,#classList do
						local obj = classList[c]
						if not firstSet then
							if isAttribute then
								firstVal = getAttribute(obj,attributeName)
								if firstVal ~= nil then
									firstObj = obj
									firstSet = true
								end
							else
								firstVal = obj[propName]
								firstObj = obj
								firstSet = true
							end
							if ignored then break end
						else
							local propVal,skip
							if isAttribute then
								propVal = getAttribute(obj,attributeName)
								if propVal == nil then skip = true end
							else
								propVal = obj[propName]
							end

							if not skip then
								if not conflictMap[1] then
									if truthyCheck then
										if (firstVal and true or false) ~= (propVal and true or false) then
											conflictMap[1] = true
											conflictsFound = conflictsFound + 1
										end
									elseif firstVal ~= propVal then
										conflictMap[1] = true
										conflictsFound = conflictsFound + 1
									end
								end

								if subPropCount > 0 then
									for sPropInd = 1,subPropCount do
										local indexes = indexNames[sPropInd]
										if not indexes then indexes = stringSplit(subProps[sPropInd],".") indexNames[sPropInd] = indexes end

										local firstValSub = firstVal
										local propValSub = propVal

										for j = 1,#indexes do
											if not firstValSub or not propValSub then break end
											local indexName = indexes[j]
											firstValSub = firstValSub[indexName]
											propValSub = propValSub[indexName]
										end

										local mapInd = sPropInd + 1
										if not conflictMap[mapInd] and firstValSub ~= propValSub then
											conflictMap[mapInd] = true
											conflictsFound = conflictsFound + 1
										end
									end
								end

								if conflictsFound == toCheck then break end
							end
						end

						checked = checked + 1
						if checked == maxConflictCheck then break end
					end

					if not conflictMap[1] then autoUpdateObjs[gName] = firstObj end
					for sPropInd = 1,subPropCount do
						if not conflictMap[sPropInd+1] then
							autoUpdateObjs[gName.."."..subProps[sPropInd]] = firstObj
						end
					end
				end
			end
		end

		if p then
			Properties.Refresh()
		end
	end

	Properties.ShowExplorerProps = function()
		local maxConflictCheck = Settings.Properties.MaxConflictCheck
		local sList = Explorer.Selection.List
		local foundClasses = {}
		local propCount = 1
		local elevated = Main.Elevated
		local showDeprecated,showHidden = Settings.Properties.ShowDeprecated,Settings.Properties.ShowHidden
		local Classes = API.Classes
		local classLists = {}
		local lower = string.lower
		local RMDCustomOrders = RMD.PropertyOrders
		local getAttributes = game.GetAttributes
		local maxAttrs = Settings.Properties.MaxAttributes
		local showingAttrs = Settings.Properties.ShowAttributes
		local foundAttrs = {}
		local attrCount = 0
		local typeof = typeof
		local typeNameConvert = Properties.TypeNameConvert

		table.clear(props)

		for i = 1,#sList do
			local node = sList[i]
			local obj = node.Obj
			local class = node.Class
			if not class then class = obj.ClassName node.Class = class end

			local apiClass = Classes[class]
			while apiClass do
				local APIClassName = apiClass.Name
				if not foundClasses[APIClassName] then
					local apiProps = indexableProps[APIClassName]
					if not apiProps then apiProps = Properties.GetIndexableProps(obj,apiClass) indexableProps[APIClassName] = apiProps end

					for i = 1,#apiProps do
						local prop = apiProps[i]
						local tags = prop.Tags
						if (not tags.Deprecated or showDeprecated) and (not tags.Hidden or showHidden) then
							props[propCount] = prop
							propCount = propCount + 1
						end
					end
					foundClasses[APIClassName] = true
				end

				local classList = classLists[APIClassName]
				if not classList then classList = {} classLists[APIClassName] = classList end
				classList[#classList+1] = obj

				apiClass = apiClass.Superclass
			end

			if showingAttrs and attrCount < maxAttrs then
				local attrs = getAttributes(obj)
				for name,val in pairs(attrs) do
					local typ = typeof(val)
					if not foundAttrs[name] then
						local category = (typ == "Instance" and "Class") or (typ == "EnumItem" and "Enum") or "Other"
						local valType = {Name = typeNameConvert[typ] or typ, Category = category}
						local attrProp = {IsAttribute = true, Name = "ATTR_"..name, AttributeName = name, DisplayName = name, Class = "Instance", ValueType = valType, Category = "Attributes", Tags = {}}
						props[propCount] = attrProp
						propCount = propCount + 1
						attrCount = attrCount + 1
						foundAttrs[name] = {typ,attrProp}
						if attrCount == maxAttrs then break end
					elseif foundAttrs[name][1] ~= typ then
						foundAttrs[name][2].MultiType = true
						foundAttrs[name][2].Tags.ReadOnly = true
						foundAttrs[name][2].ValueType = {Name = "string"}
					end
				end
			end
		end

		table.sort(props,function(a,b)
			if a.Category ~= b.Category then
				return (categoryOrder[a.Category] or 9999) < (categoryOrder[b.Category] or 9999)
			else
				local aOrder = (RMDCustomOrders[a.Class] and RMDCustomOrders[a.Class][a.Name]) or 9999999
				local bOrder = (RMDCustomOrders[b.Class] and RMDCustomOrders[b.Class][b.Name]) or 9999999
				if aOrder ~= bOrder then
					return aOrder < bOrder
				else
					return lower(a.Name) < lower(b.Name)
				end
			end
		end)

		Properties.ClassLists = classLists
		Properties.ComputeConflicts()
		if #props > 0 then
			props[#props+1] = Properties.AddAttributeProp
		end

		Properties.Update()
		Properties.Refresh()
	end

	Properties.UpdateView = function()
		local maxEntries = math.ceil(propsFrame.AbsoluteSize.Y / 23)
		local maxX = propsFrame.AbsoluteSize.X
		local totalWidth = Properties.ViewWidth + Properties.MinInputWidth

		scrollV.VisibleSpace = maxEntries
		scrollV.TotalSpace = #viewList + 1
		scrollH.VisibleSpace = maxX
		scrollH.TotalSpace = totalWidth

		scrollV.Gui.Visible = #viewList + 1 > maxEntries
		scrollH.Gui.Visible = Settings.Properties.ScaleType == 0 and totalWidth > maxX

		local oldSize = propsFrame.Size
		propsFrame.Size = UDim2.new(1,(scrollV.Gui.Visible and -16 or 0),1,(scrollH.Gui.Visible and -39 or -23))
		if oldSize ~= propsFrame.Size then
			Properties.UpdateView()
		else
			scrollV:Update()
			scrollH:Update()

			if scrollV.Gui.Visible and scrollH.Gui.Visible then
				scrollV.Gui.Size = UDim2.new(0,16,1,-39)
				scrollH.Gui.Size = UDim2.new(1,-16,0,16)
				Properties.Window.GuiElems.Content.ScrollCorner.Visible = true
			else
				scrollV.Gui.Size = UDim2.new(0,16,1,-23)
				scrollH.Gui.Size = UDim2.new(1,0,0,16)
				Properties.Window.GuiElems.Content.ScrollCorner.Visible = false
			end

			Properties.Index = scrollV.Index
		end
	end

	Properties.MakeSubProp = function(prop,subName,valueType,displayName)
		local subProp = {}
		for i,v in pairs(prop) do
			subProp[i] = v
		end
		subProp.RootType = subProp.RootType or subProp.ValueType
		subProp.ValueType = valueType
		subProp.SubName = subProp.SubName and (subProp.SubName..subName) or subName
		subProp.DisplayName = displayName

		return subProp
	end

	Properties.GetExpandedProps = function(prop)
		local result = {}
		local typeData = prop.ValueType
		local typeName = typeData.Name
		local makeSubProp = Properties.MakeSubProp

		if typeName == "Vector2" then
			result[1] = makeSubProp(prop,".X",{Name = "float"})
			result[2] = makeSubProp(prop,".Y",{Name = "float"})
		elseif typeName == "Vector3" then
			result[1] = makeSubProp(prop,".X",{Name = "float"})
			result[2] = makeSubProp(prop,".Y",{Name = "float"})
			result[3] = makeSubProp(prop,".Z",{Name = "float"})
		elseif typeName == "CFrame" then
			result[1] = makeSubProp(prop,".Position",{Name = "Vector3"})
			result[2] = makeSubProp(prop,".RightVector",{Name = "Vector3"})
			result[3] = makeSubProp(prop,".UpVector",{Name = "Vector3"})
			result[4] = makeSubProp(prop,".LookVector",{Name = "Vector3"})
		elseif typeName == "UDim" then
			result[1] = makeSubProp(prop,".Scale",{Name = "float"})
			result[2] = makeSubProp(prop,".Offset",{Name = "int"})
		elseif typeName == "UDim2" then
			result[1] = makeSubProp(prop,".X",{Name = "UDim"})
			result[2] = makeSubProp(prop,".Y",{Name = "UDim"})
		elseif typeName == "Rect" then
			result[1] = makeSubProp(prop,".Min.X",{Name = "float"},"X0")
			result[2] = makeSubProp(prop,".Min.Y",{Name = "float"},"Y0")
			result[3] = makeSubProp(prop,".Max.X",{Name = "float"},"X1")
			result[4] = makeSubProp(prop,".Max.Y",{Name = "float"},"Y1")
		elseif typeName == "PhysicalProperties" then
			result[1] = makeSubProp(prop,".Density",{Name = "float"})
			result[2] = makeSubProp(prop,".Elasticity",{Name = "float"})
			result[3] = makeSubProp(prop,".ElasticityWeight",{Name = "float"})
			result[4] = makeSubProp(prop,".Friction",{Name = "float"})
			result[5] = makeSubProp(prop,".FrictionWeight",{Name = "float"})
		elseif typeName == "Ray" then
			result[1] = makeSubProp(prop,".Origin",{Name = "Vector3"})
			result[2] = makeSubProp(prop,".Direction",{Name = "Vector3"})
		elseif typeName == "NumberRange" then
			result[1] = makeSubProp(prop,".Min",{Name = "float"})
			result[2] = makeSubProp(prop,".Max",{Name = "float"})
		elseif typeName == "Faces" then
			result[1] = makeSubProp(prop,".Back",{Name = "bool"})
			result[2] = makeSubProp(prop,".Bottom",{Name = "bool"})
			result[3] = makeSubProp(prop,".Front",{Name = "bool"})
			result[4] = makeSubProp(prop,".Left",{Name = "bool"})
			result[5] = makeSubProp(prop,".Right",{Name = "bool"})
			result[6] = makeSubProp(prop,".Top",{Name = "bool"})
		elseif typeName == "Axes" then
			result[1] = makeSubProp(prop,".X",{Name = "bool"})
			result[2] = makeSubProp(prop,".Y",{Name = "bool"})
			result[3] = makeSubProp(prop,".Z",{Name = "bool"})
		end

		if prop.Name == "SoundId" and prop.Class == "Sound" then
			result[1] = Properties.SoundPreviewProp
		end

		return result
	end

	Properties.Update = function()
		table.clear(viewList)

		local nameWidthCache = Properties.NameWidthCache
		local lastCategory
		local count = 1
		local maxWidth,maxDepth = 0,1

		local textServ = service.TextService
		local getTextSize = textServ.GetTextSize
		local font = Enum.Font.SourceSans
		local size = Vector2.new(math.huge,20)
		local stringSplit = string.split
		local entryIndent = Properties.EntryIndent
		local isFirstScaleType = Settings.Properties.ScaleType == 0
		local find,lower = string.find,string.lower
		local searchText = (#Properties.SearchText > 0 and lower(Properties.SearchText))

		local function recur(props,depth)
			for i = 1,#props do
				local prop = props[i]
				local propName = prop.Name
				local subName = prop.SubName
				local category = prop.Category

				local visible
				if searchText and depth == 1 then
					if find(lower(propName),searchText,1,true) then
						visible = true
					end
				else
					visible = true
				end

				if visible and lastCategory ~= category then
					viewList[count] = {CategoryName = category}
					count = count + 1
					lastCategory = category
				end

				if (expanded["CAT_"..category] and visible) or prop.SpecialRow then
					if depth > 1 then prop.Depth = depth if depth > maxDepth then maxDepth = depth end end

					if isFirstScaleType then
						local nameArr = subName and stringSplit(subName,".")
						local displayName = prop.DisplayName or (nameArr and nameArr[#nameArr]) or propName

						local nameWidth = nameWidthCache[displayName]
						if not nameWidth then nameWidth = getTextSize(textServ,displayName,14,font,size).X nameWidthCache[displayName] = nameWidth end

						local totalWidth = nameWidth + entryIndent*depth
						if totalWidth > maxWidth then
							maxWidth = totalWidth
						end
					end

					viewList[count] = prop
					count = count + 1

					local fullName = prop.Class.."."..prop.Name..(prop.SubName or "")
					if expanded[fullName] then
						local nextDepth = depth+1
						local expandedProps = Properties.GetExpandedProps(prop)
						if #expandedProps > 0 then
							recur(expandedProps,nextDepth)
						end
					end
				end
			end
		end
		recur(props,1)

		inputProp = nil
		Properties.ViewWidth = maxWidth + 9 + Properties.EntryOffset
		Properties.UpdateView()
	end

	Properties.Swiped = false

	local function onTap(button, action)
		button.Activated:Connect(function()
			if not Properties.Swiped then action() end
		end)
	end

	Properties.InitSwipe = function()
		local input_ = service.UserInputService
		local tracking, start, startV, startH

		Resources.Connect(input_.InputBegan, function(input)
			local kind = input.UserInputType
			if kind == Enum.UserInputType.MouseButton1 then Properties.Swiped = false end
			if kind ~= Enum.UserInputType.Touch then return end
			Properties.Swiped = false
			tracking = nil

			if window.Closed or window.Minimized then return end
			if Properties.ViewKey and Properties.ViewKey ~= "props" then return end
			if Explorer.Popup or Explorer.QuickActions then return end

			local corner, size = propsFrame.AbsolutePosition, propsFrame.AbsoluteSize
			local x, y = input.Position.X, input.Position.Y
			if x < corner.X or x > corner.X + size.X or y < corner.Y or y > corner.Y + size.Y then return end
			if not Lib.ClaimGesture("props") then return end

			tracking, start = input, input.Position
			startV, startH = scrollV.Index, scrollH.Index
		end)

		Resources.Connect(input_.InputChanged, function(input)
			if input ~= tracking then return end
			local delta = input.Position - start
			if not Properties.Swiped and delta.Magnitude < 10 then return end
			Properties.Swiped = true
			scrollV:ScrollTo(startV - math.floor(delta.Y / 23 + 0.5))
			if scrollH.Gui.Visible then scrollH:ScrollTo(startH - math.floor(delta.X)) end
		end)

		Resources.Connect(input_.InputEnded, function(input)
			if input == tracking then tracking = nil end
		end)
	end

	Properties.Modified = setmetatable({}, {__mode = "k"})

	Properties.NewPropEntry = function(index)
		local newEntry = Properties.EntryTemplate:Clone()
		local nameFrame = newEntry.NameFrame
		local valueFrame = newEntry.ValueFrame
		local newCheckbox = Lib.Checkbox.new(1)
		newCheckbox.Gui.Position = UDim2.new(0,3,0,3)
		newCheckbox.Gui.Parent = valueFrame
		newCheckbox.OnInput:Connect(function()
			local prop = viewList[index + Properties.Index]
			if not prop then return end

			if prop.ValueType.Name == "PhysicalProperties" then
				Properties.SetProp(prop,newCheckbox.Toggled and true or nil)
			else
				Properties.SetProp(prop,newCheckbox.Toggled)
			end
		end)
		newCheckbox.IgnoreIf = function() return Properties.Swiped end
		checkboxes[index] = newCheckbox

		local iconFrame = Main.MiscIcons:GetLabel()
		iconFrame.Position = UDim2.new(0,2,0,3)
		iconFrame.Parent = newEntry.ValueFrame.RightButton

		newEntry.Position = UDim2.new(0,0,0,23*(index-1))

		nameFrame.Expand.InputBegan:Connect(function(input)
			local prop = viewList[index + Properties.Index]
			if not prop or input.UserInputType ~= Enum.UserInputType.MouseMovement then return end

			local fullName = (prop.CategoryName and "CAT_"..prop.CategoryName) or prop.Class.."."..prop.Name..(prop.SubName or "")

			Main.MiscIcons:DisplayByKey(newEntry.NameFrame.Expand.Icon, expanded[fullName] and "Collapse_Over" or "Expand_Over")
		end)

		nameFrame.Expand.InputEnded:Connect(function(input)
			local prop = viewList[index + Properties.Index]
			if not prop or input.UserInputType ~= Enum.UserInputType.MouseMovement then return end

			local fullName = (prop.CategoryName and "CAT_"..prop.CategoryName) or prop.Class.."."..prop.Name..(prop.SubName or "")

			Main.MiscIcons:DisplayByKey(newEntry.NameFrame.Expand.Icon, expanded[fullName] and "Collapse" or "Expand")
		end)

		onTap(nameFrame.Expand, function()
			local prop = viewList[index + Properties.Index]
			if not prop then return end

			local fullName = (prop.CategoryName and "CAT_"..prop.CategoryName) or prop.Class.."."..prop.Name..(prop.SubName or "")
			if not prop.CategoryName and not Properties.ExpandableTypes[prop.ValueType and prop.ValueType.Name] and not Properties.ExpandableProps[fullName] then return end

			expanded[fullName] = not expanded[fullName]
			Properties.Update()
			Properties.Refresh()
		end)

		nameFrame.PropName.InputBegan:Connect(function(input)
			local prop = viewList[index + Properties.Index]
			if not prop then return end
			if input.UserInputType == Enum.UserInputType.MouseMovement and not nameFrame.PropName.TextFits then
				local fullNameFrame = Properties.FullNameFrame	
				local nameArr = string.split(prop.Class.."."..prop.Name..(prop.SubName or ""),".")
				local dispName = prop.DisplayName or nameArr[#nameArr]
				local sizeX = service.TextService:GetTextSize(dispName,14,Enum.Font.SourceSans,Vector2.new(math.huge,20)).X

				fullNameFrame.TextLabel.Text = dispName
				fullNameFrame.Size = UDim2.new(0,sizeX + 4,0,22)
				fullNameFrame.Visible = true
				Properties.FullNameFrameIndex = index
				Properties.FullNameFrameAttach.SetData(fullNameFrame, {Target = nameFrame})
				Properties.FullNameFrameAttach.Enable()
			end
		end)

		nameFrame.PropName.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement and Properties.FullNameFrameIndex == index then
				Properties.FullNameFrame.Visible = false
				Properties.FullNameFrameAttach.Disable()
			end
		end)

		onTap(valueFrame.ValueBox, function()
			local prop = viewList[index + Properties.Index]
			if not prop then return end

			Properties.SetInputProp(prop,index)
		end)

		onTap(valueFrame.ColorButton, function()
			local prop = viewList[index + Properties.Index]
			if not prop then return end

			Properties.SetInputProp(prop,index,"color")
		end)

		onTap(valueFrame.RightButton, function()
			local prop = viewList[index + Properties.Index]
			if not prop then return end

			local fullName = prop.Class.."."..prop.Name..(prop.SubName or "")
			local inputFullName = inputProp and (inputProp.Class.."."..inputProp.Name..(inputProp.SubName or ""))

			if fullName == inputFullName and inputProp.ValueType.Category == "Class" then
				inputProp = nil
				Properties.SetProp(prop,nil)
			else
				Properties.SetInputProp(prop,index,"right")
			end
		end)

		onTap(nameFrame.ToggleAttributes, function()
			Settings.Properties.ShowAttributes = not Settings.Properties.ShowAttributes
			Properties.ShowExplorerProps()
		end)

		onTap(newEntry.RowButton, function()
			Properties.DisplayAddAttributeWindow()
		end)

		onTap(newEntry.EditAttributeButton, function()
			local prop = viewList[index + Properties.Index]
			if not prop then return end

			Properties.DisplayAttributeContext(prop)
		end)

		onTap(valueFrame.SoundPreview.ControlButton, function()
			if Properties.PreviewSound and Properties.PreviewSound.Playing then
				Properties.SetSoundPreview(false)
			else
				local soundObj = Properties.FindFirstObjWhichIsA("Sound")
				if soundObj then Properties.SetSoundPreview(soundObj) end
			end
		end)

		valueFrame.SoundPreview.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end

			local releaseEvent,mouseEvent
			releaseEvent = Resources.Connect(service.UserInputService.InputEnded, function(input)
				if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
				releaseEvent:Disconnect()
				mouseEvent:Disconnect()
			end)

			local timeLine = newEntry.ValueFrame.SoundPreview.TimeLine
			local soundObj = Properties.FindFirstObjWhichIsA("Sound")
			if soundObj then Properties.SetSoundPreview(soundObj,true) end

			local function update(input)
				local sound = Properties.PreviewSound
				if not sound or sound.TimeLength == 0 then return end

				local mouseX = input.Position.X
				local timeLineSize = timeLine.AbsoluteSize
				local relaX = mouseX - timeLine.AbsolutePosition.X

				if timeLineSize.X <= 1 then return end
				if relaX < 0 then relaX = 0 elseif relaX >= timeLineSize.X then relaX = timeLineSize.X-1 end

				local perc = (relaX/(timeLineSize.X-1))
				sound.TimePosition = perc*sound.TimeLength
				timeLine.Slider.Position = UDim2.new(perc,-4,0,-8)
			end
			update(input)

			mouseEvent = Resources.Connect(service.UserInputService.InputChanged, function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement then
					update(input)
				end
			end)
		end)

		newEntry.Parent = propsFrame

		return {
			Gui = newEntry,
			GuiElems = {
				NameFrame = nameFrame,
				ValueFrame = valueFrame,
				PropName = nameFrame.PropName,
				ValueBox = valueFrame.ValueBox,
				Expand = nameFrame.Expand,
				ColorButton = valueFrame.ColorButton,
				ColorPreview = valueFrame.ColorButton.ColorPreview,
				Gradient = valueFrame.ColorButton.ColorPreview.UIGradient,
				EnumArrow = valueFrame.EnumArrow,
				Checkbox = valueFrame.Checkbox,
				RightButton = valueFrame.RightButton,
				RightButtonIcon = iconFrame,
				RowButton = newEntry.RowButton,
				EditAttributeButton = newEntry.EditAttributeButton,
				ToggleAttributes = nameFrame.ToggleAttributes,
				SoundPreview = valueFrame.SoundPreview,
				SoundPreviewSlider = valueFrame.SoundPreview.TimeLine.Slider
			}
		}
	end

	Properties.GetSoundPreviewEntry = function()
		for i = 1,#viewList do
			if viewList[i] == Properties.SoundPreviewProp then
				return propEntries[i - Properties.Index]
			end
		end
	end

	Properties.SetSoundPreview = function(soundObj,noplay)
		local sound = Properties.PreviewSound
		if not sound then
			sound = Instance.new("Sound")
			sound.Name = "Preview"
			sound.Paused:Connect(function()
				local entry = Properties.GetSoundPreviewEntry()
				if entry then Main.MiscIcons:DisplayByKey(entry.GuiElems.SoundPreview.ControlButton.Icon, "Play") end
			end)
			sound.Resumed:Connect(function() Properties.Refresh() end)
			sound.Ended:Connect(function()
				local entry = Properties.GetSoundPreviewEntry()
				if entry then entry.GuiElems.SoundPreviewSlider.Position = UDim2.new(0,-4,0,-8) end
				Properties.Refresh()
			end)
			sound.Parent = window.Gui
			Properties.PreviewSound = sound
		end

		if not soundObj then
			sound:Pause()
		else
			local newId = sound.SoundId ~= soundObj.SoundId
			sound.SoundId = soundObj.SoundId
			sound.PlaybackSpeed = soundObj.PlaybackSpeed
			sound.Volume = soundObj.Volume
			if newId then sound.TimePosition = 0 end
			if not noplay then sound:Resume() end

			coroutine.wrap(function()
				local previewTime = tick()
				Properties.SoundPreviewTime = previewTime
				while previewTime == Properties.SoundPreviewTime and sound.Playing do
					local entry = Properties.GetSoundPreviewEntry()
					if entry then
						local tl = sound.TimeLength
						local perc = sound.TimePosition/(tl == 0 and 1 or tl)
						entry.GuiElems.SoundPreviewSlider.Position = UDim2.new(perc,-4,0,-8)
					end
					Lib.FastWait()
				end
			end)()
			Properties.Refresh()
		end
	end

	Properties.DisplayAttributeContext = function(prop)
		local context = Properties.AttributeContext
		if not context then
			context = Lib.ContextMenu.new()
			context.Iconless = true
			context.Width = 80
		end
		context:Clear()

		context:Add({Name = "Edit", OnClick = function()
			Properties.DisplayAddAttributeWindow(prop)
		end})
		context:Add({Name = "Borrar", OnClick = function()
			Properties.SetProp(prop,nil,true)
			Properties.ShowExplorerProps()
		end})

		context:Show()
	end

	Properties.DisplayAddAttributeWindow = function(editAttr)
		local win = Properties.AddAttributeWindow
		if not win then
			win = Lib.Window.new()
			win.Alignable = false
			win.Resizable = false
			win:SetTitle("Añadir atributo")
			win:SetSize(200,130)

			local saveButton = Lib.Button.new()
			local nameLabel = Lib.Label.new()
			nameLabel.Text = "Nombre"
			nameLabel.Position = UDim2.new(0,30,0,10)
			nameLabel.Size = UDim2.new(0,40,0,20)
			win:Add(nameLabel)

			local nameBox = Lib.ViewportTextBox.new()
			nameBox.Position = UDim2.new(0,75,0,10)
			nameBox.Size = UDim2.new(0,120,0,20)
			win:Add(nameBox,"NameBox")
			nameBox.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
				saveButton:SetDisabled(#nameBox:GetText() == 0)
			end)

			local typeLabel = Lib.Label.new()
			typeLabel.Text = "Type"
			typeLabel.Position = UDim2.new(0,30,0,40)
			typeLabel.Size = UDim2.new(0,40,0,20)
			win:Add(typeLabel)

			local typeChooser = Lib.DropDown.new()
			typeChooser.CanBeEmpty = false
			typeChooser.Position = UDim2.new(0,75,0,40)
			typeChooser.Size = UDim2.new(0,120,0,20)
			typeChooser:SetOptions(Properties.AllowedAttributeTypes)
			win:Add(typeChooser,"TypeChooser")

			local errorLabel = Lib.Label.new()
			errorLabel.Text = ""
			errorLabel.Position = UDim2.new(0,5,1,-45)
			errorLabel.Size = UDim2.new(1,-10,0,20)
			errorLabel.TextColor3 = Settings.Theme.Important
			win.ErrorLabel = errorLabel
			win:Add(errorLabel,"Error")

			local cancelButton = Lib.Button.new()
			cancelButton.Text = "Cancelar"
			cancelButton.Position = UDim2.new(1,-97,1,-25)
			cancelButton.Size = UDim2.new(0,92,0,20)
			cancelButton.OnClick:Connect(function()
				win:Close()
			end)
			win:Add(cancelButton)

			saveButton.Text = "Guardar"
			saveButton.Position = UDim2.new(0,5,1,-25)
			saveButton.Size = UDim2.new(0,92,0,20)
			saveButton.OnClick:Connect(function()
				local name = nameBox:GetText()
				if #name > 100 then
					errorLabel.Text = "Error: el nombre supera 100 caracteres"
					return
				elseif name:sub(1,3) == "RBX" then
					errorLabel.Text = "Error: el nombre no puede empezar con 'RBX'"
					return
				end

				local typ = typeChooser.Selected
				local valType = {Name = Properties.TypeNameConvert[typ] or typ, Category = "DataType"}
				local attrProp = {IsAttribute = true, Name = "ATTR_"..name, AttributeName = name, DisplayName = name, Class = "Instance", ValueType = valType, Category = "Attributes", Tags = {}}

				Settings.Properties.ShowAttributes = true
				Properties.SetProp(attrProp,Properties.DefaultPropValue[valType.Name],true,Properties.EditingAttribute)
				Properties.ShowExplorerProps()
				win:Close()
			end)
			win:Add(saveButton,"SaveButton")

			Properties.AddAttributeWindow = win
		end

		Properties.EditingAttribute = editAttr
		win:SetTitle(editAttr and "Editar atributo "..editAttr.AttributeName or "Añadir atributo")
		win.Elements.Error.Text = ""
		win.Elements.NameBox:SetText("")
		win.Elements.SaveButton:SetDisabled(true)
		win.Elements.TypeChooser:SetSelected(1)
		win:Show()
	end

	Properties.IsTextEditable = function(prop)
		local typeData = prop.ValueType
		local typeName = typeData.Name

		return typeName ~= "bool" and typeData.Category ~= "Enum" and typeData.Category ~= "Class" and typeName ~= "BrickColor"
	end

	Properties.DisplayEnumDropdown = function(entryIndex)
		local context = Properties.EnumContext
		if not context then
			context = Lib.ContextMenu.new()
			context.Iconless = true
			context.MaxHeight = 200
			context.ReverseYOffset = 22
			Properties.EnumDropdown = context
		end

		if not inputProp or inputProp.ValueType.Category ~= "Enum" then return end
		local prop = inputProp

		local entry = propEntries[entryIndex]
		local valueFrame = entry.GuiElems.ValueFrame

		local enum = Enum[prop.ValueType.Name]
		if not enum then return end

		local sorted = {}
		for name,enum in next,enum:GetEnumItems() do
			sorted[#sorted+1] = enum
		end
		table.sort(sorted,function(a,b) return a.Name < b.Name end)

		context:Clear()

		local function onClick(name)
			if prop ~= inputProp then return end

			local enumItem = enum[name]
			inputProp = nil
			Properties.SetProp(prop,enumItem)
		end

		for i = 1,#sorted do
			local enumItem = sorted[i]
			context:Add({Name = enumItem.Name, OnClick = onClick})
		end

		context.Width = valueFrame.AbsoluteSize.X
		context:Show(valueFrame.AbsolutePosition.X, valueFrame.AbsolutePosition.Y + 22)
	end

	Properties.DisplayBrickColorEditor = function(prop,entryIndex,col)
		local editor = Properties.BrickColorEditor
		if not editor then
			editor = Lib.BrickColorPicker.new()
			editor.Gui.DisplayOrder = Main.DisplayOrders.Menu
			editor.ReverseYOffset = 22

			editor.OnSelect:Connect(function(col)
				if not editor.CurrentProp or editor.CurrentProp.ValueType.Name ~= "BrickColor" then return end

				if editor.CurrentProp == inputProp then inputProp = nil end
				Properties.SetProp(editor.CurrentProp,BrickColor.new(col))
			end)

			editor.OnMoreColors:Connect(function()
				editor:Close()
				local colProp
				for i,v in pairs(API.Classes.BasePart.Properties) do
					if v.Name == "Color" then
						colProp = v
						break
					end
				end
				Properties.DisplayColorEditor(colProp,editor.SavedColor.Color)
			end)

			Properties.BrickColorEditor = editor
		end

		local entry = propEntries[entryIndex]
		local valueFrame = entry.GuiElems.ValueFrame

		editor.CurrentProp = prop
		editor.SavedColor = col
		if prop and prop.Class == "BasePart" and prop.Name == "BrickColor" then
			editor:SetMoreColorsVisible(true)
		else
			editor:SetMoreColorsVisible(false)
		end
		editor:Show(valueFrame.AbsolutePosition.X, valueFrame.AbsolutePosition.Y + 22)
	end

	Properties.DisplayColorEditor = function(prop,col)
		local editor = Properties.ColorEditor
		if not editor then
			editor = Lib.ColorPicker.new()

			editor.OnSelect:Connect(function(col)
				if not editor.CurrentProp then return end
				local typeName = editor.CurrentProp.ValueType.Name
				if typeName ~= "Color3" and typeName ~= "BrickColor" then return end

				local colVal = (typeName == "Color3" and col or BrickColor.new(col))

				if editor.CurrentProp == inputProp then inputProp = nil end
				Properties.SetProp(editor.CurrentProp,colVal)
			end)

			Properties.ColorEditor = editor
		end

		editor.CurrentProp = prop
		if col then
			editor:SetColor(col)
		else
			local firstVal = Properties.GetFirstPropVal(prop)
			if firstVal then editor:SetColor(firstVal) end
		end
		editor:Show()
	end

	Properties.DisplayNumberSequenceEditor = function(prop,seq)
		local editor = Properties.NumberSequenceEditor
		if not editor then
			editor = Lib.NumberSequenceEditor.new()

			editor.OnSelect:Connect(function(val)
				if not editor.CurrentProp or editor.CurrentProp.ValueType.Name ~= "NumberSequence" then return end

				if editor.CurrentProp == inputProp then inputProp = nil end
				Properties.SetProp(editor.CurrentProp,val)
			end)

			Properties.NumberSequenceEditor = editor
		end

		editor.CurrentProp = prop
		if seq then
			editor:SetSequence(seq)
		else
			local firstVal = Properties.GetFirstPropVal(prop)
			if firstVal then editor:SetSequence(firstVal) end
		end
		editor:Show()
	end

	Properties.DisplayColorSequenceEditor = function(prop,seq)
		local editor = Properties.ColorSequenceEditor
		if not editor then
			editor = Lib.ColorSequenceEditor.new()

			editor.OnSelect:Connect(function(val)
				if not editor.CurrentProp or editor.CurrentProp.ValueType.Name ~= "ColorSequence" then return end

				if editor.CurrentProp == inputProp then inputProp = nil end
				Properties.SetProp(editor.CurrentProp,val)
			end)

			Properties.ColorSequenceEditor = editor
		end

		editor.CurrentProp = prop
		if seq then
			editor:SetSequence(seq)
		else
			local firstVal = Properties.GetFirstPropVal(prop)
			if firstVal then editor:SetSequence(firstVal) end
		end
		editor:Show()
	end

	Properties.GetFirstPropVal = function(prop)
		local first = Properties.FindFirstObjWhichIsA(prop.Class)
		if first then
			return Properties.GetPropVal(prop,first)
		end
	end

	Properties.GetPropVal = function(prop,obj)
		if prop.MultiType then return "<Multiple Types>" end
		if not obj then return end

		local propVal
		if prop.IsAttribute then
			propVal = getAttribute(obj,prop.AttributeName)
			if propVal == nil then return nil end

			local typ = typeof(propVal)
			local currentType = Properties.TypeNameConvert[typ] or typ
			if prop.RootType then
				if prop.RootType.Name ~= currentType then
					return nil
				end
			elseif prop.ValueType.Name ~= currentType then
				return nil
			end
		else
			propVal = obj[prop.Name]
		end
		if prop.SubName then
			local indexes = string.split(prop.SubName,".")
			for i = 1,#indexes do
				local indexName = indexes[i]
				if #indexName > 0 and propVal then
					propVal = propVal[indexName]
				end
			end
		end

		return propVal
	end

	Properties.SelectObject = function(obj)
		if inputProp and inputProp.ValueType.Category == "Class" then
			local prop = inputProp
			inputProp = nil

			if isa(obj,prop.ValueType.Name) then
				Properties.SetProp(prop,obj)
			else
				Properties.Refresh()
			end

			return true
		end

		return false
	end

	Properties.DisplayProp = function(prop,entryIndex)
		local propName = prop.Name
		local typeData = prop.ValueType
		local typeName = typeData.Name
		local tags = prop.Tags
		local gName = prop.Class.."."..prop.Name..(prop.SubName or "")
		local propObj = autoUpdateObjs[gName]
		local entryData = propEntries[entryIndex]
		local UDim2 = UDim2

		local guiElems = entryData.GuiElems
		local valueFrame = guiElems.ValueFrame
		local valueBox = guiElems.ValueBox
		local colorButton = guiElems.ColorButton
		local colorPreview = guiElems.ColorPreview
		local gradient = guiElems.Gradient
		local enumArrow = guiElems.EnumArrow
		local checkbox = guiElems.Checkbox
		local rightButton = guiElems.RightButton
		local soundPreview = guiElems.SoundPreview

		local propVal = Properties.GetPropVal(prop,propObj)
		local inputFullName = inputProp and (inputProp.Class.."."..inputProp.Name..(inputProp.SubName or ""))

		local offset = 4
		local endOffset = 6

		if (typeName == "Color3" or typeName == "BrickColor" or typeName == "ColorSequence") then
			colorButton.Visible = true
			enumArrow.Visible = false
			if propVal then
				gradient.Color = (typeName == "Color3" and ColorSequence.new(propVal)) or (typeName == "BrickColor" and ColorSequence.new(propVal.Color)) or propVal
			else
				gradient.Color = ColorSequence.new(Color3.new(1,1,1))
			end
			colorPreview.BorderColor3 = (typeName == "ColorSequence" and Color3.new(1,1,1) or Color3.new(0,0,0))
			offset = 22
			endOffset = 24 + (typeName == "ColorSequence" and 20 or 0)
		elseif typeData.Category == "Enum" then
			colorButton.Visible = false
			enumArrow.Visible = not prop.Tags.ReadOnly
			endOffset = 22
		elseif (gName == inputFullName and typeData.Category == "Class") or typeName == "NumberSequence" then
			colorButton.Visible = false
			enumArrow.Visible = false
			endOffset = 26
		else
			colorButton.Visible = false
			enumArrow.Visible = false
		end

		valueBox.Position = UDim2.new(0,offset,0,0)
		valueBox.Size = UDim2.new(1,-endOffset,1,0)

		if inputFullName == gName and typeData.Category == "Class" then
			Main.MiscIcons:DisplayByKey(guiElems.RightButtonIcon, "Delete")
			guiElems.RightButtonIcon.Visible = true
			rightButton.Text = ""
			rightButton.Visible = true
		elseif typeName == "NumberSequence" or typeName == "ColorSequence" then
			guiElems.RightButtonIcon.Visible = false
			rightButton.Text = "..."
			rightButton.Visible = true
		else
			rightButton.Visible = false
		end

		if typeName == "bool" or typeName == "PhysicalProperties" then
			valueBox.Visible = false
			checkbox.Visible = true
			soundPreview.Visible = false
			checkboxes[entryIndex].Disabled = tags.ReadOnly
			if typeName == "PhysicalProperties" and autoUpdateObjs[gName] then
				checkboxes[entryIndex]:SetState(propVal and true or false)
			else
				checkboxes[entryIndex]:SetState(propVal)
			end
		elseif typeName == "SoundPlayer" then
			valueBox.Visible = false
			checkbox.Visible = false
			soundPreview.Visible = true
			local playing = Properties.PreviewSound and Properties.PreviewSound.Playing
			Main.MiscIcons:DisplayByKey(soundPreview.ControlButton.Icon, playing and "Pause" or "Play")
		else
			valueBox.Visible = true
			checkbox.Visible = false
			soundPreview.Visible = false

			if propVal ~= nil then
				if typeName == "Color3" then
					valueBox.Text = "["..Lib.ColorToBytes(propVal).."]"
				elseif typeData.Category == "Enum" then
					valueBox.Text = propVal.Name
				elseif Properties.RoundableTypes[typeName] and Settings.Properties.NumberRounding then
					local rawStr = Properties.ValueToString(prop,propVal)
					valueBox.Text = rawStr:gsub("-?%d+%.%d+",function(num)
						return tostring(tonumber(("%."..Settings.Properties.NumberRounding.."f"):format(num)))
					end)
				else
					valueBox.Text = Properties.ValueToString(prop,propVal)
				end
			else
				valueBox.Text = ""
			end

			valueBox.TextColor3 = tags.ReadOnly and Settings.Theme.PlaceholderText or Settings.Theme.Text
		end
	end

	Properties.Refresh = function()
		local maxEntries = math.max(math.ceil((propsFrame.AbsoluteSize.Y) / 23),0)	
		local maxX = propsFrame.AbsoluteSize.X
		local valueWidth = math.max(Properties.MinInputWidth,maxX-Properties.ViewWidth)
		local inputPropVisible = false
		local isa = game.IsA
		local UDim2 = UDim2
		local stringSplit = string.split
		local scaleType = Settings.Properties.ScaleType

		for i = 1,#propCons do
			propCons[i]:Disconnect()
		end
		table.clear(propCons)

		Properties.FullNameFrame.Visible = false
		Properties.FullNameFrameAttach.Disable()

		for i = 1,maxEntries do
			local entryData = propEntries[i]
			if not propEntries[i] then entryData = Properties.NewPropEntry(i) propEntries[i] = entryData end

			local entry = entryData.Gui
			local guiElems = entryData.GuiElems
			local nameFrame = guiElems.NameFrame
			local propNameLabel = guiElems.PropName
			local valueFrame = guiElems.ValueFrame
			local expand = guiElems.Expand
			local valueBox = guiElems.ValueBox
			local propNameBox = guiElems.PropName
			local rightButton = guiElems.RightButton
			local editAttributeButton = guiElems.EditAttributeButton
			local toggleAttributes = guiElems.ToggleAttributes

			local prop = viewList[i + Properties.Index]
			if prop then
				local entryXOffset = (scaleType == 0 and scrollH.Index or 0)
				entry.Visible = true
				entry.Position = UDim2.new(0,-entryXOffset,0,entry.Position.Y.Offset)
				entry.Size = UDim2.new(scaleType == 0 and 0 or 1, scaleType == 0 and Properties.ViewWidth + valueWidth or 0,0,22)

				if prop.SpecialRow then
					if prop.SpecialRow == "AddAttribute" then
						nameFrame.Visible = false
						valueFrame.Visible = false
						guiElems.RowButton.Visible = true
					end
				else
					nameFrame.Visible = true
					guiElems.RowButton.Visible = false

					local depth = Properties.EntryIndent*(prop.Depth or 1)
					local leftOffset = depth + Properties.EntryOffset
					nameFrame.Position = UDim2.new(0,leftOffset,0,0)
					propNameLabel.Size = UDim2.new(1,-2 - (scaleType == 0 and 0 or 6),1,0)

					local gName = (prop.CategoryName and "CAT_"..prop.CategoryName) or prop.Class.."."..prop.Name..(prop.SubName or "")

					if prop.CategoryName then
						entry.BackgroundColor3 = Settings.Theme.Main1
						valueFrame.Visible = false

						propNameBox.Text = prop.CategoryName
						propNameBox.Font = Enum.Font.SourceSansBold
						expand.Visible = true
						propNameBox.TextColor3 = Settings.Theme.Text
						nameFrame.BackgroundTransparency = 1
						nameFrame.Size = UDim2.new(1,0,1,0)
						editAttributeButton.Visible = false

						local showingAttrs = Settings.Properties.ShowAttributes
						toggleAttributes.Position = UDim2.new(1,-85-leftOffset,0,0)
						toggleAttributes.Text = (showingAttrs and "[Setting: ON]" or "[Setting: OFF]")
						toggleAttributes.TextColor3 = Settings.Theme.Text
						toggleAttributes.Visible = (prop.CategoryName == "Attributes")
					else
						local propName = prop.Name
						local typeData = prop.ValueType
						local typeName = typeData.Name
						local tags = prop.Tags
						local propObj = autoUpdateObjs[gName]

						local attributeOffset = (prop.IsAttribute and 20 or 0)
						editAttributeButton.Visible = (prop.IsAttribute and not prop.RootType)
						toggleAttributes.Visible = false

						if scaleType == 0 then
							nameFrame.Size = UDim2.new(0,Properties.ViewWidth - leftOffset - 1,1,0)
							valueFrame.Position = UDim2.new(0,Properties.ViewWidth,0,0)
							valueFrame.Size = UDim2.new(0,valueWidth - attributeOffset,1,0)
						else
							nameFrame.Size = UDim2.new(0.5,-leftOffset - 1,1,0)
							valueFrame.Position = UDim2.new(0.5,0,0,0)
							valueFrame.Size = UDim2.new(0.5,-attributeOffset,1,0)
						end

						local nameArr = stringSplit(gName,".")
						propNameBox.Text = prop.DisplayName or nameArr[#nameArr]
						propNameBox.Font = Enum.Font.SourceSans
						entry.BackgroundColor3 = Settings.Theme.Main2
						valueFrame.Visible = true

						expand.Visible = typeData.Category == "DataType" and Properties.ExpandableTypes[typeName] or Properties.ExpandableProps[gName]
						propNameBox.TextColor3 = tags.ReadOnly and Settings.Theme.PlaceholderText or Settings.Theme.Text
						if Settings.Properties.HighlightModified ~= false and not tags.ReadOnly then
							local firstNode = Explorer.Selection.List[1]
							local modified = firstNode and Properties.Modified[firstNode.Obj]
							if modified and modified[prop.Name] then propNameBox.TextColor3 = Skin.AccentLight end
						end

						Properties.DisplayProp(prop,i)
						if propObj then
							if prop.IsAttribute then
								propCons[#propCons+1] = getAttributeChangedSignal(propObj,prop.AttributeName):Connect(function()
									Properties.DisplayProp(prop,i)
								end)
							else
								propCons[#propCons+1] = getPropChangedSignal(propObj,propName):Connect(function()
									Properties.DisplayProp(prop,i)
								end)
							end
						end

						local beforeVisible = valueBox.Visible
						local inputFullName = inputProp and (inputProp.Class.."."..inputProp.Name..(inputProp.SubName or ""))
						if gName == inputFullName then
							nameFrame.BackgroundColor3 = Settings.Theme.ListSelection
							nameFrame.BackgroundTransparency = 0
							if typeData.Category == "Class" or typeData.Category == "Enum" or typeName == "BrickColor" then
								valueFrame.BackgroundColor3 = Settings.Theme.TextBox
								valueFrame.BackgroundTransparency = 0
								valueBox.Visible = true
							else
								inputPropVisible = true
								local scale = (scaleType == 0 and 0 or 0.5)
								local offset = (scaleType == 0 and Properties.ViewWidth-scrollH.Index or 0)
								local endOffset = 0

								if typeName == "Color3" or typeName == "ColorSequence" then
									offset = offset + 22
								end

								if typeName == "NumberSequence" or typeName == "ColorSequence" then
									endOffset = 20
								end

								inputBox.Position = UDim2.new(scale,offset,0,entry.Position.Y.Offset)
								inputBox.Size = UDim2.new(1-scale,-offset-endOffset-attributeOffset,0,22)
								inputBox.Visible = true
								valueBox.Visible = false
							end
						else
							nameFrame.BackgroundColor3 = Settings.Theme.Main1
							nameFrame.BackgroundTransparency = 1
							valueFrame.BackgroundColor3 = Settings.Theme.Main1
							valueFrame.BackgroundTransparency = 1
							valueBox.Visible = beforeVisible
						end
					end

					if prop.CategoryName or Properties.ExpandableTypes[prop.ValueType and prop.ValueType.Name] or Properties.ExpandableProps[gName] then
						if Lib.CheckMouseInGui(expand) then
							Main.MiscIcons:DisplayByKey(expand.Icon, expanded[gName] and "Collapse_Over" or "Expand_Over")
						else
							Main.MiscIcons:DisplayByKey(expand.Icon, expanded[gName] and "Collapse" or "Expand")
						end
						expand.Visible = true
					else
						expand.Visible = false
					end
				end
				entry.Visible = true
			else
				entry.Visible = false
			end
		end

		if not inputPropVisible then
			inputBox.Visible = false
		end

		for i = maxEntries+1,#propEntries do
			propEntries[i].Gui:Destroy()
			propEntries[i] = nil
			checkboxes[i] = nil
		end
	end

	Properties.SetProp = function(prop,val,noupdate,prevAttribute)
		local sList = Explorer.Selection.List
		local propName = prop.Name
		local subName = prop.SubName
		local propClass = prop.Class
		local typeData = prop.ValueType
		local typeName = typeData.Name
		local attributeName = prop.AttributeName
		local rootTypeData = prop.RootType
		local rootTypeName = rootTypeData and rootTypeData.Name
		local fullName = prop.Class.."."..prop.Name..(prop.SubName or "")
		local Vector3 = Vector3

		local changes = {}
		local failed,failReason = 0,nil

		for i = 1,#sList do
			local node = sList[i]
			local obj = node.Obj

			if isa(obj,propClass) then
				local wrote,reason = pcall(function()
					local setVal = val
					local root
					if prop.IsAttribute then
						root = getAttribute(obj,attributeName)
					else
						root = obj[propName]
					end

					if prevAttribute then
						if prevAttribute.ValueType.Name == typeName then
							setVal = getAttribute(obj,prevAttribute.AttributeName) or setVal
						end
						setAttribute(obj,prevAttribute.AttributeName,nil)
					end

					if rootTypeName then
						if rootTypeName == "Vector2" then
							setVal = Vector2.new((subName == ".X" and setVal) or root.X, (subName == ".Y" and setVal) or root.Y)
						elseif rootTypeName == "Vector3" then
							setVal = Vector3.new((subName == ".X" and setVal) or root.X, (subName == ".Y" and setVal) or root.Y, (subName == ".Z" and setVal) or root.Z)
						elseif rootTypeName == "UDim" then
							setVal = UDim.new((subName == ".Scale" and setVal) or root.Scale, (subName == ".Offset" and setVal) or root.Offset)
						elseif rootTypeName == "UDim2" then
							local rootX,rootY = root.X,root.Y
							local X_UDim = (subName == ".X" and setVal) or UDim.new((subName == ".X.Scale" and setVal) or rootX.Scale, (subName == ".X.Offset" and setVal) or rootX.Offset)
							local Y_UDim = (subName == ".Y" and setVal) or UDim.new((subName == ".Y.Scale" and setVal) or rootY.Scale, (subName == ".Y.Offset" and setVal) or rootY.Offset)
							setVal = UDim2.new(X_UDim,Y_UDim)
						elseif rootTypeName == "CFrame" then
							local rootPos,rootRight,rootUp,rootLook = root.Position,root.RightVector,root.UpVector,root.LookVector
							local pos = (subName == ".Position" and setVal) or Vector3.new((subName == ".Position.X" and setVal) or rootPos.X, (subName == ".Position.Y" and setVal) or rootPos.Y, (subName == ".Position.Z" and setVal) or rootPos.Z)
							local rightV = (subName == ".RightVector" and setVal) or Vector3.new((subName == ".RightVector.X" and setVal) or rootRight.X, (subName == ".RightVector.Y" and setVal) or rootRight.Y, (subName == ".RightVector.Z" and setVal) or rootRight.Z)
							local upV = (subName == ".UpVector" and setVal) or Vector3.new((subName == ".UpVector.X" and setVal) or rootUp.X, (subName == ".UpVector.Y" and setVal) or rootUp.Y, (subName == ".UpVector.Z" and setVal) or rootUp.Z)
							local lookV = (subName == ".LookVector" and setVal) or Vector3.new((subName == ".LookVector.X" and setVal) or rootLook.X, (subName == ".LookVector.Y" and setVal) or rootLook.Y, (subName == ".LookVector.Z" and setVal) or rootLook.Z)
							setVal = CFrame.fromMatrix(pos,rightV,upV,-lookV)
						elseif rootTypeName == "Rect" then
							local rootMin,rootMax = root.Min,root.Max
							local min = Vector2.new((subName == ".Min.X" and setVal) or rootMin.X, (subName == ".Min.Y" and setVal) or rootMin.Y)
							local max = Vector2.new((subName == ".Max.X" and setVal) or rootMax.X, (subName == ".Max.Y" and setVal) or rootMax.Y)
							setVal = Rect.new(min,max)
						elseif rootTypeName == "PhysicalProperties" then
							local rootProps = PhysicalProperties.new(obj.Material)
							local density = (subName == ".Density" and setVal) or (root and root.Density) or rootProps.Density
							local friction = (subName == ".Friction" and setVal) or (root and root.Friction) or rootProps.Friction
							local elasticity = (subName == ".Elasticity" and setVal) or (root and root.Elasticity) or rootProps.Elasticity
							local frictionWeight = (subName == ".FrictionWeight" and setVal) or (root and root.FrictionWeight) or rootProps.FrictionWeight
							local elasticityWeight = (subName == ".ElasticityWeight" and setVal) or (root and root.ElasticityWeight) or rootProps.ElasticityWeight
							setVal = PhysicalProperties.new(density,friction,elasticity,frictionWeight,elasticityWeight)
						elseif rootTypeName == "Ray" then
							local rootOrigin,rootDirection = root.Origin,root.Direction
							local origin = (subName == ".Origin" and setVal) or Vector3.new((subName == ".Origin.X" and setVal) or rootOrigin.X, (subName == ".Origin.Y" and setVal) or rootOrigin.Y, (subName == ".Origin.Z" and setVal) or rootOrigin.Z)
							local direction = (subName == ".Direction" and setVal) or Vector3.new((subName == ".Direction.X" and setVal) or rootDirection.X, (subName == ".Direction.Y" and setVal) or rootDirection.Y, (subName == ".Direction.Z" and setVal) or rootDirection.Z)
							setVal = Ray.new(origin,direction)
						elseif rootTypeName == "Faces" then
							local faces = {}
							local faceList = {"Back","Bottom","Front","Left","Right","Top"}
							for _,face in pairs(faceList) do
								local val
								if subName == "."..face then
									val = setVal
								else
									val = root[face]
								end
								if val then faces[#faces+1] = Enum.NormalId[face] end
							end
							setVal = Faces.new(unpack(faces))
						elseif rootTypeName == "Axes" then
							local axes = {}
							local axesList = {"X","Y","Z"}
							for _,axe in pairs(axesList) do
								local val
								if subName == "."..axe then
									val = setVal
								else
									val = root[axe]
								end
								if val then axes[#axes+1] = Enum.Axis[axe] end
							end
							setVal = Axes.new(unpack(axes))
						elseif rootTypeName == "NumberRange" then
							setVal = NumberRange.new(subName == ".Min" and setVal or root.Min, subName == ".Max" and setVal or root.Max)
						end
					end

					if typeName == "PhysicalProperties" and setVal then
						setVal = root or PhysicalProperties.new(obj.Material)
					end

					local old = root
					if prop.IsAttribute then
						setAttribute(obj,attributeName,setVal)
					else
						obj[propName] = setVal
					end

					if not prevAttribute then
						local new
						if prop.IsAttribute then new = getAttribute(obj,attributeName) else new = obj[propName] end
						if new ~= old then
							changes[#changes+1] = {obj,old,new}
							Properties.Modified[obj] = Properties.Modified[obj] or {}
							Properties.Modified[obj][propName] = true
						end
					end
				end)
				if not wrote then
					failed = failed + 1
					failReason = reason
				end
			end
		end

		if #changes > 0 then
			local isAttribute = prop.IsAttribute
			local function apply(index)
				local failedWrites = 0
				for i = 1,#changes do
					local wrote = pcall(function()
						if isAttribute then
							setAttribute(changes[i][1],attributeName,changes[i][index])
						else
							changes[i][1][propName] = changes[i][index]
						end
					end)
					if not wrote then failedWrites += 1 end
				end
				Properties.Refresh()
				return failedWrites
			end
			Explorer.PushHistory({Count = #changes, Undo = function() return apply(2) end, Redo = function() return apply(3) end})
		end
		if failed > 0 then
			warn("AlanUIdex+: " .. tostring(failReason))
			Main.Notify("No se pudo cambiar " .. tostring(propName) .. " en " .. failed .. " objeto(s).", "error")
		end

		if not noupdate then
			Properties.ComputeConflicts(prop)
		end
	end

	Properties.InitInputBox = function()
		inputBox = create({
			{1,"Frame",{BackgroundColor3=SK(38),BorderSizePixel=0,Name="InputBox",Size=UDim2.new(0,200,0,22),Visible=false,ZIndex=2,}},
			{2,"TextBox",{BackgroundColor3=SK(45),BackgroundTransparency=1,BorderColor3=Color3.new(0.062745101749897,0.51764708757401,1),BorderSizePixel=0,ClearTextOnFocus=false,Font=3,Parent={1},PlaceholderColor3=Color3.new(0.69803923368454,0.69803923368454,0.69803923368454),Position=UDim2.new(0,3,0,0),Size=UDim2.new(1,-6,1,0),Text="",TextColor3=Skin.Text,TextSize=14,TextXAlignment=0,ZIndex=2,}},
		})
		inputTextBox = inputBox.TextBox
		inputBox.BackgroundColor3 = Settings.Theme.TextBox
		inputBox.Parent = Properties.Window.GuiElems.Content.List

		inputTextBox.FocusLost:Connect(function()
			if not inputProp then return end

			local prop = inputProp
			inputProp = nil
			local val = Properties.StringToValue(prop,inputTextBox.Text)
			if val then
				Properties.SetProp(prop,val)
			else
				if inputTextBox.Text ~= "" then Main.Notify("Ese valor no es válido para " .. prop.Name .. ".") end
				Properties.Refresh()
			end
		end)

		inputTextBox.Focused:Connect(function()
			inputTextBox.SelectionStart = 1
			inputTextBox.CursorPosition = #inputTextBox.Text + 1
		end)

		Lib.ViewportTextBox.convert(inputTextBox)
	end

	Properties.SetInputProp = function(prop,entryIndex,special)
		local typeData = prop.ValueType
		local typeName = typeData.Name
		local fullName = prop.Class.."."..prop.Name..(prop.SubName or "")
		local propObj = autoUpdateObjs[fullName]
		local propVal = Properties.GetPropVal(prop,propObj)

		if prop.Tags.ReadOnly then return end

		inputProp = prop
		if special then
			if special == "color" then
				if typeName == "Color3" then
					inputTextBox.Text = propVal and Properties.ValueToString(prop,propVal) or ""
					Properties.DisplayColorEditor(prop,propVal)
				elseif typeName == "BrickColor" then
					Properties.DisplayBrickColorEditor(prop,entryIndex,propVal)
				elseif typeName == "ColorSequence" then
					inputTextBox.Text = propVal and Properties.ValueToString(prop,propVal) or ""
					Properties.DisplayColorSequenceEditor(prop,propVal)
				end
			elseif special == "right" then
				if typeName == "NumberSequence" then
					inputTextBox.Text = propVal and Properties.ValueToString(prop,propVal) or ""
					Properties.DisplayNumberSequenceEditor(prop,propVal)
				elseif typeName == "ColorSequence" then
					inputTextBox.Text = propVal and Properties.ValueToString(prop,propVal) or ""
					Properties.DisplayColorSequenceEditor(prop,propVal)
				end
			end
		else
			if Properties.IsTextEditable(prop) then
				inputTextBox.Text = propVal and Properties.ValueToString(prop,propVal) or ""
				inputTextBox:CaptureFocus()
			elseif typeData.Category == "Enum" then
				Properties.DisplayEnumDropdown(entryIndex)
			elseif typeName == "BrickColor" then
				Properties.DisplayBrickColorEditor(prop,entryIndex,propVal)
			end
		end
		Properties.Refresh()
	end

	Properties.InitSearch = function()
		local searchBox = Properties.GuiElems.ToolBar.SearchFrame.SearchBox

		Lib.ViewportTextBox.convert(searchBox)

		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			Properties.SearchText = searchBox.Text
			Properties.Update()
			Properties.Refresh()
		end)
	end

	Properties.InitEntryStuff = function()
		Properties.EntryTemplate = create({
			{1,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(45),BorderColor3=SK(33),Font=3,Name="Entry",Position=UDim2.new(0,1,0,1),Size=UDim2.new(0,250,0,22),Text="",TextSize=14,}},
			{2,"Frame",{BackgroundColor3=Skin.Accent,BackgroundTransparency=1,BorderColor3=Skin.AccentLight,BorderSizePixel=0,Name="NameFrame",Parent={1},Position=UDim2.new(0,20,0,0),Size=UDim2.new(1,-40,1,0),}},
			{3,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="PropName",Parent={2},Position=UDim2.new(0,2,0,0),Size=UDim2.new(1,-2,1,0),Text="Anchored",TextColor3=Skin.Text,TextSize=14,TextTransparency=0.10000000149012,TextTruncate=1,TextXAlignment=0,}},
			{4,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,ClipsDescendants=true,Font=3,Name="Expand",Parent={2},Position=UDim2.new(0,-20,0,1),Size=UDim2.new(0,20,0,20),Text="",TextSize=14,Visible=false,}},
			{5,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5642383285",ImageRectOffset=Vector2.new(144,16),ImageRectSize=Vector2.new(16,16),Name="Icon",Parent={4},Position=UDim2.new(0,2,0,2),ScaleType=4,Size=UDim2.new(0,16,0,16),}},
			{6,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=4,Name="ToggleAttributes",Parent={2},Position=UDim2.new(1,-85,0,0),Size=UDim2.new(0,85,0,22),Text="[SETTING: OFF]",TextColor3=Skin.Text,TextSize=14,TextTransparency=0.10000000149012,Visible=false,}},
			{7,"Frame",{BackgroundColor3=Skin.Accent,BackgroundTransparency=1,BorderColor3=Skin.AccentLight,BorderSizePixel=0,Name="ValueFrame",Parent={1},Position=UDim2.new(1,-100,0,0),Size=UDim2.new(0,80,1,0),}},
			{8,"Frame",{BackgroundColor3=SK(36),BorderColor3=Skin.AccentLight,BorderSizePixel=0,Name="Line",Parent={7},Position=UDim2.new(0,-1,0,0),Size=UDim2.new(0,1,1,0),}},
			{9,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="ColorButton",Parent={7},Size=UDim2.new(0,20,0,22),Text="",TextColor3=Skin.Text,TextSize=14,Visible=false,}},
			{10,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderColor3=Color3.new(0,0,0),Name="ColorPreview",Parent={9},Position=UDim2.new(0,5,0,6),Size=UDim2.new(0,10,0,10),}},
			{11,"UIGradient",{Parent={10},}},
			{12,"Frame",{BackgroundTransparency=1,Name="EnumArrow",Parent={7},Position=UDim2.new(1,-16,0,3),Size=UDim2.new(0,16,0,16),Visible=false,}},
			{13,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={12},Position=UDim2.new(0,8,0,9),Size=UDim2.new(0,1,0,1),}},
			{14,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={12},Position=UDim2.new(0,7,0,8),Size=UDim2.new(0,3,0,1),}},
			{15,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={12},Position=UDim2.new(0,6,0,7),Size=UDim2.new(0,5,0,1),}},
			{16,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="ValueBox",Parent={7},Position=UDim2.new(0,4,0,0),Size=UDim2.new(1,-8,1,0),Text="",TextColor3=Skin.Text,TextSize=14,TextTransparency=0.10000000149012,TextTruncate=1,TextXAlignment=0,}},
			{17,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="RightButton",Parent={7},Position=UDim2.new(1,-20,0,0),Size=UDim2.new(0,20,0,22),Text="...",TextColor3=Skin.Text,TextSize=14,Visible=false,}},
			{18,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="SettingsButton",Parent={7},Position=UDim2.new(1,-20,0,0),Size=UDim2.new(0,20,0,22),Text="",TextColor3=Skin.Text,TextSize=14,Visible=false,}},
			{19,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="SoundPreview",Parent={7},Size=UDim2.new(1,0,1,0),Visible=false,}},
			{20,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="ControlButton",Parent={19},Size=UDim2.new(0,20,0,22),Text="",TextColor3=Skin.Text,TextSize=14,}},
			{21,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5642383285",ImageRectOffset=Vector2.new(144,16),ImageRectSize=Vector2.new(16,16),Name="Icon",Parent={20},Position=UDim2.new(0,2,0,3),ScaleType=4,Size=UDim2.new(0,16,0,16),}},
			{22,"Frame",{BackgroundColor3=SK(80),BorderSizePixel=0,Name="TimeLine",Parent={19},Position=UDim2.new(0,26,0.5,-1),Size=UDim2.new(1,-34,0,2),}},
			{23,"Frame",{BackgroundColor3=SK(60),BorderColor3=SK(33),Name="Slider",Parent={22},Position=UDim2.new(0,-4,0,-8),Size=UDim2.new(0,8,0,18),}},
			{24,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="EditAttributeButton",Parent={1},Position=UDim2.new(1,-20,0,0),Size=UDim2.new(0,20,0,22),Text="",TextColor3=Skin.Text,TextSize=14,}},
			{25,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5034718180",ImageTransparency=0.20000000298023,Name="Icon",Parent={24},Position=UDim2.new(0,2,0,3),Size=UDim2.new(0,16,0,16),}},
			{26,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(60),BorderSizePixel=0,Font=3,Name="RowButton",Parent={1},Size=UDim2.new(1,0,1,0),Text="Añadir atributo",TextColor3=Skin.Text,TextSize=14,TextTransparency=0.10000000149012,Visible=false,}},
		})

		local fullNameFrame = Lib.Frame.new()
		local label = Lib.Label.new()
		label.Parent = fullNameFrame.Gui
		label.Position = UDim2.new(0,2,0,0)
		label.Size = UDim2.new(1,-4,1,0)
		fullNameFrame.Visible = false
		fullNameFrame.Parent = window.Gui
		
		if Settings.Window.Transparency and Settings.Window.Transparency > 0 then
			Properties.EntryTemplate.BackgroundTransparency = 0.75
		end


		Properties.FullNameFrame = fullNameFrame
		Properties.FullNameFrameAttach = Lib.AttachTo(fullNameFrame)
	end

	Properties.Init = function()
		local guiItems = create({
			{1,"Folder",{Name="Items",}},
			{2,"Frame",{BackgroundColor3=SK(52),BorderSizePixel=0,Name="ToolBar",Parent={1},Size=UDim2.new(1,0,0,22),}},
			{3,"Frame",{BackgroundColor3=SK(38),BorderColor3=SK(30),BorderSizePixel=0,Name="SearchFrame",Parent={2},Position=UDim2.new(0,3,0,1),Size=UDim2.new(1,-6,0,18),}},
			{4,"TextBox",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,ClearTextOnFocus=false,Font=3,Name="SearchBox",Parent={3},PlaceholderColor3=SK(100),PlaceholderText="Buscar propiedades",Position=UDim2.new(0,4,0,0),Size=UDim2.new(1,-24,0,18),Text="",TextColor3=Skin.Text,TextSize=14,TextXAlignment=0,}},
			{5,"UICorner",{CornerRadius=UDim.new(0,2),Parent={3},}},
			{6,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(32),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Reset",Parent={3},Position=UDim2.new(1,-17,0,1),Size=UDim2.new(0,16,0,16),Text="",TextColor3=Skin.Text,TextSize=14,}},
			{7,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5034718129",ImageColor3=SK(100),Parent={6},Size=UDim2.new(0,16,0,16),}},
			{8,"TextButton",{AutoButtonColor=false,BackgroundColor3=SK(32),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Refresh",Parent={2},Position=UDim2.new(1,-20,0,1),Size=UDim2.new(0,18,0,18),Text="",TextColor3=Skin.Text,TextSize=14,Visible=false,}},
			{9,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5642310344",Parent={8},Position=UDim2.new(0,3,0,3),Size=UDim2.new(0,12,0,12),}},
			{10,"Frame",{BackgroundColor3=SK(40),BorderSizePixel=0,Name="ScrollCorner",Parent={1},Position=UDim2.new(1,-16,1,-16),Size=UDim2.new(0,16,0,16),Visible=false,}},
			{11,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,ClipsDescendants=true,Name="List",Parent={1},Position=UDim2.new(0,0,0,23),Size=UDim2.new(1,0,1,-23),}},
		})

		categoryOrder =  API.CategoryOrder
		for category,_ in next,categoryOrder do
			if not Properties.CollapsedCategories[category] then
				expanded["CAT_"..category] = true
			end
		end
		expanded["Sound.SoundId"] = true

		window = Lib.Window.new()
		Properties.Window = window
		window:SetTitle("Propiedades")

		toolBar = guiItems.ToolBar
		propsFrame = guiItems.List

		Properties.GuiElems.ToolBar = toolBar
		Properties.GuiElems.PropsFrame = propsFrame
		Properties.InitSwipe()

		Properties.InitEntryStuff()

		window.GuiElems.Main:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if Properties.Window:IsContentVisible() then
				Properties.UpdateView()
				Properties.Refresh()
			end
		end)
		window.OnActivate:Connect(function()
			Properties.UpdateView()
			Properties.Update()
			Properties.Refresh()
		end)
		window.OnRestore:Connect(function()
			Properties.UpdateView()
			Properties.Update()
			Properties.Refresh()
		end)

		scrollV = Lib.ScrollBar.new()		
		scrollV.WheelIncrement = 3
		scrollV.Gui.Position = UDim2.new(1,-16,0,23)
		scrollV:SetScrollFrame(propsFrame)
		scrollV.Scrolled:Connect(function()
			Properties.Index = scrollV.Index
			Properties.Refresh()
		end)

		scrollH = Lib.ScrollBar.new(true)
		scrollH.Increment = 5
		scrollH.WheelIncrement = 20
		scrollH.Gui.Position = UDim2.new(0,0,1,-16)
		scrollH.Scrolled:Connect(function()
			Properties.Refresh()
		end)

		window.GuiElems.Line.Position = UDim2.new(0,0,0,22)
		toolBar.Parent = window.GuiElems.Content
		propsFrame.Parent = window.GuiElems.Content
		guiItems.ScrollCorner.Parent = window.GuiElems.Content
		scrollV.Gui.Parent = window.GuiElems.Content
		scrollH.Gui.Parent = window.GuiElems.Content
		Properties.InitInputBox()
		Properties.InitSearch()
	end

	return Properties
end

if gethsfuncs then
	_G.moduleData = {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
else
	return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end
end,
["SaveInstance"] = function()

local Main,Lib,Apps,Settings
local Explorer, Properties, ScriptViewer, SaveInstance, Notebook
local API,RMD,env,service,plr,create,createSimple

local function initDeps(data)
	Main = data.Main
	Lib = data.Lib
	Apps = data.Apps
	Settings = data.Settings

	API = data.API
	RMD = data.RMD
	env = data.env
	service = data.service
	plr = data.plr
	create = data.create
	createSimple = data.createSimple
end

local function initAfterMain()
	Explorer = Apps.Explorer
	Properties = Apps.Properties
	ScriptViewer = Apps.ScriptViewer
	SaveInstance = Apps.SaveInstance
	Notebook = Apps.Notebook
end

local function main()
	local SaveInstance = {}
	local window, ListFrame
	local placeName = "Juego"
	pcall(function() placeName = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name end)
	local saving = false
	local refreshers = {}

	local function cleanName(text)
		return (tostring(text):gsub("[%c*\\?:<>|\"/]+", ""):sub(1, 120))
	end

	local function buildArgs(overrides)
		local o = Settings.SaveInstance
		local ignore = {}
		for item in tostring(o.DecompileIgnore):gmatch("[^,]+") do
			local trimmed = item:gsub("^%s+", ""):gsub("%s+$", "")
			if trimmed ~= "" then ignore[#ignore + 1] = trimmed end
		end
		local args = {
			Mode = o.Mode, Binary = o.Binary, ReadMe = o.ReadMe, SafeMode = o.SafeMode, ShutdownWhenDone = o.ShutdownWhenDone,
			NilInstances = o.NilInstances, SavePlayers = o.SavePlayers, RemovePlayerCharacters = o.RemovePlayerCharacters,
			IsolateLocalPlayer = o.IsolateLocalPlayer, IsolateStarterPlayer = o.IsolateStarterPlayer,
			SaveNonCreatable = o.SaveNonCreatable, IgnoreNotArchivable = o.IgnoreNotArchivable, IgnoreDefaultProps = o.IgnoreDefaultProps,
			Decompile = o.Decompile, DecompileTimeout = o.DecompileTimeout, MaxThreads = o.MaxThreads, DecompileIgnore = ignore,
			DecompileJobless = o.DecompileJobless, SaveBytecode = o.SaveBytecode, ShowStatus = o.ShowStatus
		}
		for key, value in pairs(overrides or {}) do args[key] = value end
		return args
	end
	SaveInstance.BuildArgs = buildArgs

	local presets = {
		["Optimizado (recomendado)"] = {Mode = "optimized", Decompile = true, NilInstances = false, SaveNonCreatable = false, IgnoreDefaultProps = true},
		["Completo (más lento)"] = {Mode = "full", Decompile = true, NilInstances = true, SaveNonCreatable = true, IgnoreDefaultProps = false},
		["Solo scripts"] = {Mode = "scripts", Decompile = true},
		["Rápido (sin descompilar)"] = {Mode = "optimized", Decompile = false}
	}
	local presetNames = {"Optimizado (recomendado)", "Completo (más lento)", "Solo scripts", "Rápido (sin descompilar)"}

	local function newRow(height)
		local frame = Lib.Frame.new()
		frame.Gui.Parent = ListFrame
		frame.Gui.Transparency = 1
		frame.Gui.Size = UDim2.new(1,0,0,height or 20)
		local layout = Instance.new("UIListLayout")
		layout.Parent = frame.Gui
		layout.FillDirection = Enum.FillDirection.Horizontal
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		layout.VerticalAlignment = Enum.VerticalAlignment.Center
		layout.Padding = UDim.new(0, 10)
		return frame
	end

	local function newLabel(frame, title)
		local label = Lib.Label.new()
		label.Parent = frame.Gui
		label.Size = UDim2.new(1, 0, 1, -15)
		label.Text = title
		label.TextTruncate = Enum.TextTruncate.AtEnd
		return label
	end

	local function addHeader(title)
		local frame = Lib.Frame.new()
		frame.Gui.Parent = ListFrame
		frame.Gui.Transparency = 1
		frame.Gui.Size = UDim2.new(1,0,0,22)
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.SourceSansBold
		label.TextSize = 16
		label.TextColor3 = Skin.AccentLight
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Text = title
		label.Size = UDim2.new(1,0,1,0)
		label.Parent = frame.Gui
		return label
	end

	local function addNote(text)
		local frame = Lib.Frame.new()
		frame.Gui.Parent = ListFrame
		frame.Gui.Transparency = 1
		frame.Gui.Size = UDim2.new(1,0,0,30)
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.SourceSans
		label.TextSize = 13
		label.TextWrapped = true
		label.TextColor3 = Settings.Theme.PlaceholderText
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextYAlignment = Enum.TextYAlignment.Top
		label.Text = text
		label.Size = UDim2.new(1,0,1,0)
		label.Parent = frame.Gui
		return label
	end

	local function addBool(key, title)
		local frame = newRow()
		local checkbox = Lib.Checkbox.new()
		checkbox.Gui.Parent = frame.Gui
		checkbox.Gui.Size = UDim2.new(0,15,0,15)
		newLabel(frame, title)
		checkbox:SetState(Settings.SaveInstance[key])
		checkbox.OnInput:Connect(function() Settings.SaveInstance[key] = checkbox.Toggled end)
		refreshers[#refreshers + 1] = function() checkbox:SetState(Settings.SaveInstance[key]) end
	end

	local function addBox(key, title, width, numeric, minimum, maximum)
		local frame = newRow()
		local textbox = Instance.new("TextBox")
		textbox.BackgroundColor3 = Settings.Theme.TextBox
		textbox.BorderColor3 = Settings.Theme.Outline3
		textbox.ClearTextOnFocus = false
		textbox.TextColor3 = Settings.Theme.Text
		textbox.Font = Enum.Font.SourceSans
		textbox.TextSize = 14
		textbox.ZIndex = 2
		textbox.Size = UDim2.new(0, width or 45, 0, 15)
		textbox.Text = tostring(Settings.SaveInstance[key])
		textbox.Parent = frame.Gui
		newLabel(frame, title)
		textbox.FocusLost:Connect(function()
			if numeric then
				local value = tonumber(textbox.Text)
				if value == nil then value = Settings.SaveInstance[key] end
				value = math.clamp(math.floor(value), minimum, maximum)
				Settings.SaveInstance[key] = value
				textbox.Text = tostring(value)
			else
				Settings.SaveInstance[key] = textbox.Text
			end
		end)
		refreshers[#refreshers + 1] = function() textbox.Text = tostring(Settings.SaveInstance[key]) end
		return textbox
	end

	local function addChoice(key, title, options, width)
		local frame = newRow()
		local dropdown = Lib.DropDown.new()
		dropdown.CanBeEmpty = false
		dropdown.Size = UDim2.new(0, width or 110, 0, 15)
		dropdown:SetOptions(options)
		dropdown:SetSelected(Settings.SaveInstance[key])
		dropdown.Gui.Parent = frame.Gui
		newLabel(frame, title)
		dropdown.OnSelect:Connect(function() Settings.SaveInstance[key] = dropdown.Selected end)
		refreshers[#refreshers + 1] = function() dropdown:SetSelected(Settings.SaveInstance[key]) end
		return dropdown
	end

	local function chooseTarget()
		if Settings.SaveInstance.Scope == "Objeto seleccionado" then
			local list = Explorer.Selection.List
			if #list ~= 1 then
				Main.Notify("Para guardar un objeto, selecciona uno solo en el Explorer.")
				return nil
			end
			return list[1].Obj
		end
		return game
	end

	SaveInstance.Init = function()
		window = Lib.Window.new()
		window:SetTitle("Guardar instancia")
		window:Resize(350,420)
		SaveInstance.Window = window

		ListFrame = Instance.new("ScrollingFrame")
		ListFrame.Parent = window.GuiElems.Content
		ListFrame.Size = UDim2.new(1, 0,1, -26)
		ListFrame.Position = UDim2.new(0, 0, 0, 0)
		ListFrame.BackgroundTransparency = 1
		ListFrame.CanvasSize = UDim2.new(0,0,0,0)
		ListFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
		ListFrame.ScrollBarThickness = 6
		ListFrame.ScrollBarImageColor3 = SK(70)
		ListFrame.ScrollingDirection = Enum.ScrollingDirection.Y
		ListFrame.BorderSizePixel = 0

		local layout = Instance.new("UIListLayout")
		layout.Parent = ListFrame
		layout.Padding = UDim.new(0, 5)

		local padding = Instance.new("UIPadding")
		padding.Parent = ListFrame
		padding.PaddingBottom = UDim.new(0, 5)
		padding.PaddingLeft = UDim.new(0, 10)
		padding.PaddingRight = UDim.new(0, 14)
		padding.PaddingTop = UDim.new(0, 5)

		if not env.saveinstance then
			addNote("Tu ejecutor no tiene saveinstance; las opciones se pueden configurar, pero no se podrá guardar.")
		end

		addHeader("General")
		local presetFrame = newRow()
		local presetDropdown = Lib.DropDown.new()
		presetDropdown.CanBeEmpty = true
		presetDropdown.Size = UDim2.new(0, 160, 0, 15)
		presetDropdown:SetOptions(presetNames)
		presetDropdown.Gui.Parent = presetFrame.Gui
		newLabel(presetFrame, "Plantilla")
		presetDropdown.OnSelect:Connect(function()
			local chosen = presets[presetDropdown.Selected]
			if not chosen then return end
			for key, value in pairs(chosen) do Settings.SaveInstance[key] = value end
			for _, refresh in ipairs(refreshers) do refresh() end
		end)

		addChoice("Scope", "Qué guardar", {"Todo el juego", "Objeto seleccionado"}, 150)
		addChoice("Mode", "Modo", {"optimized", "full", "scripts"}, 110)
		addBool("Binary", "Formato binario (.rbxl, más ligero)")
		addBool("ReadMe", "Incluir un archivo ReadMe")
		addBool("SafeMode", "Modo seguro (más lento y estable)")
		addBool("ShowStatus", "Mostrar el avance mientras guarda")

		addHeader("Qué se guarda")
		addBool("NilInstances", "Objetos sin padre (nil)")
		addBool("SavePlayers", "Datos de los jugadores")
		addBool("RemovePlayerCharacters", "Quitar los personajes de jugadores")
		addBool("IsolateLocalPlayer", "Separar tu jugador")
		addBool("IsolateStarterPlayer", "Separar StarterPlayer")
		addBool("SaveNonCreatable", "Incluir objetos que no se pueden crear")
		addBool("IgnoreNotArchivable", "Ignorar lo que no es archivable")
		addBool("IgnoreDefaultProps", "Ignorar propiedades por defecto")

		addHeader("Scripts")
		addBool("Decompile", "Descompilar scripts")
		addBox("DecompileTimeout", "Segundos máximos por script", 40, true, 1, 120)
		addBox("MaxThreads", "Hilos del descompilador", 40, true, 1, 16)
		addBox("DecompileIgnore", "No descompilar estos servicios", 140, false)
		addBool("DecompileJobless", "Descompilar sin hilos auxiliares")
		addBool("SaveBytecode", "Guardar también el bytecode")

		addNote("Las opciones avanzadas se envían al ejecutor. Si tu ejecutor no las reconoce, las ignora.")

		addHeader("Tamaño aproximado")
		local sizeLabel = addNote("Toca «Calcular» para ver cuántos objetos se guardarían.")
		local calculating = false
		local calcFrame = newRow(22)
		local calcButton = Instance.new("TextButton")
		calcButton.BackgroundColor3 = Settings.Theme.Button
		calcButton.BorderSizePixel = 0
		calcButton.Font = Enum.Font.SourceSans
		calcButton.TextSize = 14
		calcButton.TextColor3 = Skin.Text
		calcButton.Text = "Calcular"
		calcButton.Size = UDim2.new(0, 120, 0, 20)
		calcButton.Parent = calcFrame.Gui
		calcButton.Activated:Connect(function()
			if calculating then return end
			local target = chooseTarget()
			if not target then return end
			calculating = true
			sizeLabel.Text = "Calculando..."
			task.spawn(function()
				local items, cut = collectDescendants(target, 100000)
				local scripts, parts = 0, 0
				for _, item in ipairs(items) do
					if item:IsA("LuaSourceContainer") then scripts += 1 elseif item:IsA("BasePart") then parts += 1 end
				end
				sizeLabel.Text = (cut and "Más de " or "Unos ") .. #items .. " objetos: " .. parts .. " partes y " .. scripts .. " scripts."
				calculating = false
			end)
		end)

		local fileFrame = Instance.new("Frame")
		fileFrame.BackgroundTransparency = 1
		fileFrame.Position = UDim2.new(0, 0, 1, -26)
		fileFrame.Size = UDim2.new(1, 0, 0, 26)
		fileFrame.Parent = window.GuiElems.Content

		local FilenameTextBox = Instance.new("TextBox")
		FilenameTextBox.BackgroundColor3 = Settings.Theme.TextBox
		FilenameTextBox.BorderSizePixel = 0
		FilenameTextBox.ClearTextOnFocus = false
		FilenameTextBox.Font = Enum.Font.SourceSans
		FilenameTextBox.TextSize = 14
		FilenameTextBox.TextColor3 = Skin.Text
		FilenameTextBox.TextXAlignment = Enum.TextXAlignment.Left
		FilenameTextBox.Text = Settings.SaveInstance.FileName
		FilenameTextBox.PlaceholderText = "Nombre: {PLACE} {PLACEID} {TIMESTAMP}"
		FilenameTextBox.Position = UDim2.new(0, 4, 0, 3)
		FilenameTextBox.Size = UDim2.new(1, -94, 0, 20)
		FilenameTextBox.Parent = fileFrame
		FilenameTextBox.FocusLost:Connect(function()
			local clean = cleanName(FilenameTextBox.Text)
			if clean == "" then clean = "Place_{PLACEID}_{PLACE}_{TIMESTAMP}" end
			Settings.SaveInstance.FileName = clean
			FilenameTextBox.Text = clean
		end)
		refreshers[#refreshers + 1] = function() FilenameTextBox.Text = Settings.SaveInstance.FileName end

		local saveButton = Instance.new("TextButton")
		saveButton.BackgroundColor3 = Skin.Accent
		saveButton.BorderSizePixel = 0
		saveButton.Font = Enum.Font.SourceSansBold
		saveButton.TextSize = 15
		saveButton.TextColor3 = Color3.new(1, 1, 1)
		saveButton.Text = "Guardar"
		saveButton.Position = UDim2.new(1, -86, 0, 3)
		saveButton.Size = UDim2.new(0, 82, 0, 20)
		saveButton.Parent = fileFrame
		saveButton.Activated:Connect(function()
			if saving then return end
			if not env.saveinstance then return Main.Notify("Tu ejecutor no tiene saveinstance.") end
			local target = chooseTarget()
			if not target then return end
			pcall(Main.SaveCurrentSettings)

			local name = Settings.SaveInstance.FileName
			name = name:gsub("{TIMESTAMP}", os.date("%d-%m-%Y_%H-%M-%S")):gsub("{PLACEID}", tostring(game.PlaceId)):gsub("{PLACE}", function() return cleanName(placeName) end)
			if target ~= game then name = name .. "_" .. cleanName(target.Name) end

			saving = true
			Main.Notify("Guardando… puede tardar. No cierres el juego.", "info")
			window:SetTitle("Guardar instancia - guardando")
			local ok, problem = pcall(env.saveinstance, target, name, buildArgs())
			if ok then
				window:SetTitle("Guardar instancia - listo")
				Main.Notify("Guardado: " .. name, "ok")
			else
				window:SetTitle("Guardar instancia - error")
				warn("AlanUIdex+: no se pudo guardar: " .. tostring(problem))
				Main.Notify("No se pudo guardar: " .. tostring(problem):sub(1, 120), "error")
			end
			task.wait(5)
			window:SetTitle("Guardar instancia")
			saving = false
		end)
	end

	return SaveInstance
end

if gethsfuncs then
	_G.moduleData = {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
else
	return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end
end,
["ScriptViewer"] = function()
local Main,Lib,Apps,Settings
local Explorer, Properties, ScriptViewer, Notebook
local API,RMD,env,service,plr,create,createSimple

local function initDeps(data)
	Main = data.Main
	Lib = data.Lib
	Apps = data.Apps
	Settings = data.Settings

	API = data.API
	RMD = data.RMD
	env = data.env
	service = data.service
	plr = data.plr
	create = data.create
	createSimple = data.createSimple
end

local function initAfterMain()
	Explorer = Apps.Explorer
	Properties = Apps.Properties
	ScriptViewer = Apps.ScriptViewer
	Notebook = Apps.Notebook
end

local executorName = "Unknown"
local executorVersion = "???"
if identifyexecutor then
	local name,ver = identifyexecutor()
	executorName = name
	executorVersion = ver
elseif game:GetService("RunService"):IsStudio() then
	executorName = "Studio"
	executorVersion = version()
end

local function getPath(obj)
	if obj.Parent == nil then
		return "Nil parented"
	else
		return Explorer.GetInstancePath(obj)
	end
end

local function main()
	local ScriptViewer = {}
	local window, codeFrame
	
	local execute, clear, dumpbtn
	
	local PreviousScr = nil
	
	ScriptViewer.DumpFunctions = function(scr)
		if not (env.getgc and env.getupvalues and env.getconstants) then
			Main.Notify("Tu ejecutor no permite listar funciones.")
			return
		end
		local getinfo = (debug and debug.getinfo) or getinfo
		local original = ("\n-- // Function Dumper made by King.Kevin\n-- // Script Path: %s\n\n--[["):format(getPath(scr))
		local lines, seen, limit = {}, {}, 20000

		local function add(text, indent)
			if #lines < limit then
				lines[#lines + 1] = string.rep("\t\t", math.max(indent, 0)) .. (text:gsub("%]%]", "] ]"))
			end
		end

		local function show(value)
			local ok, text = pcall(tostring, value)
			return ok and text or "?"
		end

		local function nameOf(func)
			local ok, name = pcall(function()
				if getinfo then return getinfo(func).name end
				return debug.info(func, "n")
			end)
			return ok and name and name ~= "" and name or "Unknown Name"
		end

		local function dumpValue(key, value, indent)
			if #lines >= limit then return end
			if type(value) == "function" then
				add(`{show(key)} [function] = {nameOf(value)}`, indent)
			elseif type(value) ~= "table" then
				add(`{show(key)} [{typeof(value)}] = {show(value)}`, indent)
			elseif seen[value] or indent > 12 then
				add(`{show(key)} [table] (Recursive table detected)`, indent)
			else
				seen[value] = true
				add(`{show(key)} [table]:`, indent)
				for index, item in next, value do dumpValue(index, item, indent + 1) end
			end
		end

		local function dumpFunction(func)
			local name = nameOf(func)
			for _, section in {{"Upvalues", env.getupvalues}, {"Constants", env.getconstants}} do
				add(`\nFunction {section[1]}: {name}`, 0)
				local ok, values = pcall(section[2], func)
				if ok and type(values) == "table" then
					for index, value in next, values do dumpValue(index, value, 1) end
				end
			end
			add("\n" .. string.rep("=", 100), 0)
		end

		for _, func in next, env.getgc() do
			if #lines >= limit then break end
			if type(func) == "function" then
				local ok, owner = pcall(function() return getfenv(func).script end)
				if ok and owner == scr then dumpFunction(func) end
			end
		end

		local dump = original .. table.concat(lines, "\n") .. "\n"
		local source = codeFrame:GetText()

		if #lines > 0 then source = source .. dump .. "]]" end
		codeFrame:SetText(source)
		
		window:Show()
	end

	local statusLabel, searchBox, modeButton
	local editing = true
	local busy = false
	local decompileToken = 0
	local cancelButton, activeThreads
	local decompileCache, cacheOrder = {}, {}

	local function applyMode()
		codeFrame.Editable = editing
		if not editing then pcall(function() codeFrame:SetEditing(false) end) end
		modeButton.Text = editing and "Solo lectura" or "Editar"
		modeButton.BackgroundColor3 = editing and Skin.Accent or Settings.Theme.Button
		execute.TextTransparency = (editing and env.loadstring) and 0 or 0.6
		execute.Interactable = (editing and env.loadstring) and true or false
		clear.TextTransparency = editing and 0 or 0.6
		clear.Interactable = editing
	end

	local function setStatus(text)
		statusLabel.Text = " " .. text
	end

	local function locate(forward)
		local needle = string.lower(searchBox.Text)
		if needle == "" then return end
		local lines = codeFrame.Lines
		local total = #lines
		local jump = needle:match("^:(%d+)$")
		if jump then
			local line = math.clamp(tonumber(jump), 1, total)
			codeFrame.SelectionRange = {{-1,-1},{-1,-1}}
			codeFrame:MoveCursor(0, line - 1)
			codeFrame:Refresh()
			return
		end
		local startY, startX = codeFrame.CursorY, codeFrame.CursorX
		for step = 0, total do
			local y = (startY + (forward and step or -step)) % total
			local text = string.lower(lines[y + 1] or "")
			local found
			if forward then
				found = text:find(needle, (step == 0) and startX + 1 or 1, true)
			else
				local limit = (step == 0) and startX - 1 or #text
				local position = 1
				while true do
					local at = text:find(needle, position, true)
					if not at or at + #needle - 1 > limit then break end
					found = at
					position = at + 1
				end
			end
			if found then
				codeFrame.SelectionRange = {{found - 1, y}, {found - 1 + #needle, y}}
				codeFrame:MoveCursor(found - 1 + #needle, y)
				codeFrame:Refresh()
				setStatus("Línea " .. (y + 1) .. " de " .. total)
				return
			end
		end
		Main.Notify("No encontré «" .. searchBox.Text .. "».")
	end

	local function setFont(size)
		size = math.clamp(size, 10, 28)
		Settings.ScriptViewer.FontSize = size
		codeFrame.FontSize = size
		for _, lineFrame in ipairs(codeFrame.LineFrames) do lineFrame:Destroy() end
		table.clear(codeFrame.LineFrames)
		codeFrame:Refresh()
	end

	ScriptViewer.Init = function()
		window = Lib.Window.new()
		window:SetTitle("Bloc de notas")
		window:Resize(500,400)
		ScriptViewer.Window = window
		Resources.OnRelease(function()
			decompileToken += 1
			busy = false
			if activeThreads then
				for _, thread in activeThreads do pcall(task.cancel, thread) end
				activeThreads = nil
			end
		end)

		local content = window.GuiElems.Content

		local rowH = Device.IsTouch and 26 or 20
		local statusH = rowH - 4
		local codeY = rowH * 2 + 6 + statusH

		local toolbar = Instance.new("ScrollingFrame")
		toolbar.BackgroundTransparency = 1
		toolbar.BorderSizePixel = 0
		toolbar.Size = UDim2.new(1,0,0,rowH + 4)
		toolbar.ScrollBarThickness = 2
		toolbar.ScrollingDirection = Enum.ScrollingDirection.X
		toolbar.CanvasSize = UDim2.new(0,0,0,0)
		toolbar.Parent = content

		local nextX = 2
		local function barButton(text, width, action)
			local button = Instance.new("TextButton")
			button.BackgroundColor3 = Settings.Theme.Button
			button.BorderSizePixel = 0
			button.Font = Enum.Font.SourceSans
			button.TextSize = 14
			button.TextColor3 = Skin.Text
			button.Text = text
			button.Position = UDim2.new(0, nextX, 0, 2)
			button.Size = UDim2.new(0, width, 0, rowH)
			button.Parent = toolbar
			button.Activated:Connect(action)
			nextX += width + 4
			toolbar.CanvasSize = UDim2.new(0, nextX, 0, 0)
			return button
		end

		local function needClipboard()
			if env.setclipboard then return true end
			Main.Notify("Tu ejecutor no permite copiar.")
			return false
		end

		barButton("Copiar todo", 78, function()
			if needClipboard() then
				env.setclipboard(codeFrame:GetText())
				Main.Notify("Texto copiado.", "ok")
			end
		end)
		barButton("Copiar selección", 98, function()
			if not needClipboard() then return end
			local selected = codeFrame:GetSelectionText()
			if selected == "" then return Main.Notify("Primero selecciona texto con el dedo o el ratón.") end
			env.setclipboard(selected)
			Main.Notify("Selección copiada.", "ok")
		end)
		barButton("Marcar visto", 90, function()
			if not PreviousScr then return Main.Notify("Abre un script primero.") end
			if Explorer.IsSeen(PreviousScr) then
				Explorer.UnmarkSeen(PreviousScr)
				Main.Notify("Se quitó la marca de visto.", "ok")
			else
				Explorer.MarkSeen(PreviousScr, true)
				Main.Notify("Marcado como visto.", "ok")
			end
		end)
		barButton("Guardar selección", 112, function()
			if not env.writefile then return Main.Notify("Tu ejecutor no permite guardar archivos.") end
			local selected = codeFrame:GetSelectionText()
			if selected == "" then return Main.Notify("Primero selecciona texto con el dedo o el ratón.") end
			Lib.SaveAsPrompt((PreviousScr and PreviousScr.Name or "fragmento") .. "_fragmento", selected, "txt", PreviousScr and PreviousScr.ClassName or "Fragmento")
		end)
		barButton("Buscar en el árbol", 118, function()
			local selected = codeFrame:GetSelectionText()
			selected = (selected:gsub("^%s+", ""):gsub("%s+$", ""))
			if selected == "" then return Main.Notify("Primero selecciona un nombre en el código.") end
			if #selected > 100 or selected:find("\n", 1, true) then return Main.Notify("Selecciona solo un nombre, en una línea.") end
			local ok = pcall(function()
				Apps.Explorer.Window:Show()
				Apps.Explorer.SetSearchText(selected)
			end)
			Main.Notify(ok and ("Buscando «" .. selected .. "» en el Explorador.") or "No se pudo abrir la búsqueda del Explorador.", ok and "ok" or "error")
		end)
		barButton("Guardar archivo", 96, function()
			if not env.writefile then return Main.Notify("Tu ejecutor no permite guardar archivos.") end
			Lib.SaveAsPrompt(PreviousScr and PreviousScr.Name or "notas", codeFrame:GetText(), "txt", PreviousScr and PreviousScr.ClassName or "Notas")
		end)
		barButton("Copiar ruta", 78, function()
			if not PreviousScr or not needClipboard() then return end
			env.setclipboard(getPath(PreviousScr))
			Main.Notify("Ruta copiada.", "ok")
		end)
		barButton("A-", 30, function() setFont(codeFrame.FontSize - 2) end)
		barButton("A+", 30, function() setFont(codeFrame.FontSize + 2) end)
		dumpbtn = barButton("Funciones", 72, function()
			if PreviousScr ~= nil then pcall(ScriptViewer.DumpFunctions, PreviousScr) end
		end)
		dumpbtn.TextTransparency = (env.getgc and 0) or 0.6
		dumpbtn.Interactable = env.getgc ~= nil
		modeButton = barButton("Solo lectura", 84, function()
			editing = not editing
			applyMode()
		end)

		local searchRow = Instance.new("Frame")
		searchRow.BackgroundTransparency = 1
		searchRow.Position = UDim2.new(0,0,0,rowH + 4)
		searchRow.Size = UDim2.new(1,0,0,rowH + 2)
		searchRow.Parent = content

		searchBox = Instance.new("TextBox")
		searchBox.BackgroundColor3 = Settings.Theme.TextBox
		searchBox.BorderSizePixel = 0
		searchBox.ClearTextOnFocus = false
		searchBox.Font = Enum.Font.SourceSans
		searchBox.TextSize = 14
		searchBox.TextColor3 = Skin.Text
		searchBox.PlaceholderText = "Buscar texto o escribir :número de línea"
		searchBox.Text = ""
		searchBox.TextXAlignment = Enum.TextXAlignment.Left
		searchBox.Position = UDim2.new(0,4,0,1)
		searchBox.Size = UDim2.new(1,-68,0,rowH)
		searchBox.Parent = searchRow
		searchBox.FocusLost:Connect(function(enter) if enter then locate(true) end end)

		local function searchButton(text, offset, forward)
			local button = Instance.new("TextButton")
			button.BackgroundColor3 = Settings.Theme.Button
			button.BorderSizePixel = 0
			button.Font = Enum.Font.SourceSansBold
			button.TextSize = 16
			button.TextColor3 = Skin.Text
			button.Text = text
			button.Position = UDim2.new(1, offset, 0, 1)
			button.Size = UDim2.new(0, 30, 0, rowH)
			button.Parent = searchRow
			button.Activated:Connect(function() locate(forward) end)
		end
		searchButton("<", -62, false)
		searchButton(">", -30, true)

		statusLabel = Instance.new("TextLabel")
		statusLabel.BackgroundTransparency = 1
		statusLabel.Font = Enum.Font.SourceSans
		statusLabel.TextSize = 13
		statusLabel.TextColor3 = Settings.Theme.PlaceholderText
		statusLabel.TextXAlignment = Enum.TextXAlignment.Left
		statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
		statusLabel.Position = UDim2.new(0,0,0,rowH * 2 + 6)
		statusLabel.Size = UDim2.new(1,-74,0,statusH)
		statusLabel.Text = " Bloc de notas vacío"
		statusLabel.Parent = content

		cancelButton = Instance.new("TextButton")
		cancelButton.BackgroundColor3 = Skin.Accent
		cancelButton.BorderSizePixel = 0
		cancelButton.Font = Enum.Font.SourceSansBold
		cancelButton.TextSize = 13
		cancelButton.TextColor3 = Color3.new(1,1,1)
		cancelButton.Text = "Cancelar"
		cancelButton.Position = UDim2.new(1,-70,0,rowH * 2 + 6)
		cancelButton.Size = UDim2.new(0,66,0,statusH)
		cancelButton.Visible = false
		cancelButton.Parent = content
		cancelButton.Activated:Connect(function()
			decompileToken += 1
			busy = false
			cancelButton.Visible = false
			if activeThreads then
				for _, thread in activeThreads do pcall(task.cancel, thread) end
				activeThreads = nil
			end
			setStatus("Descompilación cancelada.")
			window:SetTitle(PreviousScr and ("Bloc de notas - " .. tostring(PreviousScr.Name)) or "Bloc de notas")
		end)

		codeFrame = Lib.CodeFrame.new()
		codeFrame.Frame.Position = UDim2.new(0,0,0,codeY)
		codeFrame.Frame.Size = UDim2.new(1,0,1,-(codeY + rowH))
		codeFrame.Frame.Parent = content
		codeFrame.FontSize = math.clamp(tonumber(Settings.ScriptViewer.FontSize) or 16, 10, 28)

		execute = Instance.new("TextButton")
		execute.BackgroundTransparency = 1
		execute.Size = UDim2.new(0.5,0,0,rowH)
		execute.Position = UDim2.new(0,0,1,-rowH)
		execute.Text = "Ejecutar"
		execute.TextColor3 = Skin.Text
		execute.Parent = content
		execute.Activated:Connect(function()
			local compile = env.loadstring
			if not compile then return Main.Notify("Tu ejecutor no permite ejecutar código.") end
			local compiled, compileError = compile(codeFrame:GetText())
			if not compiled then return Main.Notify("El código tiene un error: " .. tostring(compileError), "error") end
			local ran, problem = pcall(compiled)
			if not ran then Main.Notify("Falló al ejecutar: " .. tostring(problem), "error") end
		end)

		clear = Instance.new("TextButton")
		clear.BackgroundTransparency = 1
		clear.Size = UDim2.new(0.5,0,0,rowH)
		clear.Position = UDim2.new(0.5,0,1,-rowH)
		clear.Text = "Limpiar"
		clear.TextColor3 = Skin.Text
		clear.Parent = content
		clear.Activated:Connect(function()
			codeFrame:SetText("")
			PreviousScr = nil
			setStatus("Bloc de notas vacío")
		end)

		applyMode()
	end

	ScriptViewer.IsBusy = function() return busy end
	ScriptViewer.GetCodeFrame = function() return codeFrame end

	local function present(scr, text, why, seconds, cached)
		local source
		if not text then
			PreviousScr = nil
			source = "-- No se pudo ver el código.\n-- Ruta del script: " .. getPath(scr) .. "\n"
			local serverSide = (scr.ClassName == "Script" and (scr.RunContext == Enum.RunContext.Legacy or scr.RunContext == Enum.RunContext.Server)) or not scr:IsA("LocalScript")
			local canDecompile = false
			pcall(function() canDecompile = env.isdecompile() end)
			if serverSide and not scr:IsA("ModuleScript") then
				source = source .. "-- Motivo: el script corre en el servidor y tu cliente no puede leerlo\n"
			elseif not canDecompile then
				source = source .. "-- Motivo: tu ejecutor no puede descompilar\n"
			else
				source = source .. "-- Motivo: " .. tostring(why or "error desconocido") .. "\n"
			end
			if Settings.ScriptViewer.ShowMoreInfo then
				source = source .. "-- Ejecutor: " .. executorName .. " (" .. executorVersion .. ")"
			end
		else
			PreviousScr = scr
			source = "-- Ruta del script: " .. getPath(scr) .. "\n"
			if Settings.ScriptViewer.ShowMoreInfo then
				if cached then
					source = source .. "-- Descompilado antes en esta sesión (guardado en memoria)\n"
				else
					source = source .. "-- Tardó " .. tostring(math.floor(seconds * 100) / 100) .. " s en descompilar\n"
				end
				source = source .. "-- Ejecutor: " .. executorName .. " (" .. executorVersion .. ")\n\n"
			end
			source = source .. text
		end
		codeFrame:SetText(source)
		editing = false
		applyMode()
		dumpbtn.TextTransparency = (PreviousScr and env.getgc) and 0 or 0.6
		if text then
			setStatus(scr.ClassName .. " · " .. #codeFrame.Lines .. " líneas · solo lectura")
		else
			setStatus("No se pudo descompilar «" .. tostring(scr.Name) .. "».")
		end
		busy = false
		cancelButton.Visible = false
		activeThreads = nil
	end

	ScriptViewer.ViewScript = function(scr, silent)
		decompileToken += 1
		local mine = decompileToken
		if activeThreads then
			for _, thread in activeThreads do pcall(task.cancel, thread) end
			activeThreads = nil
		end
		window:SetTitle("Bloc de notas - " .. tostring(scr.Name))
		if not silent then
			window:Show()
			pcall(Explorer.MarkSeen, scr)
		end

		local cached = decompileCache[scr]
		if cached then
			present(scr, cached, nil, 0, true)
			return
		end

		busy = true
		cancelButton.Visible = true
		local started = tick()
		local finished = false
		local threads: {[string]: thread} = {}
		activeThreads = threads
		local waitSeconds = math.clamp(tonumber(Settings.Decompiler.FallbackSeconds) or 20, 5, 120)
		local canRace = typeof(getscriptbytecode) == "function" and Settings.Decompiler.PreferDecompilerFallback == false and env.decompileFallback ~= nil
		local failures = 0
		local lastWhy

		local function finish(text, why)
			if finished or mine ~= decompileToken then return end
			finished = true
			for _, thread in threads do
				if thread ~= coroutine.running() then pcall(task.cancel, thread) end
			end
			if text and #text <= 1500000 then
				if not decompileCache[scr] then
					table.insert(cacheOrder, scr)
					if #cacheOrder > 24 then decompileCache[table.remove(cacheOrder, 1)] = nil end
				end
				decompileCache[scr] = text
			end
			local shown, shownProblem = pcall(present, scr, text, why, tick() - started, false)
			if not shown then
				busy = false
				cancelButton.Visible = false
				activeThreads = nil
				setStatus("No se pudo mostrar el resultado.")
				Main.Notify("No se pudo mostrar el script: " .. tostring(shownProblem):sub(1, 120), "error")
				return
			end
			if text and tick() - started > 3 and (window.Closed or window.Minimized) then
				Main.Notify("«" .. tostring(scr.Name) .. "» descompilado. Ábrelo en el Bloc de notas.", "ok")
			end
		end

		local function attempt(run)
			local ok, text, why = pcall(run, scr)
			if finished or mine ~= decompileToken then return end
			if ok and type(text) == "string" and text:find("%S") then
				finish(text)
				return
			end
			failures += 1
			lastWhy = ok and why or tostring(text)
			if failures >= (canRace and threads.second and 2 or 1) then finish(nil, lastWhy) end
		end

		threads.first = task.spawn(attempt, function(target) return env.decompile(target) end)
		threads.ticker = task.spawn(function()
			while not finished and mine == decompileToken do
				local elapsed = math.floor(tick() - started)
				local note = ""
				if threads.second then
					note = " (probando también el respaldo)"
				elseif canRace and elapsed >= waitSeconds then
					threads.second = task.spawn(attempt, function(target) return env.decompileFallback(target) end)
					note = " (probando también el respaldo)"
				end
				setStatus("Descompilando " .. tostring(scr.Name) .. "... " .. elapsed .. " s" .. note)
				task.wait(0.5)
			end
		end)
	end

	return ScriptViewer
end

if gethsfuncs then
	_G.moduleData = {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
else
	return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end
end,
["SettingsWindow"] = function()

local Main,Lib,Apps,Settings
local Explorer, Properties, ScriptViewer, SettingsWindow, Notebook
local API,RMD,env,service,plr,create,createSimple

local function initDeps(data)
	Main = data.Main
	Lib = data.Lib
	Apps = data.Apps
	Settings = data.Settings

	API = data.API
	RMD = data.RMD
	env = data.env
	service = data.service
	plr = data.plr
	create = data.create
	createSimple = data.createSimple
end

local function initAfterMain()
	Explorer = Apps.Explorer
	Properties = Apps.Properties
	ScriptViewer = Apps.ScriptViewer
	SettingsWindow = Apps.SettingsWindow
	Notebook = Apps.Notebook
end

local function main()
	local SettingsWindow = {}
	local window, ListFrame
	local Saving = false
	local section
	
	local function AddCheckbox(title, default)
		local frame = Lib.Frame.new()
		frame.Gui.Parent = ListFrame
		frame.Gui.Transparency = 1
		if section then
			table.insert(section.Items, frame.Gui)
			frame.Gui.Visible = section.Open
		end
		frame.Gui.Size = UDim2.new(1,0,0,20)
		
		local listlayout = Instance.new("UIListLayout")
		listlayout.Parent = frame.Gui
		listlayout.FillDirection = Enum.FillDirection.Horizontal
		listlayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		listlayout.VerticalAlignment = Enum.VerticalAlignment.Center
		listlayout.Padding = UDim.new(0, 10)
		
		local checkbox = Lib.Checkbox.new()
		
		checkbox.Gui.Parent = frame.Gui
		checkbox.Gui.Size = UDim2.new(0,15,0,15)
		
		local label = Lib.Label.new()
		
		label.Gui.Parent = frame.Gui
		label.Gui.Size = UDim2.new(1, 0,1, -15)
		label.Gui.Text = title
		label.TextTruncate = Enum.TextTruncate.AtEnd
		
		checkbox:SetState(default or false)
		
		return checkbox
	end
	
	local function AddTextbox(title, default, sizeX)
		default = default and tostring(default) or ""
		local frame = Lib.Frame.new()
		frame.Gui.Parent = ListFrame
		frame.Gui.Transparency = 1
		if section then
			table.insert(section.Items, frame.Gui)
			frame.Gui.Visible = section.Open
		end
		frame.Gui.Size = UDim2.new(1,0,0,20)

		local listlayout = Instance.new("UIListLayout")
		listlayout.Parent = frame.Gui
		listlayout.FillDirection = Enum.FillDirection.Horizontal
		listlayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		listlayout.VerticalAlignment = Enum.VerticalAlignment.Center
		listlayout.Padding = UDim.new(0, 10)

		local textbox = Instance.new("TextBox")
		textbox.BackgroundColor3 = Settings.Theme.TextBox
		textbox.BorderColor3 = Settings.Theme.Outline3
		textbox.ClearTextOnFocus = false
		textbox.TextColor3 = Settings.Theme.Text
		textbox.Font = Enum.Font.SourceSans
		textbox.TextSize = 14
		textbox.ZIndex = 2

		textbox.Parent = frame.Gui
		if sizeX and type(sizeX) == "number" then
			textbox.Size = UDim2.new(0,sizeX,0,15)
		else
			textbox.Size = UDim2.new(0,45,0,15)
		end
		
		frame.Gui.AutomaticSize = Enum.AutomaticSize.X
		textbox.AutomaticSize = Enum.AutomaticSize.X

		local label = Lib.Label.new()

		label.Parent = frame.Gui
		label.Size = UDim2.new(1, 0,1, -15)
		label.Text = title
		label.TextTruncate = Enum.TextTruncate.AtEnd

		textbox.Text = default

		return textbox
	end
	
	local function AddDropdown(title, options, default, allowEmpty, sizeX)
		if allowEmpty == nil then allowEmpty = true end
		
		local frame = Lib.Frame.new()
		frame.Gui.Parent = ListFrame
		frame.Gui.Transparency = 1
		if section then
			table.insert(section.Items, frame.Gui)
			frame.Gui.Visible = section.Open
		end
		frame.Gui.Size = UDim2.new(1,0,0,20)

		local listlayout = Instance.new("UIListLayout")
		listlayout.Parent = frame.Gui
		listlayout.FillDirection = Enum.FillDirection.Horizontal
		listlayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		listlayout.VerticalAlignment = Enum.VerticalAlignment.Center
		listlayout.Padding = UDim.new(0, 10)

		local dropdown = Lib.DropDown.new()
		dropdown.CanBeEmpty = allowEmpty
		dropdown.Size = UDim2.new(0,sizeX or 75,0,15)
		dropdown:SetOptions(options)
		if default then dropdown:SetSelected(default) end
		dropdown.Gui.Parent = frame.Gui

		frame.Gui.AutomaticSize = Enum.AutomaticSize.X

		local label = Lib.Label.new()

		label.Parent = frame.Gui
		label.Size = UDim2.new(1, 0,1, -15)
		label.Text = title
		label.TextTruncate = Enum.TextTruncate.AtEnd
		
		return dropdown
	end
	
	local function AddButton(text, action)
		local frame = Lib.Frame.new()
		frame.Gui.Parent = ListFrame
		frame.Gui.Transparency = 1
		frame.Gui.Size = UDim2.new(1,0,0,22)
		if section then
			table.insert(section.Items, frame.Gui)
			frame.Gui.Visible = section.Open
		end

		local button = Instance.new("TextButton")
		button.BackgroundColor3 = Settings.Theme.Button
		button.BorderSizePixel = 0
		button.Font = Enum.Font.SourceSans
		button.TextSize = 14
		button.TextColor3 = Settings.Theme.Text
		button.Text = text
		button.Size = UDim2.new(1,0,1,-2)
		button.ZIndex = 2
		button.Parent = frame.Gui
		button.Activated:Connect(action)
		return button
	end

	local function AddSeperator(title, restore)
		if section and section.Restore then
			AddButton("Restaurar esta secci\u{00f3}n", section.Restore)
		end
		local previous = section
		section = {Items = {}, Open = previous == nil, Restore = restore}
		local current = section

		local frame = Lib.Frame.new()
		frame.Gui.Parent = ListFrame
		frame.Gui.Transparency = 1
		frame.Gui.Size = UDim2.new(1,0,0,24)

		local header = Instance.new("TextButton")
		header.BackgroundColor3 = Settings.Theme.Main2
		header.BorderSizePixel = 0
		header.Font = Enum.Font.SourceSansBold
		header.TextSize = 16
		header.TextColor3 = Settings.Theme.Text
		header.TextXAlignment = Enum.TextXAlignment.Left
		header.Size = UDim2.new(1,0,1,0)
		header.ZIndex = 2
		header.Parent = frame.Gui

		local function paint() header.Text = " " .. (current.Open and "- " or "+ ") .. title end
		paint()
		header.Activated:Connect(function()
			current.Open = not current.Open
			for _, gui in ipairs(current.Items) do gui.Visible = current.Open end
			paint()
		end)
		return header
	end

	local function AddText(text)
		local frame = Lib.Frame.new()
		frame.Gui.Parent = ListFrame
		frame.Gui.Transparency = 1
		if section then
			table.insert(section.Items, frame.Gui)
			frame.Gui.Visible = section.Open
		end
		frame.Gui.Size = UDim2.new(1,0,0,15)

		local label = Lib.Label.new()

		label.Parent = frame.Gui
		label.Size = UDim2.new(1, 0,1, 0)
		label.TextColor3 = Skin.Text
		label.Text = text
		label.TextSize = 14
		label.TextTruncate = Enum.TextTruncate.AtEnd

		return label
	end
	
	SettingsWindow.ReloadPrompt = function()		
		local win = ScriptViewer.ReloadPromptWindow
		if not win then
			win = Lib.Window.new()
			win.Alignable = false
			win.Resizable = false
			win:SetTitle("Aplicar ajustes")
			win:SetSize(300,115)

			local reloadButton = Lib.Button.new()
			local nameLabel = Lib.Label.new()
			nameLabel.Text = "Aplicar los ajustes reinicia AlanUIdex+.\nSe perder\u{00e1} lo que no hayas guardado.\n\u{00bf}Continuar?"
			nameLabel.Position = UDim2.new(0,30,0,20)
			nameLabel.Size = UDim2.new(0,40,0,20)
			win:Add(nameLabel)

			local cancelButton = Lib.Button.new()
			cancelButton.AnchorPoint = Vector2.new(1,1)
			cancelButton.Text = "M\u{00e1}s tarde"
			cancelButton.Position = UDim2.new(1,-5,1,-5)
			cancelButton.Size = UDim2.new(0.5,-10,0,20)
			cancelButton.OnClick:Connect(function()
				win:Close()
			end)
			win:Add(cancelButton)

			reloadButton.Text = "Aplicar ahora"
			reloadButton.AnchorPoint = Vector2.new(0,1)
			reloadButton.Position = UDim2.new(0,5,1,-5)
			reloadButton.Size = UDim2.new(0.5,-5,0,20)
			reloadButton.OnClick:Connect(function()
				Main.Reinit()
			end)

			win:Add(reloadButton,"reloadButton")

			SettingsWindow.ReloadPromptWindow = win
		end
		win:Show()
	end
	
	SettingsWindow.Init = function()
		window = Lib.Window.new()
		window:SetTitle("Ajustes")
		window:Resize(290,380)
		SettingsWindow.Window = window
		
		
		ListFrame = Instance.new("ScrollingFrame")
		ListFrame.Parent = window.GuiElems.Content
		ListFrame.Size = UDim2.new(1, 0,1, -20)
		ListFrame.Position = UDim2.new(0, 0, 0, 0)
		ListFrame.Transparency = 1
		ListFrame.CanvasSize = UDim2.new(0,0,0,0)
		ListFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
		ListFrame.ScrollBarThickness = 16
		ListFrame.BottomImage = ""
		ListFrame.TopImage = ""
		ListFrame.ScrollBarImageColor3 = SK(70)
		ListFrame.ScrollBarImageTransparency = 0
		ListFrame.ZIndex = 2
		ListFrame.BorderSizePixel = 0
		
		local scrollbar = Lib.ScrollBar.new()
		scrollbar.Gui.Parent = window.GuiElems.Content
		scrollbar.Gui.Size = UDim2.new(1, 0,1, -40)
		scrollbar.Gui.Up.ZIndex = 3
		scrollbar.Gui.Down.ZIndex = 3
		
		ListFrame:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
			if ListFrame.AbsoluteCanvasSize ~= ListFrame.AbsoluteWindowSize then
				scrollbar.Gui.Visible = true
			else
				scrollbar.Gui.Visible = false
			end
		end)
		
		local ListLayout = Instance.new("UIListLayout")
		ListLayout.Parent = ListFrame
		ListLayout.Padding = UDim.new(0, 5)
		
		local Padding = Instance.new("UIPadding")
		Padding.Parent = ListFrame
		Padding.PaddingBottom = UDim.new(0, 5)
		Padding.PaddingLeft = UDim.new(0, 10)
		Padding.PaddingRight = UDim.new(0, 10)
		Padding.PaddingTop = UDim.new(0, 5)
		
		
		local Defaults = Main.Defaults()

		local function deepCopy(value)
			if type(value) ~= "table" then return value end
			local copy = {}
			for key, item in pairs(value) do copy[key] = deepCopy(item) end
			return copy
		end

		local function restoreKeys(container, keys)
			return function()
				local target, default = Settings, Defaults
				if container then target, default = Settings[container], Defaults[container] end
				for _, key in ipairs(keys) do target[key] = deepCopy(default[key]) end
				Main.SaveCurrentSettings()
				Main.Notify("Secci\u{00f3}n restaurada. Toca \u{00ab}Aplicar y reiniciar\u{00bb} para verla.", "ok")
			end
		end

		local function AddNumber(title, tbl, key, minimum, maximum, allowZero, onChange)
			local box = AddTextbox(title, tostring(tbl[key]), 40)
			box.FocusLost:Connect(function()
				local value = tonumber(box.Text)
				if value == nil then
					value = tbl[key]
				elseif not (allowZero and value == 0) then
					value = math.clamp(value, minimum, maximum)
				end
				tbl[key] = value
				box.Text = tostring(value)
				if onChange then onChange(value) end
			end)
			return box
		end

		local statusLabel = AddText("Sin cambios pendientes.")

		AddSeperator("Apariencia", function()
			restoreKeys(nil, {"SkinName", "ClassIcon"})()
			Settings.Window.Transparency = Defaults.Window.Transparency
			Settings.Window.TitleOnMiddle = Defaults.Window.TitleOnMiddle
			Settings.Window.QuickStart = Defaults.Window.QuickStart
		end)

		local skinDropdown = AddDropdown("Tema (al reiniciar)", Skin.Names, Settings.SkinName or "Negro", false, 110)
		skinDropdown.OnSelect:Connect(function()
			Settings.SkinName = skinDropdown.Selected
		end)

		local classIcon = AddDropdown("Iconos de clase (al reiniciar)", {"Old", "NewDark", "Vanilla3"}, Settings.ClassIcon, false, 100)
		classIcon.OnSelect:Connect(function()
			Settings.ClassIcon = classIcon.Selected
		end)

		local bgTransparency = AddTextbox("Transparencia de ventanas, 0 a 0.9 (al reiniciar)", tostring(Settings.Window.Transparency or 0), 40)
		bgTransparency.FocusLost:Connect(function()
			local value = tonumber(bgTransparency.Text)
			if value == nil then value = Settings.Window.Transparency or 0 end
			value = math.clamp(value, 0, 0.9)
			Settings.Window.Transparency = value
			bgTransparency.Text = tostring(value)
		end)

		local titleonmiddle = AddCheckbox("T\u{00ed}tulo de ventanas al centro (al reiniciar)", Settings.Window.TitleOnMiddle)
		titleonmiddle.OnInput:Connect(function()
			Settings.Window.TitleOnMiddle = titleonmiddle.Toggled
		end)

		local quickstart = AddCheckbox("Inicio r\u{00e1}pido (solo muestra la carga si tarda)", Settings.Window.QuickStart)
		quickstart.OnInput:Connect(function()
			Settings.Window.QuickStart = quickstart.Toggled
		end)

		AddSeperator("Ventanas", function()
			Settings.Window.Docking = Defaults.Window.Docking
			Settings.Layout = deepCopy(Defaults.Layout)
			Main.SaveCurrentSettings()
			Main.Notify("Secci\u{00f3}n restaurada. Toca \u{00ab}Aplicar y reiniciar\u{00bb} para verla.", "ok")
		end)

		local docking = AddCheckbox("Acoplar ventanas a los lados (al reiniciar)", Settings.Window.Docking == nil and not Device.IsTouch or Settings.Window.Docking)
		docking.OnInput:Connect(function()
			Settings.Window.Docking = docking.Toggled
		end)

		AddText("En m\u{00f3}vil o tablet. 0 = autom\u{00e1}tico.")
		AddNumber("Explorer, ancho", Settings.Layout, "ExplorerW", 200, 1200, true)
		AddNumber("Explorer, alto", Settings.Layout, "ExplorerH", 140, 900, true)
		AddNumber("Propiedades, ancho", Settings.Layout, "PropertiesW", 200, 1200, true)
		AddNumber("Propiedades, alto", Settings.Layout, "PropertiesH", 140, 900, true)

		local rememberLayout = AddCheckbox("Recordar posici\u{00f3}n y tama\u{00f1}o", Settings.Layout.Remember)
		rememberLayout.OnInput:Connect(function()
			Settings.Layout.Remember = rememberLayout.Toggled
			if rememberLayout.Toggled then pcall(Main.CaptureLayout) end
		end)

		AddSeperator("Dispositivo")

		local inputs = {}
		if Device.HasTouch then inputs[#inputs + 1] = "t\u{00e1}ctil" end
		if Device.HasMouse then inputs[#inputs + 1] = "rat\u{00f3}n" end
		if Device.HasKeyboard then inputs[#inputs + 1] = "teclado" end
		AddText("Tipo: " .. tostring(Device.Type))
		AddText("Entrada: " .. (#inputs > 0 and table.concat(inputs, ", ") or "ninguna detectada"))

		local perDevice = AddCheckbox("Ajustes independientes por dispositivo", Main.PerDevice())
		perDevice.OnInput:Connect(function()
			Main.SetPerDevice(perDevice.Toggled)
			Main.SaveCurrentSettings()
			Main.Notify(perDevice.Toggled
				and ("Cada tipo de dispositivo tendr\u{00e1} sus propios ajustes. Ahora: " .. tostring(Device.Type) .. ".")
				or "Todos los dispositivos usar\u{00e1}n los mismos ajustes.", "info")
		end)

		AddSeperator("Explorer", function()
			restoreKeys("Explorer", {"Sorting", "ClickToRename", "AutoUpdateSearch", "PartSelectionBox", "GuiSelectionBox", "CopyPathUseGetChildren", "Breadcrumb", "UseNameWidth", "ShowSeen"})()
		end)

		local sorting = AddCheckbox("Orden alfab\u{00e9}tico", Settings.Explorer.Sorting)
		sorting.OnInput:Connect(function()
			pcall(Explorer.SetSortingEnabled, sorting.Toggled)
			Settings.Explorer.Sorting = sorting.Toggled
		end)

		local clickRename = AddCheckbox("Tocar de nuevo para renombrar", Settings.Explorer.ClickToRename)
		clickRename.OnInput:Connect(function()
			Settings.Explorer.ClickToRename = clickRename.Toggled
		end)

		local autoSearch = AddCheckbox("Actualizar la b\u{00fa}squeda sola", Settings.Explorer.AutoUpdateSearch)
		autoSearch.OnInput:Connect(function()
			Settings.Explorer.AutoUpdateSearch = autoSearch.Toggled
		end)

		local partSelectionBox = AddCheckbox("Resaltar partes seleccionadas", Settings.Explorer.PartSelectionBox)
		partSelectionBox.OnInput:Connect(function()
			Settings.Explorer.PartSelectionBox = partSelectionBox.Toggled
		end)

		local guiSelectionBox = AddCheckbox("Resaltar interfaces seleccionadas", Settings.Explorer.GuiSelectionBox)
		guiSelectionBox.OnInput:Connect(function()
			Settings.Explorer.GuiSelectionBox = guiSelectionBox.Toggled
		end)

		local copypathUseChildren = AddCheckbox("Copiar ruta usando GetChildren", Settings.Explorer.CopyPathUseGetChildren)
		copypathUseChildren.OnInput:Connect(function()
			Settings.Explorer.CopyPathUseGetChildren = copypathUseChildren.Toggled
		end)

		local seenBox = AddCheckbox("Marcar los scripts que ya abriste", Settings.Explorer.ShowSeen ~= false)
		seenBox.OnInput:Connect(function()
			Settings.Explorer.ShowSeen = seenBox.Toggled
			pcall(Explorer.PerformRefresh)
		end)
		AddButton("Limpiar los scripts vistos de este juego", function()
			Explorer.ClearSeen()
			Main.Notify("Se limpiaron las marcas de este juego.", "ok")
		end)

		local nameWidth = AddCheckbox("Ancho de fila según el nombre (al reiniciar)", Settings.Explorer.UseNameWidth)
		nameWidth.OnInput:Connect(function()
			Settings.Explorer.UseNameWidth = nameWidth.Toggled
		end)

		local crumbBox = AddCheckbox("Mostrar ruta del objeto", Settings.Explorer.Breadcrumb ~= false)
		crumbBox.OnInput:Connect(function()
			Settings.Explorer.Breadcrumb = crumbBox.Toggled
		end)

		AddSeperator("Propiedades", function()
			restoreKeys("Properties", {"ShowDeprecated", "ShowHidden", "ShowAttributes", "ClearOnFocus", "NumberRounding", "HighlightModified"})()
		end)

		local showDeprecated = AddCheckbox("Mostrar obsoletas", Settings.Properties.ShowDeprecated)
		showDeprecated.OnInput:Connect(function()
			Settings.Properties.ShowDeprecated = showDeprecated.Toggled
		end)

		local showHidden = AddCheckbox("Mostrar ocultas", Settings.Properties.ShowHidden)
		showHidden.OnInput:Connect(function()
			Settings.Properties.ShowHidden = showHidden.Toggled
		end)

		local showAttributes = AddCheckbox("Mostrar atributos", Settings.Properties.ShowAttributes)
		showAttributes.OnInput:Connect(function()
			Settings.Properties.ShowAttributes = showAttributes.Toggled
		end)

		local highlightModified = AddCheckbox("Resaltar las que cambiaste", Settings.Properties.HighlightModified ~= false)
		highlightModified.OnInput:Connect(function()
			Settings.Properties.HighlightModified = highlightModified.Toggled
		end)

		local clearOnFocus = AddCheckbox("Borrar el valor al tocar", Settings.Properties.ClearOnFocus)
		clearOnFocus.OnInput:Connect(function()
			Settings.Properties.ClearOnFocus = clearOnFocus.Toggled
		end)

		AddNumber("Decimales de los n\u{00fa}meros", Settings.Properties, "NumberRounding", 0, 8, false)

		AddSeperator("Herramientas", function()
			Settings.ScriptViewer = deepCopy(Defaults.ScriptViewer)
			Settings.Decompiler = deepCopy(Defaults.Decompiler)
			Main.SaveCurrentSettings()
			Main.Notify("Secci\u{00f3}n restaurada. Toca \u{00ab}Aplicar y reiniciar\u{00bb} para verla.", "ok")
		end)

		local showMoreInfo = AddCheckbox("Info extra en scripts descompilados", Settings.ScriptViewer.ShowMoreInfo)
		showMoreInfo.OnInput:Connect(function()
			Settings.ScriptViewer.ShowMoreInfo = showMoreInfo.Toggled
		end)

		AddText("Si el ejecutor no descompila, usa el de respaldo.")
		local decompilerOption = {"Konstant", "AdvancedDecompiler", "Shiny"}
		local decompiler = AddDropdown("Descompilador de respaldo", decompilerOption, Settings.Decompiler.DecompilerFallback, false, 125)
		decompiler.OnSelect:Connect(function()
			Settings.Decompiler.DecompilerFallback = decompiler.Selected
		end)

		local ShinyPort = AddTextbox("Puerto del descompilador Shiny", tostring(Settings.Decompiler.ShinyDecompilerPort), 50)
		ShinyPort.FocusLost:Connect(function()
			local portinput = tonumber(ShinyPort.Text)
			if not portinput or portinput <= 0 or portinput > 65535 then
				ShinyPort.Text = tostring(Settings.Decompiler.ShinyDecompilerPort)
			else
				Settings.Decompiler.ShinyDecompilerPort = math.floor(portinput)
			end
		end)

		local fallbackSeconds = AddTextbox("Segundos antes de probar el respaldo", tostring(Settings.Decompiler.FallbackSeconds), 50)
		fallbackSeconds.FocusLost:Connect(function()
			local seconds = tonumber(fallbackSeconds.Text)
			if not seconds then
				fallbackSeconds.Text = tostring(Settings.Decompiler.FallbackSeconds)
			else
				Settings.Decompiler.FallbackSeconds = math.clamp(math.floor(seconds), 5, 120)
				fallbackSeconds.Text = tostring(Settings.Decompiler.FallbackSeconds)
			end
		end)

		local preferFallback = AddCheckbox("Preferir el descompilador de respaldo", Settings.Decompiler.PreferDecompilerFallback)
		preferFallback.OnInput:Connect(function()
			Settings.Decompiler.PreferDecompilerFallback = preferFallback.Toggled
		end)

		AddSeperator("Rendimiento", function()
			Settings.Performance = deepCopy(Defaults.Performance)
			Main.SaveCurrentSettings()
			Main.Notify("Secci\u{00f3}n restaurada. Toca \u{00ab}Aplicar y reiniciar\u{00bb} para verla.", "ok")
		end)

		local autoPreview, viewerRate, watchLimit, reduceAnimations
		local performanceProfile = AddDropdown("Perfil de rendimiento", {"Ligero", "Equilibrado", "Completo"}, Settings.Performance.Profile, false, 110)
		performanceProfile.OnSelect:Connect(function()
			local chosen = Main.PerformanceProfiles[performanceProfile.Selected]
			if not chosen then return end
			for key, value in pairs(chosen) do Settings.Performance[key] = value end
			Settings.Performance.Profile = performanceProfile.Selected
			autoPreview:SetState(chosen.AutoPreview)
			viewerRate.Text = tostring(chosen.ViewerRate)
			watchLimit.Text = tostring(chosen.WatchLimit)
			pcall(function() Apps.ModelViewer.ApplyRate() end)
		end)

		autoPreview = AddCheckbox("Vista previa autom\u{00e1}tica del visor", Settings.Performance.AutoPreview)
		autoPreview.OnInput:Connect(function()
			Settings.Performance.AutoPreview = autoPreview.Toggled
		end)

		reduceAnimations = AddCheckbox("Reducir animaciones", Settings.Performance.ReduceAnimations)
		reduceAnimations.OnInput:Connect(function()
			Settings.Performance.ReduceAnimations = reduceAnimations.Toggled
		end)

		viewerRate = AddNumber("Actualizaciones del visor por segundo", Settings.Performance, "ViewerRate", 1, 10, false, function()
			pcall(function() Apps.ModelViewer.ApplyRate() end)
		end)
		watchLimit = AddNumber("L\u{00ed}mite del Vigilante (al reiniciar)", Settings.Performance, "WatchLimit", 30, 500, false)

		AddSeperator("Perfiles")

		AddText("Plantillas listas para usar:")
		local presetDropdown = AddDropdown("Plantilla", Main.PresetNames, nil, true, 130)
		AddButton("Aplicar plantilla", function()
			local name = presetDropdown.Selected
			if not name or name == "" then return Main.Notify("Elige una plantilla de la lista.") end
			Main.ApplyPreset(name)
			Main.SaveCurrentSettings()
			SettingsWindow.ReloadPrompt()
		end)

		AddText("Tus perfiles guardados:")
		local profileDropdown = AddDropdown("Perfil", Main.ListProfiles(), nil, true, 130)
		local profileName = AddTextbox("Nombre nuevo", "", 110)

		AddButton("Guardar perfil con ese nombre", function()
			local ok, result = Main.SaveProfile(profileName.Text)
			if ok then
				profileDropdown:SetOptions(Main.ListProfiles())
				Main.Notify("Perfil guardado: " .. result, "ok")
			else
				Main.Notify(result)
			end
		end)
		AddButton("Cargar el perfil elegido", function()
			local ok, problem = Main.LoadProfile(profileDropdown.Selected)
			if ok then
				Main.SaveCurrentSettings()
				SettingsWindow.ReloadPrompt()
			else
				Main.Notify(problem or "No se pudo cargar el perfil.", "error")
			end
		end)
		AddButton("Borrar el perfil elegido", function()
			local name = profileDropdown.Selected
			if not name or name == "" then return Main.Notify("Elige un perfil de la lista.") end
			Main.DeleteProfile(name)
			profileDropdown:SetOptions(Main.ListProfiles())
			Main.Notify("Perfil borrado: " .. name, "ok")
		end)

		AddText("Compartir ajustes:")
		AddButton("Copiar mis ajustes", function()
			if not env.setclipboard then return Main.Notify("Tu ejecutor no permite copiar.") end
			pcall(Main.CaptureLayout)
			local data = Main.ExportSettings()
			if data then
				env.setclipboard(data)
				Main.Notify("Ajustes copiados al portapapeles.", "ok")
			end
		end)
		local importBox = AddTextbox("Pegar ajustes aqu\u{00ed}", "", 110)
		AddButton("Importar los ajustes pegados", function()
			local ok, problem = Main.ImportSettingsText(importBox.Text)
			if ok then
				importBox.Text = ""
				Main.SaveCurrentSettings()
				SettingsWindow.ReloadPrompt()
			else
				Main.Notify(problem)
			end
		end)

		AddSeperator("Sistema")

		local execName, execVersion = "Desconocido", ""
		pcall(function()
			if identifyexecutor then
				local n, v = identifyexecutor()
				execName = tostring(n or "Desconocido")
				execVersion = v and (" " .. tostring(v)) or ""
			elseif service.RunService:IsStudio() then
				execName = "Roblox Studio"
			end
		end)

		AddText("Ejecutor: " .. execName .. execVersion)
		AddText("AlanUIdex+: v" .. Main.Version)
		AddText("Creado por: @alanbeikersFFXD")
		AddText("Basado en: Dex++ (Chillz)")
		local deviceLabel = AddText("Dispositivo: ...")
		local perfLabel = AddText("Rendimiento: ...")

		local statsOk, statsService = pcall(function() return game:GetService("Stats") end)
		local memLabel
		if statsOk and statsService then
			local okMem, mem = pcall(function() return statsService:GetTotalMemoryUsageMb() end)
			if okMem and type(mem) == "number" and mem > 0 then
				memLabel = AddText("Memoria (aprox.): ...")
			end
		end

		local baselineSnapshot = table.clone(Settings)
		baselineSnapshot.Layout = nil
		local baseline = Main.ExportSettings(baselineSnapshot)
		local lastSaved = baseline

		local frames, lastTick = 0, os.clock()
		Resources.Connect(service.RunService.Heartbeat, function()
			frames = frames + 1
			local now = os.clock()
			if now - lastTick < 1 then return end
			local interval = now - lastTick
			local fps = math.floor(frames / interval + 0.5)
			local ms = math.floor(interval / frames * 10000 + 0.5) / 10
			frames, lastTick = 0, now
			if window.Closed or window.Minimized then return end

			local theme = Skin.Themes[Skin.Active]
			local snapshot = table.clone(Settings)
			snapshot.Layout = nil
			local current = Main.ExportSettings(snapshot)
			if current and current ~= lastSaved then
				Main.SaveCurrentSettings()
				lastSaved = current
			end
			statusLabel.Text = (current and current ~= baseline) and "Cambios guardados. Toca \u{00ab}Aplicar y reiniciar\u{00bb}." or "Sin cambios pendientes."
			perfLabel.Text = "Rendimiento: " .. fps .. " FPS · " .. ms .. " ms"
			perfLabel.TextColor3 = (fps >= 50 and theme.Exito) or (fps >= 30 and theme.Aviso) or theme.Peligro

			local vp = Device.Viewport
			deviceLabel.Text = "Dispositivo: " .. Device.Type .. " · " .. math.floor(vp.X) .. "x" .. math.floor(vp.Y)

			if memLabel then
				local okMem, mem = pcall(function() return statsService:GetTotalMemoryUsageMb() end)
				if okMem and type(mem) == "number" then
					memLabel.Text = "Memoria (aprox.): " .. math.floor(mem) .. " MB"
				end
			end
		end)

		AddSeperator("Capacidades del ejecutor")

		local genv = (getgenv and getgenv()) or getfenv()
		local probeFile = "DataExplorer/probe.tmp"
		local caps = {
			{"Guardar archivos", {"writefile"}, "ajustes y exportar", function(g) g.writefile(probeFile, "1") return true end},
			{"Leer archivos", {"readfile"}, "ajustes y plugins", function(g) return g.readfile(probeFile) ~= nil end},
			{"Crear carpetas", {"makefolder"}, "carpetas de trabajo"},
			{"Portapapeles", {"setclipboard", "toclipboard"}, "copiar rutas y datos"},
			{"Solicitudes HTTP", {"request", "http_request"}, "descarga de la API"},
			{"Ejecutar c\u{00f3}digo", {"loadstring"}, "consola y plugins", function(g) return g.loadstring("return 1")() == 1 end},
			{"Descompilar", {"decompile"}, "visor de scripts"},
			{"Bytecode de scripts", {"getscriptbytecode"}, "visor de scripts"},
			{"Guardar modelos", {"saveinstance", "savegame"}, "bot\u{00f3}n Guardar del visor"},
			{"Instancias nil", {"getnilinstances"}, "árbol de instancias nil", function(g) return type(g.getnilinstances()) == "table" end},
			{"M\u{00f3}dulos cargados", {"getloadedmodules"}, "lista de m\u{00f3}dulos", function(g) return type(g.getloadedmodules()) == "table" end},
			{"Hooks de funciones", {"hookmetamethod"}, "bloqueo de remotos"},
			{"Entorno global", {"getgenv"}, "instancia única", function(g) return type(g.getgenv()) == "table" end},
		}
		local theme = Skin.Themes[Skin.Active]
		for _, cap in ipairs(caps) do
			local has = false
			for _, name in ipairs(cap[2]) do
				local ok, value = pcall(function() return genv[name] end)
				if ok and value ~= nil then has = true break end
			end
			local state, color = "No", theme.Peligro
			if has then
				state, color = "Disponible, sin verificar", theme.Aviso
				if cap[4] and pcall(cap[4], genv) then state, color = "Sí", theme.Exito end
			end
			local line = AddText(cap[1] .. ": " .. state .. " (" .. cap[3] .. ")")
			line.TextColor3 = color
		end

		local BackgroundreloadButton = Lib.Frame.new()
		BackgroundreloadButton.Gui.Parent = window.GuiElems.Content
		BackgroundreloadButton.Size = UDim2.new(1,0, 0,20)
		BackgroundreloadButton.Position = UDim2.new(0,0, 1,-20)
		
		local LabelreloadButton = Lib.Label.new()
		LabelreloadButton.Gui.Parent = window.GuiElems.Content
		LabelreloadButton.Size = UDim2.new(1,0, 0,20)
		LabelreloadButton.Position = UDim2.new(0,0, 1,-20)
		LabelreloadButton.Gui.Text = "Aplicar y reiniciar"
		LabelreloadButton.Gui.TextXAlignment = Enum.TextXAlignment.Center
		
		local reloadButton = Instance.new("TextButton")
		reloadButton.Parent = BackgroundreloadButton.Gui
		reloadButton.Size = UDim2.new(1,0, 1,0)
		reloadButton.Position = UDim2.new(0,0, 0,0)
		reloadButton.Transparency = 1
		
		reloadButton.MouseButton1Click:Connect(function()
			window:SetTitle("Ajustes - guardando")
			
			Main.SaveCurrentSettings()
			
			window:SetTitle("Ajustes - guardado")
			SettingsWindow.ReloadPrompt()
			task.wait(3)
			
			window:SetTitle("Ajustes")
		end)
	end

	return SettingsWindow
end

if gethsfuncs then
	_G.moduleData = {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
else
	return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end
end,
}
local oldgame = oldgame or game

local Main, Explorer, Properties, ScriptViewer, Console, SaveInstance, ModelViewer, SettingsWindow, DefaultSettings, Notebook, Lib
local API, RMD

DefaultSettings = (function()
	local rgb = Color3.fromRGB	
	
	return {
		Explorer = {
			_Recurse = true,
			Sorting = true,
			TeleportToOffset = Vector3.new(0,0,0),
			ClickToRename = true,
			AutoUpdateSearch = true,
			PartSelectionBox = true,
			GuiSelectionBox = true,
			CopyPathUseGetChildren = true,
			Breadcrumb = true,
			UseNameWidth = false,
			ShowSeen = true
		},
		Properties = {
			_Recurse = true,
			MaxConflictCheck = 50,
			ShowDeprecated = true,
			ShowHidden = false,
			ClearOnFocus = false,
			NumberRounding = 3,
			HighlightModified = true,
			ShowAttributes = true,
			MaxAttributes = 50,
			ScaleType = 0
		},
		Theme = {
			_Recurse = true,
			Main1 = SK(52),
			Main2 = SK(45),
			Outline1 = SK(33),
			Outline2 = SK(55),
			Outline3 = SK(30),
			TextBox = SK(38),
			Menu = SK(32),
			ListSelection = Skin.Accent,
			Button = SK(60),
			ButtonHover = SK(68),
			ButtonPress = SK(40),
			Highlight = SK(75),
			Text = Skin.Text,
			PlaceholderText = SK(100),
			Important = Skin.Danger,
			ExplorerIconMap = "",
			MiscIconMap = "",
			Syntax = {
				Text = rgb(204,204,204),
				Background = SK(36),
				Selection = rgb(255,255,255),
				SelectionBack = Skin.Accent,
				Operator = rgb(204,204,204),
				Number = rgb(255,198,0),
				String = rgb(173,241,149),
				Comment = rgb(102,102,102),
				Keyword = rgb(248,109,124),
				Error = rgb(255,0,0),
				FindBackground = rgb(141,118,0),
				MatchingWord = rgb(85,85,85),
				BuiltIn = rgb(132,214,247),
				CurrentLine = rgb(45,50,65),
				LocalMethod = rgb(253,251,172),
				LocalProperty = rgb(97,161,241),
				Nil = rgb(255,198,0),
				Bool = rgb(255,198,0),
				Function = rgb(248,109,124),
				Local = rgb(248,109,124),
				Self = rgb(248,109,124),
				FunctionName = rgb(253,251,172),
				Bracket = rgb(204,204,204)
			},
		},
		ScriptViewer = {
			_Recurse = true,
			FontSize = 16,
			ShowMoreInfo = true;
		},
		Window = {
			_Recurse = true,
			TitleOnMiddle = false,
			QuickStart = false,
			Transparency = 0,
			Docking = not Device.IsTouch
		},
		Layout = {
			_Recurse = true,
			Remember = false,
			ExplorerW = 0, ExplorerH = 0, ExplorerX = -1, ExplorerY = -1,
			PropertiesW = 0, PropertiesH = 0, PropertiesX = -1, PropertiesY = -1
		},
		SaveInstance = {
			_Recurse = true,
			FileName = "Place_{PLACEID}_{PLACE}_{TIMESTAMP}",
			Scope = "Todo el juego",
			Mode = "optimized",
			Binary = false,
			ReadMe = false,
			SafeMode = false,
			ShutdownWhenDone = false,
			NilInstances = false,
			SavePlayers = false,
			RemovePlayerCharacters = true,
			IsolateLocalPlayer = false,
			IsolateStarterPlayer = true,
			SaveNonCreatable = false,
			IgnoreNotArchivable = true,
			IgnoreDefaultProps = true,
			Decompile = true,
			DecompileTimeout = 10,
			MaxThreads = 3,
			DecompileIgnore = "Chat,CoreGui,CorePackages",
			DecompileJobless = false,
			SaveBytecode = false,
			ShowStatus = true
		},
		Performance = {
			_Recurse = true,
			Profile = "Equilibrado",
			AutoPreview = true,
			ReduceAnimations = false,
			ViewerRate = 5,
			WatchLimit = 150
		},
		Decompiler = {
			_Recurse = true,
			DecompilerFallback = "Konstant",
			PreferDecompilerFallback = false,
			ShinyDecompilerPort = 3000,
			FallbackSeconds = 20,
		},
		
		RemoteBlockWriteAttribute = false,
		ClassIcon = "NewDark",
		SkinName = "Alan",
		
	}
end)()

local Settings = (function()
	local function copy(value)
		if type(value) ~= "table" then return value end
		local result = {}
		for key, item in pairs(value) do result[key] = copy(item) end
		return result
	end
	return copy(DefaultSettings or {})
end)()
local Apps = {}
local env = {}

local service = setmetatable({},{__index = function(self,name)
	local serv = cloneref(game:GetService(name))
	self[name] = serv
	return serv
end})
local plr = service.Players.LocalPlayer or service.Players.PlayerAdded:wait()

local create = function(data)
	local insts = {}
	for i,v in pairs(data) do insts[v[1]] = Instance.new(v[2]) end

	for _,v in pairs(data) do
		for prop,val in pairs(v[3]) do
			if type(val) == "table" then
				insts[v[1]][prop] = insts[val[1]]
			else
				insts[v[1]][prop] = val
			end
		end
	end

	return insts[1]
end

local createSimple = function(class,props)
	local inst = Instance.new(class)
	for i,v in next,props do
		inst[i] = v
	end
	return inst
end

Main = (function()
	local Main = {}

	Main.ModuleList = {"Explorer","Properties","ScriptViewer","Console","SaveInstance","ModelViewer","SettingsWindow"}
	Main.Elevated = false
	Main.AllowDraggableOnMobile = true
	Main.Version = "0.15"
	Main.SchemaVersion = 2
	Main.Migrations = {
		[2] = function(saved)
			saved.Explorer = type(saved.Explorer) == "table" and saved.Explorer or {}
			saved.Explorer.HiddenServices = saved.Explorer.HiddenServices or {}
		end
	}
	Main.Mouse = plr:GetMouse()
	Main.AppControls = {}
	Main.Apps = Apps
	Main.MenuApps = {}
	Main.Sources = {
		Repo = "alanbeikers9/DataExplorer",
		Branch = "main",
		Third = {
			RMD = "https://raw.githubusercontent.com/CloneTrooper1019/Roblox-Client-Tracker/roblox/ReflectionMetadata.xml",
			SaveInstance = "https://raw.githubusercontent.com/luau/SynSaveInstance/main/saveinstance.luau",
			Decompiler = "https://raw.githubusercontent.com/AZYsGithub/Advanced-Decompiler-V3/refs/heads/main/init.lua"
		}
	}

	Main.Own = function(path)
		return "https://raw.githubusercontent.com/"..Main.Sources.Repo.."/"..Main.Sources.Branch.."/"..path
	end

	Main.FetchErrors = {}

	Main.FetchFirst = function(urls, validate)
		Main.FetchErrors = {}
		for _, url in ipairs(urls) do
			local ok, body = pcall(function() return oldgame:HttpGet(url) end)
			if not ok then
				table.insert(Main.FetchErrors, url.." -> "..tostring(body))
			elseif type(body) ~= "string" or #body == 0 then
				table.insert(Main.FetchErrors, url.." -> respuesta vacia")
			elseif validate and not validate(body) then
				table.insert(Main.FetchErrors, url.." -> formato inesperado: "..body:sub(1,60))
			else
				return body, url
			end
		end
		return nil
	end

	Main.DisplayOrders = {
		SideWindow = 8,
		Window = 10,
		Menu = 100000,
		Core = 101000
	}
	
	Main.Plugins = {}
	
	
	Main.GetRandomString = function()
		local output = ""
		for i = 2, 25 do
			output = output .. string.char(math.random(1,250))
		end
		
		return output
	end
	
	
	Main.SecureGui = function(gui)
		gui.Name = "_DPP_".. Main.GetRandomString()
		Main.OwnedGuis = Main.OwnedGuis or {}
		table.insert(Main.OwnedGuis, gui)
		if gethui then
			gui.Parent = gethui()
		elseif syn and syn.protect_gui then
			syn.protect_gui(gui)
			gui.Parent = service.CoreGui
		elseif protect_gui then
			protect_gui(gui)
			gui.Parent = service.CoreGui
		elseif protectgui then
			protectgui(gui)
			gui.Parent = service.CoreGui
		else
			if Main.Elevated then
				gui.Parent = service.CoreGui
			else
				gui.Parent = service.Players.LocalPlayer:WaitForChild("PlayerGui")
			end
		end
	end

	Main.GetInitDeps = function()
		return {
			Main = Main,
			Lib = Lib,
			Apps = Apps,
			Settings = Settings,

			API = API,
			RMD = RMD,
			env = env,
			service = service,
			plr = plr,
			create = create,
			createSimple = createSimple
		}
	end

	Main.Error = function(str)
		if rconsoleprint then rconsoleprint("AlanUIdex+ ERROR: "..tostring(str).."\n") end
		error("AlanUIdex+: "..tostring(str), 0)
	end

	Main.Bundled = function(...)
		local path = {...}
		local ok, result = pcall(function()
			local current = script
			for _, name in path do
				current = current:FindFirstChild(name)
				if not current then return nil end
			end
			return require(current)
		end)
		if ok then return result end
		return nil
	end

	Main.Notify = function(text, kind)
		warn("AlanUIdex+: " .. text)
		pcall(function()
			if Main.Toast then Main.Toast:Destroy() end
			local theme = Skin.Themes[Skin.Active]
			local color, glyph = theme.Aviso, "!"
			if kind == "ok" then
				color, glyph = theme.Exito, "\u{2713}"
			elseif kind == "error" then
				color, glyph = theme.Peligro, "\u{00d7}"
			elseif kind == "info" then
				color, glyph = Skin.Accent, "i"
			end
			local camera = workspace.CurrentCamera
			local width = math.min(360, camera and camera.ViewportSize.X - 24 or 360)
			local textHeight = service.TextService:GetTextSize(text, 13, Enum.Font.Gotham, Vector2.new(width - 52, 200)).Y
			local height = math.clamp(textHeight + 20, 40, 110)
			local duration = math.clamp(2.5 + #text / 30, 3.5, 7)
			local function new(class, props, parent)
				local object = Instance.new(class)
				for name, value in props do object[name] = value end
				object.Parent = parent
				return object
			end
			local gui = new("ScreenGui", {DisplayOrder = 1000000}, nil)
			local card = new("Frame", {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 34), Size = UDim2.fromOffset(width, height), BackgroundColor3 = SK(38), BorderSizePixel = 0}, gui)
			new("UICorner", {CornerRadius = UDim.new(0, 10)}, card)
			new("UIStroke", {Color = SK(60), Thickness = 1}, card)
			local badge = new("TextLabel", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(22, 22), BackgroundColor3 = color, BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = SK(20), Text = glyph}, card)
			new("UICorner", {CornerRadius = UDim.new(1, 0)}, badge)
			new("TextLabel", {Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -52, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 13, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Skin.Text, Text = text}, card)
			local timer = new("Frame", {Position = UDim2.new(0, 10, 1, -3), Size = UDim2.new(1, -20, 0, 2), BackgroundColor3 = color, BorderSizePixel = 0}, card)
			Main.Toast = gui
			Lib.ShowGui(gui)
			service.TweenService:Create(card, TweenInfo.new(Lib.AnimTime(0.18), Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, 0, 0, 50)}):Play()
			service.TweenService:Create(timer, TweenInfo.new(duration, Enum.EasingStyle.Linear), {Size = UDim2.new(0, 0, 0, 2)}):Play()
			task.delay(duration, function() gui:Destroy() end)
		end)
	end

	Main.LoadModule = function(name)
		local control
		if EmbeddedModules and EmbeddedModules[name] then
			control = EmbeddedModules[name]()
		else
			control = Main.Bundled("Modules", name)
		end
		if not control then Main.Error("Missing Embedded Module: "..name) end

		Main.AppControls[name] = control
		control.InitDeps(Main.GetInitDeps())

		local moduleData = control.Main()
		Apps[name] = moduleData
		return moduleData
	end

	Main.LoadPluginFile = function(pluginDir)
		if env.readfile then
			if isfile(pluginDir) then
				local preloadedPlugin = loadfile and loadfile(pluginDir) or loadstring(env.readfile(pluginDir))
				local loadedPlugin = preloadedPlugin()
				
				local control = loadedPlugin
				control.InitDeps(Main.GetInitDeps())

				local moduleData = control.Main()
				Apps[pluginDir] = moduleData
				Main.AppControls[pluginDir] = control
				
				moduleData.PluginData = control.PluginData
				
				return moduleData
			else
				Main.Error("CANNOT FIND FILE MODULE "..pluginDir)
			end
		end
	end

	Main.LoadModules = function()
		for i,v in pairs(Main.ModuleList) do
			local s,e = pcall(Main.LoadModule,v)
			if not s then
				Main.Error("FAILED LOADING " .. v .. " CAUSE " .. e)
			end
		end

		Explorer = Apps.Explorer
		Properties = Apps.Properties
		ScriptViewer = Apps.ScriptViewer
		Console = Apps.Console
		SaveInstance = Apps.SaveInstance
		ModelViewer = Apps.ModelViewer
		Notebook = Apps.Notebook
		SettingsWindow = Apps.SettingsWindow
		
		
		local appTable = {
			Explorer = Explorer,
			Properties = Properties,
			ScriptViewer = ScriptViewer,
			Console = Console,
			SaveInstance = SaveInstance,
			ModelViewer = ModelViewer,
			Notebook = Notebook,
			SettingsWindow = SettingsWindow
		}
		
		

		Main.AppControls.Lib.InitAfterMain(appTable)
		for i,v in pairs(Main.ModuleList) do
			local control = Main.AppControls[v]
			if control then
				control.InitAfterMain(appTable)
			end
		end
	end

	Main.InitEnv = function()
		env.isonmobile = game:GetService("UserInputService").TouchEnabled
		
		local isStudio = game:GetService("RunService"):IsStudio()
		local ran, chunk = pcall(function() return loadstring("return true") end)
		env.loadstring = ran and type(chunk) == "function" and loadstring or nil
		if not env.loadstring and isStudio then
			local module = Main.Bundled("Modules", "Loadstring")
			env.loadstring = module
		end

		env.isfile = isfile
		env.isfolder = isfolder
		env.readfile = readfile
		env.writefile = writefile
		env.appendfile = appendfile
		env.makefolder = makefolder
		env.listfiles = listfiles
		env.loadfile = loadfile
		env.saveinstance = saveinstance
		if not env.saveinstance and not isStudio and env.loadstring then
			local loaded
			env.saveinstance = function(obj, filepath, options)
				if not loaded then
					local source = Main.FetchFirst({Main.Own("vendor/saveinstance.luau"), Main.Sources.Third.SaveInstance}, function(b) return b:sub(1,3) ~= "404" end)
					if not source then error("no se pudo descargar SaveInstance", 0) end
					local compiled, problem = env.loadstring(source, "saveinstance")
					if not compiled then error(problem, 0) end
					loaded = compiled()
				end
				options = options or {}
				options.FilePath = filepath
				options.Object = obj
				return loaded(options)
			end
		end

		env.parsefile = function(name)
			return tostring(name):gsub("[*\\?:<>|]+", ""):sub(1, 175)
		end

		env.getupvalues = debug.getupvalues or getupvalues or getupvals
		env.getconstants = debug.getconstants or getconstants or getconsts
		env.islclosure = islclosure or is_l_closure
		env.checkcaller = checkcaller
		env.getreg = getreg
		env.getgc = getgc
		
		env.hookfunction = hookfunction
		env.hookmetamethod = hookmetamethod

		env.getscriptbytecode = getscriptbytecode
		env.setfflag = setfflag
		env.protectgui = protect_gui or (syn and syn.protect_gui)
		env.gethui = gethui
		env.setclipboard = setclipboard
		env.getnilinstances = getnilinstances or get_nil_instances
		env.getloadedmodules = getloadedmodules
		
		env.isViableDecompileScript = function(obj)
			if obj:IsA("ModuleScript") then
				return true
			elseif obj:IsA("LocalScript") and (obj.RunContext == Enum.RunContext.Client or obj.RunContext == Enum.RunContext.Legacy) then
				return true
			elseif obj:IsA("Script") and obj.RunContext == Enum.RunContext.Client then
				return true
			end
			return false
		end
		env.request = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request
		
		env.isdecompile = function()
			return typeof(decompile) == "function" or typeof(getscriptbytecode) == "function" or false
		end
		
		env.isdecompilefallback = function()
			return typeof(decompile) ~= "function" or typeof(getscriptbytecode) == "function" or false
		end
		
		
		
		local konstant_last_call = 0
		
		local function KonstantDec(...)
			local API = "http://api.plusgiant5.com"

			local request = env.request

			local function call(konstantType, scriptPath)
				local success, bytecode = pcall(env.getscriptbytecode, scriptPath)

				if (not success) then
					return nil, "no se pudo leer el bytecode: " .. tostring(bytecode)
				end

				local time_elapsed = os.clock() - konstant_last_call
				if time_elapsed <= .5 then
					task.wait(.5 - time_elapsed)
				end

				local httpResult = env.request({
					Url = API .. konstantType,
					Body = bytecode,
					Method = "POST",
					Headers = {
						["Content-Type"] = "text/plain"
					}
				})

				konstant_last_call = os.clock()

				if (httpResult.StatusCode ~= 200) then
					return nil, "el servicio Konstant respondió con error " .. tostring(httpResult.StatusCode)
				else
					return httpResult.Body
				end
			end

			local function konstantDecompile(scriptPath)
				return call("/konstant/decompile", scriptPath)
			end

			return konstantDecompile(...)
		end
		local advanced
		local function ADDec(...)
			if not advanced then
				local source = Main.FetchFirst({Main.Own("vendor/Advanced-Decompiler-V3/init.lua"), Main.Sources.Third.Decompiler}, function(b) return b:sub(1,3) ~= "404" end)
				local compiled = source and env.loadstring and env.loadstring(source)
				advanced = compiled and compiled()
			end
			if not advanced then return nil, "no se pudo cargar Advanced Decompiler" end
			return advanced(...)
		end

		local function ShinyDec(script_instance)
			if typeof(crypt) ~= "table" then return nil, "falta la librería crypt" end
			local success, result = pcall(function()
				return game:HttpGet("http://127.0.0.1:"..tostring(Settings.Decompiler.ShinyDecompilerPort))
			end)
			if not success then return nil, "el descompilador Shiny no está activo o el puerto es incorrecto" end

			local bytecode = getscriptbytecode(script_instance)
			local encoded = crypt.base64encode(bytecode)
			return env.request(
				{
					Url = "http://127.0.0.1:"..tostring(Settings.Decompiler.ShinyDecompilerPort).."/luau/decompile",
					Method = "POST",
					Body = encoded
				}
			).Body
		end
		local function goodText(text)
			return type(text) == "string" and text:find("%S") ~= nil
		end
		local function runFallback(...)
			if typeof(getscriptbytecode) ~= "function" then return nil, "tu ejecutor no entrega el bytecode del script" end
			local fallbackMode = Settings.Decompiler.DecompilerFallback
			local ok, text, why
			if fallbackMode == "Konstant" then
				ok, text, why = pcall(KonstantDec, ...)
			elseif fallbackMode == "AdvancedDecompiler" then
				ok, text, why = pcall(ADDec, ...)
			elseif fallbackMode == "Shiny" then
				ok, text, why = pcall(ShinyDec, ...)
			else
				return nil, "descompilador de respaldo desconocido"
			end
			if not ok then return nil, tostring(text) end
			if goodText(text) then return text end
			return nil, why or "el descompilador de respaldo no devolvió nada"
		end
		env.decompileFallback = runFallback
		env.decompile = function(...)
			local native = typeof(decompile) == "function"
			local reason
			if native and Settings.Decompiler.PreferDecompilerFallback == false then
				local ok, text = pcall(decompile, ...)
				if ok and goodText(text) then return text end
				reason = ok and "el descompilador del ejecutor no devolvió nada" or tostring(text)
				if typeof(getscriptbytecode) ~= "function" then
					if ok then return text end
					error(text, 0)
				end
			end
			local text, why = runFallback(...)
			if text then return text end
			return nil, why or reason
		end

		if identifyexecutor then
			Main.Executor = identifyexecutor()
		end

		Main.GuiHolder = Main.Elevated and service.CoreGui or plr:FindFirstChildOfClass("PlayerGui")

	end

	local function serialize(val)
		if typeof(val) == "Color3" then
			local serializedColor = {}
			serializedColor.R = val.R
			serializedColor.G = val.G
			serializedColor.B = val.B
			return serializedColor
		else
			return val
		end
	end
	
	local function deserialize(val)
		if typeof(val) == "table" then
			if val.R and val.G and val.B then
				return Color3.new(val.R, val.G, val.B)
			else
				return val
			end
		else
			return val
		end
	end
	
	local function fileFunction(name)
		local ok, value = pcall(function() return (getgenv and getgenv() or _G)[name] end)
		if ok and value then return value end
		return env[name]
	end

	Main.ExportSettings = function(source)
		local rawData = source or Settings or DefaultSettings

		local function recur(tbl)
			local newTbl = {}
			for i, v in pairs(tbl) do
				if typeof(v) == "table" then
					newTbl[i] = recur(v)
				else
					newTbl[i] = serialize(v)
				end
			end
			return newTbl
		end

		local serializedData = recur(rawData)

		local s, json = pcall(service.HttpService.JSONEncode, service.HttpService, serializedData)
		if s and json then
			return json
		end
	end



	Main.ApplySettingsData = function(decoded)
		local function recur(tbl)
			local newTbl = {}
			for i, v in pairs(tbl) do
				if typeof(v) == "table" then
					newTbl[i] = deserialize(recur(v))
				else
					newTbl[i] = deserialize(v)
				end
			end
			return newTbl
		end

		local saved = recur(decoded)

		for version = (tonumber(saved.SchemaVersion) or 1) + 1, Main.SchemaVersion do
			local migrate = Main.Migrations[version]
			if migrate then pcall(migrate, saved) end
		end

		local function merge(target, source)
			for k, v in pairs(source) do
				local current = target[k]
				if type(v) == "table" and type(current) == "table" and #v == 0 and #current == 0 and next(current) ~= nil then
					local copy = table.clone(current)
					merge(copy, v)
					target[k] = copy
				else
					target[k] = v
				end
			end
		end
		merge(Settings, saved)

		local restored = 0
		local function validate(target, defaults)
			for key, default in pairs(defaults) do
				if key ~= "_Recurse" and target[key] ~= nil then
					local value = target[key]
					if type(default) == "table" then
						if type(value) ~= "table" then
							target[key] = default
							restored += 1
						elseif default._Recurse then
							validate(value, default)
						end
					elseif typeof(value) ~= typeof(default) then
						target[key] = default
						restored += 1
					end
				end
			end
		end
		validate(Settings, DefaultSettings)
		if restored > 0 then warn("AlanUIdex+: se restauraron " .. restored .. " ajustes con valores inv\u{00e1}lidos.") end
		Settings.SchemaVersion = Main.SchemaVersion
	end

	Main.LoadSettings = function()
		local file = Main.SettingsFile()
		local candidates = {file, (file:gsub("%.json$", ".bak"))}
		if file ~= "DataExplorerSettings.json" then candidates[#candidates + 1] = "DataExplorerSettings.json" end

		local decoded
		local read = fileFunction("readfile")
		for _, name in ipairs(candidates) do
			local got, data = pcall(read or error, name)
			if got and data and data ~= "" then
				local parsed, result = pcall(service.HttpService.JSONDecode, service.HttpService, data)
				if parsed and type(result) == "table" then
					decoded = result
					break
				else
					warn("AlanUIdex+: el archivo " .. name .. " est\u{00e1} da\u{00f1}ado, se probar\u{00e1} otro.")
				end
			end
		end

		Main.ResetSettings()
		if decoded then Main.ApplySettingsData(decoded) end
	end

	Main.CleanProfileName = function(name)
		local clean = tostring(name or ""):gsub("[^%w%-_ ]", ""):gsub("^%s+", ""):gsub("%s+$", "")
		return clean:sub(1, 30)
	end

	Main.ListProfiles = function()
		local names = {}
		pcall(function()
			for _, path in ipairs(fileFunction("listfiles")(Main.ProfileFolder)) do
				local name = tostring(path):match("([^/\\]+)%.json$")
				if name then names[#names + 1] = name end
			end
		end)
		table.sort(names)
		return names
	end

	Main.SaveProfile = function(name)
		name = Main.CleanProfileName(name)
		if name == "" then return false, "Escribe un nombre para el perfil." end
		local write = fileFunction("writefile")
		if not write then return false, "Tu ejecutor no permite guardar archivos." end
		pcall(function()
			local makeFolder, isFolder = fileFunction("makefolder"), fileFunction("isfolder")
			if makeFolder and not (isFolder and isFolder(Main.ProfileFolder)) then makeFolder(Main.ProfileFolder) end
		end)
		pcall(Main.CaptureLayout)
		Settings.SchemaVersion = Main.SchemaVersion
		local data = Main.ExportSettings()
		if not data then return false, "No se pudieron preparar los ajustes." end
		if not pcall(write, Main.ProfileFolder .. "/" .. name .. ".json", data) then return false, "No se pudo guardar el perfil." end
		return true, name
	end

	Main.ImportSettingsText = function(text)
		local parsed, result = pcall(service.HttpService.JSONDecode, service.HttpService, tostring(text or ""))
		if not (parsed and type(result) == "table") then return false, "El texto no es un perfil v\u{00e1}lido." end
		if result.Explorer == nil and result.Window == nil and result.Properties == nil and result.SkinName == nil then
			return false, "El texto no parece contener ajustes de AlanUIdex+."
		end
		Main.ResetSettings()
		Main.ApplySettingsData(result)
		return true
	end

	Main.LoadProfile = function(name)
		local read = fileFunction("readfile")
		if not read or not name or name == "" then return false, "Elige un perfil de la lista." end
		local got, data = pcall(read, Main.ProfileFolder .. "/" .. Main.CleanProfileName(name) .. ".json")
		if not got then return false, "No se pudo leer ese perfil." end
		return Main.ImportSettingsText(data)
	end

	Main.DeleteProfile = function(name)
		local delete = fileFunction("delfile")
		if not delete or not name or name == "" then return false end
		return pcall(delete, Main.ProfileFolder .. "/" .. Main.CleanProfileName(name) .. ".json")
	end

	Main.PerformanceProfiles = {
		["Ligero"] = {AutoPreview = false, ViewerRate = 2, WatchLimit = 60},
		["Equilibrado"] = {AutoPreview = true, ViewerRate = 5, WatchLimit = 150},
		["Completo"] = {AutoPreview = true, ViewerRate = 10, WatchLimit = 300},
	}

	local function usePerformance(target, name)
		for key, value in pairs(Main.PerformanceProfiles[name]) do target.Performance[key] = value end
		target.Performance.Profile = name
	end

	Main.PresetNames = {"PC profesional", "M\u{00f3}vil compacto", "Ligero"}
	Main.Presets = {
		["PC profesional"] = function(target)
			target.Window.Docking = true
			target.Properties.ShowHidden = true
			target.Properties.NumberRounding = 5
			usePerformance(target, "Completo")
		end,
		["M\u{00f3}vil compacto"] = function(target)
			target.Window.Docking = false
			target.Window.Transparency = 0.1
			target.Layout.Remember = true
			target.Layout.ExplorerW, target.Layout.ExplorerH = 300, 240
			target.Layout.PropertiesW, target.Layout.PropertiesH = 260, 240
			usePerformance(target, "Equilibrado")
		end,
		["Ligero"] = function(target)
			target.Properties.ShowDeprecated = false
			target.Properties.ShowAttributes = false
			target.Explorer.PartSelectionBox = false
			target.Explorer.GuiSelectionBox = false
			usePerformance(target, "Ligero")
		end,
	}

	Main.ApplyPreset = function(name)
		local preset = Main.Presets[name]
		if not preset then return false end
		Main.ResetSettings()
		preset(Settings)
		return true
	end

	Main.ResetSettings = function()
		local function copy(value)
			if type(value) ~= "table" then return value end
			local result = {}
			for key, item in pairs(value) do result[key] = copy(item) end
			return result
		end
		local function recur(t,res)
			for set,val in pairs(t) do
				if type(val) == "table" and val._Recurse then
					if type(res[set]) ~= "table" then
						res[set] = {}
					end
					recur(val,res[set])
				else
					res[set] = copy(val)
				end
			end
			return res
		end
		recur(DefaultSettings,Settings)
	end

	local primitiveTypes = {bool = true, int = true, int64 = true, float = true, double = true, string = true}

	local function reflectedType(info)
		if type(info) ~= "table" then return {Name = "Variant", Category = "Group"} end
		local name = info.EnumType or info.InstanceType or info.EngineType or info.ScriptType or "Variant"
		name = (tostring(name):gsub("^Enum%.", ""))
		local category = "DataType"
		if info.EnumType or info.ScriptType == "EnumItem" then
			category = "Enum"
		elseif info.InstanceType or info.ScriptType == "Instance" then
			category = "Class"
		elseif primitiveTypes[name] then
			category = "Primitive"
		end
		return {Name = name, Category = category}
	end

	local function deprecated(entry)
		return entry.Display ~= nil and entry.Display.DeprecationMessage ~= nil
	end

	local function reflectedProperties(reflection, className)
		local result = {}
		for _, property in reflection:GetPropertiesOfClass(className, {ExcludeInherited = true}) or {} do
			local permits = property.Permits or {}
			if permits.Read and string.match(property.Name, "^%u") then
				local tags = {}
				if not permits.Write then table.insert(tags, "ReadOnly") end
				if deprecated(property) then table.insert(tags, "Deprecated") end
				table.insert(result, {
					MemberType = "Property",
					Name = property.Name,
					Category = property.Display and property.Display.Category or "Other",
					ValueType = reflectedType(property.Type),
					Security = "None",
					Tags = tags
				})
			end
		end
		return result
	end

	local function reflectedClass(reflection, info)
		local tags = {}
		local permits = info.Permits or {}
		if not permits.New then table.insert(tags, "NotCreatable") end
		if permits.GetService then table.insert(tags, "Service") end
		if deprecated(info) then table.insert(tags, "Deprecated") end
		local members = reflectedProperties(reflection, info.Name)
		local function addCallable(kind, list)
			for _, member in list or {} do
				local parameters = {}
				for _, parameter in member.Parameters or {} do
					table.insert(parameters, {Name = parameter.Name, Type = reflectedType(parameter.Type)})
				end
				table.insert(members, {
					MemberType = kind,
					Name = member.Name,
					Parameters = parameters,
					ReturnType = reflectedType(member.ReturnType),
					Security = "None",
					Tags = deprecated(member) and {"Deprecated"} or {}
				})
			end
		end
		addCallable("Function", reflection:GetMethodsOfClass(info.Name, {ExcludeInherited = true, ExcludeEphemeral = true}))
		addCallable("Event", reflection:GetEventsOfClass(info.Name, {ExcludeInherited = true}))
		return {Name = info.Name, Superclass = info.Superclass or "<<<ROOT>>>", Tags = tags, Members = members}
	end

	local function reflectedEnum(enum)
		local items = {}
		for _, item in enum:GetEnumItems() do
			table.insert(items, {Name = item.Name, Value = item.Value})
		end
		return {Name = tostring(enum), Items = items}
	end

	Main.ReflectAPI = function()
		local reflection = game:GetService("ReflectionService")
		local api = {Classes = {}, Enums = {}}
		for _, info in reflection:GetClasses() do
			table.insert(api.Classes, reflectedClass(reflection, info))
		end
		for _, enum in Enum:GetEnums() do
			table.insert(api.Enums, reflectedEnum(enum))
		end
		return api
	end

	Main.SupplementAPI = function(api)
		local reflection = game:GetService("ReflectionService")
		local classes, enums = {}, {}
		for _, class in api.Classes do classes[class.Name] = class end
		for _, enum in api.Enums do enums[enum.Name] = true end
		for _, info in reflection:GetClasses() do
			local class = classes[info.Name]
			if not class then
				table.insert(api.Classes, reflectedClass(reflection, info))
			else
				local known = {}
				for _, member in class.Members do known[member.Name] = true end
				for _, property in reflectedProperties(reflection, info.Name) do
					if not known[property.Name] and not table.find(property.Tags, "Deprecated") then
						table.insert(class.Members, property)
					end
				end
			end
		end
		for _, enum in Enum:GetEnums() do
			if not enums[tostring(enum)] then table.insert(api.Enums, reflectedEnum(enum)) end
		end
	end

	Main.FetchAPI = function(callbackiflong, callbackiftoolong, XD)
		local downloaded = false
		local api, rawAPI
		local function decode(text)
			if type(text) ~= "string" then return nil end
			local ok, data = pcall(service.HttpService.JSONDecode, service.HttpService, text)
			if ok and type(data) == "table" and type(data.Classes) == "table" and type(data.Enums) == "table" then return data end
			return nil
		end
		if Main.Elevated then
			if Main.LocalDepsUpToDate() then
				rawAPI = Lib.ReadFile("DataExplorer/rbx_api.dat")
				api = decode(rawAPI)
				if not api then
					rawAPI = nil
					Main.DepsVersionData[1] = ""
				end
			end
			if not api then
				task.spawn(function()
					task.wait(10)
					if not downloaded and callbackiflong then callbackiflong() end

					task.wait(20)
					if not downloaded and callbackiftoolong then callbackiftoolong() end

					task.wait(30)
					if not downloaded and XD then XD() end
				end)
				local urls = {}
				if Main.RobloxVersion ~= "" then
					urls = {"https://setup.rbxcdn.com/"..Main.RobloxVersion.."-API-Dump.json", "http://setup.roblox.com/"..Main.RobloxVersion.."-API-Dump.json"}
				end
				table.insert(urls, Main.Own("data/API-Dump.json"))
				rawAPI = Main.FetchFirst(urls, function(body)
					api = decode(body)
					return api ~= nil
				end)
			end
		else
			rawAPI = Main.Bundled("API")
			api = decode(rawAPI)
		end
		downloaded = true

		if api then
			pcall(Main.SupplementAPI, api)
		else
			rawAPI = nil
			local ok, reflected = pcall(Main.ReflectAPI)
			if not ok or not reflected or #reflected.Classes == 0 then
				error("AlanUIdex+: no se pudo obtener la API de Roblox (version: "..tostring(Main.RobloxVersion)..")\n"..table.concat(Main.FetchErrors or {},"\n"))
			end
			api = reflected
		end

		Main.RawAPI = rawAPI

		local classes,enums = {},{}
		local categoryOrder,seenCategories = {},{}

		local function insertAbove(t,item,aboveItem)
			local findPos = table.find(t,item)
			if not findPos then return end
			table.remove(t,findPos)

			local pos = table.find(t,aboveItem)
			if not pos then return end
			table.insert(t,pos,item)
		end

		for _,class in pairs(api.Classes) do
			local newClass = {}
			newClass.Name = class.Name
			newClass.Superclass = class.Superclass
			newClass.Properties = {}
			newClass.Functions = {}
			newClass.Events = {}
			newClass.Callbacks = {}
			newClass.Tags = {}

			if class.Tags then for c,tag in pairs(class.Tags) do newClass.Tags[tag] = true end end
			for __,member in pairs(class.Members) do
				local newMember = {}
				newMember.Name = member.Name
				newMember.Class = class.Name
				newMember.Security = member.Security
				newMember.Tags ={}
				if member.Tags then for c,tag in pairs(member.Tags) do newMember.Tags[tag] = true end end

				local mType = member.MemberType
				if mType == "Property" then
					local propCategory = member.Category or "Other"
					propCategory = propCategory:match("^%s*(.-)%s*$")
					if not seenCategories[propCategory] then
						categoryOrder[#categoryOrder+1] = propCategory
						seenCategories[propCategory] = true
					end
					newMember.ValueType = member.ValueType
					newMember.Category = propCategory
					newMember.Serialization = member.Serialization
					table.insert(newClass.Properties,newMember)
				elseif mType == "Function" then
					newMember.Parameters = {}
					newMember.ReturnType = member.ReturnType.Name
					for c,param in pairs(member.Parameters) do
						table.insert(newMember.Parameters,{Name = param.Name, Type = param.Type.Name})
					end
					table.insert(newClass.Functions,newMember)
				elseif mType == "Event" then
					newMember.Parameters = {}
					for c,param in pairs(member.Parameters) do
						table.insert(newMember.Parameters,{Name = param.Name, Type = param.Type.Name})
					end
					table.insert(newClass.Events,newMember)
				end
			end

			classes[class.Name] = newClass
		end

		for _,class in pairs(classes) do
			class.Superclass = classes[class.Superclass]
		end

		for _,enum in pairs(api.Enums) do
			local newEnum = {}
			newEnum.Name = enum.Name
			newEnum.Items = {}
			newEnum.Tags = {}

			if enum.Tags then for c,tag in pairs(enum.Tags) do newEnum.Tags[tag] = true end end
			for __,item in pairs(enum.Items) do
				local newItem = {}
				newItem.Name = item.Name
				newItem.Value = item.Value
				table.insert(newEnum.Items,newItem)
			end

			enums[enum.Name] = newEnum
		end

		local function getMember(class,member)
			if not classes[class] or not classes[class][member] then return end
			local result = {}

			local currentClass = classes[class]
			while currentClass do
				for _,entry in pairs(currentClass[member]) do
					result[#result+1] = entry
				end
				currentClass = currentClass.Superclass
			end

			table.sort(result,function(a,b) return a.Name < b.Name end)
			return result
		end

		insertAbove(categoryOrder,"Behavior","Tuning")
		insertAbove(categoryOrder,"Appearance","Data")
		insertAbove(categoryOrder,"Attachments","Axes")
		insertAbove(categoryOrder,"Cylinder","Slider")
		insertAbove(categoryOrder,"Localization","Jump Settings")
		insertAbove(categoryOrder,"Surface","Motion")
		insertAbove(categoryOrder,"Surface Inputs","Surface")
		insertAbove(categoryOrder,"Part","Surface Inputs")
		insertAbove(categoryOrder,"Assembly","Surface Inputs")
		insertAbove(categoryOrder,"Character","Controls")
		categoryOrder[#categoryOrder+1] = "Unscriptable"
		categoryOrder[#categoryOrder+1] = "Attributes"

		local categoryOrderMap = {}
		for i = 1,#categoryOrder do
			categoryOrderMap[categoryOrder[i]] = i
		end

		return {
			Classes = classes,
			Enums = enums,
			CategoryOrder = categoryOrderMap,
			GetMember = getMember
		}
	end

	Main.FetchRMD = function()
		local rawXML, parsed
		local function parse(text)
			if type(text) ~= "string" then return nil end
			local ok, result = pcall(function()
				local tree = Lib.ParseXML(text)
				local root = tree.children[1]
				assert(root.children[1].children and root.children[2].children)
				return tree
			end)
			if ok then return result end
			return nil
		end
		if Main.Elevated then
			if Main.LocalDepsUpToDate() then
				rawXML = Lib.ReadFile("DataExplorer/rbx_rmd.dat")
				parsed = parse(rawXML)
				if not parsed then Main.DepsVersionData[1] = "" end
			end
			if not parsed then
				rawXML = Main.FetchFirst({Main.Own("data/ReflectionMetadata.xml"), Main.Sources.Third.RMD}, function(body)
					parsed = parse(body)
					return parsed ~= nil
				end)
			end
		else
			rawXML = Main.Bundled("RMD")
			parsed = parse(rawXML)
		end
		if not parsed then
			warn("AlanUIdex+: sin metadata de Roblox; el \u{00e1}rbol usar\u{00e1} el orden b\u{00e1}sico.")
			return {Classes = {}, Enums = {}, PropertyOrders = {}}
		end
		Main.RawRMD = rawXML
		local classList = parsed.children[1].children[1].children
		local enumList = parsed.children[1].children[2].children
		local propertyOrders = {}

		local classes,enums = {},{}
		for _,class in pairs(classList) do
			local className = ""
			for _,child in pairs(class.children) do
				if child.tag == "Properties" then
					local data = {Properties = {}, Functions = {}}
					local props = child.children
					for _,prop in pairs(props) do
						local name = prop.attrs.name
						name = name:sub(1,1):upper()..name:sub(2)
						data[name] = prop.children[1].text
					end
					className = data.Name
					classes[className] = data
				elseif child.attrs.class == "ReflectionMetadataProperties" then
					local members = child.children
					for _,member in pairs(members) do
						if member.attrs.class == "ReflectionMetadataMember" then
							local data = {}
							if member.children[1].tag == "Properties" then
								local props = member.children[1].children
								for _,prop in pairs(props) do
									if prop.attrs then
										local name = prop.attrs.name
										name = name:sub(1,1):upper()..name:sub(2)
										data[name] = prop.children[1].text
									end
								end
								if data.PropertyOrder then
									local orders = propertyOrders[className]
									if not orders then orders = {} propertyOrders[className] = orders end
									orders[data.Name] = tonumber(data.PropertyOrder)
								end
								classes[className].Properties[data.Name] = data
							end
						end
					end
				elseif child.attrs.class == "ReflectionMetadataFunctions" then
					local members = child.children
					for _,member in pairs(members) do
						if member.attrs.class == "ReflectionMetadataMember" then
							local data = {}
							if member.children[1].tag == "Properties" then
								local props = member.children[1].children
								for _,prop in pairs(props) do
									if prop.attrs then
										local name = prop.attrs.name
										name = name:sub(1,1):upper()..name:sub(2)
										data[name] = prop.children[1].text
									end
								end
								classes[className].Functions[data.Name] = data
							end
						end
					end
				end
			end
		end

		for _,enum in pairs(enumList) do
			local enumName = ""
			for _,child in pairs(enum.children) do
				if child.tag == "Properties" then
					local data = {Items = {}}
					local props = child.children
					for _,prop in pairs(props) do
						local name = prop.attrs.name
						name = name:sub(1,1):upper()..name:sub(2)
						data[name] = prop.children[1].text
					end
					enumName = data.Name
					enums[enumName] = data
				elseif child.attrs.class == "ReflectionMetadataEnumItem" then
					local data = {}
					if child.children[1].tag == "Properties" then
						local props = child.children[1].children
						for _,prop in pairs(props) do
							local name = prop.attrs.name
							name = name:sub(1,1):upper()..name:sub(2)
							data[name] = prop.children[1].text
						end
						enums[enumName].Items[data.Name] = data
					end
				end
			end
		end

		return {Classes = classes, Enums = enums, PropertyOrders = propertyOrders}
	end

	Main.ShowGui = Main.SecureGui

	Main.CreateIntro = function(initStatus, quick)
		local tweenS = service.TweenService
		local runS = service.RunService
		local gui = Instance.new("ScreenGui")
		gui.Name = "Intro"
		gui.ResetOnSpawn = false

		local card = Instance.new("CanvasGroup")
		card.Name = "Main"
		card.AnchorPoint = Vector2.new(0.5, 0.5)
		card.Position = UDim2.new(0.5, 0, 0.5, 0)
		card.Size = UDim2.new(0, 320, 0, 190)
		card.BackgroundColor3 = Skin.Panel
		card.BorderSizePixel = 0
		card.GroupTransparency = 1
		card.Parent = gui

		local cardScale = Instance.new("UIScale")
		cardScale.Scale = 0.92
		cardScale.Parent = card

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 12)
		corner.Parent = card

		local stroke = Instance.new("UIStroke")
		stroke.Color = SK(60)
		stroke.Thickness = 1
		stroke.Parent = card

		local logo = Instance.new("ImageLabel")
		logo.Name = "Logo"
		logo.BackgroundTransparency = 1
		logo.Image = "rbxassetid://123994745552712"
		logo.ScaleType = Enum.ScaleType.Fit
		logo.AnchorPoint = Vector2.new(0.5, 0)
		logo.Size = UDim2.new(0, 48, 0, 48)
		logo.Position = UDim2.new(0.5, 0, 0, 16)
		logo.Parent = card

		local logoScale = Instance.new("UIScale")
		logoScale.Parent = logo

		local function makeLabel(name, text, font, size, color, x, y, w, h, align)
			local l = Instance.new("TextLabel")
			l.Name = name
			l.BackgroundTransparency = 1
			l.Font = font
			l.Text = text
			l.TextSize = size
			l.TextColor3 = color
			l.TextXAlignment = align or Enum.TextXAlignment.Center
			l.Position = UDim2.new(0, x, 0, y)
			l.Size = UDim2.new(0, w, 0, h)
			l.Parent = card
			return l
		end

		makeLabel("Title", "AlanUIdex+", Enum.Font.GothamBold, 20, Skin.AccentLight, 10, 72, 300, 26)
		makeLabel("Desc", "por AlanbeikersFF", Enum.Font.Gotham, 11, SK(100), 10, 98, 300, 14)
		local statusText = makeLabel("StatusText", initStatus, Enum.Font.Gotham, 11, Skin.Text, 30, 138, 200, 14, Enum.TextXAlignment.Left)
		local percentText = makeLabel("Percent", "0%", Enum.Font.GothamBold, 11, Skin.AccentLight, 230, 138, 60, 14, Enum.TextXAlignment.Right)
		makeLabel("Creator", "Basado en Dex++ de Chillz", Enum.Font.Gotham, 10, SK(80), 10, 167, 300, 12)

		local barBack = Instance.new("Frame")
		barBack.Name = "ProgressBar"
		barBack.BackgroundColor3 = Skin.Entrada
		barBack.BorderSizePixel = 0
		barBack.Size = UDim2.new(0, 260, 0, 6)
		barBack.Position = UDim2.new(0, 30, 0, 124)
		barBack.ClipsDescendants = true
		barBack.Parent = card
		local backCorner = Instance.new("UICorner")
		backCorner.CornerRadius = UDim.new(0, 3)
		backCorner.Parent = barBack

		local bar = Instance.new("Frame")
		bar.Name = "Bar"
		bar.BackgroundColor3 = Color3.new(1, 1, 1)
		bar.BorderSizePixel = 0
		bar.Size = UDim2.new(0, 0, 1, 0)
		bar.Parent = barBack
		local barCorner = Instance.new("UICorner")
		barCorner.CornerRadius = UDim.new(0, 3)
		barCorner.Parent = bar
		local barGradient = Instance.new("UIGradient")
		barGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Skin.Accent),
			ColorSequenceKeypoint.new(0.5, Skin.AccentLight),
			ColorSequenceKeypoint.new(1, Skin.Accent)
		})
		barGradient.Parent = bar

		Main.ShowGui(gui)
		if quick then gui.Enabled = false end

		local ease = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		tweenS:Create(card, ease, {GroupTransparency = 0}):Play()
		tweenS:Create(cardScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
		tweenS:Create(logoScale, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Scale = 1.08}):Play()
		barGradient.Offset = Vector2.new(-1, 0)
		tweenS:Create(barGradient, TweenInfo.new(1.2, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), {Offset = Vector2.new(1, 0)}):Play()

		local target, shown, closed = 0, 0, false
		local connection
		connection = runS.RenderStepped:Connect(function(dt)
			shown = shown + (target - shown) * math.min(1, dt * 7)
			if target - shown < 0.001 then shown = target end
			bar.Size = UDim2.new(shown, 0, 1, 0)
			percentText.Text = math.floor(shown * 100 + 0.5) .. "%"
		end)

		local function setProgress(text, n)
			if statusText.Text ~= text then
				statusText.Text = text
				statusText.TextTransparency = 0.7
				tweenS:Create(statusText, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {TextTransparency = 0}):Play()
			end
			target = math.clamp(n, 0, 1)
		end

		local function close()
			if closed then return end
			closed = true
			target = 1
			if not gui.Enabled then
				connection:Disconnect()
				gui:Destroy()
				return
			end
			task.spawn(function()
				local waited = 0
				while shown < 0.995 and waited < 0.6 do waited = waited + task.wait() end
				task.wait(0.15)
				local out = TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				tweenS:Create(card, out, {GroupTransparency = 1}):Play()
				tweenS:Create(cardScale, out, {Scale = 0.94}):Play()
				task.wait(0.3)
				connection:Disconnect()
				gui:Destroy()
			end)
		end

		if quick then
			task.delay(1.5, function()
				if not closed then gui.Enabled = true end
			end)
		end

		return {SetProgress = setProgress, Close = close, Object = gui}
	end

	Main.CreateApp = function(data)
		if Main.MenuApps[data.Name] then return end
		local control = {}

		local app = Main.AppTemplate:Clone()

		local iconIndex = data.Icon
		if data.IconMap and iconIndex then
			if type(iconIndex) == "number" then
				data.IconMap:Display(app.Main.Icon,iconIndex)
			elseif type(iconIndex) == "string" then
				data.IconMap:DisplayByKey(app.Main.Icon,iconIndex)
			end
		elseif type(iconIndex) == "string" then
			app.Main.Icon.Image = iconIndex
		else
			app.Main.Icon.Image = ""
		end

		local tile = Instance.new("Frame")
		tile.Name = "Tile"
		tile.AnchorPoint = Vector2.new(0.5, 0)
		tile.Position = UDim2.new(0.5, 0, 0, 3)
		tile.Size = UDim2.fromOffset(38, 38)
		tile.BackgroundColor3 = if data.Control then Skin.AccentLight else Skin.Accent
		tile.BackgroundTransparency = 0.82
		tile.BorderSizePixel = 0
		tile.ZIndex = 1
		tile.Parent = app.Main
		local tileCorner = Instance.new("UICorner")
		tileCorner.CornerRadius = UDim.new(0, 10)
		tileCorner.Parent = tile
		local outline = Instance.new("UIStroke")
		outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		outline.Color = Skin.Accent
		outline.Enabled = false
		outline.Parent = app.Main
		local press = Instance.new("UIScale")
		press.Parent = app.Main
		local function pressTo(value)
			service.TweenService:Create(press, TweenInfo.new(0.08), {Scale = value}):Play()
		end

		local function updateState()
			app.Main.BackgroundTransparency = 0
			app.Main.Highlight.Visible = data.Open
			outline.Enabled = data.Open
		end

		local function enable(silent)
			if data.Open then return end
			data.Open = true
			updateState()
			if not silent then
				if data.Window then data.Window:Show() end
				if data.OnClick then data.OnClick(data.Open) end
			end
		end

		local function disable(silent)
			if not data.Open then return end
			data.Open = false
			updateState()
			if not silent then
				if data.Window then data.Window:Hide() end
				if data.OnClick then data.OnClick(data.Open) end
			end
		end

		updateState()

		app.Main.Size = UDim2.new(1,0,1,0)
		app.Main.AppName.Text = data.Label or data.Name
		app.Main.Icon.ZIndex = 2
		app.Main.AppName.ZIndex = 2

		app.Main.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				app.Main.BackgroundTransparency = 0
				app.Main.BackgroundColor3 = Settings.Theme.ButtonHover
				if input.UserInputType == Enum.UserInputType.Touch then pressTo(0.95) end
			end
		end)
		

		app.Main.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				app.Main.BackgroundColor3 = SK(52)
				pressTo(1)
			end
		end)

		app.Main.MouseButton1Click:Connect(function()
			if data.Open then disable() else enable() end
		end)

		local window = data.Window
		if window then
			window.OnActivate:Connect(function() enable(true) end)
			window.OnDeactivate:Connect(function() disable(true) end)
		end

		app.Visible = true
		app.Parent = data.Control and Main.ControlContainer or Main.AppsContainer
		Main.LayoutMenu()

		control.Enable = enable
		control.Disable = disable
		Main.MenuApps[data.Name] = control
		return control
	end

	Main.LayoutMenu = function()
		local function height(container)
			local count = 0
			for _, child in ipairs(container:GetChildren()) do
				if child:IsA("Frame") then count += 1 end
			end
			return math.ceil(count / Main.MenuColumns) * 78
		end
		local top = 30 + height(Main.AppsContainer)
		local bottom = height(Main.ControlContainer)
		Main.ControlTitle.Position = UDim2.new(0,10,0,top)
		Main.ControlContainer.Position = UDim2.new(0,10,0,top + 22)
		Main.AppsFrame.CanvasSize = UDim2.new(0,0,0,top + 22 + bottom)
		Main.MenuHeight = top + 22 + bottom + 26
	end

	Main.SetMainGuiOpen = function(val)
		Main.MainGuiOpen = val

		Main.MainGui.OpenButton.Text = val and "Cerrar" or "AlanUIdex+"
		local frame = Main.MainGui.OpenButton.MainFrame
		if val then
			local viewY = workspace.CurrentCamera.ViewportSize.Y
			frame.Size = UDim2.fromOffset(Main.MenuWidth, math.min(Main.MenuHeight, math.max(viewY - 50, 200)))
			Main.MenuScale.Scale = 0.9
			frame.Visible = true
		end
		service.TweenService:Create(Main.MenuScale, TweenInfo.new(Lib.AnimTime(0.18), Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = if val then 1 else 0.9}):Play()
		service.TweenService:Create(Main.MainGui.OpenButton,TweenInfo.new(0.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency = val and 0 or (Lib.CheckMouseInGui(Main.MainGui.OpenButton) and 0 or 0.2)}):Play()

		if Main.MainGuiMouseEvent then Main.MainGuiMouseEvent:Disconnect() end

		if not val then
			local startTime = tick()
			Main.MainGuiCloseTime = startTime
			coroutine.wrap(function()
				Lib.FastWait(0.15)
				if not Main.MainGuiOpen and startTime == Main.MainGuiCloseTime then Main.MainGui.OpenButton.MainFrame.Visible = false end
			end)()
		else
			Main.MainGuiMouseEvent = Resources.Connect(service.UserInputService.InputBegan, function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and not Lib.CheckMouseInGui(Main.MainGui.OpenButton) and not Lib.CheckMouseInGui(Main.MainGui.OpenButton.MainFrame) then

					Main.SetMainGuiOpen(false)
				end
			end)
		end
	end

	Main.CreateMainGui = function()
		local gui = create({
			{1,"ScreenGui",{IgnoreGuiInset=true,Name="MainMenu",}},
			{2,"TextButton",{AnchorPoint=Vector2.new(0.5,0),AutoButtonColor=false,BackgroundColor3=SK(45),BorderSizePixel=0,Font=4,Name="OpenButton",Parent={1},Position=UDim2.new(0.5,0,0,2),Size=UDim2.new(0,100,0,32),Text="AlanUIdex+",TextColor3=Skin.Text,TextSize=14,TextTransparency=0.20000000298023,}},
			{3,"UICorner",{CornerRadius=UDim.new(0,10),Parent={2},}},
			{4,"Frame",{AnchorPoint=Vector2.new(0.5,0),BackgroundColor3=SK(45),ClipsDescendants=true,Name="MainFrame",Parent={2},Position=UDim2.new(0.5,0,1,-4),Size=UDim2.new(0,224,0,200),}},
			{5,"UICorner",{CornerRadius=UDim.new(0,14),Parent={4},}},
			{6,"Frame",{BackgroundColor3=SK(52),Name="BottomFrame",Parent={4},Position=UDim2.new(0,0,1,-24),Size=UDim2.new(1,0,0,24),}},
			{7,"UICorner",{CornerRadius=UDim.new(0,14),Parent={6},}},
			{8,"Frame",{BackgroundColor3=SK(52),BorderSizePixel=0,Name="CoverFrame",Parent={6},Size=UDim2.new(1,0,0,4),}},
			{9,"Frame",{BackgroundColor3=SK(33),BorderSizePixel=0,Name="Line",Parent={8},Position=UDim2.new(0,0,0,-1),Size=UDim2.new(1,0,0,1),}},
			{10,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Settings",Parent={6},Position=UDim2.new(1,-48,0,0),Size=UDim2.new(0,24,1,0),Text="",TextColor3=Skin.Text,TextSize=14,}},
			{11,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://6578871732",ImageTransparency=0.20000000298023,Name="Icon",Parent={10},Position=UDim2.new(0,4,0,4),Size=UDim2.new(0,16,0,16),}},
			{12,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Information",Parent={6},Position=UDim2.new(1,-24,0,0),Size=UDim2.new(0,24,1,0),Text="",TextColor3=Skin.Text,TextSize=14,}},
			{13,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://6578933307",ImageTransparency=0.20000000298023,Name="Icon",Parent={12},Position=UDim2.new(0,4,0,4),Size=UDim2.new(0,16,0,16),}},
			{14,"ScrollingFrame",{Active=true,AnchorPoint=Vector2.new(0.5,0),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderColor3=SK(33),BorderSizePixel=0,Name="AppsFrame",Parent={4},Position=UDim2.new(0.5,0,0,0),ScrollBarImageColor3=Color3.new(0,0,0),ScrollBarThickness=4,Size=UDim2.new(0,222,1,-25),}},
			{15,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="Container",Parent={14},Position=UDim2.new(0,10,0,30),Size=UDim2.new(1,-20,0,2),}},
			{16,"UIGridLayout",{CellSize=UDim2.new(0,68,0,72),CellPadding=UDim2.new(0,6,0,6),Parent={15},SortOrder=2,}},
			{17,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="App",Parent={1},Size=UDim2.new(0,100,0,100),Visible=false,}},
			{18,"TextButton",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,0.5,0),AutoButtonColor=false,BackgroundColor3=SK(52),BorderSizePixel=0,Font=3,Name="Main",Parent={17},Size=UDim2.new(1,0,1,0),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
			{19,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://129589545519436",ImageRectSize=Vector2.new(32,32),Name="Icon",Parent={18},Position=UDim2.new(0.5,-16,0,6),ScaleType=4,Size=UDim2.new(0,32,0,32),}},
			{20,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="AppName",Parent={18},Position=UDim2.new(0,2,0,42),Size=UDim2.new(1,-4,1,-46),Text="Explorer",TextColor3=Skin.Text,TextSize=12,TextTransparency=0.10000000149012,TextTruncate=1,TextWrapped=true,TextYAlignment=0,}},
			{21,"Frame",{AnchorPoint=Vector2.new(0.5,1),BackgroundColor3=Skin.Accent,BorderSizePixel=0,Name="Highlight",Parent={18},Position=UDim2.new(0.5,0,1,-2),Size=UDim2.new(0,24,0,3),}},
			{22,"UICorner",{CornerRadius=UDim.new(0,10),Parent={18},}},
			{23,"UICorner",{CornerRadius=UDim.new(1,0),Parent={21},}},
		})
		Main.MainGui = gui
		Main.AppsFrame = gui.OpenButton.MainFrame.AppsFrame
		Main.AppsContainer = Main.AppsFrame.Container
		Main.AppsContainerGrid = Main.AppsContainer.UIGridLayout
		Main.AppTemplate = gui.App
		Main.MainGuiOpen = false
		Main.MenuColumns = if workspace.CurrentCamera.ViewportSize.X >= 340 then 4 else 3
		Main.MenuWidth = Main.MenuColumns * 74 + 14
		Main.MenuHeight = 300
		local menuFrame = gui.OpenButton.MainFrame
		menuFrame.AppsFrame.Size = UDim2.new(1,0,1,-25)
		Main.MenuScale = Instance.new("UIScale")
		Main.MenuScale.Parent = menuFrame
		local menuStroke = Instance.new("UIStroke")
		menuStroke.Color = SK(60)
		menuStroke.Parent = menuFrame

		local heading = Instance.new("TextLabel")
		heading.Name = "AppsTitle"
		heading.BackgroundTransparency = 1
		heading.Font = Enum.Font.GothamBold
		heading.Text = "Herramientas"
		heading.TextSize = 12
		heading.TextColor3 = Skin.AccentLight
		heading.TextXAlignment = Enum.TextXAlignment.Left
		heading.Position = UDim2.new(0,10,0,6)
		heading.Size = UDim2.new(1,-20,0,20)
		heading.Parent = Main.AppsFrame

		local title = Instance.new("TextLabel")
		title.Name = "ControlTitle"
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBold
		title.Text = "Control"
		title.TextSize = 12
		title.TextColor3 = Skin.AccentLight
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Size = UDim2.new(1,-20,0,20)
		title.Parent = Main.AppsFrame
		Main.ControlTitle = title

		local controls = Instance.new("Frame")
		controls.Name = "ControlContainer"
		controls.BackgroundTransparency = 1
		controls.Size = UDim2.new(1,-20,0,2)
		controls.Parent = Main.AppsFrame
		Main.AppsContainerGrid:Clone().Parent = controls
		Main.ControlContainer = controls

		local openButton = gui.OpenButton
		openButton.BackgroundTransparency = 0.2
		openButton.MainFrame.Size = UDim2.new(0,0,0,0)
		openButton.MainFrame.Visible = false
		openButton.MouseButton1Click:Connect(function()
			Main.SetMainGuiOpen(not Main.MainGuiOpen)
		end)

		openButton.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				service.TweenService:Create(Main.MainGui.OpenButton,TweenInfo.new(0,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency = 0}):Play()
			end
		end)

		openButton.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				service.TweenService:Create(Main.MainGui.OpenButton,TweenInfo.new(0,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency = Main.MainGuiOpen and 0 or 0.2}):Play()
			end
		end)
		
		local infoDexIntro, isInfoCD
		
		
		openButton.MainFrame.BottomFrame.Settings.MouseButton1Click:Connect(function()
			if not SettingsWindow.Window.Closed then
				SettingsWindow.Window:Hide()
			else
				SettingsWindow.Window:Show()
			end		
		end)
		
		openButton.MainFrame.BottomFrame.Information.MouseButton1Click:Connect(function()
			local duration = 1
			local Infos = {
				"Colaboradores",
				"Toon (IY Dex and PRs)",
				"Moon (Dex)",
				"Cazan (3D Preview)",
			}
			
			if isInfoCD then return end
			isInfoCD = true
			if not infoDexIntro then
				infoDexIntro = Main.CreateIntro("Cr\u{00e9}ditos")
				coroutine.wrap(function()
					while infoDexIntro and openButton.Parent ~= nil do
						for i,text in Infos do
							if not infoDexIntro or openButton.Parent == nil then break end
							infoDexIntro.SetProgress(text,(1 / #Infos) * i)
							task.wait(duration)
						end
					end
				end)()
				
				Lib.FastWait(1.5)
				isInfoCD = false
			else
				coroutine.wrap(function()
					infoDexIntro.Close()
					infoDexIntro = nil
					
					Lib.FastWait(1.5)
					isInfoCD = false
				end)()
			end
		end)

		Main.CreateApp({Name = "Explorer", Label = "Explorador", IconMap = Main.LargeIcons, Icon = "Explorer", Open = true, Window = Explorer.Window})

		Main.CreateApp({Name = "Properties", Label = "Propiedades", IconMap = Main.LargeIcons, Icon = "Properties", Open = true, Window = Properties.Window})

		local cptsOnMouseClick = nil
		Explorer.InitSelfTest()
		Main.CreateApp({Name = "Tocar pieza", Control = true, IconMap = Explorer.ClassIcons, Icon = "SelectionBox", OnClick = function(callback)
			if callback then
				local mouse = Main.Mouse
				cptsOnMouseClick = Resources.Connect(mouse.Button1Down, function()
					pcall(function()
						local object = mouse.Target
						if object then Explorer.GoToInstance(object) end
					end)
				end)
			else if cptsOnMouseClick ~= nil then cptsOnMouseClick:Disconnect() cptsOnMouseClick = nil end end
		end})

		Main.CreateApp({Name = "Notepad", Label = "Bloc de notas", IconMap = Main.LargeIcons, Icon = "Script_Viewer", Window = ScriptViewer.Window})
		
		Main.CreateApp({Name = "Console", Label = "Consola", IconMap = Main.LargeIcons, Icon = "Executor", Window = Console.Window})
		
		Main.CreateApp({Name = "Guardar instancia", IconMap = Main.LargeIcons, Icon = "Book", Window = SaveInstance.Window})
		
		local pickApp
		pickApp = Main.CreateApp({Name = "Buscar UI", Control = true, IconMap = Explorer.ClassIcons, Icon = "ScreenGui", OnClick = function(active)
			if not active then return end
			Main.SetMainGuiOpen(false)
			Explorer.StartPickUI()
			task.defer(function() pickApp.Disable(true) end)
		end})

		Main.CreateApp({Name = "Vista 3D", Control = true, IconMap = Main.LargeIcons, Icon = "Object", Window = ModelViewer.Window})
		Main.CreateApp({Name = "Prueba", Control = true, IconMap = Main.LargeIcons, Icon = "Executor", Window = Explorer.TestWindow})

		
		for _, loadedplugin in pairs(Main.Plugins) do
			Main.CreateApp({Name = loadedplugin.PluginData.FriendlyName, IconMap = Explorer.ClassIcons, Icon = "Attachment", Window = loadedplugin.Window})
		end
		
		Lib.ShowGui(gui)
	end

	Main.SetupFilesystem = function()
		if not env.writefile or not env.makefolder then return end

		local writefile,makefolder = env.writefile,env.makefolder

		for _, folder in ipairs({"DataExplorer","DataExplorer/assets","DataExplorer/saved","DataExplorer/plugins","DataExplorer/ModuleCache"}) do
			if not (env.isfolder and env.isfolder(folder)) then
				pcall(makefolder,folder)
			end
		end
	end

	Main.PerDeviceFlagFile = "DataExplorerDevice.json"
	Main.ProfileFolder = "DataExplorer/profiles"

	Main.PerDevice = function()
		local ok, data = pcall(function()
			return service.HttpService:JSONDecode(fileFunction("readfile")(Main.PerDeviceFlagFile))
		end)
		return ok and type(data) == "table" and data.PerDevice == true
	end

	Main.SetPerDevice = function(enabled)
		local write = fileFunction("writefile")
		if write then pcall(write, Main.PerDeviceFlagFile, service.HttpService:JSONEncode({PerDevice = enabled})) end
	end

	Main.SettingsFile = function()
		if Main.PerDevice() then return "DataExplorerSettings_" .. tostring(Device.Type) .. ".json" end
		return "DataExplorerSettings.json"
	end

	Main.Defaults = function() return DefaultSettings end

	Main.CaptureLayout = function()
		local layout = Settings.Layout
		if not (layout and layout.Remember) then return end
		local function save(prefix, window)
			if not window or window.Closed then return end
			local main = window.GuiElems.Main
			if main.Position.X.Scale ~= 0 or main.Position.Y.Scale ~= 0 then return end
			layout[prefix .. "X"], layout[prefix .. "Y"] = math.floor(main.Position.X.Offset), math.floor(main.Position.Y.Offset)
			layout[prefix .. "W"], layout[prefix .. "H"] = math.floor(main.Size.X.Offset), math.floor(main.Size.Y.Offset)
		end
		save("Explorer", Explorer.Window)
		save("Properties", Properties.Window)
	end

	Main.SaveCurrentSettings = function()
		local write = fileFunction("writefile")
		if not write then return end
		pcall(Main.CaptureLayout)
		Settings.SchemaVersion = Main.SchemaVersion
		local data = Main.ExportSettings()
		if not data then
			warn("AlanUIdex+: no se pudieron preparar los ajustes para guardarlos.")
			return
		end
		local file = Main.SettingsFile()
		local backup = file:gsub("%.json$", ".bak")
		local exists, read = fileFunction("isfile"), fileFunction("readfile")
		if exists and read and exists(file) then
			pcall(function() write(backup, read(file)) end)
		end
		local ok, problem = pcall(write, file, data)
		if not ok then
			warn("AlanUIdex+: no se pudieron guardar los ajustes: " .. tostring(problem))
			pcall(Main.Notify, "No se pudieron guardar los ajustes: " .. tostring(problem):sub(1, 120), "error")
		end
	end

	Main.LocalDepsUpToDate = function()
		return Main.DepsVersionData and Main.ClientVersion == Main.DepsVersionData[1]
	end

	Main.Init = function()
		Main.Elevated = pcall(function() local a = game:GetService("CoreGui"):GetFullName() end)
		
		Main.InitEnv()
		Main.LoadSettings()
		Skin.Apply(Settings.Theme,Settings.SkinName)

		Main.SetupFilesystem()
		pcall(function()
			if isfile and not isfile(Main.SettingsFile()) then Main.SaveCurrentSettings() end
		end)

		local quickStart = Settings.Window.QuickStart
		local intro = Main.CreateIntro("Iniciando biblioteca", quickStart)
		Lib = Main.LoadModule("Lib")
		Lib.FastWait()

		Main.MiscIcons = Lib.IconMap.new("rbxassetid://6511490623",256,256,16,16)
		Main.MiscIcons:SetDict({
			Reference = 0,             Cut = 1,                         Cut_Disabled = 2,      Copy = 3,               Copy_Disabled = 4,    Paste = 5,                Paste_Disabled = 6,
			Delete = 7,                Delete_Disabled = 8,             Group = 9,             Group_Disabled = 10,    Ungroup = 11,         Ungroup_Disabled = 12,    TeleportTo = 13,
			Rename = 14,               JumpToParent = 15,               ExploreData = 16,      Save = 17,              CallFunction = 18,    CallRemote = 19,          Undo = 20,
			Undo_Disabled = 21,        Redo = 22,                       Redo_Disabled = 23,    Expand_Over = 24,       Expand = 25,          Collapse_Over = 26,       Collapse = 27,
			SelectChildren = 28,       SelectChildren_Disabled = 29,    InsertObject = 30,     ViewScript = 31,        AddStar = 32,         RemoveStar = 33,          Script_Disabled = 34,
			LocalScript_Disabled = 35, Play = 36,                       Pause = 37,            Rename_Disabled = 38,   Empty = 1000
		})
		Main.LargeIcons = Lib.IconMap.new("rbxassetid://129589545519436",256,256,32,32)
		Main.LargeIcons:SetDict({
			Explorer = 0, Properties = 1, Script_Viewer = 2, Watcher = 3, Output = 4, ScriptEdit = 5, Book = 6, Executor = 7, Object = 8, Honey = 9
		})
		

		intro.SetProgress("Obteniendo versión de Roblox",0.3)
		if Main.Elevated then
			local fileVer = Lib.ReadFile("DataExplorer/deps_version.dat")
			Main.ClientVersion = Version()
			if fileVer then
				Main.DepsVersionData = string.split(fileVer,"\n")
				if Main.LocalDepsUpToDate() then
					Main.RobloxVersion = Main.DepsVersionData[2]
				end
			end
			
			local okv, vbody = pcall(function() return oldgame:HttpGet("https://clientsettings.roblox.com/v2/client-version/WindowsStudio64/channel/LIVE") end)
			Main.RobloxVersion = Main.RobloxVersion or (okv and type(vbody) == "string" and vbody:match("(version%-[%w]+)")) or ""
		end

		intro.SetProgress("Obteniendo API de Roblox",0.35)
		API = Main.FetchAPI(
			function()
				intro.SetProgress("Obteniendo API, espera un momento",0.4)
			end,
			function()
				intro.SetProgress("La API es un archivo grande, puede tardar",0.45)
			end,
			function()
				intro.SetProgress("Sigue descargando, revisa tu conexión",0.475)
			end
		)
		Lib.FastWait()
		intro.SetProgress("Obteniendo metadata",0.5)
		RMD = Main.FetchRMD()
		Lib.FastWait()

		if Main.Elevated and env.writefile and Main.RawAPI and Main.RawRMD and not Main.LocalDepsUpToDate() then
			pcall(function()
				env.writefile("DataExplorer/rbx_api.dat",Main.RawAPI)
				env.writefile("DataExplorer/rbx_rmd.dat",Main.RawRMD)
				env.writefile("DataExplorer/deps_version.dat",Main.ClientVersion.."\n"..Main.RobloxVersion)
			end)
		end

		intro.SetProgress("Cargando módulos",0.75)
		Main.AppControls.Lib.InitDeps(Main.GetInitDeps())
		Main.LoadModules()
		Lib.FastWait()

		intro.SetProgress("Iniciando módulos",0.8)
		Explorer.Init()
		Properties.Init()
		Explorer.InitPropertiesPlus()
		ScriptViewer.Init()
		Console.Init()
		SaveInstance.Init()
		ModelViewer.Init()
		SettingsWindow.Init()
		
		
		if env.readfile and listfiles then
			local listed, plugins = pcall(listfiles, "DataExplorer/plugins")
			if listed and type(plugins) == "table" and #plugins > 0 then
				intro.SetProgress("Cargando plugins",0.8)
				for _, pluginDir in plugins do
					local loaded, problem = pcall(function()
						local moduleData = Main.LoadPluginFile(pluginDir)
						moduleData.PluginData = moduleData.PluginData or {}

						moduleData.Init()

						local pluginFriendlyName = moduleData.PluginData.FriendlyName or moduleData.Window.GuiElems.Title.Text or "Unnamed Plugin"
						local pluginName = moduleData.PluginData.Name or moduleData.Window.GuiElems.Title.Text:gsub(" ", "") or "unnamedPlugin"

						intro.SetProgress("Iniciando plugin: ".. pluginFriendlyName,0.9)

						moduleData.PluginData.Name = pluginName
						moduleData.PluginData.FriendlyName = pluginFriendlyName

						table.insert(Main.Plugins, moduleData)
					end)
					if not loaded then
						warn("AlanUIdex+: " .. tostring(problem))
						Main.Notify("El plugin " .. tostring(pluginDir) .. " falló y se omitió.", "error")
					end
				end
			end	
		end
		
		
		Lib.FastWait()

		intro.SetProgress("Listo",1)
		coroutine.wrap(function()
			if not quickStart then Lib.FastWait(1.25) end
			intro.Close()
		end)()

		Lib.Window.Init()
		Main.CreateMainGui()
		local layout = Settings.Layout or {}
		local function pick(value, fallback, minimum, maximum)
			value = tonumber(value)
			if value and value > 0 then return math.clamp(value, minimum, maximum) end
			return fallback
		end
		if Device.IsTouch then
			local view = Device.Viewport
			local stacked = view.X < 650
			local width = stacked and math.max(view.X - 16, 200) or 330
			local height = stacked and math.max(math.floor((view.Y - 64) / 2), 140) or 280
			local explorerW = pick(layout.ExplorerW, width, 200, math.max(view.X - 8, 200))
			local explorerH = pick(layout.ExplorerH, height, 140, math.max(view.Y - 52, 140))
			local propertiesW = pick(layout.PropertiesW, stacked and width or 290, 200, math.max(view.X - 8, 200))
			local propertiesH = pick(layout.PropertiesH, height, 140, math.max(view.Y - 52, 140))
			Explorer.Window:Resize(explorerW, explorerH)
			Properties.Window:Resize(propertiesW, propertiesH)
			Explorer.Window:Show({Silent = true})
			Properties.Window:Show({Silent = true})

			local function place(window, prefix, defaultX, defaultY)
				local x, y = defaultX, defaultY
				if layout.Remember and (tonumber(layout[prefix .. "X"]) or -1) >= 0 and (tonumber(layout[prefix .. "Y"]) or -1) >= 0 then
					x = math.clamp(layout[prefix .. "X"], 0, math.max(view.X - 80, 0))
					y = math.clamp(layout[prefix .. "Y"], 0, math.max(view.Y - 60, 0))
				end
				window.GuiElems.Main.Position = UDim2.new(0, x, 0, y)
			end
			place(Explorer.Window, "Explorer", 8, 44)
			if stacked then
				place(Properties.Window, "Properties", 8, 52 + explorerH)
			else
				place(Properties.Window, "Properties", math.max(8, view.X - propertiesW - 8), 44)
			end
		else
			Explorer.Window:Show({Align = "right", Pos = 1, Size = 0.5, Silent = true})
			Properties.Window:Show({Align = "right", Pos = 2, Size = 0.5, Silent = true})

			Lib.DeferFunc(function() Lib.Window.ToggleSide("right") end)
		end

		task.spawn(function()
			local generation = Resources.Generation
			local last
			while generation == Resources.Generation do
				task.wait(8)
				if Settings.Layout and Settings.Layout.Remember then
					pcall(Main.CaptureLayout)
					local layoutNow = Settings.Layout
					local key = table.concat({layoutNow.ExplorerX, layoutNow.ExplorerY, layoutNow.ExplorerW, layoutNow.ExplorerH,
						layoutNow.PropertiesX, layoutNow.PropertiesY, layoutNow.PropertiesW, layoutNow.PropertiesH}, ",")
					if key ~= last then
						if last ~= nil then Main.SaveCurrentSettings() end
						last = key
					end
				end
			end
		end)
	end
	
	Main.Uninit = function()
		pcall(function()
			Explorer.ExpandToken = (Explorer.ExpandToken or 0) + 1
			Explorer.HideQuickActions()
			Explorer.HidePopup()
		end)
		pcall(function() Explorer.Monitor.Stop() end)
		pcall(function() ModelViewer.StopViewModel() end)
		if Explorer and Explorer.PickGui then
			Explorer.PickGui:Destroy()
			Explorer.PickGui = nil
		end
		if Main.Toast then Main.Toast:Destroy() Main.Toast = nil end
		Main.MainGuiMouseEvent = nil

		Resources.Release()
		table.clear(Device.Listeners)
		table.clear(Device.LayoutListeners)
		table.clear(nodes)
		selection = nil

		Main.MenuApps = {}
		Main.AppControls = {}
		Main.Plugins = {}
		for _, gui in ipairs(Main.OwnedGuis or {}) do
			pcall(function() gui:Destroy() end)
		end
		Main.OwnedGuis = {}
		for _, getContainer in ipairs({
			function() return gethui and gethui() end,
			function() return service.CoreGui end,
			function() return service.Players.LocalPlayer:FindFirstChild("PlayerGui") end
		}) do
			pcall(function()
				local container = getContainer()
				if not container then return end
				for _, gui in ipairs(container:GetChildren()) do
					if string.sub(gui.Name,1,5) == "_DPP_" then gui:Destroy() end
				end
			end)
		end
	end

	Main.Reinit = function()
		if Main.Reiniting then return end
		Main.Reiniting = true
		task.defer(function()
			local ok, problem = pcall(function()
				Main.Uninit()
				task.wait()
				Main.Init()
			end)
			Main.Reiniting = false
			if not ok then
				warn("AlanUIdex+: no se pudo reiniciar: " .. tostring(problem))
				pcall(Main.Notify, "No se pudo reiniciar: " .. tostring(problem):sub(1, 120), "error")
			end
		end)
	end

	return Main
end)()

instance.Main = Main
instance.Release = function()
	unwatchCamera()
	Resources.Release()
end

local started, startProblem = xpcall(Main.Init, debug.traceback)
instance.Loading = false
if not started then
	sharedEnv.AlanUIdexInstance = nil
	instance.Release()
	error(startProblem, 0)
end

