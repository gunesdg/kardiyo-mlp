// 13 klinik bulgunun tanımı (UCI Cleveland, final rapordaki açıklamalar).

class ChoiceOption {
  const ChoiceOption(this.value, this.tr, this.en);
  final double value;
  final String tr;
  final String en;
}

class ClinicalField {
  const ClinicalField({
    required this.index,
    required this.key,
    required this.tr,
    required this.en,
    this.helpTr = '',
    this.helpEn = '',
    this.unitTr = '',
    this.unitEn = '',
    this.shortTr = '',
    this.shortEn = '',
    this.options = const [],
    this.vertical = false,
    this.min = 0,
    this.max = 0,
    this.step = 1,
    this.decimals = 0,
    this.start = 0,
  });

  /// Modeldeki girdi sırası (0–12).
  final int index;
  final String key;
  final String tr;
  final String en;
  final String helpTr;
  final String helpEn;
  final String unitTr;
  final String unitEn;
  final String shortTr;
  final String shortEn;
  final List<ChoiceOption> options;
  final bool vertical;
  final double min;
  final double max;
  final double step;
  final int decimals;

  /// Sayısal alan boşken −/+ ile girilen ilk değer.
  final double start;

  bool get isChoice => options.isNotEmpty;

  String label(bool en) => en ? this.en : tr;
  String help(bool en) => en ? helpEn : helpTr;
  String unit(bool en) => en ? unitEn : unitTr;
  String short(bool en) => en ? shortEn : shortTr;

  String format(double v, bool en) {
    if (isChoice) {
      for (final o in options) {
        if (o.value == v) return en ? o.en : o.tr;
      }
    }
    final s = v.toStringAsFixed(decimals);
    return en ? s : s.replaceAll('.', ',');
  }
}

class FieldGroup {
  const FieldGroup(this.tr, this.en, this.fields);
  final String tr;
  final String en;
  final List<ClinicalField> fields;
  String title(bool en) => en ? this.en : tr;
}

class ClinicalFields {
  ClinicalFields._();

  static const age = ClinicalField(
      index: 0, key: 'age', tr: 'Yaş', en: 'Age', shortTr: 'Yaş', shortEn: 'Age',
      helpTr: 'Kaç yaşındasınız?', helpEn: 'How old are you?',
      unitTr: 'yıl', unitEn: 'years', min: 18, max: 100, step: 1, start: 50);
  static const sex = ClinicalField(
      index: 1, key: 'sex', tr: 'Cinsiyet', en: 'Sex', shortTr: 'Cins.', shortEn: 'Sex',
      options: [ChoiceOption(0, 'Kadın', 'Female'), ChoiceOption(1, 'Erkek', 'Male')]);
  static const cp = ClinicalField(
      index: 2, key: 'cp', tr: 'Göğüs ağrısı tipi', en: 'Chest pain type', shortTr: 'Ağrı', shortEn: 'Pain',
      helpTr: 'Ağrınızı en iyi anlatan seçenek', helpEn: 'The option that best describes your pain',
      vertical: true,
      options: [
        ChoiceOption(1, 'Tipik anjina (kalp kaynaklı klasik ağrı)', 'Typical angina'),
        ChoiceOption(2, 'Atipik anjina', 'Atypical angina'),
        ChoiceOption(3, 'Anjinal olmayan ağrı (kalp dışı)', 'Non-anginal pain'),
        ChoiceOption(4, 'Asemptomatik (ağrı yok)', 'Asymptomatic (no pain)'),
      ]);
  static const trestbps = ClinicalField(
      index: 3, key: 'trestbps', tr: 'İstirahat tansiyonu', en: 'Resting blood pressure', shortTr: 'Tans.', shortEn: 'BP',
      helpTr: 'Dinlenirken ölçülen büyük tansiyon', helpEn: 'Systolic pressure at rest',
      unitTr: 'mmHg', unitEn: 'mmHg', min: 80, max: 220, step: 5, start: 130);
  static const chol = ClinicalField(
      index: 4, key: 'chol', tr: 'Serum kolesterol', en: 'Serum cholesterol', shortTr: 'Kol.', shortEn: 'Chol',
      helpTr: 'Kandaki toplam kolesterol', helpEn: 'Total cholesterol in blood',
      unitTr: 'mg/dl', unitEn: 'mg/dl', min: 100, max: 600, step: 5, start: 240);
  static const fbs = ClinicalField(
      index: 5, key: 'fbs', tr: 'Açlık kan şekeri', en: 'Fasting blood sugar', shortTr: 'Şeker', shortEn: 'FBS',
      helpTr: '120 mg/dl üzerinde mi?', helpEn: 'Above 120 mg/dl?',
      options: [ChoiceOption(0, 'Hayır (≤ 120)', 'No (≤ 120)'), ChoiceOption(1, 'Evet (> 120)', 'Yes (> 120)')]);
  static const restecg = ClinicalField(
      index: 6, key: 'restecg', tr: 'İstirahat EKG sonucu', en: 'Resting ECG', shortTr: 'EKG', shortEn: 'ECG',
      helpTr: 'Dinlenirken çekilen EKG', helpEn: 'ECG taken at rest',
      vertical: true,
      options: [
        ChoiceOption(0, 'Normal', 'Normal'),
        ChoiceOption(1, 'ST-T dalga anormalliği', 'ST-T wave abnormality'),
        ChoiceOption(2, 'Sol ventrikül hipertrofisi', 'Left ventricular hypertrophy'),
      ]);
  static const thalach = ClinicalField(
      index: 7, key: 'thalach', tr: 'Maksimum nabız', en: 'Maximum heart rate', shortTr: 'Nabız', shortEn: 'HR',
      helpTr: 'Efor testinde ulaşılan en yüksek nabız', helpEn: 'Highest heart rate in the exercise test',
      unitTr: 'atım/dk', unitEn: 'bpm', min: 60, max: 220, step: 5, start: 150);
  static const exang = ClinicalField(
      index: 8, key: 'exang', tr: 'Egzersizde göğüs ağrısı', en: 'Exercise-induced angina', shortTr: 'Anjina', shortEn: 'Angina',
      helpTr: 'Efor sırasında göğüs ağrısı oldu mu?', helpEn: 'Chest pain during exercise?',
      options: [ChoiceOption(0, 'Hayır', 'No'), ChoiceOption(1, 'Evet', 'Yes')]);
  static const oldpeak = ClinicalField(
      index: 9, key: 'oldpeak', tr: 'ST depresyonu', en: 'ST depression', shortTr: 'ST↓', shortEn: 'ST↓',
      helpTr: 'Egzersizin neden olduğu ST çökmesi', helpEn: 'ST depression induced by exercise',
      unitTr: 'mm', unitEn: 'mm', min: 0, max: 6.5, step: 0.1, decimals: 1, start: 1.0);
  static const slope = ClinicalField(
      index: 10, key: 'slope', tr: 'ST segment eğimi', en: 'ST segment slope', shortTr: 'Eğim', shortEn: 'Slope',
      helpTr: 'Efor zirvesindeki eğim', helpEn: 'Slope at peak exercise',
      options: [ChoiceOption(1, 'Yukarı', 'Up'), ChoiceOption(2, 'Düz', 'Flat'), ChoiceOption(3, 'Aşağı', 'Down')]);
  static const ca = ClinicalField(
      index: 11, key: 'ca', tr: 'Büyük damar sayısı', en: 'Major vessels', shortTr: 'Damar', shortEn: 'Vessels',
      helpTr: 'Floroskopide boyanan ana damar sayısı', helpEn: 'Vessels coloured by fluoroscopy',
      options: [ChoiceOption(0, '0', '0'), ChoiceOption(1, '1', '1'), ChoiceOption(2, '2', '2'), ChoiceOption(3, '3', '3')]);
  static const thal = ClinicalField(
      index: 12, key: 'thal', tr: 'Talyum testi (thal)', en: 'Thallium test (thal)', shortTr: 'Thal', shortEn: 'Thal',
      helpTr: 'Kalp kasının kanlanma durumu', helpEn: 'Blood flow to the heart muscle',
      vertical: true,
      options: [
        ChoiceOption(3, 'Normal kan akışı', 'Normal'),
        ChoiceOption(6, 'Sabit kusur', 'Fixed defect'),
        ChoiceOption(7, 'Tersine çevrilebilir kusur', 'Reversible defect'),
      ]);

  /// Model girdi sırasıyla.
  static const List<ClinicalField> all = [
    age, sex, cp, trestbps, chol, fbs, restecg, thalach, exang, oldpeak, slope, ca, thal,
  ];

  static const List<FieldGroup> groups = [
    FieldGroup('Kişisel bilgiler', 'About you', [age, sex]),
    FieldGroup('Belirtiler', 'Symptoms', [cp, exang]),
    FieldGroup('Tahliller', 'Lab results', [trestbps, chol, fbs]),
    FieldGroup('EKG ve efor testi', 'ECG and exercise test', [restecg, thalach, oldpeak, slope]),
    FieldGroup('Görüntüleme', 'Imaging', [ca, thal]),
  ];

  /// Eski uygulamanın açılışta gösterdiği örnek hasta (sonuç: %67,57).
  static const List<double> example = [58, 0, 1, 140, 150, 0, 2, 135, 1, 1.8, 2, 2, 7];
}
