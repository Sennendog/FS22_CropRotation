-- Minimal fallback implementations for Precision Farming interfaces
-- Provides SoilMap, FarmlandStatistics, EnvironmentalScore lightweight stubs

-- SoilMap stub
SoilMap = {}
local SoilMap_mt = {}

function SoilMap.new(crModule)
    local self = {}
    setmetatable(self, {__index = SoilMap})

    self.crModule = crModule

    return self
end

function SoilMap:onUncoverArea(maskFilter, fieldFilter, _)
    -- noop fallback: precision farming not present
end

function SoilMap:onFarmlandStateChanged(farmlandId, farmId)
    -- noop fallback
end

-- FarmlandStatistics stub
FarmlandStatistics = {}
local FarmlandStatistics_mt = {}

function FarmlandStatistics.new(crModule)
    local self = {}
    setmetatable(self, {__index = FarmlandStatistics})

    self.crModule = crModule
    self.selectedFarmlandId = nil
    self.mapFrame = nil

    return self
end

function FarmlandStatistics:setMapFrame(mapFrame)
    self.mapFrame = mapFrame
end

function FarmlandStatistics:buildOverlay(overlay)
    -- No overlay data; leave overlay blank
end

function FarmlandStatistics:getSelectedFarmland()
    return self.selectedFarmlandId
end

function FarmlandStatistics:onClickMapFarmland(farmlandId)
    self.selectedFarmlandId = farmlandId
end

function FarmlandStatistics:onClickButtonResetStats()
    -- noop fallback
end

function FarmlandStatistics:onClickButtonSwitchValues()
    -- noop fallback
end

function FarmlandStatistics:loadFromItemsXML(xmlFile, key)
    local k = key .. ".farmlandStatistics#selectedFarmlandId"
    if hasXMLProperty(xmlFile, k) then
        self.selectedFarmlandId = getXMLInt(xmlFile, k)
    end
end

function FarmlandStatistics:saveToXMLFile(xmlFile, key, _)
    local k = key .. ".farmlandStatistics#selectedFarmlandId"
    if self.selectedFarmlandId ~= nil then
        setXMLInt(xmlFile, k, self.selectedFarmlandId)
    end
end

-- EnvironmentalScore stub
EnvironmentalScore = {}
local EnvironmentalScore_mt = {}

function EnvironmentalScore.new(crModule)
    local self = {}
    setmetatable(self, {__index = EnvironmentalScore})

    self.crModule = crModule
    self.mapFrame = nil
    self.windowVisible = false
    self.inputHelpMode = 0

    return self
end

function EnvironmentalScore:setMapFrame(mapFrame)
    self.mapFrame = mapFrame
end

function EnvironmentalScore:onMapFrameOpen(mapFrame)
    -- noop fallback
end

function EnvironmentalScore:onDraw(element, ingameMap)
    -- noop fallback
end

function EnvironmentalScore:toggleWindowSize(state)
    self.windowVisible = not not state
end

function EnvironmentalScore:setInputHelpMode(mode)
    self.inputHelpMode = mode
end

function EnvironmentalScore:loadFromItemsXML(xmlFile, key)
    -- noop fallback
end

function EnvironmentalScore:saveToXMLFile(xmlFile, key, _)
    -- noop fallback
end

return true
