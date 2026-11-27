-- Transfer a Markdown fenced Div identifier to its Pandoc Table node.
-- Pandoc's LaTeX writer then emits the table label.
function Div(el)
  if not el.identifier:match("^tbl:") then return nil end
  for _, block in ipairs(el.content) do
    if block.t == "Table" then
      block.identifier = el.identifier
      return block
    end
  end
end
