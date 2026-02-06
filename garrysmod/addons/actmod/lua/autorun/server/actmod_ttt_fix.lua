if engine.ActiveGamemode() != "terrortown" then return end

hook.Add("DoPlayerDeath", "ActMod_Fix_TTT_Death", function(ply, attacker, dmginfo)

    -- restaurar estado visual
    ply:SetNoDraw(false)
    ply:SetParent(nil)
    ply:SetMoveType(MOVETYPE_WALK)
    ply:SetPlaybackRate(1)
    ply:SetCycle(0)

    -- restaurar modelo si ActMod lo cambió
    local mdl = ply:GetModel()
    if not mdl or mdl == "" then
        ply:SetModel("models/player/phoenix.mdl")
    end

    -- FIX CRÍTICO: arreglar armas sin DampenDrop
    for _, wep in ipairs(ply:GetWeapons()) do

        if IsValid(wep) then

            if not wep.DampenDrop then

                print("[ActMod Fix] Arreglando arma sin DampenDrop:", wep:GetClass())

                function wep:DampenDrop()
                    local phys = self:GetPhysicsObject()
                    if IsValid(phys) then
                        phys:SetVelocityInstantaneous(Vector(0,0,-75))
                        phys:AddAngleVelocity(phys:GetAngleVelocity() * -0.99)
                    end
                end

            end

        end

    end

end)
