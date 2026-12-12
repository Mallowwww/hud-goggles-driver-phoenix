if not PHOENIX_VERSION then error("This must be loaded as a kernel module.") end

local function noArgMethod(method)
    return function(self)
        return self.internalState.peripheral.call(self.id, method)
    end
end

local function noArgRootMethod(method)
    return function(self, process)
        if process.user ~= "root" then error("Permission denied", 0) end
        return self.internalState.peripheral.call(self.id, method)
    end
end

local function oneArgMethod(method)
    return function(...)
        local types = {...}
        return function(self, process, value)
            expect(1, value, table.unpack(types))
            return self.internalState.peripheral.call(self.id, method, value)
        end
    end
end

local function oneArgRootMethod(method)
    return function(...)
        local types = {...}
        return function(self, process, value)
            expect(1, value, table.unpack(types))
            if process.user ~= "root" then error("Permission denied", 0) end
            return self.internalState.peripheral.call(self.id, method, value)
        end
    end
end

local peripheral_hud_glasses = {
    name = "peripheral_hudGlasses",
    type = "hud_glasses",
    properties = {},
    methods = {
        write = oneArgRootMethod("write")("string", "number", "boolean"),
        clear = noArgRootMethod("clear"),
        clearLine = noArgRootMethod("clearLine"),
        scroll = oneArgRootMethod("scroll")("number"),
        getCursorPos = noArgMethod("getCursorPos"),
        getCursorBlink = noArgMethod("getCursorBlink"),
        setCursorBlink = oneArgRootMethod("setCursorBlink")("boolean"),
        getSize = noArgMethod("getSize"),
        setWidth = oneArgRootMethod("setWidth")("number"),
        setHeight = oneArgRootMethod("setHeight")("number"),
        resetSize = noArgRootMethod("resetSize"),
        setTextShadow = oneArgRootMethod("setTextShadow")("string"),
        getTextShadow = noArgMethod("getTextShadow"),
        setHudFit = oneArgRootMethod("setHudFit")("string"),
        getHudFit = noArgMethod("getHudFit"),
        setShadowLayer = oneArgRootMethod("setShadowLayer")("string"),
        getShadowLayer = noArgMethod("getShadowLayer"),
        getTextColor = noArgMethod("getTextColour"),
        getTextColour = noArgMethod("getTextColour"),
        setTextColor = oneArgRootMethod("setTextColour")("number"),
        setTextColour = oneArgRootMethod("setTextColour")("number"),
        getBackgroundColor = noArgMethod("getBackgroundColour"),
        getBackgroundColour = noArgMethod("getBackgroundColour"),
        setBackgroundColor = oneArgRootMethod("setBackgroundColour")("number"),
        setBackgroundColour = oneArgRootMethod("setBackgroundColour")("number"),
        isColor = noArgMethod("isColour"),
        isColour = noArgMethod("isColour"),
        getPaletteColor = oneArgMethod("getPaletteColour")("number"),
        getPaletteColour = oneArgMethod("getPaletteColour")("number")
    }
}

function peripheral_hud_glasses.methods:blit(text, fgColors, bgColors)
    expect(1, text, "string")
    expect(2, fgColors, "string")
    expect(3, bgColors, "string")
    self.internalState.peripheral.call(self.id, "blit", text, fgColors, bgColors)
end

function peripheral_hud_glasses.methods:setCursorPos(x, y)
    expect(1, x, "number")
    expect(2, y, "number")
    self.internalState.peripheral.call(self.id, "setCursorPos", x, y)
end

function peripheral_hud_glasses.methods:setSize(w, h)
    expect(1, w, "number")
    expect(2, h, "number")
    self.internalState.peripheral.call(self.id, "setSize", w, h)
end

function peripheral_hud_glasses.methods:setPaletteColor(c, ...)
    expect(1, c, "number")
    for i,j in pairs({ ... }) do
        expect(i+1, j, "number")
    end
    self.internalState.peripheral.call(self.id, "setPaletteColour", c, ...)
end

function peripheral_hud_glasses.methods:setPaletteColour(c, ...)
    expect(1, c, "number")
    for i,j in pairs({ ... }) do
        expect(i+1, j, "number")
    end
    self.internalState.peripheral.call(self.id, "setPaletteColour", c, ...)
end

registerDriver(peripheral_hud_glasses)

return {
    unload = function()
        deregisterDriver(peripheral_hud_glasses)
    end
}