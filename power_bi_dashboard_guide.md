# Synlab SLA Dashboard: Power BI Tasarım Rehberi

Bu rehber, ürettiğimiz `synlab_mock_data.csv` verisini SQL modeliyle veya direkt olarak Power BI'a aktardıktan sonra, profesyonel bir **SLA & Turnaround Time (TAT) Analiz Paneli** oluşturmanız için adım adım görselleştirme planını ve DAX formüllerini içerir.

---

## 1. Veri Bağlantısı Seçenekleri & Eksik Sütunların Tanımlanması

Bizim ham veri setimizde (`synlab_mock_data.csv`) `Actual_TAT_Hours`, `Delay_Hours` ve `SLA_Status` sütunları henüz hesaplanmamıştır. Bu sütunları Power BI'a kazandırmak için **iki seçeneğiniz var**:

### Seçenek A: Veriyi SQL Üzerinden Çekmek (Önerilen - SQL Bilginizi Gösterir)
İlanda yer alan "SQL concepts" beklentisini karşılamak için en ideal senaryodur:
1. `synlab_mock_data.csv` dosyasını bir SQL veri tabanına (PostgreSQL, SQL Server, SQLite vb.) yükleyin.
2. Yazdığımız `model_data.sql` sorgusunu bir **View** olarak kaydedin.
3. Power BI'da "Get Data -> SQL Server" seçeneğiyle bu oluşturduğunuz SQL View'u bağlayın. Bu sayede tüm sütunlar otomatik olarak Power BI'a hesaplanmış halde gelecektir.

### Seçenek B: CSV Dosyasını Doğrudan Power BI'a Bağlamak (DAX ile Modelleme)
Eğer araya bir SQL Server koymadan doğrudan CSV dosyasını Power BI'a yüklemek isterseniz, eksik olan 3 sütunu **DAX Calculated Columns (Hesaplanan Sütunlar)** yardımıyla saniyeler içinde oluşturabilirsiniz:

1.  **Actual_TAT_Hours (Gerçekleşen TAT Süresi):**
    Power BI'da veri tablosunun üzerindeyken *New Column* (Yeni Sütun) deyin ve şu formülü yapıştırın:
    ```dax
    Actual_TAT_Hours = DATEDIFF(LabData[Received_Time], LabData[Completed_Time], HOUR)
    ```

2.  **SLA_Status (SLA İhlal Durumu):**
    Yine *New Column* deyin:
    ```dax
    SLA_Status = IF(LabData[Actual_TAT_Hours] > LabData[SLA_Target_Hours], "Breached", "Met")
    ```

3.  **Delay_Hours (Gecikme Süresi - Saat):**
    Son olarak *New Column* deyin:
    ```dax
    Delay_Hours = IF(LabData[Actual_TAT_Hours] > LabData[SLA_Target_Hours], LabData[Actual_TAT_Hours] - LabData[SLA_Target_Hours], 0)
    ```

Bu sütunları tanımladıktan sonra aşağıdaki DAX metriklerine (Measures) ve grafik tasarımına geçebilirsiniz.

---

## 2. Veri Hazırlığı ve DAX Metrikleri (Data Modeling)

Görselleri oluşturmadan önce, Power BI raporunuzda kullanacağınız temel DAX metriklerini (Measures) oluşturun. Bu metrikler raporun dinamik ve hızlı çalışmasını sağlayacaktır.

### Temel DAX Formülleri:

*   **Toplam Test Sayısı:**
    ```dax
    Total_Tests = COUNT(LabData[Test_ID])
    ```

*   **SLA Compliance Rate (SLA Karşılama Oranı %):**
    ```dax
    SLA_Compliance_Rate = 
    DIVIDE(
        CALCULATE([Total_Tests], LabData[SLA_Status] = "Met"),
        [Total_Tests],
        0
    )
    ```

*   **Ortalama Turnaround Time (TAT - Geri Dönüş Süresi):**
    ```dax
    Average_Actual_TAT = AVERAGE(LabData[Actual_TAT_Hours])
    ```

*   **Toplam Gecikme Süresi (Saat):**
    ```dax
    Total_Delay_Hours = SUM(LabData[Delay_Hours])
    ```

---

## 3. Sayfa Düzeni ve Görseller (Step-by-Step Dashboard Layout)

Dashboard'unuzu 3 ana bölüme ayıracağız:
1. **Üst Kısım (KPI Kartları):** Genel operasyonel durum.
2. **Orta Kısım (Analitik Grafikler):** SLA durumunu etkileyen ana faktörler (Zaman, Bölge, Test Türü).
3. **Alt Kısım (Detay Tablosu):** Hızlı aksiyon alınabilecek operasyonel detaylar.

```mermaid
graph TD
    A[SLA & TAT Dashboard] --> B(Top: KPI Cards)
    A --> C(Middle: Analytics Charts)
    A --> D(Bottom: Operations Table)

    B --> B1[Total Tests]
    B --> B2[SLA Compliance %]
    B --> B3[Avg TAT Hours]
    B --> B4[Total Delay Hours]

    C --> C1[Donut: Met vs Breached]
    C --> C2[Bar Chart: TAT vs SLA Target by Test Type]
    C --> C3[Line Chart: SLA Compliance Trend]
    C --> C4[Bar Chart: SLA Compliance by Region]

    D --> D1[Operational Detail Table with Conditional Formatting]
```

---

### Adım 1: KPI Kartları (Card Visuals - Üst Panel)
Ekranın en üstüne yan yana 4 adet kart ekleyin.

1.  **Kart - Toplam İşlenen Test:**
    *   **Görsel:** `Card` (Kart) veya `New Card` (Yeni Kart)
    *   **Alan (Field):** `[Total_Tests]`
    *   **Tasarım:** Siyah/koyu gri etiket, sade tasarım.

2.  **Kart - SLA Compliance % (En Kritik KPI):**
    *   **Görsel:** `Card` veya `New Card`
    *   **Alan:** `[SLA_Compliance_Rate]` (Yüzde formatında olmalı: `%`)
    *   **Tasarım:** Eğer oran `%85`'in altındaysa kırmızı, üzerindeyse yeşil olacak şekilde **Koşullu Biçimlendirme (Conditional Formatting)** ekleyin.

3.  **Kart - Ortalama TAT:**
    *   **Görsel:** `Card`
    *   **Alan:** `[Average_Actual_TAT]` (Ondalık sayı: e.g., `28.5 Hours`)

4.  **Kart - Toplam Gecikme:**
    *   **Görsel:** `Card`
    *   **Alan:** `[Total_Delay_Hours]` (e.g., `4,210 Hours`)

---

### Adım 2: Operasyonel SLA Dağılımı (Donut Chart - Sol Orta)
SLA durumunun genel oranını görmek için.

*   **Görsel:** `Donut Chart` (Halka Grafik)
*   **Legend (Açıklama):** `SLA_Status` (`Met` ve `Breached`)
*   **Values (Değerler):** `[Total_Tests]`
*   **Renk Paleti:**
    *   `Met` (Süreçte gecikme yok): **Zümrüt Yeşili** (`#10B981`)
    *   `Breached` (SLA İhlal edilmiş): **Canlı Kırmızı** (`#EF4444`)
*   **Yorum:** Yönetime SLA ihlal oranının (bizim verimizde yaklaşık `%15`) genel resmini gösterir.

---

### Adım 3: Test Türlerine Göre TAT vs SLA Hedefi (Clustered Bar Chart - Orta)
Hangi test türlerinin SLA sınırına yaklaştığını veya aştığını tespit etmek için.

*   **Görsel:** `Clustered Bar Chart` (Yığılmış Çubuk Grafik) veya `Line and Clustered Column Chart`
*   **Y-Axis (Y Ekseni):** `Test_Type` (`Blood_Count`, `PCR_COVID`, `Toxicology`, `Biopsy`)
*   **X-Axis (X Ekseni):** `[Average_Actual_TAT]` ve `SLA_Target_Hours` (Ortalama veya Maksimum)
*   **Tasarım:** Çubukların birini koyu mavi (Gerçekleşen TAT), diğerini ise referans olması için açık gri/kesikli çizgi yapın (SLA Hedefi).
*   **Yorum:** Hangi test türünde gecikme yaşandığını anında gösterir (örneğin, 72 saatlik `Biopsy` mi yoksa 12 saatlik `PCR_COVID` mi operasyonu tıkıyor?).

---

### Adım 4: Zamana Göre SLA Compliance Trendi (Line Chart - Sağ Orta)
SLA performansının zaman içindeki değişimini izlemek için.

*   **Görsel:** `Line Chart` (Çizgi Grafik)
*   **X-Axis (X Ekseni):** `Received_Time` (Yıl -> Ay -> Gün hiyerarşisi, Ay bazında kırılım yapın)
*   **Y-Axis (Y Ekseni):** `[SLA_Compliance_Rate]`
*   **Tasarım:** Çizgi rengini şık bir mavi (`#3B82F6`) yapın ve veri noktalarını (Markers) aktif hale getirin.
*   **Yorum:** Operasyon kalitesinin aylara göre iyileşip iyileşmediğini trend çizgisiyle gösterir.

---

### Adım 5: Bölgelere Göre SLA İhlalleri (Clustered Column Chart - Sağ Orta / Alt)
Hangi laboratuvar şubesinin/bölgesinin alarm verdiğini görmek için.

*   **Görsel:** `Clustered Column Chart` (Sütun Grafik)
*   **X-Axis:** `Region` (`Munich`, `Berlin`, `Stuttgart`, vb.)
*   **Y-Axis:** `[SLA_Compliance_Rate]`
*   **Tasarım:** Sütunları uyumlu tek bir renkte tutun. Düşük performans gösteren bölgeyi koşullu biçimlendirme ile vurgulayabilirsiniz.
*   **Yorum:** Munich ve Frankfurt gibi farklı lokasyonların başarı oranını kıyaslar.

---

### Adım 6: Aksiyon Alınabilir Detay Tablosu (Table - Raporun Altı)
İhlal edilen testleri inceleyip operasyon ekibine bildirmek için.

*   **Görsel:** `Table` (Tablo)
*   **Sütunlar:** `Test_ID`, `Region`, `Test_Type`, `Received_Time`, `Completed_Time`, `Actual_TAT_Hours`, `SLA_Status`, `Delay_Hours`
*   **Koşullu Biçimlendirme (Conditional Formatting):**
    *   `SLA_Status` sütununa gidin. "Background color" (Arka plan rengi) kurallarını açın.
    *   Eğer değer `Breached` ise arka planı yumuşak bir kırmızı (`#FEE2E2`), yazı rengini koyu kırmızı (`#991B1B`) yapın.
    *   Eğer değer `Met` ise arka planı yumuşak bir yeşil (`#D1FAE5`) yapın.

---

## 4. Premium Tasarım ve Estetik Önerileri (UX/UI Best Practices)

Görsel olarak "Wow" etkisi yaratmak için şu kurallara dikkat edin:

1.  **Yazı Tipleri:** Varsayılan yazı tipleri yerine **Segoe UI Bold** (başlıklar için) ve **Segoe UI Semibold** (değerler için) tercih edin.
2.  **Kenarlıklar ve Gölgeler:** Rapor kartlarına ve grafiklere hafif yuvarlatılmış köşeler (`Border Radius: 8-10px`) ve çok hafif bir gölge (`Shadow: Outer, Bottom-Right, Light Grey`) ekleyin.
3.  **Dilimleyiciler (Slicers):** Sayfanın soluna veya üstüne iki adet filtre/dilimleyici ekleyin:
    *   `Region` (Bölge Seçimi - Dropdown formatında)
    *   `Test_Type` (Test Türü Seçimi - Tile/Düğme formatında)
