local function formulaFunction(player, level, maglevel)
    local min = (level / 5) + (maglevel * 4.5)
    local max = (level / 5) + (maglevel * 9)
    return -min, -max
end

function onGetFormulaValues(player, level, maglevel)
    return formulaFunction(player, level, maglevel)
end

local function createCombat(area, areaDiagonal, combatFunc)
    local initCombat = Combat()
    initCombat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, combatFunc)
    initCombat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HOLYDAMAGE)
    initCombat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_HOLYAREA)
    -- Se você quiser distance effect (tipo holy projectile), descomenta e escolhe um CONST_ANI que exista no teu Canary:
    -- initCombat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_HOLY)
    initCombat:setArea(createCombatArea(area, areaDiagonal))
    return initCombat
end

-- Use as mesmas áreas “prontas” do Canary (igual seu exevo vis hur)
local combat = createCombat(AREA_SQUAREWAVE5, AREADIAGONAL_SQUAREWAVE5, "onGetFormulaValues")

local spell = Spell("instant")

function spell.onCastSpell(creature, var)
    return combat:execute(creature, var)
end

spell:group("attack")
spell:id(310) -- ajuste se esse ID já estiver em uso
spell:name("Divine Wave")
spell:words("exevo san hur")
spell:castSound(SOUND_EFFECT_TYPE_SPELL_DIVINE_CALDERA) -- se existir no teu Canary
spell:level(20)
spell:mana(50)
spell:isPremium(true)
spell:needDirection(true) -- ISTO é o que faz seguir a direção do player
spell:cooldown(1 * 1000)
spell:groupCooldown(1 * 1000)
spell:needLearn(false)
spell:vocation("paladin;true", "royal paladin;true")
spell:register()