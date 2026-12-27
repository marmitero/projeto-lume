extends "res://World.gd"

# The catalog owns travelers. The world owns terrain, objectives and each visitor's
# last position. Commit a new terrain file before switching the catalog pointer.
const WORLD_KEYS=["known","explored","linked","gates","mode","worldseed","progress","victory","elapsed","enemies","bosses","ruins","grid","wear","boxes","plants","machines","seen","solved","alive"]
const PORTABLE=["uid","label","look","job","hp","mp","food","inv","gear","tal","xp","slot","bar","buff","slow","dur","water","disabled","recent","summon"]
const LOCAL=["x","spawn","quests","tasks","mark"]
var catalog={"format":12,"people":[],"worlds":[]}
var travelers=[]
var slot=0
var scene="title"
var info=""
var devices=[]
var save_time=0
var shown=false
var disconnected=false
var blocked=false
var recovered=false
func base_path():return "user://"+("CheckLume12_" if test else "Lume12_")
func file():return base_path()+"catalog.bin"
func read_data(path):
	if not FileAccess.file_exists(path):return null
	var f=FileAccess.open_compressed(path,FileAccess.READ,FileAccess.COMPRESSION_ZSTD)
	if not f:return null
	return f.get_var(false)
func write_data(path,data):
	var f=FileAccess.open_compressed(path,FileAccess.WRITE,FileAccess.COMPRESSION_ZSTD)
	if not f:return false
	f.store_var(data);var ok=f.get_error()==OK;f.close()
	return ok and FileAccess.file_exists(path)
func commit(next):
	if blocked:return false
	var path=file()
	if not write_data(path+".tmp",next):return false
	var readback=read_data(path+".tmp")
	if not readback is Dictionary or readback.get("format")!=12:return false
	if FileAccess.file_exists(path):
		var dest=path+(".broken" if recovered else ".bak")
		if DirAccess.rename_absolute(path,dest)!=OK:return false
	if DirAccess.rename_absolute(path+".tmp",path)!=OK:return false
	recovered=false;catalog=next
	return true
func fields(src,keys):
	var a={}
	for key in keys:
		if src.has(key):a[key]=src[key]
	return a.duplicate(true)
func read_catalog():
	for suffix in ["",".bak"]:
		var data=read_data(file()+suffix)
		if data is Dictionary and data.get("format")==12 and data.get("worlds") is Array and data.get("people") is Array:
			catalog=data;recovered=suffix!=""
			if recovered:info="Catálogo recuperado pela cópia anterior."
			return
	if FileAccess.file_exists(file()) or FileAccess.file_exists(file()+".bak"):
		blocked=true;info="Não foi possível ler o catálogo. Gravação protegida.";return
	if not test:import_legacy("user://expedicao11_")
func import_legacy(prefix):
	var data=catalog.duplicate(true)
	for n in range(1,7):
		var old=null
		for suffix in ["",".bak"]:
			var path=prefix+str(n)+".sav"+suffix
			if not FileAccess.file_exists(path):continue
			var f=FileAccess.open(path,FileAccess.READ)
			if f:
				old=f.get_var(false);f.close()
				if old is Dictionary and old.get("version")==2 and old.has("party") and old.has("grid"):break
				old=null
		if old==null:continue
		var entry=world_entry("Maré antiga "+str(n),old.mode,old.worldseed)
		entry.seals=old.progress;entry.gen=1
		var body=fields(old,WORLD_KEYS)
		body.visitors={}
		for i in old.party.size():
			var p=player(i,old.party[i].job)
			p.merge(old.party[i],true)
			p.uid=data.people.size();p.label=CLASSES[p.job]+" "+str(n)+"."+str(i+1)
			data.people.append(fields(p,PORTABLE));body.visitors[p.uid]=fields(p,LOCAL)
		if not write_data(world_file(data.worlds.size(),1),body):info="Erro na cópia dos mundos antigos.";return
		data.worlds.append(entry)
	if data.worlds and commit(data):info="Mundos da v1.1 copiados. Os originais foram preservados."
func world_file(id,gen):return base_path()+"map_"+str(id)+"_"+str(gen%3)+".bin"
func world_entry(label,difficulty,s):
	return {"label":label,"difficulty":difficulty,"seed":s,"seals":0,"gen":0}
func create_world(label,difficulty,s):
	var next=catalog.duplicate(true)
	next.worlds.append(world_entry(label,difficulty,s))
	if not commit(next):info="Não foi possível gravar o mundo.";return -1
	return catalog.worlds.size()-1
func create_person(label,job,look):
	var next=catalog.duplicate(true)
	var p=player(travelers.size(),job)
	p.uid=next.people.size();p.label=label;p.look=look.duplicate()
	next.people.append(fields(p,PORTABLE))
	if not commit(next):info="Não foi possível gravar o personagem.";return -1
	return p.uid
var visitors={}
func save_game():
	if scene=="title":return true
	var body={}
	for k in WORLD_KEYS:body[k]=get(k)
	var next=catalog.duplicate(true)
	for i in alive:
		var p=party[i];var uid=travelers[i]
		p.uid=uid
		next.people[uid]=fields(p,PORTABLE)
		visitors[uid]=fields(p,LOCAL)
	body.visitors=visitors
	var entry=next.worlds[slot]
	entry.seals=progress;entry.gen+=1
	var path=world_file(slot,entry.gen)
	if not write_data(path,body) or not commit(next):
		note(party[0],"Falha ao salvar. Confira o espaço em disco.",5);return false
	save_time=tick
	return true
func play():
	if not test and not assign():info="Conecte os controles selecionados.";return
	if devices.size()!=travelers.size() or not travelers:return
	if travelers.size()>1 and travelers[0]==travelers[1]:info="Escolha personagens diferentes.";return
	var entry=catalog.worlds[slot]
	var loaded=null
	if entry.gen>0:
		loaded=read_data(world_file(slot,entry.gen))
		if not loaded is Dictionary or not loaded.has("visitors") or not loaded.has("grid"):
			info="Não foi possível ler este mundo. A gravação foi preservada.";return
	alive=devices.size()
	visitors=loaded.visitors if loaded else {}
	party=[]
	for i in alive:
		var uid=travelers[i]
		var src=catalog.people[uid]
		var p=player(i,src.job)
		p.merge(src.duplicate(true),true)
		p.merge(visitors.get(uid,{}),true)
		p.id=i;p.ifr=2;p.target=tile(p.x);clean_bar(p)
		party.append(p)
	if loaded:
		for key in WORLD_KEYS:
			if key!="alive":set(key,loaded[key])
		if loaded.alive!=alive:
			var ratio=1.42 if alive==2 else 1/1.42
			for e in enemies:e.hp*=ratio;e.max*=ratio
		tick=int(elapsed);power={};shots=[];dangers=[];fx=[];pops=[]
		configure()
		for p in party:
			if not free_at(p.x,p):p.x=pos(HOME+Vector2i(p.id*2-1,2))
			discover(p,true)
	else:
		worldseed=entry.seed;mode=entry.difficulty;generate()
	scene="play";shown=victory;disconnected=false
	make_views();save_game();sound(3)
	for p in party:
		var key="Y" if devices[p.id]>=0 else "Tab"
		note(p,"Árvore com mãos livres  •  "+key+"  Mochila  •  4 madeiras para bancada" if not loaded else compass(p),5)
func make_views():pass
func assign():return false
