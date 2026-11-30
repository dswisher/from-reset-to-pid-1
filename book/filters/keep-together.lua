-- Keep a `::: {.keep-together}` div on one page in the PDF. Other formats
-- render the contents unchanged.
function Div(div)
  if not div.classes:includes("keep-together") then
    return
  end
  if not quarto.doc.is_format("typst") then
    return div.content
  end

  local blocks = { pandoc.RawBlock("typst", "#block(breakable: false)[") }
  for _, block in ipairs(div.content) do
    table.insert(blocks, block)
  end
  table.insert(blocks, pandoc.RawBlock("typst", "]"))
  return blocks
end
