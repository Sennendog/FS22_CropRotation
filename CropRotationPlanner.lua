--
-- FS22 - Crop Rotation mod
--
-- CropRotationPlanner.lua
--
-- storage class for plans in crop rotation planner, supports (de)serialization
--

CropRotationPlanner = {}
CropRotationPlanner_mt = Class(CropRotationPlanner)

function CropRotationPlanner:new(crModule)
    local self = setmetatable({}, CropRotationPlanner_mt)

    self.crModule = crModule
    self.crModule.log:debug("CropRotationPlanner:new()")

    return self
end

function CropRotationPlanner:initialize()
    self.crModule.log:debug("CropRotationPlanner:initialize()")

    self.plans = {}
    self.farmlandMapping = {}

    -- self:create("Plan A", 0)
end

function CropRotationPlanner:serialize(crops)
    local serialized = {}
    if crops == nil then
        return ""
    end

    local maxIndex = 0
    for key, _ in pairs(crops) do
        if type(key) == "number" and key > maxIndex then
            maxIndex = key
        end
    end

    for i = 1, maxIndex do
        local cropIndex = crops[i] or 0
        if cropIndex > 0 then
            local fruitType = g_fruitTypeManager:getFruitTypeByIndex(cropIndex)
            if fruitType ~= nil then
                table.insert(serialized, fruitType.name)
            else
                table.insert(serialized, "FALLOW")
            end
        else
            table.insert(serialized, "FALLOW")
        end
    end

    return table.concat(serialized, " ")
end

function CropRotationPlanner:saveToXMLFile(xmlFile, key)
    self.crModule.log:debug("CropRotationPlanner:saveToXMLFile(): key=" .. tostring(key))

    local plannerKey = key..".planner"
    for i, plan in ipairs(self.plans) do
        local planKey = string.format(plannerKey..".plan(%d)", i - 1)
        xmlFile:setString(planKey .. "#name", plan.name)
        xmlFile:setInt(planKey .. "#farmlandId", plan.farmlandId or 0)
        xmlFile:setString(planKey, self:serialize(plan.crops))
    end
end

function CropRotationPlanner:deserialize(cropNames)
    local crops = {} -- cropIndices
    if cropNames == nil then
        return crops
    end

    for _, fruitName in ipairs(cropNames) do
        if fruitName == "" then
            -- ignore empty entries
        elseif fruitName == "FALLOW" then
            table.insert(crops, 0)
        else
            local fruitDesc = g_fruitTypeManager:getFruitTypeByName(fruitName)

            if fruitDesc ~= nil then
                table.insert(crops, fruitDesc.index)
            else
                self.crModule.log:info("CropRotationPlanner:deserialize(): replace unknown fruit " .. tostring(fruitName) .. " with FALLOW")
                table.insert(crops, 0)
            end
        end
    end

    return crops
end

function CropRotationPlanner:loadFromItemsXML(xmlFile, key)
    self.crModule.log:debug("CropRotationPlanner:loadFromItemsXML(): key="..key)
    
    local plannerKey = key..".planner"
    if not xmlFile:hasProperty(plannerKey) then
        local name = string.format(g_i18n:getText("cropRotation_gui_planner_defaultPlanName"), "A")
        self:create(name, 0)
        return -- nothing to do
    end

    self.plans = {} -- clear old plans
    self.farmlandMapping = {} -- clear farmland mapping

    local i = 0
    while true do
        local planKey = string.format(plannerKey..".plan(%d)", i)
        if not xmlFile:hasProperty(planKey) then
            break
        end

        local planName = Utils.getNoNil(xmlFile:getString(planKey .. "#name"), "Default Plan Name")
        local planId = Utils.getNoNil(xmlFile:getInt(planKey .. "#farmlandId"), 0)
        local cropNames = string.split(Utils.getNoNil(xmlFile:getString(planKey), ""):upper(), " ")
        local crops = self:deserialize(cropNames)

        self:create(planName, planId, crops)
        i = i + 1
    end
end

----------------------
-- PUBLIC INTERFACE
----------------------

function CropRotationPlanner:fetch()
    return self.plans
end

-- planId == farmlandId
function CropRotationPlanner:create(planName, farmlandId, crops)
    local idx = self.farmlandMapping[farmlandId]
    if idx ~= nil and self.plans[idx] ~= nil then
        self.plans[idx].name = planName
        self.plans[idx].crops = crops or {}
        return farmlandId
    end

    idx = #self.plans + 1
    self.plans[idx] = {
        name = planName,
        farmlandId = farmlandId,
        crops = crops or {}
    }
    self.farmlandMapping[farmlandId] = idx
    return farmlandId
end

function CropRotationPlanner:delete(farmlandId)
    local idx = self.farmlandMapping[farmlandId]
    if idx == nil then
        return self:fetch()
    end

    table.remove(self.plans, idx)
    self.farmlandMapping[farmlandId] = nil

    self.farmlandMapping = {}
    for i, plan in ipairs(self.plans) do
        self.farmlandMapping[plan.farmlandId] = i
    end

    return self:fetch()
end

function CropRotationPlanner:select(farmlandId)
    return self.plans[self.farmlandMapping[farmlandId]]
end

function CropRotationPlanner:update(farmlandId, crops)
    local idx = self.farmlandMapping[farmlandId]
    if self.plans[idx] == nil then
        self.crModule.log:error("CropRotationPlanner:update(): new plan requested for update? Unexpected flow.")
        return
    end
    self.plans[idx].crops = crops
end
