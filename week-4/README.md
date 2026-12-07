# Nädal 4 – SQL agregatsioon: müügi koondandmed (roll A)

## Kontekst
- UrbanStyle tegevjuht Kristi Tamm  vajab juhatuse koosolekuks koondandmeid: keskmine tellimusväärtus, top kategooriad, müügitrendid  
- Turundusjuht Anna Mets koordineerib: iga domeen (müük, kliendid, inventuur, turundus) peab andma oma koondandmed.

- Meeskond SalesAnalytics jagas tööd rollideks A–D.
- Minu roll oli A: Müügi koondandmed (Sales Aggregation).

## Minu osa
Roll A ülesanne oli koostada Kristile müügistatistika raport: kuu- ja kategooriapõhised koondnumbrid ning kuised trendid (GROUP BY, HAVING, CTE).

Tegin kokku 10 päringut:
- **Müük kuude kaupa** – tellimuste arv, kogukäive ja keskmine tellimus. Juhendi päring andis 21 kuud (sh vigased kuupäevad), seega piirasin perioodi 2024. aastaga (`< '2025-01-01'`).
- **Kontrollpäringud** – 31.12.2024 müükide kellaaeg; kategooriate summa = 12 kuu summa = 1 470 358 €.
- **Müük kategooriate kaupa** – JOIN sales + products, toodete arv, kogumüük, keskmine hind (`unit_price`).
- **HAVING** – kategooriad, mille kogumüük on vähemalt 300 000 €.
- **Kuised trendid CTE-ga** – eelmise kuu käive ja muutus (LAG).
- **Jaanuari võrdlus** – kaks CTE-d, et jaanuar saaks võrdluse detsembriga 2023.
- **Kasvuprotsent** – kuust-kuusse muutus protsentides.
- **Detsembrite võrdlus** – 2024 vs 2023: +41 519 € (+32,2%).

## Peamised leiud
- 2024 kogukäive 1 470 358 €; hooajaline muster: tõus kevadel, stabiilne suvi, kõikuv sügis.
- Parim kuu detsember 170 623 € (+54,3%), halvim jaanuar 85 619 € (−33,7%).
- Detsembri müük kasvas aastaga 32% (+41 519 €).
- Suurima käibega kategooriad: meeste riided 389 739 €, jalanõud 379 576 €, naiste riided 342 065 €.
- Vaatamata Black Fridayle langes novembri müük 13% – kampaaniate mõju vajab promotions-andmeid.
- Andmekvaliteet: juhendi päring andis 21 kuud, kuna andmetes on 32 vigase kuupäevaga müüki (2025-12…2026-06); kasutasin perioodi 2024.

### Kategooriad 2024
| Kategooria | Tooteid | Kogumüük | Keskmine hind |
|---|---|---|---|
| meeste riided | 81 | 389 739 € | 188,99 € |
| jalanõud | 71 | 379 576 € | 219,59 € |
| naiste riided | 68 | 342 065 € | 198,78 € |
| aksessuaarid | 62 | 202 239 € | 126,29 € |
| laste riided | 68 | 156 740 € | 85,45 € |

-  TOP 3 kategooriat 2024: meeste riided 389 739 €, jalanõud 379 576 €, naiste riided 342 065 € – kokku ~76% käibest.

## Fail
- `week4_roll_a_muugi_koondandmed.sql`

## Tiimi ühine töö
[Tiimi koondslaid – UrbanStyle juhatuse koondaruanne (Google Slides)](https://docs.google.com/presentation/d/1YkMrbr_aHex9dxeDiMldX2Ad01wRYJSndMyFpmRTV18/edit?usp=sharing)

## AI kasutamine
Kasutasin Claude'i päringute vigade leidmiseks ja mõistete selgitamiseks:
- **Kuupäeva vahemik:** lõpp kujul `< '2025-01-01'`, mitte `<= '2024-12-31'`, kuna sale_date sisaldab kellaaega.
- **HAVING:** enne kirjutamist küsi, kas grupi kohta huvitab arv (COUNT) või summa (SUM). HAVING-us aliast kasutada ei saa.
- **LAG ja NULL:** esimesel kuul pole eelmist rida. Lahendus oli teine CTE, kuna WHERE töötab enne LAG-i