extends Node

const N=3840
const HOME=Vector2i(1920,1920)
const D=[Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]
const LAND=["Praia do Farol","Poços de Argila","Muralhas de Sal","Selva das Lanternas","Lago de Vidro","Dunas do Sol","Jardim de Ametista","Caldeira Rubra","Abismo Violeta"]
const NAMES=["Pinça de Coral","Mariposa de Cera","Sentinela de Sal","Casco de Hera","Manta da Névoa","Rei das Dunas","Tenaz de Opala","Asa de Cinzas","Devorador de Luz"]
const METAL=["cobre","latão","ferro","jade","turquesa","ouro","opala","rubi","ametista"]
const FISH=["Tainha","Barbo","Sardinha","Carpa","Kinguio","Dourado","Truta","Piranha","Enguia"]
const CLASSES=["Batedor","Mineira","Corsário","Chef","Agricultora","Pescador","Arqueira","Mística","Domador","Demolidor","Nômade"]
const SKILLS=["Mineração","Corrida","Espada","Vigor","Ofício","Arco","Cultivo","Pesca","Cozinha","Magia","Vínculo","Explosivos"]
const GIFT=["Lanterna + 3 rações","Picareta I + 3 rações","Espada I + 3 rações","Caldeirão e 8 cogumelos","Enxada e regador","Vara + 3 rações","Arco + 3 rações","Cajado + 3 rações","Cetro e grimório","10 bombas e 10 granadas","Mãos vazias"]
const HANDHELD=["pick","sword","bow","staff","scepter","tome","bomb","grenade","rod","hoe","can","ration"]
const ITEMS={"anvil":"Bigorna","":"Mãos livres","ration":"Ração de viagem","scepter":"Cetro","tome":"Grimório","grenade":"Granada","lamp":"Lanterna","finder":"Bússola","shield":"Escudo","can":"Regador","hoe":"Enxada","log":"Madeira","rock":"Pedra","coin":"Moeda","food":"Fruta","shroom":"Cogumelo","seed":"Semente","torch":"Tocha","bridge":"Ponte","wall":"Muro","floor":"Piso","chest":"Baú","bench":"Bancada","bed":"Cama","pot":"Caldeirão","oven":"Fornalha","drill":"Broca","generator":"Gerador","spray":"Aspersor","wire":"Cabo","light":"Luminária","boat":"Barco","rod":"Vara","pet":"Familiar","bomb":"Bomba","pick":"Picareta","sword":"Espada","staff":"Cajado","bow":"Arco","armor":"Armadura","ring":"Anel solar","meat":"Ensopado","rune":"Fragmento","book":"Diário","soil":"Horta","cow":"Montaria","nest":"Ovo","gate":"Portal","grave":"Lápide","beacon":"Farol","merchant":"Mercadora","closed":"Tesouro","crop":"Colheita","tree":"Madeira","bush":"Fruta","repair":"Conserto","sell":"Vender 3 frutas","milk":"Leite","water":"Regar","salad":"Salada","legend":"Espada auroral","feed":"Ração"}
const AUTO=["armor","lamp","shield","can","hoe","finder","tome","scepter","ring","rod","pet","boat","cow","legend"]
const BUILD=["anvil","torch","bridge","wall","floor","chest","bench","bed","pot","oven","drill","generator","spray","wire","light","seed"]
const BAR=["pick","sword","bow","staff","torch","bridge","food","bomb","seed","floor"]
const MODE=["Normal","Tranquilo","Tempestade","Criativo"]
const FLOOR=["tilled","floor","bridge","wire","soil","crop","gate","grave","torch","light","spray","rune","shroom","bush"]
var grid={}
var wear={}
var boxes={}
var plants={}
var machines={}
var seen={}
var power={}
var solved={}
var ruins=[]
var bosses=[]
var enemies=[]
var shots=[]
var fx=[]
var pops=[]
var party=[]
var alive=1
var mode=0
var worldseed=1
var progress=0
var victory=false
var elapsed=0.0
var clock=0.0
var rng=RandomNumberGenerator.new()
var tick=0
var samples=[]
var voices=[]
var vol=1
var music
var test=false
var dangers=[]
const LORE=[
"A luz apagou e os barcos perderam a costa.",
"Ouvi asas nos poços. Escondi o mapa no sal.",
"As muralhas guardavam o caminho das raízes.",
"As árvores respiram quando o lago se enche.",
"O vidro guarda o reflexo de um segundo sol.",
"Nas dunas, um olho vigia a última nascente.",
"A ametista cantou. A rocha começou a arder.",
"A cinza fez do farol um ponto negro no céu.",
"O mar só voltará quando a chama for inteira."
]
func sound(i):
	if test or voices.is_empty() or vol==0:return
	var a=voices.pop_front()
	a.stream=samples[i]
	a.pitch_scale=randf_range(.93,1.08)
	a.play()
	voices.append(a)
func title(k):
	if k.begins_with("ore"):return "Min. "+METAL[int(k[-1])]
	if k.begins_with("bar"):return "Barra "+METAL[int(k[-1])]
	if k.begins_with("fish"):return FISH[int(k[-1])]
	return ITEMS.get(k,k)
func ico(k):
	if k.begins_with("bar"):return "ingot"
	return {"":"hand","scepter":"staff","tome":"book","grenade":"bomb","ration":"meat","tilled":"soil","milk":"pot","salad":"food","legend":"sword","repair":"bench","sell":"coin","feed":"seed"}.get(k,k)
# Chunks only store the seed-derived terrain. The persistent grid holds edits,
# including explicit empty cells for resources that have been collected.
const PATCH=32
const TERRAIN=["","stone","ore","sea","tree","bush","shroom","closed","nest"]
const RADII=[65,210,325,565,605,645,1250,1490,1750]
var patches={}
var field=FastNoiseLite.new()
var angle=0.0
var gates=[]
var linked=[0]
var known={}
var coarse=[{},{}]
var explored={}
var last_scan={}
var mist={}
var shimmer=[]
# Cosmetic only. Shared time and coordinates keep the two cameras synchronized.
var surf=[]
func splash(pt,size,life=.84):
	if cell(tile(pt))!="sea":return
	if surf.size()>=32:surf.pop_front()
	surf.append([pt,elapsed,life,size])
func center(k):return gates[k]
func pos(q):return Vector2(q)*16+Vector2(8,8)
func tile(v):return Vector2i((v/16.0).floor())
func near(q,r):return Vector2(q-r).length()
func boundary(t):return 485+24*sin(7*t+angle)+10*cos(13*t)
func zone(q):
	var d=Vector2(q-HOME)
	var r=d.length()
	if r<145:return 0
	if r>=1640 and d.y< -1580 and abs(d.x)<560:return 8
	if r>=1390:return 7
	if r>=1200:return 6
	var t=d.angle()
	if r<boundary(t):return 1 if cos(t-angle)>=0 else 2
	return 3+int(fposmod(t-angle+PI/3,TAU)/(TAU/3))%3
func open(k):
	return mode==3 or k<=2 or (k<=5 and progress>=3) or k<=progress
func configure():
	beams=[];pools=[];links_fx=[]
	patches={};last_scan={};mist={};coarse=[{},{}];shimmer=[];surf=[]
	field.seed=worldseed;field.frequency=.074;field.fractal_octaves=3
	angle=fposmod(worldseed*.754877666,TAU)
	for q in seen:remember(q)
func make_patch(id):
	var stream=RandomNumberGenerator.new()
	stream.seed=hash(Vector3i(id.x,id.y,worldseed))
	var tiles=PackedByteArray()
	tiles.resize(1024)
	for i in 1024:
		var a=id*32+Vector2i(i%32,i/32)
		var v=field.get_noise_2d(a.x,a.y)
		var r=stream.randf()
		if v<(-.155 if zone(a)==4 else -.42):tiles[i]=3
		elif v>.30 or r<.025:tiles[i]=2 if stream.randf()<.22 else 1
		elif r<.063:tiles[i]=4
		elif r<.087:tiles[i]=5
		elif r<.105:tiles[i]=6
		elif r<.106:tiles[i]=7
		elif r<.107:tiles[i]=8
	# An occasional collapsed shelter, with one opening and a cache.
	if stream.randf()<.26:
		var origin=stream.randi_range(5,25)+32*stream.randi_range(5,25)
		for iy in range(-3,4):
			for ix in range(-3,4):
				tiles[origin+iy*32+ix]=1 if max(abs(ix),abs(iy))==3 and ix!=0 and stream.randf()>.17 else 0
		tiles[origin]=7
	if patches.size()>=96:patches.erase(patches.keys()[0])
	patches[id]=tiles
func cell(q):
	if q.x<1 or q.y<1 or q.x>=N-1 or q.y>=N-1:return "edge"
	if grid.has(q):return grid[q]
	var id=q/PATCH
	if not patches.has(id):make_patch(id)
	return TERRAIN[patches[id][(q.y%32)*32+q.x%32]]
func remember(q):
	coarse[0][q/8]=zone(q);coarse[1][q/32]=zone(q)
func exposed(q):
	if not seen.has(q):
		seen[q]=1;remember(q)
func uncover(q,r,visible):
	# Ray casting. The first obstacle is visible, the tile behind it is not.
	visible[q]=true
	for j in range(-r,r+1):
		for tip in [Vector2i(r,j),Vector2i(-r,j),Vector2i(j,r),Vector2i(j,-r)]:
			var step=Vector2(tip)/r
			for i in range(1,r+1):
				var v=Vector2i((step*i).round())
				if v.length_squared()>r*r:break
				var a=q+v
				visible[a]=true
				if cell(a) in ["stone","ore","wall","edge"] or not open(zone(a)):break
func lit(p):
	return p.bar[p.slot]=="torch" and quantity(p,"torch")>0 and not p.guard
func vision(p):
	return 9 if lit(p) else 6 if active(p,"lamp") else 3
func discover(p,force=false):
	var q=tile(p.x)
	var r=vision(p)
	if not force and last_scan.get(p.id)==Vector3i(q.x,q.y,r):return
	last_scan[p.id]=Vector3i(q.x,q.y,r)
	var visible={}
	uncover(q,r,visible)
	for y in range(-11,12):
		for x in range(-11,12):
			var a=q+Vector2i(x,y)
			var t=grid.get(a,"")
			if t in ["beacon","gate","light","torch","oven"] and (seen.has(a) or visible.has(a) or t=="beacon"):
				uncover(a,8 if t in ["beacon","torch"] else 5,visible)
	for a in visible:exposed(a)
	mist[p.id]=visible
	for k in 9:
		if visible.has(bosses[k]):known[k]=1
		if not k in linked and near(q,center(k))<4 and open(k):
			linked.append(k);linked.sort();sound(3);note(p,"Portal conectado • "+LAND[k])
	var id=q/16
	for x in range(-1,2):
		for y in range(-1,2):populate(id+Vector2i(x,y))
func populate(id):
	if explored.has(id):return
	var src=RandomNumberGenerator.new()
	src.seed=hash(Vector3i(id.x,id.y,worldseed+115))
	var first=id*16+Vector2i(8,8)
	if not open(zone(first)):return
	explored[id]=1
	for i in src.randi_range(1,3):
		var a=first+Vector2i(src.randi_range(-7,7),src.randi_range(-7,7))
		if near(a,HOME)<15 or cell(a)!="" or not open(zone(a)) or near(a,bosses[zone(a)])<11:continue
		var fauna=Fauna.WILD[zone(a)]
		spawn(a,zone(a),false,0,fauna[src.randi_range(0,fauna.size()-1)])
func trim_wildlife():
	for e in enemies.duplicate():
		if e.boss or e.get("role","")!="":continue
		if party[0].x.distance_to(e.x)>1050 and (alive==1 or party[1].x.distance_to(e.x)>1050):
			explored.erase(tile(e.home)/16);enemies.erase(e)
func compass(p):
	if victory:return "Farol aceso"
	if progress>=9:return "Volte ao farol"
	var diff=Vector2(bosses[progress]-tile(p.x))
	var meters=int(diff.length())
	if known.has(progress) or active(p,"finder"):
		return NAMES[progress]+"   •   "+str(meters)+" casas"
	var heading=["L","SE","S","SO","O","NO","N","NE"][posmod(roundi(diff.angle()/(TAU/8)),8)]
	return "Eco "+heading+"  •  "+("perto" if meters<28 else "a caminho" if meters<120 else "distante")
func quantity(p,k):return p.inv.get(k,0)
func add(p,k,num=1):
	p.inv[k]=quantity(p,k)+num
	if p.inv[k]<=0:p.inv.erase(k)
func level(p,i):return mini(100,int(sqrt(p.xp[i])))
func skill(p,i):return level(p,i)+p.tal[i]*3
func gain(p,i,n=1.0):
	p.recent=i
	var old=level(p,i)
	p.xp[i]+=n
	if old<level(p,i) and level(p,i)%5==0:note(p,SKILLS[i]+" + talento!")
func hpmax(p):return 100+skill(p,3)*2+10*armor_value(p)
func note(p,msg,d=2.2):
	p.note=msg
	p.nt=d
func owned(p,k):
	if k=="":return false
	if k in p.gear:return p.gear[k]>=0
	return quantity(p,k)>0
func equip(p,key,select=true):
	if not owned(p,key):return
	if not key in p.bar:
		var i=p.bar.find("")
		if i<0:i=p.slot
		p.bar[i]=key
	if select:p.slot=p.bar.find(key)
func clean_bar(p):
	for i in 10:
		if not owned(p,p.bar[i]):p.bar[i]=""
func player(i,j):
	var p={"uid":-1,"label":CLASSES[j],"look":preload("res://Avatar.gd").default_style(i),"station":null,"recent":0,"disabled":{},"id":i,"job":j,"x":pos(HOME+Vector2i(2*i-1,2)),"spawn":pos(HOME+Vector2i(2*i-1,2)),"face":Vector2.DOWN,"aim":Vector2.DOWN,"target":HOME,"hp":100.0,"mp":80.0,"food":90.0,"inv":{},"gear":{"armor":0,"pick":-1,"sword":-1,"staff":-1,"bow":-1},"tal":[],"xp":[],"cd":0.0,"dash":0.0,"ifr":0.0,"pet":0.0,"nt":0.0,"note":"","menu":0,"tab":0,"row":0,"slot":0,"bar":["","","","","","","","","",""],"walk":0.0,"moving":false,"line":null,"fish":0.0,"buff":0.0,"slow":0.0,"dur":120,"stash":null,"mark":null,"swing":0.0,"sprint":Vector2.ZERO,"guard":false,"tasks":0,"quests":0,"act":{},"water":10,"summon":0.0,"shake":0.0,"flash":0.0,"offset":Vector2i.ZERO,"zoom":0}
	for l in 12:
		p.xp.append(0.0)
		p.tal.append(0)
	if j!=10:p.xp[[1,0,2,8,6,7,5,9,10,11][j]]=9
	match j:
		0:add(p,"lamp")
		1:p.gear.pick=1;equip(p,"pick")
		2:p.gear.sword=1;equip(p,"sword")
		3:add(p,"pot");add(p,"shroom",8);equip(p,"pot");equip(p,"shroom",false)
		4:add(p,"hoe");add(p,"can");equip(p,"hoe");equip(p,"can",false)
		5:add(p,"rod");equip(p,"rod")
		6:p.gear.bow=0;equip(p,"bow")
		7:p.gear.staff=0;equip(p,"staff")
		8:add(p,"scepter");add(p,"tome");equip(p,"scepter");equip(p,"tome",false)
		9:add(p,"bomb",10);add(p,"grenade",10);equip(p,"bomb");equip(p,"grenade",false)
	if j in [0,1,2,5,6,7]:
		add(p,"ration",3);equip(p,"ration",false)
	return p
func spawn(q,k,boss=false,kind=0,id=-1):
	var h=(240+135*k if boss else 32+13*k)*(1.42 if alive==2 else 1.0)*[1.0,.74,1.32,1.0][mode]
	var e={"x":pos(q),"home":pos(q),"k":k,"type":kind,"boss":boss,"hp":h,"max":h,"cd":1.25,"hit":0.0,"rush":Vector2.ZERO,"warn":0.0,"ang":0.0,"step":0,"awake":false}
	if id>=0:e.sid=id
	if not boss:
		var sid=species(e)
		e.max=round(h*(1.4 if sid in [1,8,10,15,38,40,50] else .68 if sid in [7,9,11,12,17,41,46,47] else 1.))
		e.hp=e.max
	elif optional(e):e.max=round(h*1.14);e.hp=e.max
	enemies.append(e)
	return e
func clear_area(q,r):
	for x in range(-r,r+1):
		for y in range(-r,r+1):
			if x*x+y*y<=r*r:grid[q+Vector2i(x,y)]=""
func generate():
	rng.seed=worldseed
	grid={};wear={};boxes={};plants={};machines={};seen={};power={};solved={};ruins=[];bosses=[];enemies=[];shots=[];fx=[];pops=[]
	dangers=[];progress=0;elapsed=0;tick=0;victory=false
	gates=[];linked=[0];known={};explored={}
	configure()
	for k in 9:
		var heading=[angle+1.2,angle,angle+PI,angle,angle+TAU/3,angle-TAU/3,-PI/2-.35,-PI/2+.23,-PI/2][k]
		var d=Vector2.from_angle(heading+rng.randf_range(-.16,.16))
		var a=HOME+Vector2i((d*RADII[k]).round())
		var c=a-Vector2i((d*24).round()) if k else HOME
		var r=a+Vector2i((d.orthogonal()*27-d*12).round())
		gates.append(c);bosses.append(a);ruins.append(r)
		clear_area(c,6);clear_area(a,11);clear_area(r,5)
		grid[c]="gate" if k else "beacon"
		for side in D:
			grid[r+side*2]="rune"
			grid[c+side*5]="ore"
			grid[a+side*8]="light"
		for j in range(-4,5):
			if j!=0:
				grid[r+Vector2i(j,4)]="stone";grid[r+Vector2i(j,-4)]="stone"
		grid[r]="closed";grid[c+Vector2i(-2,-2)]="scroll"
		spawn(a,k,true)
	clear_area(HOME,10)
	for x in range(-10,11):
		for y in range(-8,9):
			if Vector2(x+9,y-2).length()<4.2 or Vector2(x-8,y-4).length()<3.6:grid[HOME+Vector2i(x,y)]="sea"
	for t in [[0,0,"beacon"],[0,-4,"scroll"],[4,-1,"merchant"],[-5,-3,"tree"],[5,-4,"tree"],[4,5,"tree"],[-4,5,"tree"],[-3,1,"tree"],[3,2,"tree"],[-2,5,"bush"],[2,-3,"bush"],[-4,3,"shroom"],[4,1,"bush"],[2,4,"shroom"],[6,0,"cow"]]:
		grid[HOME+Vector2i(t[0],t[1])]=t[2]
	for i in range(-3,4):grid[HOME+Vector2i(i,-6+int(abs(i)/2))]="ore" if i%2==0 else "stone"
	for p in party.slice(0,alive):discover(p)
func free_at(v,p=null):
	var q=tile(v)
	if not open(zone(q)):return false
	var t=cell(q)
	return t=="" or t in FLOOR or (t=="sea" and p!=null and active(p,"boat"))
func slide(p,vel):
	for axis in [Vector2(vel.x,0),Vector2(0,vel.y)]:
		var v=p.x+axis
		if free_at(v+axis.normalized()*4,p if p.has("inv") else null):p.x=v
func nearby(p,t,r=4):
	var q=tile(p.x)
	for x in range(-r,r+1):
		for y in range(-r,r+1):
			var a=q+Vector2i(x,y)
			if cell(a)==t and near(a,q)<=r:return a
	return null
func near_box(p):
	var out=[]
	for q in boxes:
		if near(tile(p.x),q)<8 and cell(q)=="chest":out.append(boxes[q])
	return out
func count(p,key):
	var n=quantity(p,key)
	for box in near_box(p):n+=box.get(key,0)
	return n
func pay(p,key,n):
	var left=n
	for bag in [p.inv]+near_box(p):
		var take=mini(left,bag.get(key,0))
		if take:
			bag[key]-=take;left-=take
			if bag[key]==0:bag.erase(key)
		if left==0:return
const EQUIP=["armor","shield","lamp","ring","finder","pet","cow","boat"]
const DESC=["Aumenta a vida máxima e a defesa","Bloqueie com Shift ou LT","Revela até seis casas","Aumenta a chance de crítico","Mostra a distância e a direção","Ataca inimigos próximos","Acelera e preserva a saciedade","Permite atravessar a água"]
const BASICS=["bench","pick","sword","torch","bridge"]
const STATIONS={0:"bench",3:"bench",1:"anvil",9:"oven",2:"pot",4:"merchant"}
func has_piece(p,k):
	return p.gear.armor>0 if k=="armor" else quantity(p,k)>0
func active(p,k):
	return has_piece(p,k) and not p.disabled.get(k,false)
func armor_value(p):return p.gear.armor if active(p,"armor") else 0
func toggle_piece(p,k):
	if not has_piece(p,k):note(p,title(k)+" • espaço vazio");return
	if k=="boat" and active(p,k) and cell(tile(p.x))=="sea":note(p,"Desembarque em terra firme");return
	p.disabled[k]=active(p,k);p.hp=minf(p.hp,hpmax(p))
	last_scan={};sound(7)
	note(p,title(k)+(" equipado" if active(p,k) else " guardado"),1.2)
func station_ok(p):
	return STATIONS.has(p.tab) and p.station!=null and cell(p.station)==STATIONS[p.tab] and near(tile(p.x),p.station)<=3
func recipes(p,tab):
	var a=[]
	match tab:
		7:
			a=[["bench",1,{"log":4}],["torch",4,{"log":1}],["bridge",4,{"log":1}]]
			for item in ["pick","sword"]:
				if p.gear[item]<0:a.append([item,1,{"log":2}])
		0:
			a=[["chest",1,{"log":3}],["oven",1,{"rock":6}],["anvil",1,{"rock":4,"log":3}],["pot",1,{"rock":3,"log":2}],["bed",1,{"log":4,"seed":2}],["wall",4,{"rock":2}],["floor",4,{"log":1}],["seed",3,{"food":1}],["repair",1,{"rock":1}],["rod",1,{"log":4,"seed":1}],["boat",1,{"log":10,"rock":2}],["bomb",3,{"rock":3,"shroom":1}],["hoe",1,{"log":3}],["can",1,{"rock":2,"log":2}],["shield",1,{"log":5,"rock":2}],["grenade",2,{"bomb":2,"bar0":1}],["pet",1,{"nest":1,"shroom":3}],["cow",1,{"feed":3,"log":3}]]
			if p.gear.bow<0:a.append(["bow",1,{"log":3,"seed":2}])
			if p.gear.staff<0:a.append(["staff",1,{"log":3,"shroom":2}])
		9:
			for j in 9:
				if open(j):a.append(["bar"+str(j),1,{"ore"+str(j):2}])
		1:
			for item in ["pick","sword","armor","bow","staff"]:
				var i=p.gear[item]
				if i>=0 and i<9:a.append([item,1,{"bar"+str(i):2,"log":1}])
			a.append_array([["ring",1,{"coin":18,"bar0":2}],["legend",1,{"rune":3,"bar5":1}],["lamp",1,{"torch":3,"bar1":1}],["finder",1,{"bar0":2,"coin":5}],["scepter",1,{"bar0":1,"shroom":3}],["tome",1,{"nest":1,"bar0":1}]])
		2:
			a=[["salad",1,{"food":1,"shroom":1}],["meat",1,{"food":2,"milk":1}],["feed",1,{"food":1,"seed":1}]]
			for j in 9:
				if open(j):a.append(["meat",2,{"fish"+str(j):1,"shroom":1}])
		3:a=[["generator",1,{"bar0":2,"rock":4}],["wire",8,{"bar0":1}],["drill",1,{"bar0":1,"rock":3}],["spray",1,{"bar0":1,"log":2}],["light",3,{"bar0":1}]]
		4:
			a=[["sell",5,{"food":3}],["food",3,{"coin":2}],["log",5,{"coin":3}],["shroom",4,{"coin":3}],["rock",6,{"coin":2}],["nest",1,{"coin":12}],["milk",2,{"coin":3}]]
			for j in 9:
				if open(j):a.append(["ore"+str(j),2,{"coin":5+j}])
	if tab in STATIONS:
		for r in a:r.append(STATIONS[tab])
	return a
func craft(p,re):
	var key=re[0]
	if p.menu!=1 or re not in recipes(p,p.tab):return
	if p.tab!=7 and not station_ok(p):
		note(p,"Interaja com a estação");p.menu=0;return
	if mode!=3:
		for i in re[2]:
			if count(p,i)<re[2][i]:note(p,"Falta "+title(i));return
		for i in re[2]:pay(p,i,re[2][i])
	if key=="sell":add(p,"coin",5)
	elif key=="repair":p.dur=120
	elif p.gear.has(key):
		p.gear[key]+=1
		if key!="armor":equip(p,key)
	else:
		add(p,key,re[1]+int(key in ["meat","salad"] and randf()<skill(p,8)*.008))
		if key in BUILD or key in HANDHELD:equip(p,key)
	clean_bar(p)
	gain(p,8 if key in ["meat","salad"] else 4,2)
	sound(3);note(p,title(key)+"  +"+str(re[1]))
func pop(x,txt,c="fff2bc"):
	pops.append([x,txt,Color(c),.9])
func burst(x,c,n=9):
	for i in n:fx.append([x,Vector2.from_angle(randf()*TAU)*randf_range(20,80),Color(c),randf_range(.18,.47)])
func eat(p,key=""):
	if key=="":
		for f in ["meat","salad","ration","food","shroom","milk"]:
			if quantity(p,f):key=f;break
	if quantity(p,key)==0:note(p,"Sem comida");return
	add(p,key,-1);clean_bar(p)
	var cooked=key in ["meat","salad"]
	p.hp=minf(hpmax(p),p.hp+(55 if cooked else 21))
	p.food=minf(100,p.food+(52 if cooked else 22))
	if cooked:p.buff=90
	sound(1);burst(p.x,"94ff88");note(p,title(key)+" • Vida restaurada")
func pick_up(p,q,t):
	last_scan={}
	if t=="tree":add(p,"log",4);add(p,"seed");pop(pos(q),"+4 Madeira")
	elif t=="bush" or t=="crop":
		add(p,"food",1 if t=="bush" else 3+int(randf()<.01*skill(p,6)))
		add(p,"seed",2);gain(p,6,2);plants.erase(q)
	elif t=="ore" or t=="stone":
		add(p,"rock",2)
		if t=="ore":add(p,"ore"+str(zone(q)),2);pop(pos(q),"+"+METAL[zone(q)])
	elif t=="chest" and not boxes.get(q,{}).is_empty():note(p,"Esvazie o baú");return
	elif t=="bridge":
		for u in party:
			if tile(u.x)==q:note(p,"Ponte ocupada");return
		grid[q]="sea";add(p,t);return
	else:add(p,t)
	grid[q]="";wear.erase(q);machines.erase(q);boxes.erase(q)
	burst(pos(q),"ffcf82");sound(1)
func mine(p,q,explosion=false):
	if not open(zone(q)) or (near(tile(p.x),q)>2.9 and not explosion):return
	var t=cell(q)
	if t in ["tilled","","edge","beacon","gate","rune","sea","merchant","scroll","grave","closed","cow","soil"]:return
	if t=="stone" or t=="ore":
		if p.gear.pick<zone(q) and mode!=3 and not explosion:
			note(p,"Exige picareta "+str(zone(q)));return
		if p.dur<=0 and not explosion:
			if quantity(p,"rock"):add(p,"rock",-1);p.dur=120
			else:p.dur=5
		if not explosion:p.dur-=1
		gain(p,0)
		wear[q]=wear.get(q,0)+1+.43*p.gear.pick+.05*skill(p,0)
		if wear[q]<3+zone(q)*.32 and not explosion and mode!=3:
			burst(pos(q),"ffb275",5);sound(0);return
	pick_up(p,q,t)
func build(p,q,t):
	if not open(zone(q)) or near(tile(p.x),q)>2.9:return
	if not quantity(p,t) and mode!=3:note(p,"Fabrique "+title(t));return
	if t=="seed" and cell(q)!="tilled":note(p,"Prepare a terra com a enxada");return
	if t=="bridge":
		if cell(q)!="sea":note(p,"Use na água");return
	elif t!="seed" and cell(q)!="":note(p,"Escolha um espaço livre");return
	for a in party:
		if q in [tile(a.x),tile(a.spawn),HOME+Vector2i(a.id*2-1,2)] and not t in FLOOR:return
	if q==center(zone(q))+Vector2i(1,2) and not t in FLOOR:return
	if mode!=3:add(p,t,-1)
	last_scan={}
	if t=="seed":
		grid[q]="soil";plants[q]=-1.0;note(p,"Use interagir para regar")
	else:grid[q]=t
	if t=="chest":boxes[q]={}
	if t in ["drill","wire","spray","generator"]:machines[q]=t
	burst(pos(q),"a3ffd4");sound(7)
func recall(p):
	p.act={};p.swing=0;p.x=pos(HOME+Vector2i(p.id*2-1,2));discover(p,true);p.line=null;p.ifr=3;p.menu=0
	burst(p.x,"6efdf2");sound(3)
func interact(p):
	if p.line!=null:
		if p.fish<=0 and p.fish>=-2.4:
			var key="fish"+str(zone(p.line));add(p,key,1+int(randf()<.02*skill(p,7)));gain(p,7,3);note(p,title(key)+" fisgada!");sound(3)
		else:note(p,"Muito cedo!")
		splash(pos(p.line),24)
		p.line=null;return
	var q=p.target
	var t=cell(q)
	var usable=["anvil","scroll","closed","grave","chest","beacon","gate","merchant","bench","oven","pot","bed","cow","rune","soil","crop","bush","shroom","nest"]
	if t=="sea" and p.bar[p.slot]=="can":water(p,q);return
	if t=="sea" and quantity(p,"rod"):
		splash(pos(q),18);p.line=q;p.fish=randf_range(1.6,4.2);note(p,"Aguarde a fisgada…");return
	if not t in usable and not p.get("pad",false):
		var best=2.6
		for x in range(-2,3):
			for y in range(-2,3):
				var a=tile(p.x)+Vector2i(x,y)
				if cell(a) in usable and near(a,tile(p.x))<best:
					best=near(a,tile(p.x));q=a;t=cell(q)
	if not open(zone(q)) or near(q,tile(p.x))>3:return
	match t:
		"scroll":p.menu=6;p.row=zone(q);p.ch=0;p.station=q
		"beacon","gate":
			if t=="beacon" and progress==9 and not victory:
				victory=true;sound(3);burst(p.x,"ffee69",70);return
			if zone(q) not in linked:linked.append(zone(q));linked.sort()
			p.menu=4;p.row=0
		"bench","oven","pot","merchant","anvil":
			p.menu=1;p.station=q;p.tab={"bench":0,"oven":9,"pot":2,"merchant":4,"anvil":1}[t];p.row=0;p.nt=0
		"grave":
			for k in boxes[q]:add(p,k,boxes[q][k])
			boxes.erase(q);grid[q]="";note(p,"Itens recuperados");sound(3)
		"chest":p.menu=5;p.stash=q;p.row=0;p.tab=0
		"closed":
			if q in ruins and solved.get(zone(q),0)<4:note(p,"Ative as runas a partir do norte");return
			if q in ruins:add(p,"rune");note(p,"Fragmento da espada auroral!")
			else:
				var loot=["torch","grenade","log","bomb","ration","lamp","shield","tome","rod"][absi(hash(Vector3i(q.x,q.y,worldseed)))%9]
				add(p,loot);note(p,"Tesouro • "+title(loot))
			add(p,"coin",8);add(p,"food",3);add(p,"ore"+str(zone(q)),2);sound(3);grid[q]="";burst(pos(q),"ffda60")
		"bed":p.spawn=p.x;p.hp=hpmax(p);note(p,"Repouso • novo ponto de retorno")
		"cow":
			if quantity(p,"feed"):add(p,"feed",-1);add(p,"milk",3);note(p,"+3 Leite")
			else:note(p,"Prepare ração no caldeirão")
		"rune":
			var k=zone(q)
			var n=solved.get(k,0)
			if n==4:return
			if q==ruins[k]+D[(n+3)%4]*2:
				solved[k]=n+1;sound(3);note(p,"Selo "+str(n+1)+"/4 • siga o relógio")
			else:solved[k]=0;note(p,"Recomece pelo norte")
		"soil":
			if quantity(p,"can"):water(p,q)
			else:note(p,"Fabrique um regador")
		"bush","shroom","crop","nest":pick_up(p,q,t)
		_:note(p,"Aproxime-se ou mire no objeto")
func electrics():
	trim_wildlife()
	power={}
	var todo=[]
	for q in machines:
		if machines[q]=="generator":power[q]=12;todo.append(q)
	while todo:
		var q=todo.pop_front()
		for d in D:
			var a=q+d
			if machines.has(a) and power.get(a,0)<power[q]-1:
				power[a]=power[q]-1;todo.append(a)
	for q in power:
		if machines[q]=="spray":
			for a in plants:
				if near(q,a)<3:plants[a]=maxf(plants[a],0)
		if machines[q]=="drill" and tick%12==0:
			for a in boxes:
				if cell(a)=="chest" and near(q,a)<=4:
					var item="ore"+str(zone(q))
					boxes[a][item]=boxes[a].get(item,0)+1
					burst(pos(q),"ffcc93");break
	for q in plants:
		if plants[q]>=0:
			plants[q]+=1
			if plants[q]>=28:grid[q]="crop"
	if tick%45==0:
		for p in party.slice(0,alive):
			var a=tile(p.x)+Vector2i(rng.randi_range(-11,11),10)
			if cell(a)=="" and open(zone(a)) and near(a,HOME)>10 and enemies.size()<200:spawn(a,zone(a),false,0,Fauna.WILD[zone(a)].pick_random())
func hurt(p,amount,slow=false):
	if p.ifr>0 or mode==3:return
	if p.guard and active(p,"shield") and p.mp>=8:
		p.mp-=8;amount*=.25;burst(p.x,"7debff")
	var dmg=maxi(2,int(amount*[1,.6,1.45,0][mode]-armor_value(p)*2.2-skill(p,4)*.12))
	p.hp-=dmg;p.ifr=.75;p.shake=.18;p.flash=.22
	if slow:p.slow=2.4
	pop(p.x,"-"+str(dmg),"ff635a");burst(p.x,"ff6645");sound(2)
	if p.hp<=0:
		if mode!=1:
			var q=tile(p.x)
			for r in range(1,15):
				if cell(q)=="":break
				for d in D:
					if cell(tile(p.x)+r*d)=="":q=tile(p.x)+r*d;break
			if cell(q)=="":
				grid[q]="grave";boxes[q]={}
				for key in p.inv.keys():
					if key not in p.bar and key not in AUTO:
						boxes[q][key]=p.inv[key];p.inv.erase(key)
		p.act={};p.x=p.spawn;discover(p,true);p.hp=hpmax(p);p.food=70.0;p.ifr=4;p.line=null;p.menu=0
		note(p,"De volta ao abrigo",3)
func hit(p,e,n,sk):
	if e.hp<=0 or not open(e.k):return
	if e.boss and progress<e.k:note(p,"Vença "+NAMES[progress]+" primeiro");return
	if e.boss and species(e) in [59,71,76] and not e.get("warded",false):
		e.warded=true;braid(e,"lock",36,3 if species(e)==59 else 2)
	if e.boss and species(e) in [59,71,76] and live_keys(e):
		note(p,"Quebre os lacres luminosos!",.86);return
	var id=species(e)
	if (id in [1,38,43] and e.warn>0 and e.x.direction_to(p.x).dot(Vector2.from_angle(e.ang))>.15) or e.get("shell",0.)>0:
		n*=.22;burst(e.x,"91eeff",4)
	var crit=randf()<(.22 if active(p,"ring") else .08)
	var dmg=int(n*(1.6 if crit else 1.0)*(1+skill(p,sk)*.018+(.25 if p.buff>0 else 0.0)+(.08 if p.food>=75 else -.22 if p.food<20 else 0)))
	e.hp-=dmg;e.hit=.12;impact(e.x,e.k,12)
	gain(p,sk);burst(e.x,"ffe094");pop(e.x,str(dmg)+("!" if crit else ""));sound(0)
	if e.hp<=0:
		fallen(e)
		if not e.get("child",false):gain(p,3,4);add(p,"coin",3);add(p,"food")
		if optional(e):finish_echo(e);return
		if e.boss:
			progress=maxi(progress,e.k+1);last_scan={}
			if e.k not in linked:linked.append(e.k);linked.sort();exposed(center(e.k))
			for a in party:
				add(a,"coin",20);add(a,"ore"+str(e.k),6);add(a,"meat",2)
				a.hp=hpmax(a)
				note(a,"Selo obtido • "+("Volte ao farol!" if progress==9 else LAND[progress]),5)
			sound(5);burst(e.x,"fff28b",50);impact(e.x,e.k,69)
func projectile(x,v,owner,dmg,sk,ttl=1.4,k=-1,bend=0.0,delay=0.0):
	shots.append({"k":k,"bend":bend,"delay":delay,"age":0.0,"origin":v,"path":[x],"x":x,"v":v,"id":owner,"n":dmg,"sk":sk,"t":ttl})
func action(p):
	if p.cd>0 or p.act or p.guard:return
	clean_bar(p)
	var key=p.bar[p.slot]
	if key in ["ration","food","salad","shroom","meat","milk"]:
		eat(p,key);p.cd=.5;return
	if key=="rod":
		interact(p);p.cd=.5;return
	if key=="tome":
		if p.mp<25:note(p,"Requer 25 de mana");return
		p.mp-=25;p.summon=45;p.cd=.6;burst(p.x,"c07eff");sound(6);return
	var duration={"pick":.46,"sword":.37,"bow":.41,"staff":.49,"scepter":.4,"bomb":.66,"grenade":.58}.get(key,.35)
	p.swing=duration;p.cd=duration+.035
	p.act={"key":key,"total":duration,"released":false,"aim":p.aim,"q":p.target}
func animate(p,dt):
	if not p.act:return
	p.swing=maxf(0,p.swing-dt)
	if p.swing<=p.act.total*.46 and not p.act.released:
		p.act.released=true
		release(p,p.act)
	if p.swing<=0:p.act={}
func pearl_strike(p,e,aim,damage):
	if not pearl(e):return false
	var delta=e.chain[4]-p.x
	if aim.dot(delta)<-1.:return false
	if p.get("pad",false):
		if pos(p.target).distance_to(e.chain[4])>16:return false
	elif delta.length()>36:return false
	impact(e.chain[4],e.k,18)
	hit(p,e,damage*2,2)
	return true
func front_hit(p,e):
	var offset=e.x-p.x
	if offset.dot(p.aim)<-1.:return false
	return e.x.distance_to(pos(p.target))<=(35. if e.boss else 14.)

func release(p,ac):
	var key=ac.key
	if key!="" and not owned(p,key):return
	var q=ac.q
	var aim=ac.aim
	match key:
		"":
			if open(zone(q)) and cell(q) in ["tree","shroom","bush","nest","crop","torch"] and near(q,tile(p.x))<=2.8:
				pick_up(p,q,cell(q));return
			sound(4)
			for e in enemies:
				if pearl_strike(p,e,aim,6):continue
				if (front_hit(p,e) if p.get("pad",false) else p.x.distance_to(e.x)<26 and aim.dot(p.x.direction_to(e.x))>-.1):hit(p,e,6,2)
		"pick","sword":
			if key=="pick" and cell(q)!="":mine(p,q);return
			sound(4)
			for e in enemies:
				var damage=19+p.gear.sword*7+22*int(quantity(p,"legend")>0) if key=="sword" else 9+p.gear.pick*3
				if pearl_strike(p,e,aim,damage):continue
				var delta=e.x-p.x
				if (front_hit(p,e) if p.get("pad",false) else delta.length()<(56 if e.boss else 36) and (delta.length()<17 or aim.dot(delta.normalized())>-.05)):
					hit(p,e,damage,2)
		"staff","bow","scepter":
			var magic=key!="bow"
			if magic:
				if p.mp<11:note(p,"Sem mana",.5);return
				p.mp-=11
			var dmg=18+progress*5 if key=="scepter" else (29 if magic else 15)+p.gear[key]*6
			projectile(p.x+aim*9,aim*(190 if magic else 258),p.id,dmg,9 if magic else 5)
			sound(6 if magic else 4)
		"bomb","grenade":
			if mode!=3:add(p,key,-1)
			projectile(p.x,aim*(178 if key=="grenade" else 97),p.id,75+progress*8,11,.54)
		"hoe":
			if near(q,tile(p.x))<=3 and cell(q)=="" and open(zone(q)):
				grid[q]="tilled";burst(pos(q),"c9855e")
		"can":water(p,q)
		_:build(p,q,key)
	clean_bar(p)
func water(p,q):
	if near(tile(p.x),q)>3:return
	if cell(q)=="sea":splash(pos(q),16);p.water=10;note(p,"Regador cheio");return
	if cell(q)!="soil":return
	if p.water<1:note(p,"Encha o regador no lago");return
	if plants[q]<0:p.water-=1
	plants[q]=maxf(0,plants[q]);burst(pos(q),"67d9ff");note(p,"Horta regada")
func update_shots(dt):
	for s in shots.duplicate():
		if s.delay>0:s.delay-=dt;continue
		s.age+=dt
		if s.bend!=0:s.v=s.v.rotated(s.bend*dt)
		adjust_shot(s,dt)
		if s.k==4 and not s.has("style"):s.v=s.origin*(1.-s.age*.97)
		if s.x.distance_to(s.path[-1])>2.5:
			s.path.append(s.x)
			if s.path.size()>10:s.path.pop_front()
		s.t-=dt;s.x+=s.v*dt
		var q=tile(s.x)
		if s.id<0:exposed(q)
		if cell(q) in ["edge","stone","ore","wall","tree"]:s.t=0
		if s.id<0:
			for p in party.slice(0,alive):
				if s.x.distance_to(p.x)<10:hurt(p,s.n,s.sk==1 or s.get("style","") in ["spore","bubble"]);s.t=0;break
		elif s.sk==11:
			if s.t<=0:
				for x in range(-2,3):
					for y in range(-2,3):
						var a=q+Vector2i(x,y)
						if cell(a) in ["stone","ore","tree"]:mine(party[s.id],a,true)
				for e in enemies:
					if e.x.distance_to(s.x)<50 and open(e.k):hit(party[s.id],e,s.n,11)
				burst(s.x,"ff9832",40);sound(5)
		else:
			for e in enemies:
				if eligible(e) and pearl(e) and s.x.distance_to(e.chain[4])<15:
					hit(party[s.id],e,s.n*2,s.sk)
					impact(e.chain[4],e.k,18)
					s.t=0;break
				if eligible(e) and s.x.distance_to(e.x)<(31 if e.boss else 12):
					hit(party[s.id],e,s.n,s.sk);s.t=0;break
		if s.t<=0:
			splash(s.x,23 if s.sk==11 else 13)
			impact(s.x,s.k if s.k>=0 else 4 if s.sk!=11 else 7,45 if s.sk==11 else 9)
			shots.erase(s)
func task(p):
	var k=p.row
	var key=["log","shroom","seed","food","fish4","rock","bar6","bomb","meat"][k]
	var n=[6,4,8,6,1,10,1,3,2][k]
	return [key,n,12+k*3]
func fulfill(p):
	if (p.quests & (1<<p.row))!=0:return
	var req=task(p)
	if quantity(p,req[0])<req[1]:note(p,"Faltam itens na mochila");return
	add(p,req[0],-req[1]);add(p,"coin",req[2]);add(p,"meat",2)
	p.quests|=1<<p.row;p.tasks+=1
	gain(p,3,9);note(p,"Entrega feita • +"+str(req[2])+" moedas");sound(3)
const COLORS=["ff6334","ffbb34","72d7ff","7de64a","39efda","ff913b","cb7dff","ff3a29","c84afe"]
func impact(x,k,r):
	shimmer.append([x,k,r,0.0])
	burst(x,COLORS[k],clampi(int(r*.48),4,20))
	for a in party.slice(0,alive):
		if r>=24 and a.x.distance_to(x)<142:a.shake=maxf(a.shake,minf(.2,r*.004))
func hazard(x,k,delay,r,n):
	dangers.append([x,delay,r,n,k,delay])
func fan(e,angle0,n,spread,speed,bend=0.0,lag=0.0):
	for j in n:
		var angle1=angle0+(j-(n-1)*.5)*spread
		var axis=Vector2.from_angle(angle1)
		var dmg=(12+e.k*2 if e.boss else 7+e.k*2)
		projectile(e.x+axis*9,axis*speed,-1,dmg,int(e.k in [1,4] or species(e) in [24,27,47]),2.55,e.k,bend,lag*j)
func enemy_attack(e):
	var k=e.k
	var heavy=e.hp<.5*e.max
	var direction=Vector2.from_angle(e.ang)
	var spot=e.aimpoint
	var flank=direction.orthogonal()
	var power=15+k*3
	var spin=1 if e.step%2 else -1
	impact(e.x,k,16 if e.boss else 8)
	if not e.boss:
		fauna_attack(e);return
	if guardian_art(e):
		e.cd=(1.85+.12*(species(e)%5))*(.73 if heavy else 1.)
		sound(6 if k%2 else 5);return
	if e.boss:
		sound(6 if k%2 else 5)
		match k:
			0: # Pinça. Double sweep, then a short rush.
				if e.step%2==0:e.rush=direction*308
				else:
					for sign1 in [-1,1]:fan(e,e.ang+sign1*.38,4 if heavy else 3,.20,101,-sign1*.48,.055)
			1: # Wax wings. The two vortices turn in opposite directions.
				for sign1 in [-1,1]:fan(e,e.ang,6 if heavy else 4,TAU/(6 if heavy else 4),78,sign1*1.16,.09)
			2: # Salt rises in sequence along the locked direction.
				for j in range(-2,4):hazard(spot+direction*j*34,k,.6+.12*(j+2),22,power)
				if heavy:fan(e,e.ang,3,.46,125)
			3: # Root pods and a vine nest.
				for j in (6 if heavy else 4):hazard(spot+Vector2.from_angle(j*TAU/(6 if heavy else 4)+e.step)*43,k,.82,22,power)
				if e.step%2==0 and enemies.size()<115:spawn(tile(e.home),k,false,2)
				else:hazard(spot,k,1.38,25,power)
			4: # Tidal boomerangs slow down and reverse course.
				fan(e,e.ang,9 if heavy else 7,.24,148,0,.04)
				if heavy:hazard(spot,k,1.1,29,power)
			5: # Sand eye. A crossing pattern, then a lunge.
				if e.step%3==0:e.rush=direction*350
				else:
					for j in range(-3,4):
						hazard(spot+flank*j*39,k,.72+.07*abs(j),20,power)
						if j!=0:hazard(spot+direction*j*39,k,1.34+.05*abs(j),21,power)
			6: # Three successive spinning prism spokes.
				for i in 3:fan(e,e.ang+i*TAU/3,6,.19,120 if heavy else 91,spin*.36,.11)
			7: # Cinder rain follows the last known positions of both players.
				for a in party.slice(0,alive):
					if a.x.distance_to(e.x)<260:
						for j in (6 if heavy else 4):
							var offset=Vector2.from_angle(j*2.4+e.step)*sqrt(j)*33
							hazard(a.x+offset,k,.81+j*.18,29,power)
				fan(e,e.ang,3,.18,155)
			8: # Eclipse. A contracting ring, twin rays and rupture.
				match e.step%3:
					1:
						for j in 10:hazard(spot+Vector2.from_angle(j*TAU/10)*80,k,.68,25,power)
						for j in 5:hazard(spot+Vector2.from_angle(j*TAU/5)*40,k,1.19,22,power)
						hazard(spot,k,1.78,28,power)
					2:
						for j in [-1,1]:fan(e,e.ang+j*.5,7,j*.16,154,-j*.77,.09)
					0:
						e.rush=direction*322
						fan(e,e.ang,14,TAU/14,74,spin*.6)
				if heavy:fan(e,e.ang,3,.18,196)
		e.cd=[1.75,1.98,2.1,2.5,2.15,2.25,2.25,2.45,2.26][k]*(.73 if heavy else 1.)
		return
func ai(dt):
	fx_tick(dt)
	for a in shimmer.duplicate():
		a[3]+=dt
		if a[3]>.57:shimmer.erase(a)
	for a in dangers.duplicate():
		a[1]-=dt
		if a[1]<=0:
			impact(a[0],a[4],a[2]+5);sound(2)
			for u in party.slice(0,alive):
				if u.x.distance_to(a[0])<a[2]:hurt(u,a[3],a[4] in [3,4])
			dangers.erase(a)
	for e in enemies.duplicate():
		if e.hp<=0:enemies.erase(e);continue
		if e.has("shell"):e.shell-=dt
		if not open(e.k) or (e.boss and progress<e.k):continue
		var p=party[0]
		if alive==2 and party[1].x.distance_squared_to(e.x)<p.x.distance_squared_to(e.x):p=party[1]
		var dist=e.x.distance_to(p.x)
		if species(e)==7 and alive==2 and lit(party[0])!=lit(party[1]):
			var torchbearer=party[0] if lit(party[0]) else party[1]
			if e.x.distance_to(torchbearer.x)<130:p=torchbearer;dist=e.x.distance_to(p.x)
		if dist>345:
			if e.boss:e.awake=false;e.x=e.home;e.rush=Vector2.ZERO;e.warn=0;e.erase("flight");e.height=0.
			continue
		e.hit-=dt;e.cd-=dt
		var v=e.x.direction_to(p.x)
		if e.boss:
			if dist<152 and not e.awake:
				e.awake=true
				if not optional(e):known[e.k]=1
				e.cd=.94
				if species(e) in [59,71,76] and not e.get("warded",false):
					e.warded=true;braid(e,"lock",36,3 if species(e)==59 else 2)
				uncover(tile(e.home),11,seen)
				for y in range(-11,12):
					for x in range(-11,12):
						var q=tile(e.home)+Vector2i(x,y)
						if seen.has(q):remember(q)
			if not e.awake or e.home.distance_to(p.x)>252:
				e.x=e.x.move_toward(e.home,56*dt);e.awake=false;e.warn=0;e.rush=Vector2.ZERO;e.erase("flight");e.height=0.;continue
		elif dist>141 and not e.has("flight") and not e.has("fuse"):continue
		if species(e)==74:tail_tick(e)
		if species(e) in [75,77,78] and absf(v.x)>.27 and e.warn<=0 and not e.has("flight"):
			e.rightward=v.x>0
		if ecology(e,v,dist,dt):continue
		if e.warn>0:
			e.warn-=dt
			if e.warn<=0:enemy_attack(e)
		elif e.rush.length()>12:
			if e.boss:e.x+=e.rush*dt
			else:slide(e,e.rush*dt)
			e.rush=e.rush.move_toward(Vector2.ZERO,435*dt)
		else:
			wander(e,v,dist,dt)
			if e.cd<=0 and (e.boss or dist<reach(e)):
				e.step+=1;e.aimpoint=p.x;e.ang=v.angle()
				exposed(tile(e.x))
				e.warn=.62 if e.boss else .44
				if not e.boss:note_nearby(e)
		if dist<(29 if e.boss else 14):
			hurt(p,19+e.k*3 if e.boss else 10+e.k*2,e.type==2)
			if e.boss and e.rush.length()<12:e.x-=v*minf(30-dist,68*dt)
func update_player(p,dt,v):
	animate(p,dt);clean_bar(p)
	for key in ["cd","dash","ifr","pet","nt","buff","slow","summon","shake","flash"]:p[key]-=dt
	p.mp=minf(80,p.mp+dt*(2 if p.guard else 9))
	if p.get("root",0.)>0:
		p.root-=dt
		if p.dash<=1.03:v=Vector2.ZERO
	p.moving=v.length()>.1
	if p.moving:
		p.face=v;p.walk+=dt
		var speed=(87+skill(p,1)*.48+32*int(active(p,"cow")))*(.55 if p.slow>0 else 1.0)
		if p.guard:speed*=.54
		if p.dash>1.03:speed*=3.3;v=p.sprint
		var last=p.x
		slide(p,v*speed*dt)
		var dist=last.distance_to(p.x)
		if dist>.01 and cell(tile(p.x))=="sea":
			if cell(tile(last))!="sea":splash(p.x,23)
			p.wake=p.get("wake",0.)+dist
			if p.wake>=7.:
				p.wake=0.
				splash(p.x-v.normalized()*4+Vector2(0,3),12,.54)
		elif dist>.01 and cell(tile(last))=="sea":splash(last,18)
		gain(p,1,dist*.0016)
		if not active(p,"cow"):p.food=maxf(0,p.food-dist/(1620 if mode==1 else 900))
	discover(p)
	if p.line!=null:
		if p.fish>0 and p.fish<=dt:splash(pos(p.line),27)
		p.fish-=dt
		if p.fish< -2.4 or near(p.line,tile(p.x))>4:p.line=null;note(p,"O peixe escapou")
	if p.pet<=0 and (active(p,"pet") or p.summon>0):
		for e in enemies:
			if eligible(e) and e.x.distance_to(p.x)<134 and not (e.boss and live_keys(e)):
				projectile(p.x,p.x.direction_to(e.x)*180,p.id,13+progress*3,10);p.pet=1;break
func simulate(dt):
	elapsed+=dt
	for j in range(surf.size()-1,-1,-1):
		if elapsed-surf[j][1]>surf[j][2]:surf.remove_at(j)
	if int(elapsed)>tick:
		tick=int(elapsed);electrics()
	ai(dt);update_shots(dt)
	for f in fx.duplicate():
		f[0]+=f[1]*dt;f[1]*=exp(-2.3*dt);f[1].y+=140*dt;f[3]-=dt
		if f[3]<0:fx.erase(f)
	for a in pops.duplicate():
		a[0].y-=22*dt;a[3]-=dt
		if a[3]<=0:pops.erase(a)

# Ataques e ecologia da versão 1.5. IDs 0..50 pertencem à fauna.
# Um guardião usa 51 + índice de campanha ou de desafio.
const Fauna=preload("res://Fauna.gd")
var beams=[]
var pools=[]
var links_fx=[]
func species(e):
	return e.get("sid",51+e.k if e.boss else Fauna.WILD[e.k][e.type%Fauna.WILD[e.k].size()])
func optional(e):return e.boss and species(e)>=60
func foe_name(e):return Fauna.TITLES[species(e)]
func eligible(e):
	return e.hp>0 and open(e.k) and (not e.boss or progress>=e.k)
func roster(k):return Fauna.WILD[k]+[51+k]+Fauna.EXTRA[k]
func challenges_done():
	var n=0
	for i in range(60,Fauna.TITLES.size()):
		if solved.has(-i):n+=1
	return n
func challenge(p,sid):
	var k=p.row
	if sid not in Fauna.EXTRA[k] or progress<=k:
		note(p,"Conquiste o selo desta região primeiro.");return
	if p.station==null or cell(p.station)!="scroll" or zone(p.station)!=k or near(tile(p.x),p.station)>3:
		p.menu=0;note(p,"Aproxime-se do pergaminho.");return
	var found=false
	for e in enemies:
		if e.hp>0 and e.boss and e.k==k:
			if species(e)!=sid:note(p,"Já há um duelo • "+foe_name(e));return
			found=true
	var q=bosses[k]
	var entry=null
	for off in [Vector2i(-5,2),Vector2i(5,2),Vector2i(0,6),Vector2i(0,-6)]:
		if free_at(pos(q+off)):entry=q+off;break
	if entry==null:note(p,"Libere uma entrada na arena.");return
	if not found:spawn(q,k,true,0,sid)
	p.menu=0;p.x=pos(entry);p.line=null;p.ifr=2.0;p.act={};p.swing=0
	discover(p,true);note(p,Fauna.TITLES[sid],1.4)
func live_keys(e):
	for a in enemies:
		if a.hp>0 and a.get("link",-1)==species(e) and a.get("role","")=="lock":return true
	return false
func seedling(e,id,where,role=""):
	if enemies.size()>=230:return
	var qty=0
	for a in enemies:
		if a.get("link",-1)==species(e) and a.hp>0:qty+=1
	if qty>=6:return
	var q=tile(where)
	if not free_at(pos(q)):
		for side in D:
			if free_at(pos(q+side)):q+=side;break
		if not free_at(pos(q)):return
	var a=spawn(q,e.k,false,0,id)
	a.role=role;a.link=species(e);a.child=true
	a.hp=round(a.max*(.30 if role=="lock" else .43));a.max=a.hp
	a.cd=1.55
	impact(a.x,e.k,15)
func braid(e,role,id,n):
	for j in n:seedling(e,id,e.x+Vector2.from_angle(-PI*.5+TAU*j/n)*63,role)
func finish_echo(e):
	var sid=species(e)
	var first=not solved.has(-sid)
	solved[-sid]=1
	for u in party:
		add(u,"coin",24 if first else 5);add(u,"bar"+str(e.k),2 if first else 1)
		note(u,foe_name(e)+" • "+str(challenges_done())+"/19 ecos",4)
	impact(e.x,e.k,70);sound(5)
func fallen(e):
	var sid=species(e)
	if e.boss:
		for a in enemies:
			if a.get("link",-1)==sid:a.hp=0
	elif sid==30:hazard(e.x,e.k,.7,31,15+e.k*2)
	elif sid==40 and not e.get("child",false):braid(e,"",33,2)
func pool(at,k,kind,delay=.6,r=19,ttl=2.5):
	if pools.size()<42:pools.append({"x":at,"k":k,"kind":kind,"t":ttl,"wait":delay,"delay":delay,"r":r})
func beam(at,end,k,w=6.,delay=.72):
	if beams.size()<40:beams.append({"x":at,"end":end,"k":k,"r":w,"wait":delay,"delay":delay,"t":.31})
func bolts(e,n,spread,speed,style,lag=.0):
	for i in n:
		var v=Vector2.from_angle(e.ang+(i-(n-1)*.5)*spread)
		projectile(e.x+9*v,v*speed,-1,9+2*e.k+int(e.boss)*4,0,3.1,e.k,0.,lag*i)
		shots[-1].style=style
func aim_at(where):
	var u=party[0]
	if alive==2 and party[1].x.distance_squared_to(where)<u.x.distance_squared_to(where):u=party[1]
	return u
func fx_tick(dt):
	for a in links_fx.duplicate():
		a[2]-=dt
		if a[2]<=0:links_fx.erase(a)
	for a in beams.duplicate():
		a.wait-=dt
		if a.wait>0:continue
		if a.wait>=-dt:impact(a.end,a.k,14);sound(6)
		a.t-=dt
		for u in party:
			if Geometry2D.get_closest_point_to_segment(u.x,a.x,a.end).distance_to(u.x)<a.r+4:hurt(u,12+a.k*3,a.k==6)
		if a.t<=0:beams.erase(a)
	for a in pools.duplicate():
		a.wait-=dt
		if a.wait>0:continue
		if a.wait>=-dt:impact(a.x,a.k,a.r)
		a.t-=dt
		for u in party:
			if a.kind=="void" and u.x.distance_to(a.x)<93 and u.x.distance_to(a.x)>5:
				slide(u,u.x.direction_to(a.x)*dt*29)
			if u.x.distance_squared_to(a.x)>=a.r*a.r:continue
			if a.kind=="wax":u.slow=maxf(u.slow,.55)
			elif a.kind=="root":
				if u.ifr<=0 and mode!=3:u.root=.65;hurt(u,9+a.k)
			else:hurt(u,7+a.k*2,a.kind=="acid")
		if a.t<=0:pools.erase(a)
func fly_to(e,dest,duration,kind):
	var pt=e.x+(dest-e.x).limit_length(126 if e.boss else 76)
	if e.boss:pt=e.home+(pt-e.home).limit_length(120)
	elif not free_at(pt):pt=e.x
	e.flight={"from":e.x,"to":pt,"time":duration,"len":duration,"kind":kind}
	e.rush=Vector2.ZERO
func flight_tick(e,dt):
	var a=e.flight
	a.time-=dt
	var t=clampf(1.-a.time/a.len,0.,1.)
	e.x=a.from.lerp(a.to,t)
	e.height=sin(t*PI)*(38. if e.boss else 19.) if a.kind=="leap" else -sin(t*PI)*14.
	if t<1:return
	e.erase("flight");e.height=0.
	var sid=species(e)
	var r=30 if e.boss else 18
	impact(e.x,e.k,r);sound(0)
	for u in party:
		if u.x.distance_to(e.x)<r:hurt(u,(16 if e.boss else 9)+2*e.k,sid in [6,27,66])
	if sid in [3,33,67]:pool(e.x,e.k,"fire",.15,r)
	if sid in [6,27,55,60]:pool(e.x,e.k,"wax",.1,r)
	if sid in [21,63]:pool(e.x,e.k,"acid",.14,r)
	if sid==60:braid(e,"",17,2)
	if sid==17 and e.step%2:e.cd=.18
	if sid==70 and e.hp<e.max*.65 and not e.has("split"):
		e.split=true;braid(e,"",26,3)
func adjust_shot(s,dt):
	var style=s.get("style","")
	if style=="orb" and s.age<1.4:
		s.v=s.v.rotated(clampf(s.v.angle_to(s.x.direction_to(aim_at(s.x).x)),-dt*1.65,dt*1.65))
	if style=="bubble":s.v=s.origin*maxf(0.,1.-s.age*.88)
	if style=="swirl":s.v=s.origin.rotated(.68*sin(s.age*9))
func fauna_attack(e):
	var id=species(e);var v=Vector2.from_angle(e.ang);var u=v.orthogonal()
	var q=e.aimpoint;var k=e.k;var n=e.step;var dmg=9+2*k
	e.cd=1.5+.15*(id%5)
	match id:
		0:e.rush=v*159
		1,8,10,15,50:
			if id in [1,8,10]:e.rush=v*(200+id*4)
			if id==8:hazard(e.x,k,.38,24,dmg)
			if id==1:hazard(e.x+v*43,k,.5,20,dmg)
			if id==50:
				for j in [-1,1]:beam(q+u*j*30-v*44,q+u*j*30+v*44,k,6,.5)
			if id in [15,10,50]:
				for j in (5 if id==15 else 3):hazard(e.x+v*(19+j*22),k,.43+j*.14,18,dmg+4)
		2,3,6,17,21,27,33,39,41:
			fly_to(e,q,.63 if id!=17 else .44,"dig" if id in [6,39,41] else "leap")
			if id==39:pool(q,k,"acid",.75,27)
			if id==41:beam(q,q+v*38,k,4,.92)
		4:bolts(e,2,.12,174,"spear",.31)
		5,13,19,23,48:
			if id==48:fly_to(e,q+u*28,.44,"dig")
			else:e.rush=v*([147,183,158,215][[5,13,19,23].find(id)])
			if id==5:beam(e.x,e.x+v*63,k,4,.32)
			elif id==19:
				for j in [-1,1]:hazard(q+u*16*j,k,.46,16,dmg)
			elif id==48:beam(q+u*28,q-u*28,k,6,.91)
			elif id==13:hazard(q,k,.46,17,dmg)
		7,9,11,30,37,47:
			e.rush=v*([205,235,231,272,211,244][[7,9,11,30,37,47].find(id)])
			if id==9:e.rush=e.rush.rotated(.22 if n%2 else -.22);e.cd=.73
			if id==11:
				e.fuse=.56
			if id==30 and n%2:e.cd=.42
			if id in [37,47]:
				for j in 4:
					var pt=e.x+v*(j*18)+u*(12 if j%2 else -12)
					if id==37:hazard(pt,k,.47+.13*j,14,dmg)
					else:pool(pt,k,"wax",.4,16,1.9)
		12,46:
			if id==46:fan(e,e.ang,5,.43,81,.3)
			braid(e,"",7 if id==12 else 47,2)
			e.hp=0
		14,34:
			bolts(e,1 if id==14 else 2,.48,125,"flame")
			pool(q if id==14 else q+u*(21 if n%2 else -21),k,"fire",.92)
		16:
			for j in 3:hazard(q+u*(j-1)*22,k,.51+.12*j,16,dmg)
		18:bolts(e,1,0,216,"spear");e.cd=2.55
		20:pool(q,k,"root",.58,23,.34)
		22:
			for j in [-1,1]:fan(e,e.ang+.42*j,3,.24,111,-.9*j,.07)
		24:bolts(e,3,.16,88,"spore",.14)
		25:bolts(e,5,.44,123,"bubble")
		26:bolts(e,1,0,84,"swirl");bolts(e,1,0,122,"spore",.48)
		28:
			var ally=null
			for a in enemies:
				if a!=e and not a.boss and a.hp>0 and a.hp<a.max and a.x.distance_to(e.x)<109:ally=a;break
			if ally!=null:
				ally.hp=minf(ally.max,ally.hp+16);links_fx.append([e.x,ally.x,.6]);burst(ally.x,"77ffba")
			elif e.x.distance_to(q)<38:hazard(q,k,.45,18,dmg)
			else:fan(e,e.ang,1,0.,145)
		29,36,45:
			if id==45 and n%2:fan(e,e.ang,9,TAU/9,115,.71)
			else:
				beam(e.x,e.x+v*167,k,5)
				if id==36:beam(e.x,e.x+v.rotated(.54 if n%2 else -.54)*167,k,6,.95)
		31:
			if e.x.distance_to(q)>60:bolts(e,3,.3,188,"spear")
			else:
				for j in 3:hazard(q+u*(j-1)*15,k,.42+.16*j,17,dmg)
		32:
			for j in [v,u,-v,-u]:hazard(q+j*28,k,.7,21,dmg)
			hazard(q,k,1.17,17,dmg)
		35:e.rush=v*258;fan(e,e.ang+PI,3,.45,81)
		38:fan(e,e.ang,7,.42,124,0,.055)
		40:hazard(q,k,.83,36,dmg+4)
		42:fan(e,e.ang,6,.27,121,.84,.08)
		43:
			if n%2:bolts(e,5,.16,158,"spear",.09)
			else:e.rush=v*230
		44:
			for j in [-1,0,1]:pool(q+u*32*j,k,"fire",.82+abs(j)*.24,22,2.8)
		49:bolts(e,2,1.42,97,"orb")
func curtain(e,axis,gap):
	for j in range(-4,5):
		if abs(j-gap)<1.5:continue
		var x=e.home+axis.orthogonal()*j*34
		beam(x-axis*145,x+axis*145,e.k,9,1.04+abs(j)*.06)
# Os colossos usam os mesmos avisos de área, colisões e relógio dos guardiões.
func tail_tick(e):
	if not e.has("chain") or e.chain[0].distance_to(e.x)>90:
		e.chain=[]
		for j in 9:e.chain.append(e.x+Vector2(10+j*12,-14-j*7))
	var prev=e.x
	for j in e.chain.size():
		var diff=e.chain[j]-prev
		if diff.is_zero_approx():diff=Vector2.RIGHT
		e.chain[j]=prev+diff.normalized()*(24 if j==0 else 14)
		prev=e.chain[j]

func pearl(e):
	return e.has("chain") and e.get("height",0.)>=-3

func tempest(e):
	var sid=species(e)
	var n=e.step
	var k=e.k
	var rage=e.hp<e.max*.5
	var v=Vector2.from_angle(e.ang)
	var u=v.orthogonal()
	var q=e.aimpoint
	var first=beams.size()
	match sid:
		73:
			# Corredores de vento mudam de orientação entre passagens.
			match n%4:
				1,3:
					curtain(e,Vector2.RIGHT if n%4==1 else Vector2.UP,1 if n%4==1 else -1)
					if rage:hazard(q,k,1.42,24,22)
				2:
					for j in 6:
						var d=Vector2.from_angle(e.ang+j*TAU/6)
						beam(e.x+d*24,e.x+d*183,k,6,.82+.08*j)
					fly_to(e,q+u*60,.85,"leap")
				0:
					braid(e,"heal",20,2)
					bolts(e,7,.33,116,"spear",.055)
		74:
			match n%3:
				1:
					fly_to(e,q+v*34,.76,"dig")
					beam(e.x,e.flight.to,k,8,.76)
				2:
					fan(e,e.ang,12,TAU/12,106,.36)
					if pearl(e):
						for j in 8:
							var d=Vector2.from_angle(TAU*j/8)
							projectile(e.chain[4],d*82,-1,17,0,2.3,k,-.38,.35)
				0:
					e.rush=v*280
					if rage and not e.has("brood"):
						e.brood=true;braid(e,"",26,2)
		75:
			match n%3:
				1:
					for j in range(-2,3):
						pool(q+u*29*j,k,"wax",.46+.1*abs(j),17,3.4)
					beam(e.x,e.x+v*210,k,10,1.24)
				2:
					for side in [-1,1]:
						fan(e,e.ang+side*.95,6,.28,92,-side*.84,.08)
				0:
					fly_to(e,q,.77,"dig")
					for j in (10 if rage else 7):
						hazard(q+Vector2.from_angle(j*TAU/(10 if rage else 7))*59,k,.95+j*.07,16,25)
		76:
			if rage and n%2:
				for j in 8:
					var d=Vector2.from_angle(j*TAU/8+e.ang)
					beam(e.home+d*125,e.home+d*19,k,6,.75+.104*j)
				hazard(e.home,k,1.77,27,23)
			elif n%3==1:
				for j in [-1,1]:
					beam(e.x+u*j*46,q+v*93-u*j*46,k,7,.91)
				bolts(e,3,.19,109,"spear",.14)
			elif n%3==2:
				fly_to(e,q,.83,"leap")
				for j in range(-3,4):hazard(q+u*j*32,k,.88+abs(j)*.16,19,21)
			else:fan(e,e.ang,16,TAU/16,110,.7,.052)
		77:
			if n%3==1:
				pool(q,k,"void",.81,24,2.5)
				for side in [-1,1]:
					var start=e.x+u*side*51
					beam(start,q+(q-start).normalized()*120,k,7,1.22+side*.16)
			elif n%3==2:
				bolts(e,5 if rage else 3,1.42,78,"orb",.15)
				fly_to(e,q+u*83,.59,"dig")
			else:
				for side in [-1,1]:
					for j in 7:
						var d=Vector2.from_angle(e.ang+TAU*j/7)
						projectile(e.x+u*side*52,d*99,-1,24,0,2.8,k,.69*side,.4 if side<0 else 0.)
		78:
			match n%3:
				1:
					for j in 5:
						for side in [-1,1]:
							pool(e.x+v*(29+j*24)+u*(13+j*8)*side,k,"fire",.48+.124*j,15,2.7)
					bolts(e,5,.17,135,"flame",.09)
				2:
					fly_to(e,q+v*17,.71,"leap")
					for j in 9:
						var d=Vector2.from_angle(TAU*j/9+e.ang)
						pool(e.flight.to+d*65,k,"fire",.94+.09*j,16,2.)
				0:
					e.rush=v*(326 if rage else 269)
					for j in 5:pool(e.x+v*22*j,k,"fire",.48+j*.05,16,3.)
					if rage:fan(e,e.ang,9,.45,112,.53)
	for j in range(first,beams.size()):beams[j].tone=GEM[sid-73]
	return true
const GEM=["60eaff","49efd2","93deff","ffc558","ca65ff","ff6732"]


func guardian_art(e):
	if species(e)>=73:return tempest(e)
	var id=species(e)-51;var v=Vector2.from_angle(e.ang);var u=v.orthogonal()
	var q=e.aimpoint;var k=e.k;var n=e.step;var rage=e.hp<e.max*.5
	var m=20+2*k
	# Interleave regional signatures with the original seal patterns.
	match id:
		0:
			if n%3!=1:return false
			fly_to(e,q,.66,"leap")
			for j in [-1,1]:hazard(q+u*42*j,k,.93,20,m)
		1:
			if n%2:return false
			e.rush=v*311
			for j in 5:pool(e.x+v*j*23,k,"wax",.1+j*.06,17,3.6)
		2:
			if rage:
				e.rush=v*267
				for j in range(-1,2):hazard(q+u*30*j,k,.66+.15*abs(j),23,m)
			elif n%2:fly_to(e,e.home+u*71,.54,"dig");bolts(e,4,.33,117,"flame")
			else:return false
		3:
			if n%2==0:return false
			curtain(e,Vector2.UP if n%4==1 else Vector2.RIGHT,1 if n%4==1 else -1)
			if n%4==1:braid(e,"heal",20,2)
		4:
			if n%3==1:
				fly_to(e,e.home+u*(81 if n%2 else -81),.87,"dig");braid(e,"",26,1)
				pool(q,k,"wax",.82,29)
			elif n%3==2:bolts(e,7,.48,96,"swirl",.07)
			else:return false
		5:
			if n%3==1:fly_to(e,q,.93,"dig");braid(e,"",30,1)
			elif n%3==2:bolts(e,4,.63,103,"orb",.19)
			else:return false
		6:
			if n%2==0:return false
			e.shell=.91;beam(e.x,e.x+v*240,k,10,.98)
			for j in [-1,1]:beam(e.x+u*j*39,e.x+v*165+u*j*39,k,6,1.24)
		7:
			if n%3==1:return false
			if n%3==2:
				for j in [-1,0,1]:beam(e.x,e.x+v.rotated(j*.48)*233,k,8,.93)
			else:fly_to(e,q,.75,"leap");pool(q,k,"fire",.72,30)
		8:return false
		9:
			fly_to(e,q,.72,"leap");fan(e,e.ang,6,TAU/6,73,.54)
		10,21:
			braid(e,"",12 if id==10 else 46,2 if n%2 else 1)
			for i in (3 if id==10 else 5):pool(q+u*(i-1)*29,k,"acid",.8+i*.12,23,3.)
			if id==21:bolts(e,3,1.07,94,"orb")
		11:
			if n%3==1:
				for j in 5:pool(q+Vector2.from_angle(j*2.4)*j*14,k,"fire",.75+.16*j,22)
			elif n%3==2:
				for j in 4:beam(e.x,e.x+v.rotated(j*PI*.5)*240,k,8)
			else:e.shell=.86;e.rush=v*335
		12:
			if n%2:fly_to(e,q,.7,"leap")
			else:
				for j in 8:pool(q+Vector2.from_angle(j*2.4)*sqrt(j)*34,k,"acid",.84+.08*j,18,2.)
		13:
			if n%2:bolts(e,14,TAU/14,150,"bubble",.04)
			else:fly_to(e,q,.78,"leap");bolts(e,4,.48,142,"bubble")
		14:
			if n%3==1:
				for j in [-1,1]:hazard(q+u*22*j,k,.81,30,m)
			elif n%3==2:braid(e,"",41,2);hazard(q,k,1.,33,m)
			else:curtain(e,v,0)
		15,17:
			if n%3==0:fly_to(e,q,.68,"leap");pool(q,k,"wax",.74,37)
			else:
				beam(e.x,e.x+v*236,k,9,.8)
				for j in [-1,1]:
					var pt=q+u*j*74
					beam(pt-v*118,pt+v*118-u*j*(148 if id==17 else 0),k,7,1.32)
				if id==17:bolts(e,3,1.92,89,"orb")
		16:
			if n%2:fly_to(e,q,.79,"leap");bolts(e,3,.34,135,"flame")
			else:braid(e,"ember",33,2);fan(e,e.ang,6,TAU/6,99)
		18:
			if n%3==0:
				for i in 12:hazard(q+Vector2.from_angle(TAU*i/12)*68,k,.82+i*.07,19,m)
			else:curtain(e,Vector2.RIGHT if n%2 else Vector2.UP,0)
		19:
			if n%2:fly_to(e,q+v*40,.52,"leap");beam(e.x,q+v*40,k,9,.49)
			else:fan(e,e.ang,18,TAU/18,115,.27);fan(e,e.ang,8,TAU/8,85,-.32)
		20:
			for i in range(-4,5):hazard(q+u*i*30,k,1.+.08*i,22,m)
			e.rush=v*196
	return true
func ecology(e,v,dist,dt):
	var sid=species(e)
	var role=e.get("role","")
	if role!="":
		if role=="lock" and e.link!=76:return true
		var parent=null
		for other in enemies:
			if other.boss and other.hp>0 and species(other)==e.link:parent=other;break
		if parent==null:e.hp=0;return true
		if role=="lock":
			if not e.has("phase"):e.phase=(e.x-parent.x).angle()
			e.phase+=dt*.53
			e.x=parent.x+Vector2.from_angle(e.phase)*63.
			return true
		if role=="ember":e.x=e.x.move_toward(parent.x,dt*23)
		if role=="heal" or e.x.distance_to(parent.x)<19:
			if e.cd<=0:
				parent.hp=minf(parent.max,parent.hp+parent.max*(.021 if role=="heal" else .09))
				e.cd=2.5;links_fx.append([e.x,parent.x,.61])
				if role=="ember":e.hp=0
		return true
	if e.has("fuse"):
		e.fuse-=dt
		if e.fuse<=0:
			hazard(e.x,e.k,.18,23,16);pool(e.x,e.k,"acid",.15,23);e.hp=0;return true
	if e.has("flight"):flight_tick(e,dt);return true
	if e.boss:return false
	if sid in [2,18,29,35] and not e.awake:
		if e.hp>=e.max and (sid==2 or dist>({18:114,29:90,35:59}.get(sid,0))):return true
		e.awake=true;e.cd=.55;burst(e.x,COLORS[e.k])
	return false
func wander(e,v,dist,dt):
	var i=species(e)
	if i>=73:
		var side=1 if e.step%4<2 else -1
		var speed=[37,61,16,13,28,22][i-73]
		var approach=clampf((dist-[67,10,72,45,89,39][i-73])*.74,-20.,42.)
		e.x+=dt*(v*approach+v.orthogonal()*side*speed)
		e.x=e.home+(e.x-e.home).limit_length(129.)
		return
	if i in [12,20,24,26,29,36,46,61,71,72]:return
	if i==52:
		var a=e.x-e.home
		e.x+=(v if a.length()<1 else a.normalized().orthogonal()+a.normalized()*clampf((69.-a.length())*.06,-1,1))*dt*55
		return
	if e.boss:
		if i in [55,57,58,66,68,69]:e.x+=(v*clampf((dist-89)*.7,-28,32)+v.orthogonal()*24)*dt
		else:e.x+=v*(20+e.k*2)*dt
		return
	var speed=41
	if i in [1,15,23,38,50]:speed=22
	if i in [13,19,31,41,48]:speed=56
	if i==7 and party.any(func(a):return lit(a) and e.x.distance_to(a.x)<130):speed=77
	if i in [4,14,18,22,25,28,31,34,42,44,49]:
		slide(e,(v.orthogonal()*25+v*clampf(dist-86,-25,42))*dt)
	elif i in [2,3,6,17,21,27,33,39]:
		if dist>67:slide(e,v*dt*24)
	elif i==19:slide(e,(v.orthogonal()*39+v*clampf(dist-26,-12,43))*dt)
	else:slide(e,v*dt*speed)
func reach(e):
	var i=species(e)
	if i in [4,14,16,18,22,24,25,26,28,29,31,34,36,42,43,44,45,49]:return 140
	if i in [5,13,19,20,23,40]:return 56
	return 91

func note_nearby(e):
	if not e.get("identified",false):
		e.identified=true
		pop(e.x,foe_name(e),"ffd78b")
