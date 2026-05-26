# Synlab SLA Analysis Data Engineering Project

Bu proje, laboratuvar test verileri için SLA (Service Level Agreement - Hizmet Seviyesi Anlaşması) ihlallerini ve Turnaround Time (TAT - Geri Dönüş Süresi) analizi yapmayı hedefler.

## Proje Yapısı

- `generate_data.py`: Python ile 5000 satırlık gerçekçi ve sentetik (mock) veri üreten script.
- `synlab_mock_data.csv`: Script tarafından üretilen ham veri seti.
- `model_data.sql`: Verileri SQL ortamında modellemek ve SLA ihlallerini, gecikme sürelerini hesaplamak için yazılmış SQL sorgusu.

## Adım 1: Sentetik Veri Üretimi

Python script'ini çalıştırmak için gerekli kütüphaneleri yükleyin:

```bash
pip install pandas numpy
```

Script'i çalıştırmak için:

```bash
python generate_data.py
```

Bu işlem sonucunda `synlab_mock_data.csv` dosyası oluşturulacaktır.

## Adım 2: SQL ile Veri Modelleme

Oluşturulan veriler veri ambarına (Data Warehouse) veya ilişkisel veri tabanına yüklendikten sonra `model_data.sql` içerisindeki CTE (Common Table Expression) sorgusu ile modellenir. 

Bu sorgu:
1. `Actual_TAT_Hours` (Gerçekleşen TAT süresi - saat bazında) hesaplar.
2. SLA hedefine göre testin durumunu `Met` (Karşılandı) veya `Breached` (İhlal Edildi) olarak etiketler (`SLA_Status`).
3. Gecikme yaşandıysa kaç saat gecikildiğini hesaplar (`Delay_Hours`).
