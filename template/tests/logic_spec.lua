local logic = dofile("src/logic.lua")

describe("example_mult", function()
  it("adds the base mult for each card", function()
    assert.are.equal(10, logic.example_mult(2, 5))
  end)

  it("returns 0 for an empty hand", function()
    assert.are.equal(0, logic.example_mult(2, 0))
  end)
end)
