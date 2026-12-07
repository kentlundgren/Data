/*
  index.js
  Interaktivitet för sidan "Välja extern disk för backup" (index.html).

  Fyra saker hanteras här:
    1. Beslutshjälp: fyra frågor ger en rekommendation (SSD eller hårddisk, och storlek).
    2. Kalkylator: hur stor disk som behövs, och Tabell 3.
    3. Rubrikankare (#) och förklaringsrutor vid termer (hovring, fokus och tryck).
    4. Rutan om teknik och metod (modal) från hörnknappen "</> teknik".

  Priserna i PRISER ska stämma med Tabell 2 i index.html (de billigaste alternativen
  per storlek hos Netonnet 2026-12-06). Ändras ett pris ändras båda ställena.

  Historik:
    2026-12-06  Version 1.0: skapad.
    UPPDATERING 2026-12-07: ingen kodändring. Version 3.4 (delas med index.html).
    UPPDATERING 2026-12-07: stäng och öppna infällbara bilder. Version 3.3 (delas med index.html).
    UPPDATERING 2026-12-07: ingen kodändring. Version 3.2 (delas med index.html).
    UPPDATERING 2026-12-07: ingen kodändring. Version 3.1 (delas med index.html).
    UPPDATERING 2026-12-07: ingen kodändring. Version 3.0 (delas med index.html).
    UPPDATERING 2026-12-07: ingen kodändring. Version 2.9 (delas med index.html).
    UPPDATERING 2026-12-07: ingen kodändring. Version 2.8 (delas med index.html).
    UPPDATERING 2026-12-07: ingen kodändring. Version 2.7 (delas med index.html).
    UPPDATERING 2026-12-07: knappen "Kopiera länk" i avsnittet Dela sidan. Version 2.6 (delas med index.html).
    UPPDATERING 2026-12-07: ingen kodändring. Version 2.5 (delas med index.html).
    UPPDATERING 2026-12-07: ingen kodändring. Version 2.4 (delas med index.html).
    UPPDATERING 2026-12-07: ingen kodändring. Version 2.3 (delas med index.html).
    UPPDATERING 2026-12-07: ingen kodändring. Version 2.2 (delas med index.html).
    UPPDATERING 2026-12-07: ingen kodändring. Version 2.1 (delas med index.html).
    UPPDATERING 2026-12-07: ingen kodändring. Version 2.0 (delas med index.html).
    UPPDATERING 2026-12-06: ingen kodändring. Version 1.9 (delas med index.html).
    UPPDATERING 2026-12-06: ingen kodändring. Version 1.8 (delas med index.html).
    UPPDATERING 2026-12-06: ingen kodändring. Version 1.7 (delas med index.html).
    UPPDATERING 2026-12-06: ingen kodändring. Version 1.6 (delas med index.html).
    UPPDATERING 2026-12-06: ingen kodändring. Version 1.5 (delas med index.html).
    UPPDATERING 2026-12-06: ingen kodändring; kopieringsguiden är statisk HTML. Version 1.4 (delas med index.html).
    UPPDATERING 2026-12-06: ingen kodändring; Tabell 4 och avsnittet "Så fungerar en backup.cmd" är statisk HTML. Version 1.3.
    UPPDATERING 2026-12-06: ingen kodändring; avsnittet "Regelbunden backup" är statisk HTML. Version 1.2.
    UPPDATERING 2026-12-06: ingen kodändring; Tabell 4 och kopieringsguiden är statisk HTML. Version 1.1 (delas med index.html).
*/

document.addEventListener("DOMContentLoaded", function () {

  /* -------------------------------------------------------------
     Priser (kr), billigaste alternativet per storlek, Netonnet 2026-12-06.
     null = ingen sådan produkt hittades i kategorierna.
     ------------------------------------------------------------- */
  const PRISER = {
    1: { hdd: 1199, ssd: 2590 },
    2: { hdd: 1499, ssd: 3490 },
    4: { hdd: 2199, ssd: null },
    5: { hdd: 2490, ssd: null },
    6: { hdd: 3899, ssd: null }
  };

  // Storlekar som visas i Tabell 3 (5 och 6 TB finns i PRISER för beslutshjälpen)
  const STORLEKAR = [1, 2, 4];

  const BYTE_PER_TB = 1e12;           // tillverkarens TB
  const BYTE_PER_GIB = 1073741824;    // Windows "GB" är i själva verket GiB

  function kr(tal) {
    return tal.toLocaleString("sv-SE") + " kr";
  }

  function nominellGiB(tb) {
    return tb * BYTE_PER_TB / BYTE_PER_GIB;
  }

  /* -------------------------------------------------------------
     1) Beslutshjälp
     ------------------------------------------------------------- */
  const qFrekvens = document.getElementById("q-frekvens");
  const qBars = document.getElementById("q-bars");
  const qData = document.getElementById("q-data");
  const qBudget = document.getElementById("q-budget");
  const beslutResultat = document.getElementById("beslut-resultat");

  // Minsta storlek (TB) som rymmer behovet i GB (Utforskarens GB, alltså GiB)
  function minstaStorlek(behovGiB) {
    const kandidater = [1, 2, 4, 5, 6, 8];
    for (const tb of kandidater) {
      if (nominellGiB(tb) >= behovGiB) { return tb; }
    }
    return null;
  }

  function prisFor(tb, typ) {
    return PRISER[tb] ? PRISER[tb][typ] : null;
  }

  function visaBeslut() {
    const data = Number(qData.value);
    const behov = data * 2 * 1.2;
    const storlek = minstaStorlek(behov);

    // SSD-poäng enligt tumreglerna på sidan
    let poang = 0;
    if (qBars.value === "ja") { poang += 2; }
    if (qBars.value === "ibland") { poang += 1; }
    if (qFrekvens.value === "vecka") { poang += 1; }
    if (qFrekvens.value === "sallan") { poang -= 1; }

    const skal = [];
    skal.push("Behov: ca " + Math.round(behov) + " GB (dubbla datamängden plus 20 % marginal). Minsta vanliga storlek som rymmer det: " +
      (storlek === null ? "mer än 8 TB (inte undersökt)" : storlek + " TB") + ".");

    let typ;
    if (storlek !== null && storlek > 2) {
      typ = "hdd";
      skal.push("SSD över 2 TB hittades inte hos Netonnet, så det blir hårddisk.");
    } else if (poang >= 2) {
      typ = "ssd";
      skal.push("Disken bärs med eller kopplas in ofta (" + poang + " poäng). Då väger SSD:s tålighet mot stötar tyngst.");
    } else if (poang <= 0) {
      typ = "hdd";
      skal.push("Disken står still eller kopplas in sällan (" + poang + " poäng). Då väger priset per TB tyngst, och en SSD i en låda kan tappa data utan ström.");
    } else {
      typ = "ssd";
      skal.push("Båda typerna är rimliga (" + poang + " poäng). SSD föreslås om budgeten räcker, annars hårddisk.");
    }

    let pris = storlek === null ? null : prisFor(storlek, typ);
    const budget = Number(qBudget.value);
    let rad2 = "";
    if (pris !== null && pris > budget) {
      // Försök med den andra typen, och annars konstatera att det inte ryms
      const annan = typ === "ssd" ? "hdd" : "ssd";
      const prisAnnan = prisFor(storlek, annan);
      if (prisAnnan !== null && prisAnnan <= budget) {
        rad2 = "Rekommenderat alternativ (" + typ.toUpperCase() + ", " + kr(pris) + ") ryms inte i budgeten. Billigare alternativ som ryms: " +
          annan.toUpperCase() + " på " + storlek + " TB för " + kr(prisAnnan) + ".";
        typ = annan;
        pris = prisAnnan;
      } else {
        rad2 = "Det rekommenderade (" + kr(pris) + ") ryms inte i budgeten, och inget alternativ i samma storlek gör det i exemplen. Prova en lägre budgetgräns eller färre versioner i kalkylatorn.";
      }
    }

    beslutResultat.innerHTML = "";
    const p1 = document.createElement("p");
    p1.className = "stor";
    p1.textContent = storlek === null
      ? "Behovet är större än vad exemplen täcker. Rekommendation: hårddisk, större än 8 TB eller flera diskar."
      : "Rekommendation: " + (typ === "ssd" ? "SSD" : "hårddisk (HDD)") + ", " + storlek + " TB" +
        (pris !== null ? ", från ca " + kr(pris) + " hos Netonnet" : "");
    beslutResultat.appendChild(p1);

    const ul = document.createElement("ul");
    skal.forEach(function (t) {
      const li = document.createElement("li");
      li.textContent = t;
      ul.appendChild(li);
    });
    beslutResultat.appendChild(ul);

    if (rad2) {
      const p2 = document.createElement("p");
      p2.className = "varning";
      p2.textContent = rad2;
      beslutResultat.appendChild(p2);
    }

    const p3 = document.createElement("p");
    p3.className = "note";
    p3.textContent = "Kom ihåg: en backup är en andra kopia. Disken ska inte vara den enda platsen där filerna finns.";
    beslutResultat.appendChild(p3);
  }

  [qFrekvens, qBars, qData, qBudget].forEach(function (el) {
    el.addEventListener("change", visaBeslut);
  });
  visaBeslut();

  /* -------------------------------------------------------------
     2) Kalkylator
     ------------------------------------------------------------- */
  const kData = document.getElementById("k-data");
  const kVersioner = document.getElementById("k-versioner");
  const kTillvaxt = document.getElementById("k-tillvaxt");
  const kAr = document.getElementById("k-ar");
  const kMarginal = document.getElementById("k-marginal");
  const kalkResultat = document.getElementById("kalk-resultat");
  const tabell3 = document.querySelector("#tabell3 tbody");

  function tal(el, standard) {
    const v = parseFloat(String(el.value).replace(",", "."));
    return isFinite(v) && v >= 0 ? v : standard;
  }

  function raknaKalkylator() {
    const data = tal(kData, 0);
    const versioner = Math.max(1, tal(kVersioner, 1));
    const tillvaxt = tal(kTillvaxt, 0) / 100;
    const ar = tal(kAr, 0);
    const marginal = tal(kMarginal, 0) / 100;

    const behovGiB = data * versioner * Math.pow(1 + tillvaxt, ar) * (1 + marginal);
    const behovTB = behovGiB * BYTE_PER_GIB / BYTE_PER_TB;
    const storlek = minstaStorlek(behovGiB);

    kalkResultat.innerHTML = "";
    const p1 = document.createElement("p");
    p1.className = "stor";
    p1.textContent = "Behov: ca " + Math.round(behovGiB).toLocaleString("sv-SE") + " GB i Utforskaren, alltså ca " +
      behovTB.toLocaleString("sv-SE", { maximumFractionDigits: 2 }) + " TB.";
    kalkResultat.appendChild(p1);

    const p2 = document.createElement("p");
    p2.textContent = storlek === null
      ? "Behovet är större än de vanliga storlekarna upp till 8 TB. Dela upp backupen på flera diskar."
      : "Minsta vanliga storlek som rymmer det: " + storlek + " TB.";
    kalkResultat.appendChild(p2);

    // Tabell 3
    tabell3.innerHTML = "";
    STORLEKAR.forEach(function (tb) {
      const tr = document.createElement("tr");
      const rymmer = nominellGiB(tb);
      const racker = rymmer >= behovGiB;

      function cell(text, klass) {
        const td = document.createElement("td");
        td.textContent = text;
        if (klass) { td.className = klass; }
        tr.appendChild(td);
      }
      cell(tb + " TB");
      cell(Math.round(rymmer).toLocaleString("sv-SE"));
      cell(racker ? "Ja" : "Nej", racker ? "ok" : "nej");
      const hdd = prisFor(tb, "hdd");
      const ssd = prisFor(tb, "ssd");
      cell(hdd !== null ? "från " + kr(hdd) : "ingen hittad");
      cell(ssd !== null ? "från " + kr(ssd) : "ingen hittad");
      tabell3.appendChild(tr);
    });
  }

  [kData, kVersioner, kTillvaxt, kAr, kMarginal].forEach(function (el) {
    el.addEventListener("input", raknaKalkylator);
  });
  raknaKalkylator();

  /* -------------------------------------------------------------
     3a) Rubrikankare: klickbart # vid varje H2 och H3 med id
     ------------------------------------------------------------- */
  document.querySelectorAll("main h2[id], main h3[id]").forEach(function (rubrik) {
    const ankare = document.createElement("a");
    ankare.className = "ankare";
    ankare.href = "#" + rubrik.id;
    ankare.textContent = "#";
    ankare.setAttribute("aria-label", "Länk till rubriken " + rubrik.textContent.trim());
    rubrik.classList.add("har-ankare");
    rubrik.appendChild(ankare);

    // Klick på rubriken gör samma sak som klick på #
    rubrik.addEventListener("click", function (e) {
      if (e.target.closest("a, button") || String(window.getSelection())) { return; }
      ankare.click();
    });
  });

  /* -------------------------------------------------------------
     3b) Förklaringsruta vid termer
     ------------------------------------------------------------- */
  const ruta = document.createElement("div");
  ruta.className = "exempel-tip";
  ruta.setAttribute("aria-hidden", "true"); // skärmläsaren får texten via aria-describedby
  ruta.hidden = true;
  document.body.appendChild(ruta);

  let last = null; // termen vars ruta har låsts öppen med ett tryck

  function visaTip(el) {
    ruta.textContent = document.getElementById(el.dataset.tip).textContent;
    ruta.hidden = false;
    const r = el.getBoundingClientRect();
    const bredd = document.documentElement.clientWidth;
    const vanster = Math.max(8, Math.min(r.left, bredd - ruta.offsetWidth - 8));
    let topp = r.bottom + 8;
    if (topp + ruta.offsetHeight > window.innerHeight - 8) {
      topp = Math.max(8, r.top - ruta.offsetHeight - 8);
    }
    ruta.style.left = vanster + "px";
    ruta.style.top = topp + "px";
  }

  function doljTip() {
    ruta.hidden = true;
    if (last) {
      last.setAttribute("aria-expanded", "false");
      last = null;
    }
  }

  document.querySelectorAll(".term[data-tip]").forEach(function (el) {
    el.setAttribute("aria-expanded", "false");
    el.addEventListener("mouseenter", function () { if (!last) { visaTip(el); } });
    el.addEventListener("focus", function () { if (!last) { visaTip(el); } });
    el.addEventListener("mouseleave", function () { if (!last) { ruta.hidden = true; } });
    el.addEventListener("blur", function () { if (!last || last === el) { doljTip(); } });
    // Tryck eller klick låser rutan öppen. Ett nytt tryck stänger den.
    el.addEventListener("click", function (e) {
      e.stopPropagation();
      if (last === el) { doljTip(); return; }
      doljTip();
      last = el;
      el.setAttribute("aria-expanded", "true");
      visaTip(el);
    });
  });

  document.addEventListener("click", function () { doljTip(); });
  document.addEventListener("keydown", function (e) {
    if (e.key === "Escape") { doljTip(); }
  });
  window.addEventListener("scroll", doljTip, true);
  window.addEventListener("resize", doljTip);

  /* -------------------------------------------------------------
     4) Rutan om teknik och metod (modal)
     ------------------------------------------------------------- */
  const techBtn = document.getElementById("techBtn");
  const techModal = document.getElementById("techModal");
  const techClose = document.getElementById("techClose");

  function oppnaRuta() {
    techModal.classList.add("show");
    techClose.focus();
  }

  function stangRuta() {
    techModal.classList.remove("show");
    techBtn.focus();
  }

  techBtn.addEventListener("click", oppnaRuta);
  techClose.addEventListener("click", stangRuta);
  techModal.addEventListener("click", function (e) {
    if (e.target === techModal) { stangRuta(); }
  });
  document.addEventListener("keydown", function (e) {
    if (e.key === "Escape" && techModal.classList.contains("show")) { stangRuta(); }
  });

});

/* Dela sidan: kopiera en länk till urklipp. */
document.querySelectorAll('.kopiera-lank').forEach(function (knapp) {
  knapp.addEventListener('click', function () {
    var lank = knapp.getAttribute('data-lank');
    var klart = function (text) {
      knapp.textContent = text;
      setTimeout(function () { knapp.textContent = 'Kopiera länk'; }, 2000);
    };
    if (!navigator.clipboard) { klart('Markera länken och kopiera'); return; }
    navigator.clipboard.writeText(lank).then(function () { klart('Kopierad'); }, function () { klart('Markera länken och kopiera'); });
  });
});

/* Infällbara bilder: krysset stänger, och en länk till bildens ankare öppnar den. */
document.querySelectorAll('.stang-bild').forEach(function (knapp) {
  knapp.addEventListener('click', function () {
    var falla = knapp.closest('details');
    falla.open = false;
    falla.closest('figure').scrollIntoView({ block: 'center' });
  });
});
function oppnaLankadBild() {
  var mal = location.hash && document.getElementById(location.hash.slice(1));
  var falla = mal && mal.querySelector('details.falla');
  if (falla) { falla.open = true; }
}
window.addEventListener('hashchange', oppnaLankadBild);
oppnaLankadBild();
