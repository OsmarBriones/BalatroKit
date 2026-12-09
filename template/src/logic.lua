-- Pure rules for __MOD_NAME__: no access to SMODS, G or card objects,
-- so every function here is unit-tested with busted.

local logic = {}

--- Mult added by the example joker for a hand that contains `card_count` cards.
-- @param base number mult per card
-- @param card_count number cards played
-- @return number
function logic.example_mult(base, card_count)
  if card_count <= 0 then
    return 0
  end
  return base * card_count
end

return logic
