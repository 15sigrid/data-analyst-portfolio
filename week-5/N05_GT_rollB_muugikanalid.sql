-- =============================================
-- GT_Roll B: Marketing Dashboard (Anna — müügikanalite analüüs)
-- =============================================

-- ÜLESANNE
-- Anna tahab näha:
-- millised müügikanalid toovad kõige rohkem kliente ja müüki.
-- Loo marketing dashboard, mis näitab kanalite efektiivsust ja kliendihankimise mustrit.

-- SISEND: sales, customers (Supabase või CSV)
-- VÄLJUND: 2 diagrammi + äritõlgendus (1-2 lauset per diagramm)


-- =============================================
-- 1. ANDMETE KONTROLL
-- =============================================

-- Tabeli sales struktuur
SELECT * FROM sales LIMIT 1;
-- Tulemus: 12 veergu
-- id, sale_id, invoice_id, sale_date, customer_id, product_id, quantity, unit_price, total_price, channel, store_location, payment_method

-- Müügikanalid sales tabelis
SELECT DISTINCT channel FROM sales ORDER BY channel;
-- Tulemus: 2 erinevat müügikanalit – online ja pood (kirjapilt ühtlane, standardiseerida pole vaja)

-- Mitu rida kummaski kanalis
SELECT channel, COUNT(*) AS ridu FROM sales GROUP BY channel;
-- Tulemus:
-- online - 3462
-- pood - 6656
-- Kokku 10 118 rida

-- Müügiandmete periood
SELECT MIN(sale_date) FROM sales;
-- 2023-01-01 00:00:00

SELECT MAX(sale_date) FROM sales;
-- 2026-06-28 00:00:00

SELECT COUNT(*) FROM sales WHERE sale_date >= '2025-03-01';
-- 32
-- Pärast 28.02.2025 on vaid 32 rida (eksikuupäevad). Tegelik müügiperiood: 01.01.2023 – 28.02.2025.


-- =============================================
-- 2. MÜÜGIKANALID (diagramm 1 + KPI-kaardid)
-- =============================================

-- SAMM_1: kliendid ja tulu kanalite lõikes
SELECT
    s.channel,
    COUNT(DISTINCT s.customer_id) AS kliendid,
    SUM(s.total_price) AS tulu
FROM sales s
GROUP BY s.channel
ORDER BY tulu DESC;
-- Tulemus
-- Pood: kliendid - 2278, tulu - 1 902 430.30 EUR
-- Online: kliendid - 1706, tulu - 1 006 747.68 EUR
-- Pood toob umbes 65% tulust (1,90 mln eurot 2,91 mln eurost)
-- Online toob umbes 35% tulust
-- NB: kliente kanalite vahel kokku liita ei tohi – osa kliente ostis mõlemas kanalis.

-- Keskmine tulu kliendi kohta
SELECT 1902430.30 / 2278;
-- 835.1318261633011414 → poe klient toob Ø 835 €
SELECT 1006747.68 / 1706;
-- 590.1217350527549824 → online klient toob Ø 590 €

-- KPI: pood vs online osakaal kogutulust
SELECT
  ROUND(SUM(CASE WHEN channel = 'pood'   THEN total_price END) / SUM(total_price), 2) AS pood,   -- poe tulu / kogutulu
  ROUND(SUM(CASE WHEN channel = 'online' THEN total_price END) / SUM(total_price), 2) AS online  -- online tulu / kogutulu
FROM sales;
-- Tulemus: pood 0.65, online 0.35


-- =============================================
-- 3. UUED KLIENDID (diagramm 2)
-- =============================================

WITH uuedkliendid AS (
-- 1. osa: iga kliendi esimene ostukuupäev
  SELECT
    customer_id AS kliendi_id,
    MIN(sale_date) AS esimene_ost
  FROM sales
  WHERE customer_id IS NOT NULL
  GROUP BY customer_id
)
-- 2. osa: loe kokku, mitu klienti igas kuus esimest korda ostis
-- PÕHIPÄRING: uued kliendid kuude kaupa (Anna, diagramm 2)
SELECT
  DATE_TRUNC('month', esimene_ost) AS kuu,
  COUNT(*) AS uued_kliendid
FROM uuedkliendid
GROUP BY kuu
ORDER BY kuu;
-- Tulemus: 26 rida.
-- Periood: 01.2023 – 02.2025
-- Enim uusi kliente: jaanuar 2023 – 216 klienti
-- Vähim uusi kliente: veebruar 2025 – 42 klienti
-- Uute klientide arv kahaneb kuude lõikes, väikeste kõikumistega.
-- Uute klientide arv aastate lõikes on kahanenud.
-- Märkus: müügiandmed algavad 01.2023, seega jaanuari 2023 näitaja on paisutatud –
-- varem registreerunud kliendid paistavad seal uutena.


-- =============================================
-- 4. REGISTREERUNUD VS OSTNUD (KPI-kaart + diagramm 3)
-- =============================================

-- Registreerunud kliendid aastate lõikes (rolli A teema, siin võrdluseks)
SELECT EXTRACT(YEAR FROM registration_date) AS aasta,
       COUNT(*) AS registreerunud
FROM customers
GROUP BY aasta
ORDER BY aasta;
-- Periood: 2020 – 28.02.2025
-- Registreerumiste arv on aastatega kasvanud (574 → 630).
-- 2020 - 574, 2024 - 630, 2025 (2 kuud) - 108

-- KPI: ostnud vs registreerunud kliendid (kokku)
SELECT
  (SELECT COUNT(DISTINCT customer_id) FROM sales) AS ostnud,
  (SELECT COUNT(*) FROM customers) AS registreerunud;
-- Tulemus:
-- kliente ostnud: 2551
-- kliente registreerunud: 3150
-- Ligi 600 klienti (~19%) on registreerunud, aga pole ostnud.

-- Kliendid, kes ei ole kunagi ostnud
SELECT
    c.customer_id,
    c.registration_date
FROM customers c
LEFT JOIN sales s ON c.customer_id = s.customer_id
WHERE s.sale_id IS NULL AND c.registration_date < '2025-01-01'
ORDER BY c.registration_date DESC;
-- Tulemus: 499 klienti pole ostnud alates 2023. aastast (varasemad müügiandmed puuduvad).
-- Lisaks 100 klienti registreerus 2025. aastal, neil oli ostuks vähe aega.

-- Mitteostnud registreerumisaasta järgi (esimene versioon, veeru nimi oli ebatäpne)
SELECT
    EXTRACT(YEAR FROM registration_date) AS aasta,
    COUNT(*) AS registreerunud
FROM customers c
LEFT JOIN sales s ON c.customer_id = s.customer_id
WHERE s.sale_id IS NULL AND c.registration_date < '2025-01-01'
GROUP BY aasta
ORDER BY aasta DESC;

-- Mitteostnud registreerumisaasta järgi (parandatud versioon, kasutatud diagrammil 3)
SELECT
    EXTRACT(YEAR FROM registration_date) AS aasta,
    COUNT(*) AS pole_ostnud
FROM customers c
LEFT JOIN sales s ON c.customer_id = s.customer_id
WHERE s.sale_id IS NULL AND c.registration_date < '2025-01-01'
GROUP BY aasta
ORDER BY aasta;
-- Tulemus: 2020 - 39, 2021 - 48, 2022 - 39, 2023 - 80, 2024 - 293
-- Pea pooled aastal 2024 liitunutest ei ole veel ostnud (osa registreerus aasta lõpus).
-- 2023. aastal oli see näitaja 80 klienti ehk umbes 13%.