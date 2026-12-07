-- =============================================
-- GT_Roll A: Müügi koondandmed
-- =============================================
-- Baas (70%): Samm 1-2 (GROUP BY + HAVING) - tehtud
-- Edasijõudnute (30%): Samm 3 (CTE + LAG + kasvuprotsent) - tehtud

-- ÜLESANNE: Koosta Kristile müügistatistika raport:
  -- Kuu- ja kategooriapõhised koondnumbrid
  -- Kuised trendid
  -- Kasuta GROUP BY, HAVING ja CTE-d

-- Sisend: Tabelid: sales, products

-- SAMM 1: 2024 aasta tellimuste arv, kogukäive, keskmine tellimusväärtus.
        -- Kasuta DATE_TRUNC('month', sale_date) grupeerimiseks
-- Päring_1:
SELECT
  DATE_TRUNC('month', sale_date) AS kuu,
  COUNT(sale_id) AS tellimuste_arv,
  SUM(total_price) AS kogukäive,
  ROUND(AVG(total_price), 2) AS keskmine_tellimus
FROM sales
WHERE sale_date >= '2024-01-01'
GROUP BY DATE_TRUNC('month', sale_date)
ORDER BY kuu;
-- Tulemus: 21 rida. 2024 aasta 12 kuu tulemus + 2025a (3 kuud) jaan., veebr., dets., + 2026a (6 kuud) jaan.-juuni.

-- Päring_2: 2024. aasta müük kuude kaupa
-- (tellimuste arv, kogukäive, keskmine tellimus)
-- WHERE: sale_date >= '2024-01-01' AND sale_date < '2025-01-01'
SELECT
  DATE_TRUNC('month', sale_date) AS kuu,
  COUNT(sale_id) AS tellimuste_arv,
  SUM(total_price) AS kogukäive,
  ROUND(AVG(total_price), 2) AS keskmine_tellimus
FROM sales 
WHERE sale_date >= '2024-01-01' AND sale_date < '2025-01-01'
GROUP BY DATE_TRUNC('month', sale_date)
ORDER BY kuu DESC;
-- Tulemus: 12 rida (jaan–dets 2024). Detsember 2024: 550 tellimust, 170 623,28 €.

-- Enda jaoks. Kontroll 31.12.2024 müügid ja nende kellaaeg
SELECT sale_date
FROM sales
WHERE sale_date >= '2024-12-31' AND sale_date < '2025-01-01';
-- Tulemus: 20 müüki, kõigil kellaaeg 00:00:00 (päris kellaaega pole salvestatud).

-- Võrdlus: sama päring, aga lõpp kirjutatud kujul <= '2024-12-31'
-- WHERE: sale_date >= '2024-01-01' AND sale_date <= '2024-12-31'
-- Tulemus: 12 rida, detsember 550 tellimust ehk sama mis Päring_2.
-- Järeldus: tulemus on sama, kuna kõigi müükide kellaaeg on 00:00:00.
-- <= '2024-12-31' tähendab "kuni 31.12 kell 00:00". Kui müügil oleks
-- kellaaeg (nt 15:30), jääks see välja ja summa oleks vale.
-- < '2025-01-01' võtab sisse kogu 31.12, seega on see kindlam variant.

-- AI õpetus.
-- Kuupäeva vahemiku lõpp kirjuta kujul < järgmise perioodi algus
-- (nt < '2025-01-01'), mitte <= viimane päev ('2024-12-31').
-- sale_date sisaldab ka kellaaega ja <= võtaks sisse ainult 31.12 kell 00:00.

-- Kontroll: 2024 tellimuste arv ja keskmine tellimus (slaidi jaoks)
SELECT
  COUNT(*) AS tellimusi,                          -- ridade arv = tellimuste arv
  ROUND(AVG(total_price), 2) AS keskmine_tellimus -- keskmine müügisumma
FROM sales
WHERE sale_date >= '2024-01-01' AND sale_date < '2025-01-01';
-- Tulemus: 5 137 tellimust, keskmine tellimus 286,23 €.

-- SAMM 2: Müük kategooriate kaupa
        -- Ühenda sales ja products
        -- GROUP BY category
        -- Lisa: toodete arv, kogumüük, keskmine hind
        -- HAVING: ainult kategooriad, kus kogumüük > vali ise piir

-- Päringud täisaasta 2024 kohta
-- JOIN tabelid sales ja products, GROUP BY category, kogumüük
SELECT
  p.category,
  SUM(s.total_price) AS kogumüük
FROM sales s
JOIN products p ON s.product_id = p.product_id
WHERE s.sale_date >= '2024-01-01' AND s.sale_date < '2025-01-01'
GROUP BY p.category;
-- Tulemus: 5 rida/kategooriat koos kogumüügi summaga
-- jalanõud - 379 576.38 €
-- laste_riided - 156 739.62 €
-- aksessuaarid - 202 238.77 €
-- naiste_riided - 342 064.71 €
-- meeste_riided - 389 738.54 €
SELECT 379576.38 + 156739.62 + 202238.77 + 342064.71 + 389738.54 = 1470358.02;
-- Tulemus: true (kategooriate summa = 12 kuu summa)
-- Jätan meelde:
-- ARVUTUS - LIHTSAM VIIS 
-- Kontroll: 2024 kogukäive
SELECT SUM(total_price) AS kogukäive_2024
FROM sales
WHERE sale_date >= '2024-01-01' AND sale_date < '2025-01-01';   -- Tulemus: 1 470 358.02 €

-- JOIN tabelid sales ja products, GROUP BY category, toodete arv, kogumüük.
-- keskmine hind. 
SELECT
  p.category,
  COUNT(DISTINCT s.product_id) AS tooted,
  SUM(s.total_price) AS kogumüük,
  ROUND(AVG(s.unit_price), 2) AS keskmine_hind
FROM sales s
JOIN products p ON s.product_id = p.product_id
WHERE s.sale_date >= '2024-01-01' AND s.sale_date < '2025-01-01'
GROUP BY p.category;
-- Tulemus: keskmine hind = unit_price ehk tegelik müügihind, ja umbes 3% müükide hind erineb kataloogihinnast.
-- aksessuaarid - 62 toodet - keskmine hind 126.29 €
-- jalanõud - 71 toodet - keskmine hind 219.59 €
-- laste_riided - 68 toodet - keskmine hind 85.45 €
-- meeste_riided - 81 toodet - keskmine hind 188.99 €
-- naiste_riided - 68 toodet - keskmine hind 198.78 €

-- JOIN tabelid sales ja products, GROUP BY category, toodete arv, kogumüük, keskmine hind.
-- HAVING: ainult kategooriad, kus kogumüük > vali ise piir.
SELECT
  p.category,
  COUNT(DISTINCT s.product_id) AS tooted,
  SUM(s.total_price) AS kogumüük,
  ROUND(AVG(s.unit_price), 2) AS keskmine_hind
FROM sales s
JOIN products p ON s.product_id = p.product_id
WHERE s.sale_date >= '2024-01-01' AND s.sale_date < '2025-01-01'
GROUP BY p.category
HAVING SUM(s.total_price) >= 300000;
-- Tulemus: 3, rida/kategooriat suurima kogumüügiga
-- jalanõud - 379 576.38 € - keskmine hind 219.59 €
-- meeste_riided - 389 738.54 € - keskmine hind 188.99 €
-- naiste_riided - 342 064.71 € - keskmine hind 198.78 €
-- TOP 3 kategooriat kokku 1 111 380 € = 75,6% 2024 käibest

-- AI õpetus.
-- Üks küsimus, mida enne HAVING-ut endalt küsida:
    -- „Mis number kuhja kohta mind huvitab: mitu tükki (COUNT) või mitu eurot (SUM)?“

-- SAMM_3: Kuised trendid CTE-ga
-- CTE (Common Table Expression) - ajutine nimega vahetabel (WITH nimi AS (...)),
-- mis kehtib ainult selle päringu ajal. Põhipäring kasutab seda nagu tabelit.
-- LAG(käive) OVER (ORDER BY kuu) - võtab eelmise kuu käibe (eelmise rea väärtuse).

-- Päring_1
-- CTE kuu_myyk: 2024 käive kuude kaupa. Põhipäring: lisab eelmise kuu käibe ja muutuse.
WITH kuu_myyk AS (
  SELECT
    DATE_TRUNC('month', sale_date) AS kuu,
    SUM(total_price) AS käive
  FROM sales
  WHERE sale_date >= '2024-01-01' AND sale_date < '2025-01-01'
  GROUP BY DATE_TRUNC('month', sale_date)
)
SELECT
  kuu,
  käive,
  LAG(käive) OVER (ORDER BY kuu) AS eelmine_kuu,
  käive - LAG(käive) OVER (ORDER BY kuu) AS muutus
FROM kuu_myyk
ORDER BY kuu;
-- Tulemus: 12 rida/ 12 kuu tulemus
-- Jaanuari kuu veerus: eelmine kuu - NULL, muutus - null
-- Antud päring ei võimalda jaanuari kuu võrdlust eelmise kuuga (2023 a detsembriga)

-- Päring_2
-- CTE 1 võtab andmed alates 2023-12-01, et jaanuaril oleks võrdlus olemas.
-- CTE 2 arvutab LAG-i kõigil 13 kuul.
-- Põhipäring näitab ainult 2024 kuud (WHERE kuu >= '2024-01-01').
WITH kuu_myyk AS (
  -- CTE 1: käive kuude kaupa (13 kuud: dets 2023 – dets 2024)
  SELECT
    DATE_TRUNC('month', sale_date) AS kuu,
    SUM(total_price) AS käive
  FROM sales
  WHERE sale_date >= '2023-12-01' AND sale_date < '2025-01-01'
  GROUP BY DATE_TRUNC('month', sale_date)
),
muutused AS (
  -- CTE 2: LAG arvutatakse kõigil 13 kuul, seega jaanuar näeb detsembrit
  SELECT
    kuu,
    käive,
    LAG(käive) OVER (ORDER BY kuu) AS eelmine_kuu,
    käive - LAG(käive) OVER (ORDER BY kuu) AS muutus
  FROM kuu_myyk
)
-- Põhipäring: alles nüüd jätab välja detsembri 2023
SELECT *
FROM muutused
WHERE kuu >= '2024-01-01'
ORDER BY kuu;
-- Tulemus: 12 rida (jaan–dets 2024). Jaanuaril on nüüd võrdlus olemas:
-- detsember 2023 käive 129 104.59 €, jaanuari muutus -43 485.94 €.
-- Leid: dets → jaan langus on mõlemal aastal (2024: -43 486 €, 2025: -71 206 €),
-- (2025 number: Samm 3 juhendi mall ilma lõpukuupäevata, 21 rida)
-- seega on tegemist tõenäoliselt hooajalise mustriga (jõulumüük, siis langus).

-- AI õpetus.
-- LAG() võtab eelmise rea väärtuse. Esimesel real pole eelmist,
-- seega tuleb NULL (ja arvutus NULL-iga annab samuti NULL).
-- Lahendus: CTE-sse võtta üks kuu varem (alates 2023-12-01),
-- et jaanuaril oleks võrdlus olemas, ja filtreerida 2024 alles
-- pärast LAG-i arvutamist (teine CTE), kuna WHERE töötab enne LAG-i.

-- Päring_3
-- Kuust-kuusse kasvuprotsent 2024 (edasijõudnute osa).
-- Päring_2 + põhipäringus uus veerg: ROUND(muutus / eelmine_kuu * 100, 1)
-- Positiivne = kasv, negatiivne = langus võrreldes eelmise kuuga.
WITH kuu_myyk AS (
  SELECT
    DATE_TRUNC('month', sale_date) AS kuu,
    SUM(total_price) AS käive
  FROM sales
  WHERE sale_date >= '2023-12-01' AND sale_date < '2025-01-01'
  GROUP BY DATE_TRUNC('month', sale_date)
),
muutused AS (
  SELECT
    kuu,
    käive,
    LAG(käive) OVER (ORDER BY kuu) AS eelmine_kuu,
    käive - LAG(käive) OVER (ORDER BY kuu) AS muutus
  FROM kuu_myyk
)
SELECT
  *,                                                  -- kõik 4 veergu
  ROUND(muutus / eelmine_kuu * 100, 1) AS kasvu_protsent   -- 5. veerg
FROM muutused
WHERE kuu >= '2024-01-01'
ORDER BY kuu;
-- Tulemus: 12 rida, igal kuul kasvuprotsent eelmise kuu suhtes.
-- Suurim kasv: detsember +54,3% (jõulumüük)
-- Suurim langus: jaanuar -33,7% (pärast detsembrit 2023)
-- Teine suur langus: september -24,6%
-- Märts-juuni kasv (märts +21,5%, juuni +23,7%), juuli-august stabiilne.

SELECT 170623.28 - 129104.59; 
-- 41518.69€ muutus (24' dets - 23' dets)
SELECT ROUND(41518.69 / 129104.59 * 100, 1); 
-- kasvuprotsent 32.2% (23'a dets võrdluses 24'a dets)

-- =============================================
-- GT_Roll A: Kokkuvõte
-- =============================================
-- SAMM 4: Kokkuvõte
-- UrbanStyle'i 2024. aasta müük (1 470 358 €) järgis jaemüügile tavapärast hooajalist mustrit: tõus kevadel, stabiilne suvi (keskmiselt üle 140 000 € kuus), kõikuv sügis ja aasta tipp detsembris.
-- Parim kuu oli detsember 170 623 € (+54,3% novembrist), halvim jaanuar 85 619 € (-33,7% 23'aasta detsembrist).
-- Detsembri müük kasvas aastaga 32% (+41 519 €), mis viitab ettevõtte kasvule.
-- Vaatamata Black Fridayle langes novembri müük 13%; kampaaniate mõju hindamiseks on vaja promotions-tabeli andmeid.
-- Kristi võiks juhatusele öelda: müük kasvab, suurima käibe toovad meeste riided ja jalanõud ning jaanuari ja septembri langused on tõenäoliselt hooajalised.