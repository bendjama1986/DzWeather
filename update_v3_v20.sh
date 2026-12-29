#!/usr/bin/env bash
# DzWeather 3.0 (v20 Final) — Run inside the DzWeather repository root in GitHub Codespaces
set -euo pipefail

P="app/src/main/java/com/algeria/weather"
mkdir -p "app/src/main/assets" "$P"

cat << 'HTML_EOF' > app/src/main/assets/index.html
<!doctype html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<title>طقس الجزائر • DzWeather 3.0 (معاينة v20)</title>
<link href="https://fonts.googleapis.com/css2?family=Alexandria:wght@200;400;600;700&display=swap" rel="stylesheet">
<style>
:root{
  color-scheme:dark;
  --ink:#f8fafc;
  --mute:rgba(241,245,249,.78);
  --accent:#ffd166;
  --accent-ink:#1a1408;
  --bg-top:#1b3b6f;
  --bg-mid:#2e6f95;
  --bg-bot:#0f2038;
  --card:rgba(255,255,255,.14);
  --line:rgba(255,255,255,.26);
  --shine:rgba(255,255,255,.58);
  --bar-bg:rgba(15,26,46,.56);
}
body.light{
  color-scheme:light;
  --ink:#0f2436;
  --mute:rgba(15,36,54,.72);
  --accent:#d97706;
  --accent-ink:#ffffff;
  --card:rgba(255,255,255,.62);
  --line:rgba(255,255,255,.86);
  --shine:rgba(255,255,255,.98);
  --bar-bg:rgba(255,255,255,.72);
}
*{box-sizing:border-box;margin:0}
body{
  font-family:Alexandria,system-ui,sans-serif;
  background:
    radial-gradient(circle at 80% 8%, var(--bg-mid) 0%, transparent 54%),
    radial-gradient(circle at 15% 88%, rgba(255,209,102,.18), transparent 48%),
    linear-gradient(165deg, var(--bg-top) 0%, var(--bg-bot) 100%);
  color:var(--ink);
  min-height:100vh;
  padding-bottom:98px;
  padding-top:env(safe-area-inset-top,0px);
  overflow-x:hidden;
  transition:background .6s ease, color .3s ease;
}
#weatherCanvas{position:fixed;inset:0;width:100%;height:100%;pointer-events:none;z-index:40}
main{max-width:460px;margin:auto;position:relative;z-index:2}
button,select{font:inherit;color:inherit;cursor:pointer}

#stage{
  position:relative;height:336px;border-radius:0 0 38px 38px;overflow:hidden;
  border-bottom:1px solid var(--shine);
  box-shadow:0 20px 44px rgba(0,0,0,.22);
}
#scene{width:100%;height:100%;display:block}
.bar{position:absolute;top:12px;inset-inline:12px;display:flex;gap:8px;z-index:30}
.bar label{flex:1}
.bar select,.bar button{
  border:1px solid var(--shine);border-radius:99px;
  background:var(--bar-bg);color:var(--ink);backdrop-filter:blur(16px);
  -webkit-backdrop-filter:blur(16px);
  height:42px;padding:0 14px;font-size:13.5px;width:100%;
  box-shadow:inset 0 1px 0 rgba(255,255,255,.35);
}
body:not(.light) .bar select,body:not(.light) .bar button{color:#fff}
.bar button{width:42px;padding:0;flex:0 0 42px}
.bar button[aria-pressed=true]{background:var(--accent);color:var(--accent-ink);font-weight:700}

.meta-strip{position:absolute;top:62px;inset-inline:14px;display:flex;justify-content:center;gap:6px;flex-wrap:wrap;z-index:25}
.chip-pill{
  font-size:10.8px;padding:4px 10px;border-radius:99px;
  background:rgba(15,26,46,.42);color:#fff;backdrop-filter:blur(12px);
  border:1px solid rgba(255,255,255,.28);
}
.now{position:absolute;top:98px;inset-inline:0;text-align:center;text-shadow:0 4px 20px rgba(0,0,0,.38);z-index:25}
#temp{font-size:82px;font-weight:200;line-height:1.02;direction:ltr}
#label{font-size:16px;font-weight:600}
#hl{font-size:12px;opacity:.92;margin-top:4px}
.delta-pill{
  display:inline-flex;align-items:center;gap:4px;font-size:11px;padding:4px 11px;
  border-radius:99px;background:rgba(255,209,102,.2);border:1px solid rgba(255,209,102,.48);
  color:#fff;margin-top:7px;backdrop-filter:blur(10px);
}
#gmsg{display:block;text-align:center;font-size:11.5px;color:var(--mute);padding:6px 12px}

.alert-banner{
  margin:0 14px 10px;padding:9px 13px;border-radius:16px;font-size:12px;font-weight:600;
  background:rgba(255,183,77,.2);border:1px solid rgba(255,183,77,.48);display:none;
}
.lab-bar{
  margin:0 14px 12px;padding:8px 10px;border-radius:18px;
  display:flex;align-items:center;justify-content:space-between;gap:6px;flex-wrap:wrap;
  background:rgba(255,255,255,.12);border:1px dashed var(--accent);
  backdrop-filter:blur(14px);font-size:11px;
}
.lab-tag{color:var(--accent);font-weight:700}
.lab-btns{display:flex;gap:5px;flex-wrap:wrap}
.lab-btn{
  border:1px solid var(--line);background:rgba(255,255,255,.14);
  border-radius:99px;padding:4px 9px;font-size:10.8px;font-weight:600;
}
.lab-btn.active{background:var(--accent);color:var(--accent-ink);border-color:var(--accent)}

[data-p]{display:none;padding:0 14px}
body[data-tab=today] [data-p=today],
body[data-tab=week] [data-p=week],
body[data-tab=guide] [data-p=guide],
body[data-tab=passport] [data-p=passport]{display:grid;gap:14px}
body:not([data-tab=today]) #stage{height:215px}
body:not([data-tab=today]) #temp{font-size:52px}

/* زجاج سائل نقي شفاف بلمعة حافة بدون خلط ألوان صناعية */
.g{
  position:relative;overflow:visible;
  background:linear-gradient(155deg, rgba(255,255,255,.24), var(--card) 55%, rgba(255,255,255,.07));
  backdrop-filter:blur(22px) saturate(150%);
  -webkit-backdrop-filter:blur(22px) saturate(150%);
  border:1px solid var(--line);
  border-top:1.3px solid var(--shine);
  border-radius:26px;padding:16px;
  box-shadow:0 14px 34px rgba(0,0,0,.16), inset 0 1px 0 rgba(255,255,255,.35);
}
.g > *{position:relative;z-index:2}

.tip{display:flex;flex-direction:column;gap:9px;text-align:start;margin-top:-10px;border-color:rgba(255,209,102,.52);width:100%}
.tip-top{display:flex;justify-content:space-between;align-items:center;width:100%}
.tag-kind{font-size:11px;font-weight:700;padding:4px 10px;border-radius:99px;background:rgba(255,209,102,.2);color:var(--accent)}
#say{display:block;font-size:14.6px;line-height:1.75;font-weight:600}
.prog-track{width:100%;height:4px;border-radius:99px;background:rgba(255,255,255,.18);overflow:hidden}
.prog-fill{height:100%;width:0%;background:linear-gradient(90deg,var(--accent),#7dd8ff)}

.stats{display:grid;grid-template-columns:repeat(3,1fr);text-align:center;font-size:11.5px;color:var(--mute)}
.stats b{display:block;color:var(--ink);font-size:18.5px;margin-top:3px}
.stats span+span{border-inline-start:1px solid var(--line)}

.sea-card{display:flex;justify-content:space-between;align-items:center;gap:12px}
.sea-wave{font-size:28px;font-weight:700;color:var(--accent);direction:ltr}
.wear{display:flex;gap:12px;align-items:center}.wear span{font-size:28px}
.wear small{display:block;color:var(--mute);font-size:11px}

.evening-banner{
  padding:12px 14px;border-radius:20px;
  background:rgba(255,209,102,.15);border:1px solid rgba(255,209,102,.42);
  font-size:12.2px;line-height:1.65;display:none;
}
.mood-grid{display:grid;grid-template-columns:1fr 1fr;gap:10px}
.mood-card{padding:13px;border-radius:20px;background:rgba(255,255,255,.08);border:1px solid var(--line);display:grid;gap:4px}
.mood-card small{color:var(--mute);font-size:10.8px}
.mood-card b{font-size:13.5px}
.mood-card em{font-style:normal;font-size:11px;color:var(--mute);line-height:1.5}

.hours{display:flex;overflow-x:auto;gap:8px;padding:10px;scrollbar-width:none}
.hours::-webkit-scrollbar{display:none}
.hours div{flex:0 0 64px;text-align:center;border-radius:18px;padding:10px 4px;font-size:11.5px;background:rgba(255,255,255,.12)}
.hours div:first-child{background:var(--accent);color:var(--accent-ink);font-weight:700}
.hours span{display:block;font-size:20px;margin:5px 0}

.day{display:grid;grid-template-columns:76px 28px 34px 1fr 34px;gap:8px;align-items:center;padding:11px 0;font-size:13px}
.day+.day{border-top:1px solid var(--line)}
.day i{height:5px;border-radius:9px;background:rgba(255,255,255,.18);position:relative;display:block}
.day u{position:absolute;inset-block:0;border-radius:9px;background:linear-gradient(to left,#7dd8ff,var(--accent))}

.tiles{display:grid;grid-template-columns:1fr 1fr;gap:12px}
.tl{border-radius:22px;padding:14px;border-bottom:4px solid var(--k);display:grid;gap:3px}
.tl span{font-size:22px}.tl small{color:var(--mute);font-size:11px}.tl b{font-size:15px}

.passport-card{
  border-radius:26px;padding:18px;
  background:linear-gradient(145deg,rgba(255,255,255,.22),rgba(20,45,70,.72));
  border:1px solid var(--shine);backdrop-filter:blur(22px);color:#fff;display:grid;gap:10px;
}
.passport-quote{font-size:13.5px;line-height:1.7;background:rgba(255,255,255,.16);border-radius:16px;padding:12px}
.compare-row{display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:10px}
.cmp-box{background:rgba(255,255,255,.12);border:1px solid var(--line);border-radius:18px;padding:12px;text-align:center}
.radar-box{margin-top:10px;padding:12px;border-radius:18px;background:rgba(255,255,255,.1);border:1px solid var(--line);font-size:12.5px;line-height:1.7}
.pref-bar{display:flex;gap:6px;flex-wrap:wrap;margin-top:8px}
.pref-chip{border:1px solid var(--line);background:rgba(255,255,255,.1);border-radius:99px;padding:5px 11px;font-size:11px;font-weight:600}
.pref-chip.on{background:var(--accent);color:var(--accent-ink);border-color:var(--accent)}

nav{
  position:fixed;bottom:0;inset-inline:0;z-index:35;display:flex;justify-content:center;
  background:var(--bar-bg);backdrop-filter:blur(20px);
  border-top:1px solid var(--line);padding-bottom:env(safe-area-inset-bottom,0px);
}
nav button{flex:1;max-width:115px;background:none;border:0;padding:10px 0;font-size:11px;color:var(--mute)}
nav button span{display:block;font-size:19px}
nav button[aria-current=true]{color:var(--accent);font-weight:700}
.sway{transform-box:fill-box;transform-origin:bottom center;animation:sw 4s ease-in-out infinite alternate}
@keyframes sw{from{transform:rotate(-2.5deg)}to{transform:rotate(2.5deg)}}

.info-modal{
  position:fixed;inset:0;z-index:80;display:none;align-items:center;justify-content:center;
  padding:20px;background:rgba(5,14,24,.58);backdrop-filter:blur(10px);
}
.info-modal.open{display:flex}
.info-sheet{
  width:100%;max-width:360px;border-radius:26px;padding:20px;
  background:linear-gradient(155deg,rgba(255,255,255,.24),rgba(16,38,58,.86));
  border:1px solid var(--shine);backdrop-filter:blur(22px);color:#fff;
  display:grid;gap:12px;box-shadow:0 24px 54px rgba(0,0,0,.35);
}
body.light .info-sheet{background:linear-gradient(155deg,rgba(255,255,255,.92),rgba(220,240,244,.92));color:var(--ink)}
.info-head{display:flex;justify-content:space-between;align-items:center}
.info-head b{font-size:15px}
.info-close{border:1px solid var(--line);background:rgba(255,255,255,.16);border-radius:99px;width:32px;height:32px;font-size:14px}
.info-row{padding:11px 13px;border-radius:16px;background:rgba(255,255,255,.1);border:1px solid var(--line);font-size:12.5px;line-height:1.7}
.info-row small{display:block;color:var(--mute);font-size:11px}


.name-modal{
  position:fixed;inset:0;z-index:90;display:none;align-items:center;justify-content:center;
  padding:20px;background:rgba(5,14,24,.64);backdrop-filter:blur(12px);
}
.name-modal.open{display:flex}
.name-sheet{
  width:100%;max-width:360px;border-radius:28px;padding:22px;text-align:center;
  background:linear-gradient(155deg,rgba(255,255,255,.26),rgba(16,38,58,.9));
  border:1px solid var(--shine);backdrop-filter:blur(22px);color:#fff;
  display:grid;gap:12px;box-shadow:0 24px 56px rgba(0,0,0,.38);
}
body.light .name-sheet{background:linear-gradient(155deg,rgba(255,255,255,.94),rgba(220,240,244,.94));color:var(--ink)}
.name-input{
  width:100%;padding:12px 14px;border-radius:16px;border:1px solid var(--line);
  background:rgba(255,255,255,.16);color:var(--ink);text-align:center;font-size:15px;outline:none;
}
.time-slider-wrap{display:grid;gap:8px}
.time-slider-top{display:flex;justify-content:space-between;align-items:center;font-size:12px}
.time-slider-top b{color:var(--accent)}
input[type=range].dz-slider{width:100%;accent-color:var(--accent);cursor:pointer}
.msg-actions{display:flex;gap:6px;flex-wrap:wrap;margin-top:4px}
.act-chip{
  border:1px solid var(--line);background:rgba(255,255,255,.12);
  border-radius:99px;padding:5px 10px;font-size:10.8px;font-weight:600;
}
.act-chip.saved{background:var(--accent);color:var(--accent-ink);border-color:var(--accent)}
.tl-detail{margin-top:6px;font-size:11px;color:var(--accent);display:none;line-height:1.5}
.tl.open .tl-detail{display:block}
.fav-box{margin-top:10px;padding:11px 13px;border-radius:18px;background:rgba(255,255,255,.09);border:1px solid var(--line);font-size:12px;line-height:1.65}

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
      <button id="snd" aria-pressed="false" title="صوت هادئ">🔊</button>
      <button id="theme" aria-pressed="false" title="الوضع">☀️</button>
      <button id="infoBtn" aria-label="معلومات التطبيق" title="معلومات التطبيق">ℹ️</button>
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
      <div class="delta-pill" id="yesterdayDelta">📊 مقارنة بالبارح</div>
    </section>
  </div>

  <span id="gmsg" role="status"></span>
  <div class="alert-banner" id="jumpAlert"></div>

  <!-- شريط تجربة مؤقت (للمعاينة فقط - يُحذف عند توليد .sh) -->
</div>

  <div data-p="today">
    <button class="g tip" id="tip">
      <div class="tip-top">
        <span class="tag-kind" id="msgKind">سهرة • محلي</span>
        <span style="font-size:11px;color:var(--mute)" id="timerTxt">20ث</span>
      </div>
      <div style="display:flex;gap:10px;align-items:flex-start">
        <span style="font-size:24px" id="msgIco">🌙</span>
        <div>
          <span id="say">جاري تحضير ميساج الجو...</span>
          <small style="display:block;font-size:11px;color:var(--mute);margin-top:3px">يتبدل تلقائياً كل 20 ثانية • اضغط للتبديل</small>
        </div>
      </div>
      <div class="prog-track"><div class="prog-fill" id="prog"></div></div>
      <div class="msg-actions" onclick="event.stopPropagation()">
        <button class="act-chip" id="likeMsgBtn">💛 عجبني</button>
        <button class="act-chip" id="remindBtn">⏰ فكرني بعد ساعة</button>
        <button class="act-chip" id="editNameBtn">✏️ بدّل اسمي</button>
      </div>
    </button>
    <section class="g time-slider-wrap">
      <div class="time-slider-top">
        <span>⏳ رحلة الوقت (تأثير مباشر)</span>
        <b id="simHourLabel">الآن</b>
      </div>
      <input type="range" class="dz-slider" id="timeSlider" min="0" max="24" value="0">
    </section>

    <section class="g stats">
      <span>المحسوسة<b id="feel">13°</b></span>
      <span>الرطوبة<b id="hum">72%</b></span>
      <span>الرياح<b id="wind">14 كم/س</b></span>
    </section>

    <section class="g sea-card" id="seaCard">
      <div>
        <small style="color:var(--mute);font-size:11px">حالة البحر والموج</small>
        <b id="seaState" style="display:block;font-size:15px;margin-top:2px">هادئ إلى قليل الهيجان</b>
        <small id="seaNote" style="color:var(--mute);font-size:11px">تقدير حسب سرعة الرياح</small>
      </div>
      <div class="sea-wave" id="seaWave">0.8m</div>
    </section>

    <section class="g wear">
      <span>🧥</span>
      <div><small>واش يلبس ويناسب الوقت</small><b id="wr">معطف خفيف</b></div>
    </section>

    <section class="evening-banner" id="eveningBrief"></section>

    <section class="g">
      <div class="mood-grid">
        <div class="mood-card"><small>🍲 ماكلة الوقت</small><b id="foodMood">تيزانة خفيفة</b><em id="foodNote">مناسبة لليل</em></div>
        <div class="mood-card"><small>🚘 الطوموبيل والباربريز</small><b id="carCare">زجاج صافي</b><em id="carNote">تفقد المساحات</em></div>
        <div class="mood-card"><small>⏱️ أحسن نافذة نشاط</small><b id="bestWindow">راحة الليل</b><em id="windowNote">تأجيل المشاوير</em></div>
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
      <div class="radar-box" id="roadRadar">جاري تحليل الطريق...</div>
      <div class="fav-box" id="favBox"><b>💛 ميساجاتك المفضلة:</b> <span style="color:var(--mute)">ما كاش ميساج محفوظ بعد.</span></div>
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
  <div class="info-modal" id="infoModal" role="dialog" aria-modal="true" aria-label="معلومات التطبيق">
    <div class="info-sheet">
      <div class="info-head">
        <b>ℹ️ معلومات DzWeather</b>
        <button class="info-close" id="closeInfoBtn" aria-label="إغلاق">✕</button>
      </div>
      <div class="info-row">
        <small>مصدر بيانات الطقس</small>
        <b>Open-Meteo API</b> — تحديث تلقائي لحالة الجو والتوقعات.
      </div>
      <div class="info-row">
        <small>صاحب التطبيق</small>
        <b>bendjama mohamed</b>
      </div>
      <div class="info-row">
        <small>البريد الإلكتروني</small>
        <b>bendjama1986@gmail.com</b>
      </div>
      <div class="info-row">
        <small>آخر تحديث للبيانات</small>
        <b id="lastSyncTxt">لم يُحدّث بعد</b>
      </div>
    </div>
  </div>
  <div class="name-modal" id="nameModal" role="dialog" aria-modal="true" aria-label="الترحيب">
    <div class="name-sheet">
      <div style="font-size:32px">👋😄</div>
      <b>أهلاً بيك في DzWeather!</b>
      <p style="font-size:12.5px;color:var(--mute);line-height:1.65">واش نعيطولك باه الميساجات تهدر معاك نيشان بلا رسميات؟</p>
      <input class="name-input" id="userNameInput" maxlength="24" placeholder="اكتب اسمك ولا كنيتك...">
      <div style="display:flex;gap:8px">
        <button class="lab-btn active" id="saveNameBtn" style="flex:1;padding:10px;font-size:13px">يالله، سجّلني</button>
        <button class="lab-btn" id="skipNameBtn" style="padding:10px 14px;font-size:12px">بلا اسم</button>
      </div>
    </div>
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
let userPref = kv("dz_pref") || "all";
let simMode = "auto";
let userName = (kv("dz_user_name") || "").trim();
let timeOffsetHours = 0;
let favMsgs = JSON.parse(kv("dz_fav_msgs") || "[]");
let lastSyncTime = "";
let data = {
  current:{temperature_2m:14,apparent_temperature:13,relative_humidity_2m:82,wind_speed_10m:8,weather_code:2,precipitation:0,time:new Date().toISOString().slice(0,13)+":00"},
  hourly:{time:Array.from({length:8},(_,i)=>new Date(Date.now()+i*3600e3).toISOString().slice(0,16)),temperature_2m:[14,13,12,12,11,11,10,10],weather_code:[2,2,3,3,2,1,1,0]},
  daily:{time:Array.from({length:7},(_,i)=>new Date(Date.now()+i*86400e3).toISOString().slice(0,10)),weather_code:[2,61,3,1,0,2,3],temperature_2m_max:[17,15,17,18,19,18,17],temperature_2m_min:[10,11,9,8,9,10,11],sunrise:[new Date().toISOString().slice(0,11)+"07:45"],sunset:[new Date().toISOString().slice(0,11)+"17:35"]}
};
let pool = [], msgIdx = 0, elapsedMs = 0;

// ألوان زاهية مستوحاة من تضاريس الولاية والوقت (بدون ألوان خدمة داكنة متداخلة)
function applyVibrantTerrainTheme(terrain, hour){
  const r = document.body.style;
  const isNight = hour < 6 || hour >= 20;
  const isSunset = hour >= 17 && hour < 20;

  if(terrain === "south"){
    r.setProperty("--bg-top", isNight ? "#4a2318" : isSunset ? "#d96b27" : "#f4a236");
    r.setProperty("--bg-mid", isNight ? "#8f4b23" : isSunset ? "#ff9f43" : "#ffd166");
    r.setProperty("--bg-bot", isNight ? "#24130d" : "#b86b28");
    r.setProperty("--accent", "#ffd166");
  } else if(terrain === "rock"){
    r.setProperty("--bg-top", isNight ? "#273759" : isSunset ? "#7c4d79" : "#4d82a8");
    r.setProperty("--bg-mid", isNight ? "#4b6999" : isSunset ? "#e07a5f" : "#90bede");
    r.setProperty("--bg-bot", isNight ? "#141d30" : "#2f4f6b");
    r.setProperty("--accent", "#7dd3fc");
  } else {
    // السواحل والشمال: أزرق متوسطي وفيروزي زاهي
    r.setProperty("--bg-top", isNight ? "#173c66" : isSunset ? "#c85a53" : "#0e9aa7");
    r.setProperty("--bg-mid", isNight ? "#2a7599" : isSunset ? "#f29e4c" : "#56cfe1");
    r.setProperty("--bg-bot", isNight ? "#0d1f36" : "#15607a");
    r.setProperty("--accent", "#72efdd");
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

// فيزياء المطر الشفاف والثلوج المتراكمة فوق البطاقات والشريط السفلي
const canvas = $("weatherCanvas");
const ctx = canvas.getContext("2d");
let drops = [], splashes = [], cardPhysics = new WeakMap();
let fxState = {type:"dry", level:0, wind:14};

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
    st = {
      water: 0, waveEnergy: 0,
      snowBins: new Array(bins).fill(0),
      bumps: Array.from({length:bins}, ()=>0.55 + Math.random()*0.65),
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
    if(r.width>40 && r.height>20 && r.bottom>0 && r.top<innerHeight) out.push({el,r,st:getCardState(el)});
  });
  return out;
}
function spawnSplash(x,y,windVx,count){
  for(let i=0;i<count;i++){
    if(splashes.length>180) splashes.shift();
    const a = -Math.PI*(0.15+Math.random()*0.7);
    const spd = 1.6+Math.random()*3.0;
    splashes.push({x,y,vx:Math.cos(a)*spd+windVx*.18,vy:Math.sin(a)*spd,r:1+Math.random()*1.3,life:1});
  }
}
function syncDrops(){
  const target = fxState.type==="rain" ? [0,38,92,155][fxState.level] : fxState.type==="snow" ? 68 : 0;
  while(drops.length < target){
    drops.push({x:Math.random()*innerWidth,y:Math.random()*innerHeight,len:fxState.level===3?22+Math.random()*14:12+Math.random()*8,spd:fxState.level===3?16+Math.random()*8:8+Math.random()*4,r:1.5+Math.random()*2.5,phase:Math.random()*Math.PI*2});
  }
  if(drops.length > target) drops.length = target;
}
function drawRainInCard(r,st,t){
  if(st.water<=0.005) return;
  const fillH = st.water * Math.min(r.height*.42, 62);
  const topY = r.bottom - fillH;
  ctx.save(); ctx.beginPath(); ctx.roundRect(r.left,r.top,r.width,r.height,26); ctx.clip();
  ctx.beginPath(); ctx.moveTo(r.left,r.bottom);
  const amp = 1.5 + st.waveEnergy*4.8;
  for(let x=r.left;x<=r.right+10;x+=10){
    const rel=(x-r.left)/26;
    ctx.lineTo(x, topY + Math.sin(rel+t*.0055)*amp + Math.sin(rel*1.9-t*.004)*(amp*.45));
  }
  ctx.lineTo(r.right,r.bottom); ctx.closePath();
  const grad = ctx.createLinearGradient(0,topY,0,r.bottom);
  grad.addColorStop(0,"rgba(145,224,250,.14)");
  grad.addColorStop(.55,"rgba(130,218,248,.20)");
  grad.addColorStop(1,"rgba(110,200,235,.28)");
  ctx.fillStyle = grad; ctx.fill();
  ctx.strokeStyle = "rgba(165,228,248,.42)"; ctx.lineWidth = 1.3; ctx.stroke();
  ctx.restore();
}
function drawSnowOnCard(r,st){
  const bins = st.snowBins;
  if(Math.max(...bins) < 0.3) return;
  const pad = 16, usableW = Math.max(20,r.width-pad*2), dx = usableW/(bins.length-1);
  ctx.save(); ctx.beginPath(); ctx.moveTo(r.left+pad-6, r.top+3);
  for(let i=0;i<bins.length;i++){
    const px = r.left+pad+i*dx, py = r.top+1-bins[i];
    if(i===0) ctx.lineTo(px,py);
    else { const prevX=r.left+pad+(i-1)*dx, prevY=r.top+1-bins[i-1]; ctx.quadraticCurveTo((prevX+px)/2,(prevY+py)/2-1,px,py); }
  }
  ctx.lineTo(r.right-pad+6,r.top+3); ctx.closePath();
  ctx.fillStyle = "rgba(242,250,255,.92)"; ctx.fill(); ctx.restore();
}
function stepFx(t){
  ctx.clearRect(0,0,innerWidth,innerHeight);
  const cards = getVisibleCards();
  const effWind = simMode==="rain3" ? 40 : fxState.wind;
  const windVx = (effWind/38)*(fxState.level===3?8.2:fxState.level===2?4.4:1.9);
  const targetWater = fxState.type==="rain" ? [0,.25,.55,.88][fxState.level] : 0;
  for(const {st} of cards){
    if(fxState.type==="rain"){ st.water+=(targetWater-st.water)*.0028; st.waveEnergy*=.94; st.snowBins.fill(0); }
    else if(fxState.type==="snow"){ st.water=Math.max(0,st.water-.008); st.waveEnergy*=.9; }
    else { st.water=Math.max(0,st.water-.01); st.waveEnergy*=.9; for(let i=0;i<st.snowBins.length;i++) st.snowBins[i]=Math.max(0,st.snowBins[i]-.08); }
  }
  for(const {r,st} of cards) drawRainInCard(r,st,t);
  if(fxState.type==="rain" && fxState.level>0){
    ctx.strokeStyle = fxState.level===3?"rgba(130,218,248,.34)":fxState.level===2?"rgba(145,224,250,.24)":"rgba(165,228,248,.16)";
    ctx.lineWidth = fxState.level===3?1.85:1.25;
    for(const d of drops){
      const nx=d.x+windVx, ny=d.y+d.spd; let hit=false;
      for(const {r,st} of cards){
        if(d.y<=r.top+3 && ny>=r.top && nx>=r.left+8 && nx<=r.right-8){
          spawnSplash(nx,r.top,windVx,fxState.level===3?4:2);
          st.water=Math.min(.95,st.water+.0022*fxState.level); st.waveEnergy=Math.min(1,st.waveEnergy+.16*fxState.level); hit=true; break;
        }
      }
      if(!hit){
        const navEl = document.querySelector("nav");
        if(navEl){ const nr=navEl.getBoundingClientRect(); if(d.y<=nr.top+3 && ny>=nr.top && nx>=nr.left && nx<=nr.right){ spawnSplash(nx,nr.top,windVx,3); hit=true; } }
      }
      if(hit){ d.y=-18-Math.random()*30; d.x=windVx>=0?Math.random()*(innerWidth+160)-160:Math.random()*(innerWidth+160); continue; }
      ctx.beginPath(); ctx.moveTo(d.x,d.y); ctx.lineTo(d.x+windVx*1.4,d.y+d.len); ctx.stroke();
      d.x=nx; d.y=ny; if(d.y>innerHeight){ d.y=-20; d.x=windVx>=0?Math.random()*(innerWidth+160)-160:Math.random()*(innerWidth+160); }
    }
  } else if(fxState.type==="snow"){
    ctx.fillStyle = "rgba(255,255,255,.9)";
    for(const d of drops){
      const nx=d.x+windVx*.35+Math.sin(d.y*.03+d.phase)*.7, ny=d.y+1.4+d.r*.35; let settled=false;
      for(const {r,st} of cards){
        const pad=16;
        if(d.y<=r.top+3 && ny>=r.top && nx>=r.left+pad && nx<=r.right-pad){
          const idx=Math.max(0,Math.min(st.snowBins.length-1,Math.floor(((nx-(r.left+pad))/Math.max(1,r.width-pad*2))*st.snowBins.length)));
          st.snowBins[idx]=Math.min(18,st.snowBins[idx]+(.35+Math.random()*.4)*st.bumps[idx]); settled=true; break;
        }
      }
      if(settled){ d.y=-12-Math.random()*25; d.x=Math.random()*innerWidth; continue; }
      ctx.beginPath(); ctx.arc(d.x,d.y,d.r,0,Math.PI*2); ctx.fill();
      d.x=nx; d.y=ny; if(d.y>innerHeight){ d.y=-10; d.x=Math.random()*innerWidth; }
    }
  }
  for(let i=splashes.length-1;i>=0;i--){
    const sp=splashes[i]; ctx.fillStyle=`rgba(140,222,248,${sp.life*.36})`;
    ctx.beginPath(); ctx.arc(sp.x,sp.y,sp.r,0,Math.PI*2); ctx.fill();
    sp.x+=sp.vx; sp.y+=sp.vy; sp.vy+=.24; sp.life-=.055; if(sp.life<=0) splashes.splice(i,1);
  }
  for(const {r,st} of cards) drawSnowOnCard(r,st);
  requestAnimationFrame(stepFx);
}
requestAnimationFrame(stepFx);

// محرك رسائل منطقي متعدد الطبقات: أولوية الخطر -> الوقت -> الحرارة/الغبار/المطر -> الفصل والتضاريس -> اللهجة
const DIALECT_FLAVOR = {
  east: {
    hello: "يا خوي",
    hot: (name, t) => `السخانة راهي شاعلة في ${name} (${t}°)، الماء البارد والظل أولى من كلش.`,
    cold: (name, t) => `الصمّار راهو يقرص في ${name} (${t}°)، كابوت دافئ وتيزانة سخونة ترد الروح.`,
    rain: (name, t) => `النوّ تصب في ${name} (${t}°)، زيد مسافة الأمان وخلي الأضواء شاعلة.`,
    snow: (name, t) => `الثلج غطّى ${name} (${t}°)، الطريق تزلق وسخّن الدار مع منفذ للهوا.`,
    dust: (name, w) => `الريح ${w} كم/س في ${name} مع جفاف، الغبار حاضر وكمامة خفيفة تنفع.`,
    night: (name, t) => `سهرة هادية في ${name} (${t}°)، بلا قهوة لليل وغطّي روحك مليح.`,
    day: (name, t, s) => `جو ${s} في ${name} (${t}°)، تحويسة خفيفة ونهارك مبروك.`
  },
  center: {
    hello: "يا سيدي",
    hot: (name, t) => `حمان زايد في ${name} (${t}°)، تفادى القايلة وكثّر من شرب الماء.`,
    cold: (name, t) => `البرد طايح في ${name} (${t}°)، الكاشكول والكابوت لازمين قبل الخروج.`,
    rain: (name, t) => `راهي تصب في ${name} (${t}°)، المساحات تخدم والسياسة في السياقة.`,
    snow: (name, t) => `ثلج وبرد في ${name} (${t}°)، رد بالك من الجليد الصباحي.`,
    dust: (name, w) => `غبار خفيف مع ريح ${w} كم/س في ${name}، تهوية محكمة للدار.`,
    night: (name, t) => `الليل طاح في ${name} (${t}°)، وقت راحة وتيزانة خفيفة قبل الرقاد.`,
    day: (name, t, s) => `أجواء ${s} في ${name} (${t}°)، المشاوير تمشي سلسة.`
  },
  west: {
    hello: "خويا",
    hot: (name, t) => `الحمان قوي في ${name} (${t}°)، الظل والماء البارد يسلّكوك.`,
    cold: (name, t) => `البرودة قاطعة في ${name} (${t}°)، دفّي روحك وما تخرجش خفيف.`,
    rain: (name, t) => `الأرض مشمّخة في ${name} (${t}°)، نقص الفيتاس ورد بالك في الدورات.`,
    snow: (name, t) => `الثلج حاضر في ${name} (${t}°)، حذار من الانزلاق في العقبات.`,
    dust: (name, w) => `ريح ${w} كم/س والغبرة تطلع في ${name}، رد بالك على العينين.`,
    night: (name, t) => `ليلة رايقة في ${name} (${t}°)، راحة وسكينة وبعيد على السهر المتعب.`,
    day: (name, t, s) => `الحال مريڨل في ${name} (${t}°)، نهار ${s} شباب.`
  },
  kabyle: {
    hello: "Azul",
    hot: (name, t) => `Azul! Tafukt teḥma di ${name} (${t}°)، aman d tili d ttwaḥbas.`,
    cold: (name, t) => `Azul! Asemmiḍ iǧhed di ${name} (${t}°)، لبس مليح وتيزانة دافية.`,
    rain: (name, t) => `Azul! Ageffur iṣebben di ${name} (${t}°)، رد بالك في الفيراجات.`,
    snow: (name, t) => `Azul! Adfel di ${name} (${t}°)، الطريق تاع الجبل تطلب حذر.`,
    dust: (name, w) => `Aḍu iǧhed (${w} كم/س) di ${name}، كمامة خفيفة تنفعك.`,
    night: (name, t) => `Iḍ d amellal di ${name} (${t}°)، وقت راحة وسكينة.`,
    day: (name, t, s) => `Azul! Lḥal di ${name} (${t}°) di ${s} يبان مليح.`
  },
  south: {
    hello: "مرحبا",
    hot: (name, t) => `السخانة الصحراوية في ${name} (${t}°)، الماء والشاش والظل أولوية.`,
    cold: (name, t) => `الليل والصباح يبردو في ${name} (${t}°)، الفرق الحراري كبير دير حسابك.`,
    rain: (name, t) => `خير وبركة في ${name} (${t}°)، تفادى الوديان والشعاب وقت المطر.`,
    snow: (name, t) => `حالة نادرة وبرد قارس في ${name} (${t}°)، التدفئة بحذر.`,
    dust: (name, w) => `زوابع وغبار مع ريح ${w} كم/س في ${name}، غطّي وجهك وخفّف السرعة.`,
    night: (name, t) => `سماء صافية وليل هادي في ${name} (${t}°)، راحة تحت النجوم.`,
    day: (name, t, s) => `واحات ${name} (${t}°) في ${s}، الهوا يطلب الترطيب.`
  }
};

function buildSmartMessages(g, c, grade, now){
  const [,name,lat,lon,terrain,dKey,isCoastal] = g;
  const temp = Math.round(c.temperature_2m);
  const hum = Math.round(c.relative_humidity_2m);
  const wind = Math.round(c.wind_speed_10m);
  const h = now.getHours();
  const month = now.getMonth()+1;
  const season = month<=2||month===12?"الشتاء":month<=5?"الربيع":month<=8?"الصيف":"الخريف";
  const flavor = DIALECT_FLAVOR[dKey] || DIALECT_FLAVOR.center;
  const isNight = h >= 21 || h < 5;
  const isMorning = h >= 5 && h < 11;
  const isNoon = h >= 11 && h < 17;
  const msgs = [];

  // 1) تذكير صلاة + رواتب (فقط داخل نافذة الصلاة ±35 دقيقة)
  const noon = 12 - lon/15;
  const minNow = h*60 + now.getMinutes();
  const prayers = [["الفجر",(noon-6.8)*60],["الظهر",noon*60],["العصر",(noon+3.2)*60],["المغرب",(noon+5.6)*60],["العشاء",(noon+7.1)*60]];
  const hit = prayers.find(([,m])=>Math.abs(minNow-m)<=35);
  if(hit){
    msgs.push({kind:"صلاة • رواتب", ico:"🕌", text:`ما تنساش ${hit[0]} في ${name} (${RAWATIB[hit[0]]||""})، ربي يتقبل.`});
  }

  // 2) أولوية الظواهر الفعلية (حرارة قصوى، غبار، مطر، ثلج)
  if(temp >= 36){
    msgs.push({kind:"حمان • "+DIALECT[dKey], ico:"🥵", text:flavor.hot(name, temp)});
  }
  if(wind >= 24 && hum < 50){
    msgs.push({kind:"غبار • "+DIALECT[dKey], ico:"🏜️", text:flavor.dust(name, wind)});
  }
  if(grade.type === "snow"){
    msgs.push({kind:"ثلوج • "+DIALECT[dKey], ico:"❄️", text:flavor.snow(name, temp)});
  } else if(grade.type === "rain"){
    msgs.push({kind:"مطر • "+DIALECT[dKey], ico:"🌧️", text:flavor.rain(name, temp)});
  } else if(temp <= 11){
    msgs.push({kind:"برودة • "+DIALECT[dKey], ico:"🧥", text:flavor.cold(name, temp)});
  }

  // 3) تفاعل الوقت + الفصل + التضاريس
  if(isNight){
    msgs.push({kind:"سهرة • "+season, ico:"🌙", text:flavor.night(name, temp)});
    msgs.push({kind:"ورد • ليل", ico:"📖", text:`قبل النوم في ${name}، آية الكرسي وخاتمة البقرة سكينة.`});
    if(isCoastal && wind < 18){
      msgs.push({kind:"بحر • ليل", ico:"🌊", text:`الموج هادي في ${name} هذا الليل، القعدة في الدار أريح.`});
    }
  } else if(isMorning){
    msgs.push({kind:"صباح • "+season, ico:"☀️", text:flavor.day(name, temp, season)});
    msgs.push({kind:"ورد • صباح", ico:"📖", text:`ورد خفيف من القرآن في ${name} يفتح النهار بالبركة.`});
  } else if(isNoon){
    msgs.push({kind:"قايلة • "+season, ico:"⛅", text:flavor.day(name, temp, season)});
    if(terrain === "south" && temp < 36){
      msgs.push({kind:"واحات • جنوب", ico:"🌴", text:`ظل النخيل في ${name} يخفف حرارة ${temp}° وقت القايلة.`});
    }
  } else {
    msgs.push({kind:"عشية • "+season, ico:"🌇", text:`${flavor.hello}، العشية في ${name} (${temp}°) والبرودة تبدأ تطلع.`});
    msgs.push({kind:"غروب • ذوق", ico:"🍵", text:`لويزة ولا أتاي خفيف في ${name} يليقو مع تبدّل الجو.`});
  }

  // 4) تنويعات ذكية مرتبطة بالمعطيات (بدون رسائل متناقضة مع الوقت)
  const extra = [
    ["تهوية • "+season, "🪟", `في ${name}، التهوية ${isNight?"خفيفة ومضبوطة":"مناسبة"} مع رطوبة ${hum}%.`],
    ["طريق • ذكاء", "🚗", `في ${name}، الريح ${wind} كم/س ${wind>=25?"تطلب حذر في المقود":"مستقرة إجمالياً"}.`],
    ["تضاريس • "+name, "🧭", terrain==="south"?"طابع صحراوي واحاتي، الترطيب مهم.":terrain==="rock"?"مرتفعات وهضاب، راقب فرق الحرارة.":"ساحل متوسطي، راقب البحر والندى."]
  ];
  for(let i=0;i<extra.length;i++){
    const [k,ico,txt] = extra[i];
    if(isNight && txt.includes("المشاوير")) continue;
    msgs.push({kind:k, ico, text:txt});
  }
  if(userName){
    const opener = isNight ? `يا ${userName}، ` : isMorning ? `صباح الخير يا ${userName}، ` : `يا ${userName}، `;
    msgs.forEach((m, idx) => {
      if(idx === 0 || idx % 3 === 0) m.text = opener + m.text;
    });
  }
  return msgs;
}

function renderScene(g, grade, hour){
  const terrain = g[4];
  const isNight = hour<6 || hour>=20;
  const g1 = terrain==="south" ? (isNight?"#4a2318":"#f4a236") : terrain==="rock" ? (isNight?"#273759":"#4d82a8") : (isNight?"#173c66":"#0e9aa7");
  const g2 = terrain==="south" ? (isNight?"#8f4b23":"#ffd166") : terrain==="rock" ? (isNight?"#4b6999":"#90bede") : (isNight?"#2a7599":"#56cfe1");
  let ground = terrain==="south"
    ? `<path d="M0 175Q130 122 260 172T400 152V260H0Z" fill="#e09f3e"/><g class="sway"><path d="M65 176Q72 136 68 108" stroke="#7a4c1d" stroke-width="6" fill="none"/><path d="M68 108Q40 96 28 114M68 108Q96 94 110 112" stroke="#2f9e44" stroke-width="4" fill="none"/></g>`
    : terrain==="rock"
    ? `<polygon points="0,260 95,104 190,260" fill="#5c7cfa"/><polygon points="150,260 270,72 400,260" fill="#3b5bdb"/>`
    : `<path d="M0 165Q100 120 215 165T400 158V260H0Z" fill="#2b8a3e"/><path d="M190 168H400V260H190Z" fill="#15aabf"/>`;
  $("scene").innerHTML = `<defs><linearGradient id="sg" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="${g1}"/><stop offset="100%" stop-color="${g2}"/></linearGradient></defs><rect width="400" height="260" fill="url(#sg)"/><circle cx="332" cy="48" r="22" fill="${isNight?'#fff3bf':'#ffe066'}" opacity=".9"/>${ground}`;
}

function showMsg(){
  if(!pool.length) return;
  const m = pool[msgIdx % pool.length];
  $("msgKind").textContent = m.kind; $("msgIco").textContent = m.ico; $("say").textContent = m.text;
}

function paint(){
  const g = GEO.find(e=>e[1]===city) || GEO[20];
  const c = data.current, dy = data.daily, hr = data.hourly;
  const now = new Date(Date.now() + timeOffsetHours * 3600000);
  const hour = now.getHours();
  const t = Math.round(c.temperature_2m);
  const hum = Math.round(c.relative_humidity_2m);
  const wind = simMode==="rain3" ? 40 : Math.round(c.wind_speed_10m);
  const grade = rainGrade(c.weather_code, c.precipitation||0);

  applyVibrantTerrainTheme(g[4], hour);
  fxState = {type:grade.type, level:grade.level, wind};
  syncDrops();
  $("fxPill").textContent = grade.label;
  renderScene(g, grade, hour);

  $("temp").textContent = t+"°";
  $("label").textContent = `${grade.type==="snow"?"❄️":grade.type==="rain"?"🌧️":"🌙"} ${grade.label} · ${g[1]}`;
  $("hl").textContent = `العليا ${Math.round(dy.temperature_2m_max[0])}° · الدنيا ${Math.round(dy.temperature_2m_min[0])}°`;
  $("regionPill").textContent = DIALECT[g[5]];
  $("sunState").textContent = "🌅 الغروب " + (dy.sunset[0]||"").slice(11,16);

  $("feel").textContent = Math.round(c.apparent_temperature)+"°";
  $("hum").textContent = hum+"%";
  $("wind").textContent = wind+" كم/س";

  const prevKey = "dz_prev_" + g[1];
  const prevT = kv(prevKey);
  const delta = prevT !== null ? (t - (+prevT)) : 0;
  kv(prevKey, String(t));
  $("yesterdayDelta").textContent = delta === 0 ? "📊 كيف كيف مع البارح تقريباً" : delta > 0 ? `📊 أدفأ بـ ${delta}° من البارح` : `📊 أبرد بـ ${Math.abs(delta)}° من البارح`;

  const soonRain = hr.weather_code && hr.weather_code.slice(1,4).some(code=>code>=51);
  $("jumpAlert").style.display = (grade.type==="dry" && soonRain) ? "block" : "none";
  if(soonRain) $("jumpAlert").textContent = "⚡ تنبيه تبدّل مفاجئ: احتمال أمطار خلال الساعات الـ 3 القادمة.";

  const sea = seaEstimate(wind);
  $("seaCard").style.display = (userPref==="sea" || g[6]) ? "flex" : "none";
  $("seaWave").textContent = g[6] ? sea.wave + "m" : "—";
  $("seaState").textContent = g[6] ? sea.state : "ولاية داخلية / صحراوية";
  $("seaNote").textContent = g[6] ? sea.note : "مؤشر البحر للولايات الساحلية";

  if(hour >= 20 || hour < 6){
    $("wr").textContent = grade.type==="rain" ? "معطف مضاد للماء للخروج" : "لباس ليل مريح ودافئ";
    $("foodMood").textContent = "تيزانة أو لويزة خفيفة";
    $("foodNote").textContent = "بلا قهوة في الليل";
    $("bestWindow").textContent = "وقت راحة ونوم";
    $("windowNote").textContent = "المشاوير تتأجل للغد";
    $("eveningBrief").style.display = "block";
    $("eveningBrief").textContent = `🌙 ملخص الليل: غدوة الصغرى حول ${Math.round(dy.temperature_2m_min[1]??(t-2))}° — حضّر الكابوت والبارابلوي من الليل.`;
  } else {
    $("wr").textContent = grade.type==="rain" ? "معطف مطري + مظلة" : "لباس نهار مريح";
    $("foodMood").textContent = t<=13 ? "شربة فريك / لوبيا" : "أطباق متوازنة";
    $("foodNote").textContent = "تناسب حرارة اليوم";
    $("bestWindow").textContent = "16:00 – 17:15";
    $("windowNote").textContent = "قبل نزول الحرارة";
    $("eveningBrief").style.display = "none";
  }
  $("carCare").textContent = hum>=85 ? "ضباب زجاج محتمل" : "زجاج صافي";
  $("carNote").textContent = "تهوية خفيفة عند التشغيل";
  $("homeEco").textContent = t<=14 ? "غلق الستائر + تهوية قصيرة" : "تهوية طبيعية";
  $("ecoNote").textContent = "توفير الطاقة";

  pool = buildSmartMessages(g, c, grade, now);
  showMsg();

  $("hours").innerHTML = hr.time.slice(0,8).map((tm,i)=>{
    const gr = rainGrade(hr.weather_code[i], 0);
    return `<div>${i?tm.slice(11,16):"الآن"}<span>${gr.type==="snow"?"❄️":gr.type==="rain"?"🌧️":"🌙"}</span>${Math.round(hr.temperature_2m[i])}°</div>`;
  }).join("");

  const loMin = Math.min(...dy.temperature_2m_min), span = Math.max(1,Math.max(...dy.temperature_2m_max)-loMin);
  $("days").innerHTML = dy.time.map((d,i)=>{
    const gr = rainGrade(dy.weather_code[i], 0);
    return `<div class="day"><b>${i?"يوم "+(i+1):"اليوم"}</b><span>${gr.type==="snow"?"❄️":gr.type==="rain"?"🌧️":"⛅"}</span><span>${Math.round(dy.temperature_2m_min[i])}°</span><i><u style="right:${(dy.temperature_2m_min[i]-loMin)/span*100}%;left:${100-(dy.temperature_2m_max[i]-loMin)/span*100}%"></u></i><span>${Math.round(dy.temperature_2m_max[i])}°</span></div>`;
  }).join("");

  const cards = [
    ["👕","غسيل القش",grade.type==="dry"&&hum<78?"مناسب":"أجّله",grade.type==="dry"&&hum<78?"#72efdd":"#ff9f43"],
    ["🚗","غسل السيارة",grade.type==="dry"?"مليح":"ماشي وقتو",grade.type==="dry"?"#72efdd":"#ff9f43"],
    ["🌿","خرجة",hour>=21?"ليل هادي":"رايقة","#ffd166"],
    ["🌾","فلاحة",grade.type==="rain"?"خير وبركة":"متابعة","#7dd3fc"]
  ];
  const tipsMap = {
    "غسيل القش": hum<78 && grade.type==="dry" ? "أفضل وقت: الصباح الباكر أو بعد الظهر." : "أجّله حتى تنقص الرطوبة ويتوقف المطر.",
    "غسل السيارة": grade.type==="dry" && wind<24 ? "مناسب الآن لأن الغبار والريح ضعاف." : "أجّله تفادياً للغبرة أو البلل.",
    "خرجة": hour>=21 ? "الوقت متأخر، السهرة في الدار أريح." : "بين 16:00 و17:15 إضاءة وهواء ممتازين.",
    "فلاحة": grade.type==="rain" ? "سقي طبيعي مفيد، راقب تصريف المياه." : "راقب الرطوبة واحتياج التربة."
  };
  $("idx").innerHTML = `<div class="tiles">${cards.map(([e,n,q,col])=>`<div class="g tl" style="--k:${col}" onclick="this.classList.toggle('open')"><span>${e}</span><small>${n}</small><b>${q}</b><div class="tl-detail">${tipsMap[n]||""}</div></div>`).join("")}</div>`;
  $("favBox").innerHTML = favMsgs.length
    ? `<b>💛 ميساجاتك المفضلة (${favMsgs.length}):</b><br>` + favMsgs.slice(-3).map(x=>`• ${x}`).join("<br>")
    : `<b>💛 ميساجاتك المفضلة:</b> <span style="color:var(--mute)">اضغط «عجبني» في تبويب اليوم لحفظ رسائلك.</span>`;

  $("c1").textContent = "🌾 حالة التفاعل: " + grade.label;
  $("c2").textContent = "ⵣ التقويم الأمازيغي: " + (now.getFullYear()+950);
  $("c3").textContent = `🌅 الشروق ${(dy.sunrise[0]||"").slice(11,16)} · الغروب ${(dy.sunset[0]||"").slice(11,16)}`;

  const cur = pool[msgIdx % pool.length] || {text:""};
  $("passportCard").innerHTML = `<div style="display:flex;justify-content:space-between;align-items:center"><div><small>بطاقة اليوم • ${DIALECT[g[5]]}</small><h3>${g[1]}</h3></div><div style="font-size:38px">${t}°</div></div><div class="passport-quote">${cur.text}</div>`;
  const g2 = GEO.find(e=>e[1]===cmpCity) || GEO[15];
  $("cmpBox").innerHTML = `<div class="cmp-box"><b>${g[1]}</b><div style="font-size:24px">${t}°</div></div><div class="cmp-box"><b>${g2[1]}</b><div style="font-size:24px">${t-1}°</div></div>`;
  $("roadRadar").innerHTML = `<b>🧭 رادار الطريق (${g[1]} ⇄ ${g2[1]})</b><br>متابعة المسار والظروف الجوية.`;
}

async function loadWeather(){
  const g = GEO.find(e=>e[1]===city) || GEO[20];
  kv("dz_city",city); paint();
  try{
    const r = await fetch(`https://api.open-meteo.com/v1/forecast?latitude=${g[2]}&longitude=${g[3]}&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,precipitation&hourly=temperature_2m,weather_code&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset&timezone=Africa%2FAlgiers&forecast_days=7`);
    if(!r.ok) throw 0;
    data = await r.json();
    $("gmsg").textContent = ""; lastSyncTime = new Date().toLocaleTimeString("ar-DZ",{hour:"2-digit",minute:"2-digit"}); if($("lastSyncTxt")) $("lastSyncTxt").textContent = lastSyncTime;
    paint();
  }catch{
    $("gmsg").textContent = "معاينة محلية";
  }
}

document.querySelectorAll("[data-sim]").forEach(btn=>{
  btn.onclick = () => { simMode=btn.dataset.sim; msgIdx=0; elapsedMs=0; document.querySelectorAll("[data-sim]").forEach(b=>b.classList.toggle("active",b===btn)); paint(); };
});
document.querySelectorAll("[data-pref]").forEach(btn=>{
  btn.classList.toggle("on", btn.dataset.pref===userPref);
  btn.onclick = () => { userPref=btn.dataset.pref; kv("dz_pref",userPref); document.querySelectorAll("[data-pref]").forEach(b=>b.classList.toggle("on",b===btn)); paint(); };
});
$("city").innerHTML = GEO.map(g=>`<option value="${g[1]}" ${g[1]===city?"selected":""}>${g[0]} · ${g[1]}</option>`).join("");
$("cmpCity").innerHTML = GEO.map(g=>`<option value="${g[1]}" ${g[1]===cmpCity?"selected":""}>${g[0]} · ${g[1]}</option>`).join("");
$("city").onchange = e => { city=e.target.value; msgIdx=0; elapsedMs=0; 
const infoModal = $("infoModal");
$("infoBtn").onclick = () => infoModal.classList.add("open");
$("closeInfoBtn").onclick = () => infoModal.classList.remove("open");
infoModal.onclick = e => { if(e.target === infoModal) infoModal.classList.remove("open"); };

let lastPointer = null;
addEventListener("pointermove", e => {
  if(e.buttons === 0 && e.pointerType === "mouse") return;
  const pt = {x:e.clientX, y:e.clientY};
  if(lastPointer){
    const spd = Math.hypot(pt.x-lastPointer.x, pt.y-lastPointer.y);
    if(spd > 8){
      for(const {r, st} of getVisibleCards()){
        if(pt.x >= r.left && pt.x <= r.right && pt.y >= r.top-24 && pt.y <= r.bottom+8){
          st.waveEnergy = Math.min(1, st.waveEnergy + 0.22);
          for(let i=0;i<st.snowBins.length;i++) st.snowBins[i] = Math.max(0, st.snowBins[i] - 1.4);
        }
      }
    }
  }
  lastPointer = pt;
});
addEventListener("pointerup", () => { lastPointer = null; });

const nameModal = $("nameModal");
function openNameModal(prefill=""){
  $("userNameInput").value = prefill;
  nameModal.classList.add("open");
  setTimeout(() => $("userNameInput").focus(), 60);
}
$("saveNameBtn").onclick = () => {
  userName = $("userNameInput").value.trim();
  kv("dz_user_name", userName);
  nameModal.classList.remove("open");
  msgIdx = 0; elapsedMs = 0; paint();
};
$("skipNameBtn").onclick = () => {
  kv("dz_name_asked", "1");
  nameModal.classList.remove("open");
};
$("editNameBtn").onclick = () => openNameModal(userName);
if(!userName && !kv("dz_name_asked")){
  kv("dz_name_asked", "1");
  openNameModal("");
}

$("likeMsgBtn").onclick = () => {
  const cur = pool[msgIdx % pool.length];
  if(!cur) return;
  if(!favMsgs.includes(cur.text)){ favMsgs.push(cur.text); kv("dz_fav_msgs", JSON.stringify(favMsgs)); }
  $("likeMsgBtn").classList.add("saved");
  $("likeMsgBtn").textContent = "💛 محفوظ";
  paint();
};
$("remindBtn").onclick = () => {
  $("remindBtn").classList.add("saved");
  $("remindBtn").textContent = "⏰ تم التذكير (1س)";
  setTimeout(() => { $("gmsg").textContent = "⏰ تذكيرك بعد ساعة: تفقد الجو والسيارة."; }, 400);
};
$("timeSlider").oninput = e => {
  timeOffsetHours = +e.target.value;
  $("simHourLabel").textContent = timeOffsetHours === 0 ? "الآن" : `+${timeOffsetHours} سا`;
  msgIdx = 0; elapsedMs = 0; paint();
};

loadWeather(); };
$("cmpCity").onchange = e => { cmpCity=e.target.value; kv("dz_cmp",cmpCity); paint(); };
$("tip").onclick = () => { msgIdx++; elapsedMs=0; showMsg(); };
$("theme").onclick = e => { const l=document.body.classList.toggle("light"); e.target.setAttribute("aria-pressed",String(l)); e.target.textContent=l?"🌙":"☀️"; };
let audioCtx, audioGain;
$("snd").onclick = e => {
  const on = e.target.getAttribute("aria-pressed")!=="true";
  e.target.setAttribute("aria-pressed",String(on));
  if(!audioCtx && on){
    audioCtx = new (window.AudioContext||window.webkitAudioContext)();
    const buf = audioCtx.createBuffer(1,audioCtx.sampleRate*2,audioCtx.sampleRate);
    const ch = buf.getChannelData(0); for(let i=0;i<ch.length;i++) ch[i]=(Math.random()*2-1)*.16;
    const src = audioCtx.createBufferSource(); src.buffer=buf; src.loop=true;
    const fl = audioCtx.createBiquadFilter(); fl.type="lowpass"; fl.frequency.value=900;
    audioGain = audioCtx.createGain(); audioGain.gain.value=.1;
    src.connect(fl).connect(audioGain).connect(audioCtx.destination); src.start();
  } else if(audioGain) audioGain.gain.value = on?.1:0;
};
$("gps").onclick = () => {
  if(!navigator.geolocation){ $("gmsg").textContent="GPS غير متاح"; return; }
  navigator.geolocation.getCurrentPosition(({coords:c})=>{
    const near=GEO.reduce((a,b)=>Math.hypot(a[2]-c.latitude,a[3]-c.longitude)<Math.hypot(b[2]-c.latitude,b[3]-c.longitude)?a:b);
    city=near[1]; $("city").value=city; loadWeather();
  }, ()=>{$("gmsg").textContent="تعذر تحديد الموقع";});
};
$("exportStoryBtn").onclick = () => {
  const g=GEO.find(e=>e[1]===city)||GEO[20], t=Math.round(data.current.temperature_2m), gr=rainGrade(data.current.weather_code,data.current.precipitation||0);
  const sc=document.createElement("canvas"); sc.width=1080; sc.height=1350; const s=sc.getContext("2d");
  s.fillStyle="#153243"; s.fillRect(0,0,1080,1350); s.fillStyle="#ffd166"; s.font="bold 42px Alexandria,sans-serif"; s.textAlign="right";
  s.fillText(`DzWeather • ${g[1]}`,980,160); s.fillStyle="#fff"; s.font="200 200px Alexandria,sans-serif"; s.fillText(`${t}°`,980,450);
  s.font="40px Alexandria,sans-serif"; s.fillText((pool[msgIdx%pool.length]||{}).text||"",980,760);
  const a=document.createElement("a"); a.download=`dzweather-${g[1]}.png`; a.href=sc.toDataURL("image/png"); a.click();
};
$("copyStoryBtn").onclick = async () => {
  const g=GEO.find(e=>e[1]===city)||GEO[20], t=Math.round(data.current.temperature_2m);
  try{ await navigator.clipboard.writeText(`${g[1]} (${t}°): ${(pool[msgIdx%pool.length]||{}).text||""}`); $("gmsg").textContent="تم النسخ"; }catch{}
};
$("nav").innerHTML = [["today","🏠","اليوم"],["week","📅","الأسبوع"],["guide","🧭","دليلي"],["passport","🪪","هويتي"]].map(([k,i,n])=>`<button data-k="${k}" aria-current="${document.body.dataset.tab===k}"><span>${i}</span>${n}</button>`).join("");
$("nav").onclick = e => { const b=e.target.closest("button"); if(!b)return; document.body.dataset.tab=b.dataset.k; $("nav").querySelectorAll("button").forEach(x=>x.setAttribute("aria-current",String(x===b))); };
setInterval(()=>{ elapsedMs+=250; if(elapsedMs>=20000){elapsedMs=0;msgIdx++;showMsg();} $("prog").style.width=(elapsedMs/20000*100)+"%"; $("timerTxt").textContent=Math.max(1,Math.ceil((20000-elapsedMs)/1000))+"ث"; },250);
loadWeather();
</script>
</body>
</html>
HTML_EOF

if [ -f app/build.gradle.kts ]; then
  sed -i 's/versionCode = [0-9]*/versionCode = 3/; s/versionName = "[^"]*"/versionName = "3.0"/' app/build.gradle.kts || true
fi

echo "✅ DzWeather 3.0 (v20) updated app/src/main/assets/index.html (demo bar removed)."
echo "Next: git add -A && git commit -m 'DzWeather 3.0 v20' && git push"
