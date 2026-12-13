MERGE (p:PenandaKejadian {nama: 'Tidak lazim'})
WITH p
MATCH (k:Kejadian)-[:BERJENIS]->(:JenisBencana)
        -[:TERMASUK]->(g:KelompokBencana),
      (k)-[:PADA_MUSIM]->(m:Musim),
      (k)-[:DALAM_KONDISI]->(s:KondisiCuaca)
WHERE (g.nama = 'Hidrometeorologi basah'
       AND m.nama = 'Kemarau' AND s.nama = 'Kering')
   OR (g.nama = 'Hidrometeorologi kering'
       AND m.nama = 'Hujan' AND s.nama = 'Basah')
MERGE (k)-[r:DITANDAI]->(p)
  SET r.aturan = 'R5';
