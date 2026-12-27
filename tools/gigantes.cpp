// g++ -std=c++17 -O2 tools/gigantes.cpp -o gigantes && ./gigantes | convert -size 1920x896 -depth 8 rgba:- PNG32:arte/gigantes.png
#include <cmath>
#include <algorithm>
#include <cstdio>
using namespace std;
using C=unsigned;
const C ink=0x130f2a,flax=0xffd675,sun=0xf39532,white=0xfff8d9,sea=0x28dbc4,cyan=0x78feff;
const C teal=sea,au=sun,iv=white;
const double pi=3.14159265358979;
unsigned char sheet[896][1920][4];
int X,Y;double t,S,T;
C mix(C a,C b,double k){k=clamp(k,0.,1.);C o=0;for(int i:{0,8,16})o|=int(((a>>i)&255)*(1-k)+((b>>i)&255)*k+.5)<<i;return o;}
C val(C a,double k){return k<1?mix(ink,a,k):mix(a,0xfffcde,(k-1)*.67);}
void px(int x,int y,C c){if(x<0||x>=160||y<0||y>=128)return;auto q=sheet[Y+y][X+x];q[0]=c>>16;q[1]=c>>8;q[2]=c;q[3]=255;}
void box(int x,int y,int w,int h,C c){for(int i=0;i<w;i++)for(int j=0;j<h;j++)px(x+i,y+j,c);}
void l(int x,int y,int u,int v,C c,int w=1){int n=max(1,max(abs(u-x),abs(v-y)));for(int i=0;i<=n;i++)box(round(x+(u-x)*i/double(n))-w/2,round(y+(v-y)*i/double(n))-w/2,w,w,c);}
void ball(int x,int y,int w,int h,C c){
 for(int j=-h;j<=h;j++)for(int i=-w;i<=w;i++){
 double a=i/(w+.18),b=j/(h+.18),d=a*a+b*b;if(d>1)continue;
 double z=.26+.69*sqrt(1-d)-.20*a-.35*b+.06*sin(i+j*3);
 if(d>.78)z=.51-.16*b+.13*a;
 if(d>.96-.97/(w+h))z=.13;
 if((a+.33)*(a+.33)+(b+.51)*(b+.51)<.061)z=1.45;
 px(x+i,y+j,val(c,floor(z*7)/7.));}}
void gem(int x,int y,int w,int h,C c){
 for(int j=-h;j<=h;j++){int n=round(w*(1.-abs(j)/double(h)));for(int i=-n;i<=n;i++){
 double k=i<0?(j<0?1.32:1.04):(j<0?.91:.61);
 if(i==0||j==0)k+=.27;
 px(x+i,y+j,val(c,abs(i)==n?.32:k));}}
 l(x,y-h+2,x-1,y-2,white);}
void spark(int x,int y,C c,int sz){l(x-sz,y,x+sz,y,c);l(x,y-sz-1,x,y+sz+1,c);box(x-1,y-1,3,3,white);}
void arc(int x,int y,int w,int h,C c,double a=0,double b=2*pi,int th=1){
 for(double i=a;i<=b;i+=.013)box(round(x+w*cos(i))-th/2,round(y+h*sin(i))-th/2,th,th,c);}
void blade(int x,int y,int dx,int dy,int w,C c,int bow=0,C tip=0,int style=0){
 double len=max(1.,hypot(dx,dy));int n=ceil(len)*3;
 for(int j=0;j<=n;j++){double p=j/double(n),q=p*(1-p)*4;
 double cx=x+dx*p,cy=y+dy*p-bow*q;
 double thick=w*(style==1?(1-p):pow(q,.72)*(1.1-p*.51))+.35;
 for(double r=-thick;r<=thick;r+=.42){
  int a=round(cx+dy*r/len),b=round(cy-dx*r/len);
  double k=r>0?.84:1.07;
  if(dy>0)k=1.9-k;
  if(abs(r)<.75)k=1.35;
  if(abs(r)>thick-1.)k=.33;
  if(style==2&&abs(r)>1.6&&int((p*len-abs(r)*.7)*.54)%3==0)k-=.17;
  if(j==n||r>thick-.47)k=.21;
  C col=tip?mix(c,tip,clamp((p-.45)*2.,0.,1.)):c;
  px(a,b,val(col,k));}}
}
void eye(int x,int y,int r,C c){ball(x,y,r+2,r+1,ink);ball(x,y,r,r,c);l(x+1,y-r+1,x,y+r-1,ink,2);box(x-r/2,y-r/2,2,2,white);}
void ribbon(int x,int y,int s,double p,C c){
 int u=x,v=y;for(int i=1;i<55;i++){int a=x+s*(i+6*sin(i*.16+p)),b=y+int(i*.51+10*sin(i*.123+p)*i/55);
 l(u,v,a,b,ink,4);l(u,v,a,b,c,2);px(a,b-1,white);u=a;v=b;}
 gem(u,v,3,5,c);}
void bird(){
 int x=80,y=65+3*S;C blue=0x2c63b4,green=0x1ec6c2;
 // forked swallow tail and long trailing plumes
 for(int j:{-1,1}){
 for(int i=0;i<5;i++)blade(x+j*4,y+4,j*(12+i*7+3*T),49-i*5,6,i%2?green:blue,2,flax,2);
 ribbon(x+j*5,y+15,j,t,flax);
 // Wing coverts follow the shoulder. The tips lag a quarter beat.
 int ex=x+j*(33+3*T),ey=y-13+13*S;
 for(int i=0;i<10;i++){
  int u=x+j*(73-i*3+2*T),v=44+6*i+int(28*sin(t-.59)-i*S*.96);
  int root=ex-j*i*2;
  blade(root,ey+i,u-root,v-(ey+i),7,i%2?0x22448e:blue,5,green,2);}
 for(int i=0;i<8;i++)blade(x+j*11,y-8,j*(48-i*3),-13+i*6+16*S,7,i%2?green:0x168ca5,7,i%3?0xb8ffff:flax,2);
 for(int i=0;i<6;i++)blade(x+j*9,y-7,j*(35-i*3),-14+6*i+13*S,6,0xe0efed,9,flax,2);
 blade(x,y-4,ex-x,ey-y-2,8,0x297c92,8,green);
 gem(ex,ey-4,5,8,sun);gem(ex,ey-4,3,5,cyan);
 for(int i=0;i<3;i++)blade(ex,ey,j*(20+5*i),-20+i*6+7*sin(t-.7),3,flax,5,white);
 for(int i=-1;i<=1;i++)blade(x+8*j,y+15,4*i+j*3,10+i,2,sun,-2,flax,1);
 }
 ball(x,y,16,24,blue);
 for(int i=4;i>=0;i--)for(int j:{-1,1})blade(x+j*4,y-14+i*5,j*(12-i*2),13,6,i%2?green:0xc4f8ec,0,0xf6fdf4,2);
 gem(x,y+6,7,11,sun);gem(x,y+4,4,8,cyan);
 x+=round(T*2);y-=20;
 for(int j:{-1,1}){
 blade(x,y-3,j*21,-23+j*T*3,6,blue,3,teal,2);
 blade(x,y+1,j*30,-11,5,green,5,flax,2);}
 ball(x,y,14,15,0xbbe9f0);
 for(int j:{-1,1}){blade(x+j*3,y,j*16,8,5,blue,-3,green);eye(x+j*7,y,3,au);blade(x+j*2,y-3,j*18,-8,4,white,0,flax);}
 blade(x,y+3,1,14,6,sun,0,flax,1);gem(x,y-11,5,10,au);
 for(int i=-1;i<=1;i++)blade(x,y-16,i*8,-13+(i!=0)*5,3,green,0,flax);
}
void leviathan(){
 int x=80+2*S,y=64+2*T;
 for(int j:{-1,1}){
  ribbon(x+j*6,y-16,j,t,0x51dacf);
  for(int i=0;i<6;i++)blade(x+j*8,y-5,j*(43-3*i),-23+i*8+j*4*S,7,0x075475,6,i%2?0xf06e58:teal,2);
 }
 ball(x,y-2,26,25,0x257985);
 for(int j=-2;j<=2;j++)blade(x+j*7,y-7,j*5,-28+abs(j)*6,6,0xf68151,0,flax,1);
 for(int j:{-1,1}){
  blade(x+j*19,y+2,-j*7,30,8,0xf59556,-5,iv);
  for(int i=0;i<3;i++)eye(x+j*(12+3*i),y-13+5*i,4-i,cyan);
  blade(x+j*10,y-18,j*16,12,5,teal,4,iv);}
 int a=12+2*S;
 ball(x,y+8,18,a+5,0xeb6353);ball(x,y+9,15,a+1,0x300e34);
 for(int i=0;i<16;i++){double q=pi*i/8.;int u=cos(q)*15,v=sin(q)*a;
 blade(x+u,y+9+v,-u/2,-v/2,2,iv,0,0,1);}
 gem(x,y+9,4,6,teal);gem(x,y-15,6,9,au);
}
void segment(int i){
 int x=80,y=64;
 if(i==3){for(int j:{-1,1})for(int n=0;n<4;n++)blade(x,y,j*(21-n*4),16+n*3+3*S,6,0x257985,2,n%2?teal:0xff7240);return;}
 for(int j:{-1,1}){
 blade(x,y,j*(24+2*S),-12,5,0x197995,0,0xe69f64);
 blade(x,y,j*22,10+3*T,4,0x167e83,2,teal);}
 ball(x,y,17,16,0x12385f);
 for(int j:{-1,1})for(int k=-1;k<=1;k++)blade(x,y+k*7,16*j,-7,6,0x248b94,0,teal);
 gem(x,y,8,12,i==1?au:0x1ab099);gem(x,y,4,7,i==1?white:cyan);
}
void knight(){
 int x=80,y=60+3*S;C metal=0x37416d,gold=0xe58e34,v=0x593079;
 arc(x,y-7,42,42,0x714394);arc(x,y-7,39,39,flax);
 for(int i=0;i<12;i++){double a=t*.333+i*pi/6;int u=x+round(42*cos(a)),b=y-7+round(42*sin(a));gem(u,b,2,4,i%3?flax:cyan);}
 for(int j:{-1,1}){
  for(int n=0;n<5;n++)blade(x+j*3,y-10,j*(47-7*n+7*T),48+4*n-abs(2-n)*6,11,n%2?v:0x3d2067,-3,0xb24475,2);
  blade(x+j*7,y+12,j*14,38+2*T,9,metal,0,au);gem(x+j*12,y+26,5,11,flax);
  int u=x+j*31,b=y+13+5*j*T;
  ball(x+j*23,y-6,14,14,metal);gem(x+j*23,y-7,9,12,gold);gem(x+j*23,y-7,5,7,cyan);
  blade(x+j*14,y-7,j*26,-21,7,metal,2,flax);
  ball(u,b,10,10,0x516592);for(int n=-1;n<=1;n++)ball(u+5*n,b+6,3,5,metal);
  if(j<0){
   l(u,b-29,u,b+42,ink,5);l(u,b-29,u,b+41,au,3);gem(u,b-33,9,18,teal);
   for(int m:{-1,1})blade(u,b-17,m*10,-24,5,gold,-4,flax);
   gem(u,b-33,5,11,iv);}
  else {int z=u+6;gem(z,b,17,28,gold);gem(z,b,14,23,metal);gem(z,b,8,15,teal);gem(z,b,3,8,white);}
 }
 ball(x,y+4,17,21,metal);for(int j:{-1,1})for(int i=3;i>=0;i--)blade(x,y+12-i*5,j*17,-8,5,metal,-1,flax);
 gem(x,y+7,9,13,au);gem(x,y+7,6,9,0x27e2eb);spark(x,y+6,cyan,3);
 ball(x,y-18,14,16,metal);gem(x,y-16,11,14,ink);
 for(int j:{-1,1}){blade(x,y-21,j*17,-6,4,gold,0,flax);l(x+j*3,y-16,x+j*8,y-18,cyan,2);blade(x+j*9,y-20,j*10,-19,5,au,0,flax);}
 gem(x,y-30,5,13,flax);gem(x,y-29,2,7,teal);blade(x,y-14,0,12,4,gold,0,flax,1);
}
void drake(int k){
 C a=k==2?0x217fc1:k==4?0x572f9b:0xb62828;
 C b=k==2?0x87eef7:k==4?0xc54dda:0xfe8824;
 C c=k==2?0xecffff:k==4?0x49ebcc:0xffed6e;
 int jx=k==2?5:k==4?-7:0;
 for(int j=-1;j<=1;j++){
  arc(86,110+j*3,48-abs(j)*12,9,val(b,.47),.12+T*.22,2.8+T*.22);
  arc(86,109+j*3,48-abs(j)*12,9,b,3.5+S*.18,5.5,1);}
 if(k==4)for(int j:{-1,1}){
  int u=80+j*48,y=37+S*j*7;
  ball(u,y,14,15,ink);arc(u,y,14,15,b,.6+t,5.7+t,3);arc(u,y,10,10,c,2-t,6.5-t);
  gem(u,y,4,8,c);}
 if(k==5){
  for(int j:{-1,1})for(int i=0;i<7;i++)blade(92+j*7,99,j*(25+4*i),-57+i*7+int(6*sin(t+i)),8,a,4,b,2);}
 // body coils rise behind the jaw, scales travel in staggered rows
 for(int i=0;i<31;i++){
  double w=i/30.;
  int u=round(90+27*sin(w*4.9-.65)+5*sin(t+w*5)+jx),y=round(109-w*63+T*3*w);
  int size=14+int(3*cos(w*7));
  if(i%3==0){
   int dx=17+6*sin(t+w*4);
   if(k==2)gem(u+size+4,y-8,6,14,b);
   else blade(u+size-5,y,dx,-13,7,b,0,c,1);}
  if(i%2==0){ball(u,y,size,size-4,a);ball(u-5,y+2,size-6,7,val(b,.84));
    for(int z=-1;z<=1;z++)blade(u+4*z+1,y-5,4,10,4,a,-1,b,1);}
 }
 int x=61+round(5*T)+jx,y=44+round(4*S),jaw=round(2+2*sin(t+.5));
 if(k==2){
  for(int i=0;i<7;i++)blade(x+5,y+1,13+5*i,-35+4*i,7,b,4,c,1);
  for(int j=-1;j<=1;j++)gem(x+3+j*9,y-23+abs(j)*4,6,14,c);
 }else if(k==4){
  for(int i=0;i<5;i++)blade(x+5,y,14+i*8,-23+i*9+4*T,7,a,7,c,2);
  for(int j:{-1,1})ribbon(x+12,y+8,1,t+j*1.5,b);
  for(int i=0;i<3;i++)gem(x+i*10-7,y-25-i*4,4,6,b);
 }else{
  for(int i=0;i<10;i++){
   int v=44-i*3+5*sin(t+i);
   blade(x+4,y+9,8+i*5,-v,10,a,10,b,2);
   blade(x+6,y+1,6+i*4,-v+9,5,b,2,c);}
 }
 for(int i=0;i<4;i++)blade(x+9,y,20+i*4,-3+i*7,6,a,3,b,2);
 ball(x+1,y,20,17,a);
 // lower jaw and contrasting teeth
 blade(x+6,y+12,-39,7+jaw,8,b,-3,c);blade(x+5,y+8,-39,4+jaw,7,0x521d49,-1,ink);
 for(int i=0;i<7;i++)blade(x-29+4*i,y+15+jaw-i/2,1,-5-i%2,2,iv,0,0,1);
 for(int i=0;i<7;i++)blade(x-31+4*i,y+7,-1,5+2*(i%3==0),2,c,0,0,1);
 ball(x-19,y+3,20,8,a);ball(x-33,y+4,8,6,b);
 l(x-37,y+3,x-33,y+1,ink,2);
 for(int i=0;i<4;i++)blade(x-25+6*i,y-2,5,-7-i*2,3,b,0,c,1);
 blade(x-11,y+3,27,13,9,a,0,b,2);
 eye(x-9,y-2,5,k==4?cyan:au);
 blade(x-17,y-4,33,-14,6,b,-2,c);
 blade(x-2,y-12,25,-20,5,b,-8,c,1);
 blade(x+8,y-3,24,-7,6,a,3,c);
 gem(x+9,y+1,5,8,c);
 for(int i=0;i<3;i++)blade(x-3+i*6,y+8,12,14-i*3,4,b,1,c,1);
 if(k==2)for(int i=0;i<3;i++)gem(x-18-6*i,y+23+jaw,2,6-i,c);
 if(k==4)eye(x+9,y+1,3,c);
 if(k==5)blade(x-32,y+4,-8,-18+hypot(T,1)*3,4,b,0,c);
 for(int j=0;j<8;j++){
  int u=round(81+cos(t*.5+j*2.4)*54),v=round(99-fmod(15.*j+t*80/(2*pi),80));
  if(k==2)gem(u,v,2,4,c);else if(k==4)arc(u,v,3,3,c);else blade(u,v,1,-6,2,b,0,c);}
}
int main(){
 for(int i=0;i<7;i++)for(int f=0;f<12;f++){
 X=160*f;Y=i*128;t=pi*f/6.;S=sin(t);T=cos(t);
 if(i==0)bird();else if(i==1)leviathan();else if(i==3)knight();else if(i==6)segment(f%4);else drake(i);
 }
 fwrite(sheet,1,sizeof sheet,stdout);
}
