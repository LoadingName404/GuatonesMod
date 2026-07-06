local MODULE = {}

MODULE.Name = "ActMod Integration"
MODULE.Author = "Server DLC"

-- Los items concretos (ver lua/kinv/items/pointshop/) se venden como items
-- estaticos normales, no necesitan blueprint/creator para esta prueba.
MODULE.Blueprints = {}
MODULE.SettingButtons = {}
MODULE.Settings = {
	Shared = {},
	Server = {},
}

Pointshop2.RegisterModule( MODULE )
