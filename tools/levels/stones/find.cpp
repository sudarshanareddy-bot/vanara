// Finds and proves the stone puzzles of The Smallest Builder (slice/extras/stones.gd plays by the same rules).
//   g++ -O2 -o /tmp/find find.cpp; /tmp/find gen <rows> <inner rocks> <outer rocks> <strokes, e.g. 1112> <raft 0|1> <min> <max> <tries> <seed> [loose]
//   /tmp/find solve < map        prints the shortest solution and how often careless play gets stuck
// Map: S bank, # rock, . water, B place in the bridge, 1-4 a stone at home with so many strokes, R raft. 4 = the last stone: it lies loose with 3.
#include <bits/stdc++.h>
using namespace std;
int W=9,H; vector<string> G; struct B{int home;int n;}; vector<B> b;
typedef array<signed char,12> St; // place of each: >=0 floats there, -1-c laid at c
static bool still(const St&s,int c){char g=G[c/W][c%W]; if(g=='S'||g=='#')return true; for(size_t i=0;i<b.size();i++) if(s[i]==-1-c) return true; return false;}
static int freeat(const St&s,int c){for(size_t i=0;i<b.size();i++) if(s[i]==c) return i; return -1;}
static int nb(const St&s,int c){int x=c%W,z=c/W,k=0; const int dx[]={1,-1,0,0},dz[]={0,0,1,-1}; for(int d=0;d<4;d++){int X=x+dx[d],Z=z+dz[d]; if(X<0||Z<0||X>=W||Z>=H)continue; k+=still(s,Z*W+X);} return k;}
static bool step(St&s,int i,int d,int*end=nullptr){ if(s[i]<0) return false; const int dx[]={1,-1,0,0},dz[]={0,0,1,-1}; int c=s[i],x=c%W,z=c/W; bool out=false;
 while(true){int X=x+dx[d],Z=z+dz[d]; if(X<0||Z<0||X>=W||Z>=H){out=true;break;} int q=Z*W+X; if(still(s,q)||freeat(s,q)>=0)break; x=X;z=Z;}
 int q=z*W+x; if(!out&&q==c) return false; if(end)*end=out?-1:q;
 St t=s; t[i]=q; bool home=out; if(!out&&G[z][x]=='B'&&b[i].n>0){ int need=b[i].n==4?3:b[i].n; bool last=true; if(b[i].n==4) for(size_t j=0;j<b.size();j++) if(j!=(size_t)i&&b[j].n>0&&s[j]>=0) last=false; if(b[i].n==4&&nb(s,q)>3) last=false; if(last&&nb(s,q)>=need) t[i]=-1-q; else home=true; }
 if(home){ int o=freeat(s,b[i].home); if(o>=0&&o!=i) return false; if(b[i].home==c) return false; t[i]=b[i].home; } s=t; return true;}
static bool won(const St&s){for(size_t i=0;i<b.size();i++) if(b[i].n>0&&s[i]>=0) return false; return true;}
static St canon(St s){ for(size_t i=0;i<b.size();i++) for(size_t j=i+1;j<b.size();j++) if(b[i].n==b[j].n&&s[i]<0&&s[j]<0&&s[i]<s[j]) swap(s[i],s[j]); return s;}
static bool parse(vector<string> m){G=m;H=m.size();W=m[0].size();b.clear();for(int z=0;z<H;z++)for(int x=0;x<W;x++){char c=G[z][x]; if((c>='1'&&c<='4')||c=='R'){b.push_back({z*W+x,c=='R'?0:c-'0'});G[z][x]='.';}} return true;}
static St start(){St s;s.fill(-127);for(size_t i=0;i<b.size();i++)s[i]=b[i].home;return s;}
static int solve(int cap,vector<array<int,3>>*way=nullptr,size_t most=400000){ St s0=start(); map<St,pair<St,array<int,3>>> from; deque<pair<St,int>> q; q.push_back({s0,0}); from[canon(s0)]={s0,{-1,0,0}};
 while(!q.empty()){auto [s,k]=q.front();q.pop_front(); if(won(s)){ if(way){St c=canon(s); while(from[c].second[0]>=0){way->push_back(from[c].second); c=canon(from[c].first);} reverse(way->begin(),way->end());} return k;} if(k>=cap)continue; if(from.size()>most) return -2;
  for(size_t i=0;i<b.size();i++)for(int d=0;d<4;d++){St t=s;int e=0;if(!step(t,i,d,&e))continue; St c=canon(t); if(from.count(c))continue; from[c]={s,{(int)i,d,e}}; q.push_back({t,k+1});}} return -1;}
static double stuck(mt19937&r,int n,int most){int bad=0;for(int k=0;k<n;k++){St s=start();int m=0;for(;m<most&&!won(s);m++){vector<St> o,lay;for(size_t i=0;i<b.size();i++)for(int d=0;d<4;d++){St t=s;if(step(t,i,d)){o.push_back(t);int a=0,c=0;for(size_t j=0;j<b.size();j++){a+=s[j]<0;c+=t[j]<0;}if(c>a)lay.push_back(t);}}if(o.empty())break; s=(!lay.empty()&&r()%4)?lay[r()%lay.size()]:o[r()%o.size()];} bad+=!won(s);} return double(bad)/n;}
int main(int c,char**v){ mt19937 r(1); if(string(v[1])=="solve"){vector<string> m;string l;while(cin>>l)m.push_back(l);parse(m);vector<array<int,3>> w;int k=solve(40,&w,6000000);printf("pushes %d, careless play stuck %.2f\n",k,stuck(r,400,40)); for(auto&q:w)printf("%d@%d,%d %c -> %s\n",b[q[0]].n,b[q[0]].home%W,b[q[0]].home/W,"><v^"[q[1]],q[2]<0?"lost":(to_string(q[2]%W)+","+to_string(q[2]/W)).c_str());return 0;}
 int rows=atoi(v[2]),in=atoi(v[3]),ou=atoi(v[4]);string st=v[5];int raft=atoi(v[6]),lo=atoi(v[7]),hi=atoi(v[8]),tries=atoi(v[9]);r.seed(atoi(v[10]));bool loose=c>11; int found=0;
 for(int t=0;t<tries&&found<6;t++){vector<string> m(rows+2,string(9,'.'));m[0]=m[rows+1]=string(9,'S');vector<pair<int,int>> inner,outer;for(int z=1;z<=rows;z++)for(int x=0;x<9;x++)(x>=3&&x<=5?inner:outer).push_back({x,z});for(auto&p:inner)m[p.second][p.first]='B';shuffle(inner.begin(),inner.end(),r);shuffle(outer.begin(),outer.end(),r);for(int i=0;i<in;i++)m[inner[i].second][inner[i].first]='#';int k=0;for(int i=0;i<ou;i++,k++)m[outer[k].second][outer[k].first]='#';for(char ch:st){m[outer[k].second][outer[k].first]=ch;k++;}if(raft){m[outer[k].second][outer[k].first]='R';k++;}
  parse(m);int s=solve(hi,nullptr,loose?120000:150000);if(s<lo)continue;double q=stuck(r,200,40);printf("--- pushes %d stuck %.2f\n",s,q);for(auto&l:m)puts(l.c_str());fflush(stdout);found++;}
}
