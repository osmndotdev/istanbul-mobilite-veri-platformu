.pager off
-- Uygulama 4: denetçinin sorusu. Aylık rapordaki 20.609.720 hangi tablolardan ve kolonlardan geçerek geldi?
-- Bu dosya OpenLineage olaylarını (dbt/target/openlineage.json) okur ve kolon_kokeni tablosunu kurar: her satırda
-- bir tablonun bir kolonu ve o kolonun geldiği tablo ile kolon durur. Dosya hazır, değiştirilmez.
-- Olayları dbt terminalindeki iki komut üretir: dbt-core build ve python ../lab/lineage.py.

-- Olaylar: dbt'nin her model ve test için yazdığı başlangıç (START) ve bitiş (COMPLETE) olayları
CREATE OR REPLACE VIEW lineage_olay AS
SELECT * FROM read_json('dbt/target/openlineage.json', columns = {
    eventType: 'VARCHAR',
    eventTime: 'TIMESTAMPTZ',
    job: 'STRUCT(namespace VARCHAR, name VARCHAR)',
    inputs: 'STRUCT(namespace VARCHAR, name VARCHAR)[]',
    outputs: 'STRUCT(namespace VARCHAR, name VARCHAR, facets STRUCT(columnLineage STRUCT(fields MAP(VARCHAR, STRUCT(inputFields STRUCT(name VARCHAR, field VARCHAR)[])))))[]'
});

-- kolon_kokeni: bitiş olaylarındaki kolon lineage'ı; her kolon ve kaynağı için bir satır
CREATE OR REPLACE VIEW kolon_kokeni AS
WITH cikti AS (SELECT unnest(outputs) AS c FROM lineage_olay WHERE eventType = 'COMPLETE'),
     kolon AS (SELECT c.name AS tablo, unnest(map_entries(c.facets.columnLineage.fields)) AS k FROM cikti)
SELECT DISTINCT tablo, k.key AS kolon, g.name AS kaynak_tablo, g.field AS kaynak_kolon
FROM kolon, unnest(k.value.inputFields) AS t(g);

-- Örnek: hat boyutunun guzergah kolonu nereden geliyor? Uygulamanın sorgusu bu kalıpla yazılır.
SELECT * FROM kolon_kokeni WHERE tablo = 'lake.gold.dim_hat' AND kolon = 'guzergah';

-- Görev
SELECT * FROM kolon_kokeni WHERE tablo = 'lake.gold.hat_aylik' AND kolon = 'yolculuk'; -- 1 sonuç
  SELECT * FROM kolon_kokeni WHERE tablo = 'lake.gold.fact_hat_gunluk' AND kolon = 'yolculuk'; -- 1 sonuç
    SELECT * FROM kolon_kokeni WHERE tablo = 'lake.silver.toplu_ulasim' AND kolon = 'number_of_passage'; -- 2 sonuç
      SELECT * FROM kolon_kokeni WHERE tablo = 'lake.bronze.toplu_ulasim' AND kolon = 'number_of_passage'; -- Boş sonuç
      SELECT * FROM kolon_kokeni WHERE tablo = 'lake.bronze.toplu_ulasim' AND kolon = 'transition_date'; -- Boş sonuç

-- İleri Görev
SELECT * FROM kolon_kokeni WHERE kaynak_tablo = 'lake.silver.toplu_ulasim' AND kaynak_kolon = 'number_of_passage'; -- 2 sonuç
  SELECT * FROM kolon_kokeni WHERE kaynak_tablo = 'lake.gold.saatlik_yolculuk' AND kaynak_kolon = 'yolculuk'; -- Boş sonuç
  SELECT * FROM kolon_kokeni WHERE kaynak_tablo = 'lake.gold.fact_hat_gunluk' AND kaynak_kolon = 'yolculuk'; -- 1 sonuç
    SELECT * FROM kolon_kokeni WHERE kaynak_tablo = 'lake.gold.hat_aylik' AND kaynak_kolon = 'yolculuk'; -- Boş sonuç
