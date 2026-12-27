// g++ -O2 tools/fauna.cpp -o fauna && ./fauna | convert -size 1920x960 -depth 8 rgba:- -crop 1920x648+0+0 +repage PNG32:arte/fauna.png
#include <bits/stdc++.h>
using namespace std;
using C=unsigned;
C ink=0x190f2d,iv=0xfff7d1,au=0xffb438,te=0x54fbe3;
int X,Y,W,H;
unsigned char buf[960][1920][4];
int R(int n){return rand()%n;}
C tone(C c,float m){C v=0;for(int s:{0,8,16})v|=(clamp(int(((c>>s)&255)*m+(s==0?16:3)*(1-m)),0,255))<<s;return v;}
void p(int x,int y,C c,int a=255){if(x<0||y<0||x>=W||y>=H)return;auto d=buf[Y+y][X+x];d[0]=c>>16;d[1]=c>>8;d[2]=c;d[3]=a;}
void b(int x,int y,int w,int h,C c){for(int i=x;i<x+w;i++)for(int j=y;j<y+h;j++)p(i,j,c);}
void line(int x,int y,int xx,int yy,C c,int w=1){int n=max({1,abs(xx-x),abs(yy-y)});for(int i=0;i<=n;i++)b(round(x+(xx-x)*i/double(n))-w/2,round(y+(yy-y)*i/double(n))-w/2,w,w,c);}
void orb(int x,int y,int r,int h,C c,bool shade=true){
 for(int i=-r;i<=r;i++)for(int j=-h;j<=h;j++){
 float u=i/float(r+.45),v=j/float(h+.45),d=u*u+v*v;
 if(d>1)continue;
 float f=sqrt(1-d)*.59-.22*u-.38*v+.40;
 p(i+x,j+y,shade?(d>1.0-1.48/(r*.4+h*.6)?tone(c,.29):tone(c,floor((f+R(8)*.01)*6)/6+.08)):c);}}
void gem(int x,int y,int r,int h,C c){
 for(int j=-h;j<=h;j++){int w=(h-abs(j))*r/h;for(int i=-w;i<=w;i++)p(x+i,y+j,abs(i)==w?tone(c,.46):tone(c,(i<0?1.24:.82)+(j>0?-.26:.08)));}
 line(x,y-h+2,x-1,y,iv);}
void leaf(int x,int y,int dx,int dy,int width,C c,int bend=0){
 for(int i=0;i<=96;i++){float t=i/96.,z=4*t*(1-t);int w=round(width*z*(.84+R(25)*.01)),u=x+dx*t,v=y+dy*t-bend*z;
 for(int a=-w;a<=w;a++)b(u+int(a*dy/(hypot(dx,dy)+1)),v-int(a*dx/(hypot(dx,dy)+1)),2,2,tone(c,(a==0?.7:(a*dx>0?1.1:.84))+.36*t-(abs(a)==w?.32:0)));}}
void wood(int x,int y,int w,int h,C c=0xac593a){b(x,y,w,h,ink);for(int j=1;j<h-1;j++){b(x+1,y+j,w-2,1,tone(c,j%4==1?1.32:j%4==0?.56:.94));b(x+R(w-2)+1,y+j,1,1,tone(c,.64));}}
void eye(int x,int y,C c=au){orb(x,y,3,3,ink,false);orb(x,y,2,2,c,false);b(x,y,1,2,ink);p(x-1,y-1,iv);}
C A[]={0xff6240,0xa6446a,0xffba27,0xde3047,0x9e4930,0x7794a9,0xb56438,0xe2a336,0x82354a,0xe89230,0x586499,0x82c43c,0xab6438,0x347886,0x853242,0x6c7b99,0xf0b629,0xff81ac,0x468f44,0x268c65,0xd64d67,0xb442a9,0x0aaf8d,0x559680,0x6e5079,0x43d5d4,0x5b46b2,0x309ade,0x2a7198,0x558199,0xa13c33,0x814788,0xc58137,0xe83936,0x932375,0xa345b9,0x7740da,0x3896a9,0x774eae,0xc56832,0xba3c5f,0xef7c58,0xeba925,0x806448,0x794340,0x244a79,0x5a3067,0x773eae,0x39378b,0x52308f,0x643c77};
C B[]={0xffdc86,0x74e2d7,0xffffff,0xff9937,0x5bddc2,0xffbc5c,0xffba46,0xfffa77,0xff8e53,0xfff0a4,0xffaa5f,0xeaee44,0xffbf54,0xffb95d,0xff652c,0x8deafd,0x67dfff,0xffffc9,0xff974a,0xa6f777,0xffde71,0xf891df,0xcdff6a,0xfdb274,0x72fbc1,0xff8262,0xff99b0,0xbefaff,0x83ffff,0x97efff,0xff812c,0xffd45a,0x58f7da,0xffb328,0xff923d,0x58edf0,0xffbd6e,0xe8abff,0x7bd7ff,0xf6c447,0xff812f,0xffdd81,0x4de9c5,0x72deed,0xff7043,0xeaaeef,0xef69cb,0x76fae7,0xbc6cff,0x61f2fd,0xff4fc4};
int h,t,f;
void rod(int x,int y,int u,int v,C c,int w){line(x,y,u,v,ink,w+2);line(x,y,u,v,c,w);line(x,y-1,u,v-1,tone(c,1.37));}
void spike(int x,int y,int u,int v,int w,C c){
 for(int j=0;j<=24;j++){double q=j/24.;int a=x+round(q*u),z=y+round(q*v),r=round((1-q)*w);
 for(int k=-r;k<=r;k++)p(a+round(k*v/hypot(u,v)),z-round(k*u/hypot(u,v)),abs(k)==r?tone(c,.39):tone(c,(k>=0?1.3:.79)+q*.36));}}
void gloweye(int x,int y,int r,C c){orb(x,y,r+2,r+1,ink,false);orb(x,y,r,r,c);b(x,y-r+1,2,2*r-1,ink);b(x-r/2-1,y-r/2,2,2,iv);}
void face(int x,int y,int w,C c){for(int j:{-1,1}){b(x+j*w-1,y,3,4,ink);b(x+j*w-1,y+1,2,2,c);p(x+j*w-1,y,iv);}}
void mob(int i){
 int x=20,y=23+h; C a=A[i],c=B[i];
 auto feet=[&](){for(int j:{-1,1})orb(x+j*4,32+j*t,3,2,tone(a,.64));};
 auto wings=[&](bool big){for(int j:{-1,1}){
 leaf(x+j*4,y-4,j*13,-8+5*h,big?7:4,c,3);
 leaf(x+j*4,y,j*12,8+3*h,big?5:3,a,1);
 line(x+j*5,y-3,x+j*15,y-10+4*h,iv);orb(x+j*14,y-8+4*h,2,2,a);
 }};
 switch(i){
 case 0:case 1:case 18:case 23:
 feet();orb(x,y,7,10,i==0?0xffd49c:a);
 if(i==1)for(int j:{-1,1}){orb(x+j*10,y-2,6,9,c);gem(x+j*11,y-4,3,5,a);}
 if(i==18){for(int j=-3;j<=3;j++)leaf(x,y+4,j*5,-12-cos(j)*7,5,a,3);rod(9,y+8,29,y+4,c,2);}
 else if(i==23){for(int j=0;j<6;j++){int k=(j*7)%15-7;orb(x+k,y-8-j%3*3,3,5,j%2?a:c);}}
 else{orb(x,y-9,12,5,c);orb(x,y-12,11,6,a);for(int j=-1;j<=1;j++)orb(x+j*6,y-14+j,2,2,iv);}
 face(x,y-2,3,i==0?ink:c);break;
 case 2:case 3:case 17:case 21:case 27:case 33:case 40:{
 int r=i==40?15:i==17?7:11;
 if(i==3||i==33)for(int j:{-1,1}){orb(x+j*10,30,5,4,a);spike(x+j*6,y,j*5,-12,4,c);}
 if(i==21)for(int j=-2;j<=2;j++)leaf(x,y,j*7,-16+abs(j)*4,5,c);
 for(int j=-2;j<=2;j++)orb(x+j*r/3,31,4,3,tone(a,.89));
 orb(x,34-r+h,r-h,r-h,a);face(x,32-r+h,r/2,c);
 if(i==27)leaf(x,22,-7,-14,6,c);
 if(i==40)for(int j:{-1,1})eye(x+j*11,19+j*4,c);
 if(i==17)gem(x,13,4,7,c);else b(x-5,37-2*r+h,4,2,iv);
 break;}
 case 4:case 5:case 13:case 14:case 15:case 19:case 28:case 31:case 32:case 48:case 49:case 50:{
 bool tank=i==15||i==50,magic=i==14||i==28||i==49;
 feet();orb(x,y+2,tank?10:7,8,a);
 for(int j:{-1,1}){orb(x+j*(tank?10:7),y+1,tank?5:3,tank?6:4,c);
 if(i==31||i==48)spike(x+j*10,26,j*6,-11,3,c);
 if(tank)spike(x+j*8,y-7,j*5,-11,4,c);}
 b(14,y+4,13,3,ink);b(19,y+4,3,3,au);
 if(magic)spike(x,y-10,-5,-12,8,a);
 orb(x,y-8,8,8,a);orb(x,y-7,6,5,ink,false);face(x,y-8,3,c);
 if(i==32||i==5||i==13){for(int n=-1;n<2;n++)line(13,y-13+n*2,27,y-14+n*2,i==32?iv:c,2);}
 if(i==32)b(14,y-4,12,3,iv);
 if(i==19||i==4||i==49)leaf(20,y-15,10,-6,3,c);
 if(i==28||i==13||i==31)gem(x,y-14,2,4,c);
 if(i==31||i==48)break;
 rod(31,32+h,34,10+h,0x9c5236,2);
 if(magic){orb(34,10+h,5,5,a);gem(34,9+h,3,5,c);p(34,7+h,iv);}
 else if(tank){b(27,7+h,12,11,ink);b(28,8+h,10,9,a);b(29,9+h,8,2,c);gem(33,12+h,2,3,c);}
 else if(i==13||i==19){leaf(24,12+h,14,-1,3,c,4);if(i==19)spike(26,10,-5,8,2,c);}
 else spike(34,12+h,1,-10,3,iv);
 break;}
 case 6:case 7:case 8:case 9:case 10:case 11:case 37:case 39:case 47:{
 for(int n=6;n>=0;n--){int u=x+round(sin(n*.73+f*1.57)*n*1.5),v=26-n*3;orb(u,v,6-n/2,5,n%2?tone(a,.74):a);
 if(i==37||i==39||i==10)for(int j:{-1,1})spike(u+j*3,v,j*6,-4,2,c);}
 if(i==9||i==47)wings(false);
 if(i==11)orb(x,15,9,10,c);
 if(i==6||i==8)for(int j:{-1,1})orb(x+j*10,25+h,5,6,c);
 orb(x,y+2,8,7,a);
 for(int j:{-1,1})spike(x+j*6,y+5,-j*2,6,3,iv);
 if(i==7||i==39||i==47)gloweye(x,y,3,c);else face(x,y,4,c);
 if(i==6)gem(20,22,4,9,c);break;}
 case 12:case 46:
 for(int j=-2;j<=2;j++)leaf(x,34,j*6,-11+2*t,4,a);
 orb(x,y-3,9+h,14,a);for(int j=-2;j<=2;j++)line(x-6,y+j*4-3,x+6,y+j*4-6,c);gem(x,y-4,3,6,c);break;
 case 16:case 22:case 30:case 34:case 41:case 42:{
 wings(i==22||i==34);orb(x,y-1,7,10,a);
 for(int j:{-1,1}){line(x,y-7,x+j*6,y-15,c);orb(x+j*6,y-15,2,2,c);}
 if(i==30||i==42){orb(x,y,9,9,a);line(x,y-7,x,y+6,ink);for(int j:{-1,1})gem(x+j*4,y,2,4,c);}
 if(i==30)gem(x,y-11,2,5,au);
 if(i==16)for(int j:{-1,1})spike(x+j*5,y,j*10,1,3,iv);
 if(i==41)spike(x,y-6,0,-13,4,c);
 face(x,y-6,3,c);break;}
 case 20:case 24:case 26:{
 for(int j=-2;j<=2;j++)leaf(x,34,j*7,-8+j,4,0x3d9471,4);
 for(int j=0;j<8;j++)orb(x+round(sin(j*.68+t)*4),31-j*2,5-j/3,4,a);
 int u=x+h*4;orb(u,14,i==20?10:6,7,a);
 if(i==20){b(u-9,14,18,5,ink);for(int j=-2;j<=2;j++)spike(u+j*3,14,0,4,1,iv);}
 if(i==26)for(int j:{-1,1})leaf(u,14,j*9,-8,3,c);
 if(i!=20)gloweye(u,14,3,c);break;}
 case 25:case 38:case 35:
 for(int j:{-1,1})for(int n=0;n<3;n++)rod(20,y,x+j*(8+3*n),32-n*3+t*j,a,2);
 orb(x,y,10,9,a);
 if(i==25)for(int j:{-1,1}){orb(x+j*13,y-6+3*h,6,6,c);spike(x+j*11,y-6+3*h,-j*2,-7,2,c);}
 else if(i==38){orb(18,y-6,11,11,c);orb(18,y-6,7,7,a);orb(19,y-6,4,4,c);orb(18,y-6,2,2,a);}
 else for(int j=-2;j<=2;j++)gem(x+j*5,y-6-3*(j%2),4,10-abs(j),c);
 face(x,y+2,4,iv);break;
 default:
 if(i==36||i==45){for(int j=0;j<4;j++){double q=j*1.57+f*.39;gem(x+cos(q)*14,20+sin(q)*12,3,5,c);}}
 else {feet();for(int j:{-1,1}){b(x+j*11-3,y-5,7,13,ink);b(x+j*11-2,y-4,5,10,a);}}
 b(11,y-12,19,19,ink);b(12,y-11,17,17,a);b(13,y-10,15,2,c);
 if(i==29)gem(x,8,4,7,c);
 if(i==43)spike(11,y,-10,8,5,iv);
 if(i==44)for(int j:{-1,1})orb(x+j*12,y-8,4,6,c);
 gloweye(x,y-3,5,c);
 }
}
C BA[]={0xd73934,0x964baf,0x365794,0x286454,0x2463a3,0xbe5423,0x7252ae,0x9a263e,0x301f63,0x107ca9,0x904332,0x405a79,0x9b2660,0x3b49a1,0x963639,0x3462a4,0x653048,0x4a236c,0x21687d,0x417680,0x431f41,0x535d92};
C BC[]={0xffa74b,0xffb022,0x80fbff,0x95dc4a,0x5afddd,0xffda58,0xff8eea,0xff802d,0xe956ff,0xc1fffe,0xffd349,0xff893a,0xfbb156,0x75eaff,0xffd498,0x8ffbff,0xff5813,0xb466ff,0xffe45b,0xffe2b6,0xf88f4a,0x71f4db};
void boss(int k){
 int x=48,y=47+h*2;C a=BA[k],c=BC[k];
 auto fan=[&](int n,int r,C q,int bend){for(int j=-n;j<=n;j++){double d=j*1.45/n;leaf(x,y,sin(d)*r,-cos(d)*r+r*.16,8,q,bend);}};
 auto teeth=[&](int u,int v){orb(u,v,12,5,ink,false);for(int j=-2;j<=2;j++)spike(u+j*4,v-3,0,5-(j&1)*2,2,iv);};
 auto wings=[&](int n){for(int j:{-1,1})for(int v=0;v<n;v++){
 int u=42-v*2,w=-28+v*11+6*h;leaf(x,y-4,j*u,w,9,v%2?c:a,6);
 line(x+j*9,y-7,x+j*(u-4),y+w-6,tone(c,1.35));}};
 auto crown=[&](){for(int j=-2;j<=2;j++)gem(x+j*7,y-22-3*(2-abs(j)),5,10-abs(j),j%2?au:c);};
 auto tent=[&](int n){for(int j=-n;j<=n;j++)for(int m=0;m<12;m++){
 int u=x+j*(3+m*2/n)+sin(m*.5+j+t)*5,v=y+5+m*2-abs(j)*2;
 orb(u,v,6-m/2,5-m/3,m%3==0?c:a);}};
 auto mask=[&](){for(int j:{-1,1}){gloweye(x+j*8,y,4,c);leaf(x+j*3,y-5,j*14,-6,4,iv);}};
 auto bed=[&](){for(int j:{-1,1})for(int m=0;m<4;m++){
 int u=x+j*(39-4*m),v=44+6*m+h*j;rod(x,y,u,v-6,a,5);spike(u,v-6,-j*4,15,4,c);}};
 auto arms=[&](int size){for(int j:{-1,1}){int u=x+j*31,v=y+3+j*h*5;
 rod(x,y,u,v+7,a,8);orb(u,v,size,size,a);spike(u-7*j,v,3*j,-17,6,c);spike(u+6*j,v,-3*j,-21,7,c);gem(u,v+3,4,6,c);}};
 switch(k){
 case 0:case 6:
 bed();if(k==6)fan(5,45,c,3);
 for(int j=-2;j<=2;j++)spike(x+j*8,y-10,j*5,-16+abs(j)*4,6,k==0?te:c);
 orb(x,y,24,17,a);arms(k?12:14);if(k==6){gem(x,y,15,18,te);gloweye(x,y,6,0xff3888);for(int j:{-1,1})gem(x+j*19,y,4,11,iv);}else{teeth(x,y+9);mask();gem(x,y-13,6,9,te);}break;
 case 1:case 7:case 18:
 wings(k==1?6:4);
 if(k==1)for(int j:{-1,1}){gloweye(x+j*30,y-12+3*h,7,te);orb(x+j*29,y+12+2*h,6,6,c);}
 if(k==18)for(int j:{-1,1})spike(x+j*9,y,j*18,28,8,c);
 if(k==7)fan(3,40,c,4);
 for(int j=5;j>=0;j--)orb(x+j*t,y+j*5,12-j,7,j%2?c:a);
 orb(x,y-4,16,13,a);mask();spike(x,y,0,14,6,au);
 if(k==1)for(int j:{-1,1}){leaf(x,y-12,j*11,-20,3,c);orb(x+j*11,y-32,3,3,te);}
 if(k==18){orb(x,y+9,17,8,c);gem(x,y,12,18,0x254384);gloweye(x,y,5,c);for(int j:{-1,1})leaf(x,y+13,j*32,8,6,a,7);}break;
 case 2:case 11:
 for(int j:{-1,1}){orb(x+j*12,67,10,6,ink);b(x+j*12-6,49,13,17,a);gem(x+j*12,58,6,10,c);}
 for(int n=4;n>=0;n--)b(x-16-n,y-14+n*5,32+2*n,6,tone(a,1.25-.15*n));
 for(int j:{-1,1}){orb(x+j*23,y-4,11,14,a);gem(x+j*23,y-7,6,9,c);
 if(k==11){b(x+j*30-9,19,18,43,ink);b(x+j*30-7,20,14,40,a);for(int m=-1;m<=1;m++)orb(x+j*30,39+m*13,6,6,c);}
 else{rod(x+j*33,19,x+j*33,71,au,3);gem(x+j*33,21+h*j*3,6,14,c);orb(x+j*31,y+8,7,7,a);}}
 if(k==2)crown();
 orb(x,y-10,16,14,a);gloweye(x,y-9,7,c);gem(x,y+10,5,7,au);break;
 case 3:case 12:case 14:
 bed();if(k!=14)fan(7,45,k==3?c:a,h*3);
 for(int j=-3;j<=3;j++){
 double r=j*1.04;int u=sin(r)*34,v=cos(r)*25;
 if(k==12)leaf(x,y,u,v,11,0xe94a8c,5*h);
 if(k==3)rod(x+j*5,y,x+j*8,y-29+abs(j)*4,0x9e643e,4);
 }
 if(k==14){arms(10);for(int j:{-1,1})for(int m=0;m<3;m++)leaf(x+j*4,y,j*(18+m*10),-38+m*6,7,c,3);}
 orb(x,y,21,18,a);
 if(k==12){gloweye(x,y,9,c);for(int m=0;m<9;m++){orb(x+cos(m*.698)*18,y+sin(m*.698)*16,4,4,c);}}
 else {mask();teeth(x,y+10);gem(x,y-13,4,9,c);}
 if(k==3)for(int j:{-1,1})for(int v=0;v<4;v++)leaf(x+j*7,y-14,j*(7+8*v),-27+v*6,6,c);break;
 case 4:case 13:case 21:
 tent(4);if(k==4){wings(4);spike(x,y-6,0,-31,10,c);}
 if(k==21){bed();crown();}
 if(k==13){orb(x,y-12,25,23,c);for(int j=19;j>=4;j-=3)orb(x+sin(j*.35)*5,y-12+cos(j*.4)*4,j,j,j%2?a:c);}
 orb(x,y+1,19,13,a);mask();gem(x,y-9,4,7,k==21?iv:c);
 if(k==21)for(int j=-1;j<=1;j++)eye(x+j*6,y+7,0xff528a);break;
 case 5:case 10:case 16:case 20:
 if(k==5){bed();fan(4,41,au,3);}
 if(k==10)for(int j:{-1,1})for(int i=0;i<3;i++)orb(x+j*(20+i*6),58-9*i,9,13,c);
 if(k==20)for(int j=-4;j<=4;j++){int r=13+(j*j*7)%18;orb(x+j*8,67-r,11,r,a);eye(x+j*8,57-r,c);}
 if(k==16)for(int j=-3;j<=3;j++){spike(x+j*9,58,j*4,-38+abs(j)*4+3*h,9,a);leaf(x+j*8,49,j*4,-30+3*h,5,c,6);}
 orb(x,y,24,22,a);for(int j=-3;j<=3;j++)orb(x+j*7,y+15-abs(j)*2,8,7,j%2?a:c);
 if(k==10){for(int m=0;m<7;m++)gem(x+sin(m*.9)*18,y+cos(m*.9)*17,5,7,c);}
 if(k==5)for(int j:{-1,1})spike(x+j*12,y+10,j*14,-25,9,iv);
 gloweye(x,y-4,10,c);teeth(x,y+11);break;
 case 8:case 15:case 17:case 19:
 if(k==8||k==17)tent(4);
 for(int j:{-1,1})for(int v=0;v<5;v++){
 int u=x+j*(15+v*4);
 if(k==15)gem(u,y-22+v*7,7,16-v,c);
 else spike(x+j*11,y-6,j*(11+v*5),-31+v*7,7,v%2?c:a);}
 if(k==19||k==17)for(int j=9;j>=0;j--){int u=x+sin(j*.5+t*.4)*j*4;orb(u,48+j*2,15-j,10,a);spike(u,47+j*2,5,-16,4,c);}
 orb(x,y,20,18,a);if(k!=19)crown();
 if(k==8){gloweye(x,y,11,c);for(int j=0;j<8;j++){double r=j*.7854+f*.19635;gem(x+cos(r)*35,y+sin(r)*29,4,6,te);}}
 else if(k==15){gem(x,y,17,23,c);for(int j:{-1,1})gloweye(x+7*j,y,4,a);gem(x,y+11,5,13,a);}
 else if(k==19){for(int j=0;j<6;j++){double d=j*1.047;spike(x+cos(d)*12,y+sin(d)*12,cos(d)*14,sin(d)*14,6,c);}orb(x,y,14,14,ink,false);for(int j=0;j<12;j++){double d=j*.524;spike(x+cos(d)*13,y+sin(d)*13,-cos(d)*7,-sin(d)*7,3,iv);}eye(x,y,te);}
 else{mask();teeth(x,y+11);gem(x,y-12,4,9,c);}
 break;
 case 9:
 for(int j:{-1,1})leaf(x,y,j*38,-13,10,c,8);
 orb(x,y,26-2*h,23+2*h,a);crown();
 for(int j=-3;j<=3;j++)orb(x+j*9,y+14-abs(j)*2,8,9,c);
 mask();orb(x,y+8,4,4,ink,false);orb(x-12,y-13,5,3,iv,false);break;
 }
}
int main(){
 for(f=0;f<4;f++){h=int(round(sin(f*1.570796)));t=int(round(cos(f*1.570796)));
 for(int i=0;i<73;i++){srand(i*23+91);int m=i<51?i:i-51;
 W=i<51?40:96;H=i<51?40:88;int n=1920/W;X=(m*4+f)%n*W;Y=(i<51?448:0)+(m*4+f)/n*H;
 if(i<51)mob(i);else boss(m);}}
 fwrite(buf,1,sizeof buf,stdout);}
