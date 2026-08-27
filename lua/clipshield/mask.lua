-- Substitution of Secrets for Placeholders.
--
-- Pure: text in, text out. No editor state, no I/O. Everything that can go
-- subtly wrong in this plugin goes wrong in here, so it lives on its own.

local M = {}

--- Every occurrence of every value, as {s, e, value} spans over `text`.
local function occurrences(text, values)
  local found = {}
  for _, value in ipairs(values) do
    if #value > 0 then
      local init = 1
      while true do
        local s, e = string.find(text, value, init, true)
        if not s then break end
        found[#found + 1] = { s = s, e = e, value = value }
        init = s + 1
      end
    end
  end
  return found
end

--- Longest span wins. A shorter entry that is a substring of a longer one must
--- never claim its half first, or the remainder of a real key ends up in the
--- clipboard in the clear.
local function claim(found)
  table.sort(found, function(a, b)
    local la, lb = a.e - a.s, b.e - b.s
    if la ~= lb then return la > lb end
    return a.s < b.s
  end)

  local kept = {}
  for _, span in ipairs(found) do
    local overlaps = false
    for _, taken in ipairs(kept) do
      if span.s <= taken.e and taken.s <= span.e then
        overlaps = true
        break
      end
    end
    if not overlaps then kept[#kept + 1] = span end
  end

  table.sort(kept, function(a, b) return a.s < b.s end)
  return kept
end

--- Replace every Match in `text` with its Placeholder.
--- Numbering runs from the start of `text`, so the first Secret a reader meets
--- is always `text1`, and the same Secret twice keeps the same number.
---@return string masked, integer count
function M.apply(text, values, placeholder)
  placeholder = placeholder or "text"

  local kept = claim(occurrences(text, values))
  if #kept == 0 then return text, 0 end

  local numbers, last_number = {}, 0
  local out, pos = {}, 1

  for _, span in ipairs(kept) do
    if not numbers[span.value] then
      last_number = last_number + 1
      numbers[span.value] = last_number
    end
    out[#out + 1] = text:sub(pos, span.s - 1)
    out[#out + 1] = placeholder .. numbers[span.value]
    pos = span.e + 1
  end
  out[#out + 1] = text:sub(pos)

  return table.concat(out), #kept
end

return M
