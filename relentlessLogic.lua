--make zombies unable to be staggered done
--make zombies instantly turn into crawlers if they are knocked down done
--make zombies maybe get up from being a crawler if they are not that injuried and the player runs away done
--make zombies not be stunned by melee attacks done
--make zombies randomly turn to sprinters then not again done
--make zombies slow down player if they are going through a horde done
--make zombies not ragdoll or stagger to guns done
--make zombies unable to be pushed  goodnessssss dont know
--make all settings tunroffable
local FalseSprinters = {}
local function preventZomboidStagger(char,zomb)
    if instanceof(char,"IsoPlayer") and zomb:isZombie() then
        local cantBump = SandboxVars.relentlessMod.bumpDenial
        local randomHordeSlow = SandboxVars.relentlessMod.randomHordeSpeed
        local setHordeSlow = SandboxVars.relentlessMod.hordeSpeedMod
        local hordeSizeMulti = SandboxVars.relentlessMod.hordeSpeedMuti
        local playerSlowFactor = 0
        local speedCoef = 1
        if cantBump then
            zomb:clearVariable("BumpFallType");
		    zomb:clearVariable("BumpFallAnimFinished");
		    zomb:clearVariable("BumpAnimFinished");
            zomb:setBumpType("");
        end
        if hordeSizeMulti>0 then
            local zombiesOnSquare = char:getCell():getGridSquare(char:getX(),char:getY(),char:getZ()):getZombieCount()
            speedCoef = zombiesOnSquare*hordeSizeMulti
        end
        if speedCoef<1 then speedCoef = 1 end
        if randomHordeSlow>0 then
            playerSlowFactor = ((ZombRand(randomHordeSlow)+1)/100) * speedCoef
        else
            playerSlowFactor = setHordeSlow * speedCoef
        end
        --zomb:setBumpedChr(nil);
        char:setSlowFactor(playerSlowFactor)
    end
end
local function makeFallenCrawlers(zomb)
    local canBreakLeg = SandboxVars.relentlessMod.crawlerLegBreak
    local crawlerGetUp = SandboxVars.relentlessMod.crawlerGetUpDistance
    if zomb:isKnockedDown() and zomb:isProne() and not zomb:isCrawling() then
        zomb:setKnockedDown(false)
       zomb:setCanWalk(false)
        zomb:setCrawler(true)
    end
    if not (zomb:isHitLegsWhileOnFloor() and canBreakLeg) and zomb:getCrawlerType()==0 then
        local target = zomb:getTarget()
        if not target or target:getDistanceSq(zomb)> crawlerGetUp  then
            zomb:setCanWalk(true)
        end
    end
    --if zomb:isCrawling() then
        --print(zomb:isHitLegsWhileOnFloor())
        --print(zomb:getTarget())
        --if zomb:getTarget() then print(zomb:getTarget():getDistanceSq(zomb)) end
       -- print(zomb:getCrawlerType())
    --end
end
local function onHitZomboid(zomb,char,bodyPart,weapon)
    if not instanceof(zomb,"IsoZombie") or not zomb:isAlive() then return end 
    local canReturnShamble = SandboxVars.relentlessMod.sprinterUndo
    local sprinterCreationChance = SandboxVars.relentlessMod.sprinterChance
    local convertedSprinter = false
    if canReturnShamble>0 then
        for i=0, #FalseSprinters,1 do
            if FalseSprinters[i] == zomb:getUID() then
                if canReturnShamble>ZombRand(100) then
                    zomb:doShambler()
                    FalseSprinters[i] = nil
                    convertedSprinter = true
                end
                break
            end
        end
    end
    if ZombRand(100)<sprinterCreationChance and not convertedSprinter and zomb:getSpeedType()~=1 then
        zomb:doSprinter()
        if canReturnShamble>0 then table.insert(FalseSprinters,zomb:getUID()) end
    end
end
local function cantKnockZomb(zomb)
    if zomb:isStaggerBack() then
        zomb:setStaggerBack(false)
    end
    if zomb:isKnockedDown()then
        zomb:setKnockedDown(false)
        zomb:setCanWalk(true)
    end
end
local function initiateZombieUpdate()
    local cantStartCrawlers = SandboxVars.relentlessMod.disableRelentlessCrawlers
    local canStartUnknocked = SandboxVars.relentlessMod.enableUnknockableZomboids
    if not cantStartCrawlers then Events.OnZombieUpdate.Add(makeFallenCrawlers) end
    if canStartUnknocked then Events.OnZombieUpdate.Add(cantKnockZomb) end
end
Events.OnGameStart.Add(initiateZombieUpdate)
Events.OnHitZombie.Add(onHitZomboid)
Events.OnCharacterCollide.Add(preventZomboidStagger)