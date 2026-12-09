-- SMODS object definitions. Returns a function that receives the logic module.

return function(logic)
  SMODS.Atlas({
    key = "jokers",
    path = "jokers.png",
    px = 71,
    py = 95,
  })

  SMODS.Joker({
    key = "example",
    atlas = "jokers",
    pos = { x = 0, y = 0 },
    rarity = 1,
    cost = 4,
    blueprint_compat = true,
    config = { extra = { mult_per_card = 2 } },
    loc_vars = function(self, info_queue, card)
      return { vars = { card.ability.extra.mult_per_card } }
    end,
    calculate = function(self, card, context)
      if context.joker_main then
        return { mult = logic.example_mult(card.ability.extra.mult_per_card, #context.full_hand) }
      end
    end,
  })
end
