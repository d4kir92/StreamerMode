-- By D4KiR
local AddonName, StreamerMode = ...
-- CONFIG
SM_CHARNAME = "RENAMEME"
-- CONFIG
local tab_text = {"PlayerName", "TargetFrameTextureFrameName", "FocusFrameTextureFrameName", "TargetFrameToTTextureFrameName", "FocusFrameToTTextureFrameName", "CharacterFrameTitleText", "CharacterNameText", "TargetFrame.TargetFrameContent.TargetFrameContentMain.Name", "FocusFrame.TargetFrameContent.TargetFrameContentMain.Name", "TargetFrameToT.Name", "FocusFrameToT.Name", "MacroFrameTab2.Text", "MacroToolkitFrameTab2.Text",}
-- Addons
local tab_names = {}
local tab_classes = {}
function StreamerMode:SetText(self, text)
	if self.sm_settext then return end
	self.sm_settext = true
	local pn, re = UnitName("player")
	local msg = text or self:GetText() or ""
	if msg and msg:find(pn) or self == PlayerName then
		msg = string.gsub(msg, pn, SM_CHARNAME)
		if text then msg = string.gsub(msg, text, SM_CHARNAME) end
		if re then
			msg = string.gsub(msg, re, "")
			msg = string.gsub(msg, "-", "")
		end

		self:SetText(msg)
	else
		local petn, petre = UnitName("pet")
		if petn and msg and msg:find(petn) then
			msg = string.gsub(msg, petn, string.format(UNITNAME_TITLE_MINION, SM_CHARNAME))
			if petre then
				msg = string.gsub(msg, petre, "")
				msg = string.gsub(msg, "-", "")
			end

			self:SetText(msg)
		else
			if STMOTABPC["REPLACENAMESONGROUP"] then
				if IsInRaid() then
					for i = 1, 40 do
						local name, realm = UnitName("raid" .. i)
						if name or tab_names["raid" .. i] then
							tab_names["raid" .. i] = name or tab_names["raid" .. i]
							name = name or tab_names["raid" .. i]
							local class, _ = UnitClass("raid" .. i)
							tab_classes["raid" .. i] = class or tab_classes["raid" .. i]
							class = tab_classes["raid" .. i]
							local mmsg = text or self:GetText() or ""
							if name and class and mmsg and mmsg:find(name) then
								mmsg = string.gsub(mmsg, name, class .. " " .. i)
								if realm then
									mmsg = string.gsub(mmsg, realm, "")
									mmsg = string.gsub(mmsg, "-", "")
								end

								self:SetText(mmsg)
							end
						end
					end
				else
					for i = 1, 4 do
						local name, realm = UnitName("party" .. i)
						if name or tab_names["party" .. i] then
							tab_names["party" .. i] = name or tab_names["party" .. i]
							name = name or tab_names["party" .. i]
							local class, _ = UnitClass("party" .. i)
							tab_classes["party" .. i] = class or tab_classes["party" .. i]
							class = tab_classes["party" .. i]
							local mmsg = text or self:GetText() or ""
							if name and class and mmsg and mmsg:find(name) then
								mmsg = string.gsub(mmsg, name, class .. " " .. i)
								if realm then
									mmsg = string.gsub(mmsg, realm, "")
									mmsg = string.gsub(mmsg, "-", "")
								end

								self:SetText(mmsg)
							end
						end
					end
				end
			end
		end
	end

	self.sm_settext = false
end

local injects = {}
function StreamerMode:InjectText(element)
	if element then
		if element.sm_hooked == nil then
			element.sm_hooked = true
			hooksecurefunc(element, "SetText", function(sel, text)
				text = text or ""
				StreamerMode:SetText(sel, text)
				if getglobal("_detalhes") then
					-- DETAILS
					getglobal("_detalhes"):SetNickname(SM_CHARNAME)
				end
			end)
		end

		element:SetText(StreamerMode:GetText(element))
		if not tContains(injects, element) then tinsert(injects, element) end
	else
		StreamerMode:MSG("|cffff0000" .. "ELEMENT INVALID: |r" .. tostring(element))
	end
end

local foundPlayer = false
local foundTarget = false
local foundFocus = false
local foundTargetToT = false
local foundFocusToT = false
function StreamerMode:UnitText(name)
	local frame = StreamerMode:GetFrameByName(name)
	if frame then
		for x, ele in pairs({frame:GetRegions()}) do
			if ele.GetText then
				local pn = UnitName("player")
				if pn == ele:GetText() then
					tinsert(tab_text, ele)
					StreamerMode:UpdateNames()
				end
			end
		end
	end
end

function StreamerMode:UpdateNames()
	if PlayerFrame and not foundPlayer then
		foundPlayer = true
		StreamerMode:UnitText("PlayerFrame.rightFrame.textFrame")
	end

	if TargetFrame then
		TargetFrame:SetScript("OnShow", function()
			if not foundTarget then
				foundTarget = true
				StreamerMode:After(0, function() StreamerMode:UnitText("TargetFrameTextureFrame") end, "TargetFrameTextureFrame")
			end
		end)
	end

	if FocusFrame then
		FocusFrame:SetScript("OnShow", function()
			if not foundFocus then
				foundFocus = true
				StreamerMode:After(0, function() StreamerMode:UnitText("FocusFrameTextureFrame") end, "FocusFrameTextureFrame")
			end
		end)
	end

	if TargetFrameToTTextureFrame then
		TargetFrameToTTextureFrame:SetScript("OnShow", function()
			if not foundTargetToT then
				foundTargetToT = true
				StreamerMode:After(0, function() StreamerMode:UnitText("TargetFrameToTTextureFrame") end, "TargetFrameToTTextureFrame")
			end
		end)
	end

	if FocusFrameToTTextureFrame then
		FocusFrameToTTextureFrame:SetScript("OnShow", function()
			if not foundFocusToT then
				foundFocusToT = true
				StreamerMode:After(0, function() StreamerMode:UnitText("FocusFrameToTTextureFrame") end, "FocusFrameToTTextureFrame")
			end
		end)
	end

	for i, tf in pairs(tab_text) do
		if type(tf) == "string" then
			local spl = {string.split(".", tf)}
			local element = nil
			for id, v in pairs(spl) do
				if id == 1 then
					element = _G[v]
				elseif element then
					element = element[v]
				end
			end

			if element then StreamerMode:InjectText(element) end
		else
			StreamerMode:InjectText(tf)
		end
	end

	for i, element in pairs(injects) do
		if element then StreamerMode:InjectText(element) end
	end
end

local inited = false
local function Init()
	if inited == false then
		inited = true
		STMOTABPC = STMOTABPC or {}
		STMOTABPC["charname"] = STMOTABPC["charname"] or "RENAMEME"
		SM_CHARNAME = STMOTABPC["charname"]
		StreamerMode:SetVersion()
		StreamerMode:SetAddonOutput()
		StreamerMode:CreateMinimapButton({
			["name"] = "StreamerMode",
			["icon"] = StreamerMode:GetAddonIcon(),
			["var"] = mmbtn,
			["dbtab"] = STMOTABPC,
			["vTT"] = {{format("|T%s:16:16:0:0|t StreamerMode by D4KiR", StreamerMode:GetAddonIcon()),"v" .. StreamerMode:GetVersion()}, {StreamerMode:Trans("LID_LEFTCLICK"), StreamerMode:Trans("LID_OPENSETTINGS")}, {StreamerMode:Trans("LID_RIGHTCLICK"), StreamerMode:Trans("LID_OPENSETTINGS")}, {StreamerMode:Trans("LID_SHIFTRIGHTCLICK"), StreamerMode:Trans("LID_HIDEMINIMAPBUTTON")}},
			["funcL"] = function() StreamerMode:ToggleSettings() end,
			["funcR"] = function() StreamerMode:ToggleSettings() end,
			["funcSR"] = function()
				StreamerMode:SV(STMOTABPC, "SHOWMINIMAPBUTTON", false)
				StreamerMode:HideMMBtn("StreamerMode")
				StreamerMode:MSG("Minimap Button is now hidden.")
			end,
			["dbkey"] = "SHOWMINIMAPBUTTON"
		})

		STMOTABPC["COUNTSETTINGS"] = STMOTABPC["COUNTSETTINGS"] or 0
		STMOTABPC["COUNTSETTINGS"] = STMOTABPC["COUNTSETTINGS"] + 1
		if STMOTABPC["COUNTSETTINGS"] < 10 then StreamerMode:MSG("LOADED -> /sm") end
		StreamerMode:InitSettings()
		StreamerMode:UpdateNames()
		if STMOUpdateGuildInfos then STMOUpdateGuildInfos() end
	end
end

local frame = CreateFrame("FRAME", "NameChangeScripts")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
frame:RegisterEvent("INSPECT_READY")
frame:RegisterEvent("ADDON_LOADED")
local function eventHandler(self, event, ...)
	if event == "PLAYER_ENTERING_WORLD" then
		local isInitialLogin, isReloadingUi = ...
		if isInitialLogin or isReloadingUi then Init() end
	elseif event == "INSPECT_READY" then
		local element = _G["InspectFrameTitleText"]
		if element then StreamerMode:InjectText(element) end
	elseif event == "ADDON_LOADED" then
		local addonName = ...
		if not addonName then return end
		if addonName == "Blizzard_Communities" then
			local element = _G["CommunitiesFrame"]
			if element then
				element = element["GuildMemberDetailFrame"]
				if element then
					element = element["Name"]
					if element then StreamerMode:InjectText(element) end
				end
			end
		end

		if addonName == "Blizzard_MacroUI" then StreamerMode:UpdateNames() end
		if addonName == AddonName then Init() end
	end

	for i = 1, 4 do
		local element = _G["PartyMemberFrame" .. i .. "Name"]
		if element then
			local name = UnitName("party" .. i)
			if name then StreamerMode:InjectText(element) end
		end
	end

	for i = 1, 40 do
		local element = _G["CombatRaidFrame" .. i .. "Name"]
		if element then
			local name = UnitName("raid" .. i)
			if name then StreamerMode:InjectText(element) end
		end
	end
end

local function Rename(msg, hide)
	STMOTABPC = STMOTABPC or {}
	local args = {string.split(" ", msg)}
	if hide or SM_CHARNAME ~= args[1] then
		if args[1] then
			if hide then
				SM_CHARNAME = ""
			else
				STMOTABPC["charname"] = args[1]
				SM_CHARNAME = STMOTABPC["charname"]
			end

			StreamerMode:MSG("|cff00ff00Renamed Character to: |r" .. args[1])
			StreamerMode:UpdateNames()
		else
			StreamerMode:MSG("[RENAME] Missing Name")
		end
	end
	return true
end

local sm_settings = nil
function StreamerMode:ToggleSettings()
	if sm_settings then
		if sm_settings:IsShown() then
			sm_settings:Hide()
		else
			sm_settings:Show()
		end
	end
end

function StreamerMode:InitSettings()
	if STMOTABPC["HIDECHARACTERNAME"] == nil then STMOTABPC["HIDECHARACTERNAME"] = false end
	if STMOTABPC["REPLACENAMESONGROUP"] == nil then STMOTABPC["REPLACENAMESONGROUP"] = true end
	sm_settings = StreamerMode:CreateWindow({
		["name"] = "StreamerMode",
		["pTab"] = {"CENTER"},
		["sw"] = 520,
		["sh"] = 520,
		["title"] = format("StreamerMode |T%s:16:16:0:0|t by |cff55d2ffD4KiR |T132115:16:16:0:0|t v%s", StreamerMode:GetAddonIcon(), StreamerMode:GetVersion())
	})

	local x = 15
	local y = 10
	StreamerMode:SetAppendX(x)
	StreamerMode:SetAppendY(y)
	StreamerMode:SetAppendParent(sm_settings)
	StreamerMode:SetAppendTab(STMOTABPC)
	StreamerMode:AppendCategory("GENERAL")
	StreamerMode:AppendCheckbox("SHOWMINIMAPBUTTON", StreamerMode:GetWoWBuild() ~= "RETAIL", function()
		if StreamerMode:GV(STMOTABPC, "SHOWMINIMAPBUTTON", StreamerMode:GetWoWBuild() ~= "RETAIL") then
			StreamerMode:ShowMMBtn("StreamerMode")
		else
			StreamerMode:HideMMBtn("StreamerMode")
		end
	end)

	StreamerMode:AppendCheckbox("HIDECHARACTERNAME", false, function(sel, val)
		if val then
			sm_settings.renameeb:Hide()
			Rename("", true)
		else
			sm_settings.renameeb:Show()
			Rename(STMOTABPC["charname"])
		end
	end)

	StreamerMode:AppendCheckbox("REPLACENAMESONGROUP", true)
	_, sm_settings.renameeb = StreamerMode:AppendEditbox("charname", "RENAMEME", function(sel, val) Rename(val) end, x + 10)
	if STMOTABPC["HIDECHARACTERNAME"] then
		sm_settings.renameeb:Hide()
	else
		sm_settings.renameeb:Show()
	end

	local discordUrl = "https://discord.gg/zmSX7WY67y"
	local discordLabel = sm_settings:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	discordLabel:SetPoint("BOTTOMLEFT", sm_settings, "BOTTOMLEFT", 16, 16)
	discordLabel:SetText("Discord")
	local discordBox = CreateFrame("EditBox", "StreamerModeSettingsDiscord", sm_settings, "InputBoxTemplate")
	discordBox:SetPoint("LEFT", discordLabel, "RIGHT", 10, 0)
	discordBox:SetSize(220, 20)
	discordBox:SetAutoFocus(false)
	discordBox:SetText(discordUrl)
	if discordBox.SetCursorPosition then discordBox:SetCursorPosition(0) end
	discordBox:SetScript("OnTextChanged", function(sel, userInput)
		if userInput then
			sel:SetText(discordUrl)
			sel:HighlightText()
		end
	end)
	discordBox:SetScript("OnEditFocusGained", function(sel)
		sel:SetText(discordUrl)
		sel:HighlightText()
	end)
	discordBox:SetScript("OnEditFocusLost", function(sel)
		if sel:GetText() ~= discordUrl then sel:SetText(discordUrl) end
		sel:HighlightText(0, 0)
	end)
	discordBox:SetScript("OnEscapePressed", function(sel) sel:ClearFocus() end)
	discordBox:SetScript("OnEnterPressed", function(sel) sel:ClearFocus() end)
	sm_settings.Discord = discordBox
end

local function Slash()
	STMOTABPC = STMOTABPC or {}
	StreamerMode:ToggleSettings()
	return false
end

frame:SetScript("OnEvent", eventHandler)
StreamerMode:AddSlash("sm", Slash)
StreamerMode:AddSlash("streamermode", Slash)
hooksecurefunc(FriendsFrameBattlenetFrame.Tag, "SetText", function(self, text)
	if self.sm_settext then return end
	self.sm_settext = true
	if text then self:SetText("########") end
	self.sm_settext = false
end)
