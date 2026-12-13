CREATE CONSTRAINT IF NOT EXISTS FOR (p:Provinsi) REQUIRE p.nama IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (k:Kejadian) REQUIRE k.id IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (w:Kabupaten) REQUIRE w.nama IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (j:JenisBencana) REQUIRE j.nama IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (g:KelompokBencana) REQUIRE g.nama IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (c:CuacaMingguan) REQUIRE c.kunci IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (m:Musim) REQUIRE m.nama IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (s:KondisiCuaca) REQUIRE s.nama IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (pk:PenandaKejadian) REQUIRE pk.nama IS UNIQUE;

LOAD CSV WITH HEADERS FROM
  'file:///dibi_bnpb_with_weekly_weather.csv' AS baris
MERGE (p:Provinsi {nama: baris.Provinsi})
  ON CREATE SET p.kode = baris.`Kode Provinsi`
MERGE (w:Kabupaten {nama: baris.Kabupaten})
  ON CREATE SET w.kode = baris.`Kode Kabupaten`
MERGE (j:JenisBencana {nama: baris.`Jenis Bencana`})
MERGE (w)-[:BAGIAN_DARI]->(p);

UNWIND [
  ['Banjir', 'Hidrometeorologi basah'],
  ['Longsor', 'Hidrometeorologi basah'],
  ['Cuaca ekstrem', 'Hidrometeorologi basah'],
  ['Gelombang pasang / Abrasi', 'Hidrometeorologi basah'],
  ['Kekeringan', 'Hidrometeorologi kering'],
  ['Kebakaran hutan dan lahan', 'Hidrometeorologi kering'],
  ['Gempabumi', 'Geologi'],
  ['Erupsi gunung api', 'Geologi'],
  ['Tsunami', 'Geologi'],
  ['Gagal teknologi', 'Nonalam'],
  ['Kebakaran permukiman', 'Nonalam']
] AS p
MERGE (g:KelompokBencana {nama: p[1]})
WITH p, g
MATCH (j:JenisBencana {nama: p[0]})
MERGE (j)-[:TERMASUK]->(g);

UNWIND [['Hujan', [12, 1, 2, 3]], ['Peralihan', [4, 5, 10, 11]],
        ['Kemarau', [6, 7, 8, 9]]] AS item
MERGE (m:Musim {nama: item[0]})
  SET m.bulan = item[1];

UNWIND ['Basah', 'Kering'] AS nama_kondisi
MERGE (s:KondisiCuaca {nama: nama_kondisi})
  SET s.batas_mm = 150;

LOAD CSV WITH HEADERS FROM 'file:///tetangga_dibi.csv' AS r
MATCH (a:Kabupaten {nama: r.dari}), (b:Kabupaten {nama: r.ke})
MERGE (a)-[:BERTETANGGA_DENGAN]->(b);

LOAD CSV WITH HEADERS FROM
  'file:///dibi_bnpb_with_weekly_weather.csv' AS baris
MERGE (c:CuacaMingguan {
  kunci: baris.Kabupaten + '|' + baris.week_start_weather})
  ON CREATE SET
    c.awal_minggu = baris.week_start_weather,
    c.akhir_minggu = baris.week_end_weather,
    c.curah_hujan = toFloat(baris.precipitation_sum),
    c.total_hujan = toFloat(baris.rain_sum),
    c.jam_hujan = toFloat(baris.precipitation_hours),
    c.suhu_rata = toFloat(baris.temperature_2m_mean),
    c.suhu_maks = toFloat(baris.temperature_2m_max),
    c.suhu_min = toFloat(baris.temperature_2m_min),
    c.angin_maks = toFloat(baris.wind_speed_10m_max),
    c.hembusan_maks = toFloat(baris.wind_gusts_10m_max),
    c.hujan_1w = toFloat(baris.rainfall_prev_1w),
    c.hujan_2w = toFloat(baris.rainfall_prev_2w),
    c.hujan_4w = toFloat(baris.rainfall_prev_4w);

LOAD CSV WITH HEADERS FROM
  'file:///dibi_bnpb_with_weekly_weather.csv' AS baris
MATCH (w:Kabupaten {nama: baris.Kabupaten}),
      (j:JenisBencana {nama: baris.`Jenis Bencana`}),
      (c:CuacaMingguan {
        kunci: baris.Kabupaten + '|' + baris.week_start_weather})
MERGE (k:Kejadian {id: baris.id})
  SET k.waktu = baris.`Tanggal / Waktu Kejadian`,
      k.minggu = toInteger(baris.Minggu),
      k.bulan = toInteger(baris.Bulan),
      k.tahun = toInteger(baris.Tahun),
      k.kode_jenis = toInteger(baris.`Kode Jenis Kejadian`),
      k.nama_kejadian = baris.`Nama Kejadian`,
      k.jumlah = toFloat(baris.`Jumlah Kejadian`),
      k.meninggal = toInteger(baris.Meninggal),
      k.hilang = toInteger(baris.Hilang),
      k.luka = toInteger(baris.`Luka / Sakit`),
      k.menderita_mengungsi = toInteger(baris.menderita_mengungsi),
      k.rumah_rusak_berat = toInteger(baris.`Rumah Rusak Berat`),
      k.rumah_rusak_sedang = toInteger(baris.`Rumah Rusak Sedang`),
      k.rumah_rusak_ringan = toInteger(baris.`Rumah Rusak Ringan`),
      k.rumah_terendam = toInteger(baris.`Rumah Terendam`),
      k.satuan_pendidikan_rusak = toInteger(baris.`Satuan Pendidikan Rusak`),
      k.rumah_ibadat_rusak = toInteger(baris.`Rumah Ibadat Rusak`),
      k.fasilitas_kesehatan_rusak =
        toInteger(baris.`Fasilitas Pelayanan Kesehatan Rusak`),
      k.kantor_rusak = toInteger(baris.`Kantor Rusak`),
      k.jembatan_rusak = toInteger(baris.`Jembatan Rusak`)
MERGE (k)-[:BERJENIS]->(j)
MERGE (k)-[:TERJADI_DI]->(w)
MERGE (k)-[:DALAM_CUACA]->(c);

MATCH (k:Kejadian), (m:Musim)
WHERE k.bulan IN m.bulan
MERGE (k)-[:PADA_MUSIM]->(m);

MATCH (k:Kejadian)-[:DALAM_CUACA]->(c:CuacaMingguan), (s:KondisiCuaca)
WHERE (s.nama = 'Basah' AND c.hujan_4w >= s.batas_mm)
   OR (s.nama = 'Kering' AND c.hujan_4w < s.batas_mm)
MERGE (k)-[:DALAM_KONDISI]->(s);

