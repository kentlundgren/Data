# Välja en extern disk för backup

Datum: 2026-12-06. Allmän vägledning. Pris och produkter är exempel från en svensk näthandlare (Netonnet, hämtat 2026-12-06) och kan ha ändrats.

## Kort svar

1. **En backup är en andra kopia på en annan disk.** En enda disk skyddar inte mot att just den disken går sönder. Bäst är att ha en kopia till på ett annat ställe. Det är en allmänt känd tumregel (ofta kallad 3-2-1), som inte är belagd med en källa här.
2. **SSD** (utan rörliga delar) tål stötar bättre och hanterar många små filer snabbt. **Hårddisk** (HDD, med roterande skivor) är billigare per TB. Hur ofta disken kopplas in avgör vilken som passar.
3. **Läs produktens typ noga.** "HDD" i produktnamnet betyder mekanisk hårddisk. Netonnets kategori "Extern SSD-hårddisk" innehåller även mekaniska hårddiskar (se tabell 2).
4. **Data Rescue Service är en försäkring, inte en backup.** Den ger ett försök att rädda data om disken går sönder, utan garanti.
5. **Mät hur mycket du ska säkra innan du köper.** För vanliga filer (dokument, bilder, projekt) räcker ofta 1 TB.

## Steg 1: ta reda på hur mycket du ska säkra

Bestäm först vad som ska med:
- **Bara filer** (dokument, bilder, projekt): oftast några tiotals till några hundra GB.
- **Hela datorn** (en avbild med Windows och program): ofta flera hundra GB.

Mät en mapp i PowerShell (kan ta flera minuter om mappen har hundratusentals filer):

```powershell
$s = Get-ChildItem "C:\Sökväg\till\mappen" -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum
"{0} filer, {1} GB" -f $s.Count, [math]::Round($s.Sum/1GB,1)
```

Programinställningar, cachar och utvecklingsverktyg (till exempel mappar som börjar med punkt) behöver du normalt inte ta med som filer. Lägg på marginal så att disken rymmer flera versioner över tid.

## Steg 2: SSD eller hårddisk

**Stötar och transport:** SSD vinner. Inga rörliga delar innebär att den tål fall och vibrationer bättre, och den är ljudlös.

**Många små filer:** en SSD hanterar sådana klart snabbare än en hårddisk. Det är ett allmänt känt förhållande som inte är mätt här.

**Backup som ligger avstängd i en låda:** här är SSD inte självklart bättre. Flashminne tappar laddning utan ström, och förlusten går snabbare vid värme.
- Branschstandarden JEDEC kräver för vanliga (klient-)SSD en bevarandetid på 1 år vid 30 °C, mätt på en helt sliten disk. Nya diskar klarar normalt betydligt längre ([AnandTech](https://anandtech.com/print/9248/the-truth-about-ssd-data-retention), sekundärkälla från 2015).
- Dell rekommenderar att SSD med data får ström minst var 2,5:e månad ([Dell](https://www.dell.com/support/kbdoc/en-ca/000198930/), gäller servrar).
- Ingen motsvarande siffra för hårddiskar hittades, och mekaniska diskar har egna risker (lager, stötar).

**Om disken kopplas in regelbundet** (till exempel varje vecka) blir risken med SSD liten.

**Pris per TB:** hårddisk är klart billigare, särskilt över 2 TB.

Rimlig slutsats: SSD passar om disken bärs med eller kopplas in ofta. Hårddisk passar för stor volym till lågt pris.

## Tabell 1. Exempel på en hårddisk: Seagate Expansion Portable 4 TB

Netonnet visar följande uppgifter ([produktsidan](https://www.netonnet.se/art/dator-surfplatta/datortillbehor/lagring/portabel-extern-harddisk/seagate-expansion-portable-4tb-hdd/1019758.8912/)).

| Uppgift | Värde | Anmärkning |
|---|---|---|
| Typ | Hårddisk, extern, portabel (HDD) | Mekanisk, rörliga delar |
| Pris | 2 289 kr | Cirka 572 kr per TB |
| Gränssnitt | USB 3.0 (mini-USB typ B-kontakt) | Strömmas via USB |
| Mått och vikt | 80 × 115,3 × 12,6 mm, 159 g | |
| Kombinerad med | Seagate Rescue Data Recovery | |
| Garantitid | Anges inte på sidan | Se avsnittet om Data Rescue |

## Tabell 2. Netonnets kategori "Extern SSD-hårddisk" (10 produkter, 2026-12-06)

Kategorin är [Extern SSD-hårddisk](https://www.netonnet.se/art/dator-surfplatta/datortillbehor/lagring/extern-ssd-harddisk).

| Produkt | Typ | Kapacitet | Pris | Kr per TB |
|---|---|---|---|---|
| Toshiba Canvio Ready 1 TB | **HDD** | 1 TB | 1 199 kr | 1 199 |
| Toshiba Canvio Ready 2 TB | **HDD** | 2 TB | 1 499 kr | 750 |
| Toshiba Canvio Ready 4 TB | **HDD** | 4 TB | 2 199 kr | 550 |
| Kingston XS1000 | SSD | 1 TB | 2 590 kr | 2 590 |
| Kingston XS1000 | SSD | 2 TB | 3 490 kr | 1 745 |
| Kingston XS1000R | SSD | 1 TB | 2 590 kr | 2 590 |
| Kingston XS1000R | SSD | 2 TB | 3 799 kr | 1 900 |
| Samsung T9 | SSD | 1 TB | 2 747 kr | 2 747 |
| Samsung T7 Portable | SSD | 1 TB | 2 999 kr | 2 999 |
| Seagate Game Drive (PlayStation) | SSD | 2 TB | 2 990 kr | 1 495 |

Toshiba Canvio Ready är mekaniska hårddiskar (Toshiba för dem under sin hårddiskserie, se [Toshiba Canvio Ready](https://storage.toshiba.com/consumer-hdd/external/canvio-ready)). Läsning av tabellen:
- En SSD kostar ungefär 2,5–4 gånger mer per TB än en HDD.
- Största SSD i kategorin är 2 TB.
- Seagate Game Drive är licensierad för PlayStation. Den fungerar troligen även på dator, men det är inte kontrollerat här.
- Kategorin [Portabel extern hårddisk](https://www.netonnet.se/art/dator-surfplatta/datortillbehor/lagring/portabel-extern-harddisk) är inte genomgången.

## Tabell 3. Förslag att jämföra (priser Netonnet 2026-12-06)

| Modell | Kapacitet | Pris | Hastighet (läs) | Garanti | Anmärkning |
|---|---|---|---|---|---|
| Kingston XS1000 | 1 TB | 2 590 kr | upp till 1 050 MB/s | 5 år | Lättast (28,7 g). Billigaste SSD här |
| Samsung T9 | 1 TB | 2 747 kr | upp till 2 000 MB/s | 5 år | Stötsäker upp till 3 m enligt Netonnet. Kräver USB 3.2 Gen 2x2 för full fart |
| Kingston XS1000 | 2 TB | 3 490 kr | upp till 1 050 MB/s | 5 år | Utrymme för flera versioner över tid |
| Samsung T7 Portable | 1 TB | 2 999 kr | upp till 1 050 MB/s | 3 år | Dyrare och kortare garanti än de två ovan |
| *Referens:* Seagate Expansion | 4 TB (HDD) | 2 289 kr | inte angiven | okänd | Mekanisk |

Garantitiderna kommer från tillverkarnas egna sidor ([Kingston XS1000](https://kingston.com/datasheets/XS1000_en.pdf) och [Samsungs garantivillkor](https://download.semiconductor.samsung.com/resources/warranty/Portable_SSD_Full_Warranty_Statement_English.pdf)), lästa via sökresultat. Kontrollera att butiken säljer dem med samma garanti i Sverige. Kingston XS1000R finns också, och skillnaden mot XS1000 är inte undersökt.

**Kontrollera datorns USB-portar.** Samsung T9:s toppfart på 2 000 MB/s kräver en port av typen USB 3.2 Gen 2x2 (20 Gbit/s), som saknas i många bärbara datorer. Datorns specifikation anger vilken hastighet varje port har.

## Vad Data Rescue Service är

Seagate bygger in tjänsten i många av sina externa och interna diskar. Det Seagate själv skriver i sina [villkor för Data Recovery Services](https://www.seagate.com/gb/en/legal/sales-and-promotion/data-recovery/):

- **Ett försök per disk.** Seagate använder "reasonable efforts" och befintlig teknik, "one-time only per storage device".
- **Ingen garanti.** "We do not guarantee that any data will be recovered." Försöket kan till och med göra datan omöjlig att rädda.
- **Disken skickas till ett labb.** Det kan ligga i ett annat land, och du kan få stå för tull och skatter.
- **Garantin måste gälla.** Seagate tar inte emot enheter där garantin har gått ut eller aldrig funnits.
- **Plasthöljet kastas.** Vid externa diskar tas höljet bort och slängs, och bara den inre disken kan skickas tillbaka.
- **Krypterade diskar** kräver att du lämnar lösenordet, annars görs ingen återställning.
- **Disk som blir kvar** 60 dagar efter leverans till labbet räknas som övergiven och kan kasseras.
- **Seagate rekommenderar själv att du har en backup** innan du skickar in.

Från Seagates produktsida och datablad (läst via sökresultat, inte i original): tjänsten omfattar ett återställningsförsök i labb, och uppskattad tid är normalt 30 arbetsdagar. Den är inte tillgänglig i alla länder ([Seagate Rescue](https://www.seagate.com/products/rescue-data-recovery/)). Ett äldre datablad för en systermodell anger olika tider per region: Amerika 1 år, EMEA 2 år, Asien 3 år ([Seagate datablad](https://www.seagate.com/www-content/datasheets/pdfs/expansion-portable-DS1842-7-1911-GB-en_GB.pdf)). Det är inte kontrollerat för en viss modell eller för Sverige.

**Bedömning.** Tjänsten är ett plus, men ett litet. Du får ett försök och inget löfte, och diskens garanti sätter tidsgränsen. Den ersätter inte en andra kopia av datan. Kontrollera garantitiden före köp om det spelar roll.

## När en disk börjar krångla

Det här är erfarenhetsråd och inte belagt med en källa:
- **Skriv inget mer till disken**, och kör inte `chkdsk /F` eller formatering innan du har kopierat det viktiga. Chkdsk skriver till disken.
- **Prova en annan kabel och en annan USB-port.** Det är ofta orsaken till krångel hos USB-diskar.
- **Titta i Windows händelselogg** (Loggar > System, källorna `disk` och `Ntfs`). Upprepade fel där tyder på ett verkligt problem och inte bara ett missljud.
- **Kopiera det viktiga till en annan disk först**, och köp ersättningsdisken därefter.

## Det som inte är undersökt eller verifierat

- Garantitid och Rescue-tid för en viss modell i Sverige.
- Netonnets kategori "Portabel extern hårddisk" i sin helhet, och priser hos andra butiker.
- Priset för kommersiell dataräddning hos fristående firmor.
- Seagates egna sidor blockerade automatisk hämtning, så Seagates produktsida och datablad är lästa via sökresultat, inte i original.

## Källor

Alfabetisk lista. Hämtdatum 2026-12-06 om inget annat anges. Netonnet och Seagate blockerade automatisk länkkontroll (`curl`), och Netonnets sidor och Seagates villkor är öppnade i webbläsaren. Övriga länkar är inte kontrollerade med `curl`.

- AnandTech (2015) *The Truth About SSD Data Retention*. Tillgänglig: https://anandtech.com/print/9248/the-truth-about-ssd-data-retention. *(Förklarar JEDEC:s krav på bevarandetid; sekundärkälla, läst via sökresultat.)*
- Dell (u.å.) *PowerEdge: Data Retention Occur with SSD or NVMe Drives Due to Prolonged Power off*. Tillgänglig: https://www.dell.com/support/kbdoc/en-ca/000198930/. *(Tillverkarens råd om ström till SSD; gäller servrar, läst via sökresultat.)*
- Kingston (u.å.) *XS1000 External SSD, datablad*. Tillgänglig: https://kingston.com/datasheets/XS1000_en.pdf. *(Garanti, hastighet och kapacitet för XS1000; läst via sökresultat.)*
- Netonnet (2026) *Extern SSD-hårddisk*. Tillgänglig: https://www.netonnet.se/art/dator-surfplatta/datortillbehor/lagring/extern-ssd-harddisk. *(Produktlista, priser och kategoritext.)*
- Netonnet (2026) *Seagate Expansion Portable 4TB HDD*. Tillgänglig: https://www.netonnet.se/art/dator-surfplatta/datortillbehor/lagring/portabel-extern-harddisk/seagate-expansion-portable-4tb-hdd/1019758.8912/. *(Pris, teknisk specifikation och text om Data Rescue Service.)*
- Samsung (u.å.) *Portable SSD Full Warranty Statement*. Tillgänglig: https://download.semiconductor.samsung.com/resources/warranty/Portable_SSD_Full_Warranty_Statement_English.pdf. *(Garantitid för T7 (3 år) och T9 (5 år); läst via sökresultat, den engelska versionen.)*
- Seagate (u.å.) *Data Recovery* (Rescue). Tillgänglig: https://www.seagate.com/products/rescue-data-recovery/. *(Beskrivning av tjänsten; läst via sökresultat.)*
- Seagate (u.å.) *Expansion Portable, datablad DS1842.7*. Tillgänglig: https://www.seagate.com/www-content/datasheets/pdfs/expansion-portable-DS1842-7-1911-GB-en_GB.pdf. *(Regionala tider för Rescue på en systermodell; läst via sökresultat.)*
- Seagate (u.å.) *Seagate Data Recovery Services Terms and Conditions*. Tillgänglig: https://www.seagate.com/gb/en/legal/sales-and-promotion/data-recovery/. *(Villkor för tjänsten, läst i original.)*
- Toshiba (u.å.) *Canvio Ready*. Tillgänglig: https://storage.toshiba.com/consumer-hdd/external/canvio-ready. *(Visar att Canvio Ready är en hårddisk; läst via sökresultat.)*
