#!/usr/bin/env bash
set -euo pipefail

ROOT="$(pwd)"
APP="$ROOT/cutlingotto/android"
rm -rf "$APP"
mkdir -p "$APP/app/src/main/java/it/cutlingotto/app" \
         "$APP/app/src/main/assets" \
         "$APP/app/src/main/res/values" \
         "$APP/app/src/main/res/drawable"

cat > "$APP/settings.gradle" <<'EOF'
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = 'CutLingotto'
include ':app'
EOF

cat > "$APP/build.gradle" <<'EOF'
plugins {
    id 'com.android.application' version '8.13.0' apply false
}
EOF

cat > "$APP/app/build.gradle" <<'EOF'
plugins {
    id 'com.android.application'
}

android {
    namespace 'it.cutlingotto.app'
    compileSdk 35

    defaultConfig {
        applicationId 'it.cutlingotto.app'
        minSdk 24
        targetSdk 35
        versionCode 1
        versionName '1.0.0'
    }

    buildTypes {
        debug {
            minifyEnabled false
        }
        release {
            minifyEnabled false
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
    }

    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }
}
EOF

touch "$APP/app/proguard-rules.pro"

cat > "$APP/app/src/main/res/values/styles.xml" <<'EOF'
<resources>
    <style name="AppTheme" parent="android:style/Theme.Material.NoActionBar">
        <item name="android:fontFamily">sans</item>
        <item name="android:windowActionModeOverlay">true</item>
        <item name="android:statusBarColor">#07111F</item>
        <item name="android:navigationBarColor">#07111F</item>
        <item name="android:windowLightStatusBar">false</item>
        <item name="android:windowLightNavigationBar">false</item>
        <item name="android:windowBackground">#07111F</item>
    </style>
</resources>
EOF

cat > "$APP/app/src/main/res/drawable/ic_launcher.xml" <<'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <corners android:radius="18dp" />
    <gradient android:angle="45" android:startColor="#38BDF8" android:endColor="#5EEAD4" />
</shape>
EOF

cat > "$APP/app/src/main/AndroidManifest.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application
        android:allowBackup="true"
        android:icon="@drawable/ic_launcher"
        android:label="Cut Lingotto"
        android:supportsRtl="true"
        android:theme="@style/AppTheme"
        android:usesCleartextTraffic="false">
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:screenOrientation="unspecified">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF

cat > "$APP/app/src/main/java/it/cutlingotto/app/MainActivity.java" <<'EOF'
package it.cutlingotto.app;

import android.app.Activity;
import android.graphics.Color;
import android.os.Bundle;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

public class MainActivity extends Activity {
    private WebView webView;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        getWindow().setStatusBarColor(Color.rgb(7, 17, 31));
        getWindow().setNavigationBarColor(Color.rgb(7, 17, 31));

        webView = new WebView(this);
        webView.setBackgroundColor(Color.rgb(7, 17, 31));
        WebSettings s = webView.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);
        s.setDatabaseEnabled(true);
        s.setAllowFileAccess(true);
        s.setAllowContentAccess(true);
        s.setBuiltInZoomControls(false);
        s.setDisplayZoomControls(false);
        s.setLoadWithOverviewMode(true);
        s.setUseWideViewPort(true);
        webView.setWebViewClient(new WebViewClient());
        webView.loadUrl("file:///android_asset/index.html");
        setContentView(webView);
    }

    @Override
    public void onBackPressed() {
        if (webView != null && webView.canGoBack()) webView.goBack();
        else super.onBackPressed();
    }

    @Override
    protected void onDestroy() {
        if (webView != null) {
            webView.destroy();
            webView = null;
        }
        super.onDestroy();
    }
}
EOF

cat > "$APP/app/src/main/assets/index.html" <<'EOF'
<!doctype html>
<html lang="it">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<meta name="theme-color" content="#07111f">
<title>Cut Lingotto</title>
<style>
:root{--bg:#07111f;--card:#0e1d2d;--card2:#13263a;--line:#20364d;--txt:#eef6ff;--mut:#9fb1c5;--a:#5eead4;--b:#38bdf8;--ok:#4ade80;--wa:#facc15;--bad:#fb7185}*{box-sizing:border-box}html{scroll-behavior:smooth}body{margin:0;background:radial-gradient(circle at 15% 0,#0d2a42 0,transparent 35%),var(--bg);color:var(--txt);font-family:system-ui,-apple-system,Segoe UI,sans-serif}.app{max-width:880px;margin:auto;padding:0 14px 90px}.top{position:sticky;top:0;z-index:20;background:#07111fe8;backdrop-filter:blur(14px);margin:0 -14px;padding:calc(10px + env(safe-area-inset-top)) 14px 10px;border-bottom:1px solid var(--line);display:flex;justify-content:space-between;align-items:center}.top b{font-size:18px}.top span{font-size:12px;color:var(--a);border:1px solid var(--line);padding:6px 9px;border-radius:99px}.hero{padding:22px 0 10px}.hero h1{font-size:34px;line-height:1.03;margin:0 0 10px;letter-spacing:-1px}.hero p,p{color:var(--mut);line-height:1.45}.stats{display:grid;grid-template-columns:repeat(2,1fr);gap:9px;margin:14px 0}.stat,.card{background:linear-gradient(180deg,#ffffff0b,#ffffff05);border:1px solid var(--line);border-radius:17px}.stat{padding:13px}.stat small{color:var(--mut)}.stat b{display:block;font-size:21px;margin-top:4px}.tabs{position:sticky;top:58px;z-index:15;display:flex;gap:7px;overflow:auto;padding:10px 0 13px;background:linear-gradient(var(--bg) 72%,transparent);scrollbar-width:none}.tabs::-webkit-scrollbar{display:none}.tab{white-space:nowrap;border:1px solid var(--line);background:var(--card);color:var(--mut);border-radius:99px;padding:9px 12px;font-weight:800}.tab.on{background:var(--a);color:#032018;border-color:transparent}.page{display:none}.page.on{display:block}.card{padding:15px;margin:0 0 11px}.card h3{margin:0 0 8px}.call{border:1px solid #5eead455;background:#5eead412;border-radius:14px;padding:13px;margin-bottom:11px}.call b{color:var(--a)}.warn{border:1px solid #facc1545;background:#facc1510;border-radius:14px;padding:13px;margin-bottom:11px}.meal{padding:12px 0;border-top:1px solid var(--line)}.meal:first-child{border-top:0}.meal b{display:block}.meal small{display:block;color:var(--mut);margin-top:4px;line-height:1.4}.macro{color:var(--a);font-weight:800;font-size:12px}.day summary{cursor:pointer;font-weight:900;display:flex;justify-content:space-between}.day .inside{padding-top:8px}.restaurants .card{position:relative}.score{font-size:11px;font-weight:900;border-radius:99px;padding:5px 8px;float:right}.green{background:var(--ok);color:#06220f}.yellow{background:var(--wa);color:#2c2300}.red{background:var(--bad);color:#310713}.order{padding:10px;background:#ffffff08;border:1px solid var(--line);border-radius:12px;color:var(--txt)}.grid{display:grid;gap:9px}.item{padding:12px;border:1px solid var(--line);border-radius:13px;background:#ffffff05}.item b{display:block;margin-bottom:4px}.item span{color:var(--mut);font-size:13px;line-height:1.4}.shop label{display:flex;gap:10px;padding:9px 0;border-bottom:1px solid var(--line);color:var(--mut)}input[type=checkbox]{accent-color:var(--a);width:18px;height:18px}.field{margin-bottom:10px}.field label{display:block;color:var(--mut);font-size:12px;margin-bottom:5px}.field input{width:100%;padding:12px;border-radius:11px;border:1px solid var(--line);background:#06111d;color:var(--txt)}button.primary{width:100%;border:0;border-radius:12px;padding:12px;background:var(--a);color:#032018;font-weight:900}.track{display:flex;justify-content:space-between;gap:10px;padding:11px;border:1px solid var(--line);border-radius:12px;margin-bottom:8px}.track small{color:var(--mut)}.del{border:0;background:transparent;color:var(--bad);font-weight:900}.progress{height:11px;background:#ffffff10;border:1px solid var(--line);border-radius:99px;overflow:hidden}.progress i{display:block;height:100%;width:0;background:linear-gradient(90deg,var(--b),var(--a))}.progtext{display:flex;justify-content:space-between;color:var(--mut);font-size:12px;margin-top:6px}ul{padding-left:19px}li{color:var(--mut);margin:6px 0;line-height:1.4}.foot{color:var(--mut);font-size:11px;line-height:1.45;margin-top:20px}@media(min-width:720px){.stats{grid-template-columns:repeat(4,1fr)}.grid{grid-template-columns:repeat(2,1fr)}.hero h1{font-size:46px}}
</style>
</head>
<body><div class="app">
<header class="top"><b>Cut Lingotto</b><span>84 → 75/76 kg</span></header>
<section class="hero"><h1>Perdere grasso, mantenere muscolo.</h1><p>175 cm · 33 anni · lavoro sedentario · pesi fino a 4×/settimana, di solito 17:30–19:30. Piano pratico senza yogurt greco, cipolla o aglio.</p><div class="progress"><i id="bar"></i></div><div class="progtext"><span id="now">Ora 84,0 kg</span><span id="goal">Target 75,5 kg</span></div><div class="stats"><div class="stat"><small>Calorie iniziali</small><b>~2.000</b><small>1.900–2.050</small></div><div class="stat"><small>Proteine</small><b>160–170 g</b><small>ogni giorno</small></div><div class="stat"><small>Perdita target</small><b>0,4–0,8 kg</b><small>a settimana</small></div><div class="stat"><small>Passi</small><b>7–9k</b><small>progressivi</small></div></div></section>
<nav class="tabs"><button class="tab on" data-p="oggi">Oggi</button><button class="tab" data-p="week">Settimana</button><button class="tab" data-p="fuori">Lingotto</button><button class="tab" data-p="alt">Alternative</button><button class="tab" data-p="veg">Verdure</button><button class="tab" data-p="shop">Spesa</button><button class="tab" data-p="track">Tracker</button></nav>
<section class="page on" id="oggi"><div class="call"><b>Scudo fame prima di pranzo</b><br>30–60 min prima, scegli UNA: 25–30 g whey in acqua; oppure 60–80 g bresaola + mela; oppure 80 g fesa di tacchino + carote/cetrioli. Poi acqua.</div><div class="card"><h3>Giornata tipo palestra</h3><div class="meal"><b>Colazione <span class="macro">~450–500 kcal</span></b><small>30 g whey + 250 ml latte parzialmente scremato + 40 g avena + 1 banana.</small></div><div class="meal"><b>Spuntino <span class="macro">~150–200 kcal</span></b><small>1 frutto + 60 g bresaola oppure budino proteico.</small></div><div class="meal"><b>Pranzo <span class="macro">~600 kcal</span></b><small>180–200 g proteina magra + 70–85 g riso/pasta/cous cous oppure 300–350 g patate + 250–300 g verdure + 5–10 g olio EVO.</small></div><div class="meal"><b>Pre-workout 16:00–16:45</b><small>Banana + 25 g whey oppure 3 gallette + 60–70 g fesa/bresaola.</small></div><div class="meal"><b>Cena post workout <span class="macro">~550–650 kcal</span></b><small>200–250 g pesce/carne magra + verdure abbondanti + una fonte di carboidrati. Se ceni entro 1–2 ore non serve shake post-workout.</small></div></div><div class="warn"><b>Pancia:</b> non si dimagrisce localmente. Guarda media peso 7 giorni + vita all'ombelico + foto ogni 2 settimane. Il gonfiore può cambiare molto da un giorno all'altro.</div><div class="card"><h3>Creatina e proteine</h3><p>Creatina monoidrato: 3–5 g ogni giorno. Le whey sono solo una fonte proteica comoda: usale quando il cibo non basta. La creatina può aumentare l'acqua intramuscolare, quindi non interpretare ogni aumento di peso come grasso.</p></div></section>
<section class="page" id="week"><div id="days"></div></section>
<section class="page restaurants" id="fuori"><div class="call"><b>Regola fuori casa:</b> proteina abbondante + verdure + UNA fonte di carboidrati. Salse a parte. Acqua/zero. Chiedi sempre no cipolla/no aglio.</div><div id="rests"></div></section>
<section class="page" id="alt"><div class="card"><h3>Proteine: ruota queste</h3><div class="grid"><div class="item"><b>Pollo / tacchino</b><span>180–200 g · circa 40–45 g proteine · piastra/air fryer.</span></div><div class="item"><b>Manzo magro</b><span>170–190 g · circa 35–40 g proteine · padella 8–10 min.</span></div><div class="item"><b>Roast beef</b><span>150–180 g · zero cucina · ottimo da ufficio.</span></div><div class="item"><b>Lonza/filetto di maiale</b><span>180–200 g · piastra/air fryer.</span></div><div class="item"><b>Merluzzo/nasello</b><span>220–250 g · surgelato, forno/air fryer.</span></div><div class="item"><b>Salmone</b><span>160–180 g · più grassi: limita olio extra.</span></div><div class="item"><b>Tonno al naturale</b><span>150–160 g sgocciolato · zero cucina.</span></div><div class="item"><b>Gamberi</b><span>200–220 g · padella 5–6 min.</span></div><div class="item"><b>Bresaola</b><span>100–120 g · circa 32–38 g proteine · zero cucina.</span></div><div class="item"><b>Uova + albumi</b><span>2 uova + 250 g albumi · cena rapida.</span></div></div></div><div class="card"><h3>Carboidrati: scegli una base</h3><ul><li>Riso basmati 70–85 g secco</li><li>Pasta 75–90 g secca</li><li>Cous cous 75–85 g secco</li><li>Patate 300–350 g</li><li>Pane integrale 70–100 g</li><li>Farro/orzo 75–85 g secco</li><li>Avena 35–50 g</li></ul></div><div class="card"><h3>Colazioni zero cucina</h3><ul><li>Shake: whey + latte + avena + banana.</li><li>80 g pane integrale + 80–100 g bresaola + pomodoro + frutto.</li><li>Overnight oats preparati la sera prima.</li><li>Budino proteico + banana + 20 g mandorle.</li></ul></div></section>
<section class="page" id="veg"><div class="grid"><div class="item"><b>Crude</b><span>Pomodori, cetrioli, carote, finocchi, lattuga, rucola, radicchio, peperoni se li digerisci.</span></div><div class="item"><b>Microonde 5–8 min</b><span>Broccoli surgelati, fagiolini, spinaci, cavolfiore. Poca acqua, poi limone/spezie.</span></div><div class="item"><b>Air fryer 12–18 min</b><span>Zucchine, melanzane, peperoni, cavolfiore. 190 °C, 5–10 g olio totali.</span></div><div class="item"><b>Padella 8–12 min</b><span>Zucchine, peperoni, funghi, spinaci. Antiaderente e poco olio.</span></div><div class="item"><b>Forno batch</b><span>Teglia grande di zucchine, melanzane, peperoni, carote: 2–3 giorni in una volta.</span></div><div class="item"><b>Condimenti</b><span>Limone, aceto, paprika, peperoncino, rosmarino, basilico, origano, pepe. Controlla i mix pronti per aglio/cipolla.</span></div></div><div class="warn" style="margin-top:10px">Se una verdura ti gonfia sempre, sostituiscila e annotalo. Se il gonfiore è persistente, importante o doloroso, parlane con un medico/dietista.</div></section>
<section class="page" id="shop"><div class="card shop" id="shopping"></div><button class="primary" id="resetshop">Azzera spunte</button></section>
<section class="page" id="track"><div class="card"><div class="field"><label>Data</label><input id="date" type="date"></div><div class="field"><label>Peso (kg)</label><input id="weight" type="number" step="0.1" placeholder="84.0"></div><div class="field"><label>Vita all'ombelico (cm, facoltativo)</label><input id="waist" type="number" step="0.1"></div><div class="field"><label>Nota</label><input id="note" type="text" placeholder="palestra, cena fuori, gonfio..."></div><button class="primary" id="save">Salva misurazione</button></div><div class="card"><h3>Come correggere dopo 14 giorni</h3><ul><li>Media -0,4/-0,8 kg a settimana: non cambiare nulla.</li><li>Meno di ~0,3 kg/settimana per 2 settimane: -100/150 kcal oppure +1.500/2.000 passi.</li><li>Oltre ~0,9 kg/settimana dopo la prima settimana con forza/energia in calo: +100/150 kcal.</li><li>75–76 kg è un checkpoint: addominali visibili dipendono dalla percentuale di grasso, non solo dal peso.</li></ul></div><div id="tracks"></div></section>
<div class="foot">Piano orientativo per adulto sano, non sostituisce una dieta clinica personalizzata. In caso di patologie, farmaci o sintomi gastrointestinali importanti, fai verificare calorie/proteine/integratori da medico o dietista.</div>
</div>
<script>
const week=[
['Lunedì','🏋️', ['Shake whey+latte+40 g avena+banana','80 g riso + 180 g pollo + 250 g zucchine + 5 g EVO','Banana o 2–3 gallette','250 g merluzzo + 300 g patate + 250 g broccoli + 10 g EVO']],
['Martedì','🏋️', ['80 g pane integrale + 90 g bresaola + pomodoro + frutto','80 g cous cous + 160 g tonno + pomodoro/cetriolo + 10 g EVO','25 g whey + 2 gallette','180 g salmone + 300 g patate + 250 g fagiolini']],
['Mercoledì','🚶', ['Overnight: 45 g avena + 30 g whey + latte + mela','80 g pasta + 150 g manzo magro + passata + spinaci','Pera + 80 g fesa tacchino','220 g gamberi + 70 g riso + 300 g verdure + 10 g EVO']],
['Giovedì','🏋️', ['30 g whey + latte + banana + 70 g pane','350 g patate + 200 g lonza + 250 g fagiolini + 10 g EVO','3 gallette + 60 g bresaola','2 uova + 250 g albumi + 80 g pane + spinaci/pomodori']],
['Venerdì','🚶', ['Budino proteico + banana + 30 g whey + 20 g mandorle','80 g farro + 160 g tonno + pomodoro/cetriolo/rucola + 10 g EVO','Frutto + 80 g fesa','190 g manzo magro + 300 g patate + 250 g zucchine + 10 g EVO']],
['Sabato','🏋️', ['80 g pane + 100 g bresaola + frutto','Scelta VERDE al Lingotto oppure 80 g pasta + 200 g merluzzo + verdure','Banana','200 g tacchino + 80 g cous cous + 300 g verdure + 10 g EVO']],
['Domenica','🚶', ['Shake whey+latte+45 g avena+frutto','90 g pasta al pomodoro + 180 g roast beef + insalata','Budino proteico o whey','220 g merluzzo + 300 g patate + 300 g verdure + 10 g EVO']]
];
const rests=[
['green','Poke House','Base metà insalata/metà riso; doppia proteina pollo/salmone/tonno; edamame+cetriolo+carote; salsa poca e a parte.'],
['green','Capatoast','Insalatona Proteica con pollo; dressing/olio controllato. Oppure toast pollo senza maionese.'],
['green','Giovanni Rana','Roast beef con pomodorini/rucola/Parmigiano oppure pollo con pomodorini/Parmigiano.'],
['green','La Piadineria','Belpaese: bresaola, rucola, Parmigiano, EVO al limone. Oppure Leggerezza: tacchino, lattuga, pomodoro, squacquerone.'],
['green','Soogreen','Insalata grande con fonte proteica e molte verdure; dressing a parte. Verifica aglio nelle salse/hummus.'],
['green','Bokok / cinese','Ravioli/dim sum al vapore + pollo/gamberi/manzo con verdure; no aglio/no cipolla; riso piccolo.'],
['yellow','McDonald’s','Insalata con pollo + acqua/zero. Alternativa: 1 McChicken + insalata, senza patatine/dessert.'],
['yellow','Wiener Haus','Insalatona pollo e Praga; maionese a parte, pochi crostini.'],
['yellow','KFC','Insalatona Tender Crispy / Salad Box Pollo + acqua/zero, salsa poca; niente patatine/bucket.'],
['yellow','Kebab','Piatto carne + tanta insalata, poco/niente pane, niente patatine, salse minime; no cipolla e verifica aglio.'],
['red','Rom’Antica','Se vuoi pizza: Margherita, porzione moderata, acqua. Prima fai lo scudo fame.'],
['red','Rossopomodoro','Preferisci secondo grigliato + verdure. Se pizza: Margherita e stop.']
];
const groceries=['Whey ~250 g','Latte parz. scremato 2 L','Bresaola 350–450 g','Fesa tacchino affettata 250 g','Pollo 400 g','Tacchino fresco 250 g','Manzo/roast beef 600–700 g','Lonza/filetto maiale 250 g','Merluzzo/nasello ~1 kg','Salmone 200 g','Gamberi 250 g','Tonno al naturale 4–5 lattine','Uova 6 + albumi 500 g','Budini proteici 3–4','Riso basmati 500 g','Pasta 300 g','Cous cous 250 g','Farro/orzo 200 g','Avena 350 g','Pane integrale','Gallette','Patate 2–2,5 kg','Banane 7–9','Mele/pere 8–10','Zucchine ~1,2 kg','Broccoli 700–900 g','Fagiolini 700–900 g','Spinaci 500–700 g','Pomodori ~1 kg','Cetrioli 3–4','Carote 1 kg','Finocchi 2–3','Peperoni 3–4','Insalata/rucola/radicchio 4–5 buste','Melanzane 2','Olio EVO','Mandorle 150 g','Limoni, aceto e spezie senza aglio/cipolla'];
const $=s=>document.querySelector(s), $$=s=>[...document.querySelectorAll(s)];
$$('.tab').forEach(b=>b.onclick=()=>{$$('.tab').forEach(x=>x.classList.remove('on'));$$('.page').forEach(x=>x.classList.remove('on'));b.classList.add('on');$('#'+b.dataset.p).classList.add('on');scrollTo({top:0,behavior:'smooth'})});
const days=$('#days');week.forEach((d,i)=>{const x=document.createElement('details');x.className='card day';if(i===((new Date().getDay()+6)%7))x.open=true;x.innerHTML=`<summary><span>${d[0]} ${d[1]}</span><span class="macro">~1.950–2.050 kcal</span></summary><div class="inside">${d[2].map((m,j)=>`<div class="meal"><b>${['Colazione','Pranzo','Spuntino / pre-WO','Cena'][j]}</b><small>${m}</small></div>`).join('')}</div>`;days.appendChild(x)});
const rr=$('#rests');rests.forEach(r=>{const x=document.createElement('div');x.className='card';x.innerHTML=`<span class="score ${r[0]}">${r[0]==='green'?'✅ MIGLIORE':r[0]==='yellow'?'⚠️ GESTIBILE':'🍕 OCCASIONALE'}</span><h3>${r[1]}</h3><div class="order">${r[2]}</div>`;rr.appendChild(x)});
function shop(){const st=JSON.parse(localStorage.shop||'{}'),w=$('#shopping');w.innerHTML='<h3>Lista della spesa</h3>';groceries.forEach((g,i)=>{const l=document.createElement('label');l.innerHTML=`<input type="checkbox" data-i="${i}" ${st[i]?'checked':''}><span>${g}</span>`;w.appendChild(l)});$$('#shopping input').forEach(c=>c.onchange=()=>{const s=JSON.parse(localStorage.shop||'{}');s[c.dataset.i]=c.checked;localStorage.shop=JSON.stringify(s)})}shop();$('#resetshop').onclick=()=>{delete localStorage.shop;shop()};
$('#date').value=new Date().toISOString().slice(0,10);
function tracks(){const a=JSON.parse(localStorage.tracks||'[]').sort((x,y)=>y.date.localeCompare(x.date)),w=$('#tracks');w.innerHTML='';a.forEach(r=>{const x=document.createElement('div');x.className='track';x.innerHTML=`<div><b>${r.weight} kg${r.waist?' · vita '+r.waist+' cm':''}</b><br><small>${r.date}${r.note?' · '+r.note:''}</small></div><button class="del" data-d="${r.date}">Elimina</button>`;w.appendChild(x)});$$('.del').forEach(b=>b.onclick=()=>{localStorage.tracks=JSON.stringify(a.filter(x=>x.date!==b.dataset.d));tracks();progress()})}tracks();
$('#save').onclick=()=>{const date=$('#date').value,weight=parseFloat($('#weight').value);if(!date||!weight){alert('Inserisci data e peso');return}let a=JSON.parse(localStorage.tracks||'[]').filter(x=>x.date!==date);a.push({date,weight,waist:$('#waist').value?parseFloat($('#waist').value):null,note:$('#note').value.trim()});localStorage.tracks=JSON.stringify(a);$('#weight').value=$('#waist').value=$('#note').value='';tracks();progress()};
function progress(){const a=JSON.parse(localStorage.tracks||'[]').sort((x,y)=>x.date.localeCompare(y.date)),cur=a.length?+a[a.length-1].weight:84,p=Math.max(0,Math.min(100,(84-cur)/(84-75.5)*100));$('#bar').style.width=p+'%';$('#now').textContent='Ora '+cur.toFixed(1)+' kg';$('#goal').textContent='Target 75,5 kg · '+p.toFixed(0)+'%'}progress();
</script></body></html>
EOF

echo "Android project generated at $APP"
