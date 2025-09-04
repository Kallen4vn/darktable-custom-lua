-- open_in_file_manager.lua
-- Apre la cartella del primo scatto selezionato nel file manager,
-- provando a selezionare il file quando supportato.

local dt = require "darktable"

local function has_cmd(cmd)
  local p = io.popen('command -v "'..cmd..'" >/dev/null 2>&1; echo $?')
  local rc = p:read("*n")
  p:close()
  return rc == 0
end

local function open_in_manager(filepath)
  local osname = dt.configuration.running_os
  local cmd

  if osname == "linux" then
    if has_cmd("dolphin") then
      cmd = string.format('dolphin --select "%s"', filepath)
    elseif has_cmd("nautilus") then
      cmd = string.format('nautilus --no-desktop --browser --select "%s"', filepath)
    elseif has_cmd("nemo") then
      cmd = string.format('nemo --no-desktop --browser --select "%s"', filepath)
    elseif has_cmd("thunar") then
      cmd = string.format('thunar --select "%s"', filepath)
    else
      -- fallback: apri solo la cartella (xdg-open non può selezionare il file)
      local folder = filepath:match("(.*/)")
      cmd = string.format('xdg-open "%s"', folder or ".")
    end
    dt.control.execute(cmd .. " &")

  elseif osname == "macos" then
    -- Finder: -R rivela/seleziona il file
    cmd = string.format('open -R "%s"', filepath)
    dt.control.execute(cmd)

  elseif osname == "windows" then
    -- Explorer: /select, seleziona il file
    -- Nota: serve path con backslash; darktable passa slash, ma Explorer accetta anche slash in genere
    cmd = string.format('explorer /select,"%s"', filepath)
    dt.control.execute(cmd)
  else
    dt.print("Sistema non supportato")
  end
end

local function act_open_selected()
  local sel = dt.gui.selection()
  if not sel or #sel == 0 then
    dt.print("Nessuna immagine selezionata")
    return
  end
  local img = sel[1]
  local filepath = img.path .. "/" .. img.filename
  open_in_manager(filepath)
end

-- Aggiunge un'azione richiamabile da scorciatoia
dt.register_event("shortcut", act_open_selected, "Apri cartella nel file manager (seleziona file)")

-- (opzionale) Aggiunge una voce nel menu "immagine" in alto
dt.register_event("post-import", function() end, "") -- no-op per evitare GC
dt.register_action("Apri nel file manager (seleziona file)", act_open_selected, "Apri la cartella dell'immagine selezionata nel file manager")

