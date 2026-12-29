#!/usr/bin/env bash
# DzWeather 2.0: run inside the existing DzWeather repository
set -e
P=app/src/main/java/com/algeria/weather
[ -f $P/Weather.kt ] || { echo "Run this inside the DzWeather repo"; exit 1; }
rm -f $P/Algeria.kt $P/Man.kt $P/About.kt
mkdir -p app/src/main/assets

cat << 'HTML_EOF' > app/src/main/assets/index.html
<!doctype html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<title>طقس الجزائر: معاينة</title>
<meta name="claude:search" content="نموذج أولي لتطبيق طقس جزائري بتصميم الزجاج السائل. يختار الزائر وقت اليوم وحالة الطقس فتتغير السماء ولباس الرجل والنصيحة بالدارجة. البيانات تجريبية.">
<link href="https://fonts.googleapis.com/css2?family=Alexandria:wght@200;400;600&display=swap" rel="stylesheet">
<style>
:root{color-scheme:dark;--ink:#fff;--soft:#ffffffc4;--glass:#ffffff1a;--edge:#ffffff55;--a:#2b6fd6;--b:#9fd0ff;--c:#ffd59a;box-sizing:border-box;padding-top:env(safe-area-inset-top,0px);padding-bottom:env(safe-area-inset-bottom,0px)}
*{box-sizing:border-box;margin:0}
body{font-family:Alexandria,system-ui,sans-serif;color:var(--ink);background:linear-gradient(170deg,var(--a),var(--b) 70%,var(--c)) fixed;min-height:100vh;padding:16px;text-shadow:0 1px 6px #0005}
.orb{position:fixed;border-radius:50%;pointer-events:none;z-index:0}
#sun{width:150px;height:150px;top:40px;left:8%;background:radial-gradient(circle at 35% 35%,#fff8d0,#ffb627 70%);box-shadow:0 0 90px #ffcf5a}
.night #sun{background:radial-gradient(circle at 35% 35%,#fff,#b9c6e8 70%);box-shadow:0 0 70px #b9c6e8}
canvas{position:fixed;inset:0;pointer-events:none;z-index:0}
main{position:relative;z-index:1;max-width:960px;margin:auto;display:grid;gap:14px}
@media(min-width:760px){main{grid-template-columns:1fr 1fr}.wide{grid-column:1/-1}}
.g{background:linear-gradient(135deg,#ffffff30,#ffffff0d 45%,#ffffff1f);backdrop-filter:blur(18px) saturate(180%);-webkit-backdrop-filter:blur(18px) saturate(180%);border:1px solid #ffffff38;border-radius:30px;box-shadow:inset 1.5px 1.5px 1px var(--edge),inset -1px -1px 1px #ffffff30,0 14px 34px #0003;padding:18px}
button{font:inherit;color:inherit;cursor:pointer;text-shadow:inherit}
button:focus-visible{outline:3px solid #fff}
.chips{display:flex;gap:6px;flex-wrap:wrap;justify-content:center}
.chips button{border:1px solid #ffffff55;background:var(--glass);border-radius:99px;padding:7px 14px;font-size:13px}
.chips button[aria-pressed=true]{background:#fff;color:#14233d;text-shadow:none}
.hero{text-align:center}
.hero h1{font-size:20px;font-weight:600}
#temp{font-size:110px;font-weight:200;line-height:1.15;direction:ltr}
.stats{display:flex;justify-content:space-around;font-size:12px;color:var(--soft);margin-top:12px}
.stats b{display:block;font-size:17px;color:#fff}
.tip{display:flex;gap:14px;align-items:center;text-align:start;border:0;width:100%}
.eyes{transform-origin:50px 55px;animation:blink 4s infinite}@keyframes blink{94%,98%{transform:scaleY(1)}96%{transform:scaleY(.1)}}
.tip svg{width:130px;flex:none;animation:bob 2.4s ease-in-out infinite alternate}
@keyframes bob{to{transform:translateY(5px)}}
#say{font-size:19px;font-weight:600;line-height:1.7}
.tip small{color:var(--soft)}
.hours{display:flex;overflow-x:auto;gap:8px}
.hours div{flex:1 0 64px;text-align:center;border-radius:22px;padding:10px 4px;font-size:13px}
.hours div:first-child{background:#ffffff33}
.hours span{display:block;font-size:24px;margin:4px 0}
.day{display:grid;grid-template-columns:70px 60px 34px 1fr 34px;gap:8px;align-items:center;padding:8px 0;font-size:14px}
.day+.day{border-top:1px solid #ffffff2b}
.day i{height:6px;border-radius:9px;background:#0003;position:relative}
.day i u{position:absolute;inset-block:0;border-radius:9px;background:linear-gradient(to left,#6fd3ff,#ffc24b)}
.cal{display:flex;flex-direction:column;gap:12px;justify-content:center;font-size:15px}
@media(prefers-reduced-motion:reduce){*{animation:none!important}}
#sun{display:none}
#scene{width:100%;height:auto;aspect-ratio:400/260;max-height:520px;border-radius:30px;box-shadow:0 14px 34px #0004}
select{font:600 19px Alexandria,sans-serif;background:#fff;color:#14233d;border:0;border-radius:99px;padding:6px 16px}
.drop{animation:fall .7s linear infinite}@keyframes fall{from{transform:translateY(-40px)}to{transform:translateY(60px)}}
.flake{animation:snow 4s linear infinite}@keyframes snow{from{transform:translate(0,-30px)}50%{transform:translate(9px,20px)}to{transform:translate(0,70px)}}
.sand{animation:sand 1.2s linear infinite}@keyframes sand{from{transform:translateX(60px)}to{transform:translateX(-90px)}}
.wave{animation:wave 3s ease-in-out infinite alternate}@keyframes wave{to{transform:translateX(-24px)}}
.sway{animation:sway 3s ease-in-out infinite alternate}@keyframes sway{to{transform:rotate(4deg)}}
.cloud{animation:wave 8s ease-in-out infinite alternate}
.breathe{animation:br 2s ease-in-out infinite alternate}@keyframes br{to{transform:translateY(2px)}}
.shiver{animation:sh .15s linear infinite alternate}@keyframes sh{to{transform:translateX(1.5px)}}
.eyes{transform-origin:50px 35px}
@media(min-width:760px){#scene{height:100%!important;aspect-ratio:auto!important;min-height:0;contain:size}}
#scene{max-height:340px!important}
.ix{display:flex;justify-content:space-between;padding-top:10px;font-size:14px}.ix i{opacity:.25;font-style:normal}
.bolt{opacity:0;animation:bolt 7s infinite}@keyframes bolt{92%,95%{opacity:0}93%,96%{opacity:.6}94%,97%{opacity:0}}
#times,#skies,#seasons{display:none}
</style>
</head>
<body>
<div class="orb" id="sun"></div><canvas id="fx"></canvas><canvas id="top" style="z-index:2"></canvas>
<main>
 <div class="wide chips"><button id="snd" aria-pressed="false">🔊 صوت الجو</button><button id="gps">📍 موقعي</button><span id="gmsg" role="status" style="width:100%;text-align:center;font-size:13px"></span></div>
 <div class="wide chips" id="times" aria-label="وقت اليوم"></div>
 <div class="wide chips" id="skies" aria-label="حالة الطقس"></div>
 <div class="wide chips" id="seasons" aria-label="الفصل"></div>
 <svg id="scene" viewBox="0 0 400 260" preserveAspectRatio="xMidYMid slice" role="img" aria-label="منظر الولاية"></svg>
 <section class="g hero">
  <label>🇩🇿 <select id="city" aria-label="الولاية"></select></label>
  <div id="temp"></div><div id="label"></div>
  <div class="stats"><span>المحسوسة<b id="feel"></b></span><span>الرطوبة<b id="hum"></b></span><span>الرياح<b id="wind"></b></span></div>
 </section>
 <button class="g tip" id="tip"><span><span id="say" style="display:block"></span><small>اضغط للمزيد</small></span></button>
 <section class="g wide hours" id="hours" aria-label="الساعات القادمة"></section>
 <section class="g" id="days"></section>
 <section class="g wide" id="idx"></section>
 <section class="g cal"><div id="c1"></div><div id="c2"></div><div id="c3"></div><div style="font-size:12px;color:var(--soft)">طقس الجزائر 2.0 · تطوير محمد بن جامع<br>bendjama1986@gmail.com<br>البيانات: Open-Meteo.com</div></section>
</main>
<script>
const T={am:['الصباح',9,['#3f7fe0','#a9d4ff','#ffd9a0']],noon:['القايلة',13,['#1668d8','#4fb0ff','#bfe8ff']],eve:['العشية',18,['#35286b','#b4548a','#ffa45c']],night:['الليل',23,['#050b24','#142457','#3b3f7a']]};
const W={clear:['صحو','☀️',0],cloud:['غيم','☁️',0],rain:['مطر','🌧️',-2],snow:['ثلج','❄️',-11],hot:['شهيلي','🥵',24]};
const SAY={
 clear:{am:['صباح الخير! قهوة وكسرة والنهار يبان مليح ☕','خرّج الفراش للشمس'],noon:['الجو شباب، وقت تحويسة مع الدراري 🌿','ما تنساش تشرب الما'],eve:['العشية راهي تبرد، ادّي معاك تريكو 🧥','وقت قهوة العصر'],night:['الليل صافي وبارد، دخّل الدراري وغطّيهم مليح 🌙','رد بالك من الغاز والتدفئة، خلّي الهوا يدخل ⚠️']},
 cloud:{am:['صباح مغيّم، لبّس الدراري مليح قبل القراية 🧣'],noon:['السما مغيّمة، ادّي الباراشي احتياط ☂️'],eve:['قرّب المغرب والبرد طاح، وقت الرجوع للدار 🏠'],night:['راه الليل والبرد، خليكم في الدار وسخّنو رواحكم 🛋️','شربة سخونة ترد الروح 🍲']},
 rain:{am:['راهي تصب، اخرج بكري وسوق بالعقل 🚗'],noon:['بعّد على الواد كي يحمل 🌊'],eve:['الطريق مبلولة والظلمة قريبة، نقص السرعة 🚗'],night:['ليلة شتا، رقّد الدراري دافيين واسمع المطر 🌧️','نحّي الشاحن كي يرعد ⚡']},
 snow:{am:['ثلج الصباح! شوف الطريق قبل ما تخرج ❄️'],noon:['لعب الثلج مليح، بصح القفازات قبل 🧤'],eve:['الثلج يولّي جليد في الليل، ادخلو بكري'],night:['ليلة قارصة، ما ترقدوش والطابونة شاعلة ⚠️']},
 hot:{am:['قضي صوالحك بكري قبل الشهيلي 🏃'],noon:['ما تخرجش في القايلة، وما تخليش حتى واحد في الطوموبيل 🚫'],eve:['برد شوية الحال، دلاعة باردة 🍉'],night:['السخانة مازالها، حط الما قدامك 💧']}};
Object.entries({"clear": {"am": ["صبّح على يمّاك قبل ما تخرج 💚", "الشمس طلعت، نوض يا كسلان 😄", "نهار زين، حل الطيقان وخلي الدار تتنفس"], "noon": ["قايلة هنية، غدوة خفيفة ورقدة 😴", "الشمس حنينة اليوم، نشّر الصابون 👕", "وقت مليح للجنان والغرس 🌱"], "eve": ["شوف المغرب كي راه شباب 🌇", "تحويسة على البحر وكاس تاي 🍵"], "night": ["النجوم ضاوية، سهرة هادية 🌌", "تاي بالنعناع وحكايات الجدة ✨", "ارقد بكري، غدوة خدمة 😴"]}, "cloud": {"am": ["الغيم يقول: ما تأمنش فيا 😏", "صباح رمادي، القهوة تصلّحو ☕"], "noon": ["لا شمس لا شتا، جو تاع خدمة 💪", "إذا نشّرت الصابون خلّي عينك عليه 👀"], "eve": ["العشية تبرد بالخف، ما تنساش الجاكيطة 🧥", "سخّن الدار قبل ما يطيح الليل"], "night": ["ليلة باردة، البطانية هي الحل 🛏️", "طل على الدراري لا يكونو معرّيين 💤"]}, "rain": {"am": ["المطر خير، ربي يجعلو صيّب نافع 🤲", "البوط والكابوت، وما تعفسش في الغدير 😄"], "noon": ["وقت البغرير والسفنج 🥞", "الفلاح راه فرحان اليوم 🌾"], "eve": ["ارجع بكري قبل ما يزيد الحال 🏠", "شعّل الضو تاع الطوموبيل 💡"], "night": ["صوت المطر وكاس سخون، ما كاش خير منها 🍵", "تفقّد القادوس لا يطلع الما للدار"]}, "snow": {"am": ["الدنيا بيضا! صوّر قبل ما يذوب 📸", "سخّن الموتور وسوق بالشوية 🐢"], "noon": ["رجل ثلج للدراري ⛄", "حط شوية خبز للعصافر 🐦"], "eve": ["البركوكس وقتو اليوم 🍲", "سقسي على جارك الكبير إذا خصّو حاجة 🤝"], "night": ["خلّي منفذ للهوا، الغاز غدّار ⚠️", "غطا زايد للدراري وتصبحو على خير 🌙"]}, "hot": {"am": ["سقّي الجنان بكري قبل السخانة 🌿", "سكّر الريدويات وخلّي البرودة داخل"], "noon": ["القايلة راهي نار، الظل رحمة 🔥", "طل على كبار الدار واسقيهم 💧"], "eve": ["خرجة صغيرة كي تبرد 🌅", "حط الما للقطوط والعصافر 🐈"], "night": ["حموم فاتر قبل الرقاد 🚿", "سهرة في السطح وكاوكاو 🌙"]}}).forEach(([k,o])=>Object.entries(o).forEach(([q,a])=>SAY[k][q].push(...a)));
Object.entries({"clear": ["اللي عندو صحتو عندو كلش، اتمشى نص ساعة 🚶", "الدنيا زينة، عيّط لصاحبك القديم 📞", "شمّس الزرابي والمطارح اليوم", "ابتسم، حتى السما راهي رايقة 😄"], "cloud": ["غيم ولا صحو، المهم قلبك صافي 🤍", "وقت مليح باش ترتّب الدار", "جو الكسكسي، شكون يعرضنا؟ 🍲", "شوف السما قبل ما تنشّر 👀"], "rain": ["كل قطرة فيها خير، قول الحمد لله 🤲", "ما تحقرش الواد الهادي ⚠️", "امسح زاج الطوموبيل وخلي المسافة 🚗", "المحاجب تحلى مع المطر 😋", "عاون الشيخ يقطع الطريق 🤝"], "snow": ["القشابية والبرنوس وقتهم اليوم 🧥", "عام الثلج عام الخير 🌾", "ما تشعلش الكانون داخل البيت ⚠️", "لويزة سخونة وقعدة مع العايلة ☕"], "hot": ["الما قبل كل شي، حتى إذا ما عطشتش 💧", "لبّس خفيف وأبيض", "اللبن البارد دوا 🥛", "ما ترميش القرعة في الغابة، خطر الحريق 🔥"]}).forEach(([k,a])=>Object.values(SAY[k]).forEach(q=>q.push(...a)));
const D=(k,q,m)=>SAY[k][q].splice(3,0,m);
for(const k in SAY){D(k,'am','ما تنساش دعاء الخروج من دارك باه يرزقك ربي: بسم الله، توكلت على الله 🤲');D(k,'night','قبل ما ترقد، اقرا آية الكرسي 🌙')}
for(const q in SAY.rain)D('rain',q,'اللهم صيّبا نافعا 🌧️');
if(new Date().getDay()===5)Object.values(SAY).forEach(o=>Object.values(o).forEach(a=>a.splice(2,0,'جمعة مباركة، ما تنساش سورة الكهف 🕌')));
const temps={am:12,noon:17,eve:13,night:10};
let t=(h=>h<5||h>=19?'night':h<11?'am':h<16?'noon':'eve')(new Date().getHours()),w='rain',n=0;
const $=id=>document.getElementById(id);
const REG={north:'الشلف,بجاية,البليدة,تيزي وزو,الجزائر,جيجل,سكيكدة,عنابة,مستغانم,وهران,بومرداس,الطارف,تيبازة,ميلة,عين الدفلى,عين تموشنت,تلمسان,قالمة,البويرة,سيدي بلعباس,غليزان,معسكر',
rock:'أم البواقي,باتنة,تبسة,تيارت,الجلفة,سطيف,سعيدة,قسنطينة,المدية,المسيلة,البيض,برج بوعريريج,تيسمسيلت,خنشلة,سوق أهراس,النعامة,الأغواط,أفلو,بريكة,العريشة,قصر الشلالة,عين وسارة,مسعد,قصر البخاري,بوسعادة',
south:'أدرار,بسكرة,بشار,تمنراست,ورقلة,إليزي,تندوف,الوادي,غرداية,تيميمون,برج باجي مختار,أولاد جلال,بني عباس,عين صالح,عين قزام,تقرت,جانت,المغير,المنيعة,القنطرة,بئر العاتر,الأبيض سيدي الشيخ'};
const S={spring:['الربيع'],summer:['الصيف'],autumn:['الخريف'],winter:['الشتاء']};
let z='winter',city='جيجل';
const region=()=>Object.keys(REG).find(k=>REG[k].split(',').includes(city));
const F=(d,f,x='')=>`<path d="${d}" fill="${f}" ${x}/>`, Ln=(d,c,w,x='')=>`<path d="${d}" fill="none" stroke="${c}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round" ${x}/>`, O=(x,y,r,f,a='')=>`<circle cx="${x}" cy="${y}" r="${r}" fill="${f}" ${a}/>`;
const K='stroke="#26160f" stroke-width="1.6" stroke-linejoin="round"';
function land(g){
 const win=z==='winter'||w==='snow';let h='';
 if(g==='north'){
  h+=F('M0 150L70 62L120 118L185 48L280 150Z','#4d7f78')+(win?F('M52 85L70 62L88 82L76 78L68 86L62 79ZM163 74L185 48L209 75L193 70L184 80L176 70Z','#fff'):'');
  h+=F('M0 138Q90 92 200 150T400 150V260H0Z','#2f6b45')+F('M190 150H400V260H190Z',win?'#2c6690':'#1f93c4');
  for(let i=0;i<5;i++)h+=Ln(`M${180+i%2*22} ${160+i*15}q15 -${win?9:4} 30 0t30 0t30 0t30 0t30 0t30 0t30 0t30 0`,'#ffffff99',1.8,`class="wave" style="animation-delay:-${i*.6}s"`);
  const leaf={spring:'#63b552',summer:'#2e7d3c',autumn:'#d9772b',winter:'#24573c'}[z];
  [[18,150,1.2],[48,168,.9],[78,144,.8],[140,152,1],[168,170,.7]].forEach(([x,y,k],i)=>{h+=`<g transform="translate(${x} ${y}) scale(${k})"><g class="sway">`+F('M-3 0H3V22H-3Z','#5b3a24')+(i%2&&z!=='winter'?O(0,-12,17,leaf)+O(-11,-3,11,leaf)+O(11,-3,11,leaf):F('M0 -46L14 -20H7L19 0H-19L-7 -20H-14Z',leaf))+(win?F('M0 -46L8 -31H-8Z','#fff'):'')+'</g></g>'});
  h+=F('M0 196Q100 176 215 198Q235 225 205 260H0Z',win?'#b9a57c':'#ecd399');
  if(z==='summer')h+=Ln('M250 226V182','#fff',3)+F('M220 188Q250 150 280 188Z','#ff5a4f')+F('M300 158H344L334 170H310ZM322 156V128L342 154Z','#fff');
 }else if(g==='rock'){
  h+=F('M0 160L40 80L62 98L100 45L150 120L190 85L215 100L265 40L320 118L352 90L400 140V260H0Z','#9a6b58')+F('M100 45L150 120L118 112L108 140ZM265 40L320 118L285 108L280 138Z','#7a5045');
  if(win)h+=F('M84 66L100 45L120 76L106 70L98 80ZM247 62L265 40L288 72L272 66L262 76Z','#fff');
  h+=F('M0 170L60 138L110 165L180 135L260 172L330 140L400 165V260H0Z','#b98758')+F('M0 200Q200 180 400 204V260H0Z',win?'#c9b08a':z==='spring'?'#8fae54':'#c99a62');
  [[30,202,1.3],[300,196,1],[355,216,1.5],[200,190,.7]].forEach(([x,y,k])=>h+=`<g transform="translate(${x} ${y}) scale(${k})">`+F('M-22 12L-16 -8L-2 -16L16 -9L24 12Z','#8d8079')+F('M-2 -16L16 -9L24 12L4 12Z','#6f635e')+'</g>');
  [[70,212],[262,222],[335,180]].forEach(([x,y])=>h+=Ln(`M${x} ${y}q-6-10-12-12M${x} ${y}v-17M${x} ${y}q6-10 12-12`,z==='spring'?'#3f7d35':'#6b5a2e',2.5));
 }else{
  h+=F('M250 165V112Q262 96 270 112V128Q282 98 296 110L305 165Z','#a5562f');
  h+=F('M0 158Q80 108 170 150Q260 190 400 122V260H0Z','#e59a45')+F('M0 190Q120 140 240 190Q320 215 400 175V260H0Z','#f2b65a')+F('M0 222Q140 190 400 230V260H0Z','#f8cd78');
  [[45,205,1.25],[82,194,.85],[362,196,1.05]].forEach(([x,y,k])=>{h+=`<g transform="translate(${x} ${y}) scale(${k})">`+Ln('M0 0Q10 -40 2 -82','#7a4a22',8)+Ln('M0 0Q10 -40 2 -82','#a86c35',5,'stroke-dasharray="2 6"')+`<g transform="translate(2 -82)"><g class="sway">`;
   for(const d of ['-42 -2','-34 -26','-6 -38','26 -30','44 -6','30 14','-30 16']){const[a,b]=d.split(' ');h+=F(`M0 0Q${a/2} ${b-16} ${a} ${b}Q${a/2} ${+b-2} 0 4Z`,'#2f7a3a')}
   h+=O(-4,5,4,'#c9701c')+O(4,6,4,'#c9701c')+'</g></g></g>'});
  h+='<g transform="translate(288 186)">'+Ln('M6 14L2 36M16 14L18 36M34 14L32 36M44 12L48 36','#8a5a2b',3.5)+F('M0 14Q2 -2 14 0Q24 -22 36 0Q48 -2 48 14Q26 22 0 14Z','#b97e42')+Ln('M46 6Q60 4 60 -16','#b97e42',7)+F('M55 -22Q66 -24 70 -15L58 -11Z','#b97e42')+'</g>';
 }
 return h;
}
let wear='';
function guy(g){
 const hot=w==='hot'||z==='summer'&&w==='clear', wet=w==='rain', cold=!hot&&(w==='snow'||z==='winter'||t==='night'), des=g==='south';
 const skin='#dca478', hair='#231a17', gown=des&&cold?'#27477c':cold?'#7d5436':hot||des?'#f6f2e8':'#dfe6ea';
 const burnous=wet||w==='snow', qash=cold&&!burnous&&!des;
 wear=burnous?'البرنوس':qash?'القشابية':des?'القندورة والشاش':hot?'القندورة والمظل':'القندورة والسدرية والشاشية';
 let h='<ellipse cx="50" cy="147" rx="34" ry="5" fill="#0004"/>';
 if(burnous)h+=F('M32 56Q10 92 8 142Q50 150 92 142Q90 92 68 56Z','#efe6d2',K);
 h+=F('M39 126H48V142H39ZM52 126H61V142H52Z',skin,K)+F('M49 140V147H28Q32 140 39 140ZM51 140V147H72Q68 140 61 140Z','#e2a91f',K);
 h+=F('M37 57Q50 52 63 57L72 133Q50 140 28 133Z',gown,K)+Ln('M50 62V135','#0002',1.4);
 if(qash)for(const x of [39,44,56,61])h+=Ln(`M${x} 66L${x+(x-50)*.5} 132`,'#e6cfa6',1.6);
 if(!cold&&!des&&!hot)h+=F('M37 58L46 60L47 98L35 95ZM63 58L54 60L53 98L65 95Z','#7c1f2e',K)+Ln('M45 62L46 95M55 62L54 95','#e8c255',1.8,'stroke-dasharray="1 3"');
 h+=Ln('M44 58L50 72L56 58','#c9a24b',2);
 const arm=(d,x,y)=>Ln(d,'#26160f',14)+Ln(d,burnous?'#efe6d2':gown,11.5)+O(x,y,5.2,skin,K);
 h+=arm('M38 64Q27 80 28 98',28,101);
 h+=F('M45 46H55V59H45Z',skin)+((qash||burnous)?F('M28 46Q24 4 50 3T72 46Q70 60 60 62H40Q30 60 28 46Z',burnous?'#efe6d2':gown,K):'');
 h+=F('M35 26Q35 12 50 12T65 26L64 40Q61 50 55 55L50 57L45 55Q39 50 36 40Z',skin,K);
 h+=F('M36 38Q39 46 44 47Q50 43 56 47Q61 46 64 38Q64 50 56 56L50 58L44 56Q36 50 36 38Z','#3a2c27',K)+Ln('M46 55l1 2M50 55v3M54 55l-1 2','#b9b4b0',1);
 h+=F('M34 28Q31 9 50 10T66 28L62 20Q52 23 45 18Q40 24 37 22Z',hair)+Ln('M36 24v10M64 24v10','#a9a4a0',2.6);
 h+=Ln('M38 28L47 29.5M53 29.5L62 28',hair,3)+'<g class="eyes">'+[43,57].map(x=>F(`M${x-5} 34Q${x} 30 ${x+5} 33Q${x} 39 ${x-5} 34Z`,'#fff')+O(x,34,2.3,'#3a2113')+O(x-.8,33,.8,'#fff')+Ln(`M${x-5.5} 33.5Q${x} 29.5 ${x+5.5} 32.5`,hair,1.8)+Ln(`M${x-3} 39h5`,'#a86f4d',.8)).join('')+'</g>';
 h+=Ln('M51 33L49 42L52 43','#96603f',1.3)+F('M41 48Q45 43 50 45Q55 43 59 48Q54 47 50 48Q46 47 41 48Z',hair)+Ln(cold?'M46 51h8':'M45 50Q50 54 55 50',cold?'#5c1f18':'#fff',cold?1.5:2.2);
 if(des)h+=F('M32 23Q29 1 50 1T68 23Q58 14 50 16T32 23Z','#1d4f96',K)+Ln('M35 19Q30 46 36 66','#1d4f96',7)+Ln('M36 11Q50 5 64 12M34 17Q50 9 66 17','#4f83cc',1.5)+(w==='hot'?F('M34 41Q50 38 66 41Q64 62 50 64T34 41Z','#1d4f96',K):'');
 else if(hot)h+=F('M14 20Q50 30 86 20Q78 14 68 14Q62 -6 50 -6T32 14Q22 14 14 20Z','#e4bd68',K)+Ln('M33 12Q50 19 67 12','#b3242f',3)+Ln('M36 4Q50 9 64 4','#2f7a3a',2);
 else if(!qash&&!burnous)h+=F('M35 18Q36 3 50 3T65 18Q50 13 35 18Z','#a81427',K)+Ln('M50 3Q66 2 67 20','#111',2.2);
 if(wet){h+=Ln('M57 92L55 4M57 92q0 8-7 5','#222',3)+arm('M62 64Q78 92 58 88',57,87)+F('M-6 20Q2 -26 55 -28T116 20Q101 9 86 20Q71 9 55 20Q39 9 24 20Q9 9 -6 20Z','#1f6f4a',K)+Ln('M55 -28Q30 -14 24 20M55 -28Q80 -14 86 20M55 -28V20','#fff6',1.4)+Ln('M55 -28v-6','#222',3)}
 else if(t==='night'){h+=arm('M62 64Q76 76 79 90',79,91)+O(79,108,20,'#ffd45a44')+Ln('M74 99Q79 89 84 99','#333',2)+F('M72 99H86V118H72Z','#ffd45a',K)}
 else if(hot)h+=arm('M62 64Q82 82 74 62',73,60)+F('M66 62Q62 40 78 44T82 66Z','#d9b36a',K)+Ln('M68 46l10 18M76 45l-10 16','#8a5a2b',1.2);
 else h+=arm('M62 64Q80 76 76 66',76,66)+F('M70 56H82L80 70H72Z','#d8f0e0cc',K)+F('M71 61H81L80 69H72Z','#b8741f')+Ln('M74 53q-3-4 0-8M79 53q-3-4 0-8','#fff',1.5);
 return h;
}
function man(){
 const g=region();let h=`<defs><linearGradient id="sk" x1="0" y1="0" x2="0" y2="1"><stop offset="0" style="stop-color:var(--a)"/><stop offset="1" style="stop-color:var(--b)"/></linearGradient></defs><rect width="400" height="260" fill="url(#sk)"/>`;
 if(w==='clear'||w==='hot')h+=O(330,45,38,t==='night'?'#cfd8ff33':'#ffe27a44')+O(330,45,22,t==='night'?'#eef1ff':'#ffd23f');
 else for(const [x,y] of [[60,38],[215,25],[335,55]])h+=`<g class="cloud">`+O(x,y,20,'#e8eefacc')+O(x+22,y-8,25,'#e8eefacc')+O(x+48,y,18,'#e8eefacc')+'</g>';
 h+=land(g);
 if(t==='night')h+='<rect width="400" height="260" fill="#08103055"/>';
 if(w==='rain'||w==='snow'||w==='hot'&&g==='south')for(let i=0;i<60;i++){const x=(i*67)%420,y=(i*43)%250,dl=`style="animation-delay:-${(i%17)/10}s"`;
  h+=w==='rain'?Ln(`M${x} ${y}l-3 12`,'#dff2ffbb',1.3,`class="drop" ${dl}`):w==='snow'?O(x,y,1.5+i%3,'#fff',`class="flake" ${dl}`):Ln(`M${x} ${80+y*.7}h9`,'#ffe2a8aa',1.6,`class="sand" ${dl}`)}
 h+=`<g transform="translate(118 80) scale(1.12)"><g class="${w==='snow'||z==='winter'&&t==='night'?'shiver':'breathe'}">${guy(g)}</g></g>`;
 if(w==='rain')h+='<rect class="bolt" width="400" height="260" fill="#fff"/>';
 h+=`<rect x="100" y="232" width="200" height="22" rx="11" fill="#0008"/><text x="200" y="247" text-anchor="middle" fill="#fff" font-size="11">لبسة اليوم: ${wear}</text>`;
 $('scene').innerHTML=h;
 const V={clear:[5,5,5,4],cloud:[3,4,4,4],rain:[1,1,2,5],snow:[1,1,2,2],hot:[5,2,1,1]}[w].map((v,i)=>t==='night'&&i<3?Math.min(v,2):v);
 $('idx').innerHTML='<b>دليل يومك</b>'+['👕 نشر الصابون','🚗 غسل الطوموبيل','🌿 التحويسة','🌾 الفلاحة'].map((n,i)=>`<div class="ix"><span>${n}</span><span dir="ltr">${'●'.repeat(V[i])}<i>${'●'.repeat(5-V[i])}</i></span></div>`).join('');
}
function chips(id,src,cur,set){$(id).innerHTML=Object.entries(src).map(([k,v])=>`<button data-k="${k}" aria-pressed="${k===cur}">${v[0]}</button>`).join('');$(id).onclick=e=>{const k=e.target.dataset.k;if(k){set(k);n=0;draw()}}}
function draw(){
 chips('times',T,t,k=>t=k);chips('skies',W,w,k=>w=k);chips('seasons',S,z,k=>z=k);
 const [,hour,col]=T[t],[name,icon,d]=W[w],temp=w==='hot'?{am:34,noon:44,eve:38,night:31}[t]:temps[t]+d+{spring:5,summer:15,autumn:7,winter:0}[z]+{north:0,rock:-4,south:6}[region()];
 const sky=w==='clear'||w==='hot'?col:col.map(c=>`color-mix(in srgb,${c},#3a4658 ${w==='snow'?30:55}%)`);
 ['--a','--b','--c'].forEach((v,i)=>document.documentElement.style.setProperty(v,w==='hot'&&t!=='night'?['#c2571b','#e8943a','#f6d08b'][i]:sky[i]));
 document.body.classList.toggle('night',t==='night');
 $('sun').style.display=w==='clear'||w==='hot'?'':'none';
 $('temp').textContent=temp+'°';$('label').textContent=icon+' '+name;
 $('feel').textContent=(temp-(w==='snow'?3:0))+'°';$('hum').textContent=w==='hot'?'18%':'88%';$('wind').textContent=(w==='hot'?32:4)+' كم/س';
 $('say').textContent=SAY[w][t][n%SAY[w][t].length];
 $('hours').innerHTML=[0,1,2,3,4,5,6,7].map(i=>`<div>${i?String((hour+i)%24).padStart(2,'0')+':00':'دوكا'}<span>${icon==='☀️'&&((hour+i)%24>=18||(hour+i)%24<7)?'🌙':icon}</span>${temp-Math.round(i/3)*(t==='am'?-1:1)}°</div>`).join('');
 man();
}
$('days').innerHTML=[['اليوم','🌧️',13,15],['الثلاثاء','☁️',11,17],['الأربعاء','⛅',9,20],['الخميس','🌧️',11,18],['الجمعة','🌧️',8,16],['السبت','☁️',7,18],['الأحد','⛈️',11,18]].map(([a,b,lo,hi])=>`<div class="day"><b>${a}</b><span>${b}</span><span>${lo}°</span><i><u style="right:${(lo-7)/13*100}%;left:${(20-hi)/13*100}%"></u></i><span>${hi}°</span></div>`).join('');
$('tip').onclick=()=>{n++;draw()};
setInterval(()=>{n++;$('say').textContent=SAY[w][t][n%SAY[w][t].length]},7000);
const c=$('fx'),x=c.getContext('2d'),P=Array.from({length:110},()=>[Math.random(),Math.random(),Math.random()]);
const still=matchMedia('(prefers-reduced-motion:reduce)').matches;
const o=$('top'),y2=o.getContext('2d');let level=0,drops=[],last='';
function cards(ms){
 o.width=innerWidth;o.height=innerHeight;
 if(last!==w){last=w;level=0;drops=[]}
 if(w!=='rain'&&w!=='snow')return;
 level=still?.6:Math.min(1,level+.0015);
 document.querySelectorAll('.g').forEach((el,k)=>{
  const r=el.getBoundingClientRect();if(r.bottom<0||r.top>o.height)return;
  if(w==='rain'){
   y2.save();y2.beginPath();y2.roundRect(r.left,r.top,r.width,r.height,30);y2.clip();
   const base=r.bottom-level*Math.min(46,r.height*.3);
   y2.beginPath();y2.moveTo(r.left,r.bottom);
   for(let i=0;i<=r.width;i+=6)y2.lineTo(r.left+i,base+Math.sin(i/28+ms/350+k)*3+Math.sin(i/11-ms/230)*1.5);
   y2.lineTo(r.right,r.bottom);y2.fillStyle='#6cc6ff66';y2.fill();y2.strokeStyle='#e4f6ffcc';y2.stroke();y2.restore();
   if(Math.random()<r.width/1400)drops.push({x:r.left+20+Math.random()*(r.width-40),y:r.top,a:1});
   for(let i=0;i<3;i++){const px=r.left+r.width*(.2+.3*i),f=(ms/1800+k*.37+i*.29)%1;y2.fillStyle='#d5f0ffdd';y2.beginPath();y2.ellipse(px,r.bottom+f*f*14,2.2,3+f*2,0,0,7);y2.fill()}
  }else{
   y2.fillStyle='#fff';y2.shadowColor='#9fc4ee';y2.shadowBlur=8;y2.beginPath();y2.moveTo(r.left+14,r.top+5);
   for(let i=14;i<=r.width-14;i+=8){const edge=Math.min(1,(i-10)/40,(r.width-10-i)/40);y2.lineTo(r.left+i,r.top+2-level*edge*(11+6*Math.sin(i/37+k*2)+3*Math.sin(i/13)))}
   y2.lineTo(r.right-14,r.top+5);
   for(let i=r.width-20;i>20;i-=26)y2.quadraticCurveTo(r.left+i,r.top+4+level*(5+5*Math.abs(Math.sin(i+k))),r.left+i-13,r.top+4);
   y2.fill();y2.shadowBlur=0;
  }
 });
 drops=drops.filter(d=>d.a>0);
 for(const d of drops){const q=1-d.a;y2.strokeStyle=`rgba(220,244,255,${d.a})`;y2.beginPath();y2.arc(d.x,d.y,2+q*11,Math.PI,0);y2.stroke();d.a-=.07}
}
function fx(ms){
 cards(ms);
 c.width=innerWidth;c.height=innerHeight;
 for(const [a,b,r] of P){
  if(w==='rain'||w==='snow'){const s=w==='rain'?.7:.07,y=(b+ms/1000*s*(.5+r))%1*c.height,px=a*c.width;x.fillStyle='#ffffffaa';
   if(w==='rain')x.fillRect(px,y,1.3,14);else{x.beginPath();x.arc(px+Math.sin(ms/900+r*9)*9,y,1+r*2.5,0,7);x.fill()}}
  else if(t==='night'){x.fillStyle=`rgba(255,255,255,${.3+.5*Math.abs(Math.sin(ms/1200+r*9))})`;x.fillRect(a*c.width,b*c.height*.7,1.8,1.8)}
 }
 if(!still)requestAnimationFrame(fx);
}
$('city').innerHTML=Object.entries({north:'الشمال',rock:'الهضاب والداخل',south:'الصحراء'}).map(([k,l])=>`<optgroup label="${l}">`+REG[k].split(',').map(c=>`<option ${c===city?'selected':''}>${c}</option>`).join('')+'</optgroup>').join('');
$('city').onchange=e=>{city=e.target.value;draw()};
let au,gn,fl;
function tune(){if(!au)return;const on=$('snd').getAttribute('aria-pressed')==='true';gn.gain.value=on?{rain:.12,snow:.03,hot:.05,cloud:.02,clear:.01}[w]:0;fl.frequency.value={rain:2500,snow:350,hot:700,cloud:500,clear:400}[w]}
$('snd').onclick=e=>{e.target.setAttribute('aria-pressed',e.target.getAttribute('aria-pressed')!=='true');
 if(!au){au=new AudioContext();const b=au.createBuffer(1,au.sampleRate*2,au.sampleRate),d=b.getChannelData(0);for(let i=0;i<d.length;i++)d[i]=Math.random()*2-1;const src=au.createBufferSource();src.buffer=b;src.loop=true;fl=au.createBiquadFilter();gn=au.createGain();src.connect(fl).connect(gn).connect(au.destination);src.start()}tune()};
document.addEventListener('click',tune);
$('scene').onclick=()=>$('tip').click();
const GEO="أدرار,27.87,-0.29;الشلف,36.17,1.33;الأغواط,33.80,2.87;أم البواقي,35.88,7.11;باتنة,35.56,6.17;بجاية,36.75,5.06;بسكرة,34.85,5.73;بشار,31.62,-2.22;البليدة,36.47,2.83;البويرة,36.37,3.90;تمنراست,22.79,5.52;تبسة,35.40,8.12;تلمسان,34.88,-1.32;تيارت,35.37,1.32;تيزي وزو,36.71,4.05;الجزائر,36.75,3.06;الجلفة,34.67,3.26;جيجل,36.82,5.77;سطيف,36.19,5.41;سعيدة,34.83,0.15;سكيكدة,36.88,6.91;سيدي بلعباس,35.19,-0.63;عنابة,36.90,7.77;قالمة,36.46,7.43;قسنطينة,36.37,6.61;المدية,36.26,2.75;مستغانم,35.93,0.09;المسيلة,35.71,4.54;معسكر,35.40,0.14;ورقلة,31.95,5.33;وهران,35.70,-0.63;البيض,33.68,1.02;إليزي,26.48,8.47;برج بوعريريج,36.07,4.76;بومرداس,36.77,3.48;الطارف,36.77,8.31;تندوف,27.67,-8.15;تيسمسيلت,35.61,1.81;الوادي,33.37,6.86;خنشلة,35.43,7.14;سوق أهراس,36.29,7.95;تيبازة,36.59,2.45;ميلة,36.45,6.26;عين الدفلى,36.26,1.97;النعامة,33.27,-0.31;عين تموشنت,35.30,-1.14;غرداية,32.49,3.67;غليزان,35.74,0.56;تيميمون,29.26,0.23;برج باجي مختار,21.33,0.95;أولاد جلال,34.43,5.06;بني عباس,30.13,-2.17;عين صالح,27.19,2.48;عين قزام,19.57,5.77;تقرت,33.10,6.06;جانت,24.55,9.48;المغير,33.95,5.92;المنيعة,30.58,2.88;أفلو,34.11,2.10;بريكة,35.39,5.37;القنطرة,35.22,5.71;بئر العاتر,34.74,8.06;العريشة,34.22,-1.26;قصر الشلالة,35.21,2.32;عين وسارة,35.45,2.91;مسعد,34.16,3.50;قصر البخاري,35.89,2.75;بوسعادة,35.21,4.18;الأبيض سيدي الشيخ,32.89,0.55".split(';').map(e=>e.split(','));
$('gps').onclick=()=>{const fail=()=>$('gmsg').textContent='ما قدرناش نحددو موقعك هنا. اختار الولاية من القائمة.';
 if(!navigator.geolocation)return fail();
 $('gmsg').textContent='راني نحوّس على موقعك...';
 navigator.geolocation.getCurrentPosition(({coords:c})=>{const d=e=>Math.hypot(e[1]-c.latitude,(e[2]-c.longitude)*Math.cos(c.latitude*Math.PI/180));const b=GEO.reduce((m,e)=>d(e)<d(m)?e:m);
  if(d(b)>4)return $('gmsg').textContent='راك بعيد على الجزائر، اختار الولاية يدوياً.';
  city=b[0];$('city').value=city;$('gmsg').textContent='أقرب ولاية ليك: '+city;draw()},fail,{timeout:10000})};
draw();requestAnimationFrame(fx);

/* live data */
const store=(k,v)=>{try{if(v===undefined)return localStorage.getItem(k);localStorage.setItem(k,v)}catch(e){}return null};
const base=draw;let data=null,dataCity='',asked='';
const skyOf=(c,T,H)=>(c>=71&&c<=77)||c===85||c===86?'snow':(c>=51&&c<=67)||c>=80?'rain':T>=38||(T>=35&&H<=30)?'hot':c>=2?'cloud':'clear';
function clock(){const d=new Date(),H=d.getHours(),m=d.getMonth()+1;t=H<5||H>=19?'night':H<11?'am':H<16?'noon':'eve';z=m>=3&&m<=5?'spring':m>=6&&m<=8?'summer':m>=9&&m<=11?'autumn':'winter';
 const md=m*100+d.getDate();$('c1').textContent='🌾 '+(md>=1225||md<=113?'الليالي البيض':md<=202?'الليالي السود':md>=310&&md<=317?'الحسوم':md>=725&&md<=902?'السمايم':S[z][0]);
 const y=d.getFullYear(),today=new Date(y,m-1,d.getDate());let next=new Date(y,0,12);if(today>next)next=new Date(y+1,0,12);const left=Math.round((next-today)/864e5);
 $('c2').textContent='ⵣ '+(y+(md<112?949:950))+(left?'، باقي على يناير '+left+' يوم':'، أسڨاس أمڨاز 🎉')}
function paint(){
 if(!data||dataCity!==city){['temp','feel','hum','wind'].forEach(i=>$(i).textContent='…');$('hours').innerHTML=$('days').innerHTML=$('c3').textContent='';return}
 const c=data.current,dy=data.daily,hr=data.hourly,R=Math.round;
 $('temp').textContent=R(c.temperature_2m)+'°';$('feel').textContent=R(c.apparent_temperature)+'°';$('hum').textContent=R(c.relative_humidity_2m)+'%';$('wind').textContent=R(c.wind_speed_10m)+' كم/س';
 const s=Math.max(0,hr.time.findIndex(x=>x.slice(0,13)===c.time.slice(0,13)));
 $('hours').innerHTML=[0,1,2,3,4,5,6,7].map(i=>{const k=s+i;return `<div>${i?hr.time[k].slice(11,16):'دوكا'}<span>${W[skyOf(hr.weather_code[k],hr.temperature_2m[k],99)][1]}</span>${R(hr.temperature_2m[k])}°</div>`}).join('');
 const lo=Math.min(...dy.temperature_2m_min),span=Math.max(1,Math.max(...dy.temperature_2m_max)-lo);
 $('days').innerHTML=dy.time.map((d,i)=>`<div class="day"><b>${i?new Date(d+'T12:00').toLocaleDateString('ar-DZ',{weekday:'long'}):'اليوم'}</b><span>${W[skyOf(dy.weather_code[i],dy.temperature_2m_max[i],99)][1]}</span><span>${R(dy.temperature_2m_min[i])}°</span><i><u style="right:${(dy.temperature_2m_min[i]-lo)/span*100}%;left:${100-(dy.temperature_2m_max[i]-lo)/span*100}%"></u></i><span>${R(dy.temperature_2m_max[i])}°</span></div>`).join('');
 $('c3').textContent='🌅 الشروق '+dy.sunrise[0].slice(11)+' · الغروب '+dy.sunset[0].slice(11);
}
function apply(){clock();if(data&&dataCity===city){const c=data.current;w=skyOf(c.weather_code,c.temperature_2m,c.relative_humidity_2m)}base();paint();tune()}
async function load(){
 const want=city;asked=want;const g=GEO.find(e=>e[0]===want);
 store('city',want);if(window.Android)Android.setCity(want);
 try{const r=await fetch(`https://api.open-meteo.com/v1/forecast?latitude=${g[1]}&longitude=${g[2]}&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m&hourly=temperature_2m,weather_code&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset&timezone=auto&forecast_days=7`);
  if(!r.ok)throw 0;const j=await r.json();if(want!==city)return;data=j;dataCity=want;store('data:'+want,JSON.stringify(j));$('gmsg').textContent=''}
 catch(e){if(want!==city)return;const old=store('data:'+want);if(old){data=JSON.parse(old);dataCity=want}$('gmsg').textContent=old?'بلا أنترنت: هذي آخر معلومات محفوظة':'ما كاش أنترنت، عاود من بعد'}
 apply();
}
draw=()=>{apply();if(asked!==city)load()};
const saved=store('city');if(saved&&GEO.some(e=>e[0]===saved)){city=saved;$('city').value=saved}
draw();setInterval(load,900000);
document.addEventListener('visibilitychange',()=>{if(!document.hidden)load()});
</script>
</body>
</html>
HTML_EOF

cat << 'EOF' > app/build.gradle.kts
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}
android {
    namespace = "com.algeria.weather"
    compileSdk = 34
    defaultConfig {
        applicationId = "com.algeria.weather"
        minSdk = 26
        targetSdk = 34
        versionCode = 2
        versionName = "2.0"
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
}
dependencies {
    implementation("androidx.activity:activity-ktx:1.9.0")
    implementation("androidx.webkit:webkit:1.11.0")
}
EOF

M=app/src/main/AndroidManifest.xml
grep -q ACCESS_FINE_LOCATION $M || sed -i 's|<application|<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />\n    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />\n    <application|' $M
grep -q configChanges $M || sed -i 's|android:name=".MainActivity"|android:name=".MainActivity" android:configChanges="orientation\|screenSize\|screenLayout\|smallestScreenSize\|uiMode"|' $M

cat << 'EOF' > $P/MainActivity.kt
package com.algeria.weather

import android.Manifest
import android.annotation.SuppressLint
import android.os.Bundle
import android.webkit.GeolocationPermissions
import android.webkit.JavascriptInterface
import android.webkit.WebChromeClient
import android.webkit.WebResourceRequest
import android.webkit.WebResourceResponse
import android.webkit.WebView
import android.webkit.WebViewClient
import androidx.activity.ComponentActivity
import androidx.activity.result.contract.ActivityResultContracts
import androidx.webkit.WebViewAssetLoader

class MainActivity : ComponentActivity() {
    private var origin: String? = null
    private var reply: GeolocationPermissions.Callback? = null
    private val ask = registerForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) { r ->
        reply?.invoke(origin, r.values.any { it }, false)
        reply = null
    }

    @SuppressLint("SetJavaScriptEnabled")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val assets = WebViewAssetLoader.Builder()
            .addPathHandler("/assets/", WebViewAssetLoader.AssetsPathHandler(this))
            .build()
        val web = WebView(this)
        web.settings.javaScriptEnabled = true
        web.settings.domStorageEnabled = true
        web.settings.setGeolocationEnabled(true)
        web.webViewClient = object : WebViewClient() {
            override fun shouldInterceptRequest(view: WebView, request: WebResourceRequest): WebResourceResponse? =
                assets.shouldInterceptRequest(request.url)
        }
        web.webChromeClient = object : WebChromeClient() {
            override fun onGeolocationPermissionsShowPrompt(o: String, callback: GeolocationPermissions.Callback) {
                origin = o
                reply = callback
                ask.launch(arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION))
            }
        }
        web.addJavascriptInterface(Bridge(), "Android")
        setContentView(web)
        web.loadUrl("https://appassets.androidplatform.net/assets/index.html")
    }

    inner class Bridge {
        @JavascriptInterface
        fun setCity(name: String) {
            val city = cities.firstOrNull { it.name == name } ?: return
            saveCity(applicationContext, city)
            WeatherWidgetProvider.refresh(applicationContext)
        }
    }
}
EOF

echo "✅ Done. Now: git add -A && git commit -m v2 && git push"
