local stub = require("tests.stubs.smods")

describe("example joker", function()
  local joker

  before_each(function()
    stub.install()
    local logic = dofile("src/logic.lua")
    dofile("src/jokers.lua")(logic)
    joker = stub.registered.Joker.example
  end)

  it("is registered", function()
    assert.is_not_nil(joker)
  end)

  it("shows its mult per card", function()
    local card = stub.card_for(joker)
    assert.are.same({ vars = { 2 } }, joker.loc_vars(joker, {}, card))
  end)

  it("adds mult in the main joker context", function()
    local card = stub.card_for(joker)
    local result = joker.calculate(joker, card, { joker_main = true, full_hand = { {}, {}, {} } })
    assert.are.same({ mult = 6 }, result)
  end)

  it("does nothing in other contexts", function()
    local card = stub.card_for(joker)
    assert.is_nil(joker.calculate(joker, card, { before = true }))
  end)
end)
