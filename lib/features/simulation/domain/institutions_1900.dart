part of 'institutions.dart';

/// Covers every polity in territories.psv. Internal divisions share the
/// charter and treasury of their parent. No random assignment of constitutions.
final foundations = _foundations();
Map<String, Foundation> _foundations() {
  final result = <String, Foundation>{};
  const rep = Regime.republic,
      elite = Regime.restricted,
      parliament = Regime.parliamentary,
      crown = Regime.crown,
      court = Regime.absolute,
      imperial = Regime.imperial,
      local = Regime.autonomous,
      colony = Regime.colonial,
      protector = Regime.protectorate;
  const industry = Economy.industry,
      trade = Economy.trade,
      farm = Economy.farm,
      export = Economy.export,
      herd = Economy.pastoral;
  const fleet = Forces.navy,
      draft = Forces.conscript,
      army = Forces.regular,
      militia = Forces.militia,
      fort = Forces.garrison;
  void add(
    String ids,
    Regime form,
    Economy economy,
    Forces forces,
    String law, {
    int term = 5,
    int? first,
    String? ruler,
    int change = 1920,
    String? heir,
  }) {
    for (final id in ids.split(' ')) {
      assert(!result.containsKey(id));
      result[id] = Foundation(
        form,
        economy,
        forces,
        law,
        term: term,
        first: first ?? 1900 + term,
        monarch: ruler,
        succession: change,
        heir: heir,
      );
    }
  }

  add(
    'USA',
    rep,
    industry,
    fleet,
    'Konstitusi federal 1787 · presiden melalui elektoral',
    term: 4,
  );
  add('MEX', elite, export, army, 'Konstitusi 1857 · Porfiriato', term: 4);
  add(
    'BRA',
    elite,
    export,
    army,
    'Konstitusi federal 1891 · oligarki negara bagian',
    term: 4,
    first: 1902,
  );
  add(
    'ARG',
    elite,
    export,
    draft,
    'Konstitusi federal 1853 · politik elite provinsi',
    term: 6,
    first: 1904,
  );
  add(
    'CHL',
    parliament,
    export,
    fleet,
    'Konstitusi 1833 · dominasi Kongres sejak 1891',
    term: 3,
  );
  add(
    'COL',
    elite,
    export,
    army,
    'Konstitusi sentralis 1886 · Perang Seribu Hari',
    term: 6,
    first: 1904,
  );
  add('VEN', elite, export, army, 'Federasi di bawah Cipriano Castro', term: 4);
  add(
    'PER',
    elite,
    export,
    army,
    'Konstitusi 1860 · Republik Aristokrat',
    term: 4,
    first: 1903,
  );
  add(
    'URY',
    elite,
    export,
    militia,
    'Konstitusi 1830 · presiden dipilih majelis',
    term: 4,
    first: 1903,
  );
  add(
    'BOL PRY',
    elite,
    farm,
    army,
    'Republik dengan hak pilih terbatas',
    term: 4,
  );
  add(
    'ECU',
    elite,
    export,
    army,
    'Konstitusi liberal 1897',
    term: 4,
    first: 1901,
  );
  add(
    'GTM HND NIC SLV',
    elite,
    export,
    army,
    'Kepresidenan kuat · persaingan elite dan tentara',
    term: 4,
  );
  add(
    'CRI',
    rep,
    export,
    militia,
    'Konstitusi 1871 · pemilihan bertingkat',
    term: 4,
    first: 1902,
  );
  add(
    'HTI DOM',
    elite,
    farm,
    army,
    'Republik · pengaruh panglima daerah',
    term: 4,
  );
  add(
    'GBR',
    crown,
    industry,
    fleet,
    'Konvensi Westminster · kabinet bertanggung jawab kepada Commons',
    term: 7,
    first: 1906,
    ruler: 'Victoria',
    change: 1901,
    heir: 'Edward VII',
  );
  add(
    'FRA',
    parliament,
    industry,
    draft,
    'Undang-undang konstitusional 1875 · Republik Ketiga',
    term: 4,
    first: 1902,
  );
  add(
    'DEU',
    imperial,
    industry,
    draft,
    'Konstitusi 1871 · Kaiser mengangkat kanselir',
    first: 1903,
    ruler: 'Wilhelm II',
    change: 1930,
    heir: 'Wilhelm',
  );
  add(
    'AUT',
    imperial,
    industry,
    draft,
    'Kompromi 1867 · dua parlemen dan urusan bersama',
    term: 6,
    first: 1901,
    ruler: 'Franz Joseph I',
    change: 1916,
    heir: 'Karl I',
  );
  add(
    'RUS',
    court,
    farm,
    draft,
    'Hukum Dasar 1832 · otokrasi Romanov tanpa Duma',
    term: 3,
    ruler: 'Nikolai II',
    change: 1925,
  );
  add(
    'TUR',
    court,
    farm,
    draft,
    'Konstitusi 1876 ditangguhkan · kekuasaan sultan',
    term: 3,
    ruler: 'Abdülhamid II',
    change: 1909,
    heir: 'Mehmed V',
  );
  add(
    'ITA',
    crown,
    trade,
    draft,
    'Statuto Albertino 1848',
    ruler: 'Umberto I',
    change: 1901,
    heir: 'Vittorio Emanuele III',
  );
  add(
    'ESP',
    crown,
    farm,
    army,
    'Konstitusi 1876 · pergiliran partai',
    ruler: 'Alfonso XIII · perwalian María Cristina',
    change: 1902,
    heir: 'Alfonso XIII',
  );
  add(
    'PRT',
    crown,
    trade,
    army,
    'Piagam 1826 · rotasi kabinet',
    term: 4,
    ruler: 'Carlos I',
    change: 1908,
    heir: 'Manuel II',
  );
  add(
    'BNL',
    crown,
    trade,
    fleet,
    'Grondwet 1887 · kabinet parlementer',
    term: 4,
    first: 1901,
    ruler: 'Wilhelmina',
    change: 1948,
    heir: 'Juliana',
  );
  add(
    'BEL',
    crown,
    industry,
    draft,
    'Konstitusi 1831 · suara jamak untuk pemilih tertentu',
    term: 4,
    ruler: 'Leopold II',
    change: 1909,
    heir: 'Albert I',
  );
  add(
    'LUX',
    crown,
    industry,
    militia,
    'Konstitusi 1868 · keharyapatihan',
    term: 6,
    ruler: 'Adolphe',
    change: 1905,
    heir: 'Guillaume IV',
  );
  add(
    'CHE',
    Regime.federal,
    trade,
    militia,
    'Konstitusi 1874 · tujuh anggota Dewan Federal',
    term: 3,
    first: 1902,
  );
  add(
    'DNK',
    imperial,
    trade,
    army,
    'Grundlov 1866 · kabinet pilihan raja',
    term: 3,
    ruler: 'Christian IX',
    change: 1906,
    heir: 'Frederik VIII',
  );
  add(
    'NOR',
    imperial,
    trade,
    army,
    'Uni personal · dua parlemen dan satu mahkota',
    term: 3,
    ruler: 'Oscar II',
    change: 1907,
    heir: 'Gustaf V',
  );
  add(
    'GRC',
    crown,
    trade,
    draft,
    'Konstitusi 1864',
    term: 4,
    ruler: 'Georgios I',
    change: 1913,
    heir: 'Konstantinos I',
  );
  add(
    'ROU',
    imperial,
    farm,
    draft,
    'Konstitusi 1866 · kolese pemilih',
    term: 4,
    ruler: 'Carol I',
    change: 1914,
    heir: 'Ferdinand I',
  );
  add(
    'SRB',
    imperial,
    farm,
    army,
    'Konstitusi 1869 dipulihkan',
    term: 3,
    ruler: 'Aleksandar I',
    change: 1903,
    heir: 'Petar I',
  );
  add(
    'MNE',
    court,
    herd,
    militia,
    'Kepangeranan Montenegro',
    term: 3,
    ruler: 'Nikola I',
  );
  add(
    'AND',
    Regime.council,
    herd,
    militia,
    'Dua pangeran bersama dan Dewan Umum',
    term: 4,
  );
  add(
    'JPN',
    imperial,
    trade,
    draft,
    'Konstitusi Meiji 1889 · kabinet menghadap kaisar',
    term: 4,
    first: 1902,
    ruler: 'Meiji',
    change: 1912,
    heir: 'Taishō',
  );
  add(
    'CHN',
    court,
    farm,
    army,
    'Dinasti Qing · pemerintahan istana dan birokrasi provinsi',
    term: 3,
    ruler: 'Guangxu · dominasi Cixi',
    change: 1908,
    heir: 'Puyi',
  );
  add(
    'KOR',
    court,
    farm,
    army,
    'Undang-undang kekaisaran 1899',
    term: 3,
    ruler: 'Gojong',
    change: 1907,
    heir: 'Sunjong',
  );
  add(
    'THA',
    court,
    export,
    army,
    'Sentralisasi kementerian Chakri',
    term: 3,
    ruler: 'Chulalongkorn',
    change: 1910,
    heir: 'Vajiravudh',
  );
  add(
    'IRN',
    court,
    trade,
    army,
    'Istana Qajar · tanpa Majelis nasional',
    term: 3,
    ruler: 'Mozaffar ad-Din Shah',
    change: 1907,
    heir: 'Mohammad Ali Shah',
  );
  add(
    'AFG',
    court,
    herd,
    army,
    'Keamiran · urusan luar negeri dibatasi',
    term: 3,
    ruler: 'Abdur Rahman Khan',
    change: 1901,
    heir: 'Habibullah Khan',
  );
  add(
    'NPL',
    court,
    farm,
    army,
    'Dinasti Shah · perdana menteri turun-temurun Rana',
    term: 3,
    ruler: 'Prithvi Bir Bikram Shah',
    change: 1911,
    heir: 'Tribhuvan',
  );
  add(
    'BTN',
    Regime.council,
    farm,
    militia,
    'Pemerintahan ganda agama dan sipil',
    term: 3,
  );
  add(
    'SAU',
    court,
    herd,
    militia,
    'Keamiran Rasyidi',
    term: 3,
    ruler: 'Abdulaziz bin Mutaib',
  );
  add(
    'OMN',
    court,
    trade,
    militia,
    'Kesultanan Al Bu Said',
    term: 3,
    ruler: 'Faisal bin Turki',
  );
  add(
    'ACE',
    court,
    export,
    militia,
    'Kesultanan dan jaringan ulama dalam perang',
    term: 3,
    ruler: 'Muhammad Daud Syah',
  );
  add(
    'TON',
    imperial,
    farm,
    militia,
    'Konstitusi 1875',
    ruler: 'George Tupou II',
    change: 1918,
    heir: 'Sālote Tupou III',
  );
  add(
    'MAR',
    court,
    farm,
    army,
    'Kesultanan Alawi · Makhzen',
    term: 3,
    ruler: 'Abdelaziz',
  );
  add(
    'ETH',
    court,
    farm,
    army,
    'Kekaisaran dan para ras daerah',
    term: 3,
    ruler: 'Menelik II',
    change: 1913,
    heir: 'Lij Iyasu',
  );
  add(
    'COD',
    court,
    export,
    fort,
    'Negara pribadi penguasa Belgia · konsesi karet',
    term: 3,
    ruler: 'Leopold II',
    change: 1909,
  );
  add(
    'TRG MRT',
    Regime.council,
    herd,
    militia,
    'Perundingan pemimpin konfederasi dan kabilah',
    term: 3,
  );
  add(
    'WAD SOK RAB ASH',
    court,
    farm,
    militia,
    'Istana dan kepala wilayah',
    term: 3,
    ruler: 'Penguasa setempat',
  );
  add(
    'LBR',
    elite,
    export,
    militia,
    'Konstitusi 1847 · dominasi True Whig',
    term: 2,
  );
  add(
    'TRV OFS',
    elite,
    export,
    militia,
    'Volksraad · hak politik burgher',
    term: 5,
  );
  add(
    'CAN',
    local,
    trade,
    militia,
    'British North America Act 1867 · dominion',
    ruler: 'Victoria',
    change: 1901,
    heir: 'Edward VII',
  );
  add(
    'AUS NZL NFL ZAF NAT',
    local,
    export,
    militia,
    'Koloni dengan kabinet bertanggung jawab',
    term: 3,
    ruler: 'Victoria',
    change: 1901,
    heir: 'Edward VII',
  );
  add(
    'BGR',
    local,
    farm,
    draft,
    'Konstitusi Tarnovo 1879',
    term: 4,
    ruler: 'Ferdinand I',
  );
  add(
    'FIN',
    local,
    trade,
    army,
    'Diet empat golongan · tekanan rusifikasi',
    term: 3,
    ruler: 'Nikolai II',
    change: 1925,
  );
  add(
    'ISL CRT',
    local,
    trade,
    militia,
    'Majelis otonom di bawah suzerenitas',
    term: 4,
  );
  add(
    'IDN',
    colony,
    export,
    fort,
    'Regeringsreglement 1854 · gubernur jenderal dan bupati',
  );
  add(
    'IND',
    colony,
    farm,
    fort,
    'Indian Councils Act 1892 · dewan penasihat terbatas',
  );
  add(
    'EGY',
    protector,
    export,
    fort,
    'Khedivat di bawah pendudukan Inggris',
    ruler: 'Abbas II',
  );
  add(
    'PHL CUB GUM PRI HAW',
    colony,
    export,
    fort,
    'Administrasi Amerika Serikat · transisi sipil dan militer',
    term: 4,
  );
  add(
    'POL BIH LBY YEM DZA',
    colony,
    farm,
    fort,
    'Administrasi provinsi kekaisaran',
  );
  add(
    'TUN ZAN MYS SAR BRN MDV',
    protector,
    trade,
    fort,
    'Penguasa lokal dan residen asing',
    ruler: 'Penguasa setempat',
  );
  add(
    'BUK KHI ARE KWT BWA LSO NGN SOM UGA',
    protector,
    herd,
    fort,
    'Perjanjian perlindungan dan pemerintahan tak langsung',
  );
  add(
    'HKG MAC MLT ADN CYP VIR CUW FJI TTO MUS TWN',
    colony,
    trade,
    fort,
    'Pelabuhan dan administrasi seberang laut',
  );
  add(
    'GRL FLK SAH SOL NAM',
    colony,
    herd,
    fort,
    'Pos dagang dan garnisun perbatasan',
  );
  add(
    'SUR TGO CMR TZA GNG GNQ GUF SEN GIN CIV SUD BEN DJI COG MDG VNM NCL BLZ JAM GUY SDN GMB SLE GHA NGA KEN MWI RHO LKA NBO PNG SLB ERI GNB AGO MOZ TLS',
    colony,
    export,
    fort,
    'Administrasi kolonial dan konsesi perdagangan',
  );
  assert(
    atlas1900.values.every((t) => result.containsKey(t.divisionOf ?? t.id)),
  );
  return Map.unmodifiable(result);
}
