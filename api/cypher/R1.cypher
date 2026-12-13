MATCH (k:Kejadian)-[:TERJADI_DI]->(w:Kabupaten)
WHERE k.jumlah > 0 AND k.jumlah < 1
WITH k.waktu AS waktu, k.kode_jenis AS kode,
     collect(k) AS anggota, count(DISTINCT w) AS wilayah
WHERE wilayah >= 2
MERGE (p:KandidatPeristiwa {waktu: waktu, kode_jenis: kode})
  SET p.aturan = 'R1',
      p.total_bobot = reduce(t = 0.0, a IN anggota | t + a.jumlah)
WITH p, anggota
UNWIND anggota AS a
MERGE (a)-[r:ANGGOTA_DARI]->(p)
  SET r.aturan = 'R1';
