extends "res://Expeditions.gd"

const View=preload("res://View.gd")
const LAYOUT=["Solo • teclado e mouse","Dupla • teclado + controle","Dupla • dois controles","Solo • controle"]
const TABS=["Construir","Forja","Cozinha","Energia","Loja","Mochila","Talentos","Básicos","Equipamentos","Fundição"]
var layout=0
var selected=0
var panels=[]
var pause_idx=0
var muted=false
var bright=1.0
var effects=true
var scale_px=2
var capture=false
var game_rng=1
var mouse_lock=false
func _ready():
	test="--test" in OS.get_cmdline_user_args()
	capture="--frames" in OS.get_cmdline_user_args()
	get_tree().auto_accept_quit=false
	for i in 8:
		samples.append(load("res://arte/s"+str(i)+".wav"))
		var a=AudioStreamPlayer.new();a.volume_db=-9;add_child(a);voices.append(a)
	music=AudioStreamPlayer.new()
	music.stream=load("res://arte/lume.ogg");music.stream.loop=true
	music.volume_db=-12;add_child(music)
	if DisplayServer.get_name()=="headless":vol=0
	elif not test:music.play()
	game_rng=randi_range(1000,999999)
	read_catalog()
	make_views()
	if test:call_deferred("tests")
func make_views():
	for v in panels:v.queue_free()
	panels=[]
	var n=1 if scene=="title" else alive
	for i in n:
		var v=View.new()
		v.g=self;v.idx=i;v.size=Vector2(1280.0/n,720);v.position=Vector2(v.size.x*i,0);v.clip_contents=true
		add_child(v);panels.append(v);v.setup()
func assign():
	var pads=Input.get_connected_joypads()
	if layout==0:devices=[-1]
	elif layout==1 and pads.size()>=1:devices=[-1,pads[0]]
	elif layout==2 and pads.size()>=2:devices=[pads[0],pads[1]]
	elif layout==3 and pads.size()>=1:devices=[pads[0]]
	else:return false
	return true
const Avatar=preload("res://Avatar.gd")
var screen="home"
var editing=false
var typing=""
var new_label=""
var difficulty=0
var job=1
var look=[]
var facing=0
func go(page,index=0):
	if panels:panels[0].hits.clear()
	screen=page;selected=index;editing=false;info=""
func to_title():
	if not save_game():return
	scene="title";travelers=[];go("home");make_views()
var closing=false
func close_game():
	if closing:return
	closing=true
	set_process(false);set_process_input(false)
	music.stop()
	for voice in voices:voice.stop()
	await get_tree().create_timer(.15).timeout
	get_tree().quit()
func _exit_tree():
	if music:music.stop()
	for voice in voices:voice.stop()
func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		if save_game():close_game()
		else:scene="play"
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and scene=="play" and not test:scene="pause";pause_idx=0
func page_count():
	match screen:
		"home":return 3
		"settings":return 5
		"controls","new_world":return 4
		"worlds":return catalog.worlds.size()+1
		"people":return catalog.people.size()+1
	return 10
func accept_person(uid):
	if uid<0:return
	if uid in travelers:info="Este personagem já foi escolhido por J1.";return
	travelers.append(uid)
	if travelers.size()==devices.size():
		play()
		if scene=="title":travelers.pop_back()
	else:go("people",catalog.people.size())
func finish_edit(ok):
	if ok and typing.strip_edges()!="":
		if screen=="new_world" and selected==2:game_rng=int(typing)
		else:new_label=typing.strip_edges()
	editing=false
func type_key(e):
	match e.keycode:
		KEY_ESCAPE:finish_edit(false)
		KEY_ENTER,KEY_KP_ENTER:finish_edit(true)
		KEY_BACKSPACE:typing=typing.left(maxi(0,typing.length()-1))
		_:
			var number=screen=="new_world" and selected==2
			if e.unicode>=32 and e.unicode<65535 and typing.length()<(6 if number else 16):
				if not number or e.unicode in range(48,58):typing+=String.chr(e.unicode)
func title_action(key):
	if editing:
		if key in ["use","back","pause"]:finish_edit(key=="use")
		return
	info=""
	if key in ["back","pause"]:
		match screen:
			"settings","controls":go("home")
			"worlds":go("controls",layout)
			"new_world":go("worlds",catalog.worlds.size())
			"people":
				if travelers:go("people",travelers.pop_back())
				else:go("worlds",slot)
			"editor":go("people",catalog.people.size())
		return
	if key in ["up","down"]:
		selected=posmod(selected+(-1 if key=="up" else 1),page_count());sound(7);return
	if key in ["next","prev","eat","home"] and screen=="editor":
		var around=[0,2,3,1]
		facing=around[posmod(around.find(facing)+(1 if key in ["next","home"] else -1),4)];return
	if key=="hit" and screen=="editor":
		for i in 7:look[i]=randi()%Avatar.OPTIONS[i].size()
		return
	if key not in ["left","right","use"]:return
	var d=-1 if key=="left" else 1
	var ok=key=="use"
	match screen:
		"home":
			if not ok:return
			match selected:
				0:go("controls",layout)
				1:go("settings")
				2:close_game()
		"settings":
			if selected==4:go("home",1)
			else:pause_idx=selected+1;pause_action("use")
		"controls":
			if not ok:return
			layout=selected
			if not test and not assign():info="Conecte os controles necessários para este modo.";return
			travelers=[];go("worlds",mini(slot,catalog.worlds.size()))
		"worlds":
			if not ok:return
			if selected==catalog.worlds.size():
				game_rng=randi_range(1000,999999);difficulty=0;new_label="Enseada "+str(selected+1);go("new_world")
			else:slot=selected;go("people")
		"new_world":
			match selected:
				0:
					if ok:typing=new_label;editing=true
				1:difficulty=posmod(difficulty+d,4)
				2:
					if ok:typing=str(game_rng);editing=true
					else:game_rng=posmod(game_rng+d,1000000)
				3:
					if not ok:return
					var id=create_world(new_label,difficulty,game_rng)
					if id>=0:slot=id;go("people")
		"people":
			if not ok:return
			if selected==catalog.people.size():
				job=1 if not travelers else 7
				look=Avatar.default_style(travelers.size());facing=0
				new_label="Viajante "+str(selected+1);go("editor")
			else:accept_person(selected)
		"editor":
			if selected<7:look[selected]=posmod(look[selected]+d,Avatar.OPTIONS[selected].size())
			elif selected==7:job=posmod(job+d,CLASSES.size())
			elif selected==8 and ok:typing=new_label;editing=true
			elif selected==9 and ok:accept_person(create_person(new_label,job,look))
func sections(tab):
	if tab in [5,7,8]:return [5,7,8]
	if tab in [0,3]:return [0,3]
	return [tab]
func pointer(m,click):
	if not panels or (scene!="title" and (scene!="play" or devices[0]!=-1 or party[0].menu!=1)):return
	if editing and not click:return
	if editing:finish_edit(true)
	for h in panels[0].hits:
		if not h[0].has_point(m):continue
		if scene=="title":
			if h[1]>=0:selected=h[1]
			if click:title_action(h[2])
		else:
			var p=party[0]
			if h[1]==-1:
				if click:p.menu=0
			elif h[1]==-2:
				if click:p.slot=h[2]
			elif h[1]==-3:
				if click:menu_input(p,h[2])
			elif h[1] in sections(p.tab):
				if h[2]<0:
					if click:p.tab=h[1];p.row=0
				elif h[1]==p.tab or p.tab in [5,7,8]:
					p.tab=h[1];p.row=h[2]
					if click and p.row<menu_list(p).size():menu_input(p,"use")
		return
func pause_action(key):
	if key in ["pause","back"]:
		if not disconnected or assign():scene="play";disconnected=false
	elif key in ["up","down"]:pause_idx=posmod(pause_idx+(-1 if key=="up" else 1),7)
	elif key in ["use","left","right"]:
		match pause_idx:
			0:pause_action("back")
			1:bright=.75 if bright>1.25 else bright+.25
			2:muted=not muted;AudioServer.set_bus_mute(0,muted)
			3:scale_px=3 if scale_px==2 else 2
			4:effects=not effects
			5:
				if key=="use" and save_game():note(party[0],"Mundo salvo");pause_action("back")
			6:
				if key=="use":to_title()
func backpack(p):
	var a=[""]
	for k in ["pick","sword","bow","staff"]:
		if owned(p,k):a.append(k)
	return a+p.inv.keys()
func menu_list(p):
	match p.menu:
		1:
			if p.tab==5:return backpack(p)
			if p.tab==6:return SKILLS
			if p.tab==8:return EQUIP
			return recipes(p,p.tab)
		4:return linked.map(func(i):return LAND[i])
		5:return (p.inv if p.tab==0 else boxes.get(p.stash,{})).keys()
	return []
func menu_input(p,key):
	if key in ["bag","menu","talents"]:
		var t=6 if key=="talents" else 5
		if p.menu==1 and t in sections(p.tab):p.menu=0
		else:p.menu=1;p.tab=t;p.row=0;p.nt=0;p.station=null
		return
	if key in ["back","map","pause","help"]:p.menu=0;return
	if p.menu==1:
		if p.tab in STATIONS and not station_ok(p):p.menu=0;return
		if key in ["pageup","pagedown"] and p.tab in [5,7,8]:
			p.tab=5
			p.row=clampi(p.get("first_item",0)+(-10 if key=="pageup" else 30),0,backpack(p).size()-1)
			return
		if key in ["prev","next","eat","home"]:
			var tabs=sections(p.tab)
			if tabs.size()>1:p.tab=tabs[posmod(tabs.find(p.tab)+(-1 if key in ["prev","eat"] else 1),tabs.size())];p.row=0
			return
		if key in ["up","down","left","right"]:
			var n=menu_list(p).size()
			var cols={5:10,7:3,8:2,6:2,2:1,9:n}.get(p.tab,4)
			if n:
				var step={"up":-cols,"down":cols,"left":-1,"right":1}[key]
				if cols==n and key in ["up","down"]:p.row=posmod(p.row+(-1 if key=="up" else 1),n)
				elif key=="up" and p.row<cols:p.row=mini(n-1,p.row+cols*((n-1)/cols))
				elif key=="down" and p.row+cols>=n:p.row=mini(p.row+cols,n-1) if p.row/cols<(n-1)/cols else p.row%cols
				else:p.row=posmod(p.row+step,n)
				sound(7)
			return
	if p.menu==6:
		if key=="use":fulfill(p)
		return
	if p.menu==2:
		if key=="use":p.mark=tile(p.x) if p.mark==null else null
		if key in ["prev","next","eat","home"]:
			p.zoom=posmod(p.zoom+(-1 if key in ["prev","eat"] else 1),3);p.offset=Vector2i.ZERO
		if key in ["up","down","left","right"]:p.offset+=D[["right","down","left","up"].find(key)]*[20,160,640][p.zoom]
		p.offset=(p.offset+tile(p.x)).clampi(0,N-1)-tile(p.x)
		return
	if key in ["prev","next","left","right"] and p.menu==5:
		p.tab=posmod(p.tab+(-1 if key in ["prev","left"] else 1),2);p.row=0;return
	var a=menu_list(p)
	if not a:return
	p.row=clampi(p.row,0,a.size()-1)
	if key in ["up","down"]:p.row=posmod(p.row+(-1 if key=="up" else 1),a.size());sound(7)
	if key!="use":return
	var item=a[p.row]
	match p.menu:
		1:
			if p.tab==5:
				if item=="":p.bar[p.slot]="";p.menu=0
				elif item in ["food","meat","shroom","milk","salad","ration"]:eat(p,item)
				elif item in BUILD or item in HANDHELD:
					equip(p,item);p.menu=0
				elif item in EQUIP:toggle_piece(p,item)
				else:note(p,"Material de fabricação")
			elif p.tab==8:toggle_piece(p,item)
			elif p.tab==6:
				if level(p,p.row)/5>p.tal[p.row]:p.tal[p.row]+=1;sound(3)
				else:note(p,"Ganhe 1 ponto a cada 5 níveis")
			else:craft(p,item)
		4:
			p.x=pos(center(linked[p.row])+Vector2i(1,2));p.ifr=3;p.menu=0;p.act={};p.swing=0;discover(p);sound(3)
		5:
			var box=boxes.get(p.stash,{})
			if not boxes.has(p.stash):p.menu=0;return
			if p.tab==0:
				if item=="boat" and cell(tile(p.x))=="sea":note(p,"Desembarque em terra firme");return
				add(p,item,-1);clean_bar(p);box[item]=box.get(item,0)+1
			else:
				add(p,item);box[item]-=1
				if box[item]==0:box.erase(item)
			sound(7)
func command(device,key):
	if scene=="title":title_action(key);return
	var i=devices.find(device)
	if i<0 and not (device==-1 and (scene=="pause" or key=="pause")):return
	if scene=="pause":pause_action(key);return
	if scene=="end":scene="play";return
	if i<0:scene="pause";pause_idx=0;return
	var p=party[i]
	if p.menu:menu_input(p,key);return
	match key:
		"pause":scene="pause";pause_idx=0
		"menu","bag","talents":p.menu=1;p.tab=6 if key=="talents" else 5;p.row=0;p.station=null;p.nt=0
		"map":p.menu=2;p.offset=Vector2i.ZERO
		"help":p.menu=3
		"prev","next":p.slot=posmod(p.slot+(-1 if key=="prev" else 1),10)
		"use":interact(p)
		"eat":eat(p)
		"home":recall(p)
		"back":
			if p.dash<=0:
				p.ifr=.31;p.dash=1.23;p.sprint=p.face;sound(4);burst(p.x,"bceafa")
		"light":
			if quantity(p,"torch"):equip(p,"torch")
			else:note(p,"Faça 4 tochas com 1 madeira")
		"hit":
			if p.cd<=0 and not p.guard:action(p)
func click_menu(p,m):
	if p.menu==1:pointer(m,true);return
	var x=panels[0].size.x*.5-286
	if m.x<x or m.x>x+572 or m.y<37 or m.y>650:return
	if m.y<90 and m.x>x+407:menu_input(p,"back");return
	if p.menu in [2,6]:menu_input(p,"use");return
	if p.menu==3:return
	if m.y>=96 and m.y<=129 and p.menu==5:
		var n=2
		p.tab=clampi(int((m.x-x-21)*n/530),0,n-1);p.row=0
	elif m.y>=138 and m.y<538:
		var ar=menu_list(p)
		var j=clampi(p.row-5,0,maxi(0,ar.size()-10))+int((m.y-138)/40)
		if j<ar.size():p.row=j;menu_input(p,"use")
func _input(e):
	if e is InputEventMouseMotion:pointer(e.position,false);return
	if editing and e is InputEventKey and e.pressed:type_key(e);return
	if e is InputEventMouseButton and e.button_index==1 and not e.pressed:mouse_lock=false
	var dev=-1
	var key=""
	if e is InputEventJoypadButton and e.pressed:
		dev=e.device
		key={JOY_BUTTON_A:"use",JOY_BUTTON_B:"back",JOY_BUTTON_X:"hit",JOY_BUTTON_Y:"menu",JOY_BUTTON_START:"pause",JOY_BUTTON_BACK:"map",JOY_BUTTON_LEFT_SHOULDER:"prev",JOY_BUTTON_RIGHT_SHOULDER:"next",JOY_BUTTON_DPAD_UP:"up",JOY_BUTTON_DPAD_DOWN:"down",JOY_BUTTON_DPAD_LEFT:"left",JOY_BUTTON_DPAD_RIGHT:"right",JOY_BUTTON_RIGHT_STICK:"help",JOY_BUTTON_LEFT_STICK:"talents"}.get(e.button_index,"")
		if scene=="play" and dev in devices and party[devices.find(dev)].menu==0:
			key={"up":"eat","down":"home","left":"prev","right":"next"}.get(key,key)
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_F11:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if DisplayServer.window_get_mode()!=DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_WINDOWED);return
		if e.keycode>=KEY_0 and e.keycode<=KEY_9 and scene=="play" and devices[0]==-1 and not party[0].menu:
			party[0].slot=posmod(e.keycode-KEY_1,10);return
		key={KEY_E:"use",KEY_ENTER:"use",KEY_SPACE:"back",KEY_ESCAPE:"pause",KEY_Q:"eat",KEY_R:"home",KEY_I:"bag",KEY_TAB:"menu",KEY_C:"talents",KEY_X:"hit" if scene=="title" else "",KEY_M:"map",KEY_H:"help",KEY_F:"light",KEY_LEFT:"left",KEY_RIGHT:"right",KEY_UP:"up",KEY_DOWN:"down",KEY_A:"left",KEY_D:"right",KEY_W:"up",KEY_S:"down"}.get(e.keycode,"")
	elif e is InputEventMouseButton and e.pressed:
		if scene=="pause" and e.button_index==1:
			mouse_lock=true
			var m=e.position
			for panel in panels:
				var loc=m-panel.position
				if absf(loc.x-panel.size.x*.5)<195 and loc.y>=207 and loc.y<529:
					pause_idx=int((loc.y-207)/46);pause_action("use");return
			return
		if scene=="title":
			if e.button_index==1:mouse_lock=true;pointer(e.position,true);return
			key={2:"back",4:"up",5:"down"}.get(e.button_index,"")
		elif scene=="play" and devices[0]==-1:
			if party[0].menu:
				if e.button_index==1:mouse_lock=true;click_menu(party[0],e.position);return
				key={2:"back",4:"up",5:"down"}.get(e.button_index,"")
				if party[0].menu==1 and party[0].tab==9 and e.button_index in [4,5]:key="left" if e.button_index==4 else "right"
			else:
				aim_player(party[0],-1,Vector2.ZERO)
				key={1:"hit",2:"use",4:"prev",5:"next"}.get(e.button_index,"")
	if key!="":command(dev,key)
func stick(dev,n):
	var v=Vector2(Input.get_joy_axis(dev,n),Input.get_joy_axis(dev,n+1))
	if v.length()<.24:return Vector2.ZERO
	return v.limit_length()
func aim_player(p,dev,v):
	var a=Vector2.ZERO
	if dev<0:
		a=(get_viewport().get_mouse_position()-panels[0].size*.5)/panels[0].zoom()
		if a.length()>1:p.aim=a.normalized()
		p.target=tile(p.x+a.limit_length(32))
		var first=tile(p.x+p.aim*15)
		if a.length()>19 and p.bar[p.slot] in ["pick",""] and cell(first) in ["stone","ore","tree","wall"]:p.target=first
	else:
		a=stick(dev,2)
		if a!=Vector2.ZERO:p.aim=a.normalized()
		elif v!=Vector2.ZERO:p.aim=v.normalized()
		elif p.bar[p.slot] in ["sword","staff","bow","scepter","grenade","bomb"]:
			var best=158
			for e in enemies:
				if open(e.k) and e.x.distance_to(p.x)<best and tile(e.x) in mist.get(p.id,{}):
					best=e.x.distance_to(p.x);p.aim=p.x.direction_to(e.x)
		p.target=tile(p.x+p.aim*17)
func _process(dt):
	clock+=dt
	for v in panels:v.refresh()
	if scene!="play" or test:return
	play_tick(dt)
func play_tick(dt):
	dt=minf(.05,dt)
	for i in alive:
		var dev=devices[i]
		if not test and dev>=0 and dev not in Input.get_connected_joypads():
			scene="pause";disconnected=true;pause_idx=0;return
		var p=party[i]
		var v=Vector2.ZERO
		if p.menu==1 and p.tab in STATIONS and not station_ok(p):p.menu=0;note(p,"Estação fora de alcance")
		p.guard=not p.menu and not p.act and active(p,"shield") and (Input.is_key_pressed(KEY_SHIFT) if dev<0 else Input.get_joy_axis(dev,JOY_AXIS_TRIGGER_LEFT)>.4)
		if not p.menu:
			if dev<0:v=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
			else:v=stick(dev,0)
			aim_player(p,dev,v)
			if not p.guard and p.cd<=0 and ((dev<0 and not mouse_lock and Input.is_mouse_button_pressed(1)) or (dev>=0 and (Input.is_joy_button_pressed(dev,JOY_BUTTON_X) or Input.get_joy_axis(dev,JOY_AXIS_TRIGGER_RIGHT)>.45))):action(p)
		if alive!=1 or not p.menu:update_player(p,dt,v)
	if alive==1 and party[0].menu:party[0].nt-=dt;return
	simulate(dt)
	if victory and not shown:shown=true;scene="end";save_game()
	if tick-save_time>29:save_game()
func frame(tag):
	for v in panels:v.refresh()
	await get_tree().process_frame
	await get_tree().process_frame
	if capture:
		var file_out=FileAccess.open("user://"+tag+".json",FileAccess.WRITE)
		var a=[]
		for v in panels:a.append(v.records)
		file_out.store_string(JSON.stringify(a))
		print(tag," ",a[0].size()," ",file_out.get_path_absolute())
func press(id,button):
	var e=InputEventJoypadButton.new();e.device=id;e.button_index=button;e.pressed=true;_input(e)
func check(condition,msg):
	if not condition:
		printerr("FAIL ",msg);get_tree().quit(1);assert(condition)
	else:print("OK ",msg)
func axis_input(id,axis,val):
	var e=InputEventJoypadMotion.new();e.device=id;e.axis=axis;e.axis_value=val
	Input.parse_input_event(e);Input.flush_buffered_events()
func make_item(p,key,tab=0):
	var old=p.x;var target=p.target
	if key in BASICS:tab=7
	if key.begins_with("bar"):tab=9
	if tab==7:p.menu=1;p.tab=7
	else:
		var pt=grid.find_key(STATIONS[tab])
		check(pt!=null,"estação presente para "+key)
		p.x=pos(pt+Vector2i.DOWN);p.target=pt;interact(p)
		check(p.menu==1 and station_ok(p) and p.tab==tab,"estação correta para "+key)
	for re in recipes(p,tab):
		if re[0]==key:craft(p,re);p.menu=0;p.x=old;p.target=target;return
	check(false,"receita ausente "+key)
func finish_action(p):
	p.cd=0;action(p);update_player(p,.22,Vector2.ZERO);update_player(p,.55,Vector2.ZERO)
func cleanup_test():
	if not test:return
	for path in DirAccess.get_files_at("user://"):
		if path.begins_with("CheckLume12_"):DirAccess.remove_absolute("user://"+path)
func qa_click(x,y):
	var ev=InputEventMouseButton.new();ev.position=Vector2(x,y);ev.button_index=1;ev.pressed=true;_input(ev)
	ev.pressed=false;_input(ev)
func tests():
	cleanup_test();catalog={"format":12,"people":[],"worlds":[]}
	if "--coast" in OS.get_cmdline_user_args():await coast_test();return
	devices=[-1];await frame("inicio12")
	qa_click(216,380);check(screen=="controls","clique em Jogar")
	title_action("use");title_action("use")
	check(screen=="new_world","mundo antes do perfil")
	game_rng=27473;new_label="Baía de Cristal";selected=3;await frame("mundo12");title_action("use")
	check(screen=="people" and catalog.worlds.size()==1,"criação do mundo")
	title_action("use");look=[0,1,1,1,0,1,3];job=3;new_label="Marina";selected=7
	avatar_checks()
	await frame("criar12")
	qa_click(475,186);check(look[0]==1,"alterar corpo pelo mouse");qa_click(475,186)
	var down=InputEventKey.new();down.keycode=KEY_BACKSPACE;down.pressed=true
	qa_click(201,565);_input(down);down.keycode=KEY_A;down.unicode=97;_input(down);title_action("use")
	check(new_label=="Marina" and not editing,"edição do nome com teclado")
	selected=9;title_action("use")
	check(scene=="play" and party.size()==1 and party[0].label=="Marina","viajante solo")
	var solo=party[0]
	check("bench" not in grid.values(),"sem bancada inicial")
	add(solo,"log",4);command(-1,"bag");command(-1,"home")
	check(solo.tab==7,"mochila para fabricação básica")
	await frame("basicos12");qa_click(252,250);check(quantity(solo,"bench")==1 and not quantity(solo,"log"),"bancada custa quatro madeiras")
	command(-1,"back");solo.target=HOME+Vector2i(-2,2);finish_action(solo)
	check(cell(solo.target)=="bench","instalar bancada")
	command(-1,"use");check(solo.tab==0 and station_ok(solo),"interagir com bancada")
	command(-1,"next");check(solo.tab==3 and station_ok(solo),"energia na segunda aba")
	command(-1,"next");check(solo.tab==0,"bancada com somente duas abas")
	add(solo,"log",24);add(solo,"rock",12);add(solo,"seed",3);add(solo,"food",4)
	await frame("bancada12")
	qa_click(733,167);check(solo.tab==3,"clique na aba Energia")
	await frame("energia12")
	qa_click(892,168);check(solo.menu==0,"fechar bancada pelo mouse")
	solo.tab=3;solo.menu=1;solo.station=null
	add(solo,"bar0",2);craft(solo,recipes(solo,3)[1]);check(not quantity(solo,"wire"),"sem fabricação remota")
	add(solo,"ore0",2)
	for tab in [1,2,9,4]:
		grid[solo.target]=STATIONS[tab];interact(solo)
		check(solo.tab==tab and station_ok(solo),"uso de "+STATIONS[tab])
		await frame(STATIONS[tab]+"12")
		if tab==9:
			qa_click(632,448);check(quantity(solo,"bar0")==3,"fundir por clique")
		if tab==2:
			qa_click(772,464);check(quantity(solo,"salad")==1,"cozinhar por clique")
		command(-1,"next");check(solo.tab==tab,"sem troca remota "+str(tab))
		command(-1,"back")
	grid[solo.target]="bench"
	for k in ["lamp","shield","ring","pick","torch","bridge","sword","can","hoe","rod","bow","chest"]:
		if k in solo.gear:solo.gear[k]=1
		else:add(solo,k,4 if k in ["torch","bridge"] else 1)
		if not k in EQUIP:equip(solo,k)
	solo.gear.armor=1;solo.buff=45;solo.slow=3;solo.xp[4]=35;solo.recent=4
	solo.nt=0;solo.ifr=0;solo.slot=2;solo.target=HOME+Vector2i(0,3);discover(solo,true)
	await frame("hud12")
	command(-1,"menu");command(-1,"prev");solo.row=2
	menu_input(solo,"use");check(not active(solo,"lamp"),"desequipar lanterna")
	menu_input(solo,"use");check(active(solo,"lamp"),"equipar lanterna")
	solo.nt=0;command(-1,"prev");await frame("bolsa12")
	qa_click(857,262);check(not active(solo,"lamp"),"alternar acessório pelo mouse")
	qa_click(857,262);check(active(solo,"lamp"),"reativar pelo mouse")
	var snap=solo.inv.duplicate()
	for kind in BUILD+HANDHELD+EQUIP+["fish0","ore1","rock","ore2","bar4","bar3"]:add(solo,kind)
	solo.tab=5;solo.row=0;await frame("grande12");qa_click(909,621);await frame("itens12")
	check(solo.first_item>0 and solo.row>=30,"itens após a terceira linha")
	solo.inv=snap;solo.first_item=0
	var event=InputEventKey.new();event.keycode=KEY_C;event.pressed=true;_input(event)
	check(solo.tab==6 and solo.menu==1,"tecla C abre talentos")
	solo.row=4;command(-1,"use");await frame("talentos12");_input(event)
	check(solo.tal[4]==1 and not solo.menu,"investir ponto de talento")
	solo.x=pos(HOME+Vector2i(2,3));solo.quests=7
	to_title();read_catalog();go("worlds",1);title_action("use");game_rng=35130;selected=3;title_action("use")
	await frame("pessoas12")
	title_action("use")
	check(worldseed==35130 and party[0].look==solo.look and party[0].tal[4]==1 and active(party[0],"lamp") and quantity(party[0],"log")==24,"perfil persistente em outro mundo")
	check(party[0].x!=solo.x and party[0].quests==0 and "bench" not in grid.values(),"mapas e missões independentes")
	add(party[0],"log",5);to_title();read_catalog();go("worlds",0);await frame("mundos12")
	title_action("use");title_action("use")
	check(party[0].x==solo.x and party[0].quests==7 and quantity(party[0],"log")==29,"retorno ao mapa preserva visita e progresso global")
	var legacy={"party":party,"version":2}
	for k in WORLD_KEYS:legacy[k]=get(k)
	var src=base_path()+"legacy1.sav"
	var f=FileAccess.open(src,FileAccess.WRITE);f.store_var(legacy);f.close()
	to_title();import_legacy(base_path()+"legacy")
	check(catalog.worlds.size()==3 and FileAccess.file_exists(src),"migração mantém arquivo original")
	slot=2;travelers=[1];play();check(party[0].x==solo.x and party[0].quests==7,"leitura da migração")
	to_title();devices=[-1,5];slot=create_world("Enseada",0,27473);go("people",2)
	title_action("use");selected=9;title_action("use")
	selected=2;title_action("use");check(travelers==[2] and screen=="people","mesmo perfil não ocupa os dois controles")
	selected=3;title_action("use");selected=9;title_action("use")
	check(scene=="play" and alive==2,"dupla com dois perfis")
	party[1].quests=5;add(party[1],"log",12);save_game()
	devices=[-1];travelers=[2];play()
	check(alive==1 and party[0].quests==0,"retorno em solo ao mesmo mundo")
	devices=[-1,5];travelers=[2,3];play()
	check(party[1].quests==5 and quantity(party[1],"log")==12,"progresso de J2 após sessão solo")
	var extra=HOME+Vector2i(-1,3)
	grid[extra]="bench";party[0].target=extra;interact(party[0]);press(5,JOY_BUTTON_Y)
	await frame("dupla12")
	grid[extra]="";command(-1,"next")
	check(party[0].menu==0 and party[1].menu==1,"remover estação fecha só o painel vinculado")
	press(5,JOY_BUTTON_B)
	var starts=[{"lamp":1,"ration":3},{"ration":3},{"ration":3},{"pot":1,"shroom":8},{"hoe":1,"can":1},{"rod":1,"ration":3},{"ration":3},{"ration":3},{"scepter":1,"tome":1},{"bomb":10,"grenade":10},{}]
	for j in 11:
		var u=player(0,j)
		check(u.inv==starts[j] and u.gear.pick==(1 if j==1 else -1) and u.gear.sword==(1 if j==2 else -1) and u.gear.bow==(0 if j==6 else -1) and u.gear.staff==(0 if j==7 else -1),"kit "+CLASSES[j])
	devices=[-1,5]
	var a=party[0];var b=party[1]
	await frame("nova")
	check(seen.size()<300 and linked==[0] and known.is_empty() and not seen.has(bosses[0]),"névoa no início")
	command(-1,"menu");press(5,JOY_BUTTON_RIGHT_SHOULDER)
	check(a.menu==1 and b.menu==0 and b.slot==1 and a.slot==0,"barra e menus independentes")
	var last=b.x
	update_player(b,.05,Vector2.RIGHT)
	check(last!=b.x,"movimento independente")
	press(5,JOY_BUTTON_BACK);await frame("menus11")
	command(-1,"back");press(5,JOY_BUTTON_B)
	devices=[7,3]
	press(7,JOY_BUTTON_Y);press(3,JOY_BUTTON_LEFT_SHOULDER);press(5,JOY_BUTTON_Y)
	check(a.menu==1 and b.menu==0 and b.slot==0,"dois dispositivos isolados")
	press(7,JOY_BUTTON_B)
	var before=a.x
	last=b.x
	axis_input(3,JOY_AXIS_LEFT_X,.9);axis_input(7,JOY_AXIS_RIGHT_Y,-.9)
	play_tick(.04)
	check(a.x==before and b.x.x>last.x and a.aim.y<-.5,"eixos simultâneos")
	axis_input(3,JOY_AXIS_LEFT_X,0);axis_input(7,JOY_AXIS_RIGHT_Y,0)
	devices=[-1,3]
	var ev=InputEventKey.new();ev.keycode=KEY_A;ev.pressed=true
	Input.parse_input_event(ev);Input.flush_buffered_events();last=b.x
	play_tick(.04)
	check(a.x.x<before.x and b.x==last,"teclado isolado")
	ev=ev.duplicate();ev.pressed=false;Input.parse_input_event(ev);Input.flush_buffered_events()
	for k in [5,6,7,8]:
		a.menu=1;a.tab=k;await frame("painel12"+str(k))
	a.menu=0
	press(3,JOY_BUTTON_LEFT_STICK);check(b.menu==1 and b.tab==6 and not a.menu,"L3 individual")
	press(3,JOY_BUTTON_B)
	for k in 9:check(zone(bosses[k])==k and abs(near(HOME,bosses[k])-RADII[k])<1,"distância "+str(k))
	var original=bosses.duplicate()
	var probe=HOME+Vector2i(678,-139)
	var t=cell(probe)
	for i in 115:cell(Vector2i(3201,i*32+3))
	check(patches.size()<=96 and t==cell(probe),"regeneração após descarte de chunks")
	for s in [0,13,43,901,7081,782937,999999,27473]:
		worldseed=s;generate()
		var valid=true
		for k in 9:
			if zone(bosses[k])!=k or zone(ruins[k])!=k or zone(center(k))!=k:valid=false
		check(valid,"posições garantidas na semente "+str(s))
	check(original==bosses,"semente determinística")
	a=player(0,10);party[0]=a
	a.target=HOME+Vector2i(-3,1);a.aim=Vector2.LEFT
	action(a);update_player(a,.09,Vector2.ZERO)
	check(not quantity(a,"log"),"sem coleta durante antecipação")
	update_player(a,.12,Vector2.ZERO)
	check(quantity(a,"log")==4,"madeira à mão no contato")
	update_player(a,.3,Vector2.ZERO)
	make_item(a,"pick");check(a.gear.pick==0 and a.bar[a.slot]=="pick","picareta fabricada")
	make_item(a,"torch");check(quantity(a,"torch")==4 and lit(a),"tochas fabricadas")
	var q=HOME+Vector2i(0,-6)
	a.x=pos(q+Vector2i.DOWN);a.target=q;a.aim=Vector2.UP;equip(a,"pick")
	for j in 3:finish_action(a)
	check(quantity(a,"ore0")==2 and cell(q)=="","mineração com picareta básica")
	for x in [-2,2]:
		a.x=pos(q+Vector2i(x,1));a.target=q+Vector2i(x,1)
		a.x=pos(a.target+Vector2i.DOWN)
		for j in 3:finish_action(a)
	check(quantity(a,"rock")>=6,"recursos para fornalha")
	add(a,"log",4);make_item(a,"bench");a.target=HOME+Vector2i(1,-2);a.x=pos(HOME+Vector2i(1,-1));finish_action(a)
	check(cell(a.target)=="bench","primeira bancada instalada")
	make_item(a,"oven");a.target=HOME+Vector2i(2,-2);finish_action(a)
	make_item(a,"bar0",1)
	check(quantity(a,"bar0")==1,"fundição construída e utilizada")
	recall(a)
	for d in [Vector2i(-3,0),Vector2i(-2,0)]:grid[HOME+d]="tree";a.target=HOME+d;a.x=pos(a.target+Vector2i.DOWN);finish_action(a)
	make_item(a,"bench");a.target=HOME+Vector2i(-2,1);a.x=pos(HOME+Vector2i(-2,2));finish_action(a)
	make_item(a,"chest");a.target=HOME+Vector2i(-3,2);finish_action(a);interact(a)
	check(a.menu==5,"baú construído")
	var key=a.inv.keys()[0];menu_input(a,"use");check(boxes[a.stash].has(key),"depósito")
	menu_input(a,"right");menu_input(a,"use");a.menu=0
	add(a,"log",25);add(a,"rock",10);add(a,"seed",4)
	var soil=HOME+Vector2i(-1,3)
	make_item(a,"hoe");a.target=soil;finish_action(a);equip(a,"seed");finish_action(a)
	make_item(a,"can");finish_action(a)
	for j in 30:electrics()
	check(cell(soil)=="crop" and a.water==9,"enxada, plantio e irrigação");interact(a)
	make_item(a,"rod");a.x=pos(HOME+Vector2i(-5,1));a.target=HOME+Vector2i(-6,1);interact(a);a.fish=-.5;interact(a)
	check(quantity(a,"fish0")>0,"pesca")
	var h=a.stash
	for j in 3:
		var obj=["generator","wire","drill"][j];var pt=h+Vector2i(j-1,1)
		grid[pt]="";a.x=pos(pt+Vector2i.UP);add(a,obj);build(a,pt,obj)
	tick=12;electrics()
	check(boxes[h].get("ore0",0)==1,"rede e depósito automático")
	tick=int(elapsed)
	for j in 4:
		a.target=ruins[0]+D[(j+3)%4]*2;a.x=pos(ruins[0]+D[(j+3)%4]);interact(a)
	check(solved.get(0,0)==4,"runas")
	var darkspot=HOME+Vector2i(-80,0)
	clear_area(darkspot,11)
	a.x=pos(darkspot);equip(a,"pick");discover(a,true)
	check(mist[0].size()<40 and not seen.has(darkspot+Vector2i(7,0)),"alcance sem tocha")
	equip(a,"torch");discover(a)
	check(mist[0].size()>200 and seen.has(darkspot+Vector2i(7,0)),"alcance da tocha empunhada")
	grid[darkspot+Vector2i(2,0)]="stone";discover(a,true)
	check(not mist[0].has(darkspot+Vector2i(3,0)),"oclusão da parede")
	a.target=darkspot+Vector2i(0,1);finish_action(a);equip(a,"pick");discover(a)
	check(mist[0].size()>140,"tocha colocada permanece acesa")
	a.x=pos(center(1)+Vector2i.DOWN);discover(a)
	check(linked==[0,1],"descoberta presencial do portal")
	a.menu=4;a.row=0;menu_input(a,"use");check(near(tile(a.x),HOME)<4,"teleporte")
	save_game();var old=a.x;recall(a);read_catalog();play()
	check(party[0].x==old and linked==[0,1] and cell(q)=="" and seen.has(darkspot),"persistência de alterações, mapa e portais")
	a=party[0];b=party[1]
	a.menu=2;a.zoom=0;menu_input(a,"right");menu_input(a,"use")
	check(a.offset.x==20 and a.mark==tile(a.x),"pan e marcador local")
	menu_input(a,"next");await frame("regional")
	menu_input(a,"next");await frame("mundial")
	check(a.zoom==2 and b.zoom==0,"zoom independente")
	a.menu=0
	var vfx_count=0
	for k in 9:
		var kinds=[]
		for j in 3:
			var foe=spawn(bosses[k]+Vector2i.RIGHT,k,false,j)
			foe.aimpoint=foe.x+Vector2(45,0);foe.step=1;shots=[];dangers=[]
			enemy_attack(foe)
			var signature=str(foe.rush.length()>0)+"|"+str(shots.size())+"|"+str(dangers.size())
			if not signature in kinds:kinds.append(signature)
			enemies.erase(foe)
			vfx_count+=1
		check(kinds.size()==3,"três famílias em "+LAND[k])
	for k in 9:
		var e=spawn(bosses[k],k,true)
		e.aimpoint=e.x+Vector2(39,0)
		var phases=0
		for j in range(1,7):
			e.step=j;e.rush=Vector2.ZERO;shots=[];dangers=[];e.hp=e.max*(.9 if j<=3 else .35)
			enemy_attack(e)
			if shots or dangers or e.rush!=Vector2.ZERO:phases+=1
		enemies.erase(e)
		check(phases==6,"variações em duas fases • "+NAMES[k])
	shots=[];dangers=[];shimmer=[];fx=[]
	a=party[0];b=party[1]
	for k in 9:
		a.x=pos(bosses[k]+Vector2i(-2,5));b.x=a.x+Vector2(59,9);a.nt=0;b.nt=0
		a.ifr=60;b.ifr=60;discover(a,true);discover(b,true)
		for e in enemies.duplicate():
			if e.boss and e.k==k:
				for i in 320:
					simulate(.025)
					if i==76:await frame("chefe"+str(k))
				check(e.step>=2,"ciclos de ataque "+NAMES[k])
				a.gear.sword=k;equip(a,"sword");a.x=e.x+Vector2(0,24);a.aim=Vector2.UP
				for strike in 130:
					if e.hp<=0:break
					finish_action(a)
		check(progress==k+1,"selo "+str(k+1))
		simulate(.02)
		if k==3:
			recall(a);b.x=pos(center(3)+Vector2i(1,2));discover(b,true)
			await frame("distantes")
			check(panels[0].cam!=panels[1].cam,"câmeras separadas")
	recall(a);a.target=HOME;interact(a);check(victory,"final")
	scene="end";await frame("end11")
	scene="play";devices=[-1];alive=1;make_views();await frame("solo11")
	scene="pause";await frame("pause11")
	scene="title";devices=[-1];slot=create_world("Costa",0,27473);travelers=[create_person("Marina",1,Avatar.default_style(0))]
	play()
	await sea_checks()
	cleanup_test()
	print("TEST COMPLETE")
	get_tree().quit()
func sea_checks():
	var a=party[0]
	a.x=pos(HOME+Vector2i(4,3));a.ifr=0;a.nt=0
	var lake=HOME+Vector2i(6,3)
	add(a,"rod");add(a,"lamp");add(a,"torch",5);add(a,"bridge",5);add(a,"boat");add(a,"can")
	equip(a,"pick");a.aim=Vector2.RIGHT;a.target=lake
	clock=1.;discover(a,true)
	await frame("leste13")
	var ocean=panels[0].ocean
	check(lake in ocean.water and ocean.shores.has(lake),"enseada visível na costa")
	check(ocean.shores[lake]==64,"máscara costeira de oito vizinhos")
	check(ocean.water.keys().all(func(q):return seen.has(q)),"água respeita a névoa")
	var borders=ocean.shores.duplicate()
	equip(a,"rod");interact(a)
	check(a.line==lake and surf.size()==1,"impacto da boia")
	a.fish=.03;update_player(a,.05,Vector2.ZERO)
	check(surf.size()==2,"ondulação na fisgada")
	await frame("boia13")
	interact(a);check(quantity(a,"fish0")>0 and surf.size()==3,"captura com respingos")
	simulate(1.)
	check(surf.is_empty(),"expiração dos efeitos")
	water(a,lake);check(surf.size()==1 and a.water==10,"ondas do regador")
	build(a,lake,"bridge");await frame("ponte13")
	check(lake not in ocean.water and cell(lake)=="bridge","ponte oculta o fundo")
	mine(a,lake);await frame("aberta13")
	check(lake in ocean.water and ocean.shores[lake]==borders[lake],"restauração da margem")
	a.x=pos(HOME+Vector2i(-5,2));a.target=HOME+Vector2i(-7,2);a.aim=Vector2.LEFT
	equip(a,"torch");a.nt=0;discover(a,true);clock=2.
	await frame("oeste13")
	a.x=pos(HOME+Vector2i(-7,2));equip(a,"rod")
	for j in 6:update_player(a,.04,Vector2.LEFT)
	check(surf.size()>1,"esteira de barco")
	await frame("barco13")
	for i in 45:splash(a.x,12)
	check(surf.size()==32,"limite de partículas na água")
	configure()
	check(surf.is_empty(),"ondas reiniciam ao mudar de mundo")
	save_game()
	devices=[-1,8];travelers.append(create_person("Dália",5,Avatar.default_style(1)))
	play();a=party[0]
	var b=party[1]
	b.x=pos(HOME+Vector2i(4,2));b.target=lake;b.aim=Vector2.RIGHT
	interact(b);discover(b,true)
	a.x=pos(HOME+Vector2i(-8,3));a.line=null;discover(a,true)
	await frame("duo13")
	check(b.line==lake and a.line==null,"pesca independente da segunda câmera")
	check(panels[0].ocean!=panels[1].ocean and panels[0].ocean.active!=panels[1].ocean.active,"luz e máscaras por câmera")
	check(gate_probe(),"sombreamento das nove regiões")
func gate_probe():
	for i in 9:
		if panels[0].ocean.DEEP[i].length()!=6 or panels[1].ocean.LIT[i].length()!=6:return false
	return true
func coast_test():
	devices=[-1]
	slot=create_world("Enseada",0,27473)
	travelers=[create_person("Marina",1,Avatar.default_style(0))]
	play()
	await sea_checks()
	cleanup_test()
	get_tree().quit()
func avatar_checks():
	var model=Avatar.new()
	for width in 2:
		for style in 6:
			var a=[width,(style+width)%5,style,style%7,style%5,(style+width)%8,style]
			var fits=true
			for d in 4:
				for step in 8:
					var suit=step%2==1
					var parts=model.layers(a,d,step,suit)
					for side in [-1,1]:
						var joint=Avatar.shoulder(a,d,side)+Vector2(Avatar.CX,Avatar.ANCHOR)
						fits=fits and parts.cloth.any(func(r):return r[1]==joint.y and r[0]<=joint.x and joint.x<r[0]+r[2])
					if not parts.cuffs or not parts.head or not parts.feet:fits=false
				var sprite=model.parts(a,d,0,true)
				fits=fits and sprite.all(func(r):return r[0]>=0 and r[0]+r[2]<=Avatar.W and r[1]>=0 and r[1]<Avatar.H)
				if d!=3:fits=fits and model.parts(a,d,8,true)!=sprite
			check(fits,"ombros, expressão e limites • "+Avatar.OPTIONS[0][width]+" • "+Avatar.OPTIONS[2][style])
	var sample=Avatar.default_style(0)
	for i in 7:
		var ref=model.parts(sample,0,0,true)
		var alt=sample.duplicate();alt[i]=(alt[i]+1)%Avatar.OPTIONS[i].size()
		check(ref!=model.parts(alt,0,0,true),"edição da aparência • "+Avatar.LABELS[i])
	var rotation=[]
	for i in 4:
		rotation.append(facing)
		title_action("next")
	check(rotation==[0,2,3,1] and facing==0,"giro completo do personagem")
