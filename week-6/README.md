# Nädal 6: Visualiseerimine ja andmelugu

**Grupitöö roll C: Pärnu kaupluse lugu**
Meie meeskond **Sales Analytics** analüüsis UrbanStyle'i 4 müügikohta (Tallinn, Tartu, Pärnu, e-pood). Minu panus: **Pärnu kaupluse dashboard + andmelugu**.

Meeskonna ühisesitlus: [UrbanStyle nädal 6 – Sales Analytics](https://docs.google.com/presentation/d/1pE191GXexfS0DLIuJLM5oUMHfjsYk_DR/edit?usp=sharing&ouid=104536072159857739764&rtpof=true&sd=true)

## Äriküsimus

Kuidas mõjutab hooajalisus Pärnu müüki ja kuidas kasvatada talvemüüki?

**Periood:** 01.01.2023–28.02.2025 · **Andmed:** Supabase (UrbanStyle `sales`, `products`) · **Tööriist:** Power BI

## Dashboard

![Pärnu kaupluse dashboard](urbanstyle_week6_parnu_dashboard_sigrid.jpg)

**Sisu:**
- KPI-d: kogukäive 288 455 €, käive 2024 ▲ +4,3%, osakaal 15%, tellimused 1 056, keskmine ost 273 €
- Kuukäibe trend koos keskmise kuukäibe viitejoonega (11 094 €) ja 2 annotatsiooniga (tipp ja madalseis)
- Hooaegade võrdlus (keskmine kuukäive)
- TOP 5 tooted

## Juhtide kokkuvõte

1. **Käive kasvab aeglaselt:** 2024 +4,3% (139 304 €). Pärnu annab kolme kaupluse tulust 15%.
2. **Tipp on hilissuvi:** august 2024 oli 17 102 € (+54% üle keskmise). Ükski toode ei domineeri, TOP 5 annab kokku 6% käibest.
3. **Talv on nõrk koht:** talvel langeb müük 17% alla keskmise, Tallinnas ja Tartus ainult 7–9%.
4. **Pärnu ostja käib harvem:** 1,42 ostu ostja kohta (Tallinnas 2,12), aga keskmine ost on sama (273 €).

## Andmelugu

Pärnu on UrbanStyle'i väikseim kauplus (15% kaupluste tulust) ja suvekuurordi pood. Andmed näitavad, et suvi on Pärnus sama tugev kui Tallinnas ja Tartus (+24% üle keskmise), aga talv on kaks korda nõrgem: −17%. Pärnu ostja ostab korraga sama palju, kuid käib harvem. Soovitame talvestrateegiat, näiteks püsikliendipakkumisi ja talvekampaaniaid, et suveostjad tuleksid tagasi ka talvel.

## Peamine leid

Ootasin, et suvekuurordis on suvi eriti tugev. Andmetes seda ei olnud: suvi on kõigis poodides umbes sama tugev. **Pärnut eristab nõrk talv, mitte tugev suvi.** Juhendi näide "suvi toodab 60% aastakäibest" ei pea paika, sest Pärnus on see umbes 31%.

## Mida tegin

**SQL (Supabase):** 13 päringut: käive kuude ja aastate kaupa, TOP/BOTTOM kuud, ostjad ja ostusagedus, hooajad (`CASE WHEN`), TOP 5 tooted (`JOIN`).

**Power BI:**
- kalendritabel (`CALENDAR`) ja aastakasv (`SAMEPERIODLASTYEAR`)
- kasvunool ja värv DAX-mõõtudega, tingimuslik vormindus (fx)
- Top N filter
- koondvaate leht slicer'itega (müügikoht, aasta)

**Kontroll:** leidsin, et nädal 5 poe käive oli ~4 225 € liiga suur, sest 20 vigast rida olid dateeritud pärast 28.02.2025. Nädal 6 päringutes on kuupäevafilter.

## Failid

| Fail | Sisu |
|---|---|
| `week6_roll_c_parnu_kauplus.sql` | Kõik SQL päringud koos tulemuste ja tähelepanekutega |
| `urbanstyle_week6_parnu_dashboard_sigrid.jpg` | Pärnu dashboardi ekraanipilt |

## AI kasutamine

Kasutasin Claude'i Power BI sammude juhendamiseks ja DAX-valemite selgitamiseks. AI aitas leida, miks nädal 5 ja 6 numbrid erinesid, aga hooajalisuse leid tuli minu enda hüpoteesist, et suvekuurordis peaks suvi olema tugevam.