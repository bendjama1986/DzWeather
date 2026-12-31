#!/usr/bin/env bash
# DzWeather 3.2 (v26 Background Sync & Native Notifications)
# Run inside the DzWeather repository root in GitHub Codespaces
set -euo pipefail

P="app/src/main/java/com/algeria/weather"
mkdir -p "app/src/main/assets" "$P"

# 1. Update index.html (WebView UI)
cat << 'HTML_EOF' > app/src/main/assets/index.html
<!doctype html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<title>طقس الجزائر • DzWeather 3.0 3.2</title>
<link href="https://fonts.googleapis.com/css2?family=Alexandria:wght@200;400;600;700&display=swap" rel="stylesheet">
<style>
:root{
  color-scheme:dark;
  --ink:#f8fafc;
  --ink-soft:rgba(241,245,249,.82);
  --mute:rgba(226,232,240,.68);
  --accent:#7dd3fc;
  --accent-bg:rgba(125,211,252,.18);
  --accent-ink:#082032;
  --bg-top:#0f2942;
  --bg-mid:#1e5f8a;
  --bg-bot:#081624;
  --orb1:rgba(56,189,248,.42);
  --orb2:rgba(251,191,36,.26);
  --glass-bg:rgba(255,255,255,.11);
  --glass-bg-strong:rgba(255,255,255,.17);
  --glass-border:rgba(255,255,255,.26);
  --glass-shine:rgba(255,255,255,.65);
  --glass-shadow:0 18px 40px rgba(3,10,20,.28);
  --bar-bg:rgba(10,22,38,.52);
}
body.light{
  color-scheme:light;
  --ink:#0c2233;
  --ink-soft:rgba(12,34,51,.84);
  --mute:rgba(12,34,51,.64);
  --accent:#0284c7;
  --accent-bg:rgba(2,132,199,.14);
  --accent-ink:#ffffff;
  --glass-bg:rgba(255,255,255,.52);
  --glass-bg-strong:rgba(255,255,255,.72);
  --glass-border:rgba(255,255,255,.78);
  --glass-shine:rgba(255,255,255,.98);
  --glass-shadow:0 14px 32px rgba(12,34,51,.12);
  --bar-bg:rgba(255,255,255,.68);
}
*{box-sizing:border-box;margin:0}
body{
  font-family:Alexandria,system-ui,sans-serif;
  background:linear-gradient(165deg, var(--bg-top) 0%, var(--bg-mid) 48%, var(--bg-bot) 100%);
  color:var(--ink);
  min-height:100vh;
  padding-bottom:104px;
  padding-top:env(safe-area-inset-top,0px);
  overflow-x:hidden;
  transition:background .7s ease, color .35s ease;
}

/* كرات إضاءة محيطية خلف الزجاج لإظهار الانكسار الحقيقي لـ Liquid Glass */
.ambient-bg{position:fixed;inset:0;z-index:0;pointer-events:none;overflow:hidden}
.orb{position:absolute;border-radius:50%;filter:blur(56px);opacity:.85;animation:floatOrb 14s ease-in-out infinite alternate}
.orb.o1{width:280px;height:280px;top:-40px;right:-60px;background:var(--orb1)}
.orb.o2{width:260px;height:260px;bottom:14%;left:-70px;background:var(--orb2);animation-delay:-5s}
.orb.o3{width:200px;height:200px;top:46%;right:10%;background:var(--orb1);opacity:.45;animation-delay:-9s}
@keyframes floatOrb{from{transform:translate(0,0) scale(1)}to{transform:translate(18px,-24px) scale(1.12)}}

#weatherCanvas{position:fixed;inset:0;width:100%;height:100%;pointer-events:none;z-index:40}
main{max-width:460px;margin:auto;position:relative;z-index:2}
button,select{font:inherit;color:inherit;cursor:pointer}

/* المشهد العلوي للولاية */
#stage{
  position:relative;height:344px;border-radius:0 0 40px 40px;overflow:hidden;
  border-bottom:1.5px solid var(--glass-shine);
  box-shadow:0 22px 48px rgba(0,0,0,.24);
}
#scene{width:100%;height:100%;display:block}
.stage-veil{
  position:absolute;inset:0;pointer-events:none;
  background:linear-gradient(180deg,rgba(0,0,0,.18) 0%,transparent 38%,rgba(0,0,0,.24) 100%);
}
.bar{position:absolute;top:12px;inset-inline:12px;display:flex;gap:7px;z-index:30}
.bar label{flex:1;min-width:0}
.bar select,.bar button{
  border:1px solid var(--glass-shine);border-radius:99px;
  background:var(--bar-bg);color:var(--ink);
  backdrop-filter:blur(20px) saturate(160%);-webkit-backdrop-filter:blur(20px) saturate(160%);
  height:40px;padding:0 12px;font-size:13px;width:100%;
  box-shadow:inset 0 1px 1px rgba(255,255,255,.45), 0 6px 16px rgba(0,0,0,.14);
}
body:not(.light) .bar select,body:not(.light) .bar button{color:#fff}
.bar button{width:40px;padding:0;flex:0 0 40px;display:grid;place-items:center}
.bar button[aria-pressed=true]{background:var(--accent);color:var(--accent-ink);font-weight:700;border-color:var(--accent)}
.spin{animation:sp .8s linear infinite}
@keyframes sp{to{transform:rotate(360deg)}}

.meta-strip{position:absolute;top:60px;inset-inline:14px;display:flex;justify-content:center;gap:6px;flex-wrap:wrap;z-index:25}
.chip-pill{
  font-size:10.6px;padding:4px 10px;border-radius:99px;
  background:rgba(8,20,34,.36);color:#f8fafc;backdrop-filter:blur(14px);
  border:1px solid rgba(255,255,255,.32);
}
.now{position:absolute;top:96px;inset-inline:0;text-align:center;color:#fff;text-shadow:0 4px 22px rgba(0,0,0,.38);z-index:25}
#temp{font-size:82px;font-weight:200;line-height:1.02;direction:ltr}
#label{font-size:15.5px;font-weight:600}
#hl{font-size:12px;opacity:.92;margin-top:4px}
.delta-pill{
  display:inline-flex;align-items:center;gap:4px;font-size:11px;padding:4px 12px;
  border-radius:99px;background:rgba(255,255,255,.18);border:1px solid rgba(255,255,255,.45);
  color:#fff;margin-top:7px;backdrop-filter:blur(12px);
}
#gmsg{display:block;text-align:center;font-size:11.5px;color:var(--ink-soft);padding:6px 12px;min-height:24px}

.alert-banner{
  margin:0 14px 10px;padding:10px 14px;border-radius:18px;font-size:12px;font-weight:600;
  background:rgba(251,191,36,.2);border:1px solid rgba(251,191,36,.5);
  backdrop-filter:blur(16px);display:none;
}
.lab-bar{
  margin:0 14px 12px;padding:8px 10px;border-radius:18px;
  display:flex;align-items:center;justify-content:space-between;gap:6px;flex-wrap:wrap;
  background:var(--glass-bg);border:1px dashed var(--accent);
  backdrop-filter:blur(16px);font-size:11px;
}
.lab-tag{color:var(--accent);font-weight:700}
.lab-btns{display:flex;gap:5px;flex-wrap:wrap}
.lab-btn{
  border:1px solid var(--glass-border);background:var(--glass-bg);
  border-radius:99px;padding:4px 9px;font-size:10.8px;font-weight:600;color:var(--ink);
}
.lab-btn.active{background:var(--accent);color:var(--accent-ink);border-color:var(--accent)}

[data-p]{display:none;padding:0 18px}
body[data-tab=today] [data-p=today],
body[data-tab=week] [data-p=week],
body[data-tab=guide] [data-p=guide],
body[data-tab=passport] [data-p=passport]{display:grid;gap:20px}
body:not([data-tab=today]) #stage{height:218px}
body:not([data-tab=today]) #temp{font-size:52px}

/* Liquid Glass ناعم واحترافي: حواف شعرية شفافة + انسيابية بدون خشونة */
.g{
  position:relative;overflow:visible;
  background:linear-gradient(150deg, rgba(255,255,255,.14) 0%, rgba(255,255,255,.06) 52%, rgba(255,255,255,.02) 100%);
  backdrop-filter:blur(28px) saturate(185%);
  -webkit-backdrop-filter:blur(28px) saturate(185%);
  border:0.5px solid rgba(255,255,255,.15);
  border-top:1px solid rgba(255,255,255,.30);
  border-radius:26px;padding:18px 20px;
  box-shadow:
    0 14px 34px rgba(0,0,0,.15),
    inset 0 1px 0 rgba(255,255,255,.22);
}
body.light .g{
  background:linear-gradient(150deg, rgba(255,255,255,.68) 0%, rgba(255,255,255,.42) 60%, rgba(255,255,255,.28) 100%);
  border:0.5px solid rgba(255,255,255,.65);
  border-top:1px solid rgba(255,255,255,.92);
  box-shadow:0 12px 28px rgba(12,34,51,.08), inset 0 1px 0 rgba(255,255,255,.85);
}
.g::before{
  content:"";position:absolute;inset:0;border-radius:26px;pointer-events:none;z-index:0;
  background:linear-gradient(130deg,rgba(255,255,255,.14) 0%,transparent 40%,rgba(255,255,255,.04) 100%);
}
.g > *{position:relative;z-index:2}

.tip{display:flex;flex-direction:column;gap:12px;text-align:start;margin-top:-4px;width:100%}
.tip-top{display:flex;justify-content:space-between;align-items:center;width:100%}
.tag-kind{font-size:11px;font-weight:700;padding:4px 11px;border-radius:99px;background:var(--accent-bg);color:var(--accent);border:1px solid rgba(255,255,255,.2)}
#say{display:block;font-size:14.6px;line-height:1.78;font-weight:600;color:var(--ink)}
.prog-track{width:100%;height:4px;border-radius:99px;background:rgba(255,255,255,.18);overflow:hidden}
.prog-fill{height:100%;width:0%;background:linear-gradient(90deg,var(--accent),#ffffff)}

.msg-actions{display:flex;gap:8px;flex-wrap:nowrap;justify-content:flex-start;margin-top:2px;width:100%}
.act-chip{
  border:0.5px solid rgba(255,255,255,.18);background:rgba(255,255,255,.08);
  border-radius:99px;padding:6px 12px;font-size:11px;font-weight:600;color:var(--ink-soft);
  white-space:nowrap;
}
.act-chip.saved{background:var(--accent);color:var(--accent-ink);border-color:var(--accent)}

.time-slider-wrap{display:grid;gap:8px}
.time-slider-top{display:flex;justify-content:space-between;align-items:center;font-size:12px;color:var(--ink-soft)}
.time-slider-top b{color:var(--accent)}
input[type=range].dz-slider{width:100%;accent-color:var(--accent);cursor:pointer}

.stats{display:grid;grid-template-columns:repeat(3,1fr);text-align:center;font-size:11.5px;color:var(--mute)}
.stats b{display:block;color:var(--ink);font-size:18.5px;margin-top:3px}
.stats span+span{border-inline-start:1px solid var(--glass-border)}

.sea-card{display:flex;justify-content:space-between;align-items:center;gap:12px}
.sea-wave{font-size:28px;font-weight:700;color:var(--accent);direction:ltr}
.wear{display:flex;gap:12px;align-items:center}.wear span{font-size:28px}
.wear small{display:block;color:var(--mute);font-size:11px}

.evening-banner{
  padding:12px 14px;border-radius:20px;
  background:var(--accent-bg);border:1px solid var(--glass-border);
  backdrop-filter:blur(16px);font-size:12.2px;line-height:1.65;display:none;color:var(--ink);
}
.msg-body-row{display:flex;gap:12px;align-items:center;width:100%}
.msg-ico-badge{
  flex:0 0 48px;width:48px;height:48px;border-radius:16px;
  display:grid;place-items:center;font-size:24px;
  background:linear-gradient(145deg,rgba(255,255,255,.28),rgba(255,255,255,.08));
  border:1px solid rgba(255,255,255,.42);
  box-shadow:inset 0 1px 1px rgba(255,255,255,.55), 0 8px 18px rgba(0,0,0,.14);
}
.mood-grid{display:grid;grid-template-columns:1fr 1fr;gap:14px;align-items:stretch}
.mood-card{
  padding:16px;border-radius:24px;
  display:flex;flex-direction:column;justify-content:space-between;gap:8px;
  min-height:114px;text-align:start;
}
.mood-head{display:flex;align-items:center;gap:8px}
.mood-ico{
  width:30px;height:30px;border-radius:10px;flex:0 0 30px;
  display:grid;place-items:center;font-size:15px;
  background:var(--accent-bg);border:1px solid rgba(255,255,255,.25);
}
.mood-card small{color:var(--mute);font-size:11px;font-weight:600}
.mood-card b{font-size:13.2px;color:var(--ink);line-height:1.45}
.mood-card em{font-style:normal;font-size:10.8px;color:var(--ink-soft);line-height:1.45;opacity:.9}

.hours{display:flex;overflow-x:auto;gap:8px;padding:10px;scrollbar-width:none}
.hours::-webkit-scrollbar{display:none}
.hours div{flex:0 0 64px;text-align:center;border-radius:18px;padding:10px 4px;font-size:11.5px;background:var(--glass-bg);color:var(--ink)}
.hours div:first-child{background:var(--accent);color:var(--accent-ink);font-weight:700}
.hours span{display:block;font-size:20px;margin:5px 0}

#days{display:grid;gap:9px;padding:12px}
.day{
  display:grid;grid-template-columns:84px 36px 32px 1fr 32px;gap:10px;align-items:center;
  padding:11px 12px;border-radius:18px;font-size:13px;color:var(--ink);
  background:linear-gradient(145deg,rgba(255,255,255,.15),rgba(255,255,255,.04));
  border:0.5px solid rgba(255,255,255,.14);
  box-shadow:inset 0 1px 0 rgba(255,255,255,.30);
}
.day:first-child{
  background:linear-gradient(145deg,var(--accent-bg),rgba(255,255,255,.10));
  border-color:rgba(255,255,255,.42);
}
.day-name{display:grid;gap:2px}
.day-name b{font-size:13px}
.day-name small{font-size:10px;color:var(--mute)}
.day-ico{
  width:34px;height:34px;border-radius:12px;display:grid;place-items:center;font-size:18px;
  background:rgba(255,255,255,.12);border:1px solid rgba(255,255,255,.22);
}
.day-min{color:var(--mute);font-size:12px;text-align:center;direction:ltr}
.day-max{font-weight:700;font-size:13px;text-align:center;direction:ltr}
.day i{height:6px;border-radius:99px;background:rgba(255,255,255,.16);position:relative;display:block;overflow:hidden}
.day u{position:absolute;inset-block:0;border-radius:99px;background:linear-gradient(to left,var(--accent),#fbbf24);box-shadow:0 0 8px var(--accent)}

.guide-hero{
  display:flex;align-items:center;gap:12px;
  border-inline-start:4px solid var(--accent);
}
.guide-hero-ico{
  width:46px;height:46px;border-radius:16px;flex:0 0 46px;
  display:grid;place-items:center;font-size:24px;
  background:var(--accent-bg);border:1px solid rgba(255,255,255,.28);
}
.guide-hero small{display:block;font-size:11px;color:var(--mute);margin-bottom:2px}
.guide-hero b{display:block;font-size:14px;color:var(--ink);line-height:1.55}

.guide-list{display:grid;gap:10px}
.g-item{
  display:grid;gap:8px;padding:14px;border-radius:22px;cursor:pointer;
  background:linear-gradient(145deg,rgba(255,255,255,.16),rgba(255,255,255,.05));
  border:0.5px solid rgba(255,255,255,.15);
  border-top:1px solid rgba(255,255,255,.28);
  box-shadow:inset 0 1px 0 rgba(255,255,255,.32), 0 8px 20px rgba(0,0,0,.10);
}
.g-item-top{display:flex;align-items:center;justify-content:space-between;gap:10px}
.g-item-left{display:flex;align-items:center;gap:10px}
.g-item-ico{
  width:38px;height:38px;border-radius:13px;flex:0 0 38px;
  display:grid;place-items:center;font-size:19px;
  background:rgba(255,255,255,.14);border:0.5px solid rgba(255,255,255,.15);
}
.g-item-title b{display:block;font-size:13.8px;color:var(--ink)}
.g-item-title small{display:block;font-size:11px;color:var(--mute);margin-top:1px}
.g-badge{
  font-size:11px;font-weight:700;padding:4px 10px;border-radius:99px;
  background:color-mix(in srgb, var(--k) 22%, transparent);
  color:var(--k);border:1px solid color-mix(in srgb, var(--k) 50%, transparent);
  white-space:nowrap;
}
.g-item-tip{
  font-size:11.8px;color:var(--ink-soft);line-height:1.55;
  padding-top:8px;border-top:1px solid rgba(255,255,255,.14);
}

.solar-grid{display:grid;grid-template-columns:repeat(3,1fr);gap:8px;text-align:center}
.solar-cell{
  padding:11px 6px;border-radius:18px;
  background:rgba(255,255,255,.09);border:0.5px solid rgba(255,255,255,.14);
  display:grid;gap:3px;
}
.solar-cell span{font-size:18px}
.solar-cell small{font-size:10px;color:var(--mute)}
.solar-cell b{font-size:12.5px;color:var(--ink)}

.passport-card{
  border-radius:28px;padding:18px;
  background:linear-gradient(145deg,rgba(255,255,255,.24),rgba(15,35,58,.62));
  border:1.3px solid var(--glass-shine);backdrop-filter:blur(24px);color:#fff;display:grid;gap:10px;
}
.passport-quote{font-size:13.5px;line-height:1.7;background:rgba(255,255,255,.15);border-radius:16px;padding:12px}
.compare-row{display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:10px}
.cmp-box{background:var(--glass-bg);border:1px solid var(--glass-border);border-radius:18px;padding:12px;text-align:center}
.radar-box,.fav-box{margin-top:10px;padding:12px;border-radius:18px;background:var(--glass-bg);border:1px solid var(--glass-border);font-size:12.2px;line-height:1.7;color:var(--ink-soft)}
.pref-bar{display:flex;gap:6px;flex-wrap:wrap;margin-top:8px}
.pref-chip{border:1px solid var(--glass-border);background:var(--glass-bg);border-radius:99px;padding:5px 11px;font-size:11px;font-weight:600;color:var(--ink)}
.pref-chip.on{background:var(--accent);color:var(--accent-ink);border-color:var(--accent)}

nav{
  position:fixed;bottom:0;inset-inline:0;z-index:35;display:flex;justify-content:center;
  background:var(--bar-bg);backdrop-filter:blur(24px) saturate(160%);-webkit-backdrop-filter:blur(24px) saturate(160%);
  border-top:1px solid var(--glass-border);padding-bottom:env(safe-area-inset-bottom,0px);
}
nav button{flex:1;max-width:115px;background:none;border:0;padding:10px 0;font-size:11px;color:var(--mute)}
nav button span{display:block;font-size:19px}
nav button[aria-current=true]{color:var(--accent);font-weight:700}

.info-modal,.name-modal{
  position:fixed;inset:0;z-index:85;display:none;align-items:center;justify-content:center;
  padding:20px;background:rgba(4,12,22,.62);backdrop-filter:blur(12px);
}
.info-modal.open,.name-modal.open{display:flex}
.info-sheet,.name-sheet{
  width:100%;max-width:360px;border-radius:28px;padding:20px;
  background:linear-gradient(155deg,rgba(255,255,255,.26),rgba(14,34,54,.88));
  border:1.3px solid var(--glass-shine);backdrop-filter:blur(24px);color:#fff;
  display:grid;gap:12px;box-shadow:0 24px 56px rgba(0,0,0,.38);
}
.name-sheet{text-align:center}
body.light .info-sheet,body.light .name-sheet{background:linear-gradient(155deg,rgba(255,255,255,.94),rgba(226,242,248,.94));color:var(--ink)}
.info-head{display:flex;justify-content:space-between;align-items:center}
.info-close{border:1px solid var(--glass-border);background:var(--glass-bg);border-radius:99px;width:32px;height:32px;font-size:14px}
.info-row{padding:11px 13px;border-radius:16px;background:var(--glass-bg);border:1px solid var(--glass-border);font-size:12.5px;line-height:1.7}
.info-row small{display:block;color:var(--mute);font-size:11px}
.name-input{
  width:100%;padding:12px 14px;border-radius:16px;border:1px solid var(--glass-border);
  background:var(--glass-bg-strong);color:var(--ink);text-align:center;font-size:15px;outline:none;
}
.sway{transform-box:fill-box;transform-origin:bottom center;animation:sw 5s ease-in-out infinite alternate}
@keyframes sw{from{transform:rotate(-2deg)}to{transform:rotate(2deg)}}
</style>
</head>
<body data-tab="today">
<div class="ambient-bg"><div class="orb o1"></div><div class="orb o2"></div><div class="orb o3"></div></div>
<canvas id="weatherCanvas"></canvas>
<main>
  <div id="stage">
    <svg id="scene" viewBox="0 0 400 260" preserveAspectRatio="xMidYMax slice"></svg>
    <div class="stage-veil"></div>
    <div class="bar">
      <label><select id="city" aria-label="الولاية"></select></label>
      <button id="refreshBtn" title="تحديث الآن">🔄</button>
      <button id="gps" title="أقرب ولاية">📍</button>
      <button id="notifBtn" aria-pressed="false" title="تنبيهات الجو">🔔</button>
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

<div data-p="today">
    <button class="g tip" id="tip">
      <div class="tip-top">
        <span class="tag-kind" id="msgKind">محلي</span>

      </div>
      <div class="msg-body-row">
        <div class="msg-ico-badge" id="msgIco">🌙</div>
        <div style="flex:1;min-width:0">
          <span id="say">جاري تحضير ميساج الجو...</span>
          <small style="display:block;font-size:11px;color:var(--mute);margin-top:4px">اضغط للتبديل</small>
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

    <section class="evening-banner" id="eveningBrief"></section>

    <section class="mood-grid">
      <div class="g mood-card">
        <div class="mood-head"><span class="mood-ico">🍲</span><small>ماكلة الوقت</small></div>
        <b id="foodMood">تيزانة خفيفة</b>
        <em id="foodNote">مناسبة لليل</em>
      </div>
      <div class="g mood-card">
        <div class="mood-head"><span class="mood-ico">🚘</span><small>الطوموبيل والزجاج</small></div>
        <b id="carCare">زجاج صافي</b>
        <em id="carNote">تفقد المساحات</em>
      </div>
      <div class="g mood-card">
        <div class="mood-head"><span class="mood-ico">⏱️</span><small>أحسن وقت نشاط</small></div>
        <b id="bestWindow">راحة الليل</b>
        <em id="windowNote">تأجيل المشاوير</em>
      </div>
      <div class="g mood-card">
        <div class="mood-head"><span class="mood-ico">⚡</span><small>اقتصاد الدار</small></div>
        <b id="homeEco">تهوية ذكية</b>
        <em id="ecoNote">توفير الطاقة</em>
      </div>
    </section>

    <section class="g hours" id="hours"></section>
  </div>

  <div data-p="week"><section class="g" id="days"></section></div>

  <div data-p="guide">
    <section class="g guide-hero">
      <div class="guide-hero-ico" id="guideHeroIco">🧭</div>
      <div>
        <small>خلاصة دليلك اليوم</small>
        <b id="guideSummary">جاري تحليل أنسب الأنشطة لحالة الجو...</b>
      </div>
    </section>
    <section class="guide-list" id="idx"></section>
    <section class="g" style="padding:12px">
      <div class="solar-grid">
        <div class="solar-cell"><span>🌅</span><small>الشروق / الغروب</small><b id="c3">--:-- / --:--</b></div>
        <div class="solar-cell"><span>🌾</span><small>الفصل</small><b id="c1">--</b></div>
        <div class="solar-cell"><span>ⵣ</span><small>التقويم الأمازيغي</small><b id="c2">--</b></div>
      </div>
    </section>
  </div>

  <div data-p="passport">
    <section class="passport-card" id="passportCard"></section>
    <section class="g">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b>⚖️ مقارنة ولايتين</b>
        <select id="cmpCity" style="background:var(--glass-bg);border:1px solid var(--glass-border);border-radius:12px;padding:6px 10px;font-size:12px"></select>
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
        <b>Open-Meteo API</b> — تحديث تلقائي كل 15 دقيقة وعند العودة للتطبيق.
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
        <small>آخر مزامنة للبيانات والويدجت</small>
        <b id="lastSyncTxt">جاري المزامنة...</b>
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
let lastFetchMs = 0;
let lastDeckKey = "";
let msgDeck = [];
let msgCursor = 0;
let elapsedMs = 0;

let data = {
  current:{temperature_2m:14,apparent_temperature:13,relative_humidity_2m:80,wind_speed_10m:10,weather_code:2,precipitation:0,time:new Date().toISOString().slice(0,13)+":00"},
  hourly:{time:Array.from({length:8},(_,i)=>new Date(Date.now()+i*3600e3).toISOString().slice(0,16)),temperature_2m:[14,13,12,12,11,11,10,10],weather_code:[2,2,3,3,2,1,1,0]},
  daily:{time:Array.from({length:7},(_,i)=>new Date(Date.now()+i*86400e3).toISOString().slice(0,10)),weather_code:[2,61,3,1,0,2,3],temperature_2m_max:[17,15,17,18,19,18,17],temperature_2m_min:[10,11,9,8,9,10,11],sunrise:[new Date().toISOString().slice(0,11)+"07:45"],sunset:[new Date().toISOString().slice(0,11)+"17:35"]}
};

/* =========================================================
   1. ألوان متناسقة مع التباين النصي داخل الإطارات الزجاجية
   ========================================================= */
function applyHarmoniousTheme(terrain, hour){
  const r = document.body.style;
  const isNight = hour < 6 || hour >= 20;
  const isSunset = hour >= 17 && hour < 20;
  const isLight = document.body.classList.contains("light");

  if(terrain === "south"){
    r.setProperty("--bg-top", isNight ? "#331b12" : isSunset ? "#b84a27" : "#c87d28");
    r.setProperty("--bg-mid", isNight ? "#63361c" : isSunset ? "#e07a3f" : "#e3a84f");
    r.setProperty("--bg-bot", isNight ? "#1a0d08" : "#7c4717");
    r.setProperty("--orb1", "rgba(251,191,36,.42)");
    r.setProperty("--orb2", "rgba(249,115,22,.32)");
    r.setProperty("--accent", isLight ? "#b45309" : "#fde68a");
    r.setProperty("--accent-bg", isLight ? "rgba(180,83,9,.14)" : "rgba(253,230,138,.18)");
    r.setProperty("--accent-ink", isLight ? "#ffffff" : "#2b1605");
  } else if(terrain === "rock"){
    r.setProperty("--bg-top", isNight ? "#1b2845" : isSunset ? "#5b3b6b" : "#355c7d");
    r.setProperty("--bg-mid", isNight ? "#344e78" : isSunset ? "#a85d72" : "#6c92b3");
    r.setProperty("--bg-bot", isNight ? "#0e1526" : "#213a52");
    r.setProperty("--orb1", "rgba(147,197,253,.40)");
    r.setProperty("--orb2", "rgba(196,181,253,.28)");
    r.setProperty("--accent", isLight ? "#1d4ed8" : "#bae6fd");
    r.setProperty("--accent-bg", isLight ? "rgba(29,78,216,.13)" : "rgba(186,230,253,.18)");
    r.setProperty("--accent-ink", isLight ? "#ffffff" : "#0b1e36");
  } else {
    r.setProperty("--bg-top", isNight ? "#0f2c4c" : isSunset ? "#8c3f58" : "#0b6e8a");
    r.setProperty("--bg-mid", isNight ? "#1e597c" : isSunset ? "#d97b54" : "#2aa8be");
    r.setProperty("--bg-bot", isNight ? "#08182b" : "#0a465c");
    r.setProperty("--orb1", "rgba(56,189,248,.44)");
    r.setProperty("--orb2", "rgba(103,232,249,.28)");
    r.setProperty("--accent", isLight ? "#0369a1" : "#a5f3fc");
    r.setProperty("--accent-bg", isLight ? "rgba(3,105,161,.13)" : "rgba(165,243,252,.18)");
    r.setProperty("--accent-ink", isLight ? "#ffffff" : "#062533");
  }
}

/* =========================================================
   2. مشهد SVG تفصيلي متناغم للولاية (بحر/رمل/جبال + سماء + نجوم/سحب)
   ========================================================= */
function renderScene(g, grade, hour){
  const terrain = g[4];
  const isNight = hour < 6 || hour >= 20;
  const isSunset = hour >= 17 && hour < 20;

  const skyTop = terrain==="south" ? (isNight?"#24110b":isSunset?"#9a3412":"#b45309")
               : terrain==="rock"  ? (isNight?"#131c33":isSunset?"#4c1d4f":"#2c5282")
               :                     (isNight?"#0b1f3a":isSunset?"#7c2d49":"#0369a1");
  const skyBot = terrain==="south" ? (isNight?"#5c3118":isSunset?"#f59e0b":"#fcd34d")
               : terrain==="rock"  ? (isNight?"#334e73":isSunset?"#f472b6":"#93c5fd")
               :                     (isNight?"#1d5575":isSunset?"#fb923c":"#67e8f9");

  const stars = isNight ? `
    <g fill="#fff" opacity=".75">
      <circle cx="48" cy="36" r="1.2"/><circle cx="112" cy="24" r="1.5"/><circle cx="174" cy="48" r="1"/>
      <circle cx="238" cy="28" r="1.4"/><circle cx="288" cy="54" r="1.1"/><circle cx="82" cy="68" r=".9"/>
    </g>` : "";

  const celestial = isNight
    ? `<circle cx="330" cy="48" r="20" fill="#fef9c3" opacity=".92"/><circle cx="338" cy="43" r="17" fill="${skyTop}" opacity=".92"/>`
    : `<circle cx="330" cy="50" r="36" fill="#fef08a" opacity=".22"/><circle cx="330" cy="50" r="20" fill="#fef9c3" opacity=".95"/>`;

  const clouds = grade.type==="rain" || grade.type==="snow"
    ? `<g fill="#e2e8f0" opacity=".32"><ellipse cx="105" cy="64" rx="56" ry="18"/><ellipse cx="230" cy="52" rx="68" ry="20"/><ellipse cx="320" cy="74" rx="48" ry="15"/></g>`
    : `<g fill="#ffffff" opacity=".18"><ellipse cx="95" cy="68" rx="44" ry="12"/><ellipse cx="255" cy="58" rx="52" ry="14"/></g>`;

  let landscape = "";
  if(terrain === "south"){
    landscape = `
      <path d="M0 176 Q90 144 195 170 T400 158 V260 H0 Z" fill="url(#duneBack)"/>
      <path d="M0 198 Q125 164 250 196 T400 184 V260 H0 Z" fill="url(#duneMid)"/>
      <path d="M0 222 Q160 202 310 226 T400 218 V260 H0 Z" fill="url(#duneFront)"/>
      <g class="sway" opacity=".92">
        <path d="M58 210 Q66 164 62 126" stroke="#5c3a1e" stroke-width="5.5" fill="none" stroke-linecap="round"/>
        <path d="M62 126 Q34 114 18 134 M62 126 Q90 112 108 132 M62 126 Q42 102 68 96 M62 126 Q80 100 94 112" stroke="#1f6f43" stroke-width="3.8" fill="none" stroke-linecap="round"/>
      </g>`;
  } else if(terrain === "rock"){
    landscape = `
      <polygon points="-10,260 85,126 195,260" fill="url(#mtnBack)"/>
      <polygon points="115,260 245,92 380,260" fill="url(#mtnMid)"/>
      <polygon points="240,260 355,134 430,260" fill="url(#mtnFront)"/>
      <path d="M245 92 L224 122 L240 116 L252 126 L266 118 Z" fill="#ffffff" opacity="${grade.type==='snow'?'.85':'.28'}"/>
      <path d="M0 222 Q190 200 400 224 V260 H0 Z" fill="rgba(12,24,40,.42)"/>`;
  } else {
    landscape = `
      <path d="M0 166 Q95 124 205 162 T400 156 V260 H0 Z" fill="url(#hillBack)"/>
      <path d="M0 186 Q75 162 170 192 L220 260 H0 Z" fill="url(#hillFront)"/>
      <path d="M155 186 H400 V260 H155 Z" fill="url(#seaGrad)"/>
      <g stroke="#e0f2fe" stroke-width="1.5" stroke-linecap="round" opacity=".45">
        <path d="M195 202 Q235 198 275 202"/><path d="M245 218 Q295 214 345 218"/><path d="M210 236 Q260 232 315 236"/>
      </g>
      <g class="sway">
        <path d="M46 196 V154" stroke="#4a2e19" stroke-width="4.5"/>
        <circle cx="46" cy="148" r="16" fill="#1b6b45"/><circle cx="56" cy="154" r="12" fill="#238254"/>
      </g>`;
  }

  $("scene").innerHTML = `
    <defs>
      <linearGradient id="skyG" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="${skyTop}"/><stop offset="100%" stop-color="${skyBot}"/></linearGradient>
      <linearGradient id="duneBack" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#d98a3c"/><stop offset="100%" stop-color="#9a5520"/></linearGradient>
      <linearGradient id="duneMid" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#eab354"/><stop offset="100%" stop-color="#b46924"/></linearGradient>
      <linearGradient id="duneFront" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#f5c973"/><stop offset="100%" stop-color="#c2782c"/></linearGradient>
      <linearGradient id="mtnBack" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#64748b"/><stop offset="100%" stop-color="#334155"/></linearGradient>
      <linearGradient id="mtnMid" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#475569"/><stop offset="100%" stop-color="#1e293b"/></linearGradient>
      <linearGradient id="mtnFront" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#334155"/><stop offset="100%" stop-color="#0f172a"/></linearGradient>
      <linearGradient id="hillBack" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#1f7a5a"/><stop offset="100%" stop-color="#114d3a"/></linearGradient>
      <linearGradient id="hillFront" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#278c66"/><stop offset="100%" stop-color="#14533c"/></linearGradient>
      <linearGradient id="seaGrad" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="#0ea5c6"/><stop offset="100%" stop-color="#074f6e"/></linearGradient>
    </defs>
    <rect width="400" height="260" fill="url(#skyG)"/>
    ${stars}${celestial}${clouds}${landscape}`;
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
   3. فيزياء المطر والثلج والتصادم مع الإطارات والشريط السفلي
   ========================================================= */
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
    st = {water:0, waveEnergy:0, snowBins:new Array(bins).fill(0), bumps:Array.from({length:bins},()=>0.55+Math.random()*0.65)};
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
    const a = -Math.PI*(0.15+Math.random()*0.7), spd = 1.6+Math.random()*3.0;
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
  const fillH = st.water * Math.min(r.height*.42, 62), topY = r.bottom - fillH;
  ctx.save(); ctx.beginPath(); ctx.roundRect(r.left,r.top,r.width,r.height,28); ctx.clip();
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

/* =========================================================
   4. محرك رسائل عشوائي غير مكرر (Fisher-Yates Deck)
   ========================================================= */
function shuffleDeck(arr){
  const a = arr.slice();
  for(let i=a.length-1; i>0; i--){
    const j = Math.floor(Math.random() * (i + 1));
    [a[i], a[j]] = [a[j], a[i]];
  }
  return a;
}

function buildSmartDeck(g, c, grade, now){
  const [,name,,lon,terrain,dKey,isCoastal] = g;
  const temp = Math.round(c.temperature_2m);
  const hum = Math.round(c.relative_humidity_2m);
  const wind = Math.round(c.wind_speed_10m);
  const h = now.getHours();
  const month = now.getMonth()+1;
  const season = month<=2||month===12?"الشتاء":month<=5?"الربيع":month<=8?"الصيف":"الخريف";
  const slot = (h>=21||h<5)?"night":h<11?"morning":h<17?"noon":"evening";
  const dName = DIALECT[dKey];
  const prefix = userName ? `يا ${userName}، ` : "";

  const deckKey = `${name}_${slot}_${grade.type}_${temp>=35?"hot":temp<=11?"cold":"mild"}_${userName}`;
  if(deckKey === lastDeckKey && msgDeck.length) return;
  lastDeckKey = deckKey;

  const items = [];
  // رسائل الوقت الفعلي بلا تناقض
  if(slot === "night"){
    items.push(
      {kind:"سهرة • "+dName, ico:"🌙", text:`${prefix}راهي ${h}:00 في ${name} (${temp}°)، وقت راحة وتيزانة خفيفة بعيد على القهوة.`},
      {kind:"سكينة • ليل", ico:"📖", text:`قبل ما ترقد في ${name}، آية الكرسي وخاتمة البقرة أمان وراحة للبال.`},
      {kind:"نوم • "+season, ico:"🛌", text:`${temp}° هذا الليل في ${name}؛ غطّي روحك مليح وخلي منفذ صغير للهوا.`},
      {kind:"هدوء • دار", ico:"🕯️", text:`خفّف الضو في ${name} وريّح عينيك، غدوة نهار جديد بإذن الله.`},
      {kind:"تجهيز • غدوة", ico:"🧥", text:`${prefix}وجد حوايجك من الليل في ${name} باه تصبح مرتاح بلا جرية.`}
    );
    if(isCoastal) items.push({kind:"بحر الليل", ico:"🌊", text:`الموج في ${name} هادي في الظلمة، القعدة في الدار أدفى وأزين.`});
  } else if(slot === "morning"){
    items.push(
      {kind:"صباح • "+dName, ico:"☀️", text:`صباح النور ${userName?("يا "+userName):""} في ${name} (${temp}°)، كاس ماء ودعاء يفتحو النهار.`},
      {kind:"طريق الصباح", ico:"🚗", text:`في ${name} الصباح، سوق بعقلك وخلي مسافة أمان في الدورات.`},
      {kind:"ورد الصباح", ico:"📖", text:`ورد خفيف من القرآن في ${name} يعطي بركة وسكينة ليومك.`},
      {kind:"نشاط • "+season, ico:"👟", text:`الهوا الصباحي في ${name} نقي، فرصة مليحة للمشي ولا التهوية.`}
    );
  } else if(slot === "noon"){
    items.push(
      {kind:"قايلة • "+dName, ico:"⛅", text:`${prefix}في ${name} الآن ${temp}°، نظّم مشاويرك على حساب الجو.`},
      {kind:"ترطيب • صحة", ico:"💧", text:`اشرب الماء بانتظام في ${name} حتى ولو ما حسيتش بالعطش.`},
      {kind:"تهوية • دار", ico:"🪟", text:`خمس دقايق تهوية وقت القايلة في ${name} تبدّل هوا الدار كامل.`}
    );
  } else {
    items.push(
      {kind:"عشية • "+dName, ico:"🌇", text:`${prefix}العشية في ${name} (${temp}°)، الإضاءة شابة والجو يبدأ يبرد.`},
      {kind:"غروب • ذوق", ico:"🍵", text:`لويزة ولا أتاي خفيف في ${name} يليقو مع هاد التوقيت.`},
      {kind:"رجعة • طريق", ico:"🚘", text:`وقت الرجعة في ${name}، رد بالك من الزحمة وتبدّل الإضاءة.`}
    );
  }

  // رسائل الظواهر الفعلية
  if(grade.type === "rain"){
    items.push(
      {kind:"مطر • "+dName, ico:"🌧️", text:`النوّ تصب في ${name} (${temp}°)، شعل الأضواء ونقص الفيتاس.`},
      {kind:"مطر • دار", ico:"☔", text:`المطر خير وبركة في ${name}، تفقد القش والطيقان قبل ما تزيد.`},
      {kind:"طريق مبللة", ico:"🛞", text:`الأرض تزلق في ${name} مع أول المطر، الفرانات بالعقل.`}
    );
  } else if(grade.type === "snow"){
    items.push(
      {kind:"ثلوج • "+dName, ico:"❄️", text:`الثلج حاضر في ${name} (${temp}°)، حذار من الجليد في المنعرجات.`},
      {kind:"تدفئة • أمان", ico:"🔥", text:`سخّن الدار في ${name} مع الحرص على التهوية المستمرة.`}
    );
  }
  if(temp >= 35) items.push({kind:"حمان • تنبيه", ico:"🥵", text:`السخانة قوية في ${name} (${temp}°)، الظل والماء البارد أولوية.`});
  if(wind >= 24 && hum < 50) items.push({kind:"غبار • ريح", ico:"🏜️", text:`الريح ${wind} كم/س في ${name} مع جفاف، احتمال غبار — كمامة خفيفة تنفع.`});

  // نافذة الصلاة
  const noon = 12 - lon/15, minNow = h*60 + now.getMinutes();
  const hit = [["الفجر",(noon-6.8)*60],["الظهر",noon*60],["العصر",(noon+3.2)*60],["المغرب",(noon+5.6)*60],["العشاء",(noon+7.1)*60]].find(([,m])=>Math.abs(minNow-m)<=35);
  const shuffled = shuffleDeck(items);
  if(hit) shuffled.unshift({kind:"صلاة • رواتب", ico:"🕌", text:`${prefix}ما تنساش ${hit[0]} في ${name} (${RAWATIB[hit[0]]||""})، ربي يتقبل.`});

  msgDeck = shuffled;
  msgCursor = 0;
}

function nextMessage(){
  if(!msgDeck.length) return;
  msgCursor++;
  if(msgCursor >= msgDeck.length){
    const lastText = msgDeck[msgDeck.length - 1].text;
    msgDeck = shuffleDeck(msgDeck);
    if(msgDeck.length > 1 && msgDeck[0].text === lastText){
      [msgDeck[0], msgDeck[1]] = [msgDeck[1], msgDeck[0]];
    }
    msgCursor = 0;
  }
  showMsg();
}

function showMsg(){
  if(!msgDeck.length) return;
  const m = msgDeck[msgCursor % msgDeck.length];
  $("msgKind").textContent = m.kind;
  $("msgIco").textContent = m.ico;
  $("say").textContent = m.text;
}

/* =========================================================
   5. مزامنة تلقائية مع Open-Meteo + جسر الويدجت (AndroidBridge)
   ========================================================= */

/* =========================================================
   5.5 محرك الإشعارات الذكي بالدارجة (Web Notification + AndroidBridge)
   ========================================================= */
let notifEnabled = kv("dz_notif") === "1";

function pushDzNotification(title, body, tagKey){
  if(!notifEnabled) return;
  const todayTag = `${tagKey}_${new Date().toISOString().slice(0,10)}`;
  if(tagKey !== "test" && kv("dz_ntf_" + todayTag)) return;
  if(tagKey !== "test") kv("dz_ntf_" + todayTag, "1");

  // 1) جسر أندرويد (يعمل داخل APK حتى مع WebView)
  try {
    if(window.AndroidBridge && typeof window.AndroidBridge.sendNotification === "function"){
      window.AndroidBridge.sendNotification(title, body);
      return;
    }
  } catch {}

  // 2) إشعار المتصفح القياسي
  if("Notification" in window && Notification.permission === "granted"){
    try { new Notification(title, { body, dir: "rtl", lang: "ar" }); return; } catch {}
  }

  // 3) تنبيه بصري داخل التطبيق كاحتياط
  $("gmsg").textContent = `🔔 ${title}: ${body}`;
}

function checkSmartNotifications(g, c, dy, hr, grade, now){
  if(!notifEnabled) return;
  const [, name, , , , dKey] = g;
  const t = Math.round(c.temperature_2m);
  const pfx = userName ? `يا ${userName}، ` : "";

  // أ) تنبيه الشروق والغروب (ضمن ±15 دقيقة)
  const hhmmToMin = s => {
    const p = (s || "").slice(11,16).split(":");
    return p.length === 2 ? (+p[0])*60 + (+p[1]) : -999;
  };
  const nowMin = now.getHours()*60 + now.getMinutes();
  const srMin = hhmmToMin(dy.sunrise?.[0]);
  const ssMin = hhmmToMin(dy.sunset?.[0]);

  if(Math.abs(nowMin - srMin) <= 15){
    pushDzNotification(
      `🌅 الشروق في ${name}`,
      `${pfx}الشمس راهي تطلع في ${name} (${t}°)، نهارك مبروك وربي يفتحها عليك.`,
      `sunrise_${name}`
    );
  }
  if(Math.abs(nowMin - ssMin) <= 15){
    pushDzNotification(
      `🌇 الغروب في ${name}`,
      `${pfx}الشمس راهي تغرب في ${name} (${t}°)، الجو يبدأ يبرد دير حسابك.`,
      `sunset_${name}`
    );
  }

  // ب) احتمال سقوط مطر بعد ساعة
  if(hr?.weather_code?.length >= 2){
    const nowDry = (c.weather_code || 0) < 51;
    const nextHourRain = hr.weather_code[1] >= 51;
    if(nowDry && nextHourRain){
      pushDzNotification(
        `🌧️ رد بالك في ${name}!`,
        `${pfx}كاين احتمال سقوط مطر بعد ساعة في ${name} — لمّ القش ووجد البارابلوي.`,
        `rain1h_${name}_${now.getHours()}`
      );
    }
  }

  // ج) تغيّر مفاجئ في درجة الحرارة (فارق ≥ 5° خلال الساعات الـ 3 القادمة أو مقارنة بآخر قراءة)
  if(hr?.temperature_2m?.length >= 4){
    const t3h = Math.round(hr.temperature_2m[3]);
    const diff3h = t3h - t;
    if(Math.abs(diff3h) >= 5){
      const dirTxt = diff3h < 0 ? `راح تبرد بـ ${Math.abs(diff3h)}°` : `راح تسخن بـ ${diff3h}°`;
      pushDzNotification(
        `🌡️ تبدّل مفاجئ في ${name}`,
        `${pfx}الحرارة ${dirTxt} خلال الساعات الجاية (توصل ${t3h}°)، بدّل حسابك في اللبسة.`,
        `tempjump_${name}_${now.getHours()}`
      );
    }
  }
}

function notifyWilayaChange(oldCity, newG, c, grade){
  if(!notifEnabled || !oldCity || oldCity === newG[1]) return;
  const t = Math.round(c.temperature_2m);
  const w = Math.round(c.wind_speed_10m);
  const pfx = userName ? `مرحبا بيك يا ${userName} في ` : `مرحبا بيك في `;
  pushDzNotification(
    `📍 وصلت لولاية ${newG[1]}`,
    `${pfx}${newG[1]}! الجو الآن ${t}° (${grade.label}) والريح ${w} كم/س. طريق السلامة.`,
    `wilaya_${newG[1]}`
  );
}

function syncAndroidWidget(g, c, grade){
  const payload = JSON.stringify({
    city: g[1],
    lat: g[2],
    lon: g[3],
    temp: Math.round(c.temperature_2m),
    label: grade.label,
    hum: Math.round(c.relative_humidity_2m),
    wind: Math.round(c.wind_speed_10m),
    userName: userName || "",
    notifEnabled: notifEnabled,
    updatedAt: new Date().toLocaleTimeString("ar-DZ",{hour:"2-digit",minute:"2-digit"})
  });
  kv("dz_widget_state", payload);
  try {
    if(window.AndroidBridge && typeof window.AndroidBridge.syncWidget === "function"){
      window.AndroidBridge.syncWidget(payload);
    }
  } catch {}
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

  applyHarmoniousTheme(g[4], hour);
  fxState = {type:grade.type, level:grade.level, wind};
  syncDrops();
  $("fxPill").textContent = grade.label;
  renderScene(g, grade, hour);

  $("temp").textContent = t+"°";
  $("label").textContent = `${grade.type==="snow"?"❄️":grade.type==="rain"?"🌧️":(hour>=20||hour<6)?"🌙":"⛅"} ${grade.label} · ${g[1]}`;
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
    $("foodMood").textContent = "تيزانة أو لويزة خفيفة";
    $("foodNote").textContent = "بلا قهوة في الليل";
    $("bestWindow").textContent = "وقت راحة ونوم";
    $("windowNote").textContent = "المشاوير تتأجل للغد";
    $("eveningBrief").style.display = "block";
    $("eveningBrief").textContent = `🌙 ملخص الليل: غدوة الصغرى حول ${Math.round(dy.temperature_2m_min[1]??(t-2))}° — حضّر الكابوت والبارابلوي من الليل.`;
  } else {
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

  buildSmartDeck(g, c, grade, now);
  showMsg();
  syncAndroidWidget(g, c, grade);
  checkSmartNotifications(g, c, dy, hr, grade, now);

  $("hours").innerHTML = hr.time.slice(0,8).map((tm,i)=>{
    const gr = rainGrade(hr.weather_code[i], 0);
    return `<div>${i?tm.slice(11,16):"الآن"}<span>${gr.type==="snow"?"❄️":gr.type==="rain"?"🌧️":"🌙"}</span>${Math.round(hr.temperature_2m[i])}°</div>`;
  }).join("");

  const loMin = Math.min(...dy.temperature_2m_min), span = Math.max(1,Math.max(...dy.temperature_2m_max)-loMin);
  const arDays = ["الأحد","الاثنين","الثلاثاء","الأربعاء","الخميس","الجمعة","السبت"];
  $("days").innerHTML = dy.time.map((d,i)=>{
    const dt = new Date(d + "T12:00:00");
    const dName = i===0 ? "اليوم" : i===1 ? "غدوة" : arDays[dt.getDay()];
    const dDate = `${dt.getDate()}/${dt.getMonth()+1}`;
    const gr = rainGrade(dy.weather_code[i], 0);
    const ico = gr.type==="snow"?"❄️":gr.type==="rain"?"🌧️":dy.weather_code[i]<=1?"☀️":"⛅";
    const rPct = (dy.temperature_2m_min[i]-loMin)/span*100;
    const lPct = 100-(dy.temperature_2m_max[i]-loMin)/span*100;
    return `<div class="day">
      <div class="day-name"><b>${dName}</b><small>${dDate}</small></div>
      <div class="day-ico">${ico}</div>
      <span class="day-min">${Math.round(dy.temperature_2m_min[i])}°</span>
      <i><u style="right:${rPct}%;left:${lPct}%"></u></i>
      <span class="day-max">${Math.round(dy.temperature_2m_max[i])}°</span>
    </div>`;
  }).join("");

  const isDry = grade.type === "dry";
  const goodLaundry = isDry && hum < 78;
  const goodCar = isDry && wind < 24;
  const goodOut = isDry && wind < 30 && hour < 21 && hour >= 6;

  $("guideHeroIco").textContent = isDry ? (goodLaundry && goodCar ? "✨" : "🧭") : "☔";
  $("guideSummary").textContent = !isDry
    ? `الجو ممطر/متقلب في ${g[1]} — أجّل الغسيل وخفّف المشاوير غير الضرورية.`
    : (goodLaundry && goodCar)
      ? `يوم ممتاز في ${g[1]} للأشغال الخارجية، غسيل القش، وتنظيف السيارة.`
      : `الجو مستقر نسبياً في ${g[1]}، راقب الرطوبة (${hum}%) والريح قبل التخطيط.`;

  const guideItems = [
    [
      "👕", "غسيل القش والمنشور",
      goodLaundry ? "ينشف بالخف" : "رطوبة / مطر",
      goodLaundry ? "ممتاز" : "أجّله",
      goodLaundry ? "#38bdf8" : "#fb923c",
      goodLaundry ? "الهواء جاف ومناسب — انشره الصباح أو بعد الظهر." : "الرطوبة عالية أو احتمال مطر، خليها لغدوة خير."
    ],
    [
      "🚗", "غسل السيارة",
      goodCar ? "بلا غبار أو مطر" : "مخاطرة اتساخ",
      goodCar ? "مناسب" : "ماشي وقتو",
      goodCar ? "#4ade80" : "#fb923c",
      goodCar ? "الريح هادية والسماء صافية، الغسيل يبقى نظيف." : "كاين شتاء ولا ريح تطلع الغبرة، وفر جهدك."
    ],
    [
      "🌿", "خرجة / مشي",
      hour>=21 || hour<6 ? "وقت سهرة" : "نافذة 16:00–17:15",
      goodOut ? "رايقة" : (hour>=21?"ليل هادي":"متقلبة"),
      goodOut ? "#fbbf24" : "#94a3b8",
      hour>=21 ? "الوقت متأخر، السهرة في الدار أدفى وأريح." : goodOut ? "جو مليح للمشي أو قهوة برا قبل ما تطيح البرودة." : "دير حسابك في اللبسة والبارابلوي قبل ما تخرج."
    ],
    [
      "🌾", "الفلاحة والسقي",
      grade.type==="rain" ? "سقي طبيعي" : (t>=30?"تبخّر عالي":"متابعة عادية"),
      grade.type==="rain" ? "خير وبركة" : "مستقر",
      grade.type==="rain" ? "#38bdf8" : "#a3e635",
      grade.type==="rain" ? "الأمطار تغني عن السقي، راقب تصريف المياه فقط." : "السقي في الصباح الباكر أو بعد العصر أحسن للأرض."
    ]
  ];

  $("idx").innerHTML = guideItems.map(([ico,title,sub,badge,col,tip])=>`
    <div class="g g-item" style="--k:${col}">
      <div class="g-item-top">
        <div class="g-item-left">
          <div class="g-item-ico">${ico}</div>
          <div class="g-item-title"><b>${title}</b><small>${sub}</small></div>
        </div>
        <span class="g-badge">${badge}</span>
      </div>
      <div class="g-item-tip">${tip}</div>
    </div>`).join("");

  $("favBox").innerHTML = favMsgs.length
    ? `<b>💛 ميساجاتك المفضلة (${favMsgs.length}):</b><br>` + favMsgs.slice(-3).map(x=>`• ${x}`).join("<br>")
    : `<b>💛 ميساجاتك المفضلة:</b> <span style="color:var(--mute)">اضغط «عجبني» لحفظ رسائلك.</span>`;

  const mNum = now.getMonth()+1;
  $("c1").textContent = mNum<=2||mNum===12?"الشتاء":mNum<=5?"الربيع":mNum<=8?"الصيف":"الخريف";
  $("c2").textContent = String(now.getFullYear()+950);
  $("c3").textContent = `${(dy.sunrise[0]||"").slice(11,16)} / ${(dy.sunset[0]||"").slice(11,16)}`;

  const cur = msgDeck[msgCursor % msgDeck.length] || {text:""};
  $("passportCard").innerHTML = `<div style="display:flex;justify-content:space-between;align-items:center"><div><small>بطاقة اليوم • ${DIALECT[g[5]]}</small><h3>${g[1]}</h3></div><div style="font-size:38px">${t}°</div></div><div class="passport-quote">${cur.text}</div>`;
  const g2 = GEO.find(e=>e[1]===cmpCity) || GEO[15];
  $("cmpBox").innerHTML = `<div class="cmp-box"><b>${g[1]}</b><div style="font-size:24px">${t}°</div></div><div class="cmp-box"><b>${g2[1]}</b><div style="font-size:24px">${t-1}°</div></div>`;
  $("roadRadar").innerHTML = `<b>🧭 رادار الطريق (${g[1]} ⇄ ${g2[1]})</b><br>متابعة المسار والظروف الجوية.`;
}

async function loadWeather(force=false){
  const nowMs = Date.now();
  if(!force && lastFetchMs && (nowMs - lastFetchMs) < 120000) return;
  const g = GEO.find(e=>e[1]===city) || GEO[20];
  kv("dz_city", city);
  const rb = $("refreshBtn");
  if(rb) rb.classList.add("spin");
  paint();
  try{
    const url = `https://api.open-meteo.com/v1/forecast?latitude=${g[2]}&longitude=${g[3]}&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,precipitation&hourly=temperature_2m,weather_code&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset&timezone=Africa%2FAlgiers&forecast_days=7&_t=${nowMs}`;
    const r = await fetch(url, {cache:"no-store"});
    if(!r.ok) throw 0;
    data = await r.json();
    lastFetchMs = Date.now();
    const syncTxt = new Date().toLocaleTimeString("ar-DZ",{hour:"2-digit",minute:"2-digit"});
    if($("lastSyncTxt")) $("lastSyncTxt").textContent = syncTxt;
    $("gmsg").textContent = "";
    paint();
  }catch{
    $("gmsg").textContent = "معاينة محلية (بانتظار الاتصال)";
  }finally{
    if(rb) rb.classList.remove("spin");
  }
}

/* =========================================================
   6. ربط الأحداث والمزامنة التلقائية عند العودة للتطبيق
   ========================================================= */
document.addEventListener("visibilitychange", () => {
  if(document.visibilityState === "visible") loadWeather(false);
});
window.addEventListener("focus", () => loadWeather(false));
window.addEventListener("online", () => loadWeather(true));
setInterval(() => loadWeather(true), 15 * 60 * 1000); // تحديث تلقائي كل 15 دقيقة

$("refreshBtn").onclick = () => loadWeather(true);
document.querySelectorAll("[data-sim]").forEach(btn=>{
  btn.onclick = () => { simMode=btn.dataset.sim; lastDeckKey=""; elapsedMs=0; document.querySelectorAll("[data-sim]").forEach(b=>b.classList.toggle("active",b===btn)); paint(); };
});
document.querySelectorAll("[data-pref]").forEach(btn=>{
  btn.classList.toggle("on", btn.dataset.pref===userPref);
  btn.onclick = () => { userPref=btn.dataset.pref; kv("dz_pref",userPref); document.querySelectorAll("[data-pref]").forEach(b=>b.classList.toggle("on",b===btn)); paint(); };
});
$("city").innerHTML = GEO.map(g=>`<option value="${g[1]}" ${g[1]===city?"selected":""}>${g[0]} · ${g[1]}</option>`).join("");
$("cmpCity").innerHTML = GEO.map(g=>`<option value="${g[1]}" ${g[1]===cmpCity?"selected":""}>${g[0]} · ${g[1]}</option>`).join("");
$("city").onchange = e => { city=e.target.value; lastDeckKey=""; elapsedMs=0; loadWeather(true); };
$("cmpCity").onchange = e => { cmpCity=e.target.value; kv("dz_cmp",cmpCity); paint(); };
$("tip").onclick = () => { elapsedMs=0; nextMessage(); };
$("theme").onclick = e => { const l=document.body.classList.toggle("light"); e.target.setAttribute("aria-pressed",String(l)); e.target.textContent=l?"🌙":"☀️"; paint(); };

const infoModal = $("infoModal");
$("infoBtn").onclick = () => infoModal.classList.add("open");
$("closeInfoBtn").onclick = () => infoModal.classList.remove("open");
infoModal.onclick = e => { if(e.target === infoModal) infoModal.classList.remove("open"); };

const nameModal = $("nameModal");
function openNameModal(prefill=""){ $("userNameInput").value=prefill; nameModal.classList.add("open"); setTimeout(()=>$("userNameInput").focus(),60); }
$("saveNameBtn").onclick = () => { userName=$("userNameInput").value.trim(); kv("dz_user_name",userName); nameModal.classList.remove("open"); lastDeckKey=""; paint(); };
$("skipNameBtn").onclick = () => { kv("dz_name_asked","1"); nameModal.classList.remove("open"); };
$("editNameBtn").onclick = () => openNameModal(userName);
if(!userName && !kv("dz_name_asked")){ kv("dz_name_asked","1"); openNameModal(""); }

$("likeMsgBtn").onclick = () => {
  const cur = msgDeck[msgCursor % msgDeck.length];
  if(!cur) return;
  if(!favMsgs.includes(cur.text)){ favMsgs.push(cur.text); kv("dz_fav_msgs", JSON.stringify(favMsgs)); }
  $("likeMsgBtn").classList.add("saved"); $("likeMsgBtn").textContent = "💛 محفوظ"; paint();
};
$("remindBtn").onclick = () => {
  $("remindBtn").classList.add("saved"); $("remindBtn").textContent = "⏰ تم التذكير (1س)";
  setTimeout(() => { $("gmsg").textContent = "⏰ تذكيرك بعد ساعة: تفقد الجو والسيارة."; }, 400);
};
$("timeSlider").oninput = e => {
  timeOffsetHours = +e.target.value;
  $("simHourLabel").textContent = timeOffsetHours === 0 ? "الآن" : `+${timeOffsetHours} سا`;
  lastDeckKey = ""; elapsedMs = 0; paint();
};

let lastPointer = null;
addEventListener("pointermove", e => {
  if(e.buttons === 0 && e.pointerType === "mouse") return;
  const pt = {x:e.clientX, y:e.clientY};
  if(lastPointer && Math.hypot(pt.x-lastPointer.x, pt.y-lastPointer.y) > 8){
    for(const {r, st} of getVisibleCards()){
      if(pt.x>=r.left && pt.x<=r.right && pt.y>=r.top-24 && pt.y<=r.bottom+8){
        st.waveEnergy = Math.min(1, st.waveEnergy + 0.22);
        for(let i=0;i<st.snowBins.length;i++) st.snowBins[i] = Math.max(0, st.snowBins[i] - 1.4);
      }
    }
  }
  lastPointer = pt;
});
addEventListener("pointerup", () => { lastPointer = null; });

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
const nb = $("notifBtn");
nb.setAttribute("aria-pressed", String(notifEnabled));
nb.onclick = async () => {
  notifEnabled = !notifEnabled;
  if(notifEnabled && "Notification" in window && Notification.permission === "default"){
    try { await Notification.requestPermission(); } catch {}
  }
  kv("dz_notif", notifEnabled ? "1" : "0");
  nb.setAttribute("aria-pressed", String(notifEnabled));
  paint();
  $("gmsg").textContent = notifEnabled ? "🔔 تم تفعيل تنبيهات الجو بالدارجة" : "🔕 تم إيقاف التنبيهات";
};

const testNb = $("testNotifBtn");
if(testNb){
  testNb.onclick = () => {
    const prev = notifEnabled;
    notifEnabled = true;
    const g = GEO.find(e=>e[1]===city) || GEO[20];
    pushDzNotification(`🌧️ تنبيه تجريبي • ${g[1]}`, `${userName?"يا "+userName+"، ":""}كاين احتمال مطر بعد ساعة في ${g[1]} — وجّد البارابلوي!`, "test");
    notifEnabled = prev;
  };
}

$("gps").onclick = () => {
  if(!navigator.geolocation){ $("gmsg").textContent="GPS غير متاح"; return; }
  navigator.geolocation.getCurrentPosition(async ({coords:pos})=>{
    const near = GEO.reduce((a,b)=>Math.hypot(a[2]-pos.latitude,a[3]-pos.longitude)<Math.hypot(b[2]-pos.latitude,b[3]-pos.longitude)?a:b);
    const oldCity = city;
    city = near[1]; $("city").value = city; lastDeckKey = "";
    await loadWeather(true);
    if(oldCity !== city){
      const gr = rainGrade(data.current.weather_code, data.current.precipitation||0);
      notifyWilayaChange(oldCity, near, data.current, gr);
    }
  }, ()=>{$("gmsg").textContent="تعذر تحديد الموقع";});
};
$("exportStoryBtn").onclick = () => {
  const g=GEO.find(e=>e[1]===city)||GEO[20], t=Math.round(data.current.temperature_2m);
  const sc=document.createElement("canvas"); sc.width=1080; sc.height=1350; const s=sc.getContext("2d");
  s.fillStyle="#0f2942"; s.fillRect(0,0,1080,1350); s.fillStyle="#a5f3fc"; s.font="bold 42px Alexandria,sans-serif"; s.textAlign="right";
  s.fillText(`DzWeather • ${g[1]}`,980,160); s.fillStyle="#fff"; s.font="200 200px Alexandria,sans-serif"; s.fillText(`${t}°`,980,450);
  s.font="40px Alexandria,sans-serif"; s.fillText((msgDeck[msgCursor%msgDeck.length]||{}).text||"",980,760);
  const a=document.createElement("a"); a.download=`dzweather-${g[1]}.png`; a.href=sc.toDataURL("image/png"); a.click();
};
$("copyStoryBtn").onclick = async () => {
  const g=GEO.find(e=>e[1]===city)||GEO[20], t=Math.round(data.current.temperature_2m);
  try{ await navigator.clipboard.writeText(`${g[1]} (${t}°): ${(msgDeck[msgCursor%msgDeck.length]||{}).text||""}`); $("gmsg").textContent="تم النسخ"; }catch{}
};
$("nav").innerHTML = [["today","🏠","اليوم"],["week","📅","الأسبوع"],["guide","🧭","دليلي"],["passport","🪪","هويتي"]].map(([k,i,n])=>`<button data-k="${k}" aria-current="${document.body.dataset.tab===k}"><span>${i}</span>${n}</button>`).join("");
$("nav").onclick = e => { const b=e.target.closest("button"); if(!b)return; document.body.dataset.tab=b.dataset.k; $("nav").querySelectorAll("button").forEach(x=>x.setAttribute("aria-current",String(x===b))); };
setInterval(()=>{ elapsedMs+=250; if(elapsedMs>=20000){elapsedMs=0;nextMessage();} const pg=$("prog"); if(pg) pg.style.width=(elapsedMs/20000*100)+"%"; },250);
loadWeather(true);
</script>
</body>
</html>
HTML_EOF

# 2. Create WeatherWorker.kt (Native Background Sync every 15 min via WorkManager)
cat << 'KOTLIN_EOF' > "$P/WeatherWorker.kt"
package com.algeria.weather

import android.app.NotificationChannel
import android.app.NotificationManager
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.work.CoroutineWorker
import androidx.work.WorkerParameters
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import kotlin.math.abs
import kotlin.math.roundToInt

class WeatherWorker(
    private val ctx: Context,
    params: WorkerParameters
) : CoroutineWorker(ctx, params) {

    override suspend fun doWork(): Result = withContext(Dispatchers.IO) {
        val prefs = ctx.getSharedPreferences("dz_weather_prefs", Context.MODE_PRIVATE)
        val city = prefs.getString("city", "سكيكدة") ?: "سكيكدة"
        val lat = prefs.getFloat("lat", 36.88f).toDouble()
        val lon = prefs.getFloat("lon", 6.91f).toDouble()
        val userName = prefs.getString("userName", "") ?: ""
        val notifEnabled = prefs.getBoolean("notifEnabled", true)

        try {
            val urlStr = "https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon" +
                "&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m,precipitation" +
                "&hourly=temperature_2m,weather_code&daily=sunrise,sunset&timezone=Africa%2FAlgiers&forecast_days=2"
            val conn = (URL(urlStr).openConnection() as HttpURLConnection).apply {
                connectTimeout = 10000
                readTimeout = 10000
            }
            val body = conn.inputStream.bufferedReader().use { it.readText() }
            conn.disconnect()

            val json = JSONObject(body)
            val cur = json.getJSONObject("current")
            val temp = cur.getDouble("temperature_2m").roundToInt()
            val hum = cur.getDouble("relative_humidity_2m").roundToInt()
            val wind = cur.getDouble("wind_speed_10m").roundToInt()
            val code = cur.getInt("weather_code")
            val label = weatherLabel(code)
            val updatedAt = SimpleDateFormat("HH:mm", Locale.getDefault()).format(Date())

            prefs.edit()
                .putInt("temp", temp)
                .putInt("hum", hum)
                .putInt("wind", wind)
                .putString("label", label)
                .putString("updatedAt", updatedAt)
                .apply()

            val widgetIntent = Intent(AppWidgetManager.ACTION_APPWIDGET_UPDATE).apply {
                setPackage(ctx.packageName)
            }
            ctx.sendBroadcast(widgetIntent)

            if (notifEnabled) {
                checkAndNotify(prefs, json, city, temp, code, userName)
            }
            Result.success()
        } catch (_: Exception) {
            Result.retry()
        }
    }

    private fun weatherLabel(code: Int): String = when {
        code in 71..77 || code == 85 || code == 86 -> "ثلوج"
        code >= 95 -> "عاصفة مطرية"
        code == 65 || code == 82 -> "مطر غزير"
        code == 63 || code == 81 -> "مطر متوسط"
        code >= 51 -> "رذاذ / خفيف"
        else -> "سماء هادئة"
    }

    private fun checkAndNotify(
        prefs: android.content.SharedPreferences,
        json: JSONObject,
        city: String,
        temp: Int,
        code: Int,
        userName: String
    ) {
        val pfx = if (userName.isNotBlank()) "يا $userName، " else ""
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        val cal = Calendar.getInstance()
        val nowMin = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)
        val hour = cal.get(Calendar.HOUR_OF_DAY)

        val daily = json.optJSONObject("daily")
        val sr = daily?.optJSONArray("sunrise")?.optString(0)?.takeLast(5) ?: ""
        val ss = daily?.optJSONArray("sunset")?.optString(0)?.takeLast(5) ?: ""
        val srMin = hhmmToMin(sr)
        val ssMin = hhmmToMin(ss)

        if (abs(nowMin - srMin) <= 15) {
            sendOnce(prefs, "sr_${city}_$today", "🌅 الشروق في $city",
                "${pfx}الشمس راهي تطلع في $city ($temp°)، نهارك مبروك وربي يفتحها عليك.")
        }
        if (abs(nowMin - ssMin) <= 15) {
            sendOnce(prefs, "ss_${city}_$today", "🌇 الغروب في $city",
                "${pfx}الشمس راهي تغرب في $city ($temp°)، الجو يبدأ يبرد دير حسابك.")
        }

        val hourly = json.optJSONObject("hourly")
        val hCodes = hourly?.optJSONArray("weather_code")
        val hTemps = hourly?.optJSONArray("temperature_2m")
        if (hCodes != null && hCodes.length() > hour + 1) {
            val nextCode = hCodes.optInt(hour + 1, 0)
            if (code < 51 && nextCode >= 51) {
                sendOnce(prefs, "rain_${city}_${today}_$hour", "🌧️ رد بالك في $city!",
                    "${pfx}كاين احتمال سقوط مطر بعد ساعة في $city — لمّ القش ووجد البارابلوي.")
            }
        }
        if (hTemps != null && hTemps.length() > hour + 3) {
            val t3h = hTemps.optDouble(hour + 3, temp.toDouble()).roundToInt()
            val diff = t3h - temp
            if (abs(diff) >= 5) {
                val dirTxt = if (diff < 0) "راح تبرد بـ ${abs(diff)}°" else "راح تسخن بـ $diff°"
                sendOnce(prefs, "jmp_${city}_${today}_$hour", "🌡️ تبدّل مفاجئ في $city",
                    "${pfx}الحرارة $dirTxt خلال الساعات الجاية (توصل $t3h°)، بدّل حسابك في اللبسة.")
            }
        }
    }

    private fun hhmmToMin(s: String): Int {
        val parts = s.split(":")
        return if (parts.size == 2) (parts[0].toIntOrNull() ?: -99) * 60 + (parts[1].toIntOrNull() ?: 0) else -999
    }

    private fun sendOnce(prefs: android.content.SharedPreferences, key: String, title: String, body: String) {
        if (prefs.getBoolean("ntf_$key", false)) return
        prefs.edit().putBoolean("ntf_$key", true).apply()
        sendNotification(ctx, title, body)
    }

    companion object {
        const val CHANNEL_ID = "dzweather_alerts"

        fun sendNotification(ctx: Context, title: String, body: String) {
            val nm = ctx.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val ch = NotificationChannel(CHANNEL_ID, "تنبيهات طقس الجزائر", NotificationManager.IMPORTANCE_DEFAULT)
                nm.createNotificationChannel(ch)
            }
            val n = NotificationCompat.Builder(ctx, CHANNEL_ID)
                .setSmallIcon(android.R.drawable.ic_menu_compass)
                .setContentTitle(title)
                .setContentText(body)
                .setStyle(NotificationCompat.BigTextStyle().bigText(body))
                .setAutoCancel(true)
                .build()
            nm.notify((System.currentTimeMillis() % 100000).toInt(), n)
        }
    }
}
KOTLIN_EOF

# 3. Create AndroidBridge.kt (JS <-> Native bridge for Widget + Notifications + WorkManager)
cat << 'KOTLIN_EOF' > "$P/AndroidBridge.kt"
package com.algeria.weather

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.webkit.JavascriptInterface
import androidx.work.Constraints
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.NetworkType
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import org.json.JSONObject
import java.util.concurrent.TimeUnit

class AndroidBridge(private val ctx: Context) {

    @JavascriptInterface
    fun syncWidget(payloadJson: String) {
        try {
            val obj = JSONObject(payloadJson)
            val prefs = ctx.getSharedPreferences("dz_weather_prefs", Context.MODE_PRIVATE)
            prefs.edit()
                .putString("city", obj.optString("city", "سكيكدة"))
                .putFloat("lat", obj.optDouble("lat", 36.88).toFloat())
                .putFloat("lon", obj.optDouble("lon", 6.91).toFloat())
                .putInt("temp", obj.optInt("temp", 14))
                .putInt("hum", obj.optInt("hum", 70))
                .putInt("wind", obj.optInt("wind", 10))
                .putString("label", obj.optString("label", "سماء هادئة"))
                .putString("userName", obj.optString("userName", ""))
                .putBoolean("notifEnabled", obj.optBoolean("notifEnabled", true))
                .putString("updatedAt", obj.optString("updatedAt", ""))
                .apply()

            val intent = Intent(AppWidgetManager.ACTION_APPWIDGET_UPDATE).apply {
                setPackage(ctx.packageName)
            }
            ctx.sendBroadcast(intent)
        } catch (_: Exception) {}
    }

    @JavascriptInterface
    fun sendNotification(title: String, body: String) {
        WeatherWorker.sendNotification(ctx, title, body)
    }

    companion object {
        fun scheduleBackgroundSync(ctx: Context) {
            val constraints = Constraints.Builder()
                .setRequiredNetworkType(NetworkType.CONNECTED)
                .build()
            val req = PeriodicWorkRequestBuilder<WeatherWorker>(15, TimeUnit.MINUTES)
                .setConstraints(constraints)
                .build()
            WorkManager.getInstance(ctx).enqueueUniquePeriodicWork(
                "dz_weather_bg_sync",
                ExistingPeriodicWorkPolicy.UPDATE,
                req
            )
        }
    }
}
KOTLIN_EOF

# 4. Ensure POST_NOTIFICATIONS permission in AndroidManifest.xml
MANIFEST="app/src/main/AndroidManifest.xml"
if [ -f "$MANIFEST" ] && ! grep -q "POST_NOTIFICATIONS" "$MANIFEST"; then
  sed -i '/<application/i \    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />' "$MANIFEST"
fi

# 5. Ensure work-runtime-ktx dependency and bump version in app/build.gradle.kts
GRADLE="app/build.gradle.kts"
if [ -f "$GRADLE" ]; then
  sed -i 's/versionCode = [0-9]*/versionCode = 5/; s/versionName = "[^"]*"/versionName = "3.2"/' "$GRADLE" || true
  if ! grep -q "work-runtime-ktx" "$GRADLE"; then
    sed -i '/dependencies {/a \    implementation("androidx.work:work-runtime-ktx:2.9.1")' "$GRADLE"
  fi
fi

# 6. Wire AndroidBridge & scheduleBackgroundSync into MainActivity.kt if not already wired
MAIN_ACT="$P/MainActivity.kt"
if [ -f "$MAIN_ACT" ]; then
  if ! grep -q "AndroidBridge" "$MAIN_ACT"; then
    sed -i 's/settings.javaScriptEnabled = true/settings.javaScriptEnabled = true\n            addJavascriptInterface(AndroidBridge(this@MainActivity), "AndroidBridge")/' "$MAIN_ACT" || true
    sed -i 's/super.onCreate(savedInstanceState)/super.onCreate(savedInstanceState)\n        AndroidBridge.scheduleBackgroundSync(this)/' "$MAIN_ACT" || true
  fi
fi

echo "✅ DzWeather 3.2 (v26) updated with Background WorkManager Sync + Native Notifications!"
echo "Next: git add -A && git commit -m 'DzWeather 3.2 Background Sync & Notifications' && git push"
