-- Return the text of a line that holds only a comment, for the comment
-- styles used in the labs: `; ...` (NASM), `// ...` and `/* ... */` (C and
-- linker scripts), and `# ...` (Makefiles).
local function comment_text(line)
  return line:match("^%s*;%s*(.-)%s*$")
    or line:match("^%s*#%s*(.-)%s*$")
    or line:match("^%s*//%s*(.-)%s*$")
    or line:match("^%s*/%*%s*(.-)%s*%*/%s*$")
end

local function check_snippet(block)
  local attrs = block.attributes
  local path = attrs.include
  if not path then
    return
  end

  local file, err = io.open(path, "r")
  if not file then
    error("check-snippets: " .. err)
  end

  local name = attrs.snippet
  if not name then
    file:close()
    return
  end

  local first, last
  local line_number = 0
  for line in file:lines() do
    line_number = line_number + 1
    local marker = comment_text(line)
    if not first and marker == "start snippet " .. name then
      first = line_number + 1
    elseif first and marker == "end snippet " .. name then
      last = line_number - 1
      break
    end
  end
  file:close()

  if not first or not last then
    local missing = first and "end" or "start"
    error(string.format(
      "check-snippets: %s: missing %s marker for snippet '%s'",
      path, missing, name
    ))
  end

  -- Pass the validated range to include-code-files so it doesn't look up
  -- the name again (its snippet matcher accepts prefix matches).
  attrs.snippet = nil
  attrs["start-line"] = tostring(first)
  attrs["end-line"] = tostring(last)
  return block
end

return { { CodeBlock = check_snippet } }
