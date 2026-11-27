-- Display-only fallback for unmapped plain liur codes.
local M = {}
local kind = 'liur_uppercase_fallback'
function M.filter(input, env)
  local found = false
  for candidate in input:iter() do
    found = true
    yield(candidate)
  end
  local ctx = env.engine.context
  if found or ctx:get_option('ascii_mode') then return end
  local code = ctx.input
  if not code:match('^[a-z]+$') then return end
  local comp = ctx.composition
  if comp:empty() then return end
  local seg = comp:back()
  if seg.start ~= 0 or seg._end ~= #code then return end
  local candidate = Candidate(kind, 0, #code, '', '无匹配')
  candidate.preedit = code:upper()
  candidate.quality = -10000
  yield(candidate)
end
function M.processor(key, env)
  if env.replaying then return 2 end
  local ctx = env.engine.context
  local comp = ctx.composition
  if comp:empty() then return 2 end
  local seg = comp:back()
  local candidate = seg:get_selected_candidate()
  if not candidate or candidate.type ~= kind then return 2 end
  -- Restore the original no-candidate state before the standard processors
  -- see this key, so space, digits, Return and editing retain native behavior.
  seg.menu = Menu()
  env.replaying = true
  local handled = env.engine:process_key(key)
  env.replaying = false
  -- Modifier/navigation keys may not trigger a composition update.
  if ctx.input ~= '' then ctx:refresh_non_confirmed_composition() end
  return handled and 1 or 0
end
return M
