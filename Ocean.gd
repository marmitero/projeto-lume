extends RefCounted
# Native-pixel drawing. Each camera owns its own visibility mask and cache.
const sheet=preload("res://arte/recife.png")
const NEIGHBORS=[Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP,Vector2i(1,1),Vector2i(-1,1),Vector2i(-1,-1),Vector2i(1,-1)]
const DEEP=["ffffff","ffdcf7","d5f2ff","acffdf","a4fff5","ffe6ee","d7acff","f0a3e4","b394ff"]
const LIT=["ffffff","ffedf6","cce9ff","adffdc","b5fff7","ffeece","e4caff","ffbedf","c5b4ff"]
var v
var g
var z
var tm
var frame
var water={}
var shores={}
var ledges={}
var mirrors=[]
var bridges=[]
var details=[]
var source=null
var active={}
func begin(view):
	v=view;g=v.g;z=v.z;tm=g.clock
	if source!=g.worldseed:
		source=g.worldseed;shores.clear();ledges.clear()
	frame=int(tm*10)%32
	water.clear();mirrors.clear();bridges.clear();details.clear()
	active=g.mist.get(v.idx,{})
	if shores.size()>3800:shores.clear();ledges.clear()
func tag(a,k,h,t):
	if t=="bridge":bridges.append(a)
	if t=="sea":
		if not shores.has(a):
			var mask=0
			for i in 8:
				if not g.cell(a+NEIGHBORS[i]) in ["sea","bridge"]:mask|=1<<i
			shores[a]=mask
			if not mask&8 and not g.cell(a+Vector2i(0,-2)) in ["sea","bridge"]:ledges[a]=true
		var entry=[a,k,h,v.point(g.pos(a))-Vector2(8,8)*z,shores[a]]
		water[a]=entry
		if a in active or g.near(a,g.tile(v.p.x))<10:details.append(entry)
	elif t in ["torch","oven","beacon","light","gate","tree","bush","stone","ore","wall","anvil","bench","pot","chest"] and a in active:
		mirrors.append([a,k,h,t])
func patch(x,y,w,h,dest,alpha=1.,tint=Color.WHITE,tex=sheet):
	if alpha<=.004 or w<=0 or h<=0:return
	var c=Color(tint,alpha)
	var b=Rect2(dest.round(),Vector2(w,h)*z)
	v.draw_texture_rect_region(tex,b,Rect2(x,y,w,h),c)
	if g.capture:v.records.append(["o" if tex==sheet else "s",x,y,w,h,b.position.x,b.position.y,z,c.to_html()])
func visible_at(pt):
	return g.tile(pt) in water
func speck(x,y,color,width=1):
	var pt=Vector2(round(x),round(y))
	if not visible_at(pt):return
	if width>1 and not visible_at(pt+Vector2(width-1,0)):width=1
	var u=v.point(pt)
	v.rect(u.x,u.y,width*z,z,color)
func clipped(x,y,w,h,pt,alpha,tint=Color.WHITE,tex=sheet):
	# Split into tile intersections to prevent drawing across islands, bridges or fog.
	var box=Rect2i(Vector2i(pt.round()),Vector2i(w,h))
	var first=box.position/16
	var last=(box.end-Vector2i.ONE)/16
	for j in range(first.y,last.y+1):
		for i in range(first.x,last.x+1):
			var a=Vector2i(i,j)
			if not a in water:continue
			var r=box.intersection(Rect2i(a*16,Vector2i(16,16)))
			var d=r.position-box.position
			patch(x+d.x,y+d.y,r.size.x,r.size.y,v.point(Vector2(r.position)),alpha,tint,tex)
func bottom(e):
	var a=e[0];var k=e[1];var h=e[2];var u=e[3];var mask=e[4]
	patch((a.x%16)*16,256+(a.y%16)*16,16,16,u,1,Color(DEEP[k]))
	if a in ledges:patch(896+(a.x%8)*16,256,16,16,u,.90,Color(LIT[k]))
	if mask&8:patch(896+(a.x%8)*16,272,16,16,u,.98,Color(LIT[k]))
	if mask:patch(((a.x+3*a.y)%4)*256+(mask%16)*16,(mask/16)*16,16,16,u,1,Color(LIT[k]))
func garden(e):
	var a=e[0];var h=e[2];var mask=e[4]
	var pt=g.pos(a)
	if h%9==1 or (mask and h%13==5) or (mask&8 and h%4==1):
		var id=(h/17+3*a.y+7*a.x)%32
		var root=pt+Vector2((h/9)%6-3,4+(h/87)%5)
		if mask&8:root.y+=7
		if mask&4:root.x+=4
		if mask&1:root.x-=4
		if not visible_at(root):return
		if id%8 in [0,1,2,3] and a in active:v.glow(root+Vector2.UP*14,24,"40293c")
		var fx=(id%8)*32+256
		var fy=(id/8)*32+256
		for j in 4:
			var drift=round(sin(tm*1.55+pt.x+j*.27)*(1-j*.26))
			clipped(fx,fy+j*8,32,8,root+Vector2(-16+drift,-27+j*8),.94 if j<3 else .80)
		if h%3==1:
			var up=fposmod(tm*6+h%19,20)
			var q=root+Vector2(round(3*sin(tm+h)), -17-up)
			speck(q.x,q.y,Color(.58,.93,1,.7-up*.034))
	elif h%24==4:
		var time=tm*.61+h%250
		var sign_x=1 if cos(time)>0 else -1
		var f=(int(tm*8)+h)%8
		for i in (2 if h%5<2 else 1):
			var fish=pt+Vector2(14*sin(time-i*.55),4*cos(time*1.9+i)+i*6)
			if visible_at(fish):clipped(256+f*24,400+16*int(sign_x>0),20,12,fish-Vector2(9,6),.7)
func surface(e):
	var a=e[0];var h=e[2];var u=e[3];var mask=e[4]
	var x=(a.x%8)*16+(frame%8)*128
	var y=(a.y%8)*16+(frame/8)*128
	patch(x,y+512,16,16,u,1 if mask!=0 else .54)
	patch(x,y+1024,16,16,u,.96)
	var f=(int(tm*5))%8
	for i in 4:
		if not mask&(1<<i):continue
		var d=NEIGHBORS[i]
		if not g.seen.has(a+d):continue
		var along=a.x if i%2 else a.y
		patch(512+(along%12)*16+(i%2)*192,256+16*(8*(i/2)+f),16,16,u+Vector2(d)*2*z,.98,Color(LIT[e[1]]))
	if h%5==3:
		var pulse=sin(h%123+tm*2.4)
		if pulse>.63:
			var pt=g.pos(a)+Vector2((h/7)%10-5,(h/17)%10-5)
			var c=Color(.84,1,1,(pulse-.63)*2.7)
			speck(pt.x-1,pt.y,c,3)
			if pulse>.91:
				speck(pt.x,pt.y-1,c);speck(pt.x,pt.y+1,c)
func reflection(item):
	var a=item[0];var k=item[1];var h=item[2];var t=item[3]
	var down=a+Vector2i.DOWN
	var lamp=t in ["torch","beacon","oven","light","gate"]
	var base=g.pos(a)
	var side=0
	if down not in water:
		if not lamp:return
		var q=a
		for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i(-1,1),Vector2i(1,1)]:
			if a+d in water:q=a+d;break
		if q==a:return
		side=q.x-a.x
		base=g.pos(q)+Vector2(-5*side,-6)
	else:
		var key=t
		if t in ["tree","bush"]:key+=str(k)
		if t in ["stone","ore"]:key="w"+str(k)+"_"+str(h%5)
		if t=="torch":key="flame0"
		var r=v.reg[key]
		var n=mini(32,int(r.size.y*.65))
		for j in n:
			var f=sin(j*1.73+tm*2.6+h%79)
			if f<-.62:continue
			var offset=round(f*(1+j*.098)+sin(tm*1.6+j*.42))
			var pt=base+Vector2(-r.size.x*.5+offset,8+j)
			clipped(int(r.position.x),int(r.end.y-1-floor(j*1.48)),int(r.size.x),1,pt,(1.-float(j)/n)*.45,Color("a5ccee"),v.atlas)
		base.y+=8
	if not lamp:return
	var warm=t in ["torch","oven"]
	var color=Color("ff9e38") if warm else Color("54ffff")
	for j in range(3,33,2):
		var x=base.x+round(sin(j*5+h%17+tm*3)*(2+j*.16))
		var y=base.y+j
		var strength=maxf(0.,sin(tm*3+h%87+j*2.38)*.47+.51)*(1-(j-3)/32.)
		speck(x-1,y,Color(color,strength*.84),4+j%3)
		if strength>.42:speck(x,y,Color("fff4b7" if warm else "e5ffff",strength*.91),2)
func silhouette(p):
	if not g.tile(p.x) in active:return
	var facing=p.aim if p.guard or p.bar[p.slot]!="" else p.face
	if p.act:facing=p.act.aim
	if p.line!=null:facing=p.x.direction_to(g.pos(p.line))
	var dir=0 if facing.y>.58 else 3 if facing.y<-.58 else 1 if facing.x<0 else 2
	var base=p.x.round()+Vector2(0,7)
	if not (visible_at(base) or visible_at(base+Vector2(0,12))):return
	for run in v.avatar.parts(p.look,dir,0,true,g.active(p,"armor")):
		var j=int((v.Avatar.SOLE-run[1])*.67)
		var bend=sin(j*1.8+tm*3.4)
		if bend<-.62:continue
		var x=base.x+run[0]-v.Avatar.CX+round(bend*1.6)
		var y=base.y+j
		var c=run[3].lerp(Color("337ec2"),.22)
		speck(x,y,Color(c,.44-j*.009),run[2])
func ring(pt,r,alpha,phase,strong=false):
	var n=clampi(int(r*5),20,128)
	for i in n:
		var a=TAU*i/n
		var l=sin(a*5+phase*1.5)+cos(a*8-phase)*.58
		if l<-.65:continue
		var b=r+.54*l
		var x=pt.x+b*cos(a);var y=pt.y+b*sin(a)*.64
		var c=Color("daffff") if strong else Color("75daff")
		speck(x,y,Color(c,alpha*(.68+.21*l)),2 if sin(a)>.68 else 1)
func bobber(p):
	return g.pos(p.line)+Vector2(round(sin(tm*3)*.75),round(sin(tm*5)+(sin(tm*19)*2 if p.fish<=0 else 0.)))
func sat_fish(timer):
	return .75*smoothstep(-.4,0.,timer)*(1.-smoothstep(.7,1.4,timer))
func ripples():
	for a in g.party:
		if g.lit(a):
			var glow=a.x+Vector2(7 if a.aim.x>=0 else -7,-3)
			for j in 12:
				var light=sin(j*4.7+tm*4)
				var x=glow.x+round(2*light+sin(tm+j)*3)
				var y=glow.y+8+2*j
				speck(x-2,y,Color(1.,.65,.29,(1.-j/12.)*(.53+.3*light)),4)
				if light>.15:speck(x-1,y,Color(1.,.97,.59,(1.-j/12.)*.85),2)
		if a.line!=null and a.line in water:
			var pt=g.pos(a.line)
			var bite=a.fish<=0
			for j in (4 if bite else 3):
				var age=fposmod(g.elapsed*(.82 if bite else .50)+j/(4. if bite else 3.),1.)
				ring(pt,3+age*(26 if bite else 16),(.92 if bite else .73)*(1-age),tm+j,true)
			if bite:v.glow(pt,38,"348ad0")
			if a.fish<1.4 and a.fish>-.4:
				var offset=maxf(a.fish,0.)*13.
				var fish=pt+Vector2(1.,.44)*(offset+3)
				var tail=int(tm*10)%8
				clipped(256+24*tail,400,20,12,fish-Vector2(9,6),sat_fish(a.fish))
		if visible_at(a.x):
			if a.moving:
				var dir=Vector2(a.face).normalized()
				var tangent=dir.orthogonal()
				for side in [-1,1]:
					for j in 17:
						var wave=sin(j*.8-tm*8+side)
						if wave<-.48:continue
						var foam=a.x+Vector2(0,5)+dir*(6.-j)+tangent*side*(4+.63*j+.7*wave)
						speck(foam.x,foam.y,Color(.75,.96,1.,(.84-j*.036)*(.86+.17*wave)),2)
			for i in 2:
				var f=fposmod(g.elapsed*.68+i*.5,1.)
				ring(a.x+Vector2(0,4),7+f*10,.56*(1-f),tm+i)
	for e in g.surf:
		var pt=e[0];var age=(g.elapsed-e[1])/e[2]
		if age<0 or age>=1 or not visible_at(pt):continue
		var size=e[3]
		ring(pt,2+age*size,(1-age)*.9,tm+size,true)
		if size>=15 and age<.6:
			for i in 7:
				var path=age/.6
				var t=i*2.39996
				var x=pt.x+round(cos(t)*path*size*.8)
				var y=pt.y+round(sin(t)*path*size*.55-4*path*(1-path)*(6+i%4*2))
				speck(x,y,Color(.78,.96,1,1.-age),2 if i%2 else 1)
func paint():
	if water.is_empty():return
	for a in water:bottom(water[a])
	for e in details:garden(e)
	for a in bridges:
		var pt=g.pos(a)
		for i in 3:
			for j in [-1,1]:
				speck(pt.x-7,pt.y+j*(8+i),Color(.02,.04,.12,.56-i*.16),15)
				var u=v.point(pt+Vector2(j*(8+i),-7))
				if visible_at(pt+Vector2(j*(8+i),0)):v.rect(u.x,u.y,z,15*z,Color(.02,.04,.12,.56-i*.16))
	for item in mirrors:reflection(item)
	for p in g.party:silhouette(p)
	for e in details:surface(e)
	ripples()
