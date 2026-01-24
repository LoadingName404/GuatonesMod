local MODULE = {}

MODULE.Name = "Stop it, Slender! Integration"
MODULE.Author = "Loading Name..."
MODULE.RestrictGamemodes = { "stopitslender" }

MODULE.Blueprints = { }

MODULE.Settings = { }

MODULE.Settings.Shared = { }

MODULE.SettingButtons = {
	{
		label = "Point Rewards",
		icon = "pointshop2/hand129.png",
		control = "DStopItSlenderConfigurator"
	}
}

MODULE.Settings.Server = { 
    Kills = {
        info = {
            label = "Kill Rewards"
        },

        SlenderKillsHumen = {
            value = 100,
            label = "Slenderman kills humen",
            tooltip = "Points awarded to a slender when he kills a humen"
        },

        PickupPage = {
            value = 100,
            label = "Picked a page",
            tooltip = "Reward for picking up a page"
        }
    },

    RoundWin = {
        info = {
            label = "Awards for winning the round"
        },

        Slender = {
			value = 500,
			label = "Slender win",
			tooltip = "Points awarded to every slender when they win the round"
        },

		Humens = {
			value = 1500,
			label = "Humens survived",
			tooltip = "Points awarded to every humens when they win the round"
		}
    }
}

function MODULE.GetPlayersForDrops( )
	local players = {}
	for k, v in pairs( player.GetAll( ) ) do
		if v:Alive() then
			table.insert( players, v )
		end
	end
	return players
end

Pointshop2.RegisterModule( MODULE )
Pointshop2.NotifyGamemodeModuleLoaded( "stopitslender", MODULE )