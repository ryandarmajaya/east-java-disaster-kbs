MATCH (g:KelompokBencana)
WHERE g.nama IN ['Hidrometeorologi basah', 'Hidrometeorologi kering']
MATCH (w:Kabupaten)
OPTIONAL MATCH (k:Kejadian)-[:TERJADI_DI]->(w),
               (k)-[:BERJENIS]->(:JenisBencana)-[:TERMASUK]->(g)
WITH g, w, count(k) AS banyak
WITH g, percentileCont(banyak, 0.75) AS ambang,
     collect({w: w, banyak: banyak}) AS daftar
UNWIND daftar AS d
WITH g, ambang, d.w AS w, d.banyak AS banyak
WHERE banyak >= ambang
MERGE (w)-[r:RAWAN_TERHADAP]->(g)
  SET r.banyak = banyak,
      r.aturan = 'R6';
