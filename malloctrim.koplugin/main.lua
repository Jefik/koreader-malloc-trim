local ffi = require("ffi")
local logger = require("logger")
local UIManager = require("ui/uimanager")
local WidgetContainer = require("ui/widget/container/widgetcontainer")

pcall(ffi.cdef, [[
int mallopt(int param, int value);
int malloc_trim(size_t pad);
]])

local M_TRIM_THRESHOLD = -1
local M_MMAP_THRESHOLD = -3

local available = pcall(function()
    -- Big buffers (fonts, decoded pages) get their own mapping, released on free
    -- instead of pinning the heap top.
    ffi.C.mallopt(M_MMAP_THRESHOLD, 256 * 1024)
    ffi.C.mallopt(M_TRIM_THRESHOLD, 1024 * 1024)
end)

local function trim()
    collectgarbage()
    collectgarbage()
    ffi.C.malloc_trim(0)
end

local function scheduleTrim()
    UIManager:unschedule(trim)
    UIManager:scheduleIn(0.5, trim)
end

if available then
    local DictQuickLookup = require("ui/widget/dictquicklookup")
    if not DictQuickLookup._malloctrim_orig then
        DictQuickLookup._malloctrim_orig = DictQuickLookup.onCloseWidget
        DictQuickLookup.onCloseWidget = function(self, ...)
            local ret = DictQuickLookup._malloctrim_orig(self, ...)
            scheduleTrim()
            return ret
        end
    end
else
    logger.info("malloctrim: mallopt/malloc_trim not available, plugin inactive")
end

local MallocTrim = WidgetContainer:extend{
    name = "malloctrim",
    is_doc_only = false,
}

function MallocTrim:onCloseDocument()
    if available then scheduleTrim() end
end

return MallocTrim
