import pandas as pd
import numpy as np
from datetime import timedelta, datetime
import random

# Parametreler
num_records = 5000
regions = ['Munich', 'Stuttgart', 'Berlin', 'Hamburg', 'Frankfurt']
test_types = {'Blood_Count': 24, 'PCR_COVID': 12, 'Toxicology': 48, 'Biopsy': 72} # SLA Hedefleri (Saat)

data = []
start_date = datetime(2026, 1, 1)

for i in range(num_records):
    test_id = f"SYN-{10000 + i}"
    region = random.choice(regions)
    t_type = random.choice(list(test_types.keys()))
    sla_target = test_types[t_type]
    
    # Gerçekçi tarihler üret
    received_time = start_date + timedelta(days=random.randint(0, 140), hours=random.randint(8, 18))
    
    # Bazı testleri bilerek geciktir (SLA İhlali yaratmak için)
    is_delayed = random.random() < 0.15 # %15 ihtimalle gecikme
    if is_delayed:
        processing_hours = sla_target + random.randint(2, 24)
    else:
        # Processing hours must be at least 1, and up to sla_target - 1
        max_reduction = max(1, int(sla_target/2))
        processing_hours = sla_target - random.randint(1, max_reduction)
        
    completed_time = received_time + timedelta(hours=processing_hours)
    
    data.append([test_id, region, t_type, received_time, completed_time, sla_target])

df = pd.DataFrame(data, columns=['Test_ID', 'Region', 'Test_Type', 'Received_Time', 'Completed_Time', 'SLA_Target_Hours'])
df.to_csv('synlab_mock_data.csv', index=False)
print("Veri seti oluşturuldu! (synlab_mock_data.csv)")
