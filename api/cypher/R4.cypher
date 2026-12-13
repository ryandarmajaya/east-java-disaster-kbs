MATCH (k:Kejadian)-[:TERJADI_DI]->(w:Kabupaten),
      (k)-[:BERJENIS]->(j:JenisBencana)-[:TERMASUK]->(g:KelompokBencana),
      (k)-[:PADA_MUSIM]->(m:Musim)
WHERE g.nama IN ['Hidrometeorologi basah', 'Hidrometeorologi kering']
WITH w, j, m, count(DISTINCT k.tahun) AS tahun
WITH percentileCont(tahun, 0.75) AS ambang,
     collect({w: w, j: j, m: m, tahun: tahun}) AS semua
UNWIND semua AS x
WITH x, ambang
WHERE x.tahun >= ambang
WITH x.w AS w, x.j AS j, x.m AS m, x.tahun AS tahun
MERGE (w)-[r:BERULANG_PADA {musim: m.nama}]->(j)
  SET r.jumlah_tahun = tahun,
      r.aturan = 'R4';
