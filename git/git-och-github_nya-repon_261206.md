# Git och GitHub: så skapar du ett nytt repo och arbetar smart

Datum: 2026-12-06. Utgångspunkt: mappen `Data` i Cursor, som ännu inte är ett repo (se bild 2 nedan). Guiden gäller även nästa gång du skapar ett nytt repo.

## Kort svar på dina frågor

**Ska jag trycka på Initialize Repository först och sedan Publish to GitHub?**
Ja, i den ordningen är det säkrast. Dessförinnan bör en README finnas och första commit göras, se avsnittet "Steg för steg".

**Är ett Data-repo lämpligt?**
Ja. Håll personliga uppgifter utanför repot (i en mapp som `.gitignore` utesluter) eller välj **Private** när du publicerar, och använd samma namn på disken och på GitHub. Skälen står under "Är ett Data-repo lämpligt?".

## Vad bilderna visar

Skärmdumparna ligger lokalt i mappen `Bilder`, som inte följer med till GitHub (se `.gitignore`). Beskrivningarna nedan ersätter dem.

**Bild 1: Utforskaren.** Mappen `Data` ligger i OneDrive och innehåller en enda undermapp med grön bock (synkad av OneDrive). Ingen `.git`-mapp syns, men den skulle vara dold. Kontrollera att inget repo finns i mappen eller i någon mapp ovanför innan du skapar ett nytt.

**Bild 2: Cursor, vyn Source Control.**

Texten säger att mappen "doesn't have a Git repository". Två knappar finns: *Initialize Repository* (din gula pil) och *Publish to GitHub* (din gröna pil). Statusraden längst ned visar mappnamnet `Data`.

## Tabell 1. De två knapparna i bild 2

| Knapp | Vad den gör | Vad den inte gör |
|---|---|---|
| Initialize Repository | Kör `git init`: skapar en dold mapp `.git` och gör mappen till ett lokalt repo | Skapar ingenting på GitHub |
| Publish to GitHub | Skapar ett nytt repo på GitHub, kopplar mappen till det (en så kallad *remote*, standardnamn `origin`) och skickar dina commits dit. Du väljer privat eller publikt, och namnet föreslås som mappnamnet | Ersätter inte en commit: det som ska skickas måste vara incheckat |

Källorna är inte helt överens om hur knappen beter sig i en mapp utan repo. Visual Studio Codes dokumentation beskriver Publish som ett steg efter att repot finns, medan vissa guider visar att knappen klarar hela kedjan. Gör du båda stegen i ordning fungerar det i båda fallen. Cursor bygger på VS Code, men knapparna är inte provade i alla versioner av Cursor.

## Är ett Data-repo lämpligt?

**För:**
- Ett repo per ämnesmapp är ett vanligt och bra mönster.
- Mappen ska inte ligga inuti ett annat repo, så att det nya repot inte blir ett repo-i-repo. Kontrollera med `git rev-parse --show-toplevel`.
- Namnet ska vara ledigt på ditt konto. Kontrollera med `gh repo view <konto>/<namn>`: får du felet "Could not resolve to a Repository" är namnet ledigt.
- Innehållet är textfiler (`.md`), som git hanterar bra och där du kan se skillnaderna mellan versioner i Cursor.

**Mot och att tänka på:**
- **Personliga uppgifter hör inte hemma i ett publikt repo.** Mätningar av dina egna diskar, mappnamn och sökvägar är exempel. Håll dem i en mapp som `.gitignore` utesluter (här `privat/`), eller välj **Private** när du publicerar. Ett privat repo kan du göra publikt senare, men något du en gång publicerat kan redan ha kopierats.
- **Namnet `Data` är brett.** Det fungerar så länge mappen samlar analyser. Blir den en samling av helt olika saker kan undermappar per ämne (som `backup` och `git`) hålla ordning.
- **Repot ligger i OneDrive.** Mappen `.git` synkas då av OneDrive, vilket är bra för säkerhetskopian men kan ge konflikter om samma repo ändras på två datorer samtidigt. Arbeta på en dator i taget och låt OneDrive bli klar (grön bock) innan du byter.

## Privat eller publik: kostar det pengar?

**Nej, privata repon är gratis på GitHub Free.** GitHub skriver att ett gratiskonto kan ha obegränsat antal privata repon ([About GitHub's plans](https://docs.github.com/en/get-started/learning-about-github/githubs-plans)), men med färre funktioner än publika. Du ser vilka av dina repon som är privata med `gh repo list <konto>`.

**Det som inte är gratis i privata repon** är bland annat **GitHub Pages** (de renderade sidorna du länkar som "Live"). På Free finns Pages bara i publika repon. Det spelar ingen roll för `Data`, som inte har någon live-sida.

**Så blir det privat:**
- När du klickar Publish to GitHub (bild 2, grön pil) frågar Cursor vilket slags repo det ska bli. Välj alternativet **private**. VS Code erbjuder valet, och det brukar visas som två alternativ, privat och publikt. Dialogen är inte provad i alla versioner av Cursor.
- Du kan ändra senare på github.com under repots Settings > General > Danger Zone > Change visibility.
- Terminalen: `gh repo create Data --private ...` (se kommandot ovan).

**Uppfattningen att "allt blir publikt"** stämmer för repon som skapats som publika. Att ett repo är publikt beror på valet vid skapandet, inte på att kontot är gratis. Att pusha till ett privat repo gör det inte publikt.

**Följd av att repot är privat:** länkarna i `README.md` (till `github.com/kentlundgren/Data/blob/main/...`) fungerar bara när du är inloggad på GitHub. Andra kan inte öppna dem.

**Gör inte publikt i efterhand utan eftertanke.** Ändrar du ett repo från privat till publikt blir hela historiken synlig, även filer du tagit bort. Ändrar du från publikt till privat kan någon redan ha kopierat innehållet.

## Steg för steg

1. **Mappkontroll.** Se att mappen inte redan ligger i ett repo: kör `git rev-parse --show-toplevel` i mappen. Får du felet "not a git repository" är det rätt.
2. **Skapa README.md** i mappens rot (finns nu i `Data`). Den ska ha Live-länk överst om det finns en GitHub Pages-sida, och avsnittet `## Repo` sist med GitHub-adress och lokal sökväg.
3. **Lägg vid behov till `.gitignore`** för filer som inte ska följa med (lösenord, nycklar, stora filer, temporära filer). I `Data` utesluter den mappen `privat/`, där personliga mätningar och analyser ligger.
4. **Klicka Initialize Repository** (bild 2, gul pil). Nu visas filerna som ändringar i panelen.
5. **Skriv ett commit-meddelande och checka in** (till exempel "Första version: README, backup och git"). Det gör du själv i Cursor.
6. **Klicka Publish to GitHub** (bild 2, grön pil). Välj **Private** och behåll namnet `Data`.
7. **Kontrollera på GitHub** att repot syns, att README visas, och att namnet stämmer med mappen.

Samma sak i terminalen, om du hellre gör så:

```powershell
git init
git add .
git commit -m "Första version"
gh repo create Data --private --source=. --remote=origin --push
```

Det sista kommandot kräver att `gh` är inloggat. Kontrollera med `gh auth status`.

## Smarta arbetsvanor

1. **Ett repo per ämne**, inte ett per fil och inte ett för allt. Skapa aldrig ett repo inuti ett annat (ett så kallat nästlat repo): kontrollera med `git rev-parse --show-toplevel` före `git init`.
2. **Samma namn lokalt och på GitHub.** Skapar du repot från Cursor föreslås mappnamnet, så behåll det.
3. **Börja med README.** Den som öppnar repot (du själv om ett år) ska direkt se vad det är, och var det ligger på disken.
4. **Privat som standard.** Gör ett repo publikt först när du har läst igenom innehållet med den tanken.
5. **Checka aldrig in hemligheter** (lösenord, API-nycklar, personnummer). Det som en gång checkats in finns kvar i historiken även om du tar bort filen. Använd `.gitignore`.
6. **Stora filer.** GitHub stoppar enskilda filer över 100 MB (se GitHubs dokumentation). Lägg stora filer, som diskavbilder, utanför repot.
7. **Små, tydliga commits.** En commit per sammanhängande ändring, med ett meddelande som säger vad som ändrats och varför. Då går det att backa ett steg.
8. **Titta före du checkar in.** Kör `git status` eller läs ändringarna i Source Control-panelen. Det är där du ser vad som faktiskt följer med.
9. **Hämta före du skickar.** Om du arbetar från mer än en plats: kör `git pull` före `git push`.
10. **Backa säkert.** Ändringar som inte är incheckade kan du kasta med `git restore <fil>` (det går inte att ångra). Incheckade ändringar kan du ångra med `git revert`, som skapar en ny commit i stället för att skriva om historiken.

## Källor

Alfabetisk lista. Hämtdatum 2026-12-06. Planbeskrivningen är läst i original i webbläsaren. De övriga två är lästa via sökresultat, inte i original. Länkarna är inte kontrollerade med `curl`.

- GitHub Docs (u.å.) *About GitHub's plans*. Tillgänglig: https://docs.github.com/en/get-started/learning-about-github/githubs-plans. *(Anger att GitHub Free har obegränsat antal privata repon med begränsad funktionsuppsättning, och att GitHub Pages i privata repon kräver betalplan.)*
- GitHub Docs (u.å.) *Creating a new repository*. Tillgänglig: https://docs.github.com/en/repositories/creating-and-managing-repositories/creating-a-new-repository. *(Beskriver hur ett repo skapas på GitHub och valen README, .gitignore och licens.)*
- Visual Studio Code (u.å.) *Working with repositories and remotes*. Tillgänglig: https://code.visualstudio.com/docs/sourcecontrol/repos-remotes. *(Beskriver Initialize Repository (lokalt) och Publish to GitHub (skapar repot, kopplar remote och skickar commits).)*
