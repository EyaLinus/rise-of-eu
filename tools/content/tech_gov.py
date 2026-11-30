#!/usr/bin/env python3
"""Generates data/techs.json and data/government.json (tech tree + government screen content).

Run from the repo root: python3 tools/content/tech_gov.py
Modifier keys are the shared Game.mod() keys (see scripts/core/tech.gd for the label table).
"""
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

# Every branch has 10 techs; the n-th tech of a branch becomes available around BRANCH_YEARS[n].
# The last tier (1638, open from 1618) keeps research going until the game ends in 1644.
BRANCH_YEARS = [1444, 1462, 1484, 1506, 1528, 1550, 1572, 1594, 1616, 1638]

# category -> [(branch_id, branch_name, [(id, name, effects), ...10])]
TREE = {
    "adm": [
        ("staat", "Staat & Recht", [
            ("adm_kanzlei", "Königliche Kanzlei", {"income": 0.03}),
            ("adm_landvoegte", "Landvögte", {"unrest": -0.25, "tax": 0.02}),
            ("adm_kataster", "Grundbücher & Kataster", {"tax": 0.05}),
            ("adm_gerichte", "Oberste Gerichtshöfe", {"unrest": -0.25, "coring": -0.1}),
            ("adm_beamte", "Berufsbeamtentum", {"income": 0.04}),
            ("adm_intendanten", "Intendanten", {"coring": -0.15}),
            ("adm_kameral", "Kameralistik", {"tax": 0.08}),
            ("adm_policey", "Policey-Ordnungen", {"unrest": -0.5}),
            ("adm_absolut", "Absolute Verwaltung", {"adm": 1}),
            ("adm_kabinett", "Kabinettsregierung", {"income": 0.03, "unrest": -0.25}),
        ]),
        ("wirtschaft", "Gewerbe & Bau", [
            ("adm_zuenfte", "Zunftordnungen", {"production": 0.05}),
            ("adm_muehlen", "Wassermühlen", {"build_cost": -0.05}),
            ("adm_saigerhuetten", "Saigerhütten", {"production": 0.05}),
            ("adm_baukunst", "Renaissance-Baukunst", {"build_cost": -0.1}),
            ("adm_verlag", "Verlagssystem", {"production": 0.08}),
            ("adm_kanaele", "Kanal- und Schleusenbau", {"develop_cost": -0.1}),
            ("adm_manufaktur", "Manufakturen", {"production": 0.1}),
            ("adm_polder", "Trockenlegung & Polder", {"develop_cost": -0.1}),
            ("adm_merkantil", "Merkantile Wirtschaftslehre", {"production": 0.08, "trade": 0.05}),
            ("adm_colbert", "Colbertismus", {"production": 0.08, "build_cost": -0.05}),
        ]),
        ("wissen", "Wissen & Glaube", [
            ("adm_universitaet", "Universitäten", {"tech_cost": -0.03}),
            ("adm_buchdruck", "Buchdruck", {"tech_cost": -0.05}),
            ("adm_humanismus", "Humanismus", {"prestige": 0.5, "tech_cost": -0.02}),
            ("adm_kirchenreform", "Kirchenreform", {"unrest": -0.25, "prestige": 0.25}),
            ("adm_akademien", "Gelehrte Akademien", {"tech_cost": -0.05}),
            ("adm_vermessung", "Landesvermessung", {"develop_cost": -0.05, "coring": -0.05}),
            ("adm_naturphil", "Naturphilosophie", {"tech_cost": -0.05}),
            ("adm_wissenschaft", "Wissenschaftliche Revolution", {"tech_cost": -0.04, "income": 0.02}),
            ("adm_aufklaerung", "Frühe Aufklärung", {"adm": 1, "unrest": -0.25}),
            ("adm_akademie", "Akademie der Wissenschaften", {"tech_cost": -0.03, "prestige": 0.5}),
        ]),
    ],
    "dip": [
        ("hof", "Hof & Gesandte", [
            ("dip_gesandte", "Ständige Gesandtschaften", {"ae_decay": 0.05}),
            ("dip_heraldik", "Heraldik & Turniere", {"prestige": 0.5}),
            ("dip_vertraege", "Vertragsrecht", {"ae_gen": -0.05}),
            ("dip_zeremoniell", "Hofzeremoniell", {"prestige": 0.5}),
            ("dip_kabinett", "Geheime Kabinette", {"ae_gen": -0.1}),
            ("dip_heiratspolitik", "Heiratspolitik", {"ae_decay": 0.1}),
            ("dip_kongresse", "Friedenskongresse", {"ae_gen": -0.05, "ae_decay": 0.05}),
            ("dip_dienst", "Diplomatischer Dienst", {"dip": 1}),
            ("dip_gleichgewicht", "Gleichgewicht der Mächte", {"ae_decay": 0.15}),
            ("dip_westfalen", "Westfälisches System", {"ae_decay": 0.1, "ae_gen": -0.05}),
        ]),
        ("handel", "Handel & Geld", [
            ("dip_messen", "Handelsmessen", {"trade": 0.05}),
            ("dip_wechsel", "Wechselbriefe", {"income": 0.02, "trade": 0.03}),
            ("dip_gilden", "Kaufmannsgilden", {"trade": 0.05}),
            ("dip_karavellen", "Karavellen", {"trade": 0.05}),
            ("dip_boersen", "Börsen", {"trade": 0.08}),
            ("dip_girobanken", "Girobanken", {"income": 0.04}),
            ("dip_aktien", "Aktiengesellschaften", {"trade": 0.05, "company_slots": 1}),
            ("dip_fernhandel", "Fernhandelsrouten", {"trade": 0.1}),
            ("dip_handelsbilanz", "Handelsbilanzlehre", {"trade": 0.08, "income": 0.02}),
            ("dip_ostindien", "Ostindische Kompanien", {"trade": 0.1}),
        ]),
        ("recht", "Integration & Herrschaft", [
            ("dip_lehnsrecht", "Lehnsrecht", {"coring": -0.05}),
            ("dip_staende", "Ständeversammlungen", {"unrest": -0.25, "tax": 0.02}),
            ("dip_privilegien", "Städtische Privilegien", {"tax": 0.03, "production": 0.03}),
            ("dip_personalunion", "Verwaltung von Personalunionen", {"coring": -0.1}),
            ("dip_statthalter", "Statthalterschaften", {"coring": -0.15}),
            ("dip_religionsfrieden", "Religionsfrieden", {"unrest": -0.25, "ae_decay": 0.05}),
            ("dip_kammergericht", "Reichskammergericht", {"ae_gen": -0.05, "coring": -0.05}),
            ("dip_flugschriften", "Flugschriften & Propaganda", {"unrest": -0.25, "prestige": 0.5}),
            ("dip_staatsraison", "Staatsräson", {"coring": -0.15, "advisor_slots": 1}),
            ("dip_souveraenitaet", "Souveränität", {"coring": -0.1, "unrest": -0.25}),
        ]),
    ],
    "mil": [
        ("taktik", "Taktik", [
            ("mil_pikenhaufen", "Pikenhaufen", {"combat": 0.03}),
            ("mil_ordonnanz", "Ordonnanzkompanien", {"combat": 0.03, "command": 0.1}),
            ("mil_arkebusiere", "Arkebusiere", {"combat": 0.04}),
            ("mil_gevierthaufen", "Gevierthaufen", {"combat": 0.04}),
            ("mil_pistoliere", "Reiterpistoliere", {"combat": 0.04}),
            ("mil_exerzieren", "Exerzierreglement", {"combat": 0.05, "army_power": 0.05}),
            ("mil_salven", "Salvenfeuer", {"combat": 0.05}),
            ("mil_brigade", "Schwedische Brigade", {"combat": 0.05, "command": 0.1}),
            ("mil_lineartaktik", "Lineartaktik", {"combat": 0.06}),
            ("mil_bajonett", "Bajonett", {"combat": 0.05}),
        ]),
        ("belagerung", "Artillerie & Festungen", [
            ("mil_bombarden", "Bombarden", {"siege": 0.05}),
            ("mil_feldgeschuetze", "Feldgeschütze", {"siege": 0.05, "combat": 0.01}),
            ("mil_bastionen", "Bastionen", {"siege": 0.05, "combat": 0.01}),
            ("mil_minen", "Minengänge", {"siege": 0.1}),
            ("mil_trace_italienne", "Trace italienne", {"siege": 0.05, "combat": 0.02}),
            ("mil_bronzeguss", "Bronzeguss", {"siege": 0.1}),
            ("mil_moerser", "Mörser", {"siege": 0.1}),
            ("mil_ingenieure", "Ingenieurskorps", {"siege": 0.1}),
            ("mil_sternfestungen", "Sternfestungen", {"siege": 0.1, "combat": 0.02}),
            ("mil_vauban", "Vauban-Festungsbau", {"siege": 0.1}),
        ]),
        ("heerwesen", "Heerwesen", [
            ("mil_lehnsaufgebot", "Lehnsaufgebot", {"manpower": 0.05}),
            ("mil_soldwesen", "Soldwesen", {"force_limit": 1}),
            ("mil_landsknechte", "Landsknechte", {"manpower": 0.1}),
            ("mil_magazine", "Magazinsystem", {"maintenance": -0.05, "army_power_regen": 0.25}),
            ("mil_musterrollen", "Musterungsrollen", {"force_limit": 2}),
            ("mil_kriegskanzlei", "Kriegskanzlei", {"maintenance": -0.05}),
            ("mil_garnisonen", "Stehende Garnisonen", {"unrest": -0.25, "force_limit": 1}),
            ("mil_kasernen", "Kasernen", {"manpower": 0.1, "force_limit": 2}),
            ("mil_stehendes_heer", "Stehendes Heer", {"mil": 1, "army_power": 0.1}),
            ("mil_kommissariat", "Generalstab", {"maintenance": -0.05, "force_limit": 2, "general_start": 1, "command": 0.1}),
        ]),
    ],
}

# National special techs for every playable nation: (id, cat, name, year, requires, effects, text)
SPECIAL = {
    "FRA": [
        ("fra_ordonnance", "mil", "Compagnies d'ordonnance", 1445, "mil_pikenhaufen", {"combat": 0.05, "manpower": 0.1},
         "Karl VII. schafft das erste stehende Heer Europas."),
        ("fra_bourges", "adm", "Pragmatische Sanktion von Bourges", 1450, "adm_kanzlei", {"income": 0.05, "prestige": -0.25},
         "Die gallikanische Kirche zahlt an die Krone statt nach Rom, der Papst ist verstimmt."),
        ("fra_intendants", "adm", "Intendants de justice", 1590, "adm_intendanten", {"coring": -0.2, "adm": 1, "unrest": 0.5},
         "Königliche Kommissare regieren die Provinzen, der Adel murrt."),
    ],
    "ENG": [
        ("eng_longbow", "mil", "Yeomen-Langbogner", 1444, "mil_pikenhaufen", {"combat": 0.06, "manpower": -0.05},
         "Jeder freie Mann übt sonntags am Bogen, aber gute Schützen sind rar."),
        ("eng_adventurers", "dip", "Charta der Merchant Adventurers", 1490, "dip_gilden", {"trade": 0.12},
         "Londoner Tuchhändler erhalten das Monopol auf den Export nach Flandern."),
        ("eng_supremacy", "adm", "Suprematsakte", 1530, "adm_kirchenreform", {"income": 0.08, "tech_cost": -0.03, "unrest": 0.5, "estate_klerus": -15},
         "Die Krone wird Oberhaupt der Kirche und zieht die Klostergüter ein."),
    ],
    "SPA": [
        ("spa_hermandad", "adm", "Santa Hermandad", 1476, "adm_landvoegte", {"unrest": -1.0},
         "Eine königliche Landpolizei bringt Ordnung auf die Straßen Kastiliens."),
        ("spa_casa", "dip", "Casa de Contratación", 1503, "dip_karavellen", {"trade": 0.15, "production": -0.05},
         "Sevilla kontrolliert allen Überseehandel, das heimische Gewerbe verkümmert."),
        ("spa_tercios", "mil", "Tercios", 1530, "mil_gevierthaufen", {"combat": 0.08, "maintenance": 0.05},
         "Die gefürchtetste Infanterie Europas ist teuer im Unterhalt."),
    ],
    "BOH": [
        ("boh_wagenburg", "mil", "Hussitische Wagenburg", 1444, "mil_pikenhaufen", {"combat": 0.06},
         "Kampfwagen und Handfeuerwaffen nach dem Vorbild Jan Žižkas."),
        ("boh_kuttenberg", "adm", "Kuttenberger Münzreform", 1470, "adm_saigerhuetten", {"income": 0.06, "production": 0.05},
         "Neue Schmelzverfahren holen mehr Silber aus den alten Gruben."),
        ("boh_majestaetsbrief", "dip", "Majestätsbrief", 1600, "dip_religionsfrieden", {"unrest": -1.0, "prestige": -0.25},
         "Religionsfreiheit für alle Stände, die Krone verliert an Autorität."),
    ],
    "HAB": [
        ("hab_hausmacht", "dip", "Habsburgische Hausmacht", 1477, "dip_vertraege", {"ae_decay": 0.1, "prestige": 0.5},
         "Andere mögen Kriege führen, du, glückliches Österreich, heirate."),
        ("hab_hofkammer", "adm", "Hofkammer", 1498, "adm_kataster", {"income": 0.05, "tech_cost": -0.03},
         "Maximilian I. ordnet die Finanzen der Erblande neu."),
        ("hab_militaergrenze", "mil", "Militärgrenze", 1530, "mil_musterrollen", {"force_limit": 3, "manpower": 0.1, "unrest": 0.25},
         "Wehrbauern sichern die Grenze gegen die Osmanen."),
    ],
    "RUS": [
        ("rus_pomestje", "mil", "Pomestje-System", 1480, "mil_lehnsaufgebot", {"manpower": 0.2, "combat": -0.02},
         "Dienstadel erhält Land gegen Kriegsdienst, viele Reiter, wenig Disziplin."),
        ("rus_prikasy", "adm", "Prikas-Ämter", 1550, "adm_beamte", {"coring": -0.15, "unrest": 0.25},
         "Zentrale Behörden in Moskau verwalten das wachsende Reich."),
        ("rus_strelizen", "mil", "Strelizen", 1550, "mil_exerzieren", {"combat": 0.06, "maintenance": 0.05},
         "Iwan IV. stellt die ersten Musketierregimenter auf."),
    ],
    "NAP": [
        ("nap_dogana", "adm", "Dogana delle pecore", 1447, "adm_kanzlei", {"income": 0.06},
         "Alfons V. besteuert die Wanderherden Apuliens."),
        ("nap_seide", "dip", "Seidenhandel Kalabriens", 1470, "dip_wechsel", {"trade": 0.1},
         "Kalabrische Seide wird in ganz Europa gehandelt."),
        ("nap_vizekoenig", "adm", "Vizekönigliche Verwaltung", 1530, "adm_beamte", {"unrest": -0.5, "tax": 0.05, "prestige": -0.25},
         "Ein straff geführter Verwaltungsstaat, der Hof verliert an Glanz."),
    ],
    "TUR": [
        ("tur_janitscharen", "mil", "Janitscharen-Korps", 1444, "mil_pikenhaufen", {"combat": 0.06, "maintenance": 0.05},
         "Die Elitetruppe des Sultans, besoldet und gefürchtet."),
        ("tur_timar", "mil", "Timar-System", 1460, "mil_lehnsaufgebot", {"manpower": 0.15, "force_limit": 2},
         "Sipahi erhalten Landlehen gegen Reiterdienst."),
        ("tur_kanun", "adm", "Kanun-Gesetzbücher", 1520, "adm_gerichte", {"unrest": -0.75, "coring": -0.1},
         "Süleyman der Gesetzgeber vereinheitlicht das Recht des Reiches."),
    ],
    "POL": [
        ("pol_kornhandel", "dip", "Danziger Kornhandel", 1466, "dip_messen", {"trade": 0.12},
         "Getreide aus Masowien fließt über die Weichsel nach Westen."),
        ("pol_husaren", "mil", "Geflügelte Husaren", 1500, "mil_arkebusiere", {"combat": 0.07},
         "Die schwere Reiterei Polens entscheidet Schlachten mit einem Angriff."),
        ("pol_nihil_novi", "dip", "Nihil novi", 1505, "dip_staende", {"unrest": -1.0, "tech_cost": 0.03, "estate_adel": 20},
         "Nichts Neues ohne Zustimmung des Sejm, Reformen werden zäh."),
    ],
    "BUR": [
        ("bur_tuchstaedte", "adm", "Flämische Tuchstädte", 1444, "adm_zuenfte", {"production": 0.1},
         "Gent, Brügge und Ypern weben das beste Tuch des Nordens."),
        ("bur_hofprunk", "dip", "Prunk des Burgunderhofes", 1454, "dip_heraldik", {"prestige": 1.0, "income": -0.03},
         "Feste wie das Fasanenbankett beeindrucken Europa und leeren die Kasse."),
        ("bur_ordonnanzen", "mil", "Burgundische Ordonnanzen", 1471, "mil_ordonnanz", {"combat": 0.06, "force_limit": 2, "maintenance": 0.05},
         "Karl der Kühne baut ein modernes, teures Berufsheer auf."),
    ],
    # playable since v1.0 (thread "Add next regions and playable nations")
    "POR": [
        ("por_sagres", "dip", "Schule von Sagres", 1444, "dip_messen", {"trade": 0.05, "naval": 0.1},
         "Heinrich der Seefahrer versammelt Kartographen und Schiffbauer an der Algarve."),
        ("por_caravela", "dip", "Caravela redonda", 1488, "dip_karavellen", {"naval": 0.1, "trade": 0.05},
         "Rahsegel und Lateinsegel zugleich: Schiffe, die bis zum Kap und zurück kommen."),
        ("por_feitorias", "adm", "Feitorias", 1505, "adm_kataster", {"income": 0.06, "coring": -0.05},
         "Befestigte Handelsposten statt teurer Eroberungen."),
    ],
    "VEN": [
        ("ven_arsenale", "mil", "Arsenale di Venezia", 1444, "mil_bombarden", {"naval": 0.15, "build_cost": -0.05},
         "Die größte Werft der Welt baut eine Galeere am Tag."),
        ("ven_dieci", "adm", "Rat der Zehn", 1460, "adm_landvoegte", {"unrest": -0.5, "dip": 1},
         "Ein geheimer Rat wacht über die Republik und ihre Feinde."),
        ("ven_zecca", "dip", "Zecchino der Zecca", 1484, "dip_wechsel", {"income": 0.06, "trade": 0.04},
         "Die venezianische Goldmünze gilt von Brügge bis Alexandria."),
    ],
    "HUN": [
        ("hun_fekete", "mil", "Schwarze Armee", 1458, "mil_ordonnanz", {"combat": 0.07, "maintenance": 0.05},
         "Matthias Corvinus bezahlt ein stehendes Söldnerheer aus der Krone."),
        ("hun_vegvar", "mil", "Grenzfestungen gegen die Osmanen", 1444, "mil_bombarden", {"siege": 0.1, "manpower": 0.05},
         "Belgrad, Jajce und Temeswar halten die Osmanen auf."),
        ("hun_corvina", "adm", "Bibliotheca Corviniana", 1470, "adm_buchdruck", {"tech_cost": -0.05, "prestige": 0.5},
         "Eine der größten Bibliotheken Europas in Buda."),
    ],
    "MAM": [
        ("mam_furusiyya", "mil", "Furusiyya", 1444, "mil_pikenhaufen", {"combat": 0.06},
         "Die Reitkunst der Mamluken ist die beste der Welt, solange es keine Musketen gibt."),
        ("mam_karimi", "dip", "Karimi-Kaufleute", 1444, "dip_messen", {"trade": 0.12},
         "Die Gewürzhändler von Kairo verbinden Indien mit dem Mittelmeer."),
        ("mam_funduq", "adm", "Ägyptische Steuerkataster", 1480, "adm_kataster", {"tax": 0.08, "unrest": 0.25},
         "Jedes Feld am Nil wird vermessen und besteuert."),
    ],
    "QAR": [
        ("qar_turkmen", "mil", "Turkmenische Reiterei", 1444, "mil_lehnsaufgebot", {"manpower": 0.1, "combat": 0.03},
         "Die Stämme der Schwarzen Hammel reiten schneller als jedes Heer."),
        ("qar_tabriz_silk", "dip", "Seidenmarkt von Täbris", 1450, "dip_messen", {"trade": 0.1},
         "Karawanen aus Gilan und Masandaran bringen Seide nach Täbris."),
        ("qar_divan", "adm", "Persischer Diwan", 1470, "adm_kanzlei", {"coring": -0.1, "adm": 1},
         "Persische Schreiber verwalten das Reich der Turkmenen."),
    ],
    "ETH": [
        ("eth_kebra", "adm", "Kebra Nagast", 1444, "adm_kanzlei", {"prestige": 0.5, "unrest": -0.5},
         "Das Buch der Herrlichkeit der Könige: die Kaiser stammen von Salomo ab."),
        ("eth_ketema", "mil", "Wandernde Hoflager", 1450, "mil_lehnsaufgebot", {"manpower": 0.1, "force_limit": 2},
         "Der Kaiser zieht mit Zehntausenden durch das Hochland und hält die Provinzen bei der Stange."),
        ("eth_portuguese", "mil", "Portugiesische Musketiere", 1541, "mil_arkebusiere", {"combat": 0.06},
         "Christliche Verbündete aus Europa bringen Feuerwaffen ins Hochland."),
    ],
    # playable since v1.1.2 (thread "Make China, Japan, Inca and more playable", tools/content/world_playables.py)
    "MNG": [
        ("mng_examination", "adm", "Kaiserliche Beamtenprüfung", 1444, "adm_kanzlei", {"adm": 1, "coring": -0.1},
         "Beamte werden nach Prüfungen in den Klassikern ausgewählt, nicht nach Geburt."),
        ("mng_grand_canal", "dip", "Der Kaiserkanal", 1450, "dip_messen", {"trade": 0.08, "production": 0.04},
         "Reis aus dem Süden fährt auf dem Kanal nach Peking."),
        ("mng_wall", "mil", "Die Ming-Mauer", 1474, "mil_bombarden", {"army_power": 0.1, "manpower": 0.05},
         "Ziegel, Wachtürme und Kanonen an der Nordgrenze."),
    ],
    "ASH": [
        ("ash_bushido", "mil", "Der Weg des Kriegers", 1444, "mil_lehnsaufgebot", {"combat": 0.05, "army_power": 0.05},
         "Samurai dienen ihrem Herrn bis in den Tod."),
        ("ash_sakai", "dip", "Die Kaufleute von Sakai", 1460, "dip_messen", {"trade": 0.1},
         "Eine freie Hafenstadt, regiert von Kaufleuten, mit Gräben statt Mauern."),
        ("ash_tanegashima", "mil", "Tanegashima-Musketen", 1543, "mil_arkebusiere", {"combat": 0.06},
         "Japanische Schmiede bauen die Feuerrohre der Portugiesen in großer Zahl nach."),
    ],
    "INC": [
        ("inc_qhapaq_nan", "adm", "Qhapaq Ñan", 1444, "adm_kanzlei", {"coring": -0.15, "army_power_regen": 0.1},
         "Ein Straßennetz von 30 000 Kilometern mit Rasthäusern und Vorratsspeichern."),
        ("inc_mita", "mil", "Mit'a-Dienst", 1444, "mil_lehnsaufgebot", {"manpower": 0.15},
         "Jede Familie schuldet dem Inka Arbeit: auf den Feldern, im Bergwerk oder im Heer."),
        ("inc_terraces", "adm", "Terrassen und Speicher", 1460, "adm_kataster", {"production": 0.08, "develop_cost": -0.05},
         "Andenes an den Berghängen und Qullqas voller Mais und Chuño."),
    ],
    "LIT": [
        ("lit_statute", "adm", "Litauisches Statut", 1529, "adm_kataster", {"unrest": -0.5, "tax": 0.04},
         "Ein Gesetzbuch für das ganze Großfürstentum."),
        ("lit_hetman", "mil", "Die Hetmane", 1450, "mil_lehnsaufgebot", {"combat": 0.04, "manpower": 0.05},
         "Feldherren auf Lebenszeit führen das Heer des Großfürstentums."),
        ("lit_tolerance", "dip", "Glaubensfreiheit des Adels", 1500, "dip_staende", {"religious_unrest": -0.5, "dip": 1},
         "Katholiken, Orthodoxe und Calvinisten sitzen im selben Rat."),
    ],
    "MGL": [
        ("mgl_tumen", "mil", "Die sechs Tümen", 1444, "mil_lehnsaufgebot", {"manpower": 0.1, "army_power_regen": 0.15},
         "Dayan Khans Ordnung der Stämme in sechs Heere."),
        ("mgl_horse_archers", "mil", "Berittene Bogenschützen", 1444, "mil_pikenhaufen", {"combat": 0.06},
         "Kein Fußvolk der Welt holt sie ein."),
        ("mgl_yam", "adm", "Das Yam-Poststationen", 1460, "adm_kanzlei", {"coring": -0.1, "trade": 0.05},
         "Pferdestationen quer durch die Steppe, wie zur Zeit Dschingis Khans."),
    ],
    "AZT": [
        ("azt_chinampas", "adm", "Chinampas", 1444, "adm_kataster", {"production": 0.08, "develop_cost": -0.05},
         "Schwimmende Gärten auf dem See von Texcoco."),
        ("azt_eagle_jaguar", "mil", "Adler- und Jaguarkrieger", 1444, "mil_lehnsaufgebot", {"combat": 0.06},
         "Die Kriegerorden Tenochtitlans."),
        ("azt_pochteca", "dip", "Die Pochteca", 1460, "dip_messen", {"trade": 0.1},
         "Fernhändler, Kundschafter und Diplomaten zugleich."),
    ],
    "MLC": [
        ("mlc_undang_laut", "dip", "Undang-Undang Laut", 1450, "dip_messen", {"trade": 0.1, "naval": 0.05},
         "Das Seerecht von Malakka regelt Zölle, Schiffe und Streit im Hafen."),
        ("mlc_bendahara", "adm", "Das Amt des Bendahara", 1456, "adm_kanzlei", {"adm": 1, "unrest": -0.25},
         "Ein Großwesir regiert für den Sultan."),
        ("mlc_lancaran", "mil", "Lancaran und Ghurab", 1470, "mil_bombarden", {"naval": 0.1, "combat": 0.02},
         "Schnelle Ruderschiffe mit Bronzegeschützen."),
    ],
    "MAL": [
        ("mal_kouroukan", "adm", "Kouroukan Fouga", 1444, "adm_kanzlei", {"unrest": -0.5, "prestige": 0.25},
         "Die Verfassung Sundiatas regelt die Rechte der Clans."),
        ("mal_gold_salt", "dip", "Gold gegen Salz", 1444, "dip_messen", {"trade": 0.08, "income": 0.04},
         "Der Handel durch die Sahara macht den Mansa zum reichsten Mann der Welt."),
        ("mal_cavalry", "mil", "Die Reiterei des Mansa", 1460, "mil_pikenhaufen", {"combat": 0.05, "manpower": 0.05},
         "Gepanzerte Reiter auf Pferden aus dem Norden."),
    ],
    # playable since v1.0.3 (thread "Add fog of war and NA west coast")
    "NED": [
        ("ned_fluyt", "dip", "Die Fleute", 1444, "dip_messen", {"naval": 0.1, "trade": 0.05},
         "Ein bauchiges Frachtschiff mit kleiner Mannschaft: billiger fährt niemand über die Meere."),
        ("ned_bank", "dip", "Wisselbank von Amsterdam", 1484, "dip_wechsel", {"income": 0.06, "trade": 0.05},
         "Eine Bank der Stadt garantiert gute Münze: Kaufleute aus ganz Europa legen ihr Geld hier an."),
        ("ned_waterlinie", "mil", "Die Wasserlinie", 1500, "mil_bombarden", {"combat": 0.04, "unrest": -0.25},
         "Im Notfall öffnen die Holländer die Deiche und setzen das Land vor dem Feind unter Wasser."),
    ],
}

# ---------------------------------------------------------------- government

# Generic political advisors: (id, name, power type, effects)
ADVISORS = [
    ("kaemmerer", "Kämmerer", "adm", {"income": 0.06}),
    ("steuermeister", "Strenger Steuermeister", "adm", {"tax": 0.12, "unrest": 0.5, "estate_buerger": -10}),
    ("baumeister", "Hofbaumeister", "adm", {"build_cost": -0.15}),
    ("gelehrter", "Hofgelehrter", "adm", {"tech_cost": -0.08}),
    ("landvogt", "Oberster Landvogt", "adm", {"unrest": -1.0}),
    ("reformer", "Eifriger Reformer", "adm", {"adm": 1, "unrest": 0.5, "estate_adel": -10}),
    ("zeremonienmeister", "Zeremonienmeister", "dip", {"prestige": 1.0}),
    ("gesandter", "Erster Gesandter", "dip", {"ae_decay": 0.15}),
    ("meisterspion", "Meisterspion", "dip", {"ae_gen": -0.15}),
    ("handelsherr", "Handelsherr", "dip", {"trade": 0.1}),
    ("hofprediger", "Hofprediger", "dip", {"conversion": 0.5, "religious_unrest": -0.25, "estate_klerus": 5}),
    ("eiferer", "Glaubenseiferer", "dip", {"unrest": -1.5, "prestige": 0.5, "tech_cost": 0.05, "estate_klerus": 10}),
    ("feldhauptmann", "Feldhauptmann", "mil", {"combat": 0.05}),
    ("zeugmeister", "Zeugmeister", "mil", {"siege": 0.2}),
    ("werbeoffizier", "Werbeoffizier", "mil", {"manpower": 0.15}),
    ("quartiermeister", "Generalquartiermeister", "mil", {"maintenance": -0.1, "army_power_regen": 0.2}),
    ("drillmeister", "Drillmeister", "mil", {"army_power": 0.1, "army_power_regen": 0.2}),
    ("kriegstreiber", "Kriegstreiber", "mil", {"combat": 0.08, "ae_gen": 0.1}),
]

# National advisors (historical figures), hireable from..to, they leave the court after `to`.
# (id, tag, name, power, from, to, effects)
NATIONAL_ADVISORS = [
    # playable since v1.0
    ("por_henrique", "POR", "Heinrich der Seefahrer", "dip", 1444, 1460, {"naval": 0.1, "trade": 0.05}),
    ("por_gama", "POR", "Vasco da Gama", "mil", 1497, 1524, {"naval": 0.15, "prestige": 0.5}),
    ("por_albuquerque", "POR", "Afonso de Albuquerque", "mil", 1503, 1515, {"combat": 0.05, "trade": 0.05}),
    ("ven_foscari", "VEN", "Francesco Foscari", "dip", 1444, 1457, {"dip": 1, "prestige": 0.5}),
    ("ven_colleoni", "VEN", "Bartolomeo Colleoni", "mil", 1448, 1475, {"combat": 0.05}),
    ("ven_aldus", "VEN", "Aldus Manutius", "adm", 1494, 1515, {"tech_cost": -0.05}),
    ("hun_hunyadi", "HUN", "Johann Hunyadi", "mil", 1444, 1456, {"combat": 0.06, "manpower": 0.05}),
    ("hun_vitez", "HUN", "Johann Vitéz", "adm", 1458, 1472, {"adm": 1}),
    ("hun_kinizsi", "HUN", "Paul Kinizsi", "mil", 1479, 1494, {"combat": 0.04, "siege": 0.1}),
    ("mam_qaitbay", "MAM", "Emir Qaitbay", "mil", 1444, 1468, {"combat": 0.04, "build_cost": -0.1}),
    ("mam_suyuti", "MAM", "Dschalal ad-Din as-Suyuti", "adm", 1460, 1505, {"prestige": 0.5, "tech_cost": -0.03}),
    ("mam_yashbak", "MAM", "Yashbak min Mahdi", "dip", 1470, 1480, {"dip": 1}),
    ("qar_pir_budaq", "QAR", "Pir Budaq", "mil", 1444, 1466, {"combat": 0.04}),
    ("qar_tabrizi", "QAR", "Kalligraph von Täbris", "adm", 1444, 1480, {"prestige": 0.5, "unrest": -0.25}),
    ("qar_wazir", "QAR", "Großwesir Hasan Beg", "dip", 1450, 1467, {"dip": 1, "ae_decay": 0.05}),
    ("eth_zara", "ETH", "Abt Giyorgis von Gasicha", "adm", 1444, 1470, {"unrest": -0.5, "prestige": 0.25}),
    ("eth_eleni", "ETH", "Kaiserin Eleni", "dip", 1468, 1522, {"dip": 1, "ae_decay": 0.05}),
    ("eth_dawit", "ETH", "Ras Wossen Seged", "mil", 1490, 1540, {"combat": 0.05}),
    ("mng_yu_qian", "MNG", "Yu Qian", "mil", 1444, 1457, {"combat": 0.05, "army_power": 0.1}),
    ("mng_zhang_juzheng", "MNG", "Zhang Juzheng", "adm", 1567, 1582, {"adm": 2, "tax": 0.05}),
    ("mng_qi_jiguang", "MNG", "Qi Jiguang", "mil", 1555, 1587, {"combat": 0.06, "naval": 0.05}),
    ("mng_xu_guangqi", "MNG", "Xu Guangqi", "adm", 1600, 1633, {"tech_cost": -0.08}),
    ("ash_katsumoto", "ASH", "Hosokawa Katsumoto", "dip", 1445, 1473, {"dip": 1, "ae_decay": 0.05}),
    ("ash_ikkyu", "ASH", "Ikkyū Sōjun", "adm", 1444, 1481, {"prestige": 0.5, "unrest": -0.25}),
    ("ash_rikyu", "ASH", "Sen no Rikyū", "dip", 1560, 1591, {"prestige": 1.0, "dip": 1}),
    ("ash_hideyoshi", "ASH", "Ein Sandalenträger aus Owari", "mil", 1560, 1598, {"combat": 0.08, "siege": 0.2}),
    ("inc_tupac", "INC", "Túpac Yupanqui", "mil", 1450, 1493, {"combat": 0.06, "manpower": 0.05}),
    ("inc_capac_yupanqui", "INC", "Cápac Yupanqui", "mil", 1444, 1465, {"combat": 0.04, "siege": 0.1}),
    ("inc_quipucamayoc", "INC", "Oberster Quipucamayoc", "adm", 1444, 1540, {"tax": 0.05, "coring": -0.1}),
    ("inc_willaq_umu", "INC", "Willaq Umu, Hohepriester der Sonne", "dip", 1444, 1540, {"prestige": 0.5, "unrest": -0.5}),
    ("lit_gostautas", "LIT", "Jonas Goštautas", "adm", 1444, 1458, {"adm": 1, "unrest": -0.25}),
    ("lit_ostrogski", "LIT", "Konstanty Ostrogski", "mil", 1497, 1530, {"combat": 0.07}),
    ("lit_radziwill", "LIT", "Mikołaj Radziwiłł der Schwarze", "dip", 1550, 1565, {"dip": 1, "religious_unrest": -0.5}),
    ("lit_sapieha", "LIT", "Lew Sapieha", "adm", 1580, 1633, {"adm": 1, "tax": 0.04}),
    ("mgl_mandukhai", "MGL", "Mandukhai die Weise", "mil", 1465, 1510, {"combat": 0.06, "prestige": 0.5}),
    ("mgl_altan", "MGL", "Altan Khan", "mil", 1530, 1582, {"combat": 0.05, "trade": 0.05}),
    ("mgl_sonam", "MGL", "Sonam Gyatso", "dip", 1570, 1588, {"prestige": 1.0, "unrest": -0.5}),
    ("mgl_zanabazar", "MGL", "Gelehrte von Erdene Zuu", "adm", 1586, 1645, {"tech_cost": -0.05}),
    ("azt_tlacaelel", "AZT", "Tlacaelel", "adm", 1444, 1487, {"adm": 1, "prestige": 0.5}),
    ("azt_nezahualcoyotl", "AZT", "Nezahualcóyotl von Texcoco", "dip", 1444, 1472, {"dip": 1, "tech_cost": -0.05}),
    ("azt_ahuitzotl", "AZT", "Ahuitzotl", "mil", 1480, 1502, {"combat": 0.07}),
    ("mlc_tun_perak", "MLC", "Tun Perak", "adm", 1456, 1498, {"adm": 1, "naval": 0.05}),
    ("mlc_hang_tuah", "MLC", "Laksamana Hang Tuah", "mil", 1450, 1511, {"naval": 0.1, "combat": 0.03}),
    ("mlc_syahbandar", "MLC", "Syahbandar der Gujarati", "dip", 1444, 1640, {"trade": 0.1}),
    ("mal_griot", "MAL", "Oberster Griot", "dip", 1444, 1640, {"prestige": 0.75, "dip": 1}),
    ("mal_qadi", "MAL", "Qadi von Timbuktu", "adm", 1444, 1590, {"unrest": -0.5, "tech_cost": -0.03}),
    ("mal_farin", "MAL", "Farin von Kaarta", "mil", 1444, 1640, {"combat": 0.05, "manpower": 0.05}),
    ("ned_oldenbarnevelt", "NED", "Johan van Oldenbarnevelt", "adm", 1576, 1619, {"adm": 1, "income": 0.03}),
    ("ned_grotius", "NED", "Hugo Grotius", "dip", 1600, 1645, {"dip": 1, "ae_decay": 0.05}),
    ("ned_piet_hein", "NED", "Piet Hein", "mil", 1610, 1629, {"naval": 0.15, "prestige": 0.5}),
    ("fra_coeur", "FRA", "Jacques Cœur", "dip", 1444, 1456, {"trade": 0.15, "income": 0.03}),
    ("fra_bureau", "FRA", "Jean Bureau", "mil", 1444, 1463, {"siege": 0.3, "combat": 0.03}),
    ("fra_sully", "FRA", "Herzog von Sully", "adm", 1597, 1611, {"income": 0.1, "unrest": -0.5}),
    ("fra_richelieu", "FRA", "Kardinal Richelieu", "adm", 1624, 1642, {"adm": 2, "unrest": 0.75}),
    ("eng_suffolk", "ENG", "William de la Pole", "dip", 1444, 1450, {"dip": 1, "prestige": -0.5}),
    ("eng_cromwell", "ENG", "Thomas Cromwell", "adm", 1532, 1540, {"adm": 2, "unrest": 0.5}),
    ("eng_cecil", "ENG", "William Cecil", "dip", 1558, 1598, {"dip": 1, "ae_decay": 0.1}),
    ("eng_walsingham", "ENG", "Francis Walsingham", "dip", 1573, 1590, {"ae_gen": -0.2, "unrest": -0.5}),
    ("spa_luna", "SPA", "Álvaro de Luna", "adm", 1444, 1453, {"adm": 1, "prestige": -0.5}),
    ("spa_cisneros", "SPA", "Kardinal Cisneros", "adm", 1495, 1517, {"tech_cost": -0.1, "unrest": -0.5}),
    ("spa_cordoba", "SPA", "Gonzalo de Córdoba", "mil", 1495, 1515, {"combat": 0.1}),
    ("spa_olivares", "SPA", "Graf-Herzog von Olivares", "adm", 1621, 1643, {"force_limit": 4, "unrest": 0.75}),
    ("boh_podiebrad", "BOH", "Georg von Podiebrad", "adm", 1448, 1471, {"adm": 1, "dip": 1}),
    ("boh_rozmital", "BOH", "Zdeněk Lev von Rožmitál", "adm", 1507, 1523, {"income": 0.08, "unrest": 0.25}),
    ("boh_rosenberg", "BOH", "Wilhelm von Rosenberg", "dip", 1570, 1592, {"dip": 1, "unrest": -0.5}),
    ("hab_piccolomini", "HAB", "Enea Silvio Piccolomini", "dip", 1444, 1455, {"dip": 1, "prestige": 0.5}),
    ("hab_salm", "HAB", "Niklas Graf Salm", "mil", 1520, 1530, {"combat": 0.06, "unrest": -0.5}),
    ("hab_wallenstein", "HAB", "Albrecht von Wallenstein", "mil", 1618, 1634, {"force_limit": 5, "combat": 0.05, "ae_gen": 0.1}),
    ("rus_kholmsky", "RUS", "Daniil Cholmski", "mil", 1460, 1493, {"combat": 0.07}),
    ("rus_adashev", "RUS", "Alexei Adaschew", "adm", 1549, 1560, {"adm": 1, "unrest": -0.5}),
    ("rus_godunov", "RUS", "Boris Godunow", "adm", 1584, 1605, {"adm": 1, "income": 0.05, "prestige": -0.5}),
    ("nap_petrucci", "NAP", "Antonello Petrucci", "adm", 1458, 1487, {"income": 0.08}),
    ("nap_pontano", "NAP", "Giovanni Pontano", "dip", 1486, 1503, {"dip": 1, "tech_cost": -0.05}),
    ("nap_toledo", "NAP", "Pedro de Toledo", "adm", 1532, 1553, {"unrest": -1.0, "tax": 0.05}),
    ("tur_candarli", "TUR", "Çandarlı Halil Pascha", "adm", 1444, 1453, {"adm": 1, "combat": -0.03}),
    ("tur_ibrahim", "TUR", "Pargalı İbrahim Pascha", "dip", 1523, 1536, {"dip": 1, "ae_decay": 0.1}),
    ("tur_sinan", "TUR", "Mimar Sinan", "adm", 1538, 1588, {"build_cost": -0.25, "prestige": 0.5}),
    ("tur_sokollu", "TUR", "Sokollu Mehmed Pascha", "adm", 1565, 1579, {"adm": 1, "dip": 1}),
    ("pol_olesnicki", "POL", "Zbigniew Oleśnicki", "dip", 1444, 1455, {"dip": 1, "unrest": -0.5}),
    ("pol_zamoyski", "POL", "Jan Zamoyski", "adm", 1578, 1605, {"adm": 1, "combat": 0.03}),
    ("pol_zolkiewski", "POL", "Stanisław Żółkiewski", "mil", 1600, 1620, {"combat": 0.08}),
    ("bur_rolin", "BUR", "Nicolas Rolin", "adm", 1444, 1462, {"income": 0.08, "unrest": -0.25}),
    ("bur_croy", "BUR", "Antoine de Croÿ", "dip", 1444, 1465, {"dip": 1, "prestige": -0.25}),
    ("bur_marche", "BUR", "Olivier de la Marche", "dip", 1465, 1500, {"prestige": 1.0, "ae_decay": 0.05}),
]

# Investment companies: (id, name, year, effects, text). Cost = months of income (min. company_min_gold).
COMPANIES = [
    ("lombarden", "Lombardische Bankiers", 1444, {"income": 0.08, "prestige": -0.25, "estate_klerus": -10},
     "Kredit gegen hohe Zinsen. Das Volk hält Wucher für eine Sünde."),
    ("kaufmannsgilde", "Kaufmannsgilde", 1444, {"trade": 0.12, "unrest": 0.25, "estate_buerger": 10},
     "Die Gilde handelt gut, verlangt aber Privilegien, die die Zünfte erzürnen."),
    ("bergbau", "Bergbaugesellschaft", 1444, {"production": 0.1, "manpower": -0.05},
     "Erzgruben und Hütten binden viele Arbeiter."),
    ("tuchverleger", "Tuchverleger", 1460, {"production": 0.08, "trade": 0.04},
     "Verleger liefern Wolle an Landweber und verkaufen das Tuch."),
    ("bauhuette", "Bauhütte", 1460, {"build_cost": -0.15, "develop_cost": -0.05},
     "Steinmetze und Baumeister ziehen von Baustelle zu Baustelle."),
    ("geschuetzgiesserei", "Geschützgießerei", 1480, {"siege": 0.2, "combat": 0.03, "income": -0.02},
     "Bronze ist teuer, aber die Mauern deiner Feinde fallen."),
    ("salzkontor", "Salzkontor", 1480, {"tax": 0.06, "trade": 0.04},
     "Ein Monopol auf das weiße Gold."),
    ("fernhandel", "Fernhandelskompanie", 1550, {"trade": 0.2, "ae_gen": 0.05},
     "Eine Kompanie mit eigenem Heer, die sich wenig um Nachbarn schert."),
    ("wechselbank", "Wechselbank", 1580, {"income": 0.06, "develop_cost": -0.08},
     "Bargeldloser Zahlungsverkehr nach Amsterdamer Vorbild."),
]

# National companies: (id, tag, name, year, effects, text)
NATIONAL_COMPANIES = [
    # playable since v1.0
    ("por_casa_india", "POR", "Casa da Índia", 1500, {"trade": 0.18, "naval": 0.05}, "Das königliche Handelshaus für Pfeffer aus Indien."),
    ("ven_muda", "VEN", "Mude-Galeerenkonvois", 1444, {"trade": 0.15, "income": 0.03}, "Staatliche Konvois nach Alexandria, Beirut und Flandern."),
    ("hun_besztercebanya", "HUN", "Kupferhandel von Neusohl", 1495, {"income": 0.12, "production": 0.05}, "Thurzó und die Fugger fördern das Kupfer Oberungarns."),
    ("mam_khan_khalili", "MAM", "Khan el-Khalili", 1444, {"trade": 0.15, "tax": 0.03}, "Der große Basar von Kairo."),
    ("qar_silk_caravans", "QAR", "Seidenkarawanen von Täbris", 1450, {"trade": 0.15, "production": 0.03}, "Seide aus dem Norden für die Märkte von Aleppo und Bursa."),
    ("mng_jingdezhen", "MNG", "Kaiserliche Manufaktur Jingdezhen", 1444, {"production": 0.15, "trade": 0.03}, "Blau-weißes Porzellan für den Hof und die Welt."),
    ("ash_sakai_merchants", "ASH", "Kaufmannsrat von Sakai", 1460, {"trade": 0.15, "income": 0.03}, "Die reichste Hafenstadt Japans handelt mit China und den Südbarbaren."),
    ("inc_qullqa", "INC", "Die Qullqa-Speicher", 1444, {"production": 0.12, "manpower": 0.05}, "Tausende Vorratshäuser entlang der Straßen."),
    ("lit_vilnius_merchants", "LIT", "Kaufmannsgilde von Wilna", 1490, {"trade": 0.12, "income": 0.03}, "Pelze, Wachs und Getreide für Danzig und Riga."),
    ("mgl_horse_fairs", "MGL", "Pferdemärkte an der Mauer", 1500, {"trade": 0.15, "manpower": 0.03}, "Pferde gegen Tee und Seide."),
    ("azt_tlatelolco", "AZT", "Markt von Tlatelolco", 1444, {"trade": 0.15, "tax": 0.03}, "60 000 Menschen handeln jeden Tag auf dem größten Markt der Neuen Welt."),
    ("mlc_port_masters", "MLC", "Die vier Hafenmeister", 1446, {"trade": 0.2, "naval": 0.03}, "Je ein Syahbandar für Gujarat, Java, China und Bengalen."),
    ("mal_wangara", "MAL", "Wangara-Goldhändler", 1444, {"income": 0.12, "trade": 0.05}, "Dyula-Kaufleute bringen das Gold aus Bambuk und Akan."),
    ("ned_voc", "NED", "Vereenigde Oostindische Compagnie", 1500, {"trade": 0.2, "naval": 0.05}, "Die erste Aktiengesellschaft der Welt: Pfeffer, Muskat und Zimt aus Ostindien."),
    ("eth_aksum_trade", "ETH", "Hochlandhandel von Aksum", 1450, {"trade": 0.12, "income": 0.03}, "Gold, Elfenbein und Kaffee auf dem Weg zum Roten Meer."),
    ("fra_lyon", "FRA", "Seidenmanufaktur von Lyon", 1466, {"production": 0.15, "tax": -0.03}, "Ludwig XI. holt italienische Seidenweber ins Land."),
    ("eng_muscovy", "ENG", "Muscovy Company", 1555, {"trade": 0.2, "prestige": -0.25}, "Händler auf der Nordroute nach Moskau."),
    ("spa_mesta", "SPA", "Honrado Concejo de la Mesta", 1444, {"production": 0.12, "develop_cost": 0.05}, "Die Schafzüchter dürfen das ganze Land beweiden."),
    ("boh_kuttenberger_muenze", "BOH", "Kuttenberger Münze", 1444, {"income": 0.1, "unrest": 0.25}, "Der Prager Groschen ist in ganz Mitteleuropa begehrt."),
    ("hab_fugger", "HAB", "Handelshaus Fugger", 1490, {"income": 0.15, "ae_gen": 0.05}, "Jakob Fugger leiht dem Kaiser Geld, und alle wissen davon."),
    ("rus_stroganow", "RUS", "Handelshaus Stroganow", 1558, {"production": 0.15, "trade": 0.05}, "Salz und Pelze vom Ural."),
    ("nap_monte", "NAP", "Monte di Pietà", 1539, {"unrest": -0.75, "income": 0.05}, "Ein Pfandhaus für die Armen von Neapel."),
    ("tur_bursa", "TUR", "Bedesten von Bursa", 1444, {"trade": 0.15, "tax": 0.03}, "Die gedeckte Seidenhalle am Ende der Karawanenroute."),
    ("pol_danzig", "POL", "Danziger Kornbörse", 1466, {"trade": 0.18, "adm": -1}, "Der Getreidehandel macht die Szlachta reich und eigensinnig."),
    ("bur_beurse", "BUR", "Brügger Beurse", 1444, {"trade": 0.12, "income": 0.05}, "Die erste Börse Europas, im Haus der Familie van der Beurse."),
]

# Laws: (id, name, power type to change, [(option_id, name, requires_tech or "", effects, text)]); first option is the default
LAWS = [
    ("wirtschaft", "Wirtschaftsordnung", "adm", [
        ("grundherrschaft", "Grundherrschaft", "", {}, "Abgaben der Bauern an ihre Herren."),
        ("staedtefoerderung", "Städteförderung", "", {"production": 0.08, "manpower": -0.05, "estate_buerger": 15, "estate_adel": -5}, "Bürger statt Bauern."),
        ("merkantilismus", "Merkantilismus", "adm_verlag", {"production": 0.12, "tax": 0.04, "trade": -0.1, "estate_buerger": 5}, "Eigene Waren schützen, fremde verzollen."),
        ("freihandel", "Freihandel", "dip_boersen", {"trade": 0.15, "tax": -0.05, "estate_buerger": 15}, "Niedrige Zölle locken Kaufleute an."),
        ("kriegswirtschaft", "Kriegswirtschaft", "", {"maintenance": -0.15, "force_limit": 2, "production": -0.1, "unrest": 0.5, "estate_buerger": -15}, "Alles für die Front."),
    ]),
    ("heer", "Heeresverfassung", "mil", [
        ("lehnsheer", "Lehnsheer", "", {}, "Die Vasallen stellen Truppen im Kriegsfall."),
        ("soeldner", "Söldnerheere", "", {"force_limit": 3, "maintenance": 0.1, "manpower": -0.1, "army_power": -0.05}, "Geld statt Blut, solange die Kasse reicht."),
        ("landesaufgebot", "Allgemeines Landesaufgebot", "", {"manpower": 0.25, "combat": -0.04, "unrest": 0.5, "estate_adel": -10, "army_power_regen": 0.2}, "Jeder wehrfähige Mann wird gemustert."),
        ("stehendes_heer", "Stehendes Heer", "mil_kriegskanzlei", {"combat": 0.08, "maintenance": 0.1, "estate_adel": -10, "army_power": 0.1}, "Gedrillte Berufssoldaten, auch im Frieden besoldet."),
    ]),
    ("staat", "Staatsaufbau", "adm", [
        ("feudal", "Feudalordnung", "", {}, "Der König ist Erster unter den Großen."),
        ("staendestaat", "Ständestaat", "", {"unrest": -1.0, "tax": 0.05, "tech_cost": 0.05, "estate_adel": 15, "estate_buerger": 10}, "Die Stände bewilligen Steuern und blockieren Neuerungen."),
        ("zentralisierung", "Zentralisierung", "adm_beamte", {"adm": 1, "coring": -0.15, "unrest": 0.75, "estate_adel": -20}, "Beamte der Krone ersetzen den Landadel."),
        ("absolutismus", "Absolutismus", "adm_absolut", {"adm": 1, "mil": 1, "unrest": 1.0, "prestige": 0.5, "estate_adel": -25, "estate_buerger": -5}, "L'État, c'est moi."),
    ]),
    ("kirche", "Kirchenpolitik", "dip", [
        ("tradition", "Alte Ordnung", "", {}, "Die Kirche lebt nach ihren alten Rechten."),
        ("toleranz", "Toleranz", "", {"unrest": -0.5, "religious_unrest": -0.75, "prestige": -0.5, "estate_klerus": -15, "estate_buerger": 10}, "Andersgläubige bleiben unbehelligt."),
        ("glaubenseifer", "Glaubenseifer", "", {"prestige": 1.0, "combat": 0.03, "ae_gen": 0.1, "conversion": 0.5, "religious_unrest": 0.25, "estate_klerus": 20, "estate_buerger": -5}, "Für den wahren Glauben, gegen die Ketzer."),
        ("saekularisierung", "Säkularisierung", "adm_kirchenreform", {"income": 0.08, "unrest": 1.0, "prestige": -0.5, "estate_klerus": -30}, "Kirchengüter fallen an die Krone."),
    ]),
    ("aussen", "Außenpolitik", "dip", [
        ("zurueckhaltung", "Zurückhaltung", "", {}, "Man hält sich aus fremden Händeln heraus."),
        ("expansion", "Expansionsdrang", "", {"coring": -0.1, "prestige": 0.5, "ae_gen": 0.15, "estate_adel": 10}, "Neue Länder für die Krone, die Nachbarn sehen es mit Sorge."),
        ("heiratspolitik", "Heiratspolitik", "dip_heiratspolitik", {"dip": 0.5, "prestige": 0.5, "manpower": -0.05, "estate_adel": -5}, "Bella gerant alii, tu felix Austria nube."),
        ("gleichgewicht", "Gleichgewichtspolitik", "dip_kongresse", {"ae_decay": 0.15, "ae_gen": -0.05, "force_limit": -1}, "Keine Macht soll übermächtig werden, auch die eigene nicht."),
    ]),
]

# Estates: (id, name, text, loyal effects (>= 60), angry effects (< 30))
ESTATES = [
    ("adel", "Adel", "Grundherren und Ritter. Stellen Truppen und Offiziere.",
     {"manpower": 0.1, "combat": 0.03}, {"unrest": 1.0, "manpower": -0.15}),
    ("klerus", "Klerus", "Bischöfe, Klöster und Orden. Halten das Volk ruhig und lehren an den Universitäten.",
     {"unrest": -0.25, "prestige": 0.5}, {"unrest": 1.0, "tech_cost": 0.05}),
    ("buerger", "Bürger", "Kaufleute und Handwerker der Städte. Zahlen Steuern und treiben Handel.",
     {"tax": 0.05, "production": 0.05}, {"trade": -0.1, "unrest": 0.5}),
]

# State budget ("Staatshaushalt", v1.1.3): taxes fill a pool of budget points, the posts compete for them.
# Taxes: (id, name, text, step names, effects per step away from "normal"); every step also gives +-1 point.
TAXES = ("steuern", "Steuerdruck", "Wie hart die Steuereintreiber zugreifen. Jede Stufe über normal bringt einen Budgetpunkt mehr, jede darunter einen weniger.",
         ["sehr mild", "mild", "normal", "hoch", "erdrückend"],
         {"tax": 0.1, "unrest": 0.3, "estate_buerger": -4, "estate_adel": -2})
# Posts: (id, icon, name, text, level names for 1..4 points, effects of the first point, gold per point as
# share of monthly income). Every further point gives less (budget_curve), so spreading pays off.
POSTS = [
    ("hof", "👑", "Hofhaltung", "Feste, Gesandte und Mäzene: Ansehen und ein zufriedener Adel.",
     ["gepflegt", "prächtig", "glanzvoll", "verschwenderisch"],
     {"prestige": 1.0, "dip": 0.2, "estate_adel": 4}, 0.01),
    ("bildung", "🎓", "Forschung", "Universitäten, Gelehrte und Druckereien: billigere Technologien.",
     ["gefördert", "Universitäten", "Akademien", "Gelehrtenrepublik"],
     {"tech_cost": -0.05, "adm": 0.15, "estate_klerus": 2}, 0.01),
    ("heer", "⚔️", "Heer", "Sold, Ausrüstung und Drill: stärkere Armeen, aber höherer Unterhalt.",
     ["gedrillt", "gut gerüstet", "Elite", "Kriegsfuß"],
     {"combat": 0.04, "army_power_regen": 0.25, "manpower": 0.05, "maintenance": 0.1}, 0.0),
    ("flotte", "⚓", "Flotte", "Werften, Seekarten und Matrosen: stärkere und billigere Schiffe.",
     ["Werften", "Seekarten", "Admiralität", "Seemacht"],
     {"naval": 0.08, "ship_cost": -0.06}, 0.01),
    ("bau", "🏗️", "Bauwesen", "Baumeister, Steinbrüche und Straßen: billigeres Bauen und Entwickeln.",
     ["Bauhütten", "Steinbrüche", "Baumeister", "große Bauten"],
     {"build_cost": -0.06, "develop_cost": -0.04}, 0.01),
    ("verwaltung", "📜", "Verwaltung", "Beamte und Schreiber: weniger Unruhe, schnellere Eingliederung, etwas mehr Steuern.",
     ["Schreibstuben", "Beamte", "Kanzleien", "Bürokratie"],
     {"unrest": -0.3, "coring": -0.06, "tax": 0.03, "estate_buerger": 2}, 0.01),
    ("kirche", "⛪", "Kirche", "Stiftungen, Prediger und Missionare: Stabilität und Glaubenseinheit.",
     ["Stiftungen", "Prediger", "Missionare", "Gottesstaat"],
     {"stability": 0.04, "religious_unrest": -0.1, "conversion": 0.1, "estate_klerus": 4}, 0.01),
    ("gesandte", "🕊️", "Gesandte", "Botschaften und Spione an fremden Höfen: Diplomatie und schnellerer AE-Abbau.",
     ["Boten", "Botschaften", "Spione", "Netz an allen Höfen"],
     {"ae_decay": 0.1, "dip": 0.25, "trade": 0.02}, 0.01),
]
BUDGET = [{"id": TAXES[0], "kind": "taxes", "icon": "💰", "name": TAXES[1], "text": TAXES[2], "steps": TAXES[3], "per_step": TAXES[4], "cost": 0.0}] + [
    {"id": i, "kind": "post", "icon": ic, "name": nm, "text": tx, "steps": ["keine Mittel"] + st, "per_step": e, "cost": c}
    for i, ic, nm, tx, st, e, c in POSTS]

# Estate crisis events, fired by government.gd when an estate is angry (id suffix = estate id)
ESTATE_EVENTS = {
    "adel": ("Die Barone murren", "Der Adel klagt über verlorene Rechte und droht, dem Aufgebot fernzubleiben.", "knights", [
        ("Alte Privilegien bestätigen.", {"estate": {"adel": 25}, "adm": -30}),
        ("Ein Turnier und reiche Geschenke.", {"estate": {"adel": 15}, "gold": -40}),
        ("Die Rädelsführer verhaften.", {"estate": {"adel": -10}, "manpower": -2, "prestige": 5}),
    ]),
    "klerus": ("Unmut in den Klöstern", "Die Bischöfe predigen gegen die Krone und verlangen ihre alten Rechte zurück.", "church", [
        ("Kirchengüter zurückgeben.", {"estate": {"klerus": 25}, "gold": -50}),
        ("Eine Stiftung für den Dom.", {"estate": {"klerus": 15}, "dip": -25}),
        ("Die Prediger zum Schweigen bringen.", {"estate": {"klerus": -10}, "prestige": -5, "mil": -20}),
    ]),
    "buerger": ("Die Zünfte begehren auf", "Die Städte verweigern neue Steuern, bis ihre Beschwerden gehört werden.", "city", [
        ("Stadtrechte erweitern.", {"estate": {"buerger": 25}, "adm": -30}),
        ("Steuern für ein Jahr erlassen.", {"estate": {"buerger": 15}, "gold": -50}),
        ("Die Stadttore besetzen.", {"estate": {"buerger": -10}, "we": 2, "prestige": 3}),
    ]),
}

# State reforms (EU4-like tiers): (tier id, name, year, options). One option per tier, bought once with
# administrative power (reform_cost + reform_cost_step x tier index), every option is a trade-off.
REFORMS = [
    ("grundlage", "Herrschaftsgrundlage", 1444, [
        ("lehnswesen", "Lehnswesen", {"manpower": 0.15, "tax": -0.05, "estate_adel": 5}, "Vasallen stellen Truppen statt Steuern."),
        ("domaenen", "Domänenwirtschaft", {"tax": 0.1, "manpower": -0.1}, "Die Krone lebt von ihren eigenen Gütern."),
        ("staedtebund", "Städtische Freiheiten", {"trade": 0.1, "estate_buerger": 10, "force_limit": -2}, "Die Städte regieren sich selbst und zahlen dafür."),
    ]),
    ("verwaltung", "Verwaltung", 1480, [
        ("hofrat", "Hofrat", {"adm": 1, "estate_adel": -5}, "Gelehrte Räte statt Hochadel am Hof."),
        ("landtage", "Landtage", {"estate_adel": 10, "estate_buerger": 10, "adm": -0.5, "tax": 0.05}, "Die Stände bewilligen Steuern und reden mit."),
        ("kreisordnung", "Kreisordnung", {"unrest": -0.5, "build_cost": 0.1}, "Amtleute in jedem Kreis halten Ordnung."),
    ]),
    ("heerwesen", "Heerwesen", 1520, [
        ("kriegsrat", "Hofkriegsrat", {"combat": 0.05, "army_power": 0.05, "maintenance": 0.05}, "Ein ständiger Rat plant die Feldzüge."),
        ("werbewesen", "Werbewesen", {"force_limit": 3, "army_power": -0.05}, "Werber füllen die Reihen, doch nicht jeder will kämpfen."),
        ("miliz", "Landesdefension", {"manpower": 0.2, "army_power_regen": 0.25, "combat": -0.03}, "Jede Gemeinde stellt geübte Männer."),
    ]),
    ("staatsidee", "Staatsidee", 1570, [
        ("gottesgnaden", "Gottesgnadentum", {"prestige": 1.0, "unrest": -0.5, "estate_klerus": 10, "tech_cost": 0.05}, "Der Herrscher regiert von Gottes Gnaden."),
        ("staatsraison", "Staatsräson", {"ae_decay": 0.2, "dip": 1, "estate_klerus": -10}, "Was dem Staat nützt, ist recht."),
        ("gemeinwohl", "Gemeines Bestes", {"production": 0.1, "estate_buerger": 10, "estate_adel": -10}, "Der Fürst als erster Diener des Landes."),
    ]),
    ("herrschaft", "Herrschaftsform", 1610, [
        ("alleinherrschaft", "Alleinherrschaft der Krone", {"adm": 1, "force_limit": 2, "estate_adel": -10, "estate_buerger": -5}, "Der König regiert ohne Stände, die Stände murren."),
        ("parlament", "Parlamentarische Krone", {"tax": 0.1, "unrest": -0.5, "estate_buerger": 15, "adm": -0.5}, "Ein Parlament bewilligt Steuern und redet mit."),
        ("aufgeklaert", "Aufgeklärte Herrschaft", {"tech_cost": -0.05, "production": 0.05, "estate_klerus": -15}, "Vernunft statt Tradition, zum Ärger der Kirche."),
    ]),
]

# Age goals (EU4-like age objectives): every age has three goals that only count while the age lasts.
# Each reached goal gives a permanent reward, two of three also the age's triumph.
# (age id, name, from, to, [(goal id, name, text, condition, reward)], (triumph name, reward))
# Conditions are evaluated in Government.goal_progress.
AGES = [
    ("renaissance", "Renaissance", 1444, 1499, [
        ("humanisten", "Humanisten", "10 Technologien erforschen.", {"techs": 10}, {"tech_cost": -0.03}),
        ("gelehrtenhof", "Hof der Gelehrten", "3 Berater gleichzeitig im Rat.", {"advisors": 3}, {"prestige": 0.5}),
        ("bankhaeuser", "Bankhäuser", "Eine Kompanie auf Stufe 3 ausbauen.", {"company_level": 3}, {"income": 0.03}),
    ], ("Renaissancefürst", {"adm": 0.5})),
    ("entdeckungen", "Entdeckungen", 1500, 1549, [
        ("weltkenntnis", "Weltkenntnis", "8 Diplomatie-Technologien erforschen.", {"tech_cat": ["dip", 8]}, {"trade": 0.05}),
        ("reformer", "Reformer", "2 Staatsreformen einführen.", {"reforms": 2}, {"unrest": -0.25}),
        ("grossmacht", "Großmacht", "250 Entwicklung erreichen.", {"dev": 250}, {"force_limit": 2}),
    ], ("Weltgewandt", {"dip": 0.5})),
    ("reformation", "Reformation", 1550, 1599, [
        ("staendefrieden", "Ständefrieden", "2 Stände gleichzeitig treu.", {"estates_loyal": 2}, {"prestige": 0.5}),
        ("glaubensfest", "Glaubensfest", "90 % deiner Entwicklung teilen deinen Glauben.", {"faith_share": 90}, {"religious_unrest": -0.25}),
        ("kriegskunst", "Kriegskunst", "14 Militär-Technologien erforschen.", {"tech_cat": ["mil", 14]}, {"army_power": 0.05}),
    ], ("Glaubensstreiter", {"mil": 0.5})),
    ("absolutismus", "Absolutismus", 1600, 1821, [
        ("staatsraison", "Vollendeter Staat", "Vier Stufen der Staatsreformen besetzen.", {"reforms": 4}, {"adm": 0.5}),
        ("gelehrtenstaat", "Gelehrtenstaat", "45 Technologien erforschen.", {"techs": 45}, {"tech_cost": -0.05}),
        ("ruhm", "Ewiger Ruhm", "50 Prestige erreichen.", {"prestige": 50}, {"income": 0.03}),
    ], ("Sonnenkönig", {"combat": 0.05})),
]

# Imperial reforms (Holy Roman Empire light): the emperor passes them in order with imperial authority,
# if more than half of the other electors like him. (id, name, year, authority, emperor effects,
# member effects, text). "landfriede" also forbids wars between members (Government.landfriede).
EMPIRE_REFORMS = [
    ("reichstag", "Reichstag", 1450, 40, {"prestige": 1.0, "dip": 0.5}, {"unrest": -0.2},
     "Fürsten und Städte beraten regelmäßig mit dem Kaiser."),
    ("kammergericht", "Reichskammergericht", 1470, 60, {"adm": 0.5}, {"ae_decay": 0.1, "estate_buerger": 3},
     "Streit zwischen Reichsständen wird vor Gericht statt im Feld entschieden."),
    ("pfennig", "Gemeiner Pfennig", 1490, 80, {"tax": 0.1, "income": 0.03}, {"tax": -0.02},
     "Eine Reichssteuer füllt die kaiserliche Kasse, die Fürsten zahlen mit."),
    ("reichskreise", "Reichskreise", 1510, 100, {"manpower": 0.1, "force_limit": 2}, {"manpower": 0.1, "army_power_regen": 0.1},
     "Zehn Kreise stellen gemeinsam Truppen für die Verteidigung des Reiches."),
    ("landfriede", "Ewiger Landfriede", 1530, 120, {"prestige": 1.0, "army_power": 0.05}, {"unrest": -0.25},
     "Fehde ist verboten: Reichsmitglieder dürfen einander nicht mehr den Krieg erklären."),
]

GOV_FORMS = {
    "default": "Feudalmonarchie",
    "POL": "Wahlmonarchie", "VEN": "Kaufmannsrepublik", "GEN": "Kaufmannsrepublik", "PAP": "Theokratie",
    "TUR": "Sultanat", "TEU": "Ordensstaat", "LIV": "Ordensstaat", "HSA": "Städtebund", "NOV": "Stadtrepublik",
    "TUS": "Stadtrepublik", "SWI": "Eidgenossenschaft", "HAB": "Erzherzogtum", "BUR": "Herzogtum", "MLO": "Herzogtum",
    "SAV": "Herzogtum", "RUS": "Großfürstentum", "LIT": "Großfürstentum", "CRI": "Khanat", "KAZ": "Khanat",
    "BYZ": "Kaiserreich", "KOL": "Kurfürstliches Erzstift", "PAL": "Kurfürstentum", "SAX": "Kurfürstentum",
    "BRA": "Kurfürstentum", "NUR": "Freie Reichsstadt", "BRI": "Herzogtum", "BAV": "Herzogtum",
    "MAM": "Sultanat", "TUN": "Sultanat", "TLE": "Sultanat", "MOR": "Sultanat", "KNI": "Ordensstaat", "TRE": "Kaiserreich",
    "KAR": "Beylik", "CND": "Beylik", "DUL": "Beylik", "AKK": "Stammesföderation", "QAR": "Stammesföderation",
    "CIR": "Stammesföderation",
    "ETH": "Kaiserreich", "SAF": "Theokratie", "HJZ": "Theokratie", "TIM": "Sultanat", "HOR": "Sultanat",
    "YEM": "Sultanat", "ADA": "Sultanat", "MAZ": "Sultanat",
    "NED": "Kaufmannsrepublik",
    "MNG": "Kaiserreich", "ASH": "Shogunat", "INC": "Kaiserreich", "MGL": "Khanat", "AZT": "Stammesföderation",
    "MLC": "Sultanat", "MAL": "Kaiserreich",
}

# Every form of government has a small, permanent trade-off (part of the "gov" bonus source).
# Ruler and heir traits: (id, name, weight, effects). A ruler has at most one; it counts as a gov source.
TRAITS = [
    ("baumeister", "Baumeister", 3, {"build_cost": -0.1}),
    ("feldherr", "Feldherr", 3, {"combat": 0.05, "army_power": 0.05}),
    ("kaufmann", "Kaufmannsgeist", 3, {"trade": 0.1}),
    ("fromm", "Fromm", 3, {"conversion": 0.25, "estate_klerus": 5}),
    ("diplomat", "Geschickter Diplomat", 3, {"ae_gen": -0.1, "ae_decay": 0.1}),
    ("sparsam", "Sparsam", 3, {"maintenance": -0.05, "income": 0.02}),
    ("gelehrt", "Gelehrt", 3, {"tech_cost": -0.05}),
    ("gerecht", "Gerecht", 3, {"unrest": -0.5}),
    ("leutselig", "Leutselig", 3, {"estate_buerger": 5, "estate_adel": 5}),
    ("prunk", "Prunksüchtig", 2, {"prestige": 1, "income": -0.03}),
    ("grausam", "Grausam", 2, {"unrest": 0.5, "coring": -0.15}),
    ("zaghaft", "Zaghaft", 2, {"combat": -0.03, "ae_gen": -0.05}),
    ("verschwender", "Verschwender", 2, {"income": -0.05, "estate_adel": 5}),
    ("misstrauisch", "Misstrauisch", 2, {"estate_adel": -5, "unrest": -0.25}),
]

FORM_EFFECTS = {
    "Feudalmonarchie": {"manpower": 0.1, "estate_adel": 5},
    "Wahlmonarchie": {"dip": 0.5, "estate_adel": 15, "tax": -0.05},
    "Kaufmannsrepublik": {"trade": 0.15, "estate_buerger": 10, "manpower": -0.1},
    "Stadtrepublik": {"trade": 0.1, "production": 0.05, "force_limit": -1},
    "Städtebund": {"trade": 0.15, "estate_buerger": 10, "force_limit": -2},
    "Eidgenossenschaft": {"combat": 0.05, "manpower": 0.15, "trade": -0.05},
    "Freie Reichsstadt": {"production": 0.1, "estate_buerger": 10, "force_limit": -1},
    "Theokratie": {"conversion": 0.5, "estate_klerus": 10, "manpower": -0.1},
    "Ordensstaat": {"combat": 0.05, "estate_klerus": 5, "tax": -0.05},
    "Kurfürstliches Erzstift": {"conversion": 0.25, "estate_klerus": 10, "force_limit": -1},
    "Sultanat": {"force_limit": 2, "manpower": 0.1, "estate_adel": -5},
    "Beylik": {"manpower": 0.1, "army_power_regen": 0.1, "tax": -0.05},
    "Stammesföderation": {"manpower": 0.15, "army_power_regen": 0.1, "tax": -0.1},
    "Khanat": {"army_power_regen": 0.2, "manpower": 0.1, "tax": -0.1},
    "Kaiserreich": {"prestige": 0.5, "adm": 0.5, "unrest": 0.25},
    "Shogunat": {"combat": 0.05, "army_power": 0.05, "estate_adel": 10, "unrest": 0.25},
    "Erzherzogtum": {"dip": 0.5, "estate_adel": 5},
    "Herzogtum": {"tax": 0.05, "estate_adel": 5},
    "Großfürstentum": {"manpower": 0.15, "tech_cost": 0.03},
    "Kurfürstentum": {"prestige": 0.25, "tax": 0.05, "estate_adel": 5},
    "Absolute Monarchie": {"adm": 0.5, "tax": 0.1, "estate_adel": -10, "unrest": 0.25},
}

# Changing the form of government (government.gd form_change_*): families, and which family may switch to what.
FORM_FAMILY = {
    "monarchie": ["Feudalmonarchie", "Wahlmonarchie", "Kaiserreich", "Erzherzogtum", "Herzogtum", "Großfürstentum",
                  "Kurfürstentum", "Sultanat", "Absolute Monarchie", "Shogunat"],
    "republik": ["Kaufmannsrepublik", "Stadtrepublik", "Städtebund", "Eidgenossenschaft", "Freie Reichsstadt"],
    "kirche": ["Theokratie", "Ordensstaat", "Kurfürstliches Erzstift"],
    "stamm": ["Beylik", "Stammesföderation", "Khanat"],
}
# (target form, families allowed to switch to it, from year, text[, min provinces])
FORM_CHANGES = [
    ("Feudalmonarchie", ["monarchie", "stamm"], 1444, "Der Adel trägt die Krone, die Krone schützt den Adel."),
    ("Wahlmonarchie", ["monarchie"], 1444, "Die Großen des Reiches wählen den König. Mehr Mitsprache, weniger Steuern."),
    ("Absolute Monarchie", ["monarchie"], 1580, "Der Herrscher regiert ohne Stände: mehr Steuern und Verwaltung, der Adel grollt.", 10),
    ("Kaufmannsrepublik", ["republik"], 1444, "Die reichen Handelshäuser lenken den Staat."),
    ("Stadtrepublik", ["republik"], 1444, "Räte und Zünfte regieren gemeinsam."),
    ("Theokratie", ["kirche"], 1444, "Die Kirche regiert unmittelbar."),
    ("Stammesföderation", ["stamm"], 1444, "Die Stämme regieren sich selbst, vereint im Krieg."),
    ("Khanat", ["stamm"], 1444, "Ein Khan herrscht über die Reiterheere."),
]



# Short flavour line per advisor, ruler trait, law and reform group (shown under the name in the UI).
FLAVOUR = {
    # playable since v1.0
    "por_henrique": "Der Infant schickt Jahr für Jahr Karavellen weiter nach Süden.",
    "por_gama": "Hat den Seeweg nach Indien gefunden und kennt jede Küste.",
    "por_albuquerque": "Eroberer von Goa, Malakka und Hormus.",
    "ven_foscari": "Der Doge, der Venedig zur Macht auf dem Festland machte.",
    "ven_colleoni": "Condottiere im Dienst der Republik, später in Bronze gegossen.",
    "ven_aldus": "Drucker der schönsten Bücher Europas.",
    "hun_hunyadi": "Der Türkenschreck, Sieger von Belgrad.",
    "hun_vitez": "Humanist, Erzbischof und Erzieher des jungen Königs.",
    "hun_kinizsi": "Ein Müllerssohn, der mit zwei Türken unter den Armen tanzte.",
    "mam_qaitbay": "Baut Festungen an der Küste und Moscheen in Kairo.",
    "mam_suyuti": "Gelehrter mit Hunderten von Büchern.",
    "mam_yashbak": "Erfahrener Unterhändler an der Nordgrenze.",
    "qar_pir_budaq": "Sohn des Schahs, ein Feldherr mit eigenem Kopf.",
    "qar_tabrizi": "Seine Schrift schmückt die Blaue Moschee von Täbris.",
    "qar_wazir": "Hält die Stämme mit Geschenken bei Laune.",
    "eth_zara": "Ein strenger Abt, der die Kirche des Hochlands ordnet.",
    "eth_eleni": "Kaiserin und Regentin, sie schreibt Briefe nach Lissabon.",
    "eth_dawit": "Feldherr der Grenzmarken gegen Adal.",
    "ned_oldenbarnevelt": "Landesadvokat von Holland, der die Republik der Generalstaaten zusammenhält.",
    "ned_grotius": "Gelehrter des Völkerrechts: das Meer gehört allen, und wer mit Holland handelt, soll Frieden haben.",
    "ned_piet_hein": "Der Admiral, der die spanische Silberflotte kaperte.",
    "mng_yu_qian": "Der Minister, der nach Tumu Peking hielt, als der Kaiser in Gefangenschaft war.",
    "mng_zhang_juzheng": "Großsekretär und Erzieher des jungen Kaisers: er lässt das Land vermessen und die Steuern in Silber erheben.",
    "mng_qi_jiguang": "Er drillt Bauern zu Soldaten und vertreibt die Wokou von der Küste.",
    "mng_xu_guangqi": "Gelehrter und Freund der Jesuiten: er übersetzt Euklid und schreibt über Ackerbau.",
    "ash_katsumoto": "Kanrei des Shōgun und Herr der Hosokawa. Er hält den Hof, solange er lebt.",
    "ash_ikkyu": "Ein exzentrischer Zen-Mönch, Dichter und Spötter der Mächtigen.",
    "ash_rikyu": "Der Teemeister aus Sakai: Schlichtheit als höchste Kunst.",
    "ash_hideyoshi": "Ein Bauernsohn, der vom Sandalenträger zum Feldherrn aufsteigt.",
    "inc_tupac": "Der Sohn Pachacútecs führt das Heer bis nach Quito und Chile.",
    "inc_capac_yupanqui": "Bruder des Inka und Eroberer des Nordens. Zu erfolgreich für manchen am Hof.",
    "inc_quipucamayoc": "Er liest die Knotenschnüre wie andere Bücher.",
    "inc_willaq_umu": "Der Hohepriester des Sonnentempels Coricancha.",
    "lit_gostautas": "Der Woiwode von Wilna regiert das Großfürstentum, während der König in Krakau sitzt.",
    "lit_ostrogski": "Großhetman, Sieger von Orscha, ein orthodoxer Fürst im Dienst des katholischen Großfürsten.",
    "lit_radziwill": "Der mächtigste Magnat Litauens, Kanzler und Calvinist.",
    "lit_sapieha": "Kanzler und Verfasser des dritten Litauischen Statuts.",
    "mgl_mandukhai": "Die Königin, die selbst in die Schlacht reitet und die Mongolen wieder eint.",
    "mgl_altan": "Der Herr der Tümed, der Peking belagert und dann Pferdemärkte aushandelt.",
    "mgl_sonam": "Der Lama, dem Altan Khan den Titel Dalai Lama gab.",
    "mgl_zanabazar": "Mönche und Schreiber, die tibetische Bücher ins Mongolische übertragen.",
    "azt_tlacaelel": "Der Cihuacóatl hinter drei Herrschern: er schreibt die Geschichte der Mexica neu.",
    "azt_nezahualcoyotl": "Dichter, Baumeister und König von Texcoco, Verbündeter im Dreibund.",
    "azt_ahuitzotl": "Der Herrscher, der das Reich bis an die Grenze Guatemalas ausdehnt.",
    "mlc_tun_perak": "Der Bendahara, der vier Sultanen diente und Malakka groß machte.",
    "mlc_hang_tuah": "Der Laksamana, Admiral und Held unzähliger Legenden.",
    "mlc_syahbandar": "Ein Hafenmeister aus Gujarat, der jede Sprache des Hafens spricht.",
    "mal_griot": "Er kennt die Geschichte jedes Clans bis zu Sundiata zurück.",
    "mal_qadi": "Der Richter von Timbuktu, Gelehrter der Sankore-Moschee.",
    "mal_farin": "Ein Statthalter des Westens mit eigener Reiterei.",
    # advisors
    "kaemmerer": "Zählt jede Münze zweimal, bevor sie die Schatzkammer verlässt.",
    "steuermeister": "Holt aus jedem Dorf das Letzte heraus. Die Bürger fluchen.",
    "baumeister": "Plant Brücken, Mauern und Paläste günstiger als jeder Zunftmeister.",
    "gelehrter": "Liest Griechisch, rechnet mit arabischen Ziffern und korrespondiert mit halb Europa.",
    "landvogt": "Reitet durchs Land, schlichtet Streit und hängt Räuber.",
    "reformer": "Will alles neu ordnen, sofort. Der alte Adel hasst ihn.",
    "zeremonienmeister": "Ein Fest, ein Turnier, ein Einzug: Glanz ist auch Politik.",
    "gesandter": "Kennt jeden Hof und lässt alte Kränkungen vergessen.",
    "meisterspion": "Was im Ausland geflüstert wird, liegt am Abend auf deinem Tisch.",
    "handelsherr": "Hat Kontore in jedem Hafen und Freunde in jeder Gilde.",
    "hofprediger": "Seine Predigten füllen die Kirchen und beruhigen die Zweifler.",
    "eiferer": "Brennt für den wahren Glauben. Neues Wissen ist ihm verdächtig.",
    "feldhauptmann": "Hat mehr Schlachten gesehen als Kirchen von innen.",
    "zeugmeister": "Kanonen, Pulver, Leitern: Er bricht jede Mauer.",
    "werbeoffizier": "Trommeln auf dem Marktplatz, Handgeld für jeden Freiwilligen.",
    "quartiermeister": "Brot, Stiefel und Sold kommen pünktlich an.",
    "drillmeister": "Exerzieren bis zum Umfallen. Seine Regimenter weichen nicht.",
    "kriegstreiber": "Sieht überall Feinde und will sie alle schlagen.",
    "fra_coeur": "Der reichste Kaufmann Frankreichs finanziert die Krone.",
    "fra_bureau": "Der Meister der Artillerie, dessen Kanonen den Hundertjährigen Krieg beendeten.",
    "fra_sully": "Ordnet die Finanzen nach den Religionskriegen.",
    "fra_richelieu": "Der rote Kardinal: Staatsräson über alles.",
    "eng_suffolk": "Verhandelt Frieden und Heiraten mit Frankreich, nicht immer zum Dank der Lords.",
    "eng_cromwell": "Schafft Klöster ab und baut eine moderne Verwaltung.",
    "eng_cecil": "Der treue Staatssekretär einer langen Regierung.",
    "eng_walsingham": "Elisabeths Spionagemeister: Kein Komplott bleibt geheim.",
    "spa_luna": "Mächtiger Günstling des Königs, gefürchtet vom Adel.",
    "spa_cisneros": "Kardinal, Reformer und Gründer einer Universität.",
    "spa_cordoba": "El Gran Capitán: Er erfand die spanische Infanterie neu.",
    "spa_olivares": "Will ein Weltreich mit vereinter Kraft. Die Provinzen murren.",
    "boh_podiebrad": "Der Landesverweser, der selbst König wurde.",
    "boh_rozmital": "Oberster Burggraf, ein Meister der Landesfinanzen.",
    "boh_rosenberg": "Mächtigster Herr Böhmens, ein Vermittler zwischen den Lagern.",
    "hab_piccolomini": "Humanist und Diplomat am Kaiserhof, später Papst.",
    "hab_salm": "Verteidiger Wiens gegen die Osmanen.",
    "hab_wallenstein": "Stellt dem Kaiser ganze Armeen auf, auf eigene Rechnung.",
    "rus_kholmsky": "Moskaus erfolgreichster Feldherr seiner Zeit.",
    "rus_adashev": "Reformer am Hof des jungen Zaren.",
    "rus_godunov": "Schwager des Zaren, klug, reich und ehrgeizig.",
    "nap_petrucci": "Königlicher Sekretär, der die Kassen Neapels füllt.",
    "nap_pontano": "Dichter, Humanist und Staatsmann.",
    "nap_toledo": "Vizekönig mit harter Hand: Ordnung in Stadt und Land.",
    "tur_candarli": "Großwesir aus alter Familie, vorsichtig mit Kriegen.",
    "tur_ibrahim": "Freund des Sultans und gewandter Unterhändler.",
    "tur_sinan": "Der größte Baumeister des Reiches.",
    "tur_sokollu": "Großwesir unter drei Sultanen, Herr der Verwaltung.",
    "pol_olesnicki": "Bischof und Staatsmann, der eigentliche Lenker des Reiches.",
    "pol_zamoyski": "Kanzler und Hetman zugleich.",
    "pol_zolkiewski": "Hetman, dessen Reiter Moskau erreichten.",
    "bur_rolin": "Kanzler des Herzogs und Stifter des Hospitals von Beaune.",
    "bur_croy": "Erster Kammerherr, mit Freunden in Paris.",
    "bur_marche": "Zeremonienmeister des prächtigsten Hofes Europas.",
    # ruler traits
    "t:baumeister": "Lässt bauen, wo andere nur planen.",
    "t:feldherr": "Führt seine Truppen selbst ins Feld.",
    "t:kaufmann": "Versteht Märkte besser als Mönche.",
    "t:fromm": "Betet täglich und stiftet Kirchen.",
    "t:diplomat": "Gewinnt Freunde mit Worten statt Waffen.",
    "t:sparsam": "Kein Fest zu viel, kein Taler verschwendet.",
    "t:gelehrt": "Fördert Gelehrte und liest selbst.",
    "t:gerecht": "Sein Urteil gilt für Bauer und Fürst gleich.",
    "t:leutselig": "Plaudert mit jedem, Adel und Bürger lieben ihn.",
    "t:prunk": "Seide, Gold und Feste, solange die Kasse reicht.",
    "t:grausam": "Herrscht mit Furcht. Eroberte fügen sich, aber murren.",
    "t:zaghaft": "Zögert lieber, als etwas zu wagen.",
    "t:verschwender": "Beschenkt den Adel mit vollen Händen.",
    "t:misstrauisch": "Sieht überall Verrat, vor allem beim Adel.",
    # law groups and reform tiers
    "l:wirtschaft": "Wovon das Land lebt: Bauern, Städte oder Krieg.",
    "l:heer": "Wer kämpft für die Krone, und wer bezahlt ihn.",
    "l:staat": "Wie viel Macht beim Herrscher liegt und wie viel bei den Ständen.",
    "l:kirche": "Glaube, Toleranz und der Besitz der Kirche.",
    "l:aussen": "Wie dein Reich der Welt begegnet.",
    "r:grundlage": "Worauf die Krone ihre Macht stützt.",
    "r:verwaltung": "Wer im Land regiert, wenn der Herrscher fern ist.",
    "r:heerwesen": "Wie Truppen geworben, geführt und versorgt werden.",
    "r:staatsidee": "Warum der Staat überhaupt besteht.",
    "r:herrschaft": "Die letzte Frage: Wer hat das letzte Wort?",
}

TECH_FLAVOUR = {
    "adm_kanzlei": "Schreiber, Siegel und Register: Der Hof weiß endlich, was er besitzt.",
    "adm_landvoegte": "Königliche Beamte sprechen Recht, wo früher nur der Grundherr galt.",
    "adm_kataster": "Jedes Feld vermessen, jede Abgabe verzeichnet.",
    "adm_gerichte": "Ein oberstes Gericht für das ganze Reich.",
    "adm_beamte": "Diener des Staates statt Diener eines Herrn.",
    "adm_intendanten": "Vertraute der Krone überwachen die Provinzen.",
    "adm_kameral": "Die Lehre vom gut verwalteten Staatshaushalt.",
    "adm_policey": "Ordnungen für Markt, Bauten und gute Sitten.",
    "adm_absolut": "Alle Fäden laufen beim Herrscher zusammen.",
    "adm_kabinett": "Wenige Minister entscheiden, schnell und im Geheimen.",
    "adm_zuenfte": "Zünfte regeln Lehre, Preise und Qualität.",
    "adm_muehlen": "Wasserkraft mahlt Korn, walkt Tuch und hämmert Eisen.",
    "adm_saigerhuetten": "Neue Hütten trennen Silber aus dem Kupfererz.",
    "adm_baukunst": "Kuppeln, Säulen und Proportion nach antikem Vorbild.",
    "adm_verlag": "Kaufleute geben Rohstoffe aus und holen Waren ab.",
    "adm_kanaele": "Schleusen bringen Schiffe über Hügel und Wasserscheiden.",
    "adm_manufaktur": "Viele Hände unter einem Dach, jede mit einem Handgriff.",
    "adm_polder": "Deiche und Pumpen ringen dem Meer neues Land ab.",
    "adm_merkantil": "Mehr verkaufen als kaufen: So wird ein Land reich.",
    "adm_colbert": "Der Staat fördert Gewerbe, Zölle schützen sie.",
    "adm_universitaet": "Hohe Schulen bilden Juristen, Ärzte und Theologen.",
    "adm_buchdruck": "Bewegliche Lettern: Bücher für viele statt für wenige.",
    "adm_humanismus": "Zurück zu den Quellen der Antike.",
    "adm_kirchenreform": "Konzile und Reformer wollen die Kirche erneuern.",
    "adm_akademien": "Gelehrte treffen sich, streiten und veröffentlichen.",
    "adm_vermessung": "Genaue Karten zeigen, was das Reich wirklich umfasst.",
    "adm_naturphil": "Die Welt wird beobachtet, nicht nur gedeutet.",
    "adm_wissenschaft": "Experiment und Mathematik erklären den Himmel und die Erde.",
    "adm_aufklaerung": "Die Vernunft soll Staat und Gesellschaft leiten.",
    "adm_akademie": "Eine königliche Akademie bündelt das Wissen des Landes.",
    "dip_gesandte": "Botschafter bleiben dauerhaft an fremden Höfen.",
    "dip_heraldik": "Wappen, Turniere und Ehre ordnen den Adel Europas.",
    "dip_vertraege": "Verträge mit festen Formen werden verlässlich.",
    "dip_zeremoniell": "Wer wo steht und wer zuerst spricht, ist hohe Politik.",
    "dip_kabinett": "Briefe werden geöffnet, Chiffren geknackt.",
    "dip_heiratspolitik": "Andere führen Kriege, du heiratest.",
    "dip_kongresse": "Gesandte vieler Mächte verhandeln an einem Tisch.",
    "dip_dienst": "Ein geschulter Dienst ersetzt Günstlinge und Zufall.",
    "dip_gleichgewicht": "Keine Macht darf zu stark werden.",
    "dip_westfalen": "Souveräne Staaten erkennen einander als gleich an.",
    "dip_messen": "Große Messen ziehen Händler aus ganz Europa an.",
    "dip_wechsel": "Ein Stück Papier ersetzt die Truhe voll Silber.",
    "dip_gilden": "Kaufleute schließen sich zusammen und teilen das Risiko.",
    "dip_karavellen": "Wendige Schiffe, die gegen den Wind kreuzen können.",
    "dip_boersen": "Täglicher Handel mit Waren, Wechseln und Anteilen.",
    "dip_girobanken": "Bezahlen durch Umbuchen statt durch Münzen.",
    "dip_aktien": "Viele Anteilseigner tragen große Unternehmen gemeinsam.",
    "dip_fernhandel": "Gewürze, Seide und Silber über Ozeane hinweg.",
    "dip_handelsbilanz": "Zahlen zeigen, ob Gold ins Land fließt oder hinaus.",
    "dip_ostindien": "Kompanien mit eigenen Schiffen, Festungen und Soldaten.",
    "dip_lehnsrecht": "Treue gegen Land: die alte Ordnung der Herrschaft.",
    "dip_staende": "Adel, Klerus und Städte beraten mit dem Herrscher.",
    "dip_privilegien": "Freie Städte zahlen gern, wenn man ihre Rechte achtet.",
    "dip_personalunion": "Ein Herrscher, mehrere Kronen, viele Empfindlichkeiten.",
    "dip_statthalter": "Statthalter regieren ferne Länder im Namen der Krone.",
    "dip_religionsfrieden": "Nach Jahrzehnten des Glaubenskriegs: leben und leben lassen.",
    "dip_kammergericht": "Streit unter Fürsten wird vor Gericht statt im Feld entschieden.",
    "dip_flugschriften": "Gedruckte Blätter tragen Meinungen in jede Schenke.",
    "dip_staatsraison": "Was dem Staat nützt, ist gerechtfertigt.",
    "dip_souveraenitaet": "Über dem Herrscher steht niemand.",
    "mil_pikenhaufen": "Ein Wald aus Spießen hält jede Reiterei auf.",
    "mil_ordonnanz": "Bezahlte Reiterkompanien stehen jederzeit bereit.",
    "mil_arkebusiere": "Das Feuerrohr macht den Bauern zum Ritterschreck.",
    "mil_gevierthaufen": "Pikeniere und Schützen in einem großen Viereck.",
    "mil_pistoliere": "Reiter feuern im Vorbeireiten und schwenken ab.",
    "mil_exerzieren": "Jeder Handgriff wird geübt, bis er sitzt.",
    "mil_salven": "Glied um Glied feuert, ohne Pause.",
    "mil_brigade": "Kleinere, bewegliche Verbände mit leichten Kanonen.",
    "mil_lineartaktik": "Lange Linien, maximale Feuerkraft.",
    "mil_bajonett": "Die Muskete wird zugleich zum Spieß.",
    "mil_bombarden": "Riesige Rohre, die Steinkugeln gegen Mauern schleudern.",
    "mil_feldgeschuetze": "Kanonen, die mit der Armee marschieren.",
    "mil_bastionen": "Spitze Bollwerke decken jede Mauer mit Kreuzfeuer.",
    "mil_minen": "Unter der Mauer graben, Pulver legen, warten.",
    "mil_trace_italienne": "Niedrige, dicke Wälle trotzen jeder Kanone.",
    "mil_bronzeguss": "Leichtere, sicherere Geschütze aus Bronze.",
    "mil_moerser": "Steilfeuer über die Mauer hinweg.",
    "mil_ingenieure": "Fachleute für Gräben, Brücken und Belagerungen.",
    "mil_sternfestungen": "Festungen in Sternform ohne toten Winkel.",
    "mil_vauban": "Belagern und Befestigen nach festen Regeln.",
    "mil_lehnsaufgebot": "Vasallen folgen dem Ruf ihres Herrn in den Krieg.",
    "mil_soldwesen": "Wer zahlt, bekommt Soldaten.",
    "mil_landsknechte": "Söldner mit Pluderhosen, Spießen und schlechtem Ruf.",
    "mil_magazine": "Vorratslager entlang der Marschwege.",
    "mil_musterrollen": "Listen zeigen, wer dienen kann und wer gedient hat.",
    "mil_kriegskanzlei": "Eine Behörde nur für den Krieg.",
    "mil_garnisonen": "Truppen bleiben auch im Frieden unter Waffen.",
    "mil_kasernen": "Soldaten wohnen nicht mehr bei den Bürgern.",
    "mil_stehendes_heer": "Ein Heer, das nie aufgelöst wird.",
    "mil_kommissariat": "Ein Generalstab plant die Feldzüge, Beamte organisieren Sold, Nachschub und Aushebung. Neue Generäle beginnen eine Stufe höher.",
}

def build():
    nations = json.load(open(os.path.join(ROOT, "data/nations.json")))
    techs = []
    branches = []
    ids = set()
    for cat, brs in TREE.items():
        for bid, bname, lst in brs:
            assert len(lst) == len(BRANCH_YEARS), bid
            branches.append({"id": bid, "cat": cat, "name": bname})
            prev = ""
            for i, (tid, name, eff) in enumerate(lst):
                assert tid not in ids, tid
                ids.add(tid)
                t = {"id": tid, "cat": cat, "branch": bid, "name": name, "year": BRANCH_YEARS[i], "effects": eff, "text": TECH_FLAVOUR[tid]}
                if prev:
                    t["req"] = [prev]
                techs.append(t)
                prev = tid
    special = []
    for tag, lst in SPECIAL.items():
        assert nations[tag].get("playable"), tag
        for tid, cat, name, year, req, eff, text in lst:
            assert req in ids, req
            assert tid not in ids, tid
            ids.add(tid)
            special.append({"id": tid, "tag": tag, "cat": cat, "name": name, "year": year, "req": [req], "effects": eff, "text": text})
    for tag in nations:
        if nations[tag].get("playable"):
            assert tag in SPECIAL, "special techs missing for " + tag
    out = {"_doc": "Generated by tools/content/tech_gov.py, edit there.", "early_years": 20, "ahead_years": 15, "ahead_penalty": 0.05, "ai_ahead_reserve": 0.5, "spread_max": 0.3, "spread_factor": 0.5,
           "branches": branches, "techs": techs, "special": special}
    json.dump(out, open(os.path.join(ROOT, "data/techs.json"), "w"), ensure_ascii=False, indent=1)

    adv = [{"id": a, "name": n, "type": t, "effects": e, "text": FLAVOUR[a]} for a, n, t, e in ADVISORS]
    for a, tag, n, t, y0, y1, e in NATIONAL_ADVISORS:
        assert tag in nations, tag
        adv.append({"id": a, "tag": tag, "name": n, "type": t, "from": y0, "to": y1, "effects": e, "text": FLAVOUR[a]})
    comp = [{"id": c, "name": n, "year": y, "effects": e, "text": tx} for c, n, y, e, tx in COMPANIES]
    for c, tag, n, y, e, tx in NATIONAL_COMPANIES:
        comp.append({"id": c, "tag": tag, "name": n, "year": y, "effects": e, "text": tx})
    laws = []
    for lid, name, power, opts in LAWS:
        lo = []
        for oid, oname, req, eff, tx in opts:
            assert req == "" or req in ids, req
            o = {"id": oid, "name": oname, "effects": eff, "text": tx}
            if req:
                o["req"] = req
            lo.append(o)
        laws.append({"id": lid, "name": name, "power": power, "text": FLAVOUR["l:" + lid], "options": lo})
    for f in ["Kaufmannsrepublik", "Stadtrepublik", "Städtebund", "Theokratie", "Ordensstaat", "Wahlmonarchie"]:
        assert f in FORM_EFFECTS, f
    for t in GOV_FORMS:
        assert t == "default" or t in nations, t
        assert GOV_FORMS[t] in FORM_EFFECTS, GOV_FORMS[t]
    fams = [f for v in FORM_FAMILY.values() for f in v]
    assert sorted(fams) == sorted(FORM_EFFECTS), set(FORM_EFFECTS) ^ set(fams)
    for f, frm, y, tx, *_ in FORM_CHANGES:
        assert f in FORM_EFFECTS and all(x in FORM_FAMILY for x in frm), f
    gov = {"_doc": "Generated by tools/content/tech_gov.py, edit there.",
           "advisor_slots": 3, "advisor_cost": 75, "advisor_max_skill": 3, "advisor_skill_step": 0.5,
           "advisor_promote_mult": 1.5, "advisor_retire_years": 20, "advisor_retire_chance": 0.15,
           "traits": [{"id": i, "name": nm, "weight": w, "effects": e, "text": FLAVOUR["t:" + i]} for i, nm, w, e in TRAITS], "trait_none_chance": 0.2,
           "heir_edu_cost": 60, "heir_edu_step": 0.5, "ai_heir_share": 0.6, "heir_disinherit_prestige": 25, "heir_disinherit_years": 10,
           "heir_start_age_max": 12, "regency_age": 15,
           "regency_effects": {"estate_adel": 10, "unrest": 0.5, "prestige": -1, "ae_gen": 0.1},
           "elective_forms": ["Kaufmannsrepublik", "Stadtrepublik", "Städtebund", "Theokratie", "Ordensstaat", "Wahlmonarchie"],
           "ai_promote_chance": 0.3, "company_slots": 2,
           "company_base_gold": 175, "company_year_scale": 0.01, "company_income_share": 0.03,
           "invest_max_level": 5, "invest_step": 0.5, "invest_cost_mult": 0.5,
           "estate_drift": 0.03, "estate_loyal": 65, "estate_angry": 30, "estate_crisis": 25,
           "estate_crisis_chance": 0.35, "estate_crisis_years": 4, "concession_months": 6, "concession_min_gold": 30,
           "concession_amount": 20, "concession_cooldown_years": 5,
           "estates": [{"id": i, "name": nm, "text": tx, "loyal": lo, "angry": an} for i, nm, tx, lo, an in ESTATES],
           "estate_events": [{"id": "estate_crisis_" + k, "title": v[0], "text": v[1], "image": v[2],
                              "options": [{"text": t, "effects": e} for t, e in v[3]]} for k, v in ESTATE_EVENTS.items()],
           "budget": BUDGET,
           "budget_default": 2,
           # pool = base + rank + adm techs / per_adm_tech + (tax step - 2); point k of a post gives curve[k-1] x effects
           "budget_points": {"base": 6, "per_rank": 1, "per_adm_tech": 4, "max_per_post": 4,
                             "buy_max": 2, "buy_mana": 1.0, "buy_gold_min": 60, "buy_gold_months": 6},
           "budget_curve": [1.0, 0.8, 0.6, 0.4],
           "reforms": [{"id": i, "name": nm, "year": y, "text": FLAVOUR["r:" + i], "options": [{"id": oi, "name": on, "effects": oe, "text": ot}
                                                                for oi, on, oe, ot in opts]} for i, nm, y, opts in REFORMS],
           "reform_cost": 100, "reform_cost_step": 50, "reform_change_years": 25,
           "empire": {"authority_start": 10, "authority_max": 150, "authority_base": 2.0, "authority_per_member": 0.15,
                      "authority_member_war": 3.0, "authority_new_emperor": 0.75,
                      "reforms": [{"id": i, "name": nm, "year": y, "cost": c, "emperor": ee, "members": me, "text": tx}
                                  for i, nm, y, c, ee, me, tx in EMPIRE_REFORMS]},
           "ages": [{"id": i, "name": nm, "from": y0, "to": y1,
                     "goals": [{"id": gi, "name": gn, "text": gt, "cond": gc, "reward": gr} for gi, gn, gt, gc, gr in goals],
                     "triumph": {"name": tr[0], "reward": tr[1]}} for i, nm, y0, y1, goals, tr in AGES],
           "age_triumph_goals": 2,
           "law_cost": 60, "law_cooldown_years": 10, "forms": GOV_FORMS, "form_effects": FORM_EFFECTS,
           "form_family": FORM_FAMILY, "form_changes": [{"form": c[0], "from": c[1], "year": c[2], "text": c[3], "min_provinces": c[4] if len(c) > 4 else 0}
                            for c in FORM_CHANGES],
           "ai_keep_forms": ["Sultanat", "Kaiserreich", "Kurfürstentum", "Erzherzogtum", "Kurfürstliches Erzstift",
                             "Eidgenossenschaft", "Freie Reichsstadt", "Ordensstaat"], "ai_form_chance": 0.1,
           "form_change_cost": 250, "form_change_prestige": 20, "form_change_years": 40,
           "advisors": adv, "companies": comp, "laws": laws}
    json.dump(gov, open(os.path.join(ROOT, "data/government.json"), "w"), ensure_ascii=False, indent=1)
    print("techs %d + %d special, advisors %d, companies %d, laws %d" % (len(techs), len(special), len(adv), len(comp), len(laws)))


if __name__ == "__main__":
    build()
