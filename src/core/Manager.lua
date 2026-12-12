local Manager = { busy = false, owner = nil, since = 0 }

function Manager.try(name, fn)
    if Manager.busy and (os.clock() - Manager.since) < 8 then
        return false
    end
    Manager.busy = true
    Manager.owner = name
    Manager.since = os.clock()
    local ok, err = pcall(fn)
    Manager.busy = false
    Manager.owner = nil
    return ok, err
end

return Manager
