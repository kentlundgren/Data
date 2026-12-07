# CLAUDE.md – backup

## Rutinernas namn

| Namn | Vad den gör | Skript |
|---|---|---|
| A-dag | daglig backup av nytt och ändrat till mappen `aktuell`, schemalagd kl. 18 | `backup_A_dag.cmd` |
| A-full | kopia av allt till en datummapp `ÅÅMMDD`, var 14:e dag (kan bli var 30:e) | `backup_A_full.cmd` |
| B-disk | räddar eller flyttar en hel disk | `kopiera_disk.cmd` |

## Prioritet

1. Foton.
2. Musik.
3. De egna dokumenten på den primära disken.
4. Övrigt.

Programinstallationer är lågprioriterade: den aktuella versionen hämtas ändå från nätet.

## Utfall 2026-12-07 (referens)

Källa mot Toshiba. Sidan: https://kentlundgren.github.io/Data/backup/#utfall_261207

| Mapp | Rutin | Filer i källan | Filer på Toshiba | Storlek | Resultat |
|---|---|---|---|---|---|
| Foto | B-disk | 77 324 | 77 324 | 558,5 GB | stämmer |
| Foto_mobilen | B-disk | 16 788 | 16 788 | 150,0 GB | stämmer |
| Musik | B-disk | 2 518 | 2 518 | 8,4 GB | stämmer |
| Musik_sjöstugan | B-disk | 480 | 480 | 0,96 GB | stämmer |
| Våra egna dokument | A-dag | 340 196 | 340 196 | 69,1 GB | stämmer |

- A-dag mätt: första körningen 1 h 28 min, körningar utan nyheter 4 till 15 min.
- Fotomapparna ovan är de primära fotona. Nya foton (mobiler med mera) har ingen backuprutin än: Kent återkommer.
- Ny musik strömmas, så musikmapparna är ett avslutat digitaliserat arkiv som ska bevaras.

## När en disk börjar krångla (B-disk)

1. Kopiera först, reparera sedan: ingen `chkdsk` eller formatering före kopian.
2. Kopiera de prioriterade mapparna först, därefter resten. A-full och A-dag väntar tills B-disk är klar.
3. Använd `robocopy` utan `/MIR`, med logg och `/DCOPY:DT`. Kontrollera att målmappen syns (`attrib -h -s -r`).
4. En kopiering åt gången, med egen loggfil.
5. Äldre daterade dokumentkopior behöver inte med: den senaste räcker.
6. **Kontrollera varje prioriterad mapp:** antal filer, mappar och byte på källan och målet, sida vid sida, och spara tabellen. Redovisa misslyckade filer och allt som undantagits.

## Synlighet

A-dag visas i ett enda fönster (`a_dag.ps1`) med grön eller röd slutruta. Starta inte extra körningar eller statusfönster utan att säga det först.

Varje körning ska visa vilken rutin det är och lämna en sammanställning (antal filer och storlek).

De egna mappnamnen, disknamnen och resultaten finns i `privat/` (inte på GitHub).
