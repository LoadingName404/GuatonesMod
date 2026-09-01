local MODULE = {}

MODULE.Name = "TTS Voice Slot"
MODULE.Author = "Server DLC"

-- Los items concretos (ver lua/kinv/items/pointshop/) se venden como items
-- estaticos normales, no necesitan blueprint/creator del panel de admin.
MODULE.Blueprints = {}
MODULE.SettingButtons = {}
MODULE.Settings = {
	Shared = {},
	Server = {},
}

Pointshop2.RegisterModule( MODULE )
