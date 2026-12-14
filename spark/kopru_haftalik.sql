-- Oturum 6 | Ödev: bir hafta önceyle karşılaştırma
-- Bu dosyayı siz dolduruyorsunuz. Çalıştırma, terminalde depo kökünden:
--   bash oturumlar/06/spark.sh -f spark/kopru_haftalik.sql
-- Dosya kendi başına çalışır: ikinci kez çalıştığında aynı tabloyu verir.

-- Adım 1. lake.gold.kopru_haftalik tablosu
-- Kaynak: lake.gold.kopru_saatlik. Her köprü, gün ve saat için bir satır. Kolonlar:
--   kopru, tarih, saat, ort_arac  kaynak tablodaki gibi
--   gecen_hafta                   aynı köprüde, 7 gün önce, aynı saatteki ort_arac
--   fark                          ort_arac - gecen_hafta, bir ondalıkla
-- 7 gün önceki satırı olmayan satırlar tabloya girmez.

CREATE OR REPLACE TABLE lake.gold.kopru_haftalik
USING iceberg
AS
SELECT b.kopru, b.tarih, b.saat, b.ort_arac,
       g.ort_arac AS gecen_hafta,
       round(b.ort_arac - gecen_hafta, 1) AS fark
FROM lake.gold.kopru_saatlik b
JOIN lake.gold.kopru_saatlik g
  ON b.kopru = g.kopru
 AND date_sub(b.tarih, 7) = g.tarih
 AND b.saat = g.saat;

-- Adım 2. Bakım ekibinin sorusu: gece 03.00'te trafiği haftadan haftaya en çok oynayan köprü
-- Her köprü için saat 3 satırlarında fark'ın mutlak değerinin ortalaması (abs), büyükten küçüğe.

SELECT kopru, round(avg(abs(fark)), 1) AS ort_oynama
FROM lake.gold.kopru_haftalik
WHERE saat = 3
GROUP BY kopru
ORDER BY ort_oynama DESC;

-- Performans notu. Her sorunun altındaki Cevap satırını doldurun; satırlar -- ile başlar.
-- 1. Spark Adım 1'deki join için hangi stratejiyi seçti? Planın hangi satırında gördünüz, neden bu stratejiyi seçti?
-- Cevap:
--     Broadcast stratejisini seçti ("BroadcastHashJoin" satırı), sort-merge seçmedi.
--     `SELECT count(*) AS dosya, round(avg(file_size_in_bytes) / 1024, 1) AS ort_kb FROM lake.gold.kopru_haftalik.files;`
--     sorgusunu çalıştırınca görüyoruz ki tablo 259,3 KB boyutunda olan tek bir dosyada saklanıyor. Spark, varsayılan olarak
--     10 MB ve üzeri boyuttaki tablolar için sort-merge join kullanır. Bizim lake.gold.kopru_haftalik tablomuzun boyutu
--     küçük olduğu için broadcast join kullanıldı.
-- 2. lake.gold.kopru_haftalik kaç dosyadan oluşuyor? Bu tabloya partition ekler miydiniz? Neden?
-- Cevap:
--     Bir önceki cevaptaki sorgunun gösterdiği üzere tablo 259,3 KB boyutunda olan tek bir dosyada saklanıyor. Bu tabloya
--     partition eklemezdim, çünkü partition daha çok her dosyanın yüzlerce MB büyüklüğünde olduğu durumlarda avantaj sağlar.
--     Zaten küçük olan bir tabloyu partition'layarak daha da küçük dosyalarda tutmak, ekstra dosya açma işlemlerine sebep
--     olacağı için performansı azaltırdı (bkz. Oturum 5, Uygulama 4).
-- 3. Adım 2'nin sonucuna göre bakım ekibi geçen haftanın gece trafiğine hangi köprüde en az güvenebilir?
-- Cevap:
--     Sonuca göre verisine en az güvenilebilecek köprü Yavuz Sultan Selim Köprüsü. Bir önceki haftanın verisine kıyasla
--     ortalama 13,1 oynama göstermiş.
