std = "luajit"
max_line_length = 120
-- SMODS callbacks have fixed signatures (self, card, context, info_queue).
ignore = { "212/self", "212/info_queue", "212/context", "212/card" }
exclude_files = { "external/**", ".paws/**", "dist/**" }
read_globals = {
  "G", "love", "Card", "Game", "UIBox", "DynaText",
  "localize", "create_slider", "pseudorandom", "pseudoseed", "ease_dollars", "card_eval_status_text",
  "sendDebugMessage", "sendInfoMessage", "sendWarnMessage", "sendErrorMessage",
}
-- A mod sets its own callbacks (calculate, config_tab, ...) on SMODS.current_mod; the rest of SMODS is read-only.
read_globals.SMODS = { other_fields = true, fields = { current_mod = { other_fields = true, read_only = false } } }
files["tests/**"] = { std = "+busted", globals = { "SMODS", "G", "sendDebugMessage", "sendInfoMessage", "sendErrorMessage" } }
