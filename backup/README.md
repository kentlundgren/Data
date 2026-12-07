# backup

- **Live:** [https://kentlundgren.github.io/Data/backup/](https://kentlundgren.github.io/Data/backup/)

Hur man väljer en extern disk för backup: SSD eller hårddisk (HDD), 2 TB eller 4 TB, och hur stor disk som behövs. Sidan och texten är allmänt hållna. Priserna är exempel från Netonnet (hämtade 2026-12-06) och kan ha ändrats.

## Länkar att dela

Var och en har sin egen förhandsbild.

| Vill framhålla | Länk |
|---|---|
| Rutinerna för backup | https://kentlundgren.github.io/Data/backup/rutiner/ |
| A-dag | https://kentlundgren.github.io/Data/backup/a-dag/ |
| A-full | https://kentlundgren.github.io/Data/backup/a-full/ |
| B-disk | https://kentlundgren.github.io/Data/backup/b-disk/ |

## Filer

| Fil | Vad den är |
|---|---|
| [index.html](https://kentlundgren.github.io/Data/backup/index.html) | Sidan: beslutshjälp med fyra frågor, tabell över 2 TB- och 4 TB-diskar hos Netonnet med pris per TB, kalkylator för hur stor disk som behövs, en kort översikt över mina diskar (Tabell 4), en guide för att kopiera en hel disk med robocopy, och källor |
| [index.css](https://github.com/kentlundgren/Data/blob/main/backup/index.css) | Utseende (mörkt tema, sidram med brödsmulor, hörnlänkar och versionsrad) |
| [index.js](https://github.com/kentlundgren/Data/blob/main/backup/index.js) | Interaktivitet: beslutshjälp, kalkylator, förklaringsrutor och rutan om teknik. Priserna ligger i konstanten `PRISER` |
| [kopieringsstatus_exempel.png](https://kentlundgren.github.io/Data/backup/kopieringsstatus_exempel.png) | Skärmbild av skriptet under en pågående kopiering (Bild 3 i moment 8, publika och privata sidan) |
| [kopieringsstatus.ps1](https://github.com/kentlundgren/Data/blob/main/backup/kopieringsstatus.ps1) | PowerShell-skript som visar förlopp, fart och återstående tid för en pågående kopiering (läser bara, ändrar inget). Nedladdningslänk i moment 8 på sidan |
| [backup_A_dag.cmd](https://github.com/kentlundgren/Data/blob/main/backup/backup_A_dag.cmd) | Rutin A-dag: daglig backup av nytt och ändrat till mappen `aktuell`. Raderna `set "KALLA=…"` och `set "DISKNAMN=…"` ändras till egna |
| [backup_A_full.cmd](https://github.com/kentlundgren/Data/blob/main/backup/backup_A_full.cmd) | Rutin A-full: kopierar allt till en datummapp på backupdisken. Raden `set "KALLA=…"` ändras till den egna mappen |
| [kopiera_disk.cmd](https://github.com/kentlundgren/Data/blob/main/backup/kopiera_disk.cmd) | Rutin B-disk: kopierar en hel disk till en mapp på en annan disk |
| [.gitattributes](https://github.com/kentlundgren/Data/blob/main/backup/.gitattributes) | Ger `.cmd`-filerna Windows radslut |
| [og/](https://github.com/kentlundgren/Data/tree/main/backup/og) | De fyra delningsbilderna |
| [a-dag/](https://kentlundgren.github.io/Data/backup/a-dag/), [a-full/](https://kentlundgren.github.io/Data/backup/a-full/), [b-disk/](https://kentlundgren.github.io/Data/backup/b-disk/), [rutiner/](https://kentlundgren.github.io/Data/backup/rutiner/) | Delningssidor med egen förhandsbild, skickar vidare till rätt avsnitt på huvudsidan |
| [a_dag.ps1](https://github.com/kentlundgren/Data/blob/main/backup/a_dag.ps1) | Utför A-dag i ett fönster: förlopp och en grön eller röd slutruta |
| [a-dag_slutruta.png](https://kentlundgren.github.io/Data/backup/a-dag_slutruta.png) | Skärmbild av en lyckad A-dag (Bild 1 på sidan) |
| [schemalaggaren_exempel.png](https://kentlundgren.github.io/Data/backup/schemalaggaren_exempel.png) | Aktiviteten Backup A-dag i Windows Schemaläggaren (Bild 2 på sidan) |
| [sammanstallning.ps1](https://github.com/kentlundgren/Data/blob/main/backup/sammanstallning.ps1) | Räknar filer, mappar och byte i källa och backup efter A-dag och A-full och sparar resultatet |
| [val-av-backupdisk_261206.md](https://github.com/kentlundgren/Data/blob/main/backup/val-av-backupdisk_261206.md) | Den längre texten bakom sidan: SSD mot hårddisk, Data Rescue Service, vad man gör när en disk krånglar, och källor |

## Att tänka på

- Priserna står på två ställen: i Tabell 2 i `index.html` och i konstanten `PRISER` i `index.js`. Ändras ett pris ska båda ändras.
- Siffrorna är hämtade ur källorna och inte kvalitetssäkrade. Kontrollera mot butiken och källan före köp.
- Sidan räknar i webbläsaren. Inget som fylls i skickas eller sparas.

## Repo

- GitHub: https://github.com/kentlundgren/Data/tree/main/backup
- Lokal sökväg: `C:\Users\kentl\OneDrive\AI\Cursor\Data\backup`
