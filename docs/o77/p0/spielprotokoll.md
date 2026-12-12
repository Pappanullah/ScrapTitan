# Paket 0: 15 Minuten als neuer Spieler

**Wie gemessen:** ein automatischer Testspieler (`tools/studio/testspieler.luau`), kein Mensch. Er läuft zum Titan, schneidet über denselben Server-Befehl wie der Knopf, verkauft am Trichter und kauft sofort das billigste Upgrade. Er liest nichts und sucht nichts, deshalb sind die Zeiten die **schnellstmöglichen**. Studio am PC, Stand vor dem Großausbau.

## Was auffällt

1. Erster Schnitt nach 6 s, Tasche voll nach 13 s, erster Verkauf nach 19 s.
2. Der erste Titan ist nach 38 s tot.
3. Nach 58 s sind 9 Upgrades gekauft.
4. Nach 234 s ist alles aus dem Upgrade-Fenster maximal. Danach nur noch Geld sammeln (237.369 $ ungenutzt).
5. Titan-Kampf rund 9 s, dann rund 9 bis 10 s Leerlauf bis zum nächsten.
6. Ab Sekunde 674 hing der Testspieler: Er trug einen Titan-Kern (füllt die Tasche), Kerne kann man am Trichter nicht verkaufen. Für echte Spieler steht der Weg nur in einem schmalen Banner. In die Liste: Kern sichtbar zum Dock führen.
7. Der Verkaufsstand überstrahlt aus der Nähe fast alles (grellweiß).

Wartezeiten, Suchen und Verwirrung eines Menschen misst das nicht; dafür die Berichte KIND und NÖRGLER im Aufgabenstapel.

## Protokoll (Sekunde, Ereignis)

```
   0 start
   6 erster Schnitt
  10 erste Beute
  13 tasche voll
  19 verkauft +167 (cash 183)
  19 upgrade CutterPower stufe 2 (50)
  21 upgrade CarryCapacity stufe 2 (60)
  22 upgrade MagnetRadius stufe 2 (60)
  24 upgrade WalkSpeed stufe 2 (75)
  25 upgrade CutterPower stufe 3 (140)
  38 titan weg
  42 verkauft +1172 (cash 1434)
  42 upgrade MagnetRadius stufe 3 (150)
  44 upgrade CarryCapacity stufe 3 (160)
  45 upgrade WalkSpeed stufe 3 (190)
  47 upgrade CutterPower stufe 4 (320)
  48 neuer titan
  48 upgrade MagnetRadius stufe 4 (340)
  53 upgrade CarryCapacity stufe 4 (380)
  55 upgrade WalkSpeed stufe 4 (420)
  58 upgrade CutterPower stufe 5 (700)
  65 verkauft +4668 (cash 4673)
  65 upgrade MagnetRadius stufe 5 (720)
  67 upgrade CarryCapacity stufe 5 (820)
  68 upgrade WalkSpeed stufe 5 (900)
  69 upgrade CutterPower stufe 6 (1500)
  80 titan weg
  85 verkauft +5493 (cash 6670)
  85 upgrade MagnetRadius stufe 6 (1500)
  86 upgrade CarryCapacity stufe 6 (1750)
  88 upgrade WalkSpeed stufe 6 (1900)
  90 neuer titan
 100 titan weg
 109 neuer titan
 117 verkauft +5544 (cash 7506)
 117 upgrade MagnetRadius stufe 7 (3400)
 118 upgrade CutterPower stufe 7 (3600)
 130 titan weg
 135 verkauft +5565 (cash 6744)
 135 upgrade CarryCapacity stufe 7 (4000)
 139 neuer titan
 148 titan weg
 158 neuer titan
 166 verkauft +17508 (cash 21789)
 166 upgrade WalkSpeed stufe 7 (4400)
 167 upgrade MagnetRadius stufe 8 (7800)
 169 upgrade CutterPower stufe 8 (8500)
 178 titan weg
 187 neuer titan
 195 titan weg
 199 verkauft +9399 (cash 11792)
 199 upgrade CarryCapacity stufe 8 (9200)
 204 neuer titan
 213 titan weg
 223 neuer titan
 232 verkauft +23817 (cash 28608)
 232 upgrade WalkSpeed stufe 8 (10000)
 234 alle Upgrades maximal
 240 titan weg
 250 neuer titan
 259 titan weg
 262 verkauft +36114 (cash 58612)
 268 neuer titan
 276 titan weg
 285 neuer titan
 293 titan weg
 295 verkauft +8712 (cash 69000)
 302 neuer titan
 311 titan weg
 315 verkauft +10095 (cash 81011)
 321 neuer titan
 330 titan weg
 334 verkauft +12324 (cash 95293)
 340 neuer titan
 348 titan weg
 351 verkauft +7329 (cash 103810)
 358 neuer titan
 367 titan weg
 369 verkauft +12456 (cash 122776)
 376 neuer titan
 384 titan weg
 388 verkauft +5088 (cash 128825)
 394 neuer titan
 401 titan weg
 404 verkauft +3948 (cash 133613)
 410 neuer titan
 421 verkauft +9012 (cash 143478)
 428 titan weg
 438 neuer titan
 446 verkauft +6303 (cash 151003)
 456 titan weg
 459 verkauft +6024 (cash 158110)
 465 neuer titan
 475 verkauft +4482 (cash 162766)
 482 titan weg
 486 verkauft +3390 (cash 167367)
 492 neuer titan
 501 verkauft +1641 (cash 169138)
 508 titan weg
 512 verkauft +3195 (cash 173142)
 518 neuer titan
 526 verkauft +834 (cash 174109)
 536 verkauft +1617 (cash 175835)
 544 titan weg
 547 verkauft +3186 (cash 179948)
 554 neuer titan
 560 verkauft +4719 (cash 184925)
 570 verkauft +8235 (cash 193624)
 580 verkauft +1689 (cash 195544)
 590 verkauft +10767 (cash 206768)
 597 titan weg
 600 verkauft +7197 (cash 215312)
 607 neuer titan
 614 verkauft +4203 (cash 219663)
 623 verkauft +1737 (cash 221601)
 632 verkauft +1233 (cash 222997)
 643 verkauft +5712 (cash 229066)
 654 verkauft +4092 (cash 233333)
 657 verkauft +513 (cash 233846)
 665 titan weg
 668 verkauft +2862 (cash 237369)
 674 neuer titan
 900 ende cash=237369
```
