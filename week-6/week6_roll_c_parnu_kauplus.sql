-- =============================================
-- Nädal 6 | GT Roll C: Pärnu kaupluse lugu (dashboard + narratiiv)
-- =============================================

-- ÜLESANNE
-- Pärnu kaupluse interaktiivne dashboard koos andmelooga.
-- Pärnu on väikseim kauplus ja tugeva hooajalisusega (suvekuurort).
-- Näita hooajalist mustrit ja selle ärilist tähendust.

-- SISEND: sales, products (Supabase, sama andmestik mis nädal 5 dashboardil)
-- VÄLJUND:
  -- Pärnu dashboard (3–5 diagrammi + KPI-d)
  -- Juhtide kokkuvõte (3–5 peamist järeldust)
  -- Vähemalt 2 annotatsiooni diagrammidel
  -- 1 viitejoon (eesmärk või keskmine)
  -- Andmelugu: 3–4 lauset narratiivina

-- Periood kõigis päringutes: 01.01.2023–28.02.2025 (2025 = ainult jaan–veebr)

-- =============================================
-- 1. KÄIVE
-- =============================================

-- Päring_1
-- Kolme kaupluse (Tallinn, Tartu, Pärnu) kogukäive
SELECT
  SUM(total_price) AS kaive                              -- käive kokku
FROM sales
WHERE store_location IN ('Tallinn', 'Tartu', 'Pärnu')    -- kolm poodi, e-pood välja
  AND sale_date <= '2025-02-28';                         -- müügiperioodi viimane päev
-- Tulemus: 1 898 205,02 €
-- Nädal 5 märkmetes oli poe käive 1 902 430 €. Vahe ~4 200 € (vt kontroll allpool).

-- Päring_2
-- Kaupluste käive kuude kaupa
SELECT
  TO_CHAR(sale_date, 'YYYY-MM') AS kuu,                  -- kuu kuupäevast
  store_location AS kauplus,
  SUM(total_price) AS kaive
FROM sales
WHERE store_location IN ('Tallinn', 'Tartu', 'Pärnu')
  AND sale_date <= '2025-02-28'
GROUP BY kuu, kauplus                                    -- iga kuu ja poe kohta üks rida
ORDER BY kuu, kauplus;
-- Tulemus: 78 rida (26 kuud × 3 poodi)
-- Salvestatud: N06_kaive_kuud_kauplused.csv (Power BI jaoks, repos ei ole)
-- Tähelepanek:
-- Tallinna ja Tartu tipp on detsembris (jõulud), Pärnu tipp augustis.
-- Suhteliselt kõigub Pärnu kõige rohkem (parim kuu ~3× halvim; Tallinn ~2,1×, Tartu ~2,7×).

-- Päring_3
-- Pärnu kaupluse kogukäive
SELECT
  SUM(total_price) AS kaive
FROM sales
WHERE store_location = 'Pärnu'                           -- üks pood: IN ja sulge pole vaja
  AND sale_date <= '2025-02-28';
-- Tulemus: 288 455,42 €

-- Pärnu osakaal kolme kaupluse käibest
SELECT 288455.42 / 1898205.02 * 100;
-- Tulemus: 15,2%
-- (Tallinn 1 089 375 € = 57%, Tartu 520 375 € = 27%)

-- Päring_4
-- Pärnu käive aastate kaupa
SELECT
  EXTRACT(YEAR FROM sale_date) AS aasta,                 -- aasta kuupäevast
  SUM(total_price) AS kaive
FROM sales
WHERE store_location = 'Pärnu'
  AND sale_date <= '2025-02-28'
GROUP BY aasta
ORDER BY aasta;
-- Tulemus:
-- 2023: 133 562,73 €
-- 2024: 139 304,11 €   → kasv +4,3% (139 304,11 / 133 562,73 − 1)
-- 2025 (2 kuud): 15 588,58 €

-- Päring_5
-- Pärnu käive kuude kaupa (joondiagrammi andmed)
SELECT
  TO_CHAR(sale_date, 'YYYY-MM') AS kuu,
  SUM(total_price) AS kaive
FROM sales
WHERE store_location = 'Pärnu'
  AND sale_date <= '2025-02-28'
GROUP BY kuu
ORDER BY kuu;
-- Tulemus: 26 rida
-- Pärnu keskmine kuukäive = 288 455,42 € / 26 kuud ≈ 11 094 € (viitejoon dashboardil)

-- Päring_6
-- Pärnu TOP 3 kuud
SELECT
  TO_CHAR(sale_date, 'YYYY-MM') AS kuu,
  SUM(total_price) AS kaive
FROM sales
WHERE store_location = 'Pärnu'
  AND sale_date <= '2025-02-28'
GROUP BY kuu
ORDER BY kaive DESC                                      -- suurim enne
LIMIT 3;                                                 -- ainult 3 esimest rida
-- Tulemus:
-- 1. 2024-08: 17 101,89 €   (+54% üle keskmise → annotatsioon)
-- 2. 2024-09: 15 444,13 €
-- 3. 2023-08: 15 423,77 €

-- Päring_7
-- Pärnu BOTTOM 3 kuud
SELECT
  TO_CHAR(sale_date, 'YYYY-MM') AS kuu,
  SUM(total_price) AS kaive
FROM sales
WHERE store_location = 'Pärnu'
  AND sale_date <= '2025-02-28'
GROUP BY kuu
ORDER BY kaive                                           -- väikseim enne
LIMIT 3;
-- Tulemus:
-- 1. 2024-01: 5 647,33 €    (−49% alla keskmise → annotatsioon)
-- 2. 2023-10: 6 346,98 €
-- 3. 2025-01: 7 738,41 €

-- =============================================
-- 2. OSTJAD JA OSTUD
-- =============================================

-- Päring_8
-- Ostjate ja ostude arv kaupluste kaupa
SELECT
  store_location AS kauplus,
  COUNT(DISTINCT customer_id) AS ostjaid,                -- iga klient loetakse 1 kord
  COUNT(*) AS oste                                       -- kõik ostud
FROM sales
WHERE store_location IN ('Tallinn', 'Tartu', 'Pärnu')
  AND sale_date <= '2025-02-28'
GROUP BY store_location
ORDER BY ostjaid DESC;
-- Tulemus:
-- Tallinn: 1786 ostjat, 3789 ostu
-- Tartu:   1119 ostjat, 1791 ostu
-- Pärnu:    746 ostjat, 1056 ostu
-- Oste kokku: 3789 + 1791 + 1056 = 6636

-- Päring_9
-- Unikaalsete ostjate koguarv kolmes kaupluses
SELECT COUNT(DISTINCT customer_id) AS poe_ostjaid_kokku
FROM sales
WHERE store_location IN ('Tallinn', 'Tartu', 'Pärnu')
  AND sale_date <= '2025-02-28';
-- Tulemus: 2277
-- NB! Poodide ostjaid (1786 + 1119 + 746) ei tohi liita: sama klient võib osta mitmes poes.

-- Päring_10
-- Kontroll: poemüük pärast perioodi lõppu
SELECT COUNT(*) AS ridu, SUM(total_price) AS kaive
FROM sales
WHERE store_location IN ('Tallinn', 'Tartu', 'Pärnu')
  AND sale_date > '2025-02-28';
-- Tulemus: 20 rida, 4 225,28 €
--
-- KONTROLL (16.12.2026): miks nädal 5 ja nädal 6 numbrid erinevad?
-- Nädal 5 poe käive: 1 902 430,30 € (6656 ostu, 2278 ostjat)
-- Nädal 6 poe käive: 1 898 205,02 € (6636 ostu, 2277 ostjat)
-- Vahe:                  4 225,28 € (20 ostu, 1 ostja)
--
-- Põhjus: andmetes on 20 poe müügirida kuupäevaga PÄRAST 28.02.2025.
-- Need on vigased read (päris müük lõppes veebruaris 2025).
-- Nädal 5 päringus polnud kuupäevafiltrit, nii et need läksid summasse.
-- Nädal 6 päringus on filter sale_date <= '2025-02-28', need jäid välja.
--
-- Järeldus: nädal 6 numbrid on õiged. Nädal 5 oli ~0,2% liiga suur.

-- Päring_11
-- Kaupluste võrdlus mastaapi arvestades
SELECT
  store_location AS kauplus,
  COUNT(DISTINCT customer_id) AS ostjaid,
  COUNT(*) AS oste,
  ROUND(SUM(total_price), 0) AS kaive,
  ROUND(SUM(total_price) / COUNT(DISTINCT customer_id), 0) AS kaive_ostja_kohta,   -- palju üks ostja kokku kulutab
  ROUND(COUNT(*)::numeric / COUNT(DISTINCT customer_id), 2) AS oste_ostja_kohta,    -- mitu korda üks ostja ostab
  ROUND(SUM(total_price) / COUNT(*), 0) AS keskmine_ost                             -- ühe ostu suurus
FROM sales
WHERE store_location IN ('Tallinn', 'Tartu', 'Pärnu')
  AND sale_date <= '2025-02-28'
GROUP BY store_location
ORDER BY kaive DESC;
-- Tulemus:
-- Kauplus | Ostjaid | Oste | Käive       | Käive/ostja | Oste/ostja | Keskmine ost
-- Tallinn | 1786    | 3789 | 1 089 375 € | 610 €       | 2,12       | 288 €
-- Tartu   | 1119    | 1791 |   520 375 € | 465 €       | 1,60       | 291 €
-- Pärnu   |  746    | 1056 |   288 455 € | 387 €       | 1,42       | 273 €
--
-- Tähelepanek:
-- Ühe ostu keskmine summa on kõigis poodides sarnane (~270–290 €),
-- sama muster nagu nädal 3 pood vs online.
-- Vahe tuleb ostusagedusest:
-- Tallinna ostja ostab keskmiselt 2,1 korda, Pärnu ostja ainult 1,4 korda.
-- Seepärast kulutab Pärnu ostja kokku 387 €, Tallinna ostja 610 € (37% vähem).
--
-- Hüpotees (andmetega kinnitamata): Pärnu on suvelinn, suur osa ostjatest
-- võivad olla ühekordsed külastajad (turistid), kes ei tule tagasi.

-- =============================================
-- 3. HOOAJALISUS
-- =============================================

-- Päring_12
-- Keskmine kuukäive hooaja järgi, poe kaupa
SELECT
  store_location AS kauplus,
  CASE
    WHEN EXTRACT(MONTH FROM sale_date) IN (6,7,8)   THEN '2 Suvi'
    WHEN EXTRACT(MONTH FROM sale_date) IN (9,10,11) THEN '3 Sügis'
    WHEN EXTRACT(MONTH FROM sale_date) IN (12,1,2)  THEN '4 Talv'
    ELSE '1 Kevad'
  END AS hooaeg,                                         -- number ees = õige järjekord
  ROUND(SUM(total_price) / COUNT(DISTINCT TO_CHAR(sale_date, 'YYYY-MM')), 0) AS keskm_kuukaive   -- summa / kuude arv
FROM sales
WHERE store_location IN ('Tallinn', 'Tartu', 'Pärnu')
  AND sale_date <= '2025-02-28'
GROUP BY kauplus, hooaeg
ORDER BY kauplus, hooaeg;
-- Miks keskmine kuukäive, mitte summa: perioodis on 8 talvekuud, aga 6 suvekuud.
-- Tulemus:
-- Kauplus | Kevad    | Suvi     | Sügis    | Talv     | Suvi / talv
-- Tallinn | 40 020 € | 51 902 € | 37 951 € | 38 767 € | 1,34
-- Tartu   | 19 554 € | 24 652 € | 18 115 € | 18 306 € | 1,35
-- Pärnu   | 10 581 € | 13 797 € | 11 441 € |  9 193 € | 1,50
--
-- Võrreldes poe enda keskmise kuukäibega (käive / 26 kuud):
-- Tallinn: suvi +24%, talv −7%
-- Tartu:   suvi +23%, talv −9%
-- Pärnu:   suvi +24%, talv −17%
--
-- Tähelepanek:
-- Suvi on kõigis poodides tugevaim hooaeg, umbes sama palju (+23–24%).
-- Pärnu "suvepealinna" efekti andmetes ei ole: Pärnu suvi pole teistest tugevam.
-- Pärnu erinevus on NÕRGEM TALV (−17% vs teistel −7...−9%).
-- Seetõttu on Pärnu suvi/talv vahe suurem (1,50 vs 1,34).
--
-- Järeldus: Pärnu kasvuvõimalus on talvel, mitte suvel.

-- =============================================
-- 4. TOOTED
-- =============================================

-- Päring_13
-- Pärnu TOP 5 toodet käibe järgi
SELECT
  p.product_name,
  SUM(s.total_price) AS kaive                            -- toote käive kokku
FROM sales s
JOIN products p ON s.product_id = p.product_id           -- toote nimi tuleb products tabelist
WHERE s.store_location = 'Pärnu'
  AND s.sale_date <= '2025-02-28'
GROUP BY p.product_name
ORDER BY kaive DESC                                      -- suurim ees
LIMIT 5;                                                 -- ainult 5 esimest
-- Tulemus:
-- 1. Õhuline goretex kingad                    3 848,18 €
-- 2. Praktiline kangast kõrge kontsaga kingad  3 839,76 €
-- 3. Luksuslik puuvillane linane särk          3 545,64 €
-- 4. Soe sünteetiline loaferid                 3 378,06 €
-- 5. Luksuslik tweed triiksärk                 3 116,28 €
-- TOP 5 kokku: 17 727,92 € = 6,1% Pärnu käibest (288 455,42 €)
--
-- Tähelepanek:
-- Ükski toode ei domineeri: TOP 5 vahe on väike (3,1–3,8 tuh €).
-- 3 toodet 5-st on jalanõud, 2 on särgid.
-- Suvekollektsioon ei domineeri: TOP 5-s on ka "soe" toode.
-- Pärnu müük jaguneb paljude toodete vahel.