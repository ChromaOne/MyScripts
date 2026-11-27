--[[
    Chroma.one
    Client-side player highlights, ESP, aim assist, lock-on, silent aim,
    ragebot, wallbang targeting, an ACS 2.0.1 damage bridge, local skins,
    and an amber-inspired black and purple two-column menu with a UFO logo
    and spaceship launcher.

    Right Shift or Right Control toggles the menu. The launcher stays
    visible at all times. No HTTP loader or external UI library is used.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    local deadline = os.clock() + 20
    repeat
        task.wait(0.1)
        LocalPlayer = Players.LocalPlayer
    until LocalPlayer ~= nil or os.clock() >= deadline
end

if not LocalPlayer then
    warn("[Chroma.one] LocalPlayer was not available. Join a game and execute again.")
    return
end

local function getGuiParent()
    local ok, playerGui = pcall(function()
        return LocalPlayer:FindFirstChildOfClass("PlayerGui")
            or LocalPlayer:WaitForChild("PlayerGui", 8)
    end)
    if ok and playerGui then
        return playerGui
    end

    if type(gethui) == "function" then
        local okHidden, hidden = pcall(gethui)
        if okHidden and hidden then
            return hidden
        end
    end

    local okCore, coreGui = pcall(function()
        return game:GetService("CoreGui")
    end)
    if okCore and coreGui then
        return coreGui
    end

    return nil
end

local function showFatalError(message)
    local text = tostring(message or "Unknown error")
    warn("[Chroma.one] " .. text)

    local parent = getGuiParent()
    if not parent then
        return
    end

    local ok = pcall(function()
        local old = parent:FindFirstChild("ChromaOneError")
        if old then
            old:Destroy()
        end

        local gui = Instance.new("ScreenGui")
        gui.Name = "ChromaOneError"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 1000000
        gui.Parent = parent

        local frame = Instance.new("Frame")
        frame.Name = "ErrorWindow"
        frame.AnchorPoint = Vector2.new(0.5, 0.5)
        frame.Position = UDim2.new(0.5, 0, 0.5, 0)
        frame.Size = UDim2.new(0, 500, 0, 230)
        frame.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
        frame.BorderSizePixel = 0
        frame.Parent = gui

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 3)
        corner.Parent = frame

        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(255, 255, 255)
        stroke.Transparency = 0.2
        stroke.Parent = frame

        local title = Instance.new("TextLabel")
        title.BackgroundTransparency = 1
