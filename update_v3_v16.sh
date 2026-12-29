#!/usr/bin/env bash
# DzWeather 3.0 (v16) — Run inside the DzWeather repository root in GitHub Codespaces
set -euo pipefail

P="app/src/main/java/com/algeria/weather"
mkdir -p "app/src/main/assets" "$P"

cat << 'HTML_EOF' > app/src/main/assets/index.html
<!doctype html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<title>طقس الجزائر • DzWeather 3.0 (Liquid Glass v16)</title>
<link href="https://fonts.googleapis.com/css2?family=Alexandria:wght@200;400;600;700&display=swap" rel="stylesheet">
<style>
:root{
  color-scheme:dark;
  --ink:#f5fbfb;--mute:rgba(235,248,248,.78);
  --bg1:#0b3b42;--bg2:#157078;--bg3:#082228;
  --card:rgba(255,255,255,.13);
  --line:rgba(255,255,255,.28);
  --shine:rgba(255,255,255,.54);
  --hi:#c8ff08;--warm:#ffb547;
}
body.light{
  color-scheme:light;
  --ink:#072a2e;--mute:rgba(7,42,46,.74);
  --bg1:#dff3f2;--bg2:#b6e4e0;--bg3:#f4fbfa;
  --card:rgba(255,255,255,.52);
  --line:rgba(255,255,255,.78);
  --shine:rgba(255,255,255,.96);
  --hi:#005e60;--warm:#d97706;
}
*{box-sizing:border-box;margin:0}
body{
  font-family:Alexandria,system-ui,sans-serif;
  background:
    radial-gradient(circle at 82% 10%, var(--bg2) 0%, transparent 52%),
    radial-gradient(circle at 18% 82%, rgba(200,255,8,.14), transparent 46%),
    linear-gradient(160deg, var(--bg1) 0%, var(--bg3) 100%);
  color:var(--ink);min-height:100vh;padding-bottom:96px;
  padding-top:env(safe-area-inset-top,0px);
  overflow-x:hidden;
  transition:background .55s ease, color .3s ease;
}
#weatherCanvas{position:fixed;inset:0;width:100%;height:100%;pointer-events:none;z-index:40}
main{max-width:460px;margin:auto;position:relative;z-index:2}
button,select{font:inherit;color:inherit;cursor:pointer}

#stage{
  position:relative;height:328px;border-radius:0 0 38px 38px;overflow:hidden;
  border-bottom:1px solid var(--shine);
  box-shadow:0 20px 44px rgba(0,0,0,.18);
}
#scene{width:100%;height:100%;display:block}
.bar{position:absolute;top:12px;inset-inline:12px;display:flex;gap:8px;z-index:30}
.bar label{flex:1}
.bar select,.bar button{
  border:1px solid var(--shine);border-radius:99px;
  background:rgba(255,255,255,.18);color:#fff;backdrop-filter:blur(16px);
  -webkit-backdrop-filter:blur(16px);
  height:42px;padding:0 14px;font-size:13.5px;width:100%;
  box-shadow:inset 0 1px 0 rgba(255,255,255,.45);
}
.bar button{width:42px;padding:0;flex:0 0 42px}
.bar button[aria-pressed=true]{background:var(--hi);color:#082022;font-weight:700}

.meta-strip{position:absolute;top:62px;inset-inline:14px;display:flex;justify-content:center;gap:6px;flex-wrap:wrap;z-index:25}
.chip-pill{
  font-size:10.8px;padding:4px 10px;border-radius:99px;
  background:rgba(255,255,255,.16);color:#fff;backdrop-filter:blur(12px);
  border:1px solid rgba(255,255,255,.32);
}
.now{position:absolute;top:98px;inset-inline:0;text-align:center;text-shadow:0 4px 18px rgba(0,0,0,.35);z-index:25}
#temp{font-size:82px;font-weight:200;line-height:1.02;direction:ltr}
#label{font-size:16px;font-weight:600}
#hl{font-size:12px;opacity:.92;margin-top:4px}
#gmsg{display:block;text-align:center;font-size:11.5px;color:var(--mute);padding:6px 12px}

/* شريط تجربة مؤقت (للمعاينة فقط) */
.lab-bar{
  margin:0 14px 12px;padding:8px 10px;border-radius:18px;
  display:flex;align-items:center;justify-content:space-between;gap:6px;flex-wrap:wrap;
  background:rgba(255,255,255,.12);border:1px dashed rgba(200,255,8,.58);
  backdrop-filter:blur(14px);font-size:11px;
}
.lab-tag{color:var(--hi);font-weight:700}
.lab-btns{display:flex;gap:5px;flex-wrap:wrap}
.lab-btn{
  border:1px solid rgba(255,255,255,.32);background:rgba(255,255,255,.14);
  border-radius:99px;padding:4px 9px;font-size:10.8px;font-weight:600;
}
.lab-btn.active{background:var(--hi);color:#082022;border-color:var(--hi)}

[data-p]{display:none;padding:0 14px}
body[data-tab=today] [data-p=today],
body[data-tab=week] [data-p=week],
body[data-tab=guide] [data-p=guide],
body[data-tab=passport] [data-p=passport]{display:grid;gap:14px}
body:not([data-tab=today]) #stage{height:215px}
body:not([data-tab=today]) #temp{font-size:52px}

/* البطاقة الزجاجية Liquid Glass */
.g{
  position:relative;overflow:visible;
  background:linear-gradient(155deg, rgba(255,255,255,.22), var(--card) 52%, rgba(255,255,255,.06));
  backdrop-filter:blur(22px) saturate(145%);
  -webkit-backdrop-filter:blur(22px) saturate(145%);
  border:1px solid var(--line);
  border-top:1.2px solid var(--shine);
  border-radius:26px;padding:16px;
  box-shadow:0 14px 34px rgba(0,0,0,.14), inset 0 1px 0 rgba(255,255,255,.32);
}
.g > *{position:relative;z-index:2}

.tip{display:flex;flex-direction:column;gap:9px;text-align:start;margin-top:-10px;border-color:rgba(200,255,8,.55);width:100%}
.tip-top{display:flex;justify-content:space-between;align-items:center;width:100%}
.tag-kind{font-size:11px;font-weight:700;padding:4px 10px;border-radius:99px;background:rgba(200,255,8,.2);color:var(--hi)}
#say{display:block;font-size:14.5px;line-height:1.72;font-weight:600}
.prog-track{width:100%;height:4px;border-radius:99px;background:rgba(255,255,255,.18);overflow:hidden}
.prog-fill{height:100%;width:0%;background:linear-gradient(90deg,var(--hi),#7dd8ff)}

.stats{display:grid;grid-template-columns:repeat(3,1fr);text-align:center;font-size:11.5px;color:var(--mute)}
.stats b{display:block;color:var(--ink);font-size:18.5px;margin-top:3px}
.stats span+span{border-inline-start:1px solid var(--line)}

.sea-card{display:flex;justify-content:space-between;align-items:center;gap:12px}
.sea-wave{font-size:28px;font-weight:700;color:var(--hi);direction:ltr}
.wear{display:flex;gap:12px;align-items:center}.wear span{font-size:28px}

.hours{display:flex;overflow-x:auto;gap:8px;padding:10px;scrollbar-width:none}
.hours::-webkit-scrollbar{display:none}
.hours div{flex:0 0 64px;text-align:center;border-radius:18px;padding:10px 4px;font-size:11.5px;background:rgba(255,255,255,.12)}
.hours div:first-child{background:var(--hi);color:#082022;font-weight:700}
.hours span{display:block;font-size:20px;margin:5px 0}

.day{display:grid;grid-template-columns:76px 28px 34px 1fr 34px;gap:8px;align-items:center;padding:11px 0;font-size:13px}
.day+.day{border-top:1px solid var(--line)}
.day i{height:5px;border-radius:9px;background:rgba(255,255,255,.18);position:relative;display:block}
.day u{position:absolute;inset-block:0;border-radius:9px;background:linear-gradient(to left,#7dd8ff,var(--warm))}

.tiles{display:grid;grid-template-columns:1fr 1fr;gap:12px}
.tl{border-radius:22px;padding:14px;border-bottom:4px solid var(--k);display:grid;gap:3px}
.tl span{font-size:22px}.tl small{color:var(--mute);font-size:11px}.tl b{font-size:15px}

.passport-card{border-radius:26px;padding:18px;background:linear-gradient(145deg,rgba(255,255,255,.22),rgba(0,94,96,.68));border:1px solid var(--shine);backdrop-filter:blur(22px);color:#fff;display:grid;gap:10px}
.passport-quote{font-size:13.5px;line-height:1.7;background:rgba(255,255,255,.16);border-radius:16px;padding:12px}
.compare-row{display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:10px}
.cmp-box{background:rgba(255,255,255,.12);border:1px solid var(--line);border-radius:18px;padding:12px;text-align:center}

nav{position:fixed;bottom:0;inset-inline:0;z-index:35;display:flex;justify-content:center;background:rgba(10,36,40,.72);backdrop-filter:blur(20px);border-top:1px solid var(--line);padding-bottom:env(safe-area-inset-bottom,0px)}
nav button{flex:1;max-width:115px;background:none;border:0;padding:10px 0;font-size:11px;color:var(--mute)}
nav button span{display:block;font-size:19px}
nav button[aria-current=true]{color:var(--hi);font-weight:700}
.sway{transform-box:fill-box;transform-origin:bottom center;animation:sw 4s ease-in-out infinite alternate}
@keyframes sw{from{transform:rotate(-2.5deg)}to{transform:rotate(2.5deg)}}

.radar-box{margin-top:10px;padding:12px;border-radius:18px;background:rgba(255,255,255,.10);border:1px solid var(--line);font-size:12.5px;line-height:1.7}
.pref-bar{display:flex;gap:6px;flex-wrap:wrap;margin-top:8px}
.pref-chip{border:1px solid var(--line);background:rgba(255,255,255,.10);border-radius:99px;padding:5px 11px;font-size:11px;font-weight:600}
.pref-chip.on{background:var(--hi);color:#082022;border-color:var(--hi)}
.alert-banner{margin:0 14px 10px;padding:9px 13px;border-radius:16px;font-size:12px;font-weight:600;background:rgba(255,181,71,.18);border:1px solid rgba(255,181,71,.45);display:none}


.delta-pill{display:inline-flex;align-items:center;gap:4px;font-size:11px;padding:4px 10px;border-radius:99px;background:rgba(200,255,8,.14);border:1px solid rgba(200,255,8,.35);color:var(--hi);margin-top:6px}
.mood-grid{display:grid;grid-template-columns:1fr 1fr;gap:10px}
.mood-card{padding:13px;border-radius:20px;background:rgba(255,255,255,.06);border:1px solid var(--line);display:grid;gap:4px}
.mood-card small{color:var(--mute);font-size:10.8px}
.mood-card b{font-size:13.8px}
.mood-card em{font-style:normal;font-size:11px;color:var(--mute);line-height:1.5}
.evening-banner{padding:12px 14px;border-radius:20px;background:linear-gradient(135deg,rgba(255,181,71,.16),rgba(0,94,96,.22));border:1px solid rgba(255,181,71,.38);font-size:12.2px;line-height:1.65;display:none}
.snd-btn{border:1px solid var(--shine);background:rgba(255,255,255,.14);border-radius:99px;padding:5px 11px;font-size:11px;font-weight:700}
.snd-btn.on{background:var(--hi);color:#082022;border-color:var(--hi)}

</style>
</head>
<body data-tab="today">
<canvas id="weatherCanvas"></canvas>
<main>
  <div id="stage">
    <svg id="scene" viewBox="0 0 400 260" preserveAspectRatio="xMidYMax slice"></svg>
    <div class="bar">
      <label><select id="city" aria-label="الولاية"></select></label>
      <button id="gps" title="أقرب ولاية">📍</button>
      <button id="snd" aria-pressed="false" title="صوت مطر/ريح هادئ">🔊</button>
      <button id="theme" aria-pressed="false" title="الوضع">☀️</button>
    </div>
    <div class="meta-strip">
      <span class="chip-pill" id="sunState">🌅 الغروب --:--</span>
      <span class="chip-pill" id="regionPill">المنطقة</span>
      <span class="chip-pill" id="fxPill">تلقائي</span>
    </div>
    <section class="now">
      <div id="temp">14°</div>
      <div id="label">⛅ غائم جزئياً · سكيكدة</div>
      <div id="hl">العليا 16° · الدنيا 10°</div>
      <div class="delta-pill" id="yesterdayDelta">📊 مقارنة بالبارح: جاري الحساب</div>
    </section>
  </div>

  <span id="gmsg" role="status"></span>

  <!-- شريط تجربة مؤقت (للمعاينة فقط - لا يدخل في APK النهائي) -->
  <div class="alert-banner" id="jumpAlert"></div>
</div>

  <div data-p="today">
    <button class="g tip" id="tip">
      <div class="tip-top">
        <span class="tag-kind" id="msgKind">دارجة • محلي</span>
        <span style="font-size:11px;color:var(--mute)" id="timerTxt">20ث</span>
      </div>
      <div style="display:flex;gap:10px;align-items:flex-start">
        <span style="font-size:24px" id="msgIco">💬</span>
        <div>
          <span id="say">جاري تحضير ميساج الجو...</span>
          <small style="display:block;font-size:11px;color:var(--mute);margin-top:3px">يتبدل تلقائياً كل 20 ثانية • اضغط للتبديل</small>
        </div>
      </div>
      <div class="prog-track"><div class="prog-fill" id="prog"></div></div>
    </button>

    <section class="g stats">
      <span>المحسوسة<b id="feel">13°</b></span>
      <span>الرطوبة<b id="hum">72%</b></span>
      <span>الرياح<b id="wind">14 كم/س</b></span>
    </section>

    <section class="g sea-card" id="seaCard">
      <div>
        <small style="color:var(--mute);font-size:11px">حالة البحر والموج</small>
        <b id="seaState" style="display:block;font-size:15px;margin-top:2px">هادئ إلى قليل الهيجان</b>
        <small id="seaNote" style="color:var(--mute);font-size:11px">تقدير حسب سرعة واتجاه الرياح</small>
      </div>
      <div class="sea-wave" id="seaWave">0.8m</div>
    </section>

    <section class="g wear">
      <span>🧥</span>
      <div><small style="color:var(--mute);font-size:11px">واش يلبس ويناسب اليوم</small><b id="wr">معطف خفيف</b></div>
    </section>
    <section class="evening-banner" id="eveningBrief"></section>
    <section class="g">
      <div class="mood-grid">
        <div class="mood-card"><small>🍲 ماكلة الجو</small><b id="foodMood">شربة / تيزانة</b><em id="foodNote">تناسب البرودة والمطر</em></div>
        <div class="mood-card"><small>🚘 الطوموبيل والباربريز</small><b id="carCare">زجاج صافي</b><em id="carNote">تفقد المساحات</em></div>
        <div class="mood-card"><small>⏱️ أحسن نافذة نشاط</small><b id="bestWindow">16:00 – 17:15</b><em id="windowNote">قبل نزول الحرارة</em></div>
        <div class="mood-card"><small>⚡ اقتصاد الدار</small><b id="homeEco">تهوية ذكية</b><em id="ecoNote">توفير الطاقة</em></div>
      </div>
    </section>

    <section class="g hours" id="hours"></section>
  </div>

  <div data-p="week"><section class="g" id="days"></section></div>

  <div data-p="guide">
    <section id="idx"></section>
    <section class="g" style="display:grid;gap:8px;font-size:13.5px">
      <div id="c1">🌾 الفصول والليالي</div>
      <div id="c2">ⵣ التقويم الأمازيغي</div>
      <div id="c3">🌅 الشروق --:-- · الغروب --:--</div>
    </section>
  </div>

  <div data-p="passport">
    <section class="passport-card" id="passportCard"></section>
    <section class="g">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b>⚖️ مقارنة ولايتين</b>
        <select id="cmpCity" style="background:rgba(255,255,255,.16);border:1px solid var(--line);border-radius:12px;padding:6px 10px;font-size:12px"></select>
      </div>
      <div class="compare-row" id="cmpBox"></div>
      <div class="radar-box" id="roadRadar">جاري تحليل الطريق بين الولايتين...</div>
      <div class="pref-bar" id="prefBar">
        <button class="pref-chip on" data-pref="all">الكل</button>
        <button class="pref-chip" data-pref="sea">البحر</button>
        <button class="pref-chip" data-pref="road">الطريق</button>
        <button class="pref-chip" data-pref="family">العائلة</button>
      </div>
      <div style="display:flex;gap:8px;margin-top:10px">
        <button class="lab-btn active" id="exportStoryBtn" style="flex:1;padding:9px 12px;font-size:12px">🖼️ تصدير بطاقة ستوري (PNG)</button>
        <button class="lab-btn" id="copyStoryBtn" style="padding:9px 12px;font-size:12px">📋 نسخ النص</button>
      </div>
    </section>
  </div>
</main>
<nav id="nav"></nav>

<script>
const GEO = [
  ["01","أدرار",27.87,-0.29,"south","south",0],["02","الشلف",36.17,1.33,"north","center",1],
  ["03","الأغواط",33.80,2.87,"rock","south",0],["04","أم البواقي",35.88,7.11,"rock","east",0],
  ["05","باتنة",35.56,6.17,"rock","east",0],["06","بجاية",36.75,5.06,"north","kabyle",1],
  ["07","بسكرة",34.85,5.73,"south","south",0],["08","بشار",31.62,-2.22,"south","south",0],
  ["09","البليدة",36.47,2.83,"north","center",0],["10","البويرة",36.37,3.90,"rock","kabyle",0],
  ["11","تمنراست",22.79,5.52,"south","south",0],["12","تبسة",35.40,8.12,"rock","east",0],
  ["13","تلمسان",34.88,-1.32,"north","west",1],["14","تيارت",35.37,1.32,"rock","west",0],
  ["15","تيزي وزو",36.71,4.05,"north","kabyle",1],["16","الجزائر",36.75,3.06,"north","center",1],
  ["17","الجلفة",34.67,3.26,"rock","south",0],["18","جيجل",36.82,5.77,"north","east",1],
  ["19","سطيف",36.19,5.41,"rock","east",0],["20","سعيدة",34.83,0.15,"rock","west",0],
  ["21","سكيكدة",36.88,6.91,"north","east",1],["22","سيدي بلعباس",35.19,-0.63,"north","west",0],
  ["23","عنابة",36.90,7.77,"north","east",1],["24","قالمة",36.46,7.43,"north","east",0],
  ["25","قسنطينة",36.37,6.61,"rock","east",0],["26","المدية",36.26,2.75,"rock","center",0],
  ["27","مستغانم",35.93,0.09,"north","west",1],["28","المسيلة",35.71,4.54,"rock","center",0],
  ["29","معسكر",35.40,0.14,"north","west",0],["30","ورقلة",31.95,5.33,"south","south",0],
  ["31","وهران",35.70,-0.63,"north","west",1],["32","البيض",33.68,1.02,"rock","west",0],
  ["33","إليزي",26.48,8.47,"south","south",0],["34","برج بوعريريج",36.07,4.76,"rock","east",0],
  ["35","بومرداس",36.77,3.48,"north","center",1],["36","الطارف",36.77,8.31,"north","east",1],
  ["37","تندوف",27.67,-8.15,"south","south",0],["38","تيسمسيلت",35.61,1.81,"rock","center",0],
  ["39","الوادي",33.37,6.86,"south","south",0],["40","خنشلة",35.43,7.14,"rock","east",0],
  ["41","سوق أهراس",36.29,7.95,"rock","east",0],["42","تيبازة",36.59,2.45,"north","center",1],
  ["43","ميلة",36.45,6.26,"north","east",0],["44","عين الدفلى",36.26,1.97,"north","center",0],
  ["45","النعامة",33.27,-0.31,"rock","west",0],["46","عين تموشنت",35.30,-1.14,"north","west",1],
  ["47","غرداية",32.49,3.67,"south","south",0],["48","غليزان",35.74,0.56,"north","west",0],
  ["49","تيميمون",29.26,0.23,"south","south",0],["50","برج باجي مختار",21.33,0.95,"south","south",0],
  ["51","أولاد جلال",34.43,5.06,"south","south",0],["52","بني عباس",30.13,-2.17,"south","south",0],
  ["53","عين صالح",27.19,2.48,"south","south",0],["54","عين قزام",19.57,5.77,"south","south",0],
  ["55","تقرت",33.10,6.06,"south","south",0],["56","جانت",24.55,9.48,"south","south",0],
  ["57","المغير",33.95,5.92,"south","south",0],["58","المنيعة",30.58,2.88,"south","south",0],
  ["59","أفلو",34.11,2.10,"rock","south",0],["60","بريكة",35.39,5.37,"rock","east",0],
  ["61","القنطرة",35.22,5.71,"south","east",0],["62","بئر العاتر",34.74,8.06,"south","east",0],
  ["63","العريشة",34.22,-1.26,"rock","west",0],["64","قصر الشلالة",35.21,2.32,"rock","center",0],
  ["65","عين وسارة",35.45,2.91,"rock","center",0],["66","مسعد",34.16,3.50,"rock","south",0],
  ["67","قصر البخاري",35.89,2.75,"rock","center",0],["68","بوسعادة",35.21,4.18,"rock","south",0],
  ["69","الأبيض سيدي الشيخ",32.89,0.55,"south","south",0]
];

const DIALECT = {east:"دارجة الشرق",center:"دارجة الوسط",west:"دارجة الغرب",kabyle:"قبائلية",south:"دارجة الجنوب"};
const RAWATIB = {"الفجر":"ركعتا الفجر","الظهر":"4 قبل و2 بعد","المغرب":"ركعتان بعد المغرب","العشاء":"ركعتان بعد العشاء"};
const $ = id => document.getElementById(id);
const kv = (k,v) => { try { return v===undefined ? localStorage.getItem(k) : localStorage.setItem(k,v); } catch { return null; } };

let city = kv("dz_city") || "سكيكدة";
let cmpCity = kv("dz_cmp") || "الجزائر";
let simMode = "auto";
let data = {
  current:{temperature_2m:15,apparent_temperature:14,relative_humidity_2m:68,wind_speed_10m:16,weather_code:2,precipitation:0,time:new Date().toISOString().slice(0,13)+":00"},
  hourly:{time:Array.from({length:8},(_,i)=>new Date(Date.now()+i*3600e3).toISOString().slice(0,16)),temperature_2m:[15,14,14,13,12,12,11,11],weather_code:[2,2,3,61,61,3,2,1]},
  daily:{time:Array.from({length:7},(_,i)=>new Date(Date.now()+i*86400e3).toISOString().slice(0,10)),weather_code:[2,61,3,1,0,2,3],temperature_2m_max:[17,15,17,18,19,18,17],temperature_2m_min:[10,11,9,8,9,10,11],sunrise:[new Date().toISOString().slice(0,11)+"07:45"],sunset:[new Date().toISOString().slice(0,11)+"17:35"]}
};
let pool = [], msgIdx = 0, elapsedMs = 0;

function applyTerrainPalette(terrain, isNight){
  const r = document.body.style;
  if(terrain === "south"){
    r.setProperty("--bg1", isNight ? "#3a2410" : "#c88a3e");
    r.setProperty("--bg2", isNight ? "#6e461d" : "#f2c36b");
    r.setProperty("--bg3", isNight ? "#1c1209" : "#e8b36b");
  } else if(terrain === "rock"){
    r.setProperty("--bg1", isNight ? "#1d2b36" : "#4b6b7a");
    r.setProperty("--bg2", isNight ? "#354d5e" : "#89aab8");
    r.setProperty("--bg3", isNight ? "#101820" : "#c7d6dc");
  } else {
    r.setProperty("--bg1", isNight ? "#0b313a" : "#0b6e73");
    r.setProperty("--bg2", isNight ? "#165764" : "#38a3a5");
    r.setProperty("--bg3", isNight ? "#071c22" : "#9bd8d4");
  }
}

function rainGrade(code, precip){
  if(simMode === "snow") return {type:"snow", level:2, label:"ثلوج (تجربة)"};
  if(simMode === "rain1") return {type:"rain", level:1, label:"رذاذ (تجربة)"};
  if(simMode === "rain2") return {type:"rain", level:2, label:"مطر متوسط (تجربة)"};
  if(simMode === "rain3") return {type:"rain", level:3, label:"عاصفة وريح (تجربة)"};

  if((code>=71&&code<=77)||code===85||code===86) return {type:"snow", level:2, label:"ثلوج"};
  if(code>=95) return {type:"rain", level:3, label:"عاصفة مطرية"};
  if(code===65||code===82||precip>=7) return {type:"rain", level:3, label:"مطر غزير"};
  if(code===63||code===81||precip>=2.5) return {type:"rain", level:2, label:"مطر متوسط"};
  if(code>=51||precip>0) return {type:"rain", level:1, label:"رذاذ / خفيف"};
  return {type:"dry", level:0, label:"سماء هادئة"};
}

function seaEstimate(windKmh){
  const wave = Math.max(0.2, +(Math.pow(windKmh/12, 1.55) * 0.45).toFixed(1));
  if(windKmh < 12) return {wave, state:"بحر مراية وهادئ", note:"مناسب للصيد والنزهة"};
  if(windKmh < 24) return {wave, state:"قليل الهيجان", note:"رد بالك في القوارب الصغيرة"};
  if(windKmh < 38) return {wave, state:"مضطرب نسبياً", note:"الموج يطلع والسباحة خطرة"};
  return {wave, state:"هائج وخطير", note:"تجنب البحر تماماً"};
}

/* =========================================================
   محرك فيزياء المطر والثلج والتصادم مع الإطارات (Canvas 2D)
   ========================================================= */
const canvas = $("weatherCanvas");
const ctx = canvas.getContext("2d");
let drops = [];
let splashes = [];
let cardPhysics = new WeakMap();
let fxState = {type:"dry", level:0, wind:16};
let lastModeKey = "";

function resizeCanvas(){
  const dpr = Math.min(window.devicePixelRatio || 1, 2);
  canvas.width = Math.floor(innerWidth * dpr);
  canvas.height = Math.floor(innerHeight * dpr);
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
}
addEventListener("resize", resizeCanvas);
resizeCanvas();

function getCardState(el){
  let st = cardPhysics.get(el);
  if(!st){
    const bins = 28;
    // بذور عشوائية لتراكم طبيعي مختلف لكل بطاقة
    const bumps = Array.from({length:bins}, (_,i)=>0.55 + Math.random()*0.65);
    st = {
      water: 0,           // نسبة امتلاء الماء 0..1
      waveEnergy: 0,      // اهتزاز السطح عند الارتطام
      snowBins: new Array(bins).fill(0),
      bumps,
      icicles: Array.from({length:6}, ()=>({pos:0.12+Math.random()*0.76, len:0}))
    };
    cardPhysics.set(el, st);
  }
  return st;
}

function getVisibleCards(){
  const out = [];
  document.querySelectorAll(".g").forEach(el=>{
    const r = el.getBoundingClientRect();
    if(r.width > 40 && r.height > 20 && r.bottom > 0 && r.top < innerHeight){
      out.push({el, r, st:getCardState(el)});
    }
  });
  return out;
}

function spawnSplash(x, y, windVx, count){
  for(let i=0; i<count; i++){
    if(splashes.length > 180) splashes.shift();
    const angle = -Math.PI * (0.15 + Math.random() * 0.7);
    const spd = 1.6 + Math.random() * 3.0;
    splashes.push({
      x, y,
      vx: Math.cos(angle) * spd + windVx * 0.18,
      vy: Math.sin(angle) * spd,
      r: 1.0 + Math.random() * 1.4,
      life: 1.0
    });
  }
}

function syncDrops(){
  const target = fxState.type==="rain" ? [0, 38, 92, 155][fxState.level] : fxState.type==="snow" ? 68 : 0;
  while(drops.length < target){
    drops.push({
      x: Math.random() * innerWidth,
      y: Math.random() * innerHeight,
      len: fxState.level===3 ? 22+Math.random()*14 : fxState.level===2 ? 14+Math.random()*9 : 9+Math.random()*5,
      spd: fxState.level===3 ? 16+Math.random()*8 : fxState.level===2 ? 10+Math.random()*5 : 6+Math.random()*3,
      r: 1.5 + Math.random()*2.6,
      phase: Math.random()*Math.PI*2
    });
  }
  if(drops.length > target) drops.length = target;
}

function drawRainInCard(r, st, t){
  if(st.water <= 0.005) return;
  const maxDepth = Math.min(r.height * 0.42, 62);
  const fillH = st.water * maxDepth;
  const topY = r.bottom - fillH;

  ctx.save();
  ctx.beginPath();
  ctx.roundRect(r.left, r.top, r.width, r.height, 26);
  ctx.clip();

  // رسم سطح الماء المتموج داخل الإطار
  ctx.beginPath();
  ctx.moveTo(r.left, r.bottom);
  const amp = 1.6 + st.waveEnergy * 5.0;
  const step = 10;
  for(let x = r.left; x <= r.right + step; x += step){
    const rel = (x - r.left) / 26;
    const wave = Math.sin(rel + t * 0.0055) * amp + Math.sin(rel * 1.9 - t * 0.004) * (amp * 0.45);
    ctx.lineTo(x, topY + wave);
  }
  ctx.lineTo(r.right, r.bottom);
  ctx.closePath();

  const grad = ctx.createLinearGradient(0, topY, 0, r.bottom);
  grad.addColorStop(0, "rgba(145, 224, 250, 0.14)");
  grad.addColorStop(0.55, "rgba(130, 218, 248, 0.20)");
  grad.addColorStop(1, "rgba(110, 200, 235, 0.28)");
  ctx.fillStyle = grad;
  ctx.fill();

  // خط لمعان سطح الماء مطابق لشفافية ولون القطرات
  ctx.beginPath();
  for(let x = r.left; x <= r.right + step; x += step){
    const rel = (x - r.left) / 26;
    const wave = Math.sin(rel + t * 0.0055) * amp + Math.sin(rel * 1.9 - t * 0.004) * (amp * 0.45);
    if(x === r.left) ctx.moveTo(x, topY + wave);
    else ctx.lineTo(x, topY + wave);
  }
  ctx.strokeStyle = "rgba(165, 228, 248, 0.42)";
  ctx.lineWidth = 1.3;
  ctx.stroke();

  ctx.restore();
}

function drawSnowOnCard(r, st){
  const bins = st.snowBins;
  const maxVal = Math.max(...bins);
  if(maxVal < 0.3) return;
  const pad = 16;
  const usableW = Math.max(20, r.width - pad * 2);
  const dx = usableW / (bins.length - 1);

  ctx.save();
  ctx.beginPath();
  ctx.moveTo(r.left + pad - 6, r.top + 3);
  for(let i = 0; i < bins.length; i++){
    const px = r.left + pad + i * dx;
    const h = bins[i];
    const py = r.top + 1 - h;
    if(i === 0) ctx.lineTo(px, py);
    else {
      const prevX = r.left + pad + (i - 1) * dx;
      const prevY = r.top + 1 - bins[i - 1];
      ctx.quadraticCurveTo((prevX + px) / 2, (prevY + py) / 2 - 1, px, py);
    }
  }
  // انسياب الثلج حول الحافة العلوية للبطاقة بشكل عشوائي
  ctx.lineTo(r.right - pad + 6, r.top + 3);
  ctx.quadraticCurveTo(r.right - pad, r.top + 7 + maxVal * 0.25, r.right - pad - 18, r.top + 5);
  for(let i = bins.length - 2; i >= 1; i -= 3){
    const px = r.left + pad + i * dx;
    const drip = Math.min(7, bins[i] * 0.38);
    ctx.quadraticCurveTo(px, r.top + 3 + drip, px - dx * 1.5, r.top + 3);
  }
  ctx.closePath();

  const sGrad = ctx.createLinearGradient(0, r.top - maxVal, 0, r.top + 8);
  sGrad.addColorStop(0, "rgba(255, 255, 255, 0.98)");
  sGrad.addColorStop(0.65, "rgba(232, 246, 255, 0.92)");
  sGrad.addColorStop(1, "rgba(195, 228, 248, 0.72)");
  ctx.fillStyle = sGrad;
  ctx.shadowColor = "rgba(155, 210, 240, 0.55)";
  ctx.shadowBlur = 7;
  ctx.fill();
  ctx.shadowBlur = 0;

  // ندف متدلية خفيفة من حواف الثلج
  ctx.fillStyle = "rgba(235, 249, 255, 0.85)";
  for(const ic of st.icicles){
    const idx = Math.min(bins.length - 1, Math.floor(ic.pos * bins.length));
    const targetLen = bins[idx] > 4 ? Math.min(9, (bins[idx] - 3) * 0.7) : 0;
    ic.len += (targetLen - ic.len) * 0.03;
    if(ic.len > 1.2){
      const ix = r.left + pad + ic.pos * usableW;
      ctx.beginPath();
      ctx.moveTo(ix - 2.2, r.top + 3);
      ctx.lineTo(ix + 2.2, r.top + 3);
      ctx.lineTo(ix, r.top + 3 + ic.len);
      ctx.closePath();
      ctx.fill();
    }
  }
  ctx.restore();
}

function stepFx(t){
  ctx.clearRect(0, 0, innerWidth, innerHeight);
  const cards = getVisibleCards();
  const modeKey = fxState.type + "_" + fxState.level;
  if(modeKey !== lastModeKey){
    lastModeKey = modeKey;
    // عند تبديل الوضع نعيد ضبط التراكم تدريجياً
  }

  const effWind = simMode==="rain3" ? 40 : fxState.wind;
  const windVx = (effWind / 38) * (fxState.level === 3 ? 8.2 : fxState.level === 2 ? 4.4 : 1.9);

  // تحديث امتلاء الماء / ذوبان الثلج داخل البطاقات
  const targetWater = fxState.type==="rain" ? [0, 0.25, 0.55, 0.88][fxState.level] : 0;
  for(const {st} of cards){
    if(fxState.type === "rain"){
      // يتناقص قليلاً حتى يملأه الارتطام الحقيقي + الحد الأدنى للشدة
      st.water += (targetWater - st.water) * 0.0028;
      st.waveEnergy *= 0.94;
      for(let i=0;i<st.snowBins.length;i++) st.snowBins[i] = Math.max(0, st.snowBins[i] - 0.12);
    } else if(fxState.type === "snow"){
      st.water = Math.max(0, st.water - 0.008);
      st.waveEnergy *= 0.9;
    } else {
      st.water = Math.max(0, st.water - 0.01);
      st.waveEnergy *= 0.9;
      for(let i=0;i<st.snowBins.length;i++) st.snowBins[i] = Math.max(0, st.snowBins[i] - 0.08);
    }
  }

  // رسم الماء المتجمع داخل كل بطاقة
  for(const {r, st} of cards) drawRainInCard(r, st, t);

  // حركة القطرات وتصادمها مع الإطارات
  if(fxState.type === "rain" && fxState.level > 0){
    ctx.strokeStyle = fxState.level===3 ? "rgba(130,218,248,.34)" : fxState.level===2 ? "rgba(145,224,250,.24)" : "rgba(165,228,248,.16)";
    ctx.lineWidth = fxState.level===3 ? 1.85 : 1.25;
    for(const d of drops){
      const nextX = d.x + windVx;
      const nextY = d.y + d.spd;

      let hit = false;
      for(const {r, st} of cards){
        // ارتطام بالحافة العلوية للبطاقة
        if(d.y <= r.top + 3 && nextY >= r.top && nextX >= r.left + 8 && nextX <= r.right - 8){
          spawnSplash(nextX, r.top, windVx, fxState.level===3 ? 4 : fxState.level===2 ? 3 : 2);
          st.water = Math.min(0.95, st.water + 0.0022 * fxState.level);
          st.waveEnergy = Math.min(1, st.waveEnergy + 0.16 * fxState.level);
          hit = true;
          break;
        }
      }
      // ارتطام المطر بالشريط السفلي (لابار السفلية اللي فيها 4 خيارات)
      if(!hit){
        const navEl = document.querySelector("nav");
        if(navEl){
          const nr = navEl.getBoundingClientRect();
          if(d.y <= nr.top + 3 && nextY >= nr.top && nextX >= nr.left && nextX <= nr.right){
            spawnSplash(nextX, nr.top, windVx, fxState.level===3 ? 4 : fxState.level===2 ? 3 : 2);
            hit = true;
          }
        }
      }

      if(hit){
        d.y = -18 - Math.random()*30;
        d.x = windVx >= 0 ? Math.random()*(innerWidth+160)-160 : Math.random()*(innerWidth+160);
        continue;
      }

      ctx.beginPath();
      ctx.moveTo(d.x, d.y);
      ctx.lineTo(d.x + windVx * 1.4, d.y + d.len);
      ctx.stroke();

      d.x = nextX; d.y = nextY;
      if(d.y > innerHeight || d.x > innerWidth + 50 || d.x < -50){
        d.y = -20;
        d.x = windVx >= 0 ? Math.random()*(innerWidth+160)-160 : Math.random()*(innerWidth+160);
      }
    }
  } else if(fxState.type === "snow"){
    ctx.fillStyle = "rgba(255,255,255,.90)";
    for(const d of drops){
      const nextX = d.x + windVx * 0.35 + Math.sin(d.y * 0.03 + d.phase) * 0.7;
      const nextY = d.y + 1.4 + d.r * 0.35;
      let settled = false;

      for(const {r, st} of cards){
        const pad = 16;
        if(d.y <= r.top + 3 && nextY >= r.top && nextX >= r.left + pad && nextX <= r.right - pad){
          const norm = (nextX - (r.left + pad)) / Math.max(1, (r.width - pad * 2));
          const idx = Math.max(0, Math.min(st.snowBins.length - 1, Math.floor(norm * st.snowBins.length)));
          const add = (0.35 + Math.random() * 0.4) * st.bumps[idx];
          st.snowBins[idx] = Math.min(18, st.snowBins[idx] + add);
          if(idx > 0) st.snowBins[idx - 1] = Math.min(17, st.snowBins[idx - 1] + add * 0.55);
          if(idx < st.snowBins.length - 1) st.snowBins[idx + 1] = Math.min(17, st.snowBins[idx + 1] + add * 0.55);
          settled = true;
          break;
        }
      }

      if(settled){
        d.y = -12 - Math.random()*25;
        d.x = Math.random() * innerWidth;
        continue;
      }

      ctx.beginPath();
      ctx.arc(d.x, d.y, d.r, 0, Math.PI * 2);
      ctx.fill();

      d.x = nextX; d.y = nextY;
      if(d.y > innerHeight){ d.y = -10; d.x = Math.random()*innerWidth; }
    }
  }

  // رسم تشتت القطرات (Splashes) عند الارتطام
  for(let i = splashes.length - 1; i >= 0; i--){
    const sp = splashes[i];
    ctx.fillStyle = `rgba(140, 222, 248, ${sp.life * 0.36})`;
    ctx.beginPath();
    ctx.arc(sp.x, sp.y, sp.r, 0, Math.PI * 2);
    ctx.fill();
    sp.x += sp.vx;
    sp.y += sp.vy;
    sp.vy += 0.24; // جاذبية
    sp.life -= 0.055;
    if(sp.life <= 0) splashes.splice(i, 1);
  }

  // رسم الثلج المتراكم فوق الإطارات
  for(const {r, st} of cards) drawSnowOnCard(r, st);

  requestAnimationFrame(stepFx);
}
requestAnimationFrame(stepFx);

const UNIQUE_BANK = [
  ["دارجة","😄","في {city} اليوم، حتى السحابة راهي دايرة رايها والقهوة هي الحل."],
  ["دارجة","☕","كاس أتاي ولا قهوة كحلة في {city} ترد الروح قبل الخدمة."],
  ["دارجة","🥖","كسرة سخونة وزيت زيتون مع {temp}° في {city} ما يتعوضوش."],
  ["دارجة","🛋️","الجو في {city} يطلب قعدة رايقة بعيد على الزحمة."],
  ["دارجة","👟","المشي نص ساعة في {city} يبدّل المورال خير من التمرمد."],
  ["طريق","🚗","رد بالك من الفرانات المفاجئة في {city} خاصة في الدورات."],
  ["طريق","🌫️","إذا طاح الضباب في {city}، نقص الفيتاس وخلّي المسافة."],
  ["طريق","🛞","راقب ضغط العجلات في {city} مع فرق الحرارة."],
  ["صحة","💧","الما هو الأول في {city}، حتى كي ما تحسش بالعطش."],
  ["صحة","🍋","ليمون دافي ولا تيزانة خفيفة تنفع الحلق في {city}."],
  ["دار","🪟","فتح الطيقان 5 دقايق في {city} يبدّل الهوا بلا ما يضيع الدفا."],
  ["بحر","🌊","البحر في {city} عندو مزاجو، شوف الريح قبل ما تقرّب."],
  ["غبار","🏜️","إذا حسّيت بثقل في الهوا في {city}، كمامة خفيفة تنفعك."],
  ["تصوير","📸","الضو في {city} راهو شباب، وقت مليح للقطات طبيعية."],
  ["فصل","🧥","الطبقات الخفيفة في {city} تنقذك كي يبدّل الجو فجأة."],
  ["ورد","📖","آية ولا زوج من القرآن في {city} تفتح النهار وتهدّي البال."],
  ["تذكير","🕌","كي يأذن في {city}، ما تأخرش الصلاة والراتبة تزيدها بركة."],
  ["بركة","✨","نيّة مليحة ودعاء خفيف في {city} يخلّو المشوار أخف."],
  ["ليل","🌙","سهرة هادية في {city} وخفّف الضو قبل الرقاد."],
  ["فلاحة","🌾","الأرض في {city} تستنى متابعة ذكية مع كل تبدّل في الجو."]
];

const UNIQUE_VARIANTS = [
  "بصحتك نهارك.", "رد بالك في الطريق.", "الله يبارك.", "على بركة الله.",
  "خليها في بالك.", "دير حسابك.", "رافقك السلامة.", "نهارك زين."
];

function buildMessages(g, c, grade, now){
  const [,name,,, ,dKey] = g;
  const temp = Math.round(c.temperature_2m);
  const wind = Math.round(c.wind_speed_10m);
  const h = now.getHours();
  const msgs = [];
  const noon = 12 - g[3]/15, minNow = h*60 + now.getMinutes();
  const hit = [["الفجر",(noon-6.8)*60],["الظهر",noon*60],["العصر",(noon+3.2)*60],["المغرب",(noon+5.6)*60],["العشاء",(noon+7.1)*60]].find(([,m])=>Math.abs(minNow-m)<=35);
  if(hit) msgs.unshift({kind:"تذكير • صلاة", ico:"🕌", text:`ما تنساش ${hit[0]} في ${name} (${RAWATIB[hit[0]]||""}).`});
  msgs.push({kind:"ورد • يومي", ico:"📖", text:h>=19?"قبل النوم: آية الكرسي وخاتمة البقرة.":"ورد خفيف من القرآن يعطي سكينة لنهارك."});

  // توليد 160 رسالة فريدة بالدمج المنطقي (بدون تكرار ترقيم)
  for(let i=0; i<UNIQUE_BANK.length; i++){
    const [k, ico, tpl] = UNIQUE_BANK[i];
    const base = tpl.replace("{city}", name).replace("{temp}", temp);
    for(let j=0; j<8; j++){
      const tail = UNIQUE_VARIANTS[(i + j) % UNIQUE_VARIANTS.length];
      msgs.push({kind:`${k} • ${DIALECT[dKey]}`, ico, text:`${base} ${tail}`});
    }
  }
  return msgs;
}

function _unused_old_buildMessages(g, c, grade, now){
  const [,name,,, ,dKey] = g;
  const temp = Math.round(c.temperature_2m);
  const wind = Math.round(c.wind_speed_10m);
  const h = now.getHours();
  const dText = {
    east:`في ${name} ${temp}°، ${grade.type==="rain"?"المطر يرتطم بالإطارات ويتجمع":"الجو رايق"}.`,
    center:`${name}: ${temp}°، ${wind>=25?"الريح تميل المطر بزاوية واضحة":"هواء مقبول"}.`,
    west:`واش راهي في ${name}، ${temp}° و${grade.type==="snow"?"الثلج يتراكم على الحواف":"الأمور سلكة"}.`,
    kabyle:`Azul di ${name} (${temp}°)، ${grade.type==="rain"?"aman iṣebben":"yeṣfa lḥal"}.`,
    south:`في ${name} ${temp}°، الواحات والهواء نقي — الماء أولاً.`
  }[dKey] || `${name}: ${temp}°`;

  const msgs = [{kind:"دارجة • "+DIALECT[dKey], ico:"💧", text:dText}];
  const noon = 12 - g[3]/15, minNow = h*60 + now.getMinutes();
  const hit = [["الفجر",(noon-6.8)*60],["الظهر",noon*60],["العصر",(noon+3.2)*60],["المغرب",(noon+5.6)*60],["العشاء",(noon+7.1)*60]].find(([,m])=>Math.abs(minNow-m)<=35);
  if(hit) msgs.unshift({kind:"تذكير • صلاة", ico:"🕌", text:`ما تنساش ${hit[0]} في ${name} (${RAWATIB[hit[0]]||""}).`});
  msgs.push({kind:"ورد • يومي", ico:"📖", text:h>=19?"قبل النوم: آية الكرسي وخاتمة البقرة.":"ورد خفيف من القرآن يعطي سكينة لنهارك."});
  const extraTemplates = [
    ["دارجة • "+DIALECT[dKey], "😄", `في ${name} اليوم، حتى السحابة راهي دايرة رايها والقهوة هي الحل.`],
    ["دارجة • "+DIALECT[dKey], "☕", `يا خويا في ${name}، كاس أتاي ولا قهوة كحلة ترد الروح قبل الخدمة.`],
    ["طريق • ذكاء", "🚗", `في ${name}، رد بالك من الفرانات المفاجئة خاصة في الدورات.`],
    ["صحة • ترطيب", "💧", `الما هو الأول في ${name}، حتى كي ما تحسش بالعطش.`],
    ["تهوية • دار", "🪟", `فتح الطيقان 5 دقايق في ${name} يبدّل الهوا بلا ما يضيع الدفا.`],
    ["بحر • موج", "🌊", `البحر في ${name} عندو مزاجو اليوم، شوف الريح قبل ما تقرّب.`],
    ["غبار • هواء", "🏜️", `إذا حسّيت بثقل في الهوا في ${name}، كمامة خفيفة تنفعك.`],
    ["تصوير • ضوء", "📸", `الضو في ${name} راهو شباب، وقت مليح للقطات طبيعية.`],
    ["فصل • لبسة", "🧥", `ما تنساش الطبقات الخفيفة في ${name}، الجو يبدّل بلا سابق إنذار.`],
    ["ورد • سكينة", "📖", `آية ولا زوج من القرآن في ${name} تفتح النهار وتهدّي البال.`],
    ["تذكير • صلاة", "🕌", `كي يأذن في ${name}، ما تأخرش الصلاة والراتبة تزيدها بركة.`],
    ["بركة • نهار", "✨", `نيّة مليحة ودعاء خفيف في ${name} يخلّو المشوار أخف.`],
    ["سياقة • أمان", "🛡️", `خلي مسافة أمان زيادة في ${name}، العجلة ما فيها خير.`],
    ["راحة • ليل", "🌙", `سهرة هادية في ${name} وخفّف الضو قبل الرقاد.`],
    ["فلاحة • أرض", "🌾", `الأرض في ${name} تستنى متابعة ذكية مع كل تبدّل في الجو.`]
  ];
  for(let i=0;i<165;i++){
    const [k,ico,tpl] = extraTemplates[i % extraTemplates.length];
    const variant = [
      "بصحتك.", "رد بالك.", "الله يبارك.", "على بركة الله.", "خليها في بالك."
    ][i % 5];
    msgs.push({kind:k, ico, text:`${tpl} (${temp}° · ${variant})`});
  }
  return msgs;
}

function renderScene(g, grade, isNight){
  const terrain = g[4];
  const g1 = terrain==="south" ? (isNight?"#4a2f14":"#d69a4a") : terrain==="rock" ? (isNight?"#223542":"#577b8c") : (isNight?"#0d3b44":"#0f7c82");
  const g2 = terrain==="south" ? (isNight?"#7c5124":"#f6cc79") : terrain==="rock" ? (isNight?"#3e5c70":"#9ebdc9") : (isNight?"#1d6875":"#5ec2be");
  let ground = terrain==="south"
    ? `<path d="M0 175Q130 122 260 172T400 152V260H0Z" fill="#d89b48"/><g class="sway"><path d="M65 176Q72 136 68 108" stroke="#7a4c1d" stroke-width="6" fill="none"/><path d="M68 108Q40 96 28 114M68 108Q96 94 110 112" stroke="#2f7d4a" stroke-width="4" fill="none"/></g>`
    : terrain==="rock"
    ? `<polygon points="0,260 95,104 190,260" fill="#637e8a"/><polygon points="150,260 270,72 400,260" fill="#435c69"/>`
    : `<path d="M0 165Q100 120 215 165T400 158V260H0Z" fill="#257a5b"/><path d="M190 168H400V260H190Z" fill="#1794b8"/>`;
  $("scene").innerHTML = `<defs><linearGradient id="sg" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="${g1}"/><stop offset="100%" stop-color="${g2}"/></linearGradient></defs><rect width="400" height="260" fill="url(#sg)"/><circle cx="332" cy="48" r="22" fill="${isNight?'#eef4ff':'#c8ff08'}" opacity=".88"/>${ground}`;
}

function showMsg(){
  if(!pool.length) return;
  const m = pool[msgIdx % pool.length];
  $("msgKind").textContent = m.kind; $("msgIco").textContent = m.ico; $("say").textContent = m.text;
}

function paint(){
  const g = GEO.find(e=>e[1]===city) || GEO[20];
  const c = data.current, dy = data.daily, hr = data.hourly;
  const now = new Date();
  const isNight = now.getHours()<6 || now.getHours()>=19;
  const t = Math.round(c.temperature_2m);
  const hum = Math.round(c.relative_humidity_2m);
  const wind = simMode==="rain3" ? 40 : Math.round(c.wind_speed_10m);
  const grade = rainGrade(c.weather_code, c.precipitation||0);

  applyTerrainPalette(g[4], isNight);
  fxState = {type:grade.type, level:grade.level, wind};
  syncDrops();
  $("fxPill").textContent = grade.label;
  renderScene(g, grade, isNight);

  $("temp").textContent = t+"°";
  $("label").textContent = `${grade.type==="snow"?"❄️":grade.type==="rain"?"🌧️":"⛅"} ${grade.label} · ${g[1]}`;
  $("hl").textContent = `العليا ${Math.round(dy.temperature_2m_max[0])}° · الدنيا ${Math.round(dy.temperature_2m_min[0])}°`;
  $("regionPill").textContent = DIALECT[g[5]];
  $("sunState").textContent = "🌅 الغروب " + (dy.sunset[0]||"").slice(11,16);

  $("feel").textContent = Math.round(c.apparent_temperature)+"°";
  $("hum").textContent = hum+"%";
  $("wind").textContent = wind+" كم/س";

  checkSuddenJump(hr);
  applyPrefVisibility(g[6]);
  const sea = seaEstimate(wind);
  $("seaWave").textContent = g[6] ? sea.wave + "m" : "—";
  $("seaState").textContent = g[6] ? sea.state : "ولاية داخلية / صحراوية";
  $("seaNote").textContent = g[6] ? sea.note : "مؤشر البحر للولايات الساحلية";
  $("wr").textContent = grade.type==="rain"?"معطف مطري + مظلة":grade.type==="snow"?"كابوت شتوي + قفازات":"لباس مريح للنهار";

  pool = buildMessages(g, {temperature_2m:t,wind_speed_10m:wind,relative_humidity_2m:hum,weather_code:c.weather_code}, grade, now);
  showMsg();

  $("hours").innerHTML = hr.time.slice(0,8).map((tm,i)=>{
    const gr = rainGrade(hr.weather_code[i], 0);
    return `<div>${i?tm.slice(11,16):"الآن"}<span>${gr.type==="snow"?"❄️":gr.type==="rain"?"🌧️":"⛅"}</span>${Math.round(hr.temperature_2m[i])}°</div>`;
  }).join("");

  const loMin = Math.min(...dy.temperature_2m_min), span = Math.max(1,Math.max(...dy.temperature_2m_max)-loMin);
  $("days").innerHTML = dy.time.map((d,i)=>{
    const gr = rainGrade(dy.weather_code[i], 0);
    return `<div class="day"><b>${i?"يوم "+(i+1):"اليوم"}</b><span>${gr.type==="snow"?"❄️":gr.type==="rain"?"🌧️":"⛅"}</span><span>${Math.round(dy.temperature_2m_min[i])}°</span><i><u style="right:${(dy.temperature_2m_min[i]-loMin)/span*100}%;left:${100-(dy.temperature_2m_max[i]-loMin)/span*100}%"></u></i><span>${Math.round(dy.temperature_2m_max[i])}°</span></div>`;
  }).join("");

  const cards = [
    ["👕","غسيل القش",grade.type==="dry"&&hum<78?"مناسب":"أجّله",grade.type==="dry"&&hum<78?"#4ade80":"#f87171"],
    ["🚗","غسل السيارة",grade.type==="dry"?"مليح":"ماشي وقتو",grade.type==="dry"?"#4ade80":"#f87171"],
    ["🌿","خرجة",grade.type!=="rain"?"رايقة":"ثقيلة",grade.type!=="rain"?"#c8ff08":"#ffb547"],
    ["🌾","فلاحة",grade.type==="rain"?"خير وبركة":"متابعة",grade.type==="rain"?"#4fc3f7":"#c8ff08"]
  ];
  $("idx").innerHTML = `<div class="tiles">${cards.map(([e,n,q,col])=>`<div class="g tl" style="--k:${col}"><span>${e}</span><small>${n}</small><b>${q}</b></div>`).join("")}</div>`;

  $("c1").textContent = "🌾 حالة التفاعل: " + grade.label;
  $("c2").textContent = "ⵣ التقويم الأمازيغي: " + (now.getFullYear()+950);
  $("c3").textContent = `🌅 الشروق ${(dy.sunrise[0]||"").slice(11,16)} · الغروب ${(dy.sunset[0]||"").slice(11,16)}`;

  // ذاكرة البارح مقابل اليوم (تقدير من فرق اليوم/الأسبوع أو الكاش)
  const prevKey = "dz_prev_" + g[1];
  const prevT = kv(prevKey);
  const delta = prevT !== null ? (t - (+prevT)) : -2;
  kv(prevKey, String(t));
  $("yesterdayDelta").textContent = delta === 0
    ? "📊 كيف كيف مع البارح تقريباً"
    : delta > 0 ? `📊 أدفأ بـ ${delta}° من البارح` : `📊 أبرد بـ ${Math.abs(delta)}° من البارح`;

  // ماكلة الجو
  if(grade.type==="rain" || t<=12){
    $("foodMood").textContent = "شربة فريك / لوبيا / تيزانة";
    $("foodNote").textContent = "سخونة ترد الروح مع البرد";
  } else if(t>=33){
    $("foodMood").textContent = "دلاع بارد / لبن / سلاطة";
    $("foodNote").textContent = "ترطيب خفيف مع الحمان";
  } else {
    $("foodMood").textContent = "كسكس أو أطباق متوازنة";
    $("foodNote").textContent = "الجو مساعد لكل الأذواق";
  }

  // الطوموبيل والباربريز
  if(grade.type==="rain"){
    $("carCare").textContent = "مساحات + تهوية زجاج";
    $("carNote").textContent = "تفادي الضباب الداخلي";
  } else if(wind>=25 && hum<45){
    $("carCare").textContent = "أجّل الغسيل (غبار)";
    $("carNote").textContent = "الريح تطلع الغبرة بالخف";
  } else {
    $("carCare").textContent = "زجاج مقبول للسياقة";
    $("carNote").textContent = "تفقّد المساحات والماء";
  }

  // أحسن نافذة نشاط
  const nowH = now.getHours();
  if(nowH < 11){
    $("bestWindow").textContent = "09:00 – 11:00";
    $("windowNote").textContent = "إضاءة مريحة قبل الذروة";
  } else if(nowH < 17){
    $("bestWindow").textContent = "16:00 – 17:15";
    $("windowNote").textContent = "إضاءة ذهبية قبل الغروب";
  } else {
    $("bestWindow").textContent = "غدوة 09:30 – 11:30";
    $("windowNote").textContent = "الليل أنسب للراحة";
  }

  // اقتصاد الدار
  if(t<=13){
    $("homeEco").textContent = "تهوية قصيرة + غلق الستائر";
    $("ecoNote").textContent = "يحفظ حرارة الشوفاج";
  } else if(t>=32){
    $("homeEco").textContent = "غلق النوافذ وقت القايلة";
    $("ecoNote").textContent = "يخفف حمل التبريد";
  } else {
    $("homeEco").textContent = "تهوية طبيعية مفتوحة";
    $("ecoNote").textContent = "بلا استهلاك إضافي";
  }

  // ملخص المساء بعد 20:00
  const ev = $("eveningBrief");
  if(nowH >= 20){
    const nextMin = Math.round(dy.temperature_2m_min[1] ?? (t-2));
    ev.style.display = "block";
    ev.textContent = `🌙 ملخص الليل: غدوة الصغرى حول ${nextMin}° — حضّر الكابوت والبارابلوي من الليل.`;
  } else {
    ev.style.display = "none";
  }

  const cur = pool[msgIdx % pool.length] || {text:""};
  $("passportCard").innerHTML = `<div style="display:flex;justify-content:space-between;align-items:center"><div><small>بطاقة اليوم • ${DIALECT[g[5]]}</small><h3>${g[1]}</h3></div><div style="font-size:38px">${t}°</div></div><div class="passport-quote">${cur.text}</div>`;
  const g2 = GEO.find(e=>e[1]===cmpCity) || GEO[15];
  updateRoadRadar(g, t, c, g2, t-1, {wind_speed_10m:wind, weather_code:c.weather_code});
  $("cmpBox").innerHTML = `<div class="cmp-box"><b>${g[1]}</b><div style="font-size:24px">${t}°</div></div><div class="cmp-box"><b>${g2[1]}</b><div style="font-size:24px">${t-1}°</div></div>`;
}


let userPref = kv("dz_pref") || "all";

function checkSuddenJump(hr){
  if(!hr || !hr.weather_code || hr.weather_code.length < 4) return;
  const curRain = hr.weather_code[0] >= 51;
  const soonRain = hr.weather_code.slice(1,4).some(code => code >= 51);
  const el = $("jumpAlert");
  if(!curRain && soonRain){
    el.style.display = "block";
    el.textContent = "⚡ تنبيه تبدّل مفاجئ: احتمال دخول أمطار خلال الساعات الـ 3 القادمة.";
  } else {
    el.style.display = "none";
  }
}

function applyPrefVisibility(isCoastal){
  const seaCard = $("seaCard");
  if(userPref === "sea") seaCard.style.display = "flex";
  else if(userPref === "road" || userPref === "family") seaCard.style.display = isCoastal ? "flex" : "none";
  else seaCard.style.display = "flex";
}

function updateRoadRadar(g1, t1, c1, g2, t2, c2){
  const diff = t1 - t2;
  const wMax = Math.max(Math.round(c1.wind_speed_10m||0), Math.round(c2.wind_speed_10m||0));
  const rainAny = (c1.weather_code>=51) || (c2.weather_code>=51);
  const tempNote = diff===0 ? "الحرارة متقاربة" : Math.abs(diff)<=3 ? `فرق خفيف (${Math.abs(diff)}°)` : `فرق ملحوظ (${Math.abs(diff)}°) — حضّر لبسة مرنة`;
  const roadNote = rainAny ? "طريق مبللة في أحد المقطعين، خفّف السرعة." : wMax>=30 ? "رياح نشطة في الطريق، ثبّت المقود." : "المسار يبدو مستقراً إجمالياً.";
  $("roadRadar").innerHTML = `<b>🧭 رادار الطريق (${g1[1]} ⇄ ${g2[1]})</b><br>${tempNote} · ${roadNote}`;
}

function exportStoryPng(cityName, tempDeg, labelTxt, quoteTxt, dialectTxt){
  const sc = document.createElement("canvas");
  sc.width = 1080; sc.height = 1350;
  const sctx = sc.getContext("2d");
  const grad = sctx.createLinearGradient(0,0,1080,1350);
  grad.addColorStop(0,"#005e60"); grad.addColorStop(0.55,"#0b2f35"); grad.addColorStop(1,"#051214");
  sctx.fillStyle = grad; sctx.fillRect(0,0,1080,1350);

  sctx.strokeStyle = "rgba(200,255,8,0.55)"; sctx.lineWidth = 6;
  sctx.strokeRect(48,48,984,1254);

  sctx.fillStyle = "#c8ff08"; sctx.font = "bold 38px Alexandria, sans-serif"; sctx.textAlign = "right";
  sctx.fillText("DzWeather • كبسولة اليوم", 980, 140);

  sctx.fillStyle = "#ffffff"; sctx.font = "bold 76px Alexandria, sans-serif";
  sctx.fillText(`${cityName} — ${dialectTxt}`, 980, 260);

  sctx.font = "200 220px Alexandria, sans-serif";
  sctx.fillText(`${tempDeg}°`, 980, 520);

  sctx.fillStyle = "#bfe8ea"; sctx.font = "44px Alexandria, sans-serif";
  sctx.fillText(labelTxt, 980, 620);

  sctx.fillStyle = "rgba(255,255,255,0.14)";
  sctx.fillRect(96, 700, 888, 320);

  sctx.fillStyle = "#ffffff"; sctx.font = "42px Alexandria, sans-serif";
  const words = quoteTxt.split(" ");
  let line = "", y = 780;
  for(const word of words){
    const test = line ? line + " " + word : word;
    if(sctx.measureText(test).width > 810){ sctx.fillText(line, 940, y); line = word; y += 64; }
    else line = test;
  }
  if(line) sctx.fillText(line, 940, y);

  sctx.fillStyle = "#9bb8ba"; sctx.font = "32px Alexandria, sans-serif";
  sctx.fillText("الجزائر • Open-Meteo", 980, 1220);

  const a = document.createElement("a");
  a.download = `dzweather-${cityName}.png`;
  a.href = sc.toDataURL("image/png");
  a.click();
}

async function loadWeather(){
  const g = GEO.find(e=>e[1]===city) || GEO[20];
  kv("dz_city",city); paint();
  try{
    const r = await fetch(`https://api.open-meteo.com/v1/forecast?latitude=${g[2]}&longitude=${g[3]}&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,precipitation&hourly=temperature_2m,weather_code&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset&timezone=Africa%2FAlgiers&forecast_days=7`);
    if(!r.ok) throw 0;
    data = await r.json();
    $("gmsg").textContent = "محدّث من Open-Meteo";
    paint();
  }catch{
    $("gmsg").textContent = "معاينة محلية (تعذر الاتصال بـ Open-Meteo)";
  }
}

document.querySelectorAll("[data-sim]").forEach(btn=>{
  btn.onclick = () => {
    simMode = btn.dataset.sim;
    document.querySelectorAll("[data-sim]").forEach(b=>b.classList.toggle("active", b===btn));
    paint();
  };
});

$("city").innerHTML = GEO.map(g=>`<option value="${g[1]}" ${g[1]===city?"selected":""}>${g[0]} · ${g[1]}</option>`).join("");
$("cmpCity").innerHTML = GEO.map(g=>`<option value="${g[1]}" ${g[1]===cmpCity?"selected":""}>${g[0]} · ${g[1]}</option>`).join("");
$("city").onchange = e => { city = e.target.value; 
document.querySelectorAll("[data-pref]").forEach(btn=>{
  btn.classList.toggle("on", btn.dataset.pref === userPref);
  btn.onclick = () => {
    userPref = btn.dataset.pref;
    kv("dz_pref", userPref);
    document.querySelectorAll("[data-pref]").forEach(b=>b.classList.toggle("on", b===btn));
    paint();
  };
});
$("exportStoryBtn").onclick = () => {
  const g = GEO.find(e=>e[1]===city) || GEO[20];
  const t = Math.round(data.current.temperature_2m);
  const grade = rainGrade(data.current.weather_code, data.current.precipitation||0);
  const cur = pool[msgIdx % pool.length] || {text:""};
  exportStoryPng(g[1], t, grade.label, cur.text, DIALECT[g[5]]);
};
$("copyStoryBtn").onclick = async () => {
  const g = GEO.find(e=>e[1]===city) || GEO[20];
  const t = Math.round(data.current.temperature_2m);
  const cur = pool[msgIdx % pool.length] || {text:""};
  const txt = `${g[1]} (${t}°): ${cur.text}`;
  try { await navigator.clipboard.writeText(txt); $("gmsg").textContent = "تم نسخ كبسولة اليوم"; } catch {}
};

loadWeather(); };
$("cmpCity").onchange = e => { cmpCity = e.target.value; kv("dz_cmp",cmpCity); paint(); };
$("tip").onclick = () => { msgIdx++; elapsedMs = 0; showMsg(); };
$("theme").onclick = e => { const l = document.body.classList.toggle("light"); e.target.setAttribute("aria-pressed",String(l)); e.target.textContent = l?"🌙":"☀️"; };
let audioCtx, audioGain;
$("snd").onclick = e => {
  const on = e.target.getAttribute("aria-pressed") !== "true";
  e.target.setAttribute("aria-pressed", String(on));
  if(!audioCtx && on){
    audioCtx = new (window.AudioContext || window.webkitAudioContext)();
    const buf = audioCtx.createBuffer(1, audioCtx.sampleRate * 2, audioCtx.sampleRate);
    const ch = buf.getChannelData(0);
    for(let i=0;i<ch.length;i++) ch[i] = (Math.random()*2 - 1) * 0.18;
    const srcNode = audioCtx.createBufferSource();
    srcNode.buffer = buf; srcNode.loop = true;
    const filter = audioCtx.createBiquadFilter(); filter.type = "lowpass"; filter.frequency.value = 950;
    audioGain = audioCtx.createGain(); audioGain.gain.value = 0.12;
    srcNode.connect(filter).connect(audioGain).connect(audioCtx.destination);
    srcNode.start();
  } else if(audioGain){
    audioGain.gain.value = on ? 0.12 : 0;
  }
};
$("gps").onclick = () => {
  if(!navigator.geolocation){ $("gmsg").textContent="GPS غير متاح"; return; }
  navigator.geolocation.getCurrentPosition(({coords:c})=>{
    const near = GEO.reduce((a,b)=>Math.hypot(a[2]-c.latitude,a[3]-c.longitude)<Math.hypot(b[2]-c.latitude,b[3]-c.longitude)?a:b);
    city = near[1]; $("city").value = city; loadWeather();
  }, ()=>{$("gmsg").textContent="تعذر تحديد الموقع";});
};
$("nav").innerHTML = [["today","🏠","اليوم"],["week","📅","الأسبوع"],["guide","🧭","دليلي"],["passport","🪪","هويتي"]].map(([k,i,n])=>`<button data-k="${k}" aria-current="${document.body.dataset.tab===k}"><span>${i}</span>${n}</button>`).join("");
$("nav").onclick = e => { const b = e.target.closest("button"); if(!b) return; document.body.dataset.tab = b.dataset.k; $("nav").querySelectorAll("button").forEach(x=>x.setAttribute("aria-current",String(x===b))); };

setInterval(()=>{ elapsedMs+=250; if(elapsedMs>=20000){elapsedMs=0;msgIdx++;showMsg();} $("prog").style.width=(elapsedMs/20000*100)+"%"; $("timerTxt").textContent=Math.max(1,Math.ceil((20000-elapsedMs)/1000))+"ث"; },250);
loadWeather();
</script>
</body>
</html>
HTML_EOF

if [ -f app/build.gradle.kts ]; then
  sed -i 's/versionCode = [0-9]*/versionCode = 3/; s/versionName = "[^"]*"/versionName = "3.0"/' app/build.gradle.kts || true
fi

echo "✅ DzWeather 3.0 (v16) updated app/src/main/assets/index.html (demo bar removed)."
echo "Next: git add -A && git commit -m 'DzWeather 3.0 v16' && git push"
