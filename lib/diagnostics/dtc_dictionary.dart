/// Common generic SAE J2012 / OBD-II DTC descriptions.
/// Returned only as helpful reference text; never invents vehicle-specific codes.
class DtcDictionary {
  DtcDictionary._();

  static const Map<String, Map<String, String>> _entries = {
    'P0100': {
      'ar': 'خلل في دائرة حساس تدفق الهواء MAF',
      'en': 'Mass or Volume Air Flow Circuit Malfunction',
      'tr': 'Hava Akış Sensörü (MAF) Devre Arızası',
    },
    'P0101': {
      'ar': 'قراءة حساس تدفق الهواء MAF خارج النطاق الطبيعي',
      'en': 'Mass Air Flow Circuit Range/Performance Problem',
      'tr': 'MAF Sensörü Aralık/Performans Sorunu',
    },
    'P0102': {
      'ar': 'إشارة حساس تدفق الهواء MAF منخفضة',
      'en': 'Mass Air Flow Circuit Low Input',
      'tr': 'MAF Sensörü Düşük Giriş',
    },
    'P0103': {
      'ar': 'إشارة حساس تدفق الهواء MAF مرتفعة',
      'en': 'Mass Air Flow Circuit High Input',
      'tr': 'MAF Sensörü Yüksek Giriş',
    },
    'P0113': {
      'ar': 'إشارة حساس حرارة هواء السحب IAT مرتفعة',
      'en': 'Intake Air Temperature Sensor 1 Circuit High',
      'tr': 'Emme Havası Sıcaklık Sensörü Yüksek Sinyal',
    },
    'P0115': {
      'ar': 'خلل في دائرة حساس حرارة سائل التبريد ECT',
      'en': 'Engine Coolant Temperature Circuit Malfunction',
      'tr': 'Soğutma Suyu Sıcaklık Sensörü Devre Arızası',
    },
    'P0118': {
      'ar': 'إشارة حساس حرارة سائل التبريد مرتفعة',
      'en': 'Engine Coolant Temperature Circuit High Input',
      'tr': 'Soğutma Suyu Sıcaklık Sensörü Yüksek Giriş',
    },
    'P0120': {
      'ar': 'خلل في حساس موضع الخانق TPS',
      'en': 'Throttle/Pedal Position Sensor A Circuit Malfunction',
      'tr': 'Gaz Kelebeği Konum Sensörü (TPS) Arızası',
    },
    'P0128': {
      'ar': 'حرارة سائل التبريد أقل من درجة فتح الترموستات',
      'en': 'Coolant Thermostat Below Regulating Temperature',
      'tr': 'Soğutma Termostatı Çalışma Sıcaklığının Altında',
    },
    'P0130': {
      'ar': 'خلل في دائرة حساس الأكسجين O2 (بنك 1 حساس 1)',
      'en': 'O2 Sensor Circuit Malfunction (Bank 1 Sensor 1)',
      'tr': 'O2 Sensör Devre Arızası (Bank 1 Sensör 1)',
    },
    'P0133': {
      'ar': 'استجابة حساس الأكسجين بطيئة (بنك 1 حساس 1)',
      'en': 'O2 Sensor Circuit Slow Response (Bank 1 Sensor 1)',
      'tr': 'O2 Sensörü Yavaş Tepki (Bank 1 Sensör 1)',
    },
    'P0135': {
      'ar': 'خلل في سخان حساس الأكسجين (بنك 1 حساس 1)',
      'en': 'O2 Sensor Heater Circuit Malfunction (Bank 1 Sensor 1)',
      'tr': 'O2 Sensör Isıtıcı Devre Arızası (Bank 1 Sensör 1)',
    },
    'P0171': {
      'ar': 'خليط الوقود فقير (بنك 1) - هواء زائد أو وقود ناقص',
      'en': 'System Too Lean (Bank 1)',
      'tr': 'Yakıt Karışımı Çok Fakir (Bank 1)',
    },
    'P0172': {
      'ar': 'خليط الوقود غني (بنك 1) - وقود زائد أو هواء ناقص',
      'en': 'System Too Rich (Bank 1)',
      'tr': 'Yakıt Karışımı Çok Zengin (Bank 1)',
    },
    'P0174': {
      'ar': 'خليط الوقود فقير (بنك 2)',
      'en': 'System Too Lean (Bank 2)',
      'tr': 'Yakıt Karışımı Çok Fakir (Bank 2)',
    },
    'P0175': {
      'ar': 'خليط الوقود غني (بنك 2)',
      'en': 'System Too Rich (Bank 2)',
      'tr': 'Yakıt Karışımı Çok Zengin (Bank 2)',
    },
    'P0201': {
      'ar': 'خلل في دائرة بخاخ الوقود للأسطوانة 1',
      'en': 'Injector Circuit Malfunction - Cylinder 1',
      'tr': 'Enjektör Devre Arızası - Silindir 1',
    },
    'P0300': {
      'ar': 'تقطيع / عدم اشتعال عشوائي في عدة أسطوانات',
      'en': 'Random/Multiple Cylinder Misfire Detected',
      'tr': 'Rastgele/Çoklu Silindir Ateşleme Hatası',
    },
    'P0301': {
      'ar': 'عدم اشتعال (Misfire) في الأسطوانة رقم 1',
      'en': 'Cylinder 1 Misfire Detected',
      'tr': 'Silindir 1 Ateşleme Hatası',
    },
    'P0302': {
      'ar': 'عدم اشتعال (Misfire) في الأسطوانة رقم 2',
      'en': 'Cylinder 2 Misfire Detected',
      'tr': 'Silindir 2 Ateşleme Hatası',
    },
    'P0303': {
      'ar': 'عدم اشتعال (Misfire) في الأسطوانة رقم 3',
      'en': 'Cylinder 3 Misfire Detected',
      'tr': 'Silindir 3 Ateşleme Hatası',
    },
    'P0304': {
      'ar': 'عدم اشتعال (Misfire) في الأسطوانة رقم 4',
      'en': 'Cylinder 4 Misfire Detected',
      'tr': 'Silindir 4 Ateşleme Hatası',
    },
    'P0305': {
      'ar': 'عدم اشتعال (Misfire) في الأسطوانة رقم 5',
      'en': 'Cylinder 5 Misfire Detected',
      'tr': 'Silindir 5 Ateşleme Hatası',
    },
    'P0306': {
      'ar': 'عدم اشتعال (Misfire) في الأسطوانة رقم 6',
      'en': 'Cylinder 6 Misfire Detected',
      'tr': 'Silindir 6 Ateşleme Hatası',
    },
    'P0335': {
      'ar': 'خلل في دائرة حساس عمود الكرنك CKP',
      'en': 'Crankshaft Position Sensor A Circuit Malfunction',
      'tr': 'Krank Mili Konum Sensörü Devre Arızası',
    },
    'P0340': {
      'ar': 'خلل في دائرة حساس عمود الكامات CMP',
      'en': 'Camshaft Position Sensor Circuit Malfunction',
      'tr': 'Eksantrik Mili Konum Sensörü Devre Arızası',
    },
    'P0401': {
      'ar': 'تدفق نظام إعادة تدوير الغاز EGR غير كافٍ',
      'en': 'Exhaust Gas Recirculation Flow Insufficient',
      'tr': 'EGR Akışı Yetersiz',
    },
    'P0420': {
      'ar': 'كفاءة دبة التلوث (المحفّز) أقل من الحد المطلوب (بنك 1)',
      'en': 'Catalyst System Efficiency Below Threshold (Bank 1)',
      'tr': 'Katalitik Konvertör Verimliliği Eşiğin Altında (Bank 1)',
    },
    'P0430': {
      'ar': 'كفاءة دبة التلوث (المحفّز) أقل من الحد المطلوب (بنك 2)',
      'en': 'Catalyst System Efficiency Below Threshold (Bank 2)',
      'tr': 'Katalitik Konvertör Verimliliği Eşiğin Altında (Bank 2)',
    },
    'P0442': {
      'ar': 'تسرب بسيط في نظام تبخير الوقود EVAP',
      'en': 'EVAP Emission Control System Leak Detected (Small)',
      'tr': 'EVAP Sisteminde Küçük Kaçak Tespit Edildi',
    },
    'P0455': {
      'ar': 'تسرب كبير في نظام تبخير الوقود EVAP',
      'en': 'EVAP Emission Control System Leak Detected (Large)',
      'tr': 'EVAP Sisteminde Büyük Kaçak Tespit Edildi',
    },
    'P0500': {
      'ar': 'خلل في حساس سرعة السيارة VSS',
      'en': 'Vehicle Speed Sensor Malfunction',
      'tr': 'Araç Hız Sensörü Arızası',
    },
    'P0507': {
      'ar': 'سرعة الخمول (السلانسيه) أعلى من المتوقع',
      'en': 'Idle Control System RPM Higher Than Expected',
      'tr': 'Rölanti Devri Beklenenden Yüksek',
    },
    'P0562': {
      'ar': 'جهد النظام الكهربائي منخفض (تحقق من البطارية والدينمو)',
      'en': 'System Voltage Low',
      'tr': 'Sistem Voltajı Düşük',
    },
    'P0600': {
      'ar': 'خلل في اتصال وحدة التحكم بالمعلومات',
      'en': 'Serial Communication Link Malfunction',
      'tr': 'Seri İletişim Bağlantı Arızası',
    },
    'P0700': {
      'ar': 'طلب عطل من وحدة التحكم بناقل الحركة TCU',
      'en': 'Transmission Control System Malfunction',
      'tr': 'Şanzıman Kontrol Sistemi Arızası',
    },
    'U0100': {
      'ar': 'فقدان الاتصال بوحدة التحكم بالمحرك ECM/PCM',
      'en': 'Lost Communication With ECM/PCM',
      'tr': 'ECM/PCM ile İletişim Kaybedildi',
    },
    'U0101': {
      'ar': 'فقدان الاتصال بوحدة التحكم بناقل الحركة TCM',
      'en': 'Lost Communication With TCM',
      'tr': 'TCM ile İletişim Kaybedildi',
    },
    'U0121': {
      'ar': 'فقدان الاتصال بوحدة التحكم بالفرامل ABS',
      'en': 'Lost Communication With Anti-Lock Brake System (ABS)',
      'tr': 'ABS Kontrol Modülü ile İletişim Kaybedildi',
    },
    'U0151': {
      'ar': 'فقدان الاتصال بوحدة الوسائد الهوائية SRS',
      'en': 'Lost Communication With Restraints Control Module',
      'tr': 'Hava Yastığı (SRS) Modülü ile İletişim Kaybedildi',
    },
  };

  static String? describe(String code, String languageCode) {
    final normalized = code.trim().toUpperCase();
    final entry = _entries[normalized];
    if (entry == null) return null;
    return entry[languageCode] ?? entry['en'];
  }
}
