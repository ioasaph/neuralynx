term.clear()

term.setTextColour(colours.grey)
print(loadResource("resource/logo.txt", true))

term.setTextColour(colours.blue)
print("\nNeuralynx\n\n")

term.setTextColour(colours.lightBlue)

local core = require("Core.lua")
return core.start()
