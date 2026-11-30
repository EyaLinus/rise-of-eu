# Changelog

## v1.1.4 – 2026-11-30
**Jedes Küstenreich darf kolonisieren, Kolonialkriege, KI-Großmächte expandieren historisch (Wunschland), mehr Budgetpunkte, korrekter Tech-Rahmen und kein Ruckler mehr beim Autospeichern.**

- **Kolonisierung für alle Küstenreiche:** Jedes Reich mit eigener Küste schickt jetzt Entdeckungsfahrten aus, nicht mehr nur die Atlantikmächte. Die Atlantikmächte behalten ihren Vorsprung (Entdeckungsfahrten 2 Diplomatie-Technologien früher, höhere KI-Kolonialfreude), Großmächte ab Kaiserreich bekommen eine Siedlergruppe mehr. Ozeanien öffnet sich für Reiche an den Nachbarmeeren (China, Südostasien, Indien) schon ab 1500 statt 1570.
- **Kolonialkriege:** Grenzen eure Kolonien aneinander oder liegen sie am selben Meer, habt ihr einen Kriegsgrund „Kolonialkrieg“. Darin zählen besetzte Kolonien dreifach für den Kriegswert, kosten im Frieden 40 % weniger und bringen nur halbe Aggressive Expansion; wachsende Kolonien der Besiegten neben eurem Land gehen an den Sieger. Die KI führt solche Kriege auch gegen Rivalen ohne Landgrenze.
- **Mehr Budgetpunkte:** Grundstock 4 → 6 und +1 Punkt pro 4 (statt 9) Verwaltungs-Technologien, dazu im Haushalts-Tab bis zu 2 dauerhafte Zusatzpunkte kaufbar (Verwaltungspunkte + Gold, der zweite teurer).
- **Tech-Rahmen:** Nationale Technologien hatten immer einen goldenen Rahmen, auch ohne genug Punkte oder vor ihrer Zeit. Gold heißt jetzt nur noch: jetzt erforschbar und bezahlbar.
- **Kein Ruckler mehr beim Autospeichern:** Der jährliche Autosave hat bisher den ganzen Spielstand in einem einzigen Bild kopiert (am PC 35–55 ms, am Handy ein deutlich spürbares Stocken). Jetzt wird die Kopie in gut 20 kleine Teile zu höchstens wenigen Millisekunden zerlegt und über die nächsten Bilder verteilt; das Spiel wartet dafür nur ein paar Bilder mit dem nächsten Monat. Das Schreiben der Datei lief schon vorher im Hintergrund. Der Spielstand selbst ist Bit für Bit derselbe.
- **Ruhigeres Monatsende:** Am Ende jedes Monats prüfte die Karte alle fast 1200 Provinzstücke auf einmal und die Tab-Hinweise (Badges, Hinweisleiste) rechneten im selben Bild. Beides verteilt sich jetzt auf die folgenden Bilder: Das teuerste Bild am Monatsende sinkt auf der Test-CPU von rund 17 ms auf rund 4 ms. Die Hinweise erscheinen dadurch ein Bild später.
- Etwas schnellere Monatsberechnung (Märkte, Haushalt, Reichswerte; rund 5 % weniger Rechenzeit pro Monat, Ergebnis unverändert).
- KI-Großmächte expandieren historischer: neues „Wunschland“ (data/desired_land.json) für 25 Reiche, z. B. Osmanen → Byzanz, Balkan, Mamluken (ab 1500) und Ungarn (ab 1515), Moskau → Nowgorod, Rjasan, Kasan und Sibirien, Kastilien → Granada, Navarra, Aragón und Portugal (ab 1575), Frankreich → englische Festlandsbesitzungen, Bretagne, Mailand, Habsburg → Burgund, Ungarn und Böhmen, Timuriden → Indien (Mogulreich), Inka → Chimor. Die KI beansprucht diese Provinzen früh, erklärt ihren Besitzern eher den Krieg und nimmt sie im Frieden bevorzugt (statt Vasallen). Gilt nie für das Reich des Spielers.

## v1.1.3 – 2026-11-29
**Staatshaushalt mit Budgetpunkten statt Schiebereglern, Auto-Armeen kämpfen gebündelt, Schlachten sind tödlicher, kein Hunger mehr, jede Provinz lässt sich als Vasall freilassen, Siedler für Russland und Co., Berater in ihren Menüs und flüssigeres Zoomen am Handy.**

- **Auto-Militär denkt mit:** Auto-Armeen (deine und die der KI) sammeln sich zum Hauptheer, statt einzeln zu belagern und von großen Stacks zerlegt zu werden. Deine Auto-Armeen in derselben Provinz werden automatisch vereint (von Hand geführte Armeen bleiben unberührt).
- **Angriff nur mit klarer Übermacht:** Auto-Armeen greifen erst mit etwa 1,25-facher Stärke an und rechnen Gelände des Verteidigers sowie feindliche Heere in Nachbarprovinzen mit ein. Sie weichen auch Heeren aus, die gerade auf ihre Nachbarprovinz zumarschieren.
- **Tödlichere Schlachten:** Die Verluste steigen mit der Übermacht (doppelte Stärke = doppelte Verluste beim Gegner), die Verfolgung trifft den Verlierer härter, und ein Heer, das sich mit dreifacher Übermacht anlegt, wird vollständig aufgerieben.
- Siedler gibt es jetzt für jedes Reich der Alten Welt mit der nötigen Diplomatie-Technologie, nicht nur für Reiche mit Atlantikküste: Russland und Co. sehen Siedler in der Leiste oben, können Siedler anwerben und Ureinwohnerland neben dem eigenen Reich (z. B. Sibirien) besiedeln. Ureinwohnerland an der eigenen Grenze wird jedes Jahr automatisch bekannt.
- Wer später eine Küste am Atlantik, Ärmelkanal oder an der Nordsee erobert, darf auch Entdeckungsfahrten ausschicken.
- KI-Reiche ohne Atlantikküste besiedeln jetzt auch Ureinwohnerland direkt neben ihrem Reich (z. B. Russland Richtung Sibirien), etwas zurückhaltender als die Seemächte.
- **Staatshaushalt statt Schieberegler:** Steuerdruck füllt jetzt einen Topf aus Budgetpunkten (Grundstock + Rang + Verwaltungs-Technologie, ±1 je Steuerstufe), acht Posten teilen ihn sich: Hof, Forschung, Heer, Flotte, Bauwesen, Verwaltung, Kirche und Gesandte (je 0 bis 4 Punkte). Der erste Punkt wirkt voll, jeder weitere weniger (100/80/60/40 %), und jeder Punkt kostet etwas Gold. Hof und Forschung lassen sich nicht mehr nebenbei dauerhaft maxen, höhere Steuern bringen dafür echte Spielräume. Freie Punkte zeigt die Hinweisleiste. Alte Spielstände werden umgerechnet.
- **Flüssigeres Zoomen (vor allem am Handy):** Beim Zoomen zeichnete die Karte bisher in jedem Bild alle Grenzen, Straßen, Städte und Seelinien neu und prüfte dazu jede der fast 1200 Provinzen. Jetzt skaliert die Karte während des Zoomens einfach mit und zeichnet die Linien erst neu, wenn der Zoom stillsteht oder sich deutlich (±30 %) verändert hat. Die Rechenzeit der Karte pro Zoom-Bild sinkt auf der Test-CPU von 25–40 ms auf rund 5 ms. Für einen Moment können Linien dabei etwas dicker oder dünner wirken.
- **Weniger Arbeit für die Grafikkarte:** Städte, Dörfer, Häfen, Landmarken, Landschafts-Symbole und Flüsse werden gebündelt gezeichnet. Statt 1000–1300 Zeichenaufrufen pro Bild sind es je nach Zoom noch etwa 160–600. Antippen einer Provinz zeichnet die Karte nicht mehr komplett neu, sondern nur, was sich geändert hat.
- **Kein Hunger mehr:** Das Versorgungslimit ist weg. Armeen verlieren in keiner Provinz mehr Regimenter durch Hunger und bekommen in eigenem und verbündetem Land immer Nachschub. Die KI teilt ihre Heere deshalb nicht mehr auf, nur weil das Land sie „nicht ernähren“ konnte.
- **Jede Provinz als Vasall freilassen:** Neuer Knopf „⛓️ Als Vasall freilassen“ im Provinzfenster (außer Hauptstadt, nicht im Krieg). Gehörte die Provinz 1444 einem Reich, das inzwischen untergegangen ist, kehrt dieses Reich mit Name, Farbe und Flagge zurück und bekommt all sein altes Land, das du hältst (+6 Prestige). Sonst entsteht ein neues Fürstentum mit dem Namen der Provinz, eigener Farbe und eigener Flagge (+3 Prestige).
- **Dominion und Apanage historisch:** Dominions gibt es nur noch für England / Großbritannien, Apanagen nur noch für Frankreich. Kolonialnationen bleiben für alle. Umwandeln kostet 30 🕊️.
- **Berater dort, wo sie arbeiten:** Baumeister und Schatzmeister stehen jetzt in Wirtschaft und Bauen, der Handelsmeister im Handel, der Erzieher beim Erben im Hof, Marschall und Konnetabel bei Armee, Militär und Kriegen, der Admiral in der Marine und der Kanzler in der Diplomatie. Jede Karte zeigt Name, Stufe, Automatik (direkt schaltbar) und Mindestkasse oder bietet „Berufen“ an.
- **Autobau und Baumeister synchron:** Autobau-Schalter und Mindestkasse sind jetzt ein einziger Wert für das Wirtschaftsfenster und den Sitz des Baumeisters. Vorher überschrieb der Rat den Schalter jeden Monat und die Mindestkasse lief auseinander.
- **Keine übereinanderliegenden Namen mehr auf der Karte:** Provinz- und Reichsnamen überdecken sich nicht mehr („VeronaVenedig“, „Niederlande“ unter „Braunschweig-Lüneburg“, Savoyen auf Genua). Wichtige Namen haben Vorrang (ausgewählte Provinz, das eigene Land, Belagerungen, große Reiche); ein Name, der einen anderen verdecken würde, erscheint erst beim Hineinzoomen.
- **Gesperrte Gebäude erklären sich:** Gebäude, die auf eine Technologie warten, tragen ein 🔒 auf ihrer Karte, und unter der Gebäudeliste steht, welche Technologie welche Stufe freischaltet (z. B. „Marktplatz 2: Kaufmannsgilden“). Bisher stand das nur im Tooltip, den es am Handy nicht gibt.

## v1.1.2 – 2026-11-26
**China, Japan, die Inka, Litauen und die Mongolen sind spielbar, Kolonialnationen, Dominions und Apanagen, Ozeanien wird kolonisierbar, Reiche gründet man wie in EU5, Meere sind eigene Regionen auf der Karte, der Rat hat Persönlichkeiten und ein Monat rechnet sich rund 30 % schneller.**

- **Rundere Provinzen, leisere Grenzen:** Die Binnengrenzen der Provinzen sind jetzt weich geschwungene Linien statt kantiger Voronoi-Striche (neues Werkzeug `tools/art/smooth_borders.py`, Küsten, Zentren und Nachbarschaften bleiben gleich). Nachbarn teilen sich exakt dieselbe Linie, es gibt keine doppelten Striche mehr. Reichsgrenzen sind halbtransparente 2-px-Pixellinien statt fast schwarzer, dicker Striche, Provinzgrenzen noch zarter.
- **Nebel des Krieges in einer Farbe:** Statt eines dunklen Schleiers liegt über Land, das man gerade nicht sieht, ein gedithertes Pixel-Nebelmuster. Ein Reich, das halb in Sicht und halb im Nebel liegt, wirkt nicht mehr wie zwei Länder.
- **Schönere Terra incognita:** Der Erkundungsnebel ist kein unscharfes Raster mehr, sondern Pixel-Wolken mit ausgefranstem, hellem Rand (Shader auf der Karte, gleiche Daten). Der Aufbau der Nebelmaske nach einer Entdeckung ist dabei deutlich schneller.
- ⚓ Meeresregionen wie Provinzen: alle 78 Meere haben jetzt sichtbare Grenzen auf der Karte, zeigen beim Überfahren Namen, Art (Randmeer/Meer/Ozean), Küsten und Schiffe und lassen sich antippen. Das neue Meeres-Fenster zeigt die Flotten vor Ort, wer das Meer im Krieg beherrscht, blockierte Küsten, Überfahrten und Nachbarmeere; die eigene Flotte lässt sich direkt dort bündeln.
- 🐙 Seekarten-Deko in Pixel-Art: Poseidon, Kraken, Koggen, Fischerboote, Möwen, springende Fische und Wale (mit kleiner Animation) in den offenen Meeren, unentdeckte Gewässer bleiben leer.
- 🧭 Meeresnamen auch im Frieden: Ozeane in Sperrschrift schon von weit weg, kleinere Meere beim Hineinzoomen.
- **Esc und Enter am PC:** Esc schließt jetzt offene Info-Popups (Events und Friedensangebote bleiben, sie brauchen eine Antwort), danach wie bisher Seitenleiste und Menü. Enter wirkt wie die Bestätigen-Taste.
- **Leistung:** Ein Monat auf der ganzen Weltkarte ist rund 30 % schneller berechnet (216 → ~146 ms auf der Test-CPU), und kein einzelner Rechenschritt dauert mehr länger als ~17 ms (bisher bis 58 ms). Damit verschwindet der kleine Ruckler zum Jahreswechsel. Die KI entscheidet dabei genau wie vorher, der Spielverlauf ist bitgenau gleich.
- **Autosave ohne Ruckler:** Der jährliche Autosave schreibt die Datei jetzt im Hintergrund. Das Spiel friert dafür nur noch einen kurzen Moment statt rund eine Zehntelsekunde (auf dem Handy bisher ~0,3 s) ein.
- **Bestätigen-Taste (PC, Standard C):** Erforscht die offene Technologie, merkt sie vor, wenn die Punkte noch nicht reichen, stellt den ersten bezahlbaren Ratskandidaten ein, fördert Berater, baut Kompanien aus, nimmt Friedensangebote an und schließt Info-Popups. Events mit mehreren Optionen bleiben eine bewusste Wahl. Die Taste ist unter „Tasten belegen“ änderbar und steht auf den Knöpfen.
- **Forschungsplan-Fehler behoben:** Eine vorgemerkte Technologie, die noch auf ihr Zeitfenster wartet, blockierte alle dahinter, obwohl die Punkte reichten. Sie wird jetzt übersprungen, der nächste bezahlbare Eintrag wird erforscht.
- **Ratsmitglieder mit Eigenschaften:** Jeder Kandidat für einen Sitz im Rat bringt eine persönliche Eigenschaft mit (4 je Sitz, z. B. Steuereintreiber, Bankier, Sparfuchs beim Schatzmeister). Die drei Kandidaten haben immer verschiedene Eigenschaften und damit verschiedene Boni, manche mit einem Haken. Die Boni der Eigenschaft wachsen mit der Stufe.
- **Bündniswahl zum Spielstart:** Das erste Ereignis jeder Partie fragt, mit wem dein Reich sich verbünden will: bis zu zwei historische Partner (mit Begründung), die stärksten Nachbarn als ahistorische Wahl oder freie Hand (+40 Diplomatie).
- **Historische Entscheidungen erkennbar:** Die Weichen der Zeitalter haben im Ereignisfenster jetzt ein eigenes ⚖-Symbol und ein Band mit Zeitalter und Erklärung. Auch die neuen Ereignisarten (Bündniswahl, Wahl zwischen Übeln, drohende Katastrophe, Katastrophe) sind farbig markiert.
- **Wahl zwischen Übeln:** 20 neue Ereignisse, in denen jede Antwort etwas kostet (Pest, Missernte, Bankenkrach, Meuterei, Sturmflut, Steuerstreik ...). Viele Folgen sind befristet und laufen nach einigen Jahren aus.
- **Katastrophen abwenden:** 8 Krisen (Hungersnot, Bauernkrieg, Staatsbankrott, Pest, Meuterei, Adelsaufstand, Glaubenskrieg, Kolonialaufstand) kündigen sich mit einer Warnung an, wenn dein Reich in der passenden Lage ist. Zwei Antworten verhindern sie auf verschiedene Art, wer spart, riskiert den Ausbruch in den nächsten Jahren.
- **Acht neue spielbare Nationen:** Ming-China, Japan (das Ashikaga-Shogunat), die Inka, Litauen und die Mongolen, dazu drei kleine Reiche mit ganz eigenem Spiel: die Azteken, Malakka (die Handelsstadt an der Meerenge) und Mali (Gold, Salz und die Gelehrten von Timbuktu). Jede hat 6–8 eigene Missionen, 10–11 eigene Ereignisse (Tumu 1449, der Ōnin-Krieg, Pachacútecs Cusco, die Union von Lublin, Mandukhai die Weise, die Blumenkriege, Tun Perak, Sunni Ali ...), drei Spezialtechniken, historische Berater, eine eigene Kompanie, Landmarken (Verbotene Stadt, Goldener Pavillon, Coricancha, Machu Picchu, Erdene Zuu ...), eine Eliteeinheit und Rivalen-Missionen. Neue Staatsform „Shogunat“.
- **Japan als Spieler:** Der Shōgun hält 1444 nur Kyōto. Als Spieler bekommt er deshalb „Der Shōgun ruft seine Vasallen“ (+50 % Mannschaften, +3 Regimentslimit, +25 % Einkommen, schnellere Kernbildung, +5 % Kampfkraft) und Ansprüche auf Kii, Harima und Owari. Die KI-Ashikaga bleiben so schwach wie historisch.
- **Stämme eingliedern:** Reiche der Ureinwohner (Inka, Azteken, Mali) gründen keine Kolonien. Stattdessen gewinnen sie freie Stämme an ihrer Grenze mit Diplomatie und etwas Gold (Provinzfenster: „Stämme eingliedern“). Die KI nutzt das nur bei den spielbaren Ureinwohner-Reichen, damit die Inka zu einem Andenreich wachsen können, ohne dass jeder kleine Stamm den Kolonisten das Land wegnimmt.
- **Lange Ländernamen passen:** Namen wie „Osmanisches Reich“ oder „Qara Qoyunlu“ brachen im Startmenü in zwei Zeilen um, die Flagge rutschte über den Knopf. Länderknöpfe bleiben jetzt einzeilig und verkleinern bei Bedarf die Schrift.
- **„Verteidigung“ wirkt endlich:** 40 Reiche (Uesugi, Shōni, Ainu, Tibet, Nepal, Lan Xang ...) hatten seit v1.1 einen Bonus „+X % Verteidigung“, den das Spiel nicht kannte. Er zählt jetzt als Kampfkraft in Schlachten auf eigenem Land. Ein neuer Test prüft, dass alle Boni in Nationen, Ereignissen und Missionen bekannte Werte sind.
- Neue Untertanen-Arten: **Kolonialnation**, **Dominion** und **Apanage** neben dem gewöhnlichen Vasallen.
- 🏕 Kolonialnationen entstehen von selbst, sobald ein Reich mindestens 5 zusammenhängende Überseeprovinzen besitzt (Neuspanien, Brasilien, Neuengland, Neufrankreich …). Sie besiedeln selbst weiter, neue Kolonien daneben schließen sich ihnen an, sie zahlen 25 % Kolonialzoll, geben ihrem Herrn +3 % Handel und belegen keinen diplomatischen Platz. Annektieren geht nicht, mit den Jahrzehnten wächst der Drang zur Unabhängigkeit.
- 👑 Dominion (englischer Weg): Kolonialnationen und Übersee-Vasallen ab 80 Entwicklung werden zu selbstverwalteten Dominions. Wenig Tribut, sehr treu, +10 % Einkommen und Mannschaften für sich, +5 % Mannschaften für den Herrn. England zahlt nur die Hälfte.
- 🏰 Apanage (französischer Weg): eine integrierte Provinz im Stammland und bis zu zwei Nachbarn gehen an eine Nebenlinie des Hauses (Knopf in der Provinz, 10 Prestige, +8 Stabilität). Treu, 25 % Tribut, senkt die Unruhe im Reich, kein diplomatischer Platz, nach 10 Jahren zum halben Preis wieder eingliederbar. Höchstens 2 Apanagen, Frankreich 4.
- Vasallen lassen sich im Diplomatie-Fenster zum Dominion oder zur Apanage machen; die Art steht als Symbol in der Vasallenliste.
- Kolonialnationen und Apanagen bekommen eine eigene, vom Gründer abgeleitete Flagge: Kolonien tragen dessen Flagge im Obereck, Nebenlinien einen roten (bei roten Flaggen goldenen) Rand.
- **Ozeanien kolonisieren (historisch):** Australien, Neuguinea, die Salomonen, Aotearoa, Fidschi und Hawaii sind ab etwa 1570 erreichbar (Meere und Siedler, vorher „noch zu fern"). Neue historische Fahrten: Mendaña (Salomonen), Quirós (Vanuatu), die Duyfken (Kap York), Dirk Hartog (Westaustralien), Torres, der Untergang der Batavia und Abel Tasman. Im Nationsfenster springt „⛵ Nach Ozeanien" auf die Karte dort.
- **Koloniale Erschöpfung:** jede fertige Kolonie ermüdet das Mutterland, umso mehr, je mehr Kolonien es schon hat. Erschöpfung verlängert neue Kolonien, macht Gründung und Unterhalt teurer und sinkt langsam wieder (schneller mit Verwaltungs-Technologie). Anzeige 😩 im Abschnitt „Neue Welt, Afrika und Ozeanien" und im Kolonie-Knopf. Die KI legt Pausen ein, wenn sie zu erschöpft ist.
- **Ereignisse für Kolonialmächte:** Vizekönig, Kreolen, Silberflotte, Freibeuter, Missionare, Schmuggel, Auswanderung, Überseekompanie, Siedler an der Grenze, leere Häfen und Fieber. Viele davon senken oder erhöhen die Erschöpfung.
- Die Kolonie-Ereignisse Nieuw Amsterdam und die Wilde Küste gehen jetzt an die Niederlande (bisher an Burgund mit Holland, das es seit den spielbaren Niederlanden nicht mehr gab).
- **Reichsgründungen wie in EU5:** Jedes ausrufbare Reich zeigt jetzt eine Checkliste aller Bedingungen (✅/❌: Regionen, Rang, Jahr, Hauptstadt, Frieden, Verwaltung), die erste offene Bedingung direkt auf dem Knopf und einen 🔍-Knopf, der die nächste fehlende Provinz auf der Karte zeigt. Große Reiche verlangen mehrere Regionen auf einmal. Neu als Belohnung: +10 Stabilität und ein höherer Rang (die meisten Reiche werden Königreich).
- **Neue Reiche:** 🌍 **Imperium Europa** (ab 1500, Rang Imperium, 9 von 14 Hauptstädten Europas; macht dich zur Hegemonie), 🐎 **Tartarei** (die Steppe von der Krim bis zur Mongolei, vier Regionen), 🗽 **Vereinigte Staaten** (Hauptstadt an der Ostküste Nordamerikas, 9 der 13 Kolonien; gedacht für unabhängig gewordene Kolonien), dazu **Japan**, **Hindustan** und **Arabien**, jeweils mit eigener Flagge und Gründungsereignis.
- **Große Imperien nach der ersten Gründung:** Europa und die Tartarei lassen sich auch ausrufen, wenn du schon z. B. Italien gegründet hast; die Boni beider Reiche bleiben.
- **Fehlerbehebungen:** Der Maghreb zeigte seit der Weltkarte die Flagge von Maguindanao (gleiches Kürzel); er hat jetzt sein eigenes (alte Spielstände werden umgestellt). Das Römische Reich verlängerte die Eingliederungszeit statt sie zu verkürzen.

## v1.1.1 – 2026-11-25
**Die Weltkarte sieht jetzt aus wie eine alte Landkarte:** gemalte Wälder, Wüsten, Sümpfe und Hügel, geschwungene Grenzen und keine Kreis-Provinzen mehr.

- **Leistung:** Die KI plant ihre Bauten und verwaltet ihre Armeen in Friedenszeiten schneller, ohne anders zu entscheiden. Ein Monat ist auf der ganzen Weltkarte rund 10 % schneller berechnet.
- **Natürliche Grenzen:** Provinzgrenzen im Landesinneren verlaufen nicht mehr schnurgerade wie mit dem Lineal gezogen, sondern geschwungen und unregelmäßig wie auf einer alten Karte.
- **Lebendigere Weltkarte:** Die gemalte Karte zeigt jetzt die Landschaft. Wälder sind mit kleinen Bäumen gezeichnet (Nadelwald im Norden, Laubwald und Dschungel weiter südlich), Wüsten mit Dünen, Sümpfe mit Schilf, Hügelland mit Bögen und Gebirgsprovinzen auch abseits der großen Ketten mit Gipfeln. Dazu kommen sanfte Farbtöne für Wald, Wüste, Sumpf und Tundra im hohen Norden.
- **Unbesiedeltes Land** (Australien, Kanada, Amazonas, Kongo …) ist nur noch hauchzart eingefärbt, sodass man das Gelände sieht statt einer braunen Fläche.
- **Natürliche Provinzformen:** Große Wüsten- und Tundraprovinzen enden nicht mehr in exakten Kreisen mit linsenförmigen Lücken dazwischen (Sahara, Arabien, Sibirien), sondern in unregelmäßigen Rändern.

## v1.1.0 – 2026-11-25
**Die ganze Welt ist auf der Karte:** von Alaska bis Neuseeland, 1194 Provinzen statt rund 620, über 100 neue Reiche in Asien, dazu Ozeanien und der amerikanische Norden zum Entdecken und Besiedeln.

- **Leistung:** Belagerungen, der jährliche Preisabgleich und die Handelseinnahmen werden schneller berechnet. Der längste Einzelschritt eines Monats ist nur noch halb so lang, das Spiel ruckelt beim Jahreswechsel weniger.
- **Die ganze Welt auf der Karte (Teil 6: Ozeanien und der amerikanische Norden):** Australien, Neuguinea, die Salomonen, Vanuatu, Neukaledonien, Fidschi, Neuseeland (Aotearoa) und Hawaiʻi als neue Region „Ozeanien“: unbekanntes Land seiner Völker hinter ungekarteten Meeren, das Entdecker erst finden und Siedler dann besiedeln können. Dazu Alaska, der Yukon, die Nordwest-Territorien und die Inuit-Länder bis Baffin Island. Großes Australisches Scheidegebirge, Hochland von Neuguinea, Südalpen, Alaskakette; Murray, Darling, Yukon, Mackenzie.
- **Karte:** Feine Nahtlinien zwischen den gemalten Kartenkacheln beim Herauszoomen sind weg.
- **Die ganze Welt auf der Karte (Teil 5: Südostasien und die Inseln):** 77 neue Provinzen und 28 Reiche. Ava, Hanthawaddy (Pegu), Arakan, die Shan-Staaten und Manipur; Ayutthaya, Lan Na, Lan Xang und Kambodscha; Đại Việt und Champa; Malakka, Kedah, Samudera Pasai, Aru, Pagaruyung und die Batak auf Sumatra; Majapahit, Sunda und Bali; Brunei, die Dayak, Gowa, Ternate mit den Gewürzinseln, Timor; Tondo, Cebu, Maguindanao und Sulu auf den Philippinen. Irrawaddy, Saluen, Mekong, Chao Phraya, Roter Fluss; Arakan-Joma, Annamiten, Barisan und die Vulkane Javas. Meerengen verbinden die Inseln (Malakka, Sunda, Bali, Sulu, Makassar).
- **Die ganze Welt auf der Karte (Teil 4: Ostasien):** 174 neue Provinzen und 31 Reiche. Das Ming-Reich mit 85 Provinzen von Liaodong bis Yunnan (Peking, Nanjing, Suzhou, Hangzhou, Kanton, Chengdu ...), Tibet (Ü, Tsang, Guge), Bhutan, die Mongolen des Nördlichen Yuan und die Oiraten Esens, Hami, die Jurchen von Jianzhou und Haixi, die wilden Jurchen, Dauren und Niwchen an Amur und Ussuri, Sachalin und Formosa. Dazu Joseon unter König Sejong und Japan in der Zeit der großen Shugo-Häuser: das Ashikaga-Shogunat in Kyōto, Hosokawa, Hatakeyama, Yamana, Ōuchi, Shiba, Takeda, Imagawa, Uesugi, Date, Andō, Shōni, Ōtomo und Shimazu, das Königreich Ryūkyū und die Ainu auf Ezo. Jangtse, Gelber Fluss, Kaiserkanal, Perlfluss, Amur und Sungari; Qinling, Hengduan, Großer Chingan, Altai, Khangai, Taebaek und die japanischen Alpen.
- **Neue Glaubensrichtungen: Konfuzianismus und Shinto.**
- **Neue Handelsgüter: Tee** (+5 Stabilitätsziel) **und Porzellan** (+0,5 Prestige im Jahr, +5 % Handel) für den Marktführer.
- **Die ganze Welt auf der Karte (Teil 3: Indien und Ceylon):** 124 neue Provinzen und 28 Reiche vom Pandschab bis Ceylon und vom Himalaya bis zum Kap Komorin. Das Sayyid-Sultanat Delhi, Jaunpur, Bengalen, Malwa, Gujarat, Khandesch und die Bahmaniden im Dekkan; Vijayanagar, die Gajapati von Orissa, Mewar, Marwar, Amber, Gwalior, Gondwana, Kalikut, Cochin und Venad an der Pfefferküste; Nepal, Kumaon, Kangra, Kaschmir, das buddhistische Ladakh, Kamata, Tripura und die Ahom am Brahmaputra; auf Ceylon Kotte und Jaffna. Himalaya, Westghats, Vindhya, Aravalli; Ganges, Yamuna, Brahmaputra, Narmada, Godavari, Krishna, Kaveri und die Flüsse des Pandschab.
- **Neue Glaubensrichtungen: Hinduismus und Buddhismus.** Provinzen haben jetzt den Glauben ihrer Bevölkerung, nicht automatisch den des Herrschers: Unter den Sultanen Indiens bleiben die meisten Provinzen hinduistisch (mit religiöser Unruhe). Hindus und Buddhisten wechseln ihren Glauben deutlich langsamer von selbst als Christen oder Muslime.
- **Neues Handelsgut: Edelsteine** (Diamanten von Golkonda, Perlen und Saphire Ceylons): +0,5 Prestige im Jahr und +3 % Einkommen für den Marktführer.
- **Die ganze Welt auf der Karte (Teil 2: Zentralasien, Ostpersien, Indus):** 56 neue Provinzen von Kerman bis Turfan. Die Timuriden unter Schah Rukh herrschen jetzt von Herat aus über Chorasan, Transoxanien (Samarkand, Buchara), Choresmien, Kabul und Kandahar. Neu dabei: die Usbeken Abu'l-Chairs in der Kiptschak-Steppe, Moghulistan mit dem Siebenstromland und den Oasen des Tarimbeckens (Kaschgar, Jarkand, Chotan, Turfan), die Turkmenen der Karakum, Sistan, die Belutschen, das Samma-Sultanat Sindh am Indusdelta und Multan. Kopet-Dag, Hindukusch, Pamir, Tian Shan, Kunlun und Karakorum, Amudarja, Syrdarja, Serafschan, Ili, Tarim, Indus, Hilmend; Balchaschsee, Issyk-Kul und der alte Aralsee.
- **Die ganze Welt auf der Karte (Teil 1: Russland und Sibirien):** Die Karte reicht jetzt von Alaska bis zur Datumsgrenze und im Norden bis ans Eismeer (Nordnorwegen, Lappland, Island, Weißes Meer). 82 neue Provinzen: der hohe Norden der Kalmarer Union, Nowgorods Pelzland bis zur Petschora, Groß-Perm, die Wolga mit der Großen Horde (Sarai, Astrachan) und den Nogaiern, das Khanat Sibir an Tobol und Irtysch und dahinter die Völker der Taiga und Tundra bis Kamtschatka und zur Beringstraße (Jugra, Bunte Horde, Samojeden, Jenissei-Kirgisen, Ewenken, Burjaten, Jakuten, Jukagiren, Tschuktschen, Itelmenen) als Stammesreiche, die man erobern kann. Ural, Altai, Sajan, Werchojansker Gebirge und Kamtschatkas Vulkane, Ob, Irtysch, Jenissei, Angara, Lena, Kama, Ural und Petschora.
- **Meere der ganzen Welt:** Europäisches Nordmeer, Barentssee, Weißes Meer, Karasee, Eismeer, Ochotskisches Meer, Beringmeer, dazu schon jetzt alle Meere Asiens, Ozeaniens und des Nordpazifiks. Der Pazifik ist ein Ozean über den Kartenrand hinweg (Beringstraße, Nord- und Südpazifik); Nordwest- und Nordostpassage bleiben vereist, nach Indien geht es weiter nur ums Kap.
- **Kartentechnik für die ganze Welt:** Die gemalte Karte besteht jetzt aus einem Raster von 2048-px-Kacheln, offene See weit weg von Land wird gar nicht erst gemalt (weniger Speicher, Kacheln außerhalb des Bildschirms werden ausgeblendet). Die Kartenwerkzeuge rechnen kachelweise und sind trotz der doppelt so großen Welt schneller als vorher.

## v1.0.3 – 2026-11-18
- **Nordamerikas Westküste:** Die Karte reicht jetzt bis Vancouver Island. 48 neue Provinzen von Nayarit und Baja California über Kalifornien, das Pueblo-Land und das Große Becken bis zum Columbia, den Rocky Mountains und Athabasca, mit Rockies, Sierra Nevada, Kaskaden, Colorado, Columbia, Missouri und Snake. Drei neue Meere (Golf von Kalifornien, Kalifornische See, Nordpazifik), erreichbar nur um Kap Hoorn oder über Land von Mexiko aus. Silber in Durango und Chihuahua, Pelze im Norden, Fisch an der Küste. Amerika ist damit vollständig.
- **Niederlande spielbar:** Neue Handelsrepublik aus Holland, Zeeland, Utrecht und Friesland (Kaufmannsrepublik, Mitglied im Reich, Erzfeind der Hanse). +15 % Handel, +10 % Flottenstärke, 8 eigene Missionen (Heringsflotte, Börse von Amsterdam, Ostseehandel, Nieuw Amsterdam, Kapkolonie, Goldenes Zeitalter …), 11 Ereignisse (Bildersturm, Tulpenfieber, Statthalter-Streit …), die VOC als Kompanie, Oldenbarnevelt, Grotius und Piet Hein als Berater, Fleute, Wisselbank und Wasserlinie als Spezialtechnologien. Burgund verliert Holland dafür.
- Alte Spielstände laden weiter: die neuen Provinzen beginnen im Zustand von 1444, die Niederlande verlegen ihre Hauptstadt, wenn Holland im Spielstand jemand anderem gehört.
- **Nebel des Krieges:** Fremde Armeen, Schlachten und Truppentransporte siehst du nur noch dort, wo du auch Augen hast: im eigenen Land und bei Verbündeten und Vasallen, wo deine Armeen stehen oder hinmarschieren, an den Küsten der Meere, auf denen deine Flotte (ab 5 Schiffen) kreuzt, und jeweils eine Provinz weiter. Alles andere liegt unter einem dunklen Schleier; Grenzen und Besitzer bleiben bekannt. Das macht die Karte nebenbei deutlich ruhiger. Abschaltbar unter ⚙️ Einstellungen. Die KI sieht weiterhin alles (wie in den Paradox-Spielen).
- **Rangverlust:** Wer weit unter die Größe seines Rangs schrumpft (unter die Hälfte der Provinzen oder Entwicklung des Rangs, bei kleinen historischen Titeln gemessen an der Größe beim Erwerb), steigt nach zwei Jahren darunter um einen Rang ab (−15 Stabilität). Nach dem ersten Jahr warnt der Ratgeber; das Nationsfenster zeigt die Grenze.
- **Stabilität** als neuer Hauptwert (−100 % bis +100 %) in der oberen Leiste, mit vier Säulen-Symbolen je nach Stufe (Krise, Unruhig, Stabil, Blütezeit). Sie wandert langsam zu einem Zielwert, den Kriegsmüdigkeit, Schulden, neue Provinzen, hohe AE und zu viele Bündnisse drücken; Thronwechsel, Niederlagen, Kriege ohne Grund und Aufstände kosten sie sofort, Siege und Rangaufstiege bringen welche. Hohe Stabilität: mehr Steuern und Mannschaften, weniger Unruhe, billigere Technik; niedrige kehrt das um. Im Nationsfenster mit 📜 stärkbar; die KI nutzt das auch.
- **Ränge des Reiches** wie in EU5: Stadtstaat, Grafschaft, Herzogtum, Königreich, Imperium, Hegemonie. Aufstieg kostet Gold, Verwaltung und Prestige und braucht Provinzen, Entwicklung und ab dem Imperium Stabilität. Jeder Rang verbessert die alten Boni leicht und bringt einen neuen (Mannschaften, Truppenlimit, diplomatische Kapazität, AE-Abbau, Stabilitätsziel). Historische Startränge (z. B. Osmanen Imperium, Frankreich Königreich); die KI steigt selbst auf.
- 8 neue Ereignisse rund um Stabilität und Krönung.
- **Ruhigere Karte:** Fremde Armeen, die dich nicht betreffen (nicht deine, nicht im Krieg mit dir oder deinen Verbündeten, nicht in oder an deinem Land), erscheinen nur noch als kleine, halbtransparente Plakette ohne General, Pfeil und Moralbalken und werden weit herausgezoomt ganz ausgeblendet. Deine Armeen, Feinde und Grenztruppen bleiben voll sichtbar.
- **Provinz-Plaketten entschlackt:** Statt einer dunklen Plakette mit Gelände + Handelsgut zeigt die Karte nur noch das Handelsgut-Symbol, ohne Rahmen und erst nah herangezoomt. Die volle Plakette gibt es weiter im Güter-Kartenmodus.
- **Symbole fügen sich ins Gelände ein:** Städte, Dörfer, Häfen und Landschafts-Symbole sind leicht im Pergamentton getönt, Dörfer erscheinen erst ab mittlerem Zoom, Häfen erst nah dran; der doppelte Anker hinter Provinznamen entfällt. Ländereien-Farben sind etwas durchsichtiger, damit das Gelände durchscheint.
- **Straßen dezent und prozedural:** Straßen sind jetzt feine, leicht geschwungene Bleistiftlinien mit zufälligem, aber festem Verlauf je Strecke (Pfad gepunktet, Straße dünn, Königsstraße etwas kräftiger) und verlaufen nie mehr übers Wasser: Kurven, die eine Bucht schneiden würden, gehen gerade über die Grenze oder enden an der Küste. Fährlinien über Meerengen sind nur noch zart gepunktet, damit sie nicht wie Straßen durchs Meer aussehen.
- **Farben:** England etwas dunkleres Rot, Burgund königliches Violett, Kalmarer Union etwas heller.
- **Staatsrat (neuer Tab „👥 Rat“ in der Regierung):** Neun Sitze – Krieg, Diplomatie, Handel, Bauwesen, Schatz, Flotte, Heer, Entwicklung und Erziehung. Jede Regierungsform nennt ihn anders (Kronrat, Signoria, Kapitel, Ältestenrat), ebenso die Ämter (z. B. Marschall / Kriegskommissar / Ordensmarschall / Kriegsherr). Mitglieder werden aus drei Kandidaten mit Gold berufen, kosten ein kleines Gehalt, steigen mit Punkten der passenden Art auf (Stufe 1–5) oder nach 6 Jahren Erfahrung von selbst. Jede Stufe gibt einen kleinen Bonus (z. B. Heer −4 % Rekrutierungskosten, Bauwesen −3 % Baukosten).
- **Automationen mit Grenzen:** Jeder Sitz schaltet eine Automatik frei, die du an- und abstellst und begrenzt: Heer hebt Regimenter bis zu einem Anteil des Truppenlimits aus (Gold-Reserve, „nur im Krieg“), Krieg stellt Generäle und drillt erschöpfte Heere, Flotte baut Schiffe bis zum Ziel, Diplomatie bessert den Ruf ab einer AE-Grenze und pflegt Bündnisse, Handel lenkt Händler und kauft Ostindienfahrer, Schatz tilgt Kredite und nimmt vor dem Bankrott einen Notkredit, Bauwesen gibt dem Autobau mehr Projekte pro Monat, Erziehung unterrichtet den Erben.
- **Auto-Entwicklung steuerbar:** Mit einem Rat für Entwicklung wählst du, wohin überschüssige Punkte fließen (Hauptstadt, niedrigste, höchste oder günstigste Entwicklung, oder aus) und ab welcher Schwelle (100/75/50/25 % des Maximums).
- **Regierungsformen spielen sich unterschiedlich:** Republiken wählen alle 4 Jahre – drei Parteien (Kaufleute, Zünfte, Popolo) stellen Kandidaten mit eigenem Programm, der Amtsinhaber darf bis zu dreimal antreten, kostet aber republikanische Tradition (steigt jedes Jahr, bringt über 50 Steuern, Ruhe und Prestige). Theokratien, Orden, Stämme und Wahlmonarchien wählen beim Tod des Herrschers einen Nachfolger auf Lebenszeit (Kurie/Reformer/Ritterbrüder, Krieger/Händler/Älteste, Magnaten/Städte/Bischöfe). Erbmonarchien behalten den Erben. Die KI wählt und beruft ihren Rat ebenfalls.
- **Stadtstufen:** Städte wachsen mit der Entwicklung weiter: ab 35 zur **Großstadt** (mehr Steuern, Handelsmacht, +1 Bauplatz), ab 50 zur **Metropole** (noch mehr, +2 Bauplätze). In der Provinz steht jetzt ein Fortschrittsbalken: Land → Stadt → Großstadt → Metropole. Land wächst erst ab Entwicklung 28 von selbst zur Stadt (vorher 20), damit nicht fast alles Stadt wird. Den Knopf „Zum Land“ gibt es nicht mehr.
- **Event-Truppen bleiben:** Mannschaften aus Ereignissen dürfen das Maximum überschreiten (bis 150 %) und schmelzen dann langsam (4 % des Überschusses im Monat), statt nach einem Tick zu verschwinden.
- **Tooltips beliebig tief:** Erklärungen von Begriffen in Tooltips lassen sich jetzt unbegrenzt weiter verschachteln (vorher war nach der 2. Ebene Schluss). Verschachtelte Tooltips rasten sofort ein, ein Begriff verlinkt nie auf sich selbst, beim Wegbewegen schließen alle gemeinsam.
- **Einstellungen mit Schiebereglern:** UI-Größe (80–200 %), Musiklautstärke sowie zwei Regler für Tooltips: „erscheint nach“ und „rastet ein nach“ in Millisekunden.
- **Tasten belegen (PC):** Einstellungen → Tasten belegen. Pause, Tempo, Panels, Zoom, Suche, Schnellspeichern usw. lassen sich frei umbelegen (belegte Tasten werden getauscht, „Alle auf Standard“). Tooltips der Tabs und die Tastenübersicht (F1) zeigen die eigenen Tasten.
- **Musik-Manager:** Einstellungen → Musik-Manager: aktuelles Stück mit Laufzeit, Pause, Nächstes Stück, einzelne Stücke abspielen oder ausschalten, Stimmung auf Frieden oder Krieg festlegen, Titel-Hinweis beim Start eines Stücks.
- **Tägliche Zuwächse:** Mannschaften und Aggressive Expansion zeigen in der oberen Leiste ihren monatlichen Zuwachs (Mannschaften +N, AE −x.x) und im Tooltip Wert pro Monat und Jahr.
- **Kein Hunger mehr im eigenen Land:** Truppen in eigenen (und selbst gehaltenen) Provinzen verlieren nie Regimenter durch Versorgung, auch im Krieg nicht, und bekommen dort immer Nachschub. In verbündetem Land halbiert sich der Hunger im Krieg, nur im Feindesland bleibt er wie bisher.
- **Generalstufen 1–3:** Neue Generäle beginnen auf Stufe 1 statt mit zufälligen Sternen. Mit Militär-Macht steigen sie auf Stufe 2 (60) und Stufe 3 (120). Die **Kriegsakademie** und die späte Technologie **Generalstab** (Heerwesen, 1638, früher „Generalkriegskommissariat“) heben die Startstufe je um 1.
- **Kommando:** Jede Armee führt nur eine bestimmte Zahl Regimenter ohne Abzug: ohne General 10, Stufe 1/2/3 16/24/32. Jedes Regiment darüber kämpft nur mit 60 % Kraft. Kriegsakademie (+15 %), Ordonnanzkompanien, Schwedische Brigade und Generalstab (je +10 %) erhöhen das Kommando. Die KI befördert die Generäle ihrer größten Heere.
- **Historische Bauwerke:** 143 berühmte Bauwerke stehen jetzt in einzelnen Provinzen – von Notre-Dame, Hagia Sophia und Kreml bis Timbuktu, Great Zimbabwe und Templo Mayor. Viele stehen schon 1444, andere (Escorial, Versailles, Topkapı, Süleymaniye, Schönbrunn …) kann man erst mit der passenden Technologie errichten. Jedes Bauwerk lässt sich mit Gold bis Stufe 3 ausbauen; jede Stufe bringt +1 Entwicklung, lokale Boni (Steuern, Handelsmacht, Ruhe …) und einen Landesbonus (Prestige pro Jahr plus je nach Art Diplomatie, Truppenlimit, Handel, billigere Techs …).
- **An die Nation gebunden:** Manche Bauwerke gehören zur Geschichte eines Landes, z. B. der Hafen von Sevilla (Spanien, billigere Kolonien), die Casa da Índia (Portugal), Topkapı (Osmanen) oder Lalibela (Äthiopien). Nur diese Nation kann sie errichten und ausbauen; wer sie erobert, behält die lokalen Boni, aber nur den halben Landesbonus. Ein laufender Ausbau geht verloren, wenn die Provinz den Besitzer wechselt.
- Bauwerke stehen im Provinzfenster (Provinz- und Bau-Tab) und in der Nationsübersicht unter „Prunk und Großprojekte“, mit Tooltip zu Geschichte, Wirkung je Stufe und Kosten. Auf der Karte zeigt ein eigenes Pixel-Symbol (Kirche, Moschee, Palast, Festung, Hafen, Gelehrtenstätte, Handelsplatz, Heiligtum) mit Gold-Punkten pro Stufe das wichtigste Bauwerk der Provinz. Die KI baut ihre Bauwerke aus, wenn die Kasse voll ist.
- **Ungarn als Großmacht:** Ungarn wird nicht mehr in jedem Spiel um 1500 von Habsburg geerbt. Nach dem Tod des Königs wählen die Stände zwischen Zápolya, Ferdinand von Habsburg oder einer Regentschaft; nur bei Ferdinand kann Habsburg erben. Stärkerer Nationalgeist (+10 % Kampfkraft, +20 % Mannschaften, +5 % Einkommen), mehr Startentwicklung, 16 neue Ereignisse (Warna, Mittagsläuten, Székler, Kremnitzer Dukaten, Tripartitum, Eger, Szigetvár, Heiducken ...) und 7 neue Missionen. Als Spieler gibt es zusätzlich das „Erbe der Stephanskrone“ (+15 % Einkommen, +25 % Mannschaften, −15 % Entwicklungskosten, Startbonus).
- **Mehr Nationalereignisse:** 45 neue Ereignisse, je drei für jede spielbare Nation.
- **Historische Kolonien:** Kolonialmächte gründen ihre erste historische Kolonie per Ereignis und entdecken dabei die Region: Santo Domingo, São Jorge da Mina, Brasilien, Buenos Aires, Jamestown, Plymouth, Québec, Nieuw Amsterdam, Suriname, Sankt Thomas, Nova Scotia. Alternativ nur die Küste kartieren.
- **Ereignisse ausbalanciert:** In 55 Ereignissen war eine Option klar besser als die anderen (z. B. Kolumbus: +10 % Einkommen für 50 Gold, dauerhaft +1 Verwaltung gratis). Diese Optionen kosten jetzt etwas, die anderen bringen mehr. Außerdem gaben rund 50 Ereignisse „1500 Mannschaften“ und füllten damit den ganzen Vorrat auf; die Werte sind jetzt in Regimentern (z. B. +3).

## v1.0.2 – 2026-11-17
- **Absturzbericht:** Wenn die letzte Sitzung abgestürzt ist, zeigt das Spiel beim nächsten Start ein Fenster mit einem Bericht: Version, System und Grafikkarte, Spielstand kurz vor dem Absturz und das Ende des Logs. Mit „Bericht kopieren“ (PC und Android) kommt er in die Zwischenablage, am PC öffnet „Ordner öffnen“ den Ordner mit crash_report.txt und den Logs. Das gibt es in jedem Build, auch ohne Debug-Modus.
- **Versionsnummer** im Startmenü und im Pause-Menü.
- Neue Region: ganz Südamerika (86 Provinzen) mit den Andenreichen Inka, Chimor, Muisca, Quitu-Cara und Colla, Amazonas, Pampa, Patagonien, Feuerland und den Falklandinseln; Potosí-Silber, brasilianischer Zucker und Brasilholz, Gold aus Antioquia und Minas, Viehzucht in der Pampa. Neue Märkte Cusco und Bahia.
- Nordamerikanische Ostküste feiner geschnitten: 10 neue Landeplätze wie Manahatta, Wampanoag (Plymouth), Guale, Timucua, Calusa und Penobscot; alle bisherigen Provinzen bleiben erhalten.
- Sieben neue Meere zum Erkunden (Guayanaküste, Amazonasmündung, Brasilianische Küste, Südbrasilien und La Plata, Patagonische See, Kap Hoorn, Humboldtsee). In den Pazifik kommt man nur um Kap Hoorn.
- Neue Flüsse: Amazonas, Orinoco, Paraná, Paraguay, Uruguay, São Francisco, Magdalena, Madeira, Rio Negro, Ucayali, Tocantins, Delaware und James.
- Karte: die Südhälfte besteht jetzt aus zwei Texturkacheln (Afrika, Südamerika), damit jede Textur unter 4096 px bleibt.
- **Hoffest und Zugeständnisse günstiger:** Ein Hoffest kostet höchstens 3 statt 4 Monatseinnahmen (rund 60 % statt 80 % des Jahresüberschusses einer reichen Großmacht) und skaliert jetzt mit dem Prestige-Rang in der Welt: Die angesehensten Höfe zahlen den vollen Preis, die unbedeutendsten nur 60 % davon. Zugeständnisse an die Stände kosten 3 statt 6 Monatseinnahmen.
- **Neue Tooltips:** Tooltips sind jetzt kurz und senkrecht statt langer Textzeilen: Überschrift in Gold, ein Modifikator pro Zeile, Werte als kleine Tabelle, Zahlen hervorgehoben. Spielbegriffe (Gold, Unruhe, Stände, Kriegspunkte …) tragen ihr Symbol und sind Links.
- **Tooltips einrasten:** Bleibt die Maus kurz auf einem Element, füllt sich der Balken unten und der Tooltip rastet ein (goldener Rahmen). Dann kann man hineinfahren: ein Begriff zeigt seine Erklärung als zweiten Tooltip, ein Klick darauf öffnet das passende Fenster. Am Handy: lange drücken, Begriff antippen, „▶ öffnen“. Verzögerung in den Einstellungen (schnell/normal/langsam).
- **Topbar:** Symbol, Wert und Monatszuwachs sind eine gemeinsame Hover-Fläche (vorher nur die Zahl). Gold öffnet per Klick die Wirtschaft. **Siedler** erscheinen in der Topbar, sobald dein Reich kolonisieren kann (beschäftigt/verfügbar).
- **Schnellmenü (2 Klicks statt 4):** Rechtsklick (PC) oder langes Drücken (Handy) auf eine Provinz öffnet die wichtigsten Aktionen direkt neben dem Zeiger: eigene Provinz – die zwei lohnendsten Gebäude, Entwickeln, +1 Regiment, Beruhigen, Integrieren, Armeen hierher, Bauen/Militär-Tab; fremde Provinz – Diplomatie, Beziehung, Anspruch, Bündnis, Krieg; freies Land – Kolonie gründen. Mit gewählter Armee marschiert ein Rechtsklick dorthin. Tasten: Q = Schnellmenü unter der Maus, B / I = Bauen / Infos der offenen Provinz.
- **Neue Topbar:** geschnitzter Holzbalken mit goldener Kordel, Nieten und einer Reihe roter und blauer Wimpel; jede Ressource sitzt auf einer eigenen eingelassenen Plakette, die beim Darüberfahren golden aufleuchtet. Tab-Leiste und Seitenfenster rücken automatisch unter die Topbar.
- **Schönere Knöpfe:** Lichtkante oben, Goldnägel in den Ecken, goldener Rahmen beim Darüberfahren.
- **Hänger/Absturz um 1452 behoben (Ursache):** Bei manchen Ereignis-Fenstern (z. B. „Die schwarze Kunst“ 1452, „Riesenkanone“) schaltete die Scrollleiste endlos an und aus. Das Spiel hing dann 10–18 Sekunden („Keine Rückmeldung“), unter Umständen bis zum Absturz. Ein neuer CI-Test öffnet jedes der 671 Ereignis-Fenster in mehreren UI-Größen und Fensterhöhen.
- **Debug-Anzeige:** zeigt jetzt den längsten Frame (Hänger in der Oberfläche fielen bei „Monat ms“ nicht auf). Statt „RAM 0 MB“ (Godot misst RAM nur in Entwickler-Builds) steht in APK/EXE der Grafikspeicher. Das Log wird sofort geschrieben, damit es einen Absturz überlebt.
- **Städte mit weniger Klicks:** Entwicklung zählt jetzt beim Stadtausbau. Ab Entwicklung 10 möglich, jeder Punkt darüber macht den Umbau einen Monat schneller (24 bis mindestens 9 Monate). Ab Entwicklung 20 wächst Land von selbst zur Stadt, ohne Gold. Mit 🤖 Autobau gründet das Spiel Städte automatisch und zuerst (die besten Kandidaten, bis die Hälfte deiner Provinzen Städte sind).
- **Kompanien günstiger im Spätspiel:** Gründen und Ausbauen kostet am Anfang etwa 15 % mehr, steigt danach aber nur noch langsam und linear mit den Jahren (+1 % pro Jahr) plus 3 % des Jahreseinkommens, statt 18 Monatseinkommen. Um 1600 kostet eine Kompanie damit grob 600 statt 4500 Gold.
- **Halbes Tempo:** Neue Stufe ½ unter dem normalen Tempo (Tasten 1 – 3 = ½, normal, schnell). ➕ aus der Pause startet weiter mit normalem Tempo.
- 📋 Hinweisleiste unter der oberen Leiste: kleine Symbole zeigen, was gerade ansteht (Kasse im Minus, drohender Bankrott, Aufstand, Belagerung, Macht am Limit, freier Beraterplatz, Truppen ausheben, Mission erfüllt, Technologie bereit und mehr). Rot = Gefahr, grün = Belohnung wartet, neutral = Tipp. Der Tooltip (lange drücken am Handy) sagt „Warum“ und „Was tun“, ein Klick öffnet das passende Fenster, Rechtsklick blendet einen Hinweis aus, bis er erledigt ist. Passt nicht alles hin, führt „+N“ zum Ratgeber. In den Einstellungen abschaltbar.
- Neue Ratgeber-Hinweise: Bankrott-Prognose („Bankrott in ca. N Monaten“), freie Plätze im Truppenlimit, freier Beraterplatz (öffnet direkt den Hof).
- **Technologie-Fenster passt wieder:** Bei großer UI-Skalierung ragte das Fenster rechts aus dem Bild. Die Kopfzeile ist jetzt kompakter, und ein Seitenfenster, dessen Inhalt breiter ist, wächst nach links über die Karte statt über den rechten Rand.
- **Punkte-Einkommen in der Leiste:** Neben Verwaltung, Diplomatie und Militär steht jetzt klein, wie viele Punkte pro Monat dazukommen (z. B. 150 +4).
- **Truppenlimit-Fehler behoben:** Bei z. B. 15/16 Regimentern hieß es oft „Truppenlimit erreicht“, weil intern Bruchteile (Schlachtverluste, ein Limit von 15,6) anders gerundet wurden als angezeigt. Jetzt zählt genau das, was die Leiste zeigt; „+5“ hebt nur so viele aus, wie noch passen.
- **Höchste Förderstufe ohne Nachteile:** Berater auf der höchsten Stufe (3) und Kompanien auf der höchsten Ausbaustufe (5) verlieren ihre Nachteile.
- **Popups bleiben scrollbar:** Wurde das Fenster kleiner oder die UI-Größe geändert, während ein Auswahlfenster (z. B. Gesetze) offen war, ragte es unten aus dem Bild; das Ende samt „Schließen“ war nicht mehr erreichbar. Popups passen ihre Höhe jetzt jeder Größenänderung an.
- **Flüsse in Pixel-Art:** Alle 42 Flüsse sind jetzt Pixel-Art im selben Raster wie Landschaft und Städte: geschwungene Läufe, die zur Mündung hin breiter werden, dunkles Ufer, helle Wellen auf den großen Strömen; nichts mehr im Meer. Weit herausgezoomt bleiben es dünne Linien (kein Flimmern). Kostet weniger Draw-Calls als vorher.
- **Terrain und Gut auf der Karte:** Jede Provinz zeigt neben dem Namen eine kleine Plakette mit ihrem Terrain (Ebene, Wald, Hügel, Gebirge, Wüste, Sumpf) und ihrem Handelsgut. Sichtbar ab der Zoomstufe der Provinznamen, im Güter-Kartenmodus schon früher; im Kriegsmodus ausgeblendet. Feste Bildschirmgröße, wächst mit der UI-Größe.

## v1.0.1 – 2026-11-17
- **Dynamische Nachfrage:** Die Nachfrage nach Gütern wächst jetzt mit der Weltwirtschaft. Bisher fielen ab etwa 1520 fast alle Güter auf den Mindestpreis von 60 %; jetzt hat jedes Gut wieder einen eigenen Preis: Was schneller produziert wird als der Rest der Welt, wird billiger, knappe Güter werden teurer. Das allgemeine Preisniveau sinkt über die Partie sanft (70 % → 52 %), damit die Einnahmen nicht explodieren.
- Weniger Grafikspeicher: die Kartentexturen sind jetzt GPU-komprimiert und mit Mipmaps (95 MB → 31 MB), herausgezoomt flimmert das Terrain nicht mehr. Kann Abstürze auf Handys mit wenig Grafikspeicher verhindern.
- Performance: ein Spielmonat rechnet rund 30 % schneller (Modifikator-Cache, Vasallen-/Embargo-Index, Ereignis-Index, Marine nur bei Bedarf). Der Spielverlauf bleibt unverändert.
- Flüssigeres Spiel: ein Spielmonat wird über mehrere Bilder verteilt berechnet, statt das Bild bei jedem Monat (und vor allem zum Jahreswechsel) kurz einzufrieren.
- Nur noch zwei Geschwindigkeiten (normal und schnell); die drei schnelleren Stufen sind entfallen.
- **Ratgeber meldet Belagerungen:** Wird eine deiner Provinzen belagert, zeigt der Ratgeber sie mit Fortschritt (die gefährdetste zuerst); vom Feind besetzte Provinzen stehen gleich darunter. Ein Klick springt hin.
- **Ganz Afrika auf der Karte:** Die Karte reicht jetzt bis zum Kap der Guten Hoffnung. 72 neue Provinzen: Sahel und Sudan (Fessan, Aïr, Bornu, Kanem, Wadai, Darfur, Kordofan), die Somaliküste, die Swahiliküste von Malindi bis Sofala, die Großen Seen, Kongo und Zentralafrika, das südliche Afrika und Madagaskar. Der Victoria-, Tanganjika- und Malawisee sind ausgeschnitten, dazu Kongo, Sambesi, Limpopo, Oranje, Weißer Nil und weitere Flüsse sowie Drakensberge, Kilimandscharo und Madagaskars Hochland.
- **Neue Reiche:** Kano (die Hausa-Stadt, bisher Niemandsland), Bornu, Darfur, Ajuran, Malindi, Mombasa, Kilwa, Kitara, Kongo, Ndongo und Mutapa, mit eigenen Flaggen. Der Rest ist freies Land für Siedler.
- **Seeweg um Afrika:** Südatlantik, Kap, Straße von Mosambik, Swahiliküste und Indischer Ozean müssen von Europa aus erst erkundet werden (Golf von Guinea, dann weiter nach Süden). Händler aus Jemen, Adal, Hormus und Persien kennen die Swahiliküste dank des Monsuns schon von Anfang an.
- **Kolonien nur mit Seeweg:** Siedler erreichen eine fremde Küste nur noch, wenn die eigenen Schiffe über bekannte Meere dorthin kommen; Expeditionen starten nur von Meeren, die die eigene Flotte erreicht (kein Sprung von Lissabon ins Arabische Meer).
- **Güter und Märkte:** Gold aus Mutapa und Sofala, Elfenbein, Kupfer aus Katanga, Salz aus der Sahara, Kaffee aus Kaffa, Gewürze aus Sansibar; neue Marktplätze Bornu, Kilwa und Kongo. Der Ostindien-Handelsposten „Sofala“ heißt jetzt „Malediven“, weil Sofala eine echte Provinz ist.
- **Entscheidungen in der Chronik:** Jede Antwort auf ein Ereignis steht jetzt mit Titel und gewählter Option in der Chronik (📜), damit man später nachlesen kann, was man entschieden hat.
- **Mehr Geschichte für die neuen Nationen:** 30 Ereignisse für Portugal (Sagres, Kap der Guten Hoffnung, Zucker von den Inseln), Venedig (Arsenal, Rat der Zehn, Caterina Cornaro), Ungarn (Heilige Krone, Corviniana, Tokajer), die Mamluken (Pilgerkarawane, Feuerwaffen), Qara Qoyunlu (Weiße Hammel, Tigris-Hochwasser) und Äthiopien (Lalibela, Kebra Nagast, die Oromo). Jede spielbare Nation hat jetzt mindestens zehn eigene Ereignisse; bei Sklaverei und Vertreibung gibt es immer eine menschliche Wahl.
- **Ratgeber warnt vor Hunger:** Stehen eigene Armeen über dem Versorgungslimit, meldet der 💡 Ratgeber das Feldlager mit Last und Limit und springt per Antippen hin.
- **Spielstart pausiert:** Neue Spiele und geladene Spielstände starten pausiert auf Tempo 1. Leertaste oder ➕ setzt mit Tempo 1 fort.
- **Geschichten zu den neuen Gütern:** 13 Ereignisse für Seide, Gewürze, Baumwolle, Glas, Papier, Pferde, Olivenöl, Bernstein, Schiffsbedarf, Elfenbein, Farbstoffe, Kaffee und Weihrauch (für Reiche, die das Gut herstellen), dazu zwei skurrile Hofgeschichten.

## v1.0.0 – 2026-11-17
- **Sechs neue spielbare Nationen:** Portugal, Venedig, Ungarn, die Mamluken, Qara Qoyunlu und Äthiopien. Jede mit eigenen Missionen (8 bis 11), Ereignissen, drei Nationaltechnologien, historischen Beratern und einer Handelskompanie.
- Neue Ereignisse mit schwierigen Entscheidungen, z. B. Portugal und der Menschenhandel an der Guineaküste, Venedigs Galeerenruderer oder Raubzüge in den Kaukasus, jeweils mit einer menschlicheren Alternative.
- Neue Region im Osten: 47 Provinzen in Mesopotamien, Persien (bis Hormus), Arabien und Jemen, Nubien, Äthiopien und Adal. Die Karte reicht jetzt bis 55,5° Ost.
- Neun neue Reiche: Timuriden, Safawiden-Orden, Masandaran, Hormus, Scherifat Mekka, Jemen, Alwa, Äthiopien und Adal, mit eigenen Flaggen.
- Neue Glaubensrichtungen: schiitisch (Safawiden, Masandaran) und koptisch (Äthiopien, Alwa).
- Neue Meere: Rotes Meer, Golf von Aden, Arabisches Meer und Persischer Golf; neue Märkte Aden und Hormus. Der Suezkanal ist (wie 1444) noch Land.
- Persien gründen: auch Timuriden, Safawiden und Masandaran können es, braucht jetzt 9 von 12 Provinzen (inkl. Bagdad, Isfahan, Fars).
- Mehr Details auf der Karte: die großen Flüsse (Donau, Rhein, Wolga, Nil, Euphrat, Tigris, Niger, Mississippi …) und kleine Landschaftsbilder für Wälder, Wüsten mit Oasen, Sümpfe und Hügel.
- Versorgungslimit: Jede Provinz ernährt nur eine bestimmte Zahl Regimenter (mehr Entwicklung und Straßen = mehr, im eigenen und verbündeten Land das 1,5-fache). Stehen im Krieg mehr dort, schwindet der Überschuss jeden Monat und es gibt keinen Nachschub. Im Frieden bleibt das eigene Land ohne Verluste. Anzeige 🌾 im Armee-Fenster und im Provinz-Reiter „Armee“.
- KI-Armeen: mehrere Stapel eines Landes in einer Provinz vereinen sich automatisch, statt als viele Einzelregimenter herumzustehen. Zu große Heere teilt die KI auf und belagert getrennt.
- Karte: In vollen Provinzen werden höchstens drei Armeen gezeichnet (die ausgewählte, die eigenen, dann die größten), der Rest steht als „+N · Regimenter“ darunter.
- Tempo: Die Karte zeichnet nach jedem Monat nur noch die Provinzen neu, an denen sich etwas geändert hat (im Schnitt weniger als eine statt aller), ebenso Grenzen, Straßen und Städte nur bei Änderung. Zoomen zeichnet die Provinzflächen nicht mehr neu.
- Armeen in einer Provinz stehen sauber untereinander statt übereinander.
- **Langsamere Märsche:** Armeen brauchen für jeden Schritt rund 40 % länger (Entfernung, Gelände und Überfahrten wie bisher), Kriege werden planbarer.
- **Schlachten zum Mitverfolgen:** Eine Kampfrunde pro Monat statt zwei, erst Feuergefecht, dann Nahkampf. Auf der Karte steigen pro Runde die Verluste beider Seiten auf, am Schlachtsymbol stehen Runde und Phase. Armee- und Provinzfenster zeigen einen Schlachtbericht mit jeder Runde. Neue Einstellung „⚔️ Schlachten langsam“ (an): solange eine eigene Schlacht läuft, läuft das Spiel höchstens im langsamsten Tempo.
- **Flotten auf der Karte:** Eigene Flotten (und im Krieg feindliche) stehen als Schiffsabzeichen mit Anzahl auf ihren Meeren, Seeschlachten blitzen mit Pulverdampf und versenkten Schiffen auf, blockierte Küsten tragen einen Anker.
- **Truppengattungen:** Jede Armee mischt Infanterie 🛡️, Kavallerie 🐎 und Artillerie 💣 (ab Militärtechnik 3). Artillerie glänzt im Feuergefecht und bei Belagerungen, Kavallerie im Nahkampf und bei der Verfolgung, aber nicht in Wald, Hügeln, Gebirge und Sumpf. Die Standardmischung folgt der Militärtechnik.
- **Eigene Einheiten:** 36 Nationen haben eine besondere Truppe, z. B. Janitscharen, Flügelhusaren, Tercios, Langbogenschützen, Landsknechte, Reisläufer, Mamluken oder Tatarenreiter.
- **Armeevorlagen:** Bis zu 6 eigene Vorlagen (Militär-Reiter → ⚙️ Vorlagen) mit Kavallerie- und Artillerieanteil in 10-%-Schritten. Neue Regimenter nutzen die gewählte Vorlage, bestehende Armeen lassen sich gegen Gold und etwas Moral umrüsten. Teurere Mischungen kosten mehr Sold.
- **Rangliste mit Vergleich:** Die 🏆 Rangliste lässt sich jetzt nach Punkten, Entwicklung, Provinzen, Einnahmen, Armee, Flotte, Technik oder Ansehen sortieren.
- **Mehr Güter:** 13 neue Handelsgüter mit eigenem Marktführer-Bonus und Pixel-Icon: Seide (+1 diplomatische Kapazität), Gewürze (+1 Prestige/Jahr), Baumwolle (+15 % Stadtwachstum), Glas (+15 % Abbau aggressiver Expansion), Papier (-10 % Zeit bis zur Kernprovinz), Pferde (+5 % Marschtempo), Olivenöl (+10 % Moral-Erholung), Bernstein (+15 % Bekehrungstempo), Schiffsbedarf (+15 % Flottenlimit), Elfenbein (-10 % Kolonisierungskosten), Farbstoffe (-0,5 Unruhe), Kaffee und Weihrauch (für die neuen Regionen im Osten). Venedig macht Glas, Bursa Seide, Preußen Bernstein, Riga Schiffsbedarf.
- **Stadtwaren:** Seide, Glas, Papier und Farbstoffe sind Stadtwaren (Bonus in Städten, mehr Nachfrage mit mehr Städten).
- **Weniger Teuerung mit wachsender Wirtschaft:** Gebäude werden in hoch entwickelten Provinzen langsamer teurer (+2,5 % statt +4 % pro Entwicklung), Regimenter mit jeder Militärtechnologie nur noch +5 % statt +8 %.
- **Weichen der Zeitalter (Forschungs-Overhaul):** Jedes der vier Zeitalter stellt dein Reich vor drei große Fragen, eine alle 12 bis 20 Jahre (Buchdruck 1452, Söldner oder Miliz, die Vertriebenen von 1492, Seefahrt, Hexenwahn, Krone oder Stände …). Die Antwort gilt für den Rest des Spiels und gibt dauerhafte Boni. Jede Weiche lässt sich zweimal **vertiefen** (100 und 160 Punkte), und manche Antworten **verstärken sich** mit früheren (🔗, z. B. „Zuflucht gewähren“ + „Freie Siedler“). Übersicht mit ⚖ im Technologie-Fenster.
- **Historische Schlüsselentscheidungen mit menschlicher Alternative:** Sklavenhandel, Zwangsarbeit in eroberten Ländern, Vertreibung, Hexenprozesse, Leibeigenschaft und Kontributionen zahlen sofort Gold, kosten aber dauerhaft Unruhe, Ansehen oder Forschung und ziehen üble Folge-Ereignisse nach sich (Schiffsaufstand, entvölkerte Minentäler, leere Gassen). Die menschlichen Wege (freie Lohnarbeit, Verträge mit Afrikas Reichen, Schutzgesetze, Folterverbot, Bauernbefreiung) starten kleiner, sind voll vertieft aber mindestens so stark. Wer hart entschieden hat, kann über Ereignisse später umkehren (Predigt des Mönchs, Bittschrift zur Abschaffung).
- **51 neue Ereignisse:** 33 Folge-Ereignisse zu den Weichen und 18 skurrile Hofgeschichten (Tanzwut, der Elefant bei Hofe, das Schwein vor Gericht, Tulpenfieber, das Horn des Einhorns, die Teufelsknolle, der Goldmacher, der statt Gold Porzellan findet).
- KI-Reiche beantworten die Fragen selbst und vertiefen ihre Weichen, wenn Punkte übrig sind. Alte Spielstände laden weiter; fällige Fragen werden nachgeholt, eine pro Jahr.
- **Absturzsicheres Speichern:** Spielstände werden erst in eine Zwischendatei geschrieben und dann ausgetauscht; der vorherige Stand bleibt als Sicherung liegen. Ist ein Spielstand nach einem Absturz beschädigt, lädt das Spiel automatisch den vorherigen statt nur „beschädigt" zu melden.
- **Debug-Modus (Einstellungen → 🐞):** zeigt über der Karte FPS, Rechenzeit pro Monat, Arbeitsspeicher und Armeenzahl. Das Debug-Fenster (F12 oder im Menü) listet Leistung, die Größe aller wachsenden Spiellisten, die Provinzen mit den meisten Armeen und hat Test-Cheats: Gold/Punkte/Mannschaft, Provinz übernehmen, als anderes Reich spielen, Welt aufdecken, alle Kriege beenden, 1 oder 10 Jahre vorspulen, Ereignis per ID auslösen.
- **Absturz-Info:** Das Spiel merkt sich alle 10 Sekunden Jahr, Speicher und Spielzustand. Endet eine Sitzung unerwartet, zeigt das Debug-Fenster beim nächsten Start, wann und bei welchem Stand – samt Log-Ende. „📋 Bericht kopieren" legt alles in die Zwischenablage. Das Log (godot.log) wird jetzt auch auf Android geschrieben.

## v0.9.9 – 2026-11-15
- 🎵 Hintergrundmusik: sechs eigene, prozedural erzeugte Stücke (Laute, Harfe, Blockflöte, Trommel), vier für den Frieden und zwei kriegerische, die spielen, solange du im Krieg bist. Lautstärke unter ⚙️ Einstellungen → 🎵 Musik (aus, 25–100 %).
- 🛤 Straßen sehen jetzt aus wie auf einer alten Landkarte: sie schwingen über die gemeinsame Grenze statt quer über die Karte, Stufe 1 ist ein gestrichelter Pfad, Stufe 2 eine Straße, Stufe 3 eine doppelt gezogene Königsstraße. Keine Straßen mehr über Meerengen (Ärmelkanal).
- **Westafrika:** 32 neue Provinzen von Arguin bis ins Nigerdelta, mit den Reichen Mali, Songhai, Jolof und Benin, Gold als neuer Ware und einem Markt in Timbuktu. Die Küste bis Sierra Leone und das Sahel sind von Anfang an bekannt, der Golf von Guinea muss erst erkundet werden. Freies Land an der Küste wird wie in Amerika besiedelt; Karawanenrouten verbinden Marokko über Taghaza mit Timbuktu.
- **Truppen übers Meer:** Armeen schiffen sich in einem eigenen oder verbündeten Hafen ein und fahren an jede bekannte Küste, z. B. nach Amerika oder Afrika (Knopf „⛵ Seeweg“ im Armeefenster; ein Marschbefehl ohne Landweg nimmt automatisch das Schiff). Braucht 1 freies Schiff je 4 Regimenter und etwas Gold; feindlich beherrschte Meere sind gesperrt, bei der Landung kämpft die Armee schlechter. Die Fahrt ist auf der Karte zu sehen, die KI nutzt Seetransporte, wenn sie ihren Gegner zu Land nicht erreicht.
- **Mehr Siedler:** „🏕 Siedler anwerben“ (Diplomatie, bis zu 3-mal, jedes Mal teurer) und je 4 fertige Kolonien ein Siedler mehr (höchstens +2).
- **Kolonien auf der Karte:** Wachsende Kolonien sind in der Farbe des Siedlerreichs schraffiert und zeigen dessen Flagge mit Fortschrittsbalken und Prozent, auf jeder Zoomstufe.
- Fernhandel: Ab 1480 kann ein Reich mit Atlantikküste und Diplomatie-Technologie 8 eine Kap-Expedition schicken. Wer zuerst ankommt, öffnet den Seeweg nach Indien und hütet die Seekarten 15 Jahre. Danach rüsten alle Reiche, die den Weg kennen, Ostindienfahrer aus und gründen Faktoreien (Sofala, Hormus, Goa, Kalikut, Ceylon, Malakka, Molukken, Macau). Der Gewürzhandel wird jedes Jahr wertvoller; im Krieg mit mehr Schiffen lassen sich fremde Faktoreien erobern. Zu finden unter 💰 Wirtschaft → Handel → Fernhandel.
- Sobald der Seeweg offen ist, verlieren Venedig, Genua, Alexandria und Konstantinopel nach und nach bis zu 30 % Marktwert.
- Überseehandel: Waren aus kolonisierten Provinzen der Neuen Welt zählen im Markt doppelt. Märkte in Amerika erreichen nur Reiche, die sie kennen und eine Atlantikküste oder eine Kolonie haben (vorher handelten auch Osmanen und Mailand in der Karibik).
- Marktherr 👑: Wer mindestens 50 % der Handelsmacht eines Markts hält, bekommt dort +15 % Einnahmen und etwas Prestige. Das Handelsfenster zeigt die Krone, das Log meldet Gewinn und Verlust.
- Diplomatische Kapazität: Bündnisse und Vasallen belegen je einen Platz (3 zu Beginn, mehr mit Diplomatie-Technologie). Über dem Limit kostet jeder Platz zu viel Diplomatie und Prestige, neue Bündnisse sind gesperrt; die KI lässt überzählige Bündnisse fallen und nimmt dann keine Vasallen mehr. Bündnisse kosten außerdem mehr, je größer das Reich ist.
- Start mit 150 📜/🕊️/⚔️ (statt 50) und 150 Gold (statt 40).
- **Suche:** Provinzen und Nationen lassen sich jetzt per Name finden (☰ Menü → 🔍 Suchen, am PC Taste S oder Strg+F). Ein Treffer zentriert die Karte und öffnet das passende Fenster; Nationen stehen vorn, Namen mit passendem Anfang zuerst. Unerforschtes Land bleibt verborgen.
- **Nächste Armee:** Taste A (am Handy der Knopf „👉 Nächste Armee“ im Armeefenster) springt reihum zu deinen Armeen, untätige zuerst, und zentriert die Karte.
- Wirtschaft › Kasse ist deutlich kürzer: oben die Bilanz, darunter Einnahmen und Ausgaben nebeneinander. Haushalt und Kredit teilen sich eine Zeile, ebenso Autobau und Mindestkasse (± 50). Auf 1280×720 passt die Seite jetzt ohne Scrollen.
- Wirtschaft › Handel: Die Marktzeilen sind kompakter, dadurch passen mehr Märkte auf den Bildschirm.
- Provinz: Die drei Entwickeln-Knöpfe stehen in einer Zeile. Ein einzelner Knopf darunter nutzt die volle Breite, statt den Preis abzuschneiden.
- Kein abgeschnittener Text mehr: Buttons brechen in eine zweite Zeile um statt mit "…" zu enden, lange Fenstertitel werden kleiner statt gekürzt.
- Obere Leiste: große Zahlen kurz (123k statt 123456, genaue Werte im Tooltip); wenn es eng wird, rückt die Leiste zusammen und blendet den Reichsnamen aus, damit AE und Truppen immer sichtbar bleiben (auch bei 140 % UI-Größe).
- Stände: Jede Wahl, die einen Stand verärgert, zeigt jetzt, wohin seine Zufriedenheit fällt ("Würde setzen: Adel Ziel 55 → 45 (jetzt 52)", Warnung wenn er zornig würde). Gilt für Gesetze, Reformen, Berater, Kompanien, Haushalt, Technologien und Ereignisse ("Bürger −2 (50 → 48)").
- Neue Pixel-Icons für alle Gesetze, Staatsreformen und Stände; Berater und Kompanien zeigen ihr Symbol.
- Kurze Flavour-Texte für alle 52 Berater, 14 Herrschereigenschaften, 90 Technologien sowie Gesetzes- und Reformgruppen.
- Reiche gründen ist etwas leichter: Italien braucht 5 statt 6 Kernprovinzen, das Deutsche Reich 6 statt 8, die Iberische Krone und das Römische Reich je 6 statt 7, der Maghreb 5 statt 6. In Testpartien gründete die KI vorher fast nur Großbritannien.

## v0.9.8 – 2026-11-15
- Kriege enden jetzt: Wer sein ganzes Land (95 %) besetzt sieht oder bei 75 Kriegspunkten Rückstand erschöpft ist, kapituliert und gibt jede besetzte Provinz her, auch eine Totalannexion. Vorher zählt „Druck“ (Kriegsmüdigkeit und besetztes Land des Gegners) zu deinen Kriegspunkten dazu; das Friedensfenster zeigt beides an.
- Besetztes eigenes Land treibt die Kriegsmüdigkeit nach oben, nach dem Frieden sinkt sie schneller, und sie erzeugt weniger Unruhe (weniger Revolten).
- Koalitionen gegen den Spieler sind milder: Grenze 35 % höher, nur Nachbarn in kürzerer Reichweite, höchstens 3 Mitglieder, halbe Beitrittschance, Krieg erst bei gleicher Stärke. Ein Friedensschluss bringt dem Spieler höchstens 60 AE. KI-Koalitionen haben höchstens 5 Mitglieder.
- Neues Marine-Fenster (⚓ in der linken Leiste): Schiffe bauen, Station per Liste wählen, Seekrieg je Meer und Blockaden in beide Richtungen auf einen Blick.
- Flottenaufträge: Seeherrschaft (volle Kampfkraft), Blockade (deine Blockaden kosten den Gegner mehr Einkommen und beschleunigen Belagerungen stärker) und Handelsschutz (feindliche Blockaden treffen halb so hart, im Frieden +5 % Handel). Die KI nutzt sie auch.
- **Ereignisse zur Reichsgründung:** Jedes der acht Reiche hat jetzt ein eigenes Ereignis beim Ausrufen (z. B. „Italia unita“, „Roma renata“, „Die Republik beider Völker“) mit drei Entscheidungen; es erscheint sofort nach dem Klick.
- **Weltgeschichte:** Die Partie schreibt jetzt eine eigene Weltchronik: Untergänge von Nationen, neue Reiche, Kaiserwahlen, Personalunionen, Kriege der Großmächte, Koalitionskriege, Glaubenswechsel, die Reformation und Großprojekte der Großmächte. Sie steht im 📜 Chronik-Fenster unter „🌍 Weltgeschichte“ (neueste zuerst) und am Spielende über den Knopf „🌍 Weltgeschichte“ als ganze Geschichte von 1444 bis heute. Sie wird mitgespeichert.
- **Die Neue Welt:** Die Karte reicht jetzt bis Nord- und Mittelamerika (95 neue Provinzen von der Hudsonbucht bis Panama, Karibik und Große Seen). Der leere Mittelatlantik ist gestaucht, damit die Karte auf dem Handy eine Textur bleibt.
- **Terra incognita und Entdeckungsfahrten:** Amerika liegt am Anfang im Nebel. Reiche mit Atlantikküste schicken ab Diplomatie-Technologie 7 Expeditionen von Meer zu Meer (Nationsfenster → 🧭 Neue Welt); jede gelungene Fahrt deckt ein Meer und seine Küsten auf. Nach 25 Jahren wird jede Entdeckung Allgemeinwissen.
- **Kolonien:** Auf bekanntem Land der Ureinwohner gründen Siedler Kolonien (Gold vorab und monatlich). Sie wachsen einige Jahre, starke Ureinwohner bremsen und überfallen sie, ein Abkommen (🕊️) halbiert ihre Stärke. Danach ist die Provinz fester Teil des Reiches. Die KI kolonisiert mit (Portugal und Spanien am eifrigsten).
- **Reiche der Ureinwohner:** Azteken, Tlaxcala, Zapoteken, Purépecha, Maya, K'iche' und Irokesen sind echte Nationen, mit Naturglauben und eigenen Flaggen.
- **Kolonialwaren:** Zucker, Tabak und Kakao sind neue Güter; dazu Pelze, Fisch, Silber und Holz aus Amerika, eigene Märkte in Tenochtitlan, Quisqueya und Massachusett.
- **Karte bereinigt:** Provinzen greifen nicht mehr über das Wasser auf fremde Küsten (Kintyre gehörte zu Ulster, die Ferse Apuliens zu Albanien, Finnlands Südküste zu Reval), und oben ragte Land über den Kartenrand hinaus.
- Haushalts- und Investitions-Regler: Das Mausrad scrollt jetzt das Panel statt den Regler zu verstellen. Wer auf dem Handy senkrecht über einen Regler wischt, scrollt ebenfalls und der Regler springt auf den alten Wert zurück. Solange ein Regler gezogen wird, baut sich das Panel nicht mehr neu auf.
- Fehler behoben: Beim Ziehen eines Reglers (oft bis zum Maximum) erschien eine riesige leere Hinweisbox. Ursache war ein Langdruck-Hinweis, dessen Text außerhalb des Bildschirms lag. Auf Reglern gibt es keinen Langdruck-Hinweis mehr, und Hinweisboxen sind immer so groß wie ihr Text.
- Die Chronik-Meldungen erscheinen klein unten links über der Kartenleiste statt groß in der Bildschirmmitte.
- Neue Kartenmodus-Leiste unten: ein Klick pro Modus, der aktive ist gold umrandet. Tab und Umschalt+Tab schalten weiter bzw. zurück.
- Mehr Tastenkürzel am PC: N/E/T/G/D/K/M/L/R öffnen die Panels (ein zweiter Druck schließt sie), V die Kartenmodi, +/− das Tempo, Pfeiltasten verschieben die Karte, Bild↑/↓ zoomt, F5 speichert schnell, F11 schaltet randloses Vollbild um, F1 zeigt alle Kürzel.
- PC: Einstellung „Fenster“ mit Fenster, Maximiert oder Randlos (Vollbild ohne Fensterrand).
- Aufgeräumtes Menü: Einstellungen und Tastenkürzel haben eigene Seiten, das Hauptmenü zeigt nur noch die Aktionen.
- **Reiche gründen:** Acht neue Großreiche lassen sich ausrufen: Italien, Deutsches Reich, Großbritannien, Polen-Litauen, Iberische Krone, Römisches Reich, Persisches Reich und Maghreb. Wer genug der Kernprovinzen hält (z. B. Italien: 6 von 7 aus Rom, Florenz, Mailand, Venedig, Neapel, Genua, Bologna), im Frieden ist und 100 📜 hat, ruft das Reich im Reichsfenster unter „👑 Reich gründen“ aus. Das bringt neuen Namen, eigene Pixel-Flagge und Kartenfarbe, +25 ⭐ Prestige, Ansprüche auf die fehlenden Provinzen und einen dauerhaften Bonus (Quelle „Reichsgründung“). Jedes Reich gibt es nur einmal, jede Nation gründet höchstens eins. Die KI gründet selbst (meist 1–3 Reiche pro Partie), der Berater meldet, wenn du bereit bist.
- **Weiterspielen nach 1644:** Nach der Schlusswertung gibt es den Knopf „▶️ Weiterspielen“. Das Spiel läuft dann ohne Enddatum weiter; Punkte und Platz in der Ruhmeshalle bleiben so, wie sie zum Spielende waren. Das freie Spiel übersteht Speichern und Laden.
- **Städte wachsen:** Eine Stadt, die ihr Besitzer in Frieden hält, gewinnt ab und zu von selbst +1 Entwicklung (Zuzug vom Land; Marktzentren und Häfen öfter), bis zur weichen Entwicklungsgrenze. Das Land wächst weiterhin nur durch Entwickeln.
- **Rivalen-Missionen:** Jede spielbare Nation hat zwei neue Missionen: „Ein würdiger Rivale“ (einen Rivalen erklären) und „Die Macht gezeigt“ (Machtprojektion 50), mit nationalem Flavour-Text und kleinem dauerhaften Bonus. Missionsbedingungen zu Rivalen/Machtprojektion und die Belohnungen „Machtprojektion“/„Beziehungen zu Rivalen“ werden jetzt im Missionsfenster lesbar angezeigt (vorher unbeschriftet).
- **Städte, Runde 2:** Acht neue Ereignisse rund um Stadt und Land (Stadtrecht, Zunftstreit, Markttag, Fieber in der Stadt, Freibrief mit sofortiger Stadtgründung, Erntedank, Stadtmauern), Ereignisbedingungen `cities_min`/`cities_max` und Effekt `urbanize`. Kartenmodus Entwicklung unterscheidet jetzt Stadt (Ziegelton) und Land (grün-gold) mit Legende. Häfen erscheinen auf der Karte als kleine Pier mit Boot.
- **Stadt und Land:** Jede Provinz ist jetzt Land oder Stadt (Kachel im Provinzfenster). Städte zahlen +20 % Steuern, haben +25 % Handelsmacht und einen Bauplatz mehr, stellen aber 30 % weniger Mannschaften und sind etwas unruhiger; das Land bringt +30 % Mannschaften und −0,5 Unruhe. Stadtgüter (Tuch, Wein, Salz, Eisen, Kupfer, Silber) werden in Städten +15 % besser hergestellt, Landgüter auf dem Land. Ab Entwicklung 10 lässt sich eine Provinz für Gold in 24 Monaten zur Stadt ausbauen („Stadt gründen“) oder in 12 Monaten wieder zu Land machen. Zu Beginn sind entwickelte Provinzen, Marktzentren und Großmacht-Hauptstädte Städte; die KI gründet selbst Städte. Mehr Städte auf der Welt verteuern Stadtgüter und verbilligen Landgüter. Der Berater schlägt passende Provinzen vor.
- **Siedlungen auf der Karte:** Städte erscheinen ab mittlerer Zoomstufe als Pixel-Städtchen (mit Mauern ab Entwicklung 16 oder Festung), entwickeltes Land (ab Entwicklung 8) als Dorf. So sieht man Entwicklung und Stadtgründungen direkt auf der Weltkarte.
- Kartenmodus Diplomatie: Rivalen (deine und die, die dich als Rivalen führen) erscheinen orange, mit eigenem Eintrag in der Legende.
- Releases enthalten nur noch APK und EXE. Der Browser-Build wird nicht mehr automatisch gebaut; er lässt sich beim manuellen Start des Build-Workflows per Schalter „web“ wieder dazunehmen.
- Diplomatie-Liste: Rivalen (deine und die, die dich als Rivalen sehen) stehen in einer eigenen Gruppe „Rivalen“; in der Rangliste tragen sie ein 🎯.

## v0.9.7 – 2026-11-13
- **Handelsembargo:** Gegen einen Rivalen kannst du für 20 🕊️ ein Embargo verhängen: er verliert 10 % Handelseinkommen, du selbst 3 %. Es endet mit der Rivalität. Die KI sperrt Rivalen mit starkem Handel ebenfalls aus. Embargos gegen dich stehen im Fenster der Nation und in der Modifikator-Übersicht.
- **Acht Ereignisse rund um Rivalen:** der erste erklärte Rivale, Spott am fremden Hof, Grenzzwischenfälle, ein Spion des Rivalen, Überläufer im Krieg, Schmähschriften aus seiner Druckerei, verblassender Ruhm, und „Die Macht gezeigt“, sobald deine Machtprojektion 50 erreicht. Neue Bedingungen rivals_min, rivaled, power_proj_min, rival_at_war und Effekte power_proj, rival_rel für Ereignisse und Missionen.
- **Ruhmeshalle:** Jede beendete Partie (Spielende 1644 oder Untergang) landet mit Nation, Schwierigkeit, Punkten, Endrang, Entwicklung und Datum in der Ruhmeshalle (🏆 im Hauptmenü, bis zu 30 Einträge, beste zuerst). Das Spielende zeigt deinen Platz darin und feiert einen neuen Rekord.
- **Rivalen und Machtprojektion:** Im Fenster einer anderen Nation kannst du bis zu zwei ähnlich starke Nachbarn zum Rivalen erklären (−25 Beziehung). Kriege gegen Rivalen brauchen keinen Anspruch und kosten keine Extra-AE. Gewonnene Schlachten, eroberte Provinzen und die Unterwerfung eines Rivalen bringen 🎯 Machtprojektion (bis 100): bis +1,5 ⚔️ im Monat, etwas Prestige und schnelleren AE-Abbau; sie zerfällt um 5 im Jahr. Eine Rivalität aufzugeben kostet 10 Prestige und sperrt den Rivalen 10 Jahre. Die KI wählt ihre Rivalen selbst, bevorzugt das größte Reich in Reichweite: Rivalen schließen kein Bündnis miteinander, greifen sich eher an und treten Koalitionen gegen den Rivalen eher bei. Ein neues Ereignis meldet, wenn dich jemand zum Rivalen erklärt.
- **Konstantinopel fällt wieder:** Wählen die Osmanen im Ereignis „Der Rote Apfel“ die Belagerung, steht Byzanz allein da, denn Verbündete und Schutzmächte springen ab. Wer die Hauptstadt eines Gegners beansprucht, nimmt sie im Frieden, statt ihn zum Vasallen zu machen. In Testpartien fiel die Stadt meist zwischen 1453 und 1477. Damit die Osmanen nicht noch stärker werden, sind sie etwas weniger angriffslustig.
- **Totalsieg bringt Land:** Bei 100 % Kriegspunkten bekommt der Sieger jetzt mindestens die beste besetzte Provinz, auch wenn eine große Hauptstadt mehr als 100 % kosten würde. Bisher endete so ein Krieg manchmal ohne Gebietsgewinn.
- **KI wirtschaftet vernünftiger:** Die KI wählt bei Ereignissen kaum noch Optionen, die sie sich nicht leisten kann. Staatsbankrotte der KI sind dadurch um rund 85 % seltener.
- **Krieg und Diplomatie: Kontext-Ereignisse:** 15 neue Ereignisse passend zu den mehrmonatigen Schlachten und Belagerungen: erster Sieg und erste Niederlage im Feld, eine Schlacht über Monate, die erste eroberte Festung, Feinde in der Hauptstadt, siegreicher, bitterer und weißer Friede, eine Koalition gegen dich, erster Vasall und Unterwerfung. Dazu kommen Ereignisse zu Bündnissen, Vasallen und hoher aggressiver Expansion.
- Osmanen, Polen und Burgund werden bei der Nationenwahl nicht mehr als „weniger Missionen und Ereignisse“ markiert. Sie haben inzwischen so viel Inhalt wie die großen Nationen.
- **Events: Qualitätsrunde:** Vier späte Ereignisse für Polen und die Osmanen lagen nach dem Spielende (1650–1718) und konnten nie kommen. Sie sind ersetzt durch Ereignisse aus der Spielzeit: Gustav Adolf in Preußen, das Lager von Chotyn, der junge Sultan und die Janitscharen, Murad IV. zieht nach Osten.
- Doppelte Titel entschärft: Habsburg und der Papst haben eigene Titel für Augsburg, Gegenreformation und Trient. Der Augsburger Religionsfriede kommt für Habsburg nicht mehr doppelt. Die beiden Hexenprozess-Ereignisse schließen sich jetzt gegenseitig aus. Die holländischen Schiffbauer im Flottenereignis heißen jetzt „Die Fleute“ (ab 1590).
- Neues Prüfwerkzeug für Ereignisse und Missionen (tools/event_audit.py, tools/event_audit.gd). Ein neuer Test findet Bedingungen und Effekte, die das Spiel stillschweigend ignorieren würde.
- **Performance:** Karte: Provinzflächen, Grenzen, Straßen und Seewege liegen jetzt in einer festen Ebene, die beim Verschieben nur mitbewegt statt neu gezeichnet wird. Die Zeichenzeit beim Verschieben sinkt dadurch um etwa die Hälfte (gemessen am Desktop: 6,3 auf 3,2 ms pro Frame bei weitem Zoom), was vor allem auf Handys flüssigeres Scrollen bringt.
- Die Position der Reichsnamen wird nicht mehr jeden Frame neu berechnet.
- Technologie: Die Gebäude-Symbole stehen auf den Kacheln jetzt in einer eigenen, größeren Zeile, im Handy-Modus auch mit größerer Kosten-Zeile.
- Regierung: Der Erben-Abschnitt und das Erben-Fenster erklären die Regentschaft (ab welchem Alter, Wirkung, keine Regentschaft in Wahlmonarchien und Republiken). Ist gerade kein Staatsformwechsel möglich, nennt die Karte den Grund (Krieg, Punkte, Prestige oder Jahr).

## v0.9.6 – 2026-10-29
- **Mehr zu tun zwischen 1600 und 1644 (14 Ereignisse, 10 Missionen):** Handelskompanien, Fernrohr, Hofmaler,
  die erste Oper, Post, Festungsstädte, Absolutismus, Hexenprozesse, kalte Jahre, Tulpenfieber, ein Friedenskongress,
  eine Akademie der Wissenschaften und zum Schluss die Chronik deines Reiches. Jedes spielbare Land hat eine große
  späte Mission (z. B. „Herrin der Meere“, „Das Große Jahrhundert“, „Die Donaumonarchie“) mit viel Prestige als
  Belohnung, das in die Endwertung zählt.
- **KI nutzt ihre Kriegskasse:** Reiche Staaten der KI, die mehr als zwei Jahreseinkommen horten, halten auch im Frieden ihr volles Heer und ziehen etwas eher in den Krieg. Bisher saßen friedliche Mittelmächte wie Nowgorod oder Genua im Spätspiel auf bis zu 20.000 Gold, das sie für nichts mehr ausgeben konnten.
- **Flotten-Missionen und -Ereignisse passen zum Seekrieg:** Missionen wie „Die Royal Navy“, „Die Unbesiegbare
  Armada“ oder „Die Flotte des Sultans“ verlangen jetzt Schiffe statt Landregimenter und belohnen mit Flottenstärke.
  Ereignisse wie Lepanto, Barbarossa oder neue Werften bringen Schiffe statt Kampfkraft an Land.
  Flottenstärke erscheint jetzt auch in der Modifikator-Übersicht.
- **Landwege statt falscher Meerengen:** Konstantinopel–Edirne, Morea–Thessalien und Krim–Saporischschja sind wieder normale Landgrenzen. Bisher galten sie als Meerengen, die eine feindliche Flotte sperren konnte. Dadurch kamen die Osmanen nie über Land nach Konstantinopel, und Byzanz überlebte in jeder Partie.
- **Spätere Geschichte für Burgund, Polen und die Osmanen (18 Ereignisse):** Burgund, falls es überlebt:
  Generalstände, Erasmus, flämische Maler, Sturmfluten, eine Admiralität und die Frage der Königskrone. Polen:
  Kosakenregister, Danziger Korn, Chmelnyzkyj, Liberum veto, die Sintflut und Jan Sobieski. Osmanen:
  Celali-Aufstände, Köprülü-Wesire, Candia, Kara Mustafa vor Wien, die Kadızadeliler und die Tulpenzeit.
- Technologie: Kacheln zeigen das Symbol des Gebäudes, das sie freischalten (🏪, 🎓 …), statt eines allgemeinen 🏗. Das Detailfenster listet jedes freigeschaltete Gebäude oder jede Stufe mit Wirkung und zeigt, in wie vielen deiner Provinzen der Ausbau sofort möglich ist. Der Erforschen-Knopf schneidet die Kosten nicht mehr ab.
- Lesbarkeit: Wirkungen in Gesetzen, Reformen, Beratern und Co. brechen nicht mehr mitten im Eintrag um („−10 %“ und „Mannschaften“ stehen immer zusammen).

## v0.9.5 – 2026-10-28
- Neuer Kartenmodus „Reich“: Kaiser (gold), Kurfürsten (orange) und Reichsmitglieder (violett) auf einen Blick. Er ist auch direkt aus dem Reichsfenster erreichbar („🗺️ Reich auf der Karte zeigen“).
- Flüssiger bei hoher Geschwindigkeit: Das offene Seitenfenster wird höchstens etwa dreimal pro Sekunde neu aufgebaut statt jeden Spielmonat, und der Autosave läuft höchstens alle 30 Sekunden statt jedes Spieljahr. Beim Verlassen oder Wechseln der App wird weiterhin sofort gespeichert. Am Handy war beides teurer als die Spielberechnung selbst.
- Berater ernennen: Filter nach Art (Alle / Verwaltung / Diplomatie / Militär) mit Anzahl; bezahlbare Berater stehen oben. Weniger Scrollen.
- Regierung › Gesamt: Die Gesamtwirkung zeigt jetzt jede Quelle einzeln (Staatsform, Herrscher-Eigenschaft, Berater, Kompanien, Gesetze, Reformen, Zeitalter-Ziele) statt eines Sammelblocks.
- Regentschaft: Erben haben jetzt ein Alter. Stirbt der Herrscher, solange der Erbe jünger als 15 ist, regiert ein Regentschaftsrat bis zur Volljährigkeit (+10 Zufriedenheit Adel, +0,5 Unruhe, −1 Prestige/Jahr, +10 % Aggressive Expansion). Die Erben-Karte warnt vorher („droht Regentschaft“). Drei neue Ereignisse rund um den Regentschaftsrat, eines davon beendet die Regentschaft vorzeitig.
- Spielstände speichern jetzt die Marktführer pro Ware. Bisher wurden sie beim Laden neu berechnet, sodass ein geladenes Spiel leicht anders weiterlief.
- Staatsform wechseln (Regierung › Recht): innerhalb der Familie (Monarchie, Republik, Kirche, Stämme) für 250 Verwaltungspunkte und 20 Prestige, nur im Frieden, danach 40 Jahre gesperrt. Neu: Absolute Monarchie ab 1580 für Reiche ab 10 Provinzen (+0,5 Verwaltung/Monat, +10 % Steuern, −10 Zufriedenheit Adel, +0,25 Unruhe). Die KI wechselt selten und nur zu einer klar besseren Form.
- **Ereignisse für Gebäude und Flotte (16 neu):** Die erste Manufaktur, Festung, Wechselbank, das erste Zeughaus
  usw. bringen jetzt ein eigenes Ereignis, ebenso das erste Gebäude auf höchster Stufe. Der erste Seesieg und die
  erste Niederlage zur See haben eigene Ereignisse, dazu Kaperbriefe, Stürme, Blockaden, Kartenzeichner und
  holländische Schiffbauer. Manche Entscheidungen bringen oder kosten Schiffe.
- **17 Ereignisse um Herrscher und Erben:** Der Erbe wird volljährig, ein berühmter Lehrer bietet Unterricht an, ein grausamer, zaghafter oder verschwenderischer Erbe lässt sich vielleicht noch umerziehen. Ein gelehrter Herrscher gründet eine Bibliothek, ein frommer will pilgern, ein Baumeister plant einen Palast. Viele Entscheidungen ändern die Fähigkeiten oder die Eigenschaft von Herrscher und Erbe.
- **Herrscher-Eigenschaften:** Herrscher und Erben haben jetzt oft eine Eigenschaft mit echter Wirkung, zum Beispiel Baumeister (−10 % Baukosten), Feldherr, Gelehrt (billigere Technologien), Kaufmannsgeist, aber auch Grausam, Zaghaft oder Verschwender. Der Erbe bringt seine Eigenschaft auf den Thron. Ob ein Enterben lohnt, hängt also nicht nur von seinen Werten ab. Die Eigenschaft steht im Regierungskopf und auf der Erben-Karte.

## v0.9.4 – 2026-10-28
- **Volle Punkte gehen nicht mehr verloren:** Erreicht Verwaltung, Diplomatie oder Militär das Maximum, entwickelt
  das Spiel automatisch die billigste eigene Provinz mit dem Überschuss (nach dem Forschungsplan).
- **Verwaltung wieder wie die anderen:** Die Grundrate ist wieder für alle drei Punktearten gleich (2 pro Monat).
- Neu: „📈 Verlauf der Großmächte“ in der Rangliste und am Spielende. Das Diagramm zeigt die Punkte der fünf besten Reiche und deine eigenen, Jahr für Jahr, jede Linie in Kartenfarbe und mit Flagge am Ende.
- Reichsfenster: Die Stimme jedes Kurfürsten zeigt jetzt die Flagge des Kandidaten statt eines Kürzels wie „HAB“.
- Obere Leiste: Bei großer UI-Größe auf schmalen Bildschirmen verschwinden Geschwindigkeit und Menü (☰) nicht mehr hinter dem Rand; die Ressourcen lassen sich stattdessen seitlich wischen.
- Rangliste: eine Nation pro Zeile, damit bei langen Namen die Punktzahl sichtbar bleibt.
- Fix: Flaggen und Pixel-Symbole wurden nach Ändern der UI-Größe oder des Fensters (vor allem auf PC) zu Kästchen mit Hex-Codes bzw. Windows-Emoji. Die Pixel-Schrift behält ihre Glyphen jetzt bei jeder Skalierung.

## v0.9.3 – 2026-10-28
- **KI-Armeen marschieren zielstrebiger:** Sie bleiben bei ihrem Marschziel, solange kein deutlich besseres
  auftaucht (ein Richtungswechsel setzt den Marsch zurück), fliehen vor Übermacht in die nächste sichere eigene
  Provinz statt quer durchs Land zur Hauptstadt und lassen Armeen in laufenden Schlachten in Ruhe.
- **Hohe Gebäudestufen teurer:** Die Kosten steigen pro Stufe jetzt steiler (Stufe 5 kostet etwa 13× statt 7,5× die
  Grundkosten). Neue Gebäude lohnen sich dadurch eher als die x-te Ausbaustufe, das Spätspiel ist weniger zugebaut.
- **Verwaltungskosten großer Reiche:** Wer über 100 Entwicklung hinauswächst, zahlt einen Anteil seiner Einnahmen
  für die Verwaltung (+0,05 % je Entwicklungspunkt, höchstens 35 %). Kleine Länder zahlen nichts. Sichtbar in der
  Wirtschaftsübersicht unter 🏛️. Damit stapeln Großmächte im Spätspiel nicht mehr zehntausende Gold.
- **Mana ausgeglichener:** Entwickeln lässt sich jetzt wahlweise mit 📜 Verwaltung, 🕊️ Diplomatie oder ⚔️ Militär
  bezahlen (gleicher Preis, drei Buttons im Provinzfenster). Verwaltung wächst um 3 statt 2 Punkte pro Monat.
  Ansprüche haben ein eigenes Symbol 🎯 (sie kosten wie bisher Diplomatie, das alte 📜 sah nach Verwaltung aus).
- **Seekrieg mit klaren Regeln:** Jedes Land mit Küste hat eine Flotte (⚓ im Nationsfenster: bauen für Gold und etwas Militär-Macht, Limit wächst mit Küstenentwicklung und Häfen). Die Schiffe kreuzen in den eigenen Küstenmeeren oder gebündelt in einem Meer deiner Wahl. Die Karte kennt 11 Meere von der Nordsee bis zum Kaspischen Meer.
- **Seeherrschaft:** Wer im Krieg in einem Meer mindestens 1,5-mal so viele Schiffe hat, beherrscht es. Dann sind für den Gegner die Überfahrten dort gesperrt (Meerengen sind jetzt gestrichelt auf der Karte, rot = gesperrt) und seine Küstenprovinzen blockiert: weniger Einkommen, Belagerungen dort gehen schneller. Ohne Überzahl bleibt das Meer umkämpft und offen.
- **Seeschlachten:** Treffen Flotten aufeinander, kommt es zur Seeschlacht. Der Verlierer verliert Schiffe, der Sieger bekommt Kriegspunkte. Das Kriegsfenster zeigt für jedes Meer die Schiffe beider Seiten und wer es beherrscht, im Krieg stehen sie auch auf der Karte.
- **Großbauwerke mit eigener Geschichte:** Jedes der 7 Großbauwerke hat jetzt drei Ereignisse, die genau zum
  passenden Zeitpunkt kommen: beim Baubeginn (Pläne, Geldgeber, Bauleute), bei halber Bauzeit (Gewölbe, erste
  Studenten, Probeschüsse ...) und bei der Fertigstellung (Weihe, Eröffnung, erster Jahrgang). Manche Entscheidungen
  bringen den Bau schneller voran.
- **Gebäude brauchen Technologie:** Höhere Gebäudestufen kommen jetzt mit dem Fortschritt. Stufe 2 bis 5 von Marktplatz, Werkstatt, Gutshof, Kaserne und Manufaktur brauchen je eine passende Technologie (ab etwa 1484, 1528, 1572 und 1616), dazu Hafen, Straßen, Festung und Gerichtshof in ihren höheren Stufen. So wird im Spätspiel nicht mehr alles auf einmal ausgebaut. Das Tech-Fenster zeigt mit 🏗, was eine Technologie freischaltet.
- **Drei neue Spätgebäude:** 🎓 Universität (billigere Technologien, Prestige), 🏦 Börse (Einkommen fürs ganze Reich) und 🛡 Zeughaus (weniger Armeeunterhalt, mehr Truppenlimit). Jedes davon wird durch eine Technologie freigeschaltet und ist teuer, und du kannst höchstens drei pro Reich bauen.
- **Marschzeit statt Sprung:** Armeen ziehen nicht mehr stur eine Provinz pro Monat. Jeder Schritt kostet Zeit nach Entfernung und Gelände (Ebene, Wald, Hügel, Gebirge, Wüste, Sumpf), eine Überfahrt über eine Meerenge einen Monat extra. Eigene Straßen machen schneller. Bis ein Schritt fertig ist, steht die Armee noch in der alten Provinz, auf der Karte rückt sie sichtbar vor. Wer umdreht, fängt den Schritt von vorn an.
- **Kein Katz-und-Maus mehr:** Zieht eine Armee in dem Monat ab, in dem ein Feind ihre Provinz betritt, wird sie abgefangen. Armeen, die aneinander vorbeiziehen wollen, treffen sich.
- **Schlachten dauern:** Eine Schlacht läuft über mehrere Runden (zwei pro Monat): erst Plänkeln, dann Nahkampf. Wessen Kampfmoral zuerst bricht, verliert und wird verfolgt. Armeen, die herankommen, greifen ein; aus einer laufenden Schlacht kann man nicht abmarschieren. Auf der Karte zeigt ⚔️ die Schlacht mit der Kampfmoral beider Seiten.
- **Gelände zählt:** Wer die Provinz hält, kämpft in Hügeln, Wald, Sumpf und vor allem im Gebirge stärker. Truppen, die gerade übers Meer kamen, kämpfen in den ersten Runden schlechter. Gelände steht im Provinzfenster und im Karten-Tooltip.
- **Flaggen-Fix:** Alle Länderflaggen werden beim Start als Pixel-Zeichen angelegt statt erst beim ersten Anzeigen.
  Vorher entstand eine Flagge manchmal mitten im Zeichnen (Tooltip über der Karte am PC) und konnte als kryptisches
  Zeichen erscheinen. Länder ohne eigene Flagge zeigen eine weiße Flagge statt eines Kastens.
- **Erbe enterben:** Im Erben-Fenster kannst du einen schwachen Erben für 25 Prestige enterben, dann wird ein neuer mit zufälligen Fähigkeiten benannt. Das geht höchstens alle 10 Jahre.
- **Thronfolger:** Jede Nation hat jetzt einen Erben (in Republiken, Theokratien, Ordensstaaten und Wahlmonarchien einen Nachfolger) mit eigenen Fähigkeiten. Er steht oben im Hof-Tab und besteigt den Thron, wenn die Zeit des Herrschers abgelaufen ist; vorher kam einfach ein Zufallsherrscher. Einmal im Jahr kannst du ihn für Punkte in einem Fach unterrichten lassen (+1 auf Verwaltung, Diplomatie oder Militär, höchstens 4). Jede Stufe macht den nächsten Unterricht teurer. Die KI bildet ihren Erben nur aus, wenn sie Punkte übrig hat.
- **Recht-Tab kompakter:** Gesetzes- und Reformkarten sind etwa ein Viertel niedriger, so dass weniger gescrollt werden muss. Jede Gesetzeskarte zeigt jetzt, wie viele andere Optionen du gerade einführen könntest („2 weitere möglich“). Lange Sperrzeiten stehen in Jahren statt Monaten.
- **Forschungsplan:** Im Detailfenster einer Technologie kannst du sie jetzt vormerken (fehlende Vorgänger kommen automatisch mit). Vorgemerktes wird der Reihe nach erforscht, sobald die Punkte reichen, sodass am Punkte-Limit nichts mehr verfällt. Frühe Technologien warten auf ihr reguläres Jahr, außer deine Punkte sind voll. Der neue Knopf „📜 Plan“ zeigt die Reihenfolge, warum die nächste wartet, und lässt dich umsortieren oder streichen; vorgemerkte Kacheln tragen ihre Platznummer.
- **Neues Gesetz „Außenpolitik“:** Zurückhaltung, Expansionsdrang (schnellere Eingliederung und Prestige, aber mehr
  Aggressive Expansion), Heiratspolitik (mit der Technologie Heiratspolitik) oder Gleichgewichtspolitik (AE baut
  schneller ab, ein Regiment weniger). Die Reform „Absolutismus“ heißt jetzt „Alleinherrschaft der Krone“, damit sie
  nicht mit dem gleichnamigen Gesetz und Zeitalter verwechselt wird. Gesetze ohne Wirkung zeigen keine Leerzeile mehr.
- **Fünfte Reformstufe „Herrschaftsform“ (ab 1610):** Absolutismus (+1 Verwaltung, +2 Truppenlimit, Adel und Bürger
  verärgert), Parlamentarische Krone (+10 % Steuern, weniger Unruhe, Bürger zufrieden, −0,5 Verwaltung) oder
  Aufgeklärte Herrschaft (billigere Forschung, mehr Produktion, der Klerus grollt).
- **Neue Technologie-Stufe für das Spätspiel (9 Techs):** Jeder Zweig bekommt eine zehnte Technologie für 1638
  (regulär ab 1618): Kabinettsregierung, Colbertismus, Akademie der Wissenschaften, Westfälisches System,
  Ostindische Kompanien, Souveränität, Bajonett, Vauban-Festungsbau und Generalkriegskommissariat. Bisher war der
  Baum um 1620 fertig erforscht.
- **Forschen vor der Zeit:** Technologien lassen sich bis zu 15 Jahre vor ihrem regulären Zeitfenster erforschen,
  jedes Jahr Vorsprung kostet 5 % mehr (höchstens +75 %). Solche Felder tragen im Technologiebaum den Zusatz
  „früh“, das Detailfenster nennt Aufschlag und regulären Termin. Die KI geht nur mit Punkte-Überschuss voran.

## v0.9.2 – 2026-10-27
- **🎓 Erste Schritte:** Sechs kleine Einstiegsziele oben im 💡 Ratgeber (entwickeln, bauen, forschen, Berater,
  Regiment, Bündnis oder Heirat). Antippen führt hin, erledigte Ziele bringen je +25 💰 und +5 ⭐. Der Zähler am
  Ratgeber-Tab zeigt wartende Belohnungen. Verschwindet, sobald alle abgeholt sind.
- **Staatsformen wirken:** Jede Staatsform bringt jetzt einen kleinen dauerhaften Vor- und Nachteil, etwa
  Kaufmannsrepublik +15 % Handel (−10 % Truppen), Sultanat +2 Truppenlimit, Theokratie schnellere Bekehrung,
  Wahlmonarchie +0,5 Diplomatie bei mächtigerem Adel. Die Wirkung steht unter dem Kopf des Regierungsfensters.
- **Geschichten für die neuen Regionen (26 Events, 7 Missionen):** Osmanen gegen Karaman, Candar und Trapezunt,
  Uzun Hasan und die Weißen Hammel, Georgien und Schirwan, Qaitbay und der Gewürzhandel der Mamluken, Selims
  Feldzug, Portugiesen vor Tanger, Wattasiden und Saadier in Marokko, Venedig und Zypern, die Belagerung von Rhodos.
  Neue Missionen für Osmanen (Anatolien, Ostgrenze), Mamluken (Syrien, Gewürzweg, Dulkadir) und Marokko (Küste, Häfen).
- **Schnellere Monatsberechnung:** Die KI und die Wirtschaft rechnen pro Spielmonat rund 20–25 % schneller
  (wichtig für die Browser-Version). Das Spielgeschehen bleibt exakt gleich.
- **Reichsfenster (HRE) kompakt:** Kurfürsten in drei Spalten (Flagge → Stimme), Mitglieder, deine Stimmen,
  Autorität und Rückhalt als Kacheln. Beschlossene und spätere Reformen stehen je in einer Kachel (Details im
  Tooltip), nur die nächste Reform wird ausgeschrieben. Etwa 40 % kürzer.
- **Drei Speicherplätze:** „Speichern“ im Menü bietet drei Plätze, „Laden“ zeigt dazu den Autosave, jeweils mit
  Nation und Datum. Das Startmenü hat „Laden“, sobald ein Platz belegt ist. Der Autosave überschreibt keine
  manuellen Stände mehr.
- **Berater mit Stufen ⭐:** Berater starten auf Stufe 1 und lassen sich bis Stufe 3 fördern (Kosten: 1,5× bzw. 3×
  Ernennungskosten in ihrer Punkteart). Jede Stufe steigert ihre Vorteile um 50 %, Nachteile bleiben gleich. Gewöhnliche
  Berater gehen nach 20+ Dienstjahren irgendwann in den Ruhestand; ein Schüler übernimmt eine Stufe tiefer. Ein Klick
  auf „Fördern“ im Hof zeigt Stufe, Dienstzeit und die nächste Stufe. Die KI fördert gelegentlich.
- **Karte nach Süden und Osten erweitert (67 neue Provinzen):** Anatolien, Kaukasus, Levante, Ägypten und die
  ganze nordafrikanische Küste bis Marokko, dazu Kreta, Zypern und Rhodos. 15 neue Länder im Stand von 1444:
  Karaman, Candar, Dulkadir, Trapezunt, Aq Qoyunlu, Qara Qoyunlu (Täbris), Georgien, Schirwan, Tscherkessien,
  Mamluken, Hafsiden (Tunis), Tlemcen, Marokko, Zypern und die Johanniter auf Rhodos. Die Osmanen besitzen jetzt
  auch Westanatolien. Neue Märkte in Alexandria, Tunis und Täbris; Taurus, Kaukasus und Atlas auf der Karte.
- **Browser-Version (neu):** Jedes Release enthält jetzt `RiseOfEU-web.zip`, das Spiel läuft damit direkt im
  Browser, auch eingebettet in andere Seiten. Spielstände bleiben im Browser gespeichert.

## v0.9.1 – 2026-10-27
- **Weitere Fenster entschlackt:** Kartenmodi und Rangliste stehen in zwei Spalten (Details im Tooltip), offene
  Missionen zeigen nur ihre Bedingungen (Belohnung im Tooltip, die ersten fünf sichtbar), lange Diplomatiegruppen
  starten zugeklappt, Kurfürsten zeigen kurz „BOH → HAB“.
- **18 Ereignisse zu Großprojekten, Hoffesten und Heiraten:** Berühmte Baumeister und Steinfunde beschleunigen
  deine Baustelle, jedes fertige Großprojekt bringt ein eigenes Ereignis (Domweihe, Kadetten der Kriegsakademie,
  Hochbetrieb an der Börse ...). Nach einem Hoffest gibt es Duelle, Dichter und plaudernde Gesandte, und
  verschwägerte Höfe schicken Geschenke oder bitten um Hilfe.
- **Friedensfenster kompakt:** Kacheln für Kriegspunkte, Forderung und Integrationskosten. Die besetzten Provinzen
  stehen nach Besitzer sortiert als Kacheln im Raster (antippen = auswählen), die Aktionen in zwei Spalten.
- **Neues Startmenü:** Schwierigkeit als vier Knöpfe (Erklärung im Tooltip), Nationen im Raster. Antippen zeigt
  den Nationalgeist, gestartet wird mit „Los geht's“. Alles passt ohne Scrollen auf einen Bildschirm. Das Menü im
  Spiel ist ebenfalls kompakter.
- **Klügere Kriegserklärungen:** Die KI rechnet nur noch Verbündete ein, die wirklich mitkämpfen (früher zählten auch Freunde des Gegners), und zieht bei historischen Kriegsereignissen nur in aussichtsreiche Kriege. Die KI verliert nur noch etwa 4 % statt 13 % ihrer Angriffskriege; es gibt etwas weniger Kriege, Revolten und Bankrotte.
- **💡 Ratgeber (neu):** Ein neuer Reiter links zeigt mit einer Zahl, wie viel gerade zu tun ist: drohende
  Aufstände, Schulden, Koalitionen, erfüllte Missionen, lohnender Frieden, Technologie und Regierung, freie Händler,
  Gold für Gebäude, sich stauende Macht, freie Missionare und das Hoffest. Jeder Eintrag führt direkt dorthin.
- **Zeitalter-Ziele 🏆 (neu):** Jedes der vier Zeitalter (Renaissance, Entdeckungen, Reformation, Absolutismus) hat
  drei Ziele, etwa 10 Technologien, eine Kompanie auf Stufe 3, 90 % Glaubenseinheit oder alle Staatsreformen. Ein
  Ziel zählt nur in seinem Zeitalter und gibt dauerhaft einen Bonus. Zwei von drei bringen den Triumph des Zeitalters
  (z. B. Renaissancefürst: +0,5 Verwaltung/Monat). Der 🏆-Knopf im Technologie-Fenster zeigt Fortschritt und
  Belohnungen. Die KI verfolgt die Ziele ebenfalls.
- **Noch weniger Scrollen:** Armee-, Kriegs- und Reichsfenster zeigen ihre Werte als Kacheln, Befehle stehen im
  Raster. Das Armeefenster passt jetzt auf einen Bildschirm. Im Reichsfenster sind erledigte und spätere Reformen
  einzeilig (Details im Tooltip), nur die nächste Reform steht ausführlich da. Die Chronik zeigt die
  neuesten zehn Einträge mit Jahreszahl, ältere lassen sich aufklappen.

## v0.9.0 – 2026-10-27
- Die KI gibt überschüssiges Gold im Frieden für Missionare, Hoffeste (gegen Kriegsmüdigkeit) und Großprojekte aus, statt es zu horten.
- Technologiebaum noch kompakter: Jeder Reiter zeigt nur seine eigenen Nationaltechs. Erforschbare stehen oben,
  gesperrte unter dem Baum, sodass die nächsten drei Stufen ohne Scrollen sichtbar sind.
- **Kirchenpolitik wirkt auf den Glauben:** Toleranz senkt die Unruhe durch Andersgläubige um 75 % (die allgemeine
  Unruhe-Senkung halbiert sich dafür). Glaubenseifer lässt Missionare und die natürliche Bekehrung 50 % schneller
  arbeiten, macht Andersgläubige aber unruhiger. Neuer Berater: Hofprediger (schnellere Bekehrung, weniger Glaubensunruhe).
- **Kompaktere Menüs:** Weniger Scrollen. Provinz, Nation, fremde Länder und Waren zeigen ihre Werte jetzt als
  Kacheln im Raster (Details im Tooltip), Aktionen stehen in zwei Spalten. Diplomatie, Missionen, Meilensteine,
  Großprojekte, Verlauf, Rangliste (Top 10) und weitere Handelsmärkte lassen sich mit ▼/▶ ein- und ausklappen.
  Das Diplomatiefenster ist von gut sechs Bildschirmhöhen auf eine halbe geschrumpft.
- **Weniger Scrollen in Regierung und Technologie:** Die Regierung hat vier Reiter (💰 Haushalt, 🎓 Hof, 📜 Recht,
  👥 Stände); ein goldener Reiter zeigt, dass dort etwas zu tun ist. Der Technologiebaum zeigt nur die nächsten drei
  Stufen (Rest per Knopf), erforschte Nationaltechs verschwinden. Die Gesamtwirkung steckt jeweils hinter „📈 Gesamt“.
- **Reichsreformen 👑:** Das Heilige Römische Reich sammelt kaiserliche Autorität (mehr Mitglieder = schneller,
  Kriege zwischen Mitgliedern bremsen). Der Kaiser verabschiedet damit fünf Reformen nacheinander, vom Reichstag
  bis zum Ewigen Landfrieden, wenn mehr als die Hälfte der Kurfürsten hinter ihm steht. Alle Mitglieder bekommen
  Boni, der Kaiser zusätzlich eigene. Nach dem Ewigen Landfrieden dürfen Mitglieder einander nicht mehr angreifen.
  Alles im Reichsfenster (👑 Reich).
- **18 Ereignisse zu Reformation und Gegenreformation (1517–1620):** Nachricht aus Wittenberg, lutherische Prediger,
  Bauernkrieg, Bibelübersetzung, Klosterauflösung, Bildersturm, Jesuiten, Konzil von Trient, Augsburger
  Religionsfriede, Religionsgespräche, Union und Liga, dazu ein eigener Patriarch für orthodoxe und eine Medrese für
  sunnitische Länder. Viele Optionen holen abgefallene Provinzen zum Staatsglauben zurück.
- **Schwierigkeitsgrade:** Im Startmenü wählbar (Leicht, Normal, Schwer, Sehr schwer). Normal ist etwas leichter als bisher: +10 % Einkommen, +5 % Kampfkraft, −0,5 Unruhe für dich, und die KI greift dich seltener an. Leicht gibt mehr Boni und eine friedlichere KI, Schwer entspricht der alten Balance, Sehr schwer gibt der KI Einkommens-, Kampf- und Mannstärke-Boni und macht sie aggressiver. Alte Spielstände laden als Schwer.
- **Späte Wirtschaft gedämpft:** Einkommensboni (Admin-Tech, Einkommen) addieren sich jetzt zu Steuer-, Produktions- und Handelsboni, statt sie zu vervielfachen. Armeen werden mit jeder Militär-Tech 8 % teurer (Anwerben und Unterhalt). England hatte um 1600 vorher ~330 Gold/Monat bei 30 Ausgaben.
- Die KI nutzt Durchmarschrecht und garantiert kleine befreundete Nachbarn.

## v0.8.9 – 2026-10-26
- **45 neue Ereignisse zu den neuen Systemen:** Knappheit und Überangebot auf den Märkten, Monopole, Messen und
  Streit mit Handelspartnern, Silberadern, Weinjahrgänge, Heringszüge, Weberstreiks; Ereignisse zu Marktplätzen,
  Manufakturen, Kasernen, Festungen und Gerichtshöfen; Häfen (Piraten, Schiffbauer, Hafenbrand, Kaufleute wollen
  einen Hafen), Straßen (Wegelagerer, Postdienst, adlige Wegzölle, Schlammwege), Kredite (drängende Bankiers,
  drohender Staatsbankrott, Bürger lösen Schulden ab), Söldner (Meuterei, Plünderung, Landsknechte), erschöpfte
  Truppen und die Haushaltsregler (Feste, Steuerverweigerer, Akademien, verrostete Rüstungen).
- **20 Wirtschaftsmissionen:** Je zwei für jede spielbare Nation, z. B. Englands Tuchmanufakturen und Häfen,
  Böhmens Silber, Russlands Pelzhandel und Straßen, Brügges Messen.
- Ereignisse können jetzt Gebäudestufen schenken, Kredite erlassen, die Moral heben oder Söldner sofort
  bereitstellen.
- **Großprojekte 🏛️ (neu):** Sieben Bauwerke für die Hauptstadt im Nationsfenster: Kathedrale, Gesandtenhof, Arsenal,
  Universität, Börse, Kriegsakademie, Prunkpalast. Jedes braucht eine Technologiestufe, kostet viel Gold (mehr, je
  entwickelter dein Reich) und baut 3 bis 6 Jahre. Fertig gibt es dauerhafte Boni (z. B. Technologie −8 %,
  +3 Truppenlimit, +5 % Kampfkraft). Immer nur ein Großprojekt zugleich.
- **Hoffest 👑:** Für vier Monatseinnahmen (mindestens 50 Gold) +10 ⭐ Prestige und −2 Kriegsmüdigkeit, alle 5 Jahre.
  Damit hat Gold auch im reichen Spätspiel einen Nutzen.

## v0.8.8 – 2026-10-26
- **Glaube ⛪ (neu):** Jedes Land hat einen Staatsglauben (katholisch, orthodox, sunnitisch, ab 1517 protestantisch),
  jede Provinz den Glauben ihrer Bevölkerung. Provinzen mit anderem Glauben als ihr Herrscher haben +1 Unruhe und
  nehmen den Herrscherglauben langsam von selbst an. Mit einem ⛪ Missionar (Gold, 24 Monate, höchstens 2 zugleich)
  geht es schneller. Eroberungen bringen also Glaubensfragen mit.
- **Reformation:** Ab 1517 breitet sich der Protestantismus von Sachsen durch das Heilige Römische Reich aus. Länder,
  deren Bevölkerung mehrheitlich konvertiert ist, wechseln den Staatsglauben. Du kannst ab 40 % Anteil im
  Nationsfenster wechseln (20 ⭐ Prestige): +15 Beziehung zu Glaubensbrüdern, −15 zu den alten.
- Neuer Kartenmodus **Glaube** (gestreift = anderer Glaube als der Herrscher). Der diplomatische Kartenmodus zeigt
  jetzt auch Garantien, Ehen und Durchmarschrecht.
- **Wissensverbreitung:** Eine Technologie wird billiger, je mehr andere Nationen sie schon kennen (bis −30 %).
  Pioniere zahlen den vollen Preis, Nachzügler holen auf. Das Detailfenster zeigt den Rabatt.
- Die KI nutzt jetzt königliche Heiraten (mit befreundeten Nachbarn, höchstens 2) und stellt Generäle für ihre größte Armee ein.
- **Gebäude lohnen sich wieder:** Bauen kostet die Hälfte, höhere Stufen steigen flacher im Preis. Eine Werkstatt
  amortisiert sich jetzt in rund 35 statt 70 Jahren. Die KI baut entsprechend mehr.

## v0.8.7 – 2026-10-26
- **Durchmarschrecht 🚶 (neu):** Im Fenster eines anderen Landes für 10 🕊️ erbitten. Deine Armeen dürfen dann durch
  dessen Land ziehen, etwa um einen Feind dahinter zu erreichen. Freunde (Beziehung ab 0) sagen ja, Verbündete
  deines Kriegsgegners nein. Fällt die Beziehung unter −25 oder kommt es zum Krieg, endet das Recht, Truppen dort
  kehren heim.
- **Unabhängigkeit garantieren 🛡️ (neu):** Für 25 🕊️ (höchstens 3): Wer dem Schützling den Krieg erklärt, hat dich
  automatisch als Gegner, +15 Beziehung. Greifst du ihn selbst an, ist die Garantie gebrochen.
- Diplomatie-Liste zeigt 🚶 und 🛡️, „Kein Weg dorthin" erklärt jetzt das Durchmarschrecht.

## v0.8.6 – 2026-10-26
- **Separatfrieden 🏳️:** Bist du in einem Krieg nur Verbündeter, kannst du im Kriegsfenster aussteigen:
  Waffenstillstand mit allen Gegnern, besetzte Provinzen gehen zurück, der Kriegsführer ist verärgert.
- **Kampfkraft im Kriegsfenster:** Jeder Krieg zeigt die Stärke der Armeen beider Seiten (Regimenter × Kampfwert ×
  Moral), grün wenn du vorne liegst.
- Kriegsmüde Verbündete schließen Separatfrieden, erschöpfte KI beendet Kriege früher (deutlich weniger Aufstände).
- **Staatsreformen 🏛️ (neu):** Vier Reformstufen im Regierungs-Screen (Herrschaftsgrundlage ab 1444, Verwaltung ab
  1480, Heerwesen ab 1520, Staatsidee ab 1570) mit je drei Wahlmöglichkeiten, alle mit Vor- und Nachteilen. Kostet
  Verwaltungspunkte (100, 150, 200, 250), ein Wechsel ist nur alle 25 Jahre möglich. Die KI reformiert ebenfalls.
- **Moral in Technik und Regierung:** Exerzierreglement (+5 % max. Moral), Stehendes Heer als Technik und als Gesetz
  (je +10 %), Magazinsystem und Landesaufgebot beschleunigen die Moral-Erholung, Söldnerheere senken die max. Moral
  um 5 %. Neuer Berater Drillmeister, der Generalquartiermeister hilft jetzt auch bei der Erholung.

## v0.8.5 – 2026-10-26
- **Generäle ⭐ (neu, Militär-Macht):** Im Armeefenster für 40 ⚔️ einen General anwerben. Er hat 1 bis 3 Sterne
  (bessere Militärtechnik, bessere Offiziere), jeder Stern gibt +6 % Kampfkraft. Generäle können in Schlachten
  fallen, nach Niederlagen eher. Beim Vereinen bleibt der bessere General. Armeen mit General tragen auf der Karte
  einen Stern.
- Diplomatie-Liste: 👑 markiert Häuser, mit denen du verheiratet bist.

## v0.8.4 – 2026-10-26
- **Königliche Heirat 👑 (neu, Diplo):** Im Fenster einer anderen Nation für 40 🕊️, wenn die Beziehung mindestens
  +20 ist. Die Beziehung steigt um 25 und fällt danach nie unter +25. Ist der Partner klein (höchstens 4
  Provinzen) und du mindestens doppelt so stark, kann er beim nächsten Thronwechsel per Personalunion dein Vasall
  werden. Höchstens 3 Ehen je Haus. Ein Krieg gegen den Partner beendet die Ehe.
- **Warnung bei erschöpften Armeen:** Fällt die Moral einer deiner Armeen nach einer Schlacht unter 30 %, steht im
  Protokoll, wo sie steht und was hilft (Drill oder Rückzug).

## v0.8.3 – 2026-10-26
- **Neuer Kartenmodus "Bauten":** zeigt, wie gut jede Provinz ausgebaut ist (dunkel = nichts, gold = viel),
  Baustellen bläulich, fremde Provinzen dunkler.
- **Bauen-Reiter zeigt den Ertrag:** Jedes Gebäude nennt, wie viel Steuer und Produktion die nächste Stufe hier
  bringt ("≈ +0,4/Monat", inklusive der +1 Entwicklung, ohne Handel).
- **Meldung bei Kernland:** Wird eine eroberte Provinz zu Kernland (Zeit abgelaufen oder integriert), steht das
  im Protokoll.
- Festungs- und Hafen-Symbole auf der Karte erst bei starkem Zoom, damit die Küsten nicht zugepflastert sind.

## v0.8.2 – 2026-10-26
- **Diplo- und Militär-Macht haben neue Verwendungen** (bisher fast nur Technologie):
  - 🔥 **Drill** (Armeefenster, ⚔️): Moral der Armee sofort auf das Maximum, auf eigenem oder verbündetem Gebiet.
  - 👥 **Rekrutierung** (Nation-Fenster, 30 ⚔️): sofort bis zu 30 % der maximalen Mannschaften, danach 2 Jahre Pause.
  - 🤝 **Integrieren** (Provinzfenster, 25 🕊️): eine eroberte Provinz wird 2 Jahre schneller zu Kernland.
  - 😠 **Ruf verbessern** (Nation-Fenster, 30 🕊️): −5 aggressive Expansion.
- **Neue Übersicht "Macht einsetzen"** im Nation-Fenster: Kriegsmüdigkeit senken, Ruf, Rekrutierung und ein
  Hinweis, wo es die anderen Aktionen gibt (Entwickeln, Unterdrücken, Integrieren, Drill, Diplomatie).
- Die KI nutzt überschüssige Macht ebenfalls dafür (Tech hat Vorrang).

## v0.8.1 – 2026-10-26
- **Straßennetz auf der Karte:** Nachbarprovinzen mit Straßen sind durch einen Weg verbunden, je höher die Stufe,
  desto breiter. Festungen 🏰 und Häfen ⚓ stehen beim Hineinzoomen neben dem Provinznamen.
- **Karten-Tooltip:** Zeigt jetzt auch Entwicklung und alle Gebäude mit Stufe.
- **Straßen beschleunigen Märsche:** Zwischen zwei eigenen Provinzen mit Straßen schafft eine Armee pro Stufe mit
  25 % Chance einen zweiten Schritt im selben Monat.
- **Straßen-Balance:** Straßen kosten 55 statt 35 Gold und geben keine Entwicklung mehr. Die KI hatte über billige
  Straßen massenhaft Entwicklung gekauft, das führte zu größeren Armeen, längeren Kriegen und fast doppelt so vielen
  Aufständen. Die KI baut Straßen außerdem nicht mehr in frisch eroberten Provinzen, dort braucht sie Gerichtshöfe.
- Neues, klareres Straßen-Symbol 🛤.

## v0.8.0 – 2026-10-26
- **Armee-Moral (neu):** Jede Armee hat Moral bis zu einem Maximum (100 %, Boni können es erhöhen). Sie steigt jeden
  Monat, im eigenen und verbündeten Land schneller, mit Straßen noch schneller, im Feindesland langsam. Eine
  gewonnene Schlacht kostet 15 %, eine verlorene 50 %. Bei 0 % kämpft eine Armee nur noch mit 40 % Kraft. Neue
  Truppen starten bei 60 %. Ein farbiger Balken unter jeder Armee auf der Karte zeigt die Moral (grün, gelb, rot),
  das Armeefenster nennt Wert und Erholung. Die KI zieht erschöpfte Armeen zur Erholung zurück.
- **Straßen 🛤 (neu, Infrastruktur):** Bis Stufe 3, je Stufe 25 % schnellere Moral-Erholung in der Provinz, +10 %
  Handelsmacht, +5 % Produktion.
- **Wachstum sichtbar:** Wächst eine deiner Provinzen (Entwickeln, fertiges Gebäude), schwebt "+1 🏘️" über ihr auf
  und ihr Rand leuchtet kurz. Verluste erscheinen rot.
- **Haushalt 💰 (neu, wie in EU5):** Vier Schieberegler ganz oben im Regierungs-Screen (auch per Knopf aus der
  Wirtschaftsübersicht): Steuerdruck, Hofhaltung, Militärbudget und Forschung, je 5 Stufen, die Mitte ist neutral.
  Mehr Steuern bringen Gold, aber Unruhe und verärgerte Bürger. Ein prächtiger Hof kostet Gold, bringt aber Ansehen
  und einen zufriedenen Adel. Das Militärbudget hebt Kampfkraft und Moral-Erholung, kostet aber Unterhalt. Forschung
  kostet Gold und verbilligt Technologien. Die KI spart, wenn sie knapp bei Kasse ist.
- **Weniger Friedensangebote:** Lehnst du ein Angebot ab, fragt der Gegner frühestens nach 2 Jahren wieder, außer
  der Krieg hat sich deutlich zu seinen Gunsten gedreht (+15 Kriegspunkte).
- **Neue Pixel-Art-Oberfläche:** Alle blauen Menüs sind ersetzt durch eigene Panels im Stil der Icons: Eichenrahmen
  mit Messing-Eckbeschlägen und Nieten, Holzknöpfe mit 4 Zuständen, Titelleiste, Karten für Berater, Stände und
  Techs (grün = erforscht/treu, gold = verfügbar/national, rot = zornig), Tooltips, Balken, Scrollbalken und Slider.
  Generator `tools/art/ui_kit.py` (Varianten `eisen`, `holz`, `krone`), Theme in `scripts/ui/ui_theme.gd`.
- **Buffs und Nerfs auf einen Blick:** Vorteile grün mit Pfeil nach oben, Nachteile rot mit Pfeil nach unten, nach
  Bedeutung statt Vorzeichen (−10 % Baukosten ist grün, +AE ist rot). Gilt für Techs, Regierung, Nationalgeist und
  jetzt auch für Event-Optionen.
- **Neu: "Alle Boni und Mali"** (Nation-Panel): jeder Modifikator mit Gesamtwert, gruppiert nach Wirtschaft, Militär,
  Staat und Stände, und woher er kommt (Nationalgeist, Technologie, Regierung, Gebäude, Güter, Rang, Pakte).
- Startmenü zeigt Nationalgeister als farbige Boni.

## v0.7.4 – 2026-10-26
- **Neuer Name: Rise of EU.** Spiel, Fenster, App und Downloads heißen jetzt so (`RiseOfEU.apk`, `RiseOfEU.exe`),
  das Repo heißt `EyaLinus/rise-of-eu`. Die Android-Paket-ID bleibt gleich, damit das Update die alte App ersetzt
  und Spielstände erhalten bleiben. Unter Windows werden Spielstand und Einstellungen einmalig aus dem alten
  Ordner übernommen.
- **Regierungs-Events (Tech-Thread, PR #17):** 20 neue Events, die an Gesetze, Techs und Stände anknüpfen.

## v0.7.3 – 2026-10-25
- **Provinzfenster in Reitern:** Provinz (Werte mit Erklärungen), Bauen (Gebäude) und Militär (Rekrutieren, Söldner,
  Armeen). Viel weniger Scrollen auf dem Handy.
- **Neue Tipps** beim ersten Mal: Gebäude und Autobau, keine Mannschaften (Söldner), Handel und Handelsabkommen.
  Der Schulden-Tipp nennt jetzt Kredite.
- **4 neue Meilensteine:** Seefahrernation (5 Hafenstufen), Handelsnetz (2 Abkommen), Handelsimperium (15 Gold
  Handel/Monat), Baumeister des Reiches (60 Gebäudestufen, −10 % Baukosten).
- Meldungen unten stehen immer über der Karte und verdecken das Seitenpanel nicht mehr. "Markt beruhigt" erscheint nur
  noch, wenn du das Gut selbst herstellst.

## v0.7.2 – 2026-10-25
- **Handelsabkommen (neu):** Im Länderfenster für 30 🕊️ abschließen. Beide Reiche erhalten +6 % Handelseinnahmen,
  höchstens 3 Abkommen. Die KI nimmt an ab Beziehung 25 oder als Verbündeter, Krieg beendet das Abkommen.
- **Söldner (neu):** Im Provinzfenster 3 Regimenter sofort und ohne Mannschaften, für das doppelte Gold, einmal pro
  Jahr. Die KI wirbt Söldner an, wenn ihr im Krieg die Mannschaften ausgehen.
- **Wirtschafts-Panel** in drei Reiter geteilt (Kasse, Handel, Güter), deutlich weniger Scrollen.
- **Hinweis-Punkt** am Wirtschafts-Tab: Kasse im Minus, freier Händler, Kredit tilgbar oder genug Gold für ein Gebäude.
  Langes Drücken auf den Tab zeigt den Grund.
- **Flüssiger auf dem Handy:** Die höchste Geschwindigkeit rechnet nur so viele Monate pro Bild, wie das Gerät schafft,
  statt zu ruckeln. Die KI sucht Bauprojekte nur noch, wenn sie sich überhaupt eins leisten kann.

## v0.7.1 – 2026-10-25
- **Touch-Bedienung:** In allen Listen und Fenstern kann man jetzt überall scrollen, auch wenn der Finger auf einem
  Button startet (ab 14 px Bewegung wird gescrollt statt geklickt). Regler bleiben normal ziehbar.
- **Tooltips auf dem Handy:** Lange auf einen Button oder Wert drücken zeigt die Erklärung. Die Kopfleiste zeigt live
  Einnahmen-Aufschlüsselung, Punkte pro Monat, Mannschafts-Maximum und Koalitionsgrenze.
- **Autobau:** Im Wirtschafts-Panel einschaltbar. Baut automatisch das lohnendste Gebäude, solange die Kasse danach
  nicht unter die eingestellte Mindestkasse fällt (in 25er- und 100er-Schritten).
- **Hafen ⚓:** Neues Gebäude für 86 Küstenprovinzen (bis Stufe 3): +3 Handelsmacht, +25 % Handelsmacht, +10 %
  Produktion der Provinz und +2 % Handelseinnahmen im ganzen Reich je Stufe.
- **Kredite (neu):** Sofort ein Jahreseinkommen leihen (mind. 50), 5 % Zinsen plus 1 % für jeden weiteren Kredit,
  höchstens 5. Tilgen jederzeit. Die KI nutzt Kredite im Krieg.
- **Marktschocks (neu):** Ab und zu wird ein Gut für 3–6 Jahre knapp (Preis ×1,4) oder im Überfluss (×0,7).
  Im Wirtschafts-Panel mit ⚠️ markiert.
- **Lesbarkeit:** Größere Provinz- und Ländernamen auf dem Handy, kräftigere Umrandung, Meldungen unten mit
  dunklem Hintergrund.
- **Tech- und Regierungs-Thread (PR #14):** Technologiebaum besser lesbar (Effekte in jeder Zelle, erledigte Reihen
  eingeklappt, Tooltips), Investitionsregler für Handelskompanien (Stufe 1–5) und Stände (Adel, Klerus, Bürger)
  mit Zufriedenheit, Zugeständnissen und Krisen-Events im Regierungsbildschirm.

## v0.7.0 – 2026-10-25
- **Wirtschaft:** Jede Provinz stellt ein Gut her (12 Güter, z. B. Getreide, Wein, Tuch, Eisen, Silber). Die Preise
  ändern sich jedes Jahr mit Angebot und Nachfrage. Wer am meisten von einem Gut herstellt (mind. 20 % der Welt),
  bekommt dessen Bonus. Einkommen = Steuern + Güter + Handel; das neue Panel 💰 Wirtschaft zeigt alles.
- **Handel:** 13 Märkte (London, Paris, Flandern, Hamburg, Venedig, Konstantinopel, …). Deine Handelsmacht im
  Einzugsgebiet bestimmt deinen Anteil. Händler (1–5) steigern sie, automatisch oder per Hand.
- **Gebäude (Ausbau):** Marktplatz, Werkstatt, Manufaktur, Gutshof, Kaserne, Festung, Gerichtshof, mit Stufen.
  Gold geht jetzt in Gebäude statt in "Bauen". Jede fertige Stufe bringt +1 Entwicklung.
- **Entwicklung wirkt:** mehr Steuern, Güter, Handelsmacht, Mannschaften und Bauplätze je Stufe.
- **Technologie und Regierung (eigener Thread):** Technologiebaum mit 81 Techs in 9 Zweigen und 30 Spezial-Techs
  für die Großmächte. Regierungsbildschirm mit Beratern, Handelskompanien und Gesetzen, deren Optionen gleichzeitig
  Vor- und Nachteile bringen.
- **Armeeführung:** Pro Armee und als Standard für alle wählbar: ⚔️ Angriff, 🛡️ Verteidigen (nur eigenes und
  verbündetes Land) oder ✋ Manuell. Schnellbefehle Belagern, Angreifen, Befreien und Zur Hauptstadt.
  Armeeliste im Kriege-Panel. Eigene Armee gewählt und Feindarmee antippen bedeutet Angriff. "Alle meine Armeen
  hierher" im Provinzpanel.
- **Kartenmodi:** Auswahl-Panel statt Durchklicken, neu sind Güter, Handel und Krieg. Ländernamen stehen in der
  Mitte des Reichs und wachsen mit seiner Größe.
- **Progression:** Rang Herzogtum, Königreich (150 Entwicklung) und Imperium (400 Entwicklung) mit Boni.
  13 Meilensteine mit Belohnungen (Missionen-Panel).
- **Grafik (Art-Thread):** Pixel-Art statt Emojis, Flaggen im Text, ein Bild zu jedem Event, Hover-Infos auf der
  Karte.
- Tests und CI sind schneller: keine 200-Jahre-Läufe mehr in der CI (UI-Rauchtest 25 Jahre).
- Balance (2 × 16 Partien): Ø 17–18 Nationen ausgelöscht, Großmächte überleben zu 97–98 %, weniger Bankrotte.

## v0.6.1 – 2026-10-25
- **Content (PR #9):** Osmanen, Polen und Burgund haben jetzt je 10 Missionen und 11–12 eigene Events, also so viel
  wie die Großmächte. Polen erhält zusätzlich +1 Diplomatie/Monat, Burgund +10 % Einkommen.
- Balance (2 × 32 Partien): Ø 20 Nationen ausgelöscht, Großmächte überleben zu 97 %, Böhmen zu 81 %,
  weniger Bankrott-Monate.

## v0.6.0 – 2026-10-25
- **Neue spielbare Nationen:** Osmanen, Polen und Burgund (im Startmenü unter "Weitere Nationen"). Sie haben
  noch weniger Missionen und Events als die 7 Großmächte; das wird nachgezogen. Neues Daten-Flag `major` trennt
  die Großmacht-Regeln von "spielbar", die KI-Balance bleibt dadurch unverändert.
- **Karte neu gemalt:** Gelände (Meerestiefe, Küstenlinien, Schummerung, Gebirge), klarere Grenzen zwischen
  Nationen, neue Armee-Marker in Nationsfarbe mit Regimentszahl und Marschpfeil, kompakt beim Herauszoomen.
- **Entwicklung ohne harte Grenze bei 30:** Ab 25 steigen die Kosten für Entwickeln und Bauen um 8 % je Stufe,
  Obergrenze 99.
- **Mobile Bedienung:** Langes Drücken zeigt Provinz-Infos, Doppeltipp zoomt, Wischen mit Schwung, größere
  Touch-Flächen (Buttons, Tabs, Armeen), "◀ Zurück" in Panels (auch per Android-Zurück-Taste). Nach einem
  Marschbefehl ist die Armee abgewählt, damit kein Tipp versehentlich umleitet.
- **Content (PR #5, #7, #8):** Italien und Skandinavien, Britische Inseln, Iberien, Osteuropa, Balkan, deutsche
  Kleinstaaten und späte Events. Jetzt 258 Events und 122 Missionen, jede der 50 Nationen hat eigene Events.
- Balance (2 × 32 Partien): Ø 19,6–20,6 Nationen ausgelöscht, Großmächte überleben zu 96–97 %, Osmanen,
  Polen und Burgund zu 97–100 %.

## v0.5.2 – 2026-10-25
- **Content (PR #4):** Missionen für Osmanen, Polen und Burgund, Reichsevents für alle HRE-Mitglieder und den Kaiser.
- Balance: Habsburg erbt Böhmen seltener (Böhmen überlebt jetzt in ~70–90 % der KI-Partien).
- Bugfix: Rundungsrest bei der AE-Abnahme verfälschte Spielstände minimal.
- Qualität: neuer UI-Rauchtest (`tools/ui_smoke.gd`) spielt jede Großmacht 200 Jahre und öffnet dabei alle Panels
  und Popups; läuft in der CI. Ergebnis: 0 Skriptfehler.

## v0.5.1 – 2026-10-25
- **Sound:** kurze, prozedural erzeugte Effekte (Klick, Event, Krieg, Schlacht, Frieden, Erfolg), im Menü abschaltbar.
  Erzeugt von `tools/gen_sfx.py`, keine fremden Assets.
- **Frieden:** Knopf "✨ Beste Auswahl" wählt die wertvollsten Provinzen für deine Kriegspunkte.
- **Content (PR #3):** Ideen, Boni und Herrscher für alle 43 Kleinstaaten, historische Kleinstaaten-Events
  (z. B. Osmanen gegen Byzanz, Union von Lublin) und Events zu Unruhe, Kriegsmüdigkeit, Vasallen und Kaiserwahl.
- Neue Event-Bedingungen `hre` und `emperor`.
- Balance (2 × 32 Partien): Ø 19–20 Nationen ausgelöscht, Großmächte überleben zu 97 %.

## v0.5.0 – 2026-10-25
- **Kaiserwahl im HRE:** 7 Kurfürsten (Böhmen, Kurpfalz, Sachsen, Brandenburg, Köln, Bayern, Österreich) wählen,
  wenn der Herrscher des Kaisers stirbt. Stimmen folgen Beziehungen, Bündnissen, Prestige und Größe; der Kaiser
  erhält +1 🕊️/Monat. Neues Panel "👑 Reich" (Diplomatie) zeigt, wie jeder Kurfürst gerade stimmen würde.
- **Content (PR #2 aus dem Content-Thread):** 152 Events (Ketten für alle 7 Großmächte, allgemeine und
  Kleinstaaten-Events), 9–10 Missionen je Großmacht. Die böhmische Erbfolge an Habsburg ist seltener geworden
  (Böhmen überlebt jetzt in ~75–80 % der Partien statt ~50 %).
- **Spielstatistik:** Verlaufsdiagramm (Entwicklung und Rang) im Nation-Panel und am Spielende, dazu eine Bilanz
  (Schlachten, Kriege, Missionen, bester Rang).
- **Einsteiger-Tipps:** kurze, einmalige Hinweise genau dann, wenn sie relevant werden (Krieg, Besetzung, Unruhe,
  AE, Technologie, Mission, Schulden). Im Menü abschaltbar.
- Neue Event-Bedingungen: `we_min`, `is_vassal`, `has_vassal`, `unrest_min`.
- Bugfix: Der Kaiser wurde nicht im Spielstand gespeichert.
- Balance (32 Partien): Ø 21 Nationen ausgelöscht, größte Nation Ø 15 %, Großmächte überleben zu 96 %.

## v0.4.0 – 2026-10-24
- **Kriegsmüdigkeit:** steigt im Krieg und mit jeder verlorenen Schlacht, sinkt im Frieden. Erschöpfte KI-Gegner
  nehmen Frieden leichter an, erschöpfte KI erklärt keine neuen Kriege. "Volk beruhigen" senkt sie (🕊️).
- **Unruhe light:** Frisch eroberte, nicht integrierte Provinzen sind unruhig, Kriegsmüdigkeit verstärkt das.
  Ab 5 droht ein Aufstand: Die Provinz fällt an ihren früheren Besitzer zurück (wenn er angrenzt) oder wird
  geplündert. Gegenmittel: Garnison, "Unruhe unterdrücken" (⚔️), Zeit. Neuer Kartenmodus "Unruhe".
- **Vasallen sagen sich los,** wenn sie stark werden oder ihren Lehnsherrn hassen.
- **Komfort:** Hinweis-Punkte an den Tabs (Technologie leistbar, Aufstand droht, Mission erfüllt, Annexion
  möglich, Frieden mit Gewinn möglich), Rangliste der Mächte, Tooltips an der Ressourcenleiste,
  Tastenkürzel am PC (Leertaste, 1–5, Esc).
- Content-Leitfaden `docs/CONTENT_GUIDE.md`, neuer Event-Effekt `we`.
- Balance (2 × 32 Partien): Ø 23–24 Nationen ausgelöscht, größte Nation Ø 16 %, Großmächte überleben zu 92–93 %,
  Ø 68–70 Kriege, ~30 Aufstände und ~6 Unabhängigkeitserklärungen pro Partie.

## v0.3.0 – 2026-10-24
- **Vasallen:** Neue Friedensoption "⛓️ Vasallisieren" gegen den gegnerischen Kriegsführer (kostet 60 % des Preises
  seines gesamten Landes, halbe AE, keine Admin-Kosten). Vasallen zahlen 20 % ihres Einkommens als Tribut,
  kämpfen in deinen Kriegen, werden von dir verteidigt und dürfen weder Krieg erklären noch Bündnisse schließen.
- **Diplomatische Annexion** nach 15 Jahren: kostet 12 🕊️ und 5 📜 pro Entwicklung und etwas AE.
- KI vasallisiert besiegte Kleinstaaten (≤ 2 Provinzen) statt sie aufzuteilen und annektiert nur gelegentlich.
- **25 neue Events:** jetzt 10 pro Großmacht, darunter Vasallen-Events (Rjasan, Nowgorod, Navarra, Irland, Bayern)
  und Ketten (Ludwig XI. → Erbe Burgunds, Rudolf II. → Majestätsbrief). Neuer Event-Effekt `vassal`.
- **Pixel-Art:** Icons, Armee-Marker und Flaggen für alle 50 Nationen (Emoji bleibt Fallback).
- Kriegserklärungs-Dialog zeigt alle Verteidiger (Verbündete, Lehnsherr, Kaiser, Schutzmacht) und deren Stärke.
- Nationenlisten zeigen Flaggen; lange Buttontexte werden gekürzt statt das Panel zu sprengen.
- Balance (2 × 32 Partien): Ø 24–25 Nationen ausgelöscht, größte Nation Ø 16 %, Großmächte überleben zu 91–95 %,
  Ø 62–64 Kriege (weniger als vorher, weil Vasallen keine Kriege erklären), ~25 Vasallisierungen, ~20 Annexionen.

## v0.2.0 – 2026-10-24
- Gleichgewicht der Mächte: Greift jemand einen Kleinstaat (≤ 3 Provinzen) an, springt der stärkste nicht befreundete
  Nachbar als Schutzmacht ein. Ausgelöschte Nationen bis 1644 sinken von Ø 29 auf Ø 23 (historisch ~20).
- Balance Runde 4 (64 Partien): Ø 85 Kriege, größte Nation Ø 16 % der Entwicklung, Großmächte überleben zu 94 %.
- UI-Größe einstellbar (85–140 %, Android startet bei 120 %), auch im Startmenü.
- Herrschernamen mit Ordnungszahl für die 7 Großmächte.
- Icon-Registry: Pixel-Art-PNGs ersetzen Emojis automatisch (`assets/art/icons/`).
- `tools/sim.gd --bot TAG`: aggressiver Stand-in-Spieler zum Testen von AE/Koalitionen.
- CI bricht überholte Läufe ab.

## v0.1.0 – 2026-10-24
- Erste spielbare Version: 7 Großmächte, 43 KI-Nationen, 161 Provinzen, 1444–1644.
- Gold + Admin/Dip/Mil, Technologie, Entwickeln/Bauen, Rekrutieren, Bündnisse, Ansprüche.
- Krieg: Armeen, Schlachten, Belagerungen, Kriegspunkte, Friedensverhandlungen, Kriegs-Timeout nach 12 Jahren.
- Aggressive Expansion mit Koalitionen; Heiliges Römisches Reich mit Kaiser als Verteidiger.
- 42 nationale und 12 allgemeine Events mit je 3 Optionen, 42 Missionen.
- Touch-taugliche UI mit Emoji-Platzhaltern, Autosave.
- Kartenmodi (politisch, diplomatisch, Entwicklung), Popups bei Kriegserklärung/Ruf zu den Waffen/Koalition,
  Schalter "alle Armeen KI/manuell".
- Headless-Balance: 3 Runden mit insgesamt ~300 KI-Partien à 200 Jahre. Endstand (16 Partien): Ø 29 von 50 Nationen
  ausgelöscht (meist Kleinstaaten, historisch ~20), größte Nation Ø 16 % der Gesamtentwicklung (max. 22 %),
  Großmächte überleben zu 94 % (Böhmen wird oft historisch von Österreich geerbt), Ø 96 Kriege, 13 Koalitionskriege,
  8 % der Kriege enden per Timeout. Bericht: `tools/balance_report.md`.
- Strukturelle Balance-Fixes: Eroberung kostet Admin, KI plant nur bezahlbare Armeen, Hauptstädte kosten doppelte
  Kriegspunkte/AE, Provinzen gehen nur an angrenzende Sieger, HRE-Kaiser verteidigt Reichsmitglieder,
  KI annektiert keine Großmacht-Hauptstadt.
