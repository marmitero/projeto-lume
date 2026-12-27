// Lume das Marés. Original offline pixel tiles. Run from project root.
// g++ -std=c++17 -O3 tools/oceano.cpp -o oceano && ./oceano > tide.rgba
// convert -size 1024x1536 -depth 8 rgba:tide.rgba PNG32:arte/recife.png
#include <cmath>
#include <algorithm>
#include <cstdint>
#include <cstdio>
using namespace std;
constexpr double tau=6.28318530718;
struct Pixel {uint8_t r,g,b,a;};
Pixel canvas[1536][1024];
double sat(double x){return clamp(x,0.,1.);}
uint8_t bytec(double x){return uint8_t(clamp(round(x),0.,255.));}
struct C {
 double r=0,g=0,b=0;
 C(double r,double g,double b):r(r),g(g),b(b){}
 C(int n):r(n>>16),g((n>>8)&255),b(n&255){}
 C operator*(double f) const{return {r*f,g*f,b*f};}
 C operator+(C a)const{return {r+a.r,g+a.g,b+a.b};}
};
C mix(C a,C b,double t){t=sat(t);return a*(1-t)+b*t;}
void px(int x,int y,C c,double alpha=1){
 if(x>=0&&y>=0&&x<1024&&y<1536)
 canvas[y][x]={bytec(c.r),bytec(c.g),bytec(c.b),bytec(255*alpha)};
}
double h(int x,int y,int s=9){
 uint32_t a=uint32_t(x)*375593731u+uint32_t(y)*673830247u+uint32_t(s)*794877u;
 a=(a^(a>>16))*0x7feb352du;a=(a^(a>>15))*0x846ca68bu;
 return (a^(a>>16))/4294967296.;
}
double fade(double x){return x*x*(3.-2.*x);}
double noise(double x,double y,int n,int s=17){
 int i=floor(x),j=floor(y);double dx=fade(x-i),dy=fade(y-j);
 auto H=[=](int a,int b){return h((a%n+n)%n,(b%n+n)%n,s);};
 return (H(i,j)*(1-dx)+H(i+1,j)*dx)*(1-dy)+(H(i,j+1)*(1-dx)+H(i+1,j+1)*dx)*dy;
}
void dot(int cx,int cy,int w,int z,C color,double alpha=1){
 for(int y=-z;y<=z;y++)for(int x=-w;x<=w;x++)
 if(x*x/((w+.36)*(w+.36))+y*y/((z+.36)*(z+.36))<=1)px(cx+x,cy+y,color,alpha);
}
// Distances are to the nearest edge of dry ground, including convex corners.
// North-facing cutaways have a second, darker stratum under the waterline.
void bank(int mask,int variant){
 for(int y=0;y<16;y++)for(int x=0;x<16;x++){
 int bx=variant*256+16*(mask%16)+x,by=16*(mask/16)+y;
 double dx[4]={15.5-x,15.5-y,x+.5,y+.5};
 double d=30;int side=0;
 for(int i=0;i<8;i++)if(mask&(1<<i)){
 double dist=i<4?dx[i]:hypot(dx[i%4],dx[(i+1)%4]);
 if(dist<d){d=dist;side=i;}
 }
 if(d>=16)continue;
 int u=(side%2?x:y)+16*variant;
 double tooth=noise(u*.28,0,18,14)*1.7+h(u,2,6)*.9-.9;
 double z=d-tooth;
 double light=h(x,y,variant+33)*.18+noise(x*.26,y*.29,5,variant)*.32;
 double glint=noise(u*.24,z*.55,25,16);
 C sea=mix(0x2754b0,0x42dcd9,light+.17+glint*.2);
 double alpha=.87*pow(sat((16.-d)/15),1.4);
 if(side==3 || (side>=4&&side!=4&&side!=5&&dx[3]>dx[side==7?0:2])){
 // Sunken blocks interrupted by chipped seams, lit along their upper facets.
 double t=z+noise(u*.22,y*.35,30,88)*2;
 int row=t<6?0:t<10?1:2;
 int yy=floor(t)-(row==0?1:row==1?6:10);
 int xx=u+row*11+(int)round(sin(y*1.4+variant)*.75);
 double f=h(xx/5,row,7);int edge=xx%5;
 C stone=mix(0x1e3b79,0x61d7cb,.34*f+light+.12);
 if(edge==0||yy==0)stone=stone*.61;
 if(yy==1||edge==1)stone=mix(stone,0xc7fbe5,.54*glint);
 if(yy>3)stone=stone*.81;
 sea=mix(stone,0x1349ac,(d-3.)/23.);
 alpha=sat((16-d)/8.)*.94;
 }else if(z<5){
 sea=mix(0x267aca,0x71d9ed,.55*glint+.35*light);
 if(side==1)sea=sea*.74;
 }
 if(side<4&&side!=3&&z<4.0&&z>1.2){sea=mix(0x397fee,0xb2f9ff,glint*.87);alpha=.9;}
 if(z<=1.2){sea=mix(0x122751,0x334989,glint);alpha=.94;}
 if(z>4&&h(x,y,variant)>.95)sea=sea*1.28;
 px(bx,by,sea,alpha);
 }
}
void lips(){
 // A narrow rim overlaps the land by two pixels. Four orientations.
 for(int d=0;d<4;d++)for(int v=0;v<12;v++)for(int frame=0;frame<8;frame++){
 int bx=512+v*16+192*(d%2),by=256+16*(8*(d/2)+frame);
 for(int i=0;i<16;i++){
  int u=i+v*16;double n=noise(u*.26,0,50,14);
  int ridge=int(round(n*1.65+h(u,3)*.7-1));
  double pulse=sin(tau*frame/8+u*.23);
  int line=ridge+2+int(round(.67*pulse));
  for(int z=-2;z<9;z++){
   int j=z+2,xx=d%2?i:d==0?15-j:j,yy=d%2?(d==1?15-j:j):i;
   double f=h(u,z,26);C c(0);double a=0;
   if(z==ridge-2&&f>.33){c=0xffdcad;a=.72;}
   if(z==ridge-1){c=mix(0x86504c,0xe49665,h(u/2,2));a=.92;}
   if(z==ridge){c=mix(0x39233c,0x794755,n);a=.94;}
   if(z>ridge&&z<line){c=0x233c78;a=.83;}
   if(z==line){c=mix(0x4a9deb,0xdcffff,n*.66+f*.3+.24*pulse);a=.91;}
   if(z==line+1&&n+.27*pulse>.48){c=mix(0x50c6ff,0xbdfbff,f);a=.75;}
   if(z==line+2+(u/3)%2&&f>.69){c=0xa7eeff;a=.5+.22*pulse;}
   if(z==line+4&&n>.68){c=0x76eaff;a=.25+.15*pulse;}
   if(a>0)px(bx+xx,by+yy,c,a);
  }
 }
}
}
void bottom(){
 for(int y=0;y<256;y++)for(int x=0;x<256;x++){
 double u=x/256.,v=y/256.,f=noise(u*5,v*5,5,11)*.56+noise(u*13,v*13,13,12)*.31+noise(u*30,v*30,30,13)*.13;
 C c=mix(0x070c28,0x143479,(f-.2)*1.55);
 c=mix(c,0x244da2,.08*noise(u*65,v*65,65));c=c*(.94+h(x,y)*.12);
 px(x,256+y,c);
 }
 for(int i=0;i<310;i++){
 int x=4+h(i,77)*248,y=261+h(i,0)*245;
 int r=1+h(i,2)*2.6;
 if(r==1){px(x,y,0x142852);px(x+1,y-1,0x19315e);}
 else{dot(x,y,r,1,0x0e214c);dot(x,y-1,r-1,1,0x1c3770);dot(x-1,y-2,r-2,0,0x29457a);}
 }
}
void reef(int p){
 int x=256+(p%8)*32+16,y=256+p/8*32+27;
 auto R=[=](int i){return h(p,i,96);};
 auto pebble=[](int x,int y,int r,C col){
  dot(x,y,r,r/2+1,col*.43);dot(x-1,y-1,r-1,r/2,col*.7);
  dot(x-1,y-2,max(0,r-2),r/3,col);px(x-r/2,y-2,mix(col,0xa1effe,.32));
 };
 dot(x,y,10,3,0x091841,.62);
 for(int j=0;j<6;j++){
 int u=x-8+R(j)*16,v=y-1-R(j+8)*3;
 pebble(u,v,2+R(j+11)*3,mix(0x244e87,0x357e95,R(j+4)));
 }
 int type=p%8;
 if(type==7)return;
 for(int j=0;j<7;j++){
  int w=R(j+3)*6+3,dx=j-3;
  int x0=x+dx;
  C green=mix(0x0c5965,0x26d29e,R(j+16)*.78);
  if(type==4||type==5)w+=6;
  for(int k=0;k<w;k++){
   int a=x0+round(dx*k/7.+sin(k*.58+j)*1.1);
   px(a-1,y-3-k,0x0b3857);px(a,y-3-k,green*(.55+k*.043));
   px(a+1,y-3-k,green*(.85+k*.026));
  }
 }
 if(type==4||type==5)return;
 if(type==6){
  for(int i=0;i<6;i++){
   int a=x+int(R(i+3)*12)-6,b=y-(5+int(R(i)*8-i*.4));
   for(int j=y-2;j>b;j--)dot(a,j,2,1,mix(0x351f6b,0xb857aa,(y-j)/13.));
   dot(a,b,2,1,0xffbd8e);dot(a,b,1,0,0x7d3064);
  }
  return;
 }
 C colors[]={0xff5066,0xff894f,0x26e2dc,0xb580ff};
 C c=colors[type];
 auto branch=[&](int ax,int ay,int bx,int by,int r){
  int len=max(abs(bx-ax),abs(by-ay));
  for(int pass=0;pass<3;pass++)for(int j=0;j<=len;j++){
   int xx=x+round(ax+(bx-ax)*j/double(max(1,len))),yy=y-round(ay+(by-ay)*j/double(max(1,len)));
   int w=max(0,r-int(j>len*.65)-pass);
   C shade=mix(0x232457,c,(y-yy)*.049+.23);
   if(!pass)dot(xx,yy,w,w,shade*.54);
   if(pass==1)dot(xx,yy,w,w,shade);
   if(pass==2&&R(j)>.34)px(xx-1,yy,mix(shade,0xffd2c4,.26));
  }
 };
 int t=R(10)*5-2,b=R(5)*4+16;
 branch(1,2,-1,8,3);branch(-1,8,t,b,2);
 for(int sign:{-1,1}){
  int w=sign*(5+int(R(sign+13)*3)),a=7+int(R(sign+9)*5);
  branch(0,a-3,w,a,2);branch(w,a,w-sign,a+5,2);
  branch(w,a+1,w+3*sign,a+3,1);branch(w+3*sign,a+3,w+3*sign,a+6,1);
  if(R(sign+2)>.36)branch(t,b-4,t+sign*3,b+1,1);
 }
 for(int j=0;j<4;j++)pebble(x-6+int(R(19+j)*13),y+int(R(j)*2),2,0x3f8ba8);
}
// Periodic Voronoi ridges in a slowly advected field, then tiny wind streaks.
void surface(int f){
 double t=tau*f/32;
 for(int y=0;y<128;y++)for(int x=0;x<128;x++){
  int bx=x+f%8*128,by=512+y+f/8*128;
  double u=x/128.,v=y/128.,a=u*tau,b=v*tau;
  double X=8*u+.15*sin(3*b+t)+.073*sin(5*a-4*b-t)+.041*sin(a*9+7*b+2*t);
  double Y=8*v+.166*cos(3*a-2*b+t)+.068*sin(5*b+3*a-2*t)+.034*cos(a*12+6*b+t);
  int i=floor(X),j=floor(Y);
  double best=4,second=4;
  for(int m=i-1;m<=i+1;m++)for(int n=j-1;n<=j+1;n++){
    double dx=X-m-.5-.28*sin(h((m+8)%8,(n+8)%8,66)*tau+t);
    double dy=Y-n-.5-.32*cos(h((m+8)%8,(n+8)%8,56)*tau+2*t);
    double d=dx*dx+dy*dy;
    if(d<best){second=best;best=d;}else second=min(d,second);
  }
  double edge=sqrt(second)-sqrt(best),strength=noise(X,Y,8,33);
  double alpha=pow(sat(1-edge*5),3)*(.12+.23*strength)*(.53+.47*strength);
  px(bx,by,0x51cee6,alpha);
  double wave=noise(u*23+.55*cos(t+b*3),v*46+.9*sin(t+a*2)+.34*cos(a*5+b*5-t),23,14);
  double alt=noise(u*41+.46*sin(2*t+b*7),v*82+.7*cos(t+a*3),41,12);
  double sparkle=pow(sat((wave*.64+alt*.36-.59)*2.84),2);
  double ridge=pow(sat((wave-.48)*1.85),4);
  double sheen=noise(u*6+.37*sin(t),v*6+.37*cos(t),6,62);
  double ripple=noise(u*34+.65*sin(t)+.17*sin(9*b+2*t),v*136+.44*cos(t+a*3)+.42*sin(9*a+2*t),34,277);
  double fine=pow(sat((ripple-.52)*2.28),4)*(.14+alt*.38);
  double lit=pow(sat((alt*.6+wave*.4-.7)*3.5),1.4);
  double shine=(ridge*.13+sparkle*.23+fine+lit*.7)*(.4+sheen);
  px(bx,by+512,mix(0x61b3ed,0xf6ffff,shine*2),shine);
 }
}
void fish(){
 for(int f=0;f<8;f++)for(int sign:{-1,1}){
  int x=265+f*24,y=406+16*(sign==1);
  int v=round(1.6*sin(tau*f/8));
  for(int i=0;i<5;i++)dot(x-sign*(4+i),y+v*i/4,0,i/2,0x123565);
  dot(x,y,5,2,0x0d2349);dot(x+sign,y-1,4,1,0x286190);
  dot(x-sign,y+2,1,0,0x152a50);px(x+sign*3,y-1,0x73bcca);
 }
}
// Underwater falloff below the upper cut face.
void shelf(){
 for(int v=0;v<8;v++)for(int j=0;j<16;j++)for(int i=0;i<16;i++){
  int x=i+16*v;
  double f=noise(x*.17,j*.17,22,75);
  double cut=j+3*noise(x*.24,j*.23,31)-1.8;
  C col=mix(0x192b67,0x3ba6c7,f*.76);
  int colid=(x+int(f*3))/5;
  if((x+int(f*3))%5==0)col=col*.6;
  if(cut>5+h(colid,4)*4)col=col*.57;
  if(cut>2 && cut<4)col=col*1.27;
  px(896+x,256+j,col,sat(1-j/15.)*.64);
  px(896+x,272+j,mix(0x2550a1,0x278ac6,f),sat((cut-10)/5.)*.4);
 }
}
int main(){
 shelf();
 for(int i=0;i<256;i++)for(int j=0;j<4;j++)bank(i,j);
 bottom();for(int i=0;i<32;i++)reef(i);
 fish();lips();for(int i=0;i<32;i++)surface(i);
 fwrite(canvas,sizeof(canvas),1,stdout);
}
