# Analisis Penjualan Kedai Kopi (Januari-Juni 2023)

Studi kasus: menemukan pola penjualan dan kebutuhan bahan di 3 cabang.

![Dashboard](dashboard.png)

**Tools:** PostgreSQL (SQL), Power BI (DAX)

**Data:** [Coffee Shop Sales, Maven Analytics](https://mavenanalytics.io/data-playground), 149.116 transaksi (data fiktif)

## Proses
1. Impor data ke PostgreSQL dan validasi jumlah baris serta total pendapatan.
2. Merapikan spasi berlebih pada 1.952 nama produk.
3. Analisis dengan SQL (CTE, window function, JOIN).
4. Membuat dashboard Power BI.

## Temuan
- Pendapatan bulanan naik sekitar 2 kali lipat dari Januari ke Juni.
- Jam 08.00-10.59 menyumbang 36,7% pendapatan.
- Dark chocolate Lg, Latte Rg, dan Sustainably Grown Organic Lg masuk 5 besar di semua cabang.
- Coffee dan Tea menyumbang sekitar 67% pendapatan (38,6% dan 28,1%).

## Rekomendasi
- Siapkan stok sebelum jam 07.00 dan tempatkan staf terbanyak pada jam 07.00-11.00.
- Pasok susu paling sering karena volumenya besar dan cepat basi.

## Catatan
Takaran resep untuk menghitung kebutuhan bahan adalah asumsi, hanya mencakup 6 menu.

## Cara menjalankan
1. Unduh dataset dari tautan di atas.
2. Jalankan `analisis.sql` di PostgreSQL (impor CSV dengan `\copy`).
3. Buka `dashboard_kedai_kopi.pbix` di Power BI Desktop.