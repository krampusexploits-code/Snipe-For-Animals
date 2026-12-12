-- Simple action lock so teleports don't overlap
local Manager = {
    busy = false,
    owner = nil,
}

function Manager.try(name, fn)
    if Manager.busy then return false end
    Manager.busy = true
    Manager.owner = name
    local ok, err = pcall(fn)
    Manager.busy = false
    Manager.owner = nil
    return ok, err
end

function Manager.isFree()
    return not Manager.busy
end

return Manager
