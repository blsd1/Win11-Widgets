-- Win11 Widgets for Rainmeter - Spotify
--	Author - ketamine
--	Reads what Spotify is playing from %TEMP%\Win11Widgets\media.txt (written by the MediaHelper
--	background program) and passes it to the widget's measures. Button presses are sent to the
--	helper through media.txt.cmd.

function Initialize()
	mediaFile = SKIN:ReplaceVariables('[%TEMP]') .. '\\Win11Widgets\\media.txt'
	cmdFile = mediaFile .. '.cmd'
	aliveFile = mediaFile .. '.alive'
	lastText = nil
	ticks = 0
	-- Heartbeat every ~10 s (keeps the helper running while the widget is loaded).
	heartbeatEvery = math.max(1, math.floor(10000 / (tonumber(SKIN:GetVariable('UpdateMs')) or 500)))
	-- Helper liveness: it rewrites media.txt with a fresh "updated=" time at least every 5 s.
	lastSeen = os.time()
	lastUpdate = os.time()
	lastRestart = os.time()
end

local function timeText(seconds)
	seconds = tonumber(seconds) or 0
	return string.format('%d:%02d', math.floor(seconds / 60), seconds % 60)
end

local function set(measure, option, value)
	SKIN:SetOption(measure, option, value)
	SKIN:Bang('!UpdateMeasure', measure)
end

function Update()
	-- On the first update and then every heartbeatEvery updates (works for any interval, including 1).
	if ticks % heartbeatEvery == 0 then
		SKIN:WriteTextFile(aliveFile, tostring(os.time()), 'UTF-8')
	end
	ticks = ticks + 1

	-- Restarts the helper if it stopped writing (e.g. it exited while the PC was asleep). A long gap since the
	-- last update means the PC was asleep: give the helper time to catch up first.
	local now = os.time()
	if now - lastUpdate > 5 then lastSeen = now end
	lastUpdate = now
	if now - lastSeen > 15 and now - lastRestart > 60 then
		lastRestart = now
		SKIN:Bang('!RunCommand:Run', 'MeasureMediaHelper')
	end

	local text = SKIN:ReadTextFile(mediaFile)
	if not text then return 'waiting' end
	local updated = tonumber(text:match('^updated=(%d+)'))
	if updated then lastSeen = math.max(lastSeen, updated) end
	-- Compared without the time, so the measures are only updated when something else changed.
	text = (text:gsub('^updated=%d*\n', ''))
	if text == lastText then return 'ok' end
	lastText = text

	local media = {}
	for key, value in text:gmatch('(%w+)=([^\n]*)') do media[key] = value end
	local running = media.status == 'playing' or media.status == 'paused'

	set('MeasurePlayer', 'Formula', running and '1' or '0')
	if running then
		local position, duration = tonumber(media.position) or 0, tonumber(media.duration) or 0
		set('MeasurePlaying', 'Formula', media.status == 'playing' and '1' or '0')
		set('MeasureTrack', 'String', media.title or '')
		set('MeasureArtist', 'String', media.artist or '')
		set('MeasurePosition', 'String', timeText(position))
		set('MeasureLength', 'String', timeText(duration))
		set('MeasureProgress', 'Formula', tostring(duration > 0 and position * 100 / duration or 0))
		set('MeasureCover', 'String', media.cover or '')
	end
	return media.status or 'none'
end

-- Called by the buttons: 'playpause', 'next' or 'previous'.
function Send(command)
	SKIN:WriteTextFile(cmdFile, command, 'UTF-8')
end
