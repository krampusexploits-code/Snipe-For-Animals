-- Remote exec client for Potassium / SUNC
-- Connects to the Python server and executes any received Luau
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local WS_URL = "ws://79.215.180.7:8080"  -- change if server is elsewhere
local RECONNECT = 3

local function log(msg)
    print("[RemoteExec] " .. tostring(msg))
end

local function connect()
    local ok, ws = pcall(WebSocket.connect, WS_URL)
    if not ok or not ws then
        log("connect failed: " .. tostring(ws))
        return nil
    end
    log("connected to " .. WS_URL)

    pcall(function()
        ws:Send(HttpService:JSONEncode({
            type = "hello",
            user = Players.LocalPlayer.Name,
            userId = Players.LocalPlayer.UserId,
            place = game.PlaceId,
        }))
    end)

    ws.OnMessage:Connect(function(msg)
        local text = tostring(msg)
        log("recv " .. #text .. " bytes")
        local success, err = pcall(function()
            local fn, loadErr = loadstring(text)
            if not fn then error(loadErr) end
            fn()
        end)
        local reply = success and { type = "ok" } or { type = "error", message = tostring(err) }
        if not success then
            log("exec error: " .. tostring(err))
        else
            log("exec ok")
        end
        pcall(function()
            ws:Send(HttpService:JSONEncode(reply))
        end)
    end)

    ws.OnClose:Connect(function()
        log("closed")
    end)

    return ws
end

task.spawn(function()
    while true do
        local ws = connect()
        if ws then
            while true do
                local still = pcall(function()
                    -- touch to detect close
                    return ws
                end)
                if not still then break end
                task.wait(1)
            end
        end
        log("reconnect in " .. RECONNECT .. "s")
        task.wait(RECONNECT)
    end
end)

log("client started, target " .. WS_URL)
