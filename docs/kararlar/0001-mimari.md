# 0001 Mimari: batch, streaming ve tablo formatı

Durum: Önerildi
Tarih: 23 Kasım 2026

## Bağlam

<!-- Kararı gerektiren durum: kaynaklar, tüketiciler, gecikme ihtiyaçları ve kısıtlar. -->

## Karar

<!-- Seçilen yol, tek cümleyle: batch ve streaming bileşenleri, tablo formatı ve katalog. -->

Aylık raporlama için batch, yoğunluk bildirimleri için streaming metodu kullanılacak; tablo formatı olarak Iceberg ve katalog sistemi olarak Polaris kullanılacaktır.

## Gerekçe

<!-- Ölçülebilir ihtiyaçlar ve elenen seçenekler. -->

Yoğunluk bildirimleri için son 5 dakika içerisinde toplanan bilgilerin kullanılması istenmektedir. Bu durum, streaming yapısını zorunlu kılmaktadır. Aylık raporlar için güncel veri gereksinimi bulunmamaktadır, dolayısıyla daha az maliyetli olan batch yapısı uygulanmalıdır.

## Sonuçlar

<!-- Kararın getirdiği iş, maliyet ve risk. -->
