-- Start paused and auto-resume after N seconds, building an initial delay on live streams.
-- mpv keeps downloading the stream while paused, so pausing N s delays playback by N s.
-- Inert unless mpv is launched with --script-opts=start-delay=N
local n = tonumber(mp.get_opt("start-delay"))
if n and n > 0 then
  mp.set_property_bool("pause", true)
  mp.register_event("file-loaded", function()
    mp.msg.info("Initial delay: " .. n .. " s")
    mp.add_timeout(n, function() mp.set_property_bool("pause", false) end)
  end)
end
