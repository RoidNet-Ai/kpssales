const puppeteer=require('puppeteer-core'),fs=require('fs');
const Q=n=>JSON.parse(fs.readFileSync('/home/sandbox/dev/app/assets/questions/'+n+'.json')).questions.map(q=>q.id);
const att={},cor={};
const add=(ids,k,c)=>ids.slice(0,k).forEach((id,i)=>{att[id]=1+(i%3==0?1:0);if(i<c)cor[id]=1;});
add(Q('tarih'),40,31);add(Q('matematik'),30,24);add(Q('turkce'),28,23);add(Q('cografya'),20,14);add(Q('vatandaslik'),14,12);
const today=new Date().toISOString().slice(0,10);
const days={};for(let i=0;i<7;i++){const d=new Date(Date.now()-i*864e5).toISOString().slice(0,10);days[d]=[14,22,9,31,18,25,12][i];}
const seed=JSON.stringify({attempts:att,correct:cor,missedStreak:{},bookmarks:[],exams:[{categoryId:'mixed',correct:42,total:50,passed:true,secondsUsed:1500,dateIso:today}],daily:days,themeCode:'light',dailyGoal:20,onboarded:true,targetExam:'lisans',disclaimerAccepted:true,lastCategory:'tarih'});
const sleep=ms=>new Promise(r=>setTimeout(r,ms));
(async()=>{
 const b=await puppeteer.launch({executablePath:'/usr/bin/google-chrome',headless:'new',args:['--no-sandbox','--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist']});
 const p=await b.newPage();
 await p.setViewport({width:390,height:844,deviceScaleFactor:3,isMobile:true,hasTouch:true});
 await p.evaluateOnNewDocument(s=>{localStorage.setItem('flutter.progress_v1',JSON.stringify(s));},seed);
 const shot=async n=>{await sleep(1500);await p.screenshot({path:'/tmp/pp/'+n+'.png'});};
 const tap=async(x,y)=>{await p.touchscreen.tap(x,y);await sleep(1500);};
 await p.goto('http://localhost:8099/#/home',{waitUntil:'networkidle2',timeout:60000});await sleep(5000);
 await shot('s01_home');
 const steps=JSON.parse(process.argv[2]||'[]');
 for(const [name,x,y,x2,y2] of steps){
   if(x2!=null){const t=await p.touchscreen.touchStart(x,y);for(let i=1;i<=10;i++){await t.move(x+(x2-x)*i/10,y+(y2-y)*i/10);await sleep(30);}await t.end();await sleep(1200);}
   else if(x!=null) await tap(x,y);
   if(name) await shot(name);}
 await b.close();
})().catch(e=>{console.error(e);process.exit(1)});
