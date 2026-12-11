# Nädal 5 – Marketing Dashboard (roll B)

**DACA Andmeanalüütiku Karjäärikiirendi · UrbanStyle juhtum · grupitöö N05**

## Kontekst

UrbanStyle'i juhtkond vajab samadest andmetest erinevaid vaateid. Meeskonnas tegi iga liige dashboardi ühele stakeholderile ning lõpuks pandi tulemused kokku üheks investori koondvaateks.

Minu roll oli **B – Marketing (Anna Mets, turundusjuht)**.
Anna küsimus: **„Kas turundus töötab?“** – millised müügikanalid toovad kõige rohkem kliente ja müüki ning milline on kliendihankimise muster.

🔗 Meeskonna ühine töö: [Tiimi slaidid](https://docs.google.com/presentation/d/1Ex5p7IgDrlWcLwokShYSm8_TwCn4OjXXnUfHgOiuyrk/edit?usp=sharing)

## Dashboard

![Marketing dashboard](urbanstyle_week5_dashboard_sigrid.jpg)

**Müügiperiood:** 01.01.2023 – 28.02.2025

| Element | Mida näitab |
|---|---|
| KPI: Tulu kokku | 2,91 mln € |
| KPI: Pood vs online | Pood 65%, online 35% kogutulust |
| KPI: Ostnud vs registreerunud | 2551 ostnud, 3150 registreerunud – iga viies pole ostnud |
| Diagramm 1 (virnlint) | Müügikanalite tulukuse vahe 0,89 mln € |
| Diagramm 2 (joon) | Uute klientide arv kuude lõikes – langustrend |
| Diagramm 3 (tulp) | Mitteostnud kliendid registreerumisaasta järgi – 2024 hüpe |

## Peamised leiud

- **Kliendi väärtus:** poe klient toob tulu keskmiselt 835 €, online klient 590 €, seega on poe klient ligi 40% väärtuslikum.
- **Kitsaskoht:** kliendiks registreerumisi tuleb igal aastal juurde, kuid esimese ostuni jõuab neist järjest vähem. Ligi 600 liitunud klienti ei ole ostnud.
- **Üllatus:** pea pooled aastal 2024 liitunutest (293) ei ole veel ostnud. 2023. aastal oli see näitaja 80 klienti ehk umbes 13%.

## Soovitus Annale

Suunata turundus registreerunud, kuid ostuni veel mittejõudnud klientidele, nt esimese ostu sooduspakkumisega 1–2 kuu jooksul peale registreerumist.

## Andmete piirangud

- Müügiandmed algavad 01.01.2023, varasemate ostude ajalugu andmestikus pole. Seetõttu on jaanuari 2023 uute klientide arv (216) paisutatud – varem liitunud kliendid paistavad seal uutena.
- Pärast 28.02.2025 on vaid 32 müügirida (eksikuupäevad), need jäid analüüsist välja.
- 2024. aasta lõpus liitunutel oli enne andmete lõppu ostuks vähe aega.
- Kliente kanalite vahel kokku liita ei saa – osa kliente ostis mõlemas kanalis.
- Registreerumiste (alates 2020) ja esimeste ostude (alates 2023) perioodid ei kattu, seepärast on need eraldi diagrammidel.

## Disainiotsused

- **Paigutus:** KPI-kaardid üleval, diagrammid all, kolm võrdset veergu; kõik mahub ühele ekraanile.
- **Pealkirjad ütlevad järelduse** (Knaflic), nt „Uute klientide arv langustrendis“.
- **Värvid (max 3):** tumesinine #1A1A2E – rõhk; teal #009B8D – teisene; oranž #D9822B – hoiatus (ainult 2024 tulbal, gradient näitab ülejäänud aastaid tagaplaanil).
- **Data-ink ratio:** andmesildid otse diagrammil, üleliigsed teljed ja ruudujooned eemaldatud.
- **Virnlint** kanalite jaoks, sest kanaleid on ainult kaks ja küsimus on osakaal.
- **Joondiagramm** trendi jaoks, y-telg algab nullist.
- **Tingimuslik vormindus** KPI-kaartidel ja tulpdiagrammil.

## Tööriistad

- **SQL:** Supabase (PostgreSQL) – päringud failis [`N05_GT_rollB_muugikanalid.sql`](N05_GT_rollB_muugikanalid.sql)
- **Visualiseerimine:** Power BI Desktop (Track A); andmed otse Supabase'ist ja CSV-eksportidena

## AI kasutamine

Kasutasin Claude'i SQL-päringute vigade leidmiseks, Power BI seadete leidmiseks ning tekstide ja terminite sõnastamisel. Enamiku päringutest kirjutasin AI vihjete abil ise, KPI-päringud koostas AI. Kõik päringud käivitasin ja tulemused kontrollisin ise.

## Failid

- `README.md` – see fail
- `urbanstyle_week5_dashboard_sigrid.jpg` – dashboardi ekraanipilt
- `N05_GT_rollB_muugikanalid.sql` – kõik SQL-päringud koos tulemustega