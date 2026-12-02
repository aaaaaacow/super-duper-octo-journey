-- Your own skybox (only you see it). Pick a preset or paste your own image ids; "Off" gives the sky back to the
-- menu's Visuals > World options and the map. Unloading the script does the same.
-- Custom: one id for every face, or six ids "bk dn ft lf rt up" separated by spaces / commas.
local PRESETS = {
	Galaxy = {bk=99468191699832,dn=121098906941255,ft=106290292308760,lf=102557334804626,rt=97361097874537,up=138727520721658},
	Space = {bk=155441936,dn=155441802,ft=155441818,lf=155441777,rt=155441874,up=155441905},
	Sunset = {bk=169210090,dn=169210108,ft=169210121,lf=169210133,rt=169210143,up=169210149},
	Night = {bk=6285719338,dn=6285721078,ft=6285722964,lf=6285724682,rt=6285726335,up=6285730635},
}
local NAMES = {'Off','Galaxy','Space','Sunset','Night','Custom'}
local pick = ui.new_combobox('Skybox', NAMES)
local ids = ui.new_textbox('Custom sky ids', '')
local stars = ui.new_slider('Stars', 0, 5000, 3000)
local celestial = ui.new_checkbox('Sun and moon');ui.set(celestial, true)
local spin = ui.new_slider('Rotate sky', 0, 359, 0)

local FACES = {'bk','dn','ft','lf','rt','up'}
local function customFaces()
	local list = {}
	for n in ui.get(ids):gmatch('%d+') do table.insert(list, tonumber(n)) end
	if #list == 1 then return {all=list[1]} end
	if #list == 6 then local t = {};for i,k in FACES do t[k] = list[i] end;return t end
	return nil -- not 1 or 6 ids yet
end

local retry = false
local function apply()
	local name = NAMES[ui.get(pick)]
	local faces = if name == 'Custom' then customFaces() else PRESETS[name]
	if not faces then client.reset_sky();return end
	local sky = table.clone(faces)
	sky.stars = ui.get(stars)
	sky.celestial = ui.get(celestial)
	sky.orientation = vector.new(0, ui.get(spin), 0)
	-- false = more than 4 new skies this second (dragging a slider): try again a moment later
	if not client.set_sky(sky) and not retry then
		retry = true
		client.delay_call(0.3, function() retry = false;apply() end)
	end
end
for _, c in {pick, ids, stars, celestial, spin} do ui.set_callback(c, apply) end
apply()
