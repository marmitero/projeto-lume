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
		spawn(a,zone(a),false,src.randi_range(0,2))
func trim_wildlife():
	for e in enemies.duplicate():
		if e.boss:continue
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
func spawn(q,k,boss=false,kind=0):
	var h=(240+135*k if boss else 32+13*k)*(1.42 if alive==2 else 1.0)*[1.0,.74,1.32,1.0][mode]
	var e={"x":pos(q),"home":pos(q),"k":k,"type":kind,"boss":boss,"hp":h,"max":h,"cd":1.25,"hit":0.0,"rush":Vector2.ZERO,"warn":0.0,"ang":0.0,"step":0,"awake":false}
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
	if not t in usable:
		var best=2.6
		for x in range(-2,3):
			for y in range(-2,3):
				var a=tile(p.x)+Vector2i(x,y)
				if cell(a) in usable and near(a,tile(p.x))<best:
					best=near(a,tile(p.x));q=a;t=cell(q)
	if not open(zone(q)) or near(q,tile(p.x))>3:return
	match t:
		"scroll":p.menu=6;p.row=zone(q)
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
			if cell(a)=="" and open(zone(a)) and near(a,HOME)>10 and enemies.size()<200:spawn(a,zone(a),false,tick%2)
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
	var crit=randf()<(.22 if active(p,"ring") else .08)
	var dmg=int(n*(1.6 if crit else 1.0)*(1+skill(p,sk)*.018+(.25 if p.buff>0 else 0.0)+(.08 if p.food>=75 else -.22 if p.food<20 else 0)))
	e.hp-=dmg;e.hit=.12;impact(e.x,e.k,12)
	gain(p,sk);burst(e.x,"ffe094");pop(e.x,str(dmg)+("!" if crit else ""));sound(0)
	if e.hp<=0:
		gain(p,3,4);add(p,"coin",3);add(p,"food")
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
				if p.x.distance_to(e.x)<26 and aim.dot(p.x.direction_to(e.x))>-.1:hit(p,e,6,2)
		"pick","sword":
			if key=="pick" and cell(q)!="":mine(p,q);return
			sound(4)
			for e in enemies:
				var delta=e.x-p.x
				if delta.length()<(56 if e.boss else 36) and (delta.length()<17 or aim.dot(delta.normalized())>-.05):
					hit(p,e,19+p.gear.sword*7+22*int(quantity(p,"legend")>0) if key=="sword" else 9+p.gear.pick*3,2)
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
		if s.k==4:s.v=s.origin*(1.-s.age*.97)
		if s.x.distance_to(s.path[-1])>2.5:
			s.path.append(s.x)
			if s.path.size()>10:s.path.pop_front()
		s.t-=dt;s.x+=s.v*dt
		var q=tile(s.x)
		if s.id<0:exposed(q)
		if cell(q) in ["edge","stone","ore","wall","tree"]:s.t=0
		if s.id<0:
			for p in party.slice(0,alive):
				if s.x.distance_to(p.x)<10:hurt(p,s.n,s.sk==1);s.t=0;break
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
				if s.x.distance_to(e.x)<(31 if e.boss else 12) and open(e.k):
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
		projectile(e.x+axis*9,axis*speed,-1,dmg,int(e.k in [1,4] or e.type==2),2.55,e.k,bend,lag*j)
func enemy_attack(e):
	var k=e.k
	var heavy=e.hp<.5*e.max
	var direction=Vector2.from_angle(e.ang)
	var spot=e.aimpoint
	var flank=direction.orthogonal()
	var power=15+k*3
	var spin=1 if e.step%2 else -1
	impact(e.x,k,16 if e.boss else 8)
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
	# Each family also changes its rhythm or trajectory with the region.
	match e.type:
		0:
			e.rush=direction*(185+9*k)
			match k:
				1:hazard(e.x,k,.95,19,8+2*k)
				2:fan(e,e.ang,2,.85,84)
				3:hazard(spot,k,1.2,16,14)
				4:fan(e,e.ang+PI,3,.4,92)
				5:fan(e,e.ang,4,.58,77,0,.08)
				6:fan(e,e.ang,3,TAU/3,74,.67)
				7:
					for j in 3:hazard(e.x+direction*j*21,k,.8+.13*j,18,19)
				8:
					fan(e,e.ang,5,.45,99,-spin*.5)
					hazard(spot,k,1.25,26,23)
		1:fan(e,e.ang,1+k%3,.31,99+k*6,spin*.48 if k>=3 else 0.,.11 if k>=6 else 0.)
		2:
			for i in 1+int(k/3):hazard(spot+flank*29*(i if i<2 else -1),k,.85+i*.2,18+k%3*3,9+k*2)
	e.cd=1.6+.33*e.type
func ai(dt):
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
		if not open(e.k) or (e.boss and progress<e.k):continue
		var p=party[0]
		if alive==2 and party[1].x.distance_squared_to(e.x)<p.x.distance_squared_to(e.x):p=party[1]
		var dist=e.x.distance_to(p.x)
		if dist>345:
			if e.boss:e.awake=false;e.x=e.home;e.rush=Vector2.ZERO;e.warn=0
			continue
		e.hit-=dt;e.cd-=dt
		var v=e.x.direction_to(p.x)
		if e.boss:
			if dist<152 and not e.awake:
				e.awake=true;known[e.k]=1;e.cd=.94
				uncover(tile(e.home),11,seen)
				for y in range(-11,12):
					for x in range(-11,12):
						var q=tile(e.home)+Vector2i(x,y)
						if seen.has(q):remember(q)
			if not e.awake or e.home.distance_to(p.x)>252:
				e.x=e.x.move_toward(e.home,56*dt);e.awake=false;e.warn=0;e.rush=Vector2.ZERO;continue
		elif dist>141:continue
		if e.warn>0:
			e.warn-=dt
			if e.warn<=0:enemy_attack(e)
		elif e.rush.length()>12:
			if e.boss:e.x+=e.rush*dt
			else:slide(e,e.rush*dt)
			e.rush=e.rush.move_toward(Vector2.ZERO,435*dt)
		else:
			if e.boss:
				if e.k in [1,4,6,7]:e.x+=(v*clampf((dist-89)*.7,-28,32)+v.orthogonal()*24)*dt
				else:e.x+=v*(20+e.k*2)*dt
			elif e.type==0:slide(e,v*dt*38)
			elif e.type==1:slide(e,(v.orthogonal()*25+v*clampf(dist-83,-29,39))*dt)
			elif dist>56:slide(e,v*dt*27)
			if e.cd<=0 and (e.boss or dist<([80,136,112][e.type])):
				e.step+=1;e.aimpoint=p.x;e.ang=v.angle()
				exposed(tile(e.x))
				e.warn=.62 if e.boss else .44
		if dist<(29 if e.boss else 14):
			hurt(p,19+e.k*3 if e.boss else 10+e.k*2,e.type==2)
			if e.boss and e.rush.length()<12:e.x-=v*minf(30-dist,68*dt)
func update_player(p,dt,v):
	animate(p,dt);clean_bar(p)
	for key in ["cd","dash","ifr","pet","nt","buff","slow","summon","shake","flash"]:p[key]-=dt
	p.mp=minf(80,p.mp+dt*(2 if p.guard else 9))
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
			if open(e.k) and e.x.distance_to(p.x)<134:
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
