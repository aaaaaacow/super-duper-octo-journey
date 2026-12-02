-- Custom sounds by Roblox audio id (hit / kill / spawn / bomb / round) and an optional custom sky.
-- Everything is local: only you hear the sounds and see the sky. Unloading the script restores the menu's sky.
-- Ids below are the menu's own hit sound pack; paste any audio id (123 or rbxassetid://123) into the boxes.
local enabled=ui.new_checkbox('Custom sounds');ui.set(enabled,true)
local volume=ui.new_slider('Sound volume %',0,300,100)
local hitId=ui.new_textbox('Hit sound id','106667529579941') -- skeet
local killId=ui.new_textbox('Kill sound id','79235516485132') -- fatality
local spawnId=ui.new_textbox('Spawn sound id','130751067014774') -- bell
local bombId=ui.new_textbox('Bomb planted sound id','82633109374433') -- beep
local roundId=ui.new_textbox('Round start sound id','79955184656178') -- chime
local skyOn=ui.new_checkbox('Galaxy sky')

-- a textbox holds text: digits or rbxassetid://digits, empty = no sound
local function play(box)
	if not ui.get(enabled) then return end
	local text=ui.get(box):match('^%s*(.-)%s*$')
	if text=='' then return end
	local id=tonumber(text) or text
	-- pcall: a bad id, or more than 8 sounds in one frame, must not stop the other callbacks
	local ok,err=pcall(client.play_sound,id,ui.get(volume)/100)
	if not ok then client.log('sound: '..tostring(err)) end
end

local me=entity.get_local_player
client.set_event_callback('player_hurt',function(e)
	if e.shooter~=me() then return end
	play(if e.killed then killId else hitId)
end)
client.set_event_callback('player_spawn',function(e) if e.slot==me() then play(spawnId) end end)
client.set_event_callback('bomb_planted',function() play(bombId) end)
client.set_event_callback('round_start',function() play(roundId) end)

-- the Galaxy faces of the menu's Skybox list, without its color tint; set_sky ignores repeats of the same sky
local GALAXY={bk=99468191699832,dn=121098906941255,ft=106290292308760,lf=102557334804626,rt=97361097874537,up=138727520721658,stars=5000}
local function sky() if ui.get(skyOn) then client.set_sky(GALAXY) else client.reset_sky() end end
ui.set_callback(skyOn,sky)
sky()
