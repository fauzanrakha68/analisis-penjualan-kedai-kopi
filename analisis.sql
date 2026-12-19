-- 1. Tabel
CREATE TABLE coffee_sales (
    transaction_id   INTEGER PRIMARY KEY,
    transaction_date DATE NOT NULL,
    transaction_time TIME NOT NULL,
    transaction_qty  INTEGER NOT NULL,
    store_id         INTEGER NOT NULL,
    store_location   VARCHAR(50) NOT NULL,
    product_id       INTEGER NOT NULL,
    unit_price       NUMERIC(8,2) NOT NULL,
    product_category VARCHAR(50) NOT NULL,
    product_type     VARCHAR(50) NOT NULL,
    product_detail   VARCHAR(100) NOT NULL
);

-- 2. Impor CSV (jalankan di psql, sesuaikan path)
-- \copy coffee_sales FROM 'coffee_sales.csv' WITH (FORMAT csv, HEADER true)

-- 3. Bersihkan spasi berlebih pada nama produk
UPDATE coffee_sales SET product_detail = TRIM(product_detail);

-- 4. Validasi: harus 149116 baris dan total 698812.33
SELECT COUNT(*) AS jumlah_baris,
       SUM(transaction_qty * unit_price) AS total_pendapatan
FROM coffee_sales;

-- 5. Tren bulanan dan pertumbuhan
WITH bulanan AS (
    SELECT DATE_TRUNC('month', transaction_date)::date AS bulan,
           SUM(transaction_qty * unit_price) AS pendapatan
    FROM coffee_sales
    GROUP BY 1
)
SELECT bulan, pendapatan,
       ROUND(100.0 * (pendapatan - LAG(pendapatan) OVER (ORDER BY bulan))
             / LAG(pendapatan) OVER (ORDER BY bulan), 1) AS pertumbuhan_persen
FROM bulanan
ORDER BY bulan;

-- 6. Jam paling ramai
SELECT EXTRACT(HOUR FROM transaction_time) AS jam,
       COUNT(*) AS jumlah_transaksi,
        SUM(transaction_qty * unit_price) AS pendapatan,
        ROUND(100.0 * SUM(transaction_qty * unit_price)
             / SUM(SUM(transaction_qty * unit_price)) OVER (), 1) AS persen
FROM coffee_sales
GROUP BY 1
ORDER BY pendapatan DESC;

-- 7. Lima produk teratas di tiap cabang
WITH produk AS (
    SELECT store_location, product_detail,
           SUM(transaction_qty * unit_price) AS pendapatan,
           RANK() OVER (PARTITION BY store_location
                        ORDER BY SUM(transaction_qty * unit_price) DESC) AS peringkat
    FROM coffee_sales
    GROUP BY store_location, product_detail
)
SELECT * FROM produk
WHERE peringkat <= 5
ORDER BY store_location, peringkat;

-- 8. Resep (takaran asumsi) dan kebutuhan bahan per minggu, data Juni
CREATE TABLE resep (
    product_detail VARCHAR(100),
    bahan          VARCHAR(30),
    satuan         VARCHAR(10),
    jumlah         NUMERIC(8,2),
    PRIMARY KEY (product_detail, bahan)
);

INSERT INTO resep VALUES
('Dark chocolate Lg', 'cokelat', 'gram', 35),
('Dark chocolate Lg', 'susu', 'ml', 300),
('Latte Rg', 'kopi', 'gram', 18),
('Latte Rg', 'susu', 'ml', 200),
('Latte', 'kopi', 'gram', 18),
('Latte', 'susu', 'ml', 220),
('Cappuccino Lg', 'kopi', 'gram', 18),
('Cappuccino Lg', 'susu', 'ml', 180),
('Sustainably Grown Organic Lg', 'kopi', 'gram', 22),
('Morning Sunrise Chai Lg', 'teh', 'gram', 6);

SELECT s.store_location, r.bahan, r.satuan,
       ROUND(SUM(s.transaction_qty * r.jumlah) * 7 / 30) AS per_minggu
FROM coffee_sales s
JOIN resep r ON s.product_detail = r.product_detail
WHERE s.transaction_date >= '2023-06-01'
GROUP BY 1, 2, 3
ORDER BY 1, 2;