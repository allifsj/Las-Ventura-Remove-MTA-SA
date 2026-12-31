-- Remove toda a Ilha Norte (Las Venturas, Bone County, Tierra Robada, Bayside e pontes)
-- e substitui a area inteira por agua continua no nivel do mar (Z = 0).

local INTERIOR_EXTERIOR = 0
local SEA_LEVEL = 0.0
local SUNKEN_WATER_LEVEL = -5000.0

local createdWaters = {}
local savedOcclusions = nil
local applied = false

local function applyRemoval()
    if applied then
        return
    end
    applied = true

    -- 1. Desativa oclusoes para evitar sumico visual de objetos proximos a borda (SF / Red County)
    savedOcclusions = getOcclusionsEnabled()
    if savedOcclusions then
        setOcclusionsEnabled(false)
    end

    -- 2. Afunda os reservatorios/piscinas elevados do norte (Represa Sherman e cassinos de LV)
    --    ANTES de criar os quads de oceano em Z = 0, evitando agua flutuando no ar
    for i = 1, #NORTH_ELEVATED_WATER do
        local w = NORTH_ELEVATED_WATER[i]
        setWaterLevel(w[1], w[2], w[3], SUNKEN_WATER_LEVEL)
    end

    -- 3. Preenche exatamente a area seca removida com agua em Z = 0 (sem sobrepor water.dat)
    for i = 1, #NORTH_WATER_QUADS do
        local q = NORTH_WATER_QUADS[i]
        local x0, y0, x1, y1 = q[1], q[2], q[3], q[4]
        local water = createWater(
            x0, y0, SEA_LEVEL,
            x1, y0, SEA_LEVEL,
            x0, y1, SEA_LEVEL,
            x1, y1, SEA_LEVEL
        )
        if water then
            setElementDimension(water, 0)
            createdWaters[#createdWaters + 1] = water
        else
            outputDebugString(
                string.format("[removels] Falha ao criar quad de agua (%d,%d)-(%d,%d)", x0, y0, x1, y1),
                2
            )
        end
    end

    -- 4. Remove todos os modelos exclusivos da Ilha Norte e pontes (inclui base + LODs)
    local ux, uy, uz, ur = NORTH_UNIQUE_CENTER[1], NORTH_UNIQUE_CENTER[2], NORTH_UNIQUE_CENTER[3], NORTH_UNIQUE_CENTER[4]
    for i = 1, #NORTH_UNIQUE_RANGES do
        local r = NORTH_UNIQUE_RANGES[i]
        for modelID = r[1], r[2] do
            removeWorldModel(modelID, ur, ux, uy, uz, INTERIOR_EXTERIOR)
        end
    end

    -- 5. Remove apenas as instancias do norte de modelos compartilhados com LS / Red County / SF
    for i = 1, #NORTH_SHARED_SPHERES do
        local s = NORTH_SHARED_SPHERES[i]
        removeWorldModel(s[1], s[5], s[2], s[3], s[4], INTERIOR_EXTERIOR)
    end
end

local function revertRemoval()
    if not applied then
        return
    end
    applied = false

    local ux, uy, uz, ur = NORTH_UNIQUE_CENTER[1], NORTH_UNIQUE_CENTER[2], NORTH_UNIQUE_CENTER[3], NORTH_UNIQUE_CENTER[4]
    for i = 1, #NORTH_UNIQUE_RANGES do
        local r = NORTH_UNIQUE_RANGES[i]
        for modelID = r[1], r[2] do
            restoreWorldModel(modelID, ur, ux, uy, uz, INTERIOR_EXTERIOR)
        end
    end

    for i = 1, #NORTH_SHARED_SPHERES do
        local s = NORTH_SHARED_SPHERES[i]
        restoreWorldModel(s[1], s[5], s[2], s[3], s[4], INTERIOR_EXTERIOR)
    end

    for i = 1, #createdWaters do
        if isElement(createdWaters[i]) then
            destroyElement(createdWaters[i])
        end
    end
    createdWaters = {}

    resetWaterLevel()

    if savedOcclusions ~= nil then
        setOcclusionsEnabled(savedOcclusions)
        savedOcclusions = nil
    end
end

addEventHandler("onClientResourceStart", resourceRoot, applyRemoval)
addEventHandler("onClientResourceStop", resourceRoot, revertRemoval)
