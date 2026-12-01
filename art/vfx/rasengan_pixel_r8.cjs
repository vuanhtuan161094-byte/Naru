// M01-R8: deterministic indexed-color Rasengan atlas. Four rows: charge, travel, impact, residual.
// Node: node art/vfx/rasengan_pixel_r8.cjs > assets/production/r8/rasengan.png
function makeRasengan(){
 const S=64,N=10,W=S*N,H=S*4,px=new Uint8Array(W*H);
 const palette=["000000","092149","0c3674","0755ac","087fda","0e9feb","23c9f8","77edff","b9f8ff","e9ffff","ffffff","2661b6","144c92","154276","1a76ca","55bdeb"];
 const TAU=2*Math.PI, clamp=(x,a,b)=>Math.min(b,Math.max(a,x));
 function pixel(row,f,x,y,c){x=Math.round(x);y=Math.round(y);if(x>=0&&y>=0&&x<S&&y<S)px[(row*S+y)*W+f*S+x]=c;}
 function block(row,f,x,y,c,r=0){for(let j=-r;j<=r;j++)for(let i=-r;i<=r;i++)if(i*i+j*j<=r*r+1)pixel(row,f,x+i,y+j,c);}
 function line(row,f,x,y,x2,y2,c,r=0){let n=Math.max(1,Math.ceil(Math.hypot(x2-x,y2-y)*1.5));for(let i=0;i<=n;i++)block(row,f,x+(x2-x)*i/n,y+(y2-y)*i/n,c,r);}
 function arc(row,f,cx,cy,rx,ry,rot,a,b,col,r=0){let ox,oy;for(let i=0;i<=Math.ceil((b-a)*Math.max(rx,ry)*2);i++){const n=Math.ceil((b-a)*Math.max(rx,ry)*2),t=a+(b-a)*i/Math.max(n,1),x=rx*Math.cos(t),y=ry*Math.sin(t),xx=cx+x*Math.cos(rot)-y*Math.sin(rot),yy=cy+x*Math.sin(rot)+y*Math.cos(rot);if(i)line(row,f,ox,oy,xx,yy,col,r);ox=xx;oy=yy;}}
 const rnd=(i,j,k)=>((Math.sin(i*91.17+j*39.51+k*83.13)*43758.5453)%1+1)%1;
 function orb(row,f,cx,cy,r,rot,trail){
  for(let y=0;y<S;y++)for(let x=0;x<S;x++){
   const dx=(x-cx)/r,dy=(y-cy)/r,d=Math.hypot(dx,dy);
   if(d>1.04)continue;
   const z=Math.sqrt(Math.max(0,1-d*d)),l=clamp(.40*z-.29*dx-.32*dy+.44,0,1);
   let c=d>.96?2:d>.88?4:l>.83?8:l>.67?7:l>.48?6:4;
   if(d<.88){const twist=Math.atan2(dy,dx)+d*5.1+rot;
    const a=Math.sin(twist*3), b=Math.sin(twist*3+.38);
    if(a>.86)c=9;else if(a>.56)c=8;else if(a<-.55&&d>.21)c=3;else if(b<-.72)c=5;
   }
   if(d<.20)c=9;pixel(row,f,x,y,c);
  }
  for(let k=0;k<3;k++){const a=rot+k*2.09;arc(row,f,cx,cy,r*1.19,r*.66,a*.45,a,a+2.7,3,1);arc(row,f,cx,cy,r*1.19,r*.66,a*.45,a+.19,a+2.3,7,0);arc(row,f,cx,cy,r*1.19,r*.66,a*.45,a+.65,a+1.25,9,0);}
  if(trail)for(let k=0;k<5;k++){const yy=cy+(k-2)*3,xx=cx-r-3-k%2*3;line(row,f,xx-10-k,yy+(k%2?2:-2),xx,yy,3,0);line(row,f,xx-6,yy,xx+3,yy,6,0);}
 }
 for(let f=0;f<N;f++){
  let t=f/(N-1),rot=f*.61;
  let r=5+10*Math.min(1,t*1.5);
  orb(0,f,31,32,r,rot,false);
  for(let k=0;k<9;k++){let a=k*TAU/9+rot,rr=r+7+4*rnd(k,f,3);let x=31+Math.cos(a)*rr,y=32+Math.sin(a)*rr;line(0,f,x,y,x-Math.cos(a)*4,y-Math.sin(a)*4,k%3===0?8:4);if(k%3===0)pixel(0,f,x,y,9);}
  orb(1,f,37,32,12,rot,true);
  for(let k=0;k<6;k++){let a=rot+k*TAU/6;pixel(1,f,37+Math.cos(a)*17,32+Math.sin(a)*17,k%2?7:9);}
  if(f<3){orb(2,f,32,31,11+f*4,rot,false);}
  let radius=9+23*t;
  for(let k=0;k<8;k++){
   let a=k*TAU/8+rot*.45,xx=32+Math.cos(a)*radius,yy=31+Math.sin(a)*radius*.85;
   let a2=a-.9;
   if(f<9){arc(2,f,32,31,radius,radius*.84,.12,a2,a2+.68,f<6?3:2,1);arc(2,f,32,31,radius-1,radius*.84-1,.12,a2+.13,a2+.60,f<6?6:4,0);}
   if(f<7){
    let len=5+8*(1-t)*rnd(k,1,7);
    line(2,f,xx-Math.cos(a)*len,yy-Math.sin(a)*len,xx,yy,4,1);
    line(2,f,xx-Math.cos(a)*len*.8,yy-Math.sin(a)*len*.8,xx,yy,k%3===0?9:7,0);
   }
   const d=radius+4+rnd(k,2,1)*5;block(2,f,32+Math.cos(a+.2)*d,31+Math.sin(a+.2)*d*.8,f<7?6:3);
  }
  if(f>=2&&f<=5){let rr=10-(f-2)*2;for(let k=0;k<8;k++){const a=k*TAU/8+rot;line(2,f,32,31,32+Math.cos(a)*rr,31+Math.sin(a)*rr,7,1);line(2,f,32,31,32+Math.cos(a)*rr*.8,31+Math.sin(a)*rr*.8,9);}}
  for(let k=0;k<15;k++){const a=k*2.399+rot*.12,rad=16+t*14+rnd(k,1,2)*9,x=32+Math.cos(a)*rad,y=35+Math.sin(a)*rad*.64-5*t; if(rnd(k,7,2)>t*.85){let c=f<4?6:f<7?4:2;line(3,f,x,y,x+Math.cos(a)*3,y+Math.sin(a)*3,c);if(k%3===0)pixel(3,f,x,y,f<5?8:5);}}
  for(let k=0;k<3;k++){let a=k*TAU/3+t*1.3;arc(3,f,32,36,20+t*10,7+t*3,0,a,a+.82,f<4?5:f<7?3:2);}
 }
 // Indexed RGBA palette PNG with uncompressed zlib (deterministic, no third-party dependency).
 function png(w,h,data){const be=n=>[(n>>>24)&255,(n>>>16)&255,(n>>>8)&255,n&255],bytes=s=>Array.from(s,c=>c.charCodeAt(0)),ct=new Uint32Array(256);for(let i=0;i<256;i++){let c=i;for(let j=0;j<8;j++)c=c&1?0xedb88320^(c>>>1):c>>>1;ct[i]=c>>>0;}
 function chunk(type,d){let s=bytes(type).concat(Array.from(d)),crc=0xffffffff;for(let v of s)crc=ct[(crc^v)&255]^(crc>>>8);return be(d.length).concat(s,be((crc^0xffffffff)>>>0));}
 const raw=[];for(let y=0;y<h;y++){raw.push(0);for(let x=0;x<w;x+=2)raw.push((data[y*w+x]<<4)|(data[y*w+x+1]||0));}
 const z=[0x78,0x01];let a=1,b=0;for(const v of raw){a=(a+v)%65521;b=(b+a)%65521;}for(let i=0;i<raw.length;i+=65535){let n=Math.min(65535,raw.length-i);z.push(i+n===raw.length?1:0,n&255,n>>8,255-(n&255),255-(n>>8));z.push(...raw.slice(i,i+n));}z.push(...be((b<<16|a)>>>0));
 let p=[];for(const c of palette)p.push(parseInt(c.slice(0,2),16),parseInt(c.slice(2,4),16),parseInt(c.slice(4,6),16));return [137,80,78,71,13,10,26,10].concat(chunk("IHDR",be(w).concat(be(h),[4,3,0,0,0])),chunk("PLTE",p),chunk("tRNS",[0,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255]),chunk("IDAT",z),chunk("IEND",[]));}
 function b64(v){const cs="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";let s="";for(let i=0;i<v.length;i+=3){let n=(v[i]<<16)|((v[i+1]||0)<<8)|(v[i+2]||0);s+=cs[n>>18]+cs[(n>>12)&63]+(i+1<v.length?cs[(n>>6)&63]:"=")+(i+2<v.length?cs[n&63]:"=");}return s;}
 return {png:b64(png(W,H,px)),width:W,height:H,frames:N*4,frame_size:S};
}
process.stdout.write(Buffer.from(makeRasengan().png, 'base64'));
