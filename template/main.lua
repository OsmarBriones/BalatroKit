-- Entry point for __MOD_NAME__. Loads the mod's files and registers its objects.
-- Pure rules live in src/logic.lua; SMODS object definitions in src/*.lua.

local mod = SMODS.current_mod

local function load(path)
  local chunk, err = SMODS.load_file(path)
  if not chunk then
    sendErrorMessage("Failed to load " .. path .. ": " .. tostring(err), mod.id)
    return nil
  end
  return chunk()
end

local logic = load("src/logic.lua")
load("src/jokers.lua")(logic)
