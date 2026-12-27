extends RefCounted
const LABELS=["Corpo","Pele","Cabelo","Cor do cabelo","Olhos","Camisa","Calça"]
const OPTIONS=[
["Leve","Forte"],["Marfim","Mel","Cobre","Castanha","Ébano"],
["Curto","Coques","Trança","Ondulado","Moicano","Capacete"],
["Cacau","Acobreado","Trigo","Prata","Índigo","Rosa","Ébano"],
["Mar","Mel","Verde","Violeta","Carvão"],
["Âmbar","Turquesa","Framboesa","Violeta","Folha","Azul","Marfim","Carvão"],
["Ardósia","Terra","Petróleo","Ameixa","Areia","Noite"]]
const PALETTE=[[],["ffd7ae","f3ae70","d8834c","a55b3b","6e4036"],[],["85402f","d34620","f1ab42","ccd6e8","5e46a4","df5181","352644"],["329eea","ea9437","4ec16f","b173fc","493050"],["fa6627","21c8bc","db3760","9959f2","67ae36","3b80f5","f7e7b0","514866"],["39426a","7c4832","17606a","682e62","d3ad6b","251e40"]]
static func color(a,i):return Color(PALETTE[i][a[i]])
static func default_style(i):return [1,1,5,0,1,0,0] if not i else [0,2,1,1,0,1,3]
# Hand-drawn pixel layers. Sprite coordinates are shared by the portraits, poses and reflections.
const W=29
const H=37
const CX=14
const SOLE=34
const ANCHOR=31
const INK=Color("21172d")
const IVORY=Color("fffbdf")
const GOLD=Color("ffbd4c")
var cache={}
var rows=[]
var pal={}
var flip=false
static func blink(t):
	return fposmod(t,4.63)>4.50 or (fposmod(t,9.26)>.21 and fposmod(t,9.26)<.30)
static func shoulder(look,d,side):
	var wide=look[0]
	if d in [1,2]:
		var sign_x=-1 if d==1 else 1
		return Vector2((-1 if side==sign_x else 2)*sign_x,21-ANCHOR)
	return Vector2((4+wide)*side,21-ANCHOR)
func palette(a):
	var s=color(a,1);var c=color(a,5);var p=color(a,6);var h=color(a,3);var e=color(a,4)
	# Shadow ramps lean towards violet. Lit planes pick up the lantern's warm rim.
	pal={"#":INK,"+":"fffbe8","!":IVORY,
	"a":s.lerp(Color("5e2333"),.64),"b":s.lerp(Color("a2352f"),.33),"s":s,"S":s.lerp(Color("fff1bd"),.44),"r":s.lerp(Color("ff6456"),.56),
	"i":e.lerp(INK,.42),"e":e,"E":e.lerp(Color("fdffb4"),.55),"w":"fff4da",
	"u":h.lerp(Color("1e102b"),.74),"v":h.lerp(Color("341432"),.5),"h":h,"H":h.lerp(Color("ffbd7a"),.35),"J":h.lerp(Color("fff7ce"),.63),
	"d":c.lerp(Color("231639"),.73),"f":c.lerp(Color("382051"),.43),"c":c,"C":c.lerp(Color("ffe69d"),.47),"L":c.lerp(IVORY,.80),
	"p":p,"P":p.lerp(Color("a7cdff"),.34),"q":p.lerp(INK,.5),
	"l":"492332","m":"8e4432","n":"c86d37","N":"f5a658",
	"z":"883931","g":"d67b23","G":GOLD,"Y":"fff48e",
	"t":"163557","j":"146982","k":"21beb3","K":"8df8cf",
	"1":"29304c","2":"485d81","3":"82a1b8","4":"cce6e8","5":"fff5d4"}
	for key in pal:
		if pal[key] is String:pal[key]=Color(pal[key])
func put(x,y,id):
	if flip:x=W-1-x
	if x>=0 and x<W and y>=0 and y<H:rows[y][x]=pal[id]
func stamp(x,y,pattern,mirror=false):
	for j in pattern.size():
		var row=pattern[j]
		for i in row.length():
			var c=row[i]
			if c!=".":put(x-i if mirror else x+i,y+j,c)
func block(x,y,w,h,id):
	for j in h:
		for i in w:put(x+i,y+j,id)
func brow(d,closed):
	if d==3:return
	var side=d in [1,2]
	if side:
		stamp(10,9,["..aabbbsbba","..bssSssssa","..bsSsssssba","..bsSssssSsb","..bssssssSSsb","..bsssssssbb","..absssssss#","...assssbb#","...aabbaa#"])
	else:
		stamp(6,9,[".aabbbbbbbbbaaa.",".bssSSSSsssssbb.",".bssSSSSsssssbb.","absssSSSSsssssba","bssssssSSsssssbb","absssssssssssbba",".bsssssSsssssbb.",".absssssssssbba.","..absssssSsbba.","....aabbbbaa."])
	# Ears and the little brass studs.
	if side:
		stamp(9,12,[".aaa","aSSsb","asrba",".bba",".YG.",".g."])
		stamp(19,10,["uva"])
	else:
		for sign_x in [-1,1]:
			stamp(5 if sign_x<0 else 23,12,[".aa","aSs","abr",".ab",".Y.",".g."],sign_x>0)
	for x in ([18] if side else [9,17]):
		if closed:
			stamp(x-1,12,[".sss.",".sss.","u###u",".rrs."])
		else:
			stamp(x,11,["###","#+i","#ie","#eE",".a."])
			put(x-1 if x<=9 else x+3,11,"u")
			put(x-1 if x<=9 else x+3,12,"w")
		if x==9:stamp(x-1,15,["rrS"])
		else:stamp(x,15,["Srr"])
	if side:
		stamp(20,16,["la"])
	else:
		stamp(13,16,[".aa","..."])
		put(14,14,"S")
func cap(d):
	var side=d in [1,2]
	stamp(5,1,[".......#####","....##fffccff##","...#fCCLccccccff","..#fCLCcfcCfccccf",".#cLCCccfCCfccccc#",".#CCcccffccfccfcfd#","#fcccfffdffdfcfffdd","#dffllm1111111lllll","#cfCCCCCCCCcccccccff","#dfffffffddddddffdd"])
	for i in [7,21]:
		stamp(i,7,["YG","gz"])
	if d==3:
		stamp(11,7,["#33333#","#1llm1#",".#222#"])
		return
	var x=21 if side else 14
	stamp(x-4,2,["...###...","..#343#..",".#3YYY2#.","#3Y!++G1#","#4Y!+YG2#","#2GYYGg1#",".#2Ggg1#.","..#121#..","...###..."])
	if side:
		stamp(20,9,["cCccff#","ddd###"])
		stamp(10,7,[".33.","3Gg1","12l1","#11"])
func bun(x,y):
	stamp(x,y,["...####","..#hHHv#",".#HHJhhv#","#vHJHhvh#","#hHHhvhhv#","#hhhhvvhv#","#vvhhvvu#",".#uhvvuu#","..##uu##"])
func hair(a,d,f):
	var style=a[2];var side=d in [1,2]
	if style==1:
		if side:bun(1,1)
		else:bun(1,1);bun(18,1)
	# Crown, with a soft stepped hairline.
	stamp(5,2,["......#######","....##vhHHhhv##","..##hHHHHhhvhhv##",".#hHHJhHhhhvvhhhv#",".#HHhHHhhhvvhHhhv#","#vhhhHhhvhvhhhhvvv#","#hvvhhhvvhhhhhvvvv#","#vvhhhvhhhvhvvvuvu#","#uvvvuvvuvvvuvvuuu#","#uvvuuvuvuuuvuvvuu#","#uvv...........uvu#",".#uv...........uu#",".#uu...........uu#","..#u...........u#"])
	if style in [2,3]:
		for x in [4,24]:
			stamp(x,9,[".vhv","vhHh","hhhv","vhvv","vhvh","uhhh","uhhv","vvvu","uhv.","uu.."],x==24)
	if d==3:
		stamp(5,8,["uhhhhHhhhHHhhhvhvvv","vhHHhHHhhhvhhHhhvhv","vhHhhhhhhvhhhHhhvhv","uvhhvhhvhvvhhvhhvvu","uvhvvhhvvhhvvvhvvvu",".uhvvhhvvhvvhvvvvu.",".uvhvvhhvvhvvvvvuu.","..uvuvvvuvuvvvvuu..","...uuvuvuvuvuuuu...",".....uuuuuuuu......"])
		if style==2:
			stamp(11,12,["vhhHhvv","uvhhhvu",".ukKku.",".utjtu."])
			for i in 4:
				stamp(12+i%2+(1 if i>1 and f%8 in [2,3] else 0),16+i*2,["vHhhv","uhhvu",".vvu."])
			stamp(13+int(f%8 in [2,3]),24,[".Gg.","vhhu","uhv."])
		if style==3:
			stamp(6,15,["vHhhvvhhvvhhhvvvv","vhHhhvvhhvhHhvvu","uvhHhvvhhvhhvvvvu",".uvhhvvhvhhvvvvv","uvvvvhhvvhhvvvuu","vhvvvhhvvhvvvvvu","uvuuuvvvuvvuvvu","..u..uu..uu.uu"])
	else:
		if side:stamp(5,9,["uvhHhvhvu","uvhHhvhuu","uvhhvvu","uvhvuu","uvvvu",".uvvu","..uu"])
		brow(d,f>=8)
		match style:
			0:
				stamp(5,1,[".....##...##","....#hH###Hh##","...#HJJHHHhHHh#","..#HHHhhHhHHhhv#.##",".#HHhhvvhHHhvhvhvh#",".vhhvhhHHhhvhvhhhu",".vhhhHHHhhvhvhhvu",".hHHJJhhvvhvhvvhu","vhHhhhvvhvvuvvuuv","vvhhvvuvuu..u...u","uvvvu..u.........u",".uvu.............u","..u"])
			1:
				stamp(5,4,["...hHHhHhhhhHhhv","..hHJJHhhvHHHhhh",".hHHHhhhvhhHJJHhh",".hhhvhhvvhhhhhHhh","vhvvhhvvuuvhhvhhv","vvhhvvu....uvhhvv","uhhvu.......uuvvh","uhvu..........uvu",".uu............u"])
				for x in ([6] if side else [6,22]):stamp(x-1,5,[".G.","YgG",".g."])
			2:
				stamp(6,4,["...hHHHHHhvhHh","..hHHJHJHHhhhhh",".hHHJHHhhhvhhHhh","HHHHhhhhhvvhhhHhv","hhhhhvvvuvvhhvhhv","hhvvvuu..uvhvvuuv","vvu.......uvvu..v","u..........u....u"])
				var bx=5 if side else 6
				for i in 4:stamp(bx+i%2-2+(-1 if i>1 and f%8 in [2,3] else 0),14+i*2,["vHhhv","uhhvu",".vvu."])
				stamp(bx-1-int(f%8 in [2,3]),22,["uGgu","vhhu",".vu."])
			3:
				stamp(5,3,["....hHHHHhhhhhh","..hHJJHHhhhhHhhh",".hHHHhhhhhvvhhHHh",".hhhvvhHHhhvhHJHh","hHHhhHJHhhvuvhHhh","hhHHHhhhvvu.uvhhv","hvhHHhhvu....uvhh","vvhhvvu.......uvh","uhhvu..........uv","uvu.............u"])
				for x in [4,24]:stamp(x,13,["vhv","hHh","vhv","uvh","uvv",".vh","uvu",".u."],x==24)
			4:
				stamp(5,8,["vhhhhhvuhhhhuhuuhhv","uvvvuvbuvuvbvvvuvuu","ubsssbb..u..bbsssbv"])
			5:cap(d)
	if side and style!=4:
		stamp(11,9,["vvhu","uvh","uv","u"])
		stamp(8,12,[".v","uv","uu","uv","u"])
		if style==2:stamp(5,13,["hvh","vuv"])
	if style==4:
		var crest=7 if side else 10
		stamp(crest,0,["....#..##","..##H##Hh#",".#hHJJHhh#","#vHHHhhvvh#","#hJhvvhhvv#",".hHHHhhvu#",".vhhhvhvu",".uvhvvhu","..uvhvu","...uvu"])
		if side:stamp(7,7,["vhhvuhHHhvv","uhvuhhvvuu","uuvhvu","u.vvu"])
	if d==3 and style==5:cap(d)
func boot(x,y,side,back,far):
	# Split sole, leather piping and a metal buckle.
	var m=x>CX and not side
	var left=x+2 if m else x-2
	stamp(left,y,["pPPpq","pPppq","pPppq","pPppq","pPppq","lmmml","lnnm.",".mmn.",".lll."],m)
	if side:
		stamp(left,y+5,["mnnml","lGmml","mnmnNnm","lllllll"])
	elif back:stamp(left,y+5,["lmnml",".mmm.",".nml.",".lll."],m)
	else:stamp(left,y+5,["mnml.","lGml.","Nnmm.","llll."],m)
	if far:block(x-2,y+1,4,3,"q")
func legs(a,d,f):
	var side=d in [1,2]
	var spread=[0,1,2,1,0,-1,-2,-1][f%8]
	var gap=3 if not side else 1
	if side:
		boot(CX+gap+1-spread,25-int(spread>0),true,false,true)
		boot(CX-gap+spread,26-int(spread<0),true,false,false)
	else:
		for i in [-1,1]:
			var dy=clampi(spread*i,-1,1)
			boot(CX+gap*i,26+dy,false,d==3,false)
func jacket(a,d,armor):
	var wide=a[0]
	var side=d in [1,2]
	if side:
		stamp(9,18,["..ddaaab","dfcccffccf","fcCcccccccf","fccccffcccf","dfcccfcccff","dfccfccfcff","dffccfffffd","dllllmmnll","lmmnnnmlGg","llmmlllldd",".dffddffd"])
	else:
		for j in range(19,26):
			block(9-wide,j,11+2*wide,1,"f")
			block(10-wide,j,9+2*wide,1,"c")
		stamp(9,17,["...aaaba...","..bbsSsab..",".fCcsbscCf.","cCcCccCcCcf","cCccLcCcccf","fcfcccccfcf","fccccccfcff","dfccccccffd","llmllmlllll","mnnmGYGnnml","lmmlGzglmml",".dfccfcffd."])
		if wide:
			for x in [8,20]:stamp(x,24,["f","l","m","l"])
	if armor:
		if side:stamp(11,20,["12322231","23444332","34223443","23323332","12223221"])
		else:stamp(9,20,["23323132332","34434143443","23344344332","12323332221","21231113212"])
	if d==3:
		stamp(8,18,["..jjjjjjjjj..",".tkKKkkkkkkjt","tjkkjjjjkjjtt","ltjjttttjjtll","lmnnnnnnnnmml","mnNNnnnNNnnml","lnnnmmGmmnnml","lmmmlmGmlmmml","llmnnmlmnnmll","llmmmmmmlmlll",".lllllllllll."])
	elif side:
		stamp(7,19,["..ttkkkKKkkkkk",".tjkjjjjjjkkkj","llmttttttttjj","mnNNnl...lm","lnnnml..lm","mmGmml.lm","lmllml","lmnnml",".lmml"])
	else:
		# Bandolier, pouch, scarf and shell pin.
		stamp(9,19,["........nm.",".......nml.","......nml..",".....nml...","....nml....","...nml.....","..nml......"])
		stamp(8,23,[".lll.", "mnNnl","lmgml","lllll"])
		stamp(9,18,[".tkksbskkt.","jKkkkckkkKj","tjkKKKkkjt.",".ttjjjjtt..","..kt..t...."])
		stamp(10,20,[".G.","YgG",".z."])
func sleeve(x,y,mirror,armor):
	var sleeve_rows=["..Ccc","cCccf","Ccccf","cccf.","fffd.","4531.","ssba.","bSba.",".ab.."]
	if armor:sleeve_rows=["..43c","34432","43232","3221.","22gd.","4511.","nnml.","mNml.",".ll.."]
	stamp(x,y,sleeve_rows,mirror)
func arms(a,d,f,armor):
	var offset=[0,1,1,1,0,-1,-1,-1][f%8]
	if d==1 or d==2:
		sleeve(11-offset,20,false,armor)
	else:
		sleeve(6-a[0],20+offset,false,armor)
		sleeve(22+a[0],20-offset,true,armor)
func blank():
	rows.clear()
	for y in H:
		var row=[]
		row.resize(W);rows.append(row)
func finish(outline=true):
	var runs=[]
	for y in H:
		var start=0;var last=null
		for x in W+1:
			var c=rows[y][x] if x<W else null
			if outline and c==null and x<W:
				if (x>0 and rows[y][x-1]!=null) or (x+1<W and rows[y][x+1]!=null) or (y>0 and rows[y-1][x]!=null) or (y+1<H and rows[y+1][x]!=null):c=INK
			if c!=last:
				if last!=null:runs.append([start,y,x-start,last])
				last=c;start=x
	return runs
func layers(a,d,f,armor=false):
	var code=str(a)+"/"+str(d)+"/"+str(f)+"/"+str(armor)
	if cache.has(code):return cache[code]
	if cache.size()>=144:cache.clear()
	palette(a);flip=d==1
	blank();legs(a,d,f);var feet=finish()
	blank()
	if d in [1,2]:sleeve(17,20,false,armor)
	var rear=finish()
	blank();jacket(a,d,armor);var cloth=finish()
	blank();arms(a,d,f,armor)
	# Shade the outer edge of each sleeve while allowing the inner seam to meet the shirt.
	var cuffs=finish()
	if d in [1,2]:
		cuffs=cuffs.filter(func(r):return not (r[3]==INK and r[1]<=23))
	if d in [0,3]:
		var edge=4+a[0]
		cuffs=cuffs.filter(func(r):return not (r[3]==INK and r[1]<=24 and abs(r[0]-CX)<edge+1))
	blank();hair(a,d,f);var head=finish()
	var result={"rear":rear,"feet":feet,"cloth":cloth,"cuffs":cuffs,"head":head}
	cache[code]=result
	return result
func parts(a,d,f,arms_on,armor=false):
	var item=layers(a,d,f,armor)
	if not item.has("flat"):
		blank()
		for layer in [item.feet,item.rear,item.cloth,item.cuffs,item.head]:
			for r in layer:
				for j in r[2]:rows[r[1]][r[0]+j]=r[3]
		item.flat=finish(false)
	return item.flat if arms_on else item.feet+item.cloth+item.head
