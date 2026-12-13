// ============================================================
// Proposal Final Project — Rekayasa Sistem Berbasis Pengetahuan
// Struktur: BAB I Pendahuluan · BAB II Desain Sistem · BAB III Implementasi · BAB IV Hasil dan Pembahasan · BAB V Kesimpulan dan Saran · Lampiran
// Status: draf
// ============================================================

// ---------- Data isian ----------
#let judul-mk = "Laporan Final Project Rekayasa Sistem Berbasis Pengetahuan"
#let judul-proyek = "Sistem Berbasis Pengetahuan untuk Analisis Pola Kejadian Bencana Jawa Timur sebagai Pendukung Keputusan Mitigasi Bencana"

#let anggota = (
  (nama: "Muhammad Abid Baihaqi Al Faridzi", nrp: "5025241133"),
  (nama: "Lyonel Oliver Dwiputra", nrp: "5025241145"),
  (nama: "I Made Ryan Darmajaya", nrp: "5025241158"),
)
#let dosen = "Dr. Adhatus Solichah Ahmadiyah, S.Kom, M.Sc."

#let instansi = (
  "INSTITUT TEKNOLOGI SEPULUH NOPEMBER",
  "FAKULTAS TEKNOLOGI ELEKTRO DAN INFORMATIKA CERDAS",
  "DEPARTEMEN TEKNIK INFORMATIKA",
  "2026",
)
#let logo-instansi = "assets/its-logo.png"

// ---------- Pengaturan dokumen ----------
#set document(
  title: judul-mk + ": " + judul-proyek,
  author: anggota.map(a => a.nama),
)
#set page(
  paper: "a4",
  margin: (left: 4cm, top: 3cm, right: 3cm, bottom: 3cm),
  numbering: none,
)
#set text(font: "Times New Roman", size: 12pt, lang: "id")
#set par(leading: 6.92pt, spacing: 9.5pt, justify: true)

// #show regex("\bet al\.?"): "dkk."

#set list(indent: 1cm, body-indent: 0.6em, spacing: 8pt)
#set enum(indent: 1cm, body-indent: 0.6em, spacing: 8pt)
#show list: set par(first-line-indent: 0pt)
#show enum: set par(first-line-indent: 0pt)

#set figure(supplement: [Gambar], gap: 9pt)
#show figure.where(kind: table): set figure(supplement: [Tabel])
#show figure.where(kind: table): set figure.caption(position: top)
#show figure: set block(above: 14pt, below: 14pt)
#show figure: set par(first-line-indent: 0pt)
#show figure.caption: set text(size: 11pt)
#show table: set par(first-line-indent: 0pt, justify: false)

#let nomor-judul(..angka) = {
  let n = angka.pos()
  if n.len() == 1 [BAB #numbering("I", n.first())] else { numbering("1.1", ..n) }
}
#set heading(numbering: nomor-judul)

// Judul bab: "BAB I" di atas, nama bab di bawah, rata tengah
#show heading.where(level: 1): it => {
  pagebreak(weak: true)
  set par(first-line-indent: 0pt)
  set text(size: 12pt)
  align(center, block(below: 16pt, strong[
    #if it.numbering != none [#counter(heading).display(it.numbering) \ ]
    #it.body
  ]))
}
// Judul subbab dan sub-subbab: nomor diikuti judul pada baris yang sama (bawaan Typst)
#show heading.where(level: 2): set text(size: 12pt)
#show heading.where(level: 2): set block(above: 16pt, below: 9.5pt, sticky: true)
#show heading.where(level: 3): set text(size: 12pt)
#show heading.where(level: 3): set block(above: 14pt, below: 9.5pt, sticky: true)
#show heading.where(level: 2): set par(first-line-indent: 0pt)
#show heading.where(level: 3): set par(first-line-indent: 0pt)

// ============================================================
// HALAMAN JUDUL
// ============================================================
#{
  set par(justify: false, first-line-indent: 0pt)
  set text(size: 14pt, weight: "bold")
  set align(center)

  [#judul-mk]
  v(6pt)
  [#judul-proyek]

  v(1fr)
  if logo-instansi != none { image(logo-instansi, width: 160pt, height: 160pt, fit: "contain") }
  v(1fr)

  [Disusun Oleh:]
  v(6pt)
  block(width: 320pt, align(left, text(weight: "regular", anggota
    .enumerate()
    .map(((i, a)) => [#(i + 1). #a.nama (#a.nrp)])
    .join(linebreak()))))

  v(1fr)
  [Dosen Pengampu:]
  v(6pt)
  text(weight: "regular", dosen)

  v(1fr)
  pad(x: -30pt, instansi.join(linebreak()))
}

// ============================================================
// DAFTAR ISI
// ============================================================
#set page(numbering: "i")
#counter(page).update(1)

#align(center, strong[DAFTAR ISI])
#v(9.5pt)

#show outline.entry.where(level: 1): set text(weight: "bold")
#outline(title: none, depth: 2, indent: 1.5em)

// ============================================================
// BAB I — PENDAHULUAN
// ============================================================
#set page(numbering: "1")
#counter(page).update(1)
#set par(first-line-indent: (amount: 1cm, all: true))

= PENDAHULUAN

== Latar Belakang

Indonesia merupakan negara dengan tingkat risiko bencana alam sangat tinggi, menempati peringkat ke-2 dari 193 negara pada _WorldRiskReport 2024_ dengan skor indeks sebesar 41,13 @worldriskreport2024. Pada tingkat daerah, Provinsi Jawa Timur tercatat memiliki skor Indeks Risiko Bencana sebesar 113,70 (kelas risiko sedang) dalam Indeks Risiko Bencana Indonesia (IRBI) Tahun 2024 @bnpb2024irbi serta menjadi salah satu provinsi dengan frekuensi kejadian bencana tertinggi secara nasional. Berdasarkan himpunan catatan Data Informasi Bencana Indonesia (DIBI) @bnpbdibi pada periode 30 Januari 2008 sampai 22 November 2026, Jawa Timur mencatat 5.804 kejadian bencana di seluruh 38 kabupaten/kota. Sebanyak 98,2% (5.698 kejadian) di antaranya merupakan bencana hidrometeorologi yang didominasi oleh cuaca ekstrem (1.961 kejadian), banjir (1.930 kejadian), tanah longsor (793 kejadian), kebakaran hutan dan lahan (761 kejadian), serta kekeringan (224 kejadian). Dampak kumulatif seluruh kejadian tersebut mencapai 783 korban meninggal dan hilang, 31.977 warga luka/sakit, lebih dari 5,98 juta jiwa menderita/mengungsi, 146.929 rumah rusak, dan 1,02 juta rumah terendam.

Meskipun catatan kejadian tersebut tersedia dalam jumlah besar, data DIBI tersimpan secara terfragmentasi sebagai baris-baris observasi tunggal yang berdiri sendiri, dengan masing-masing baris hanya mencatat satu kejadian di satu kabupaten/kota pada satu tanggal. Hubungan antarkejadian berdasarkan konteks cuaca, musim, persinggungan batas administratif antarwilayah, maupun pengelompokan jenis bencana tidak tertulis secara eksplisit pada tabel data. Padahal, dominasi bencana hidrometeorologi yang mencapai 98,2% menandakan keterkaitan erat antara kejadian bencana dengan dinamika curah hujan dan musim, serta kecenderungan satu peristiwa meluas melampaui batas satu kabupaten/kota. Menemukan pola tersembunyi secara manual dari ribuan baris catatan, seperti peristiwa yang terpecah lintas wilayah, klaster wilayah bertetangga yang terdampak serentak, pola berulang musiman, kejadian anomali terhadap kondisi cuaca, hingga prioritas wilayah, memakan waktu dan berisiko melewatkan keterkaitan penting bagi perencanaan mitigasi.

Permasalahan keterhubungan data dan pengetahuan tersebut dapat diatasi melalui pendekatan sistem berbasis pengetahuan (_knowledge-based system_), yaitu sistem yang memformalkan fakta dan aturan secara eksplisit agar mampu menurunkan informasi baru sekaligus menjelaskan asal-usul penalarannya @turban1998dss. Dalam ranah kebencanaan, kajian terdahulu menunjukkan bahwa pendekatan graf pengetahuan spasial-temporal (_spatio-temporal knowledge graph_) efektif untuk mengintegrasikan data heterogen seperti catatan bencana, cuaca, dan wilayah, serta menerjemahkan pengetahuan pakar menjadi aturan inferensi guna mendukung pemantauan dan analisis risiko @zhang2023agrometeo @hogan2021kg. Secara representasi, _semantic network_ memodelkan konsep sebagai simpul (_node_) dan hubungan bermakna sebagai sisi berarah @sowa1992semantic, yang dapat diimplementasikan secara operasional pada basis data graf Neo4j dengan bahasa kueri deklaratif Cypher @francis2018cypher. Pendekatan hibrida antara _semantic graph_ dan aturan implikasi Cypher memungkinkan penelusuran relasi spasial-temporal bertingkat (_multi-hop_), penalaran berantai (_rule chaining_) dengan menyimpan kembali fakta baru ke dalam graf, serta keterlacakan (_provenance_) setiap kesimpulan hingga ke catatan asalnya.

Berdasarkan permasalahan dan landasan ilmiah tersebut, proyek ini mengembangkan sistem berbasis pengetahuan kebencanaan Provinsi Jawa Timur pada _semantic graph_ Neo4j yang mengintegrasikan catatan historis DIBI @bnpbdibi, data cuaca mingguan Open-Meteo @zippenfenig2023openmeteo, topologi kabupaten/kota bertetangga @hapsara2019atlas, serta pengetahuan domain kebencanaan dan klimatologi @bnpb2023juklak @bnpb2025buletin @bmkg2026kemarau @ulfah2015musim. Sistem menerapkan aturan inferensi Cypher untuk menemukan pola kejadian yang tidak tercatat langsung di data. Sesuai perannya sebagai sistem pendukung keputusan, sistem hanya menyajikan hasil inferensi beserta aturan pembentuk dan bukti datanya, sedangkan penetapan tindakan mitigasi teknis tetap berada di tangan pakar serta BNPB/BPBD berdasarkan konteks lapangan.

== Rumusan Masalah

+ Bagaimana merepresentasikan data historis kejadian bencana DIBI, data cuaca mingguan Open-Meteo, topologi kabupaten/kota bertetangga, dan pengetahuan domain kebencanaan-klimatologi Jawa Timur ke dalam _semantic graph_ Neo4j secara terstruktur dan konsisten?
+ Bagaimana merumuskan dan mengimplementasikan aturan inferensi implikasi berbasis kueri Cypher, termasuk penalaran berantai, untuk menemukan pola kejadian bencana yang tidak tercatat langsung pada data historis?
+ Bagaimana menyajikan hasil inferensi beserta aturan pembentuk dan data pendukungnya serta mengevaluasi kewajarannya agar dapat dimanfaatkan pakar dan BPBD sebagai dasar pengambilan keputusan mitigasi bencana?

== Tujuan

+ Membangun basis pengetahuan kebencanaan Provinsi Jawa Timur dalam bentuk _semantic graph_ Neo4j yang mengintegrasikan 5.804 catatan historis DIBI, data cuaca mingguan Open-Meteo, topologi 69 pasang kabupaten/kota bertetangga, dan lima fakta pengetahuan domain secara terstruktur dan konsisten.
+ Merumuskan serta mengimplementasikan delapan aturan inferensi implikasi berbasis kueri Cypher untuk menghasilkan pola lintas wilayah, klaster spasial, kejadian berdampak besar, pola berulang musiman, kejadian tidak lazim, wilayah rawan, wilayah prioritas tinggi, dan rekomendasi kesiapsiagaan.
+ Menyajikan setiap pola hasil inferensi lengkap dengan kode aturan pembentuk dan catatan pendukungnya dalam bentuk website serta mengevaluasi kewajarannya terhadap data dan referensi sehingga dapat dimanfaatkan pakar sebagai daftar kerja berbasis bukti dalam menentukan langkah mitigasi serta koordinasi lintas wilayah.

== Manfaat

- *Bagi BPBD dan pengambil keputusan:* pola kejadian dapat dilihat tanpa memilah data secara manual sehingga keputusan mitigasi berpotensi diambil lebih cepat.
- *Bagi pemerintah daerah:* keterkaitan kejadian antarwilayah dapat diketahui, sehingga koordinasi mitigasi dapat direncanakan lebih awal.
- *Bagi pembelajaran RSBP:* penerapan materi kuliah pada data nyata.

== Batasan

+ Cakupan wilayah dibatasi pada 38 kabupaten/kota di Provinsi Jawa Timur dengan data historis DIBI periode 30 Januari 2008 sampai 22 November 2026, serta batas musim dan penggolongan jenis bencana yang disederhanakan dari referensi resmi agar berlaku seragam untuk seluruh provinsi.
+ Data cuaca yang digunakan beresolusi mingguan dan hanya tersedia pada minggu yang memiliki catatan kejadian bencana.
+ Data diolah secara statis dari berkas historis (tidak terhubung secara waktu nyata) dan tidak mencakup variabel fisik maupun operasional lapangan seperti topografi, daerah aliran sungai, infrastruktur lokal, atau anggaran BPBD.
+ Basis data graf bekerja dengan asumsi dunia tertutup (_closed world assumption_), sehingga ketiadaan catatan pada suatu wilayah atau waktu dihitung bernilai nol dan bukan pembuktian bahwa kejadian tidak terjadi di lapangan.
+ Aturan inferensi menyatakan keterkaitan pola pada data historis, bukan prediksi kejadian maupun hubungan sebab-akibat.

// ============================================================
// BAB II — DESAIN SISTEM
// ============================================================

// ---------- Komponen diagram alur sistem (Typst murni, palet #E4D9F7, font Poppins) ----------
#let diagram-alur = {
  // Palet warna utama berbasis #E4D9F7
  let c-utama = rgb("#E4D9F7")
  let c-muda = rgb("#F6F2FD")
  let c-garis = rgb("#D5C5F2")
  let c-garis-kuat = rgb("#C5B1EA")
  let c-sedang = rgb("#B29AD9")
  let c-aksen = rgb("#8F78BA")
  let c-panah = rgb("#7E68A8")
  let c-label = rgb("#6D5696")
  let c-sub = rgb("#5A4B75")
  let c-gelap = rgb("#3B2A5A")
  let c-judul = rgb("#2E1F47")
  let c-grid = rgb("#EFE8FB")
  let grad-panggung = gradient.linear(c-muda, c-utama, angle: 90deg)

  // Panah kecil berarah untuk ilustrasi graf
  let panah-kecil(dari, ke, putus: false) = {
    let dx = (ke.at(0) - dari.at(0)).pt()
    let dy = (ke.at(1) - dari.at(1)).pt()
    let sudut = calc.atan2(dx, dy)
    place(top + left, line(
      start: dari,
      end: ke,
      stroke: (thickness: 0.7pt, paint: c-panah, dash: if putus { (2pt, 1.3pt) } else { none }),
    ))
    if not putus {
      place(
        top + left,
        dx: ke.at(0) - 2.6pt,
        dy: ke.at(1) - 1.4pt,
        rotate(sudut, origin: right + horizon, polygon(fill: c-panah, (0pt, 0pt), (2.6pt, 1.4pt), (0pt, 2.8pt))),
      )
    }
  }

  // Simpul kecil untuk ilustrasi Semantic Graph
  let simpul-mini(x, y, r, teks, isi, tepi: c-aksen, warna-teks: c-gelap, uk: 3.5pt, tebal: 0.7pt) = {
    place(top + left, dx: x - r, dy: y - r, circle(
      radius: r,
      fill: isi,
      stroke: tebal + tepi,
      inset: 0pt,
      align(center + horizon, text(font: "Poppins", size: uk, weight: "bold", fill: warna-teks, teks)),
    ))
  }

  // Ilustrasi 1: Data Historis (.CSV + Awan Cuaca + Pin Peta)
  let ilustrasi-data = box(width: 76pt, height: 52pt, {
    // Dokumen tabel CSV
    place(top + left, dx: 5pt, dy: 9.5pt, block(
      width: 38pt,
      height: 37pt,
      radius: 2.5pt,
      fill: white,
      stroke: 0.6pt + c-garis-kuat,
      clip: true,
      inset: 0pt,
      {
        place(top + left, rect(width: 100%, height: 7.5pt, fill: c-utama))
        place(top + left, line(start: (3.5pt, 3.8pt), end: (10.5pt, 3.8pt), stroke: (thickness: 1pt, paint: c-panah, cap: "round")))
        place(top + left, line(start: (14.5pt, 3.8pt), end: (23.5pt, 3.8pt), stroke: (thickness: 1pt, paint: c-panah, cap: "round")))
        place(top + left, line(start: (27.5pt, 3.8pt), end: (34.5pt, 3.8pt), stroke: (thickness: 1pt, paint: c-panah, cap: "round")))
        place(top + left, line(start: (12.5pt, 7.5pt), end: (12.5pt, 37pt), stroke: 0.45pt + c-grid))
        place(top + left, line(start: (25.5pt, 7.5pt), end: (25.5pt, 37pt), stroke: 0.45pt + c-grid))
        for y in (15pt, 22.5pt, 30pt) {
          place(top + left, line(start: (0pt, y), end: (38pt, y), stroke: 0.5pt + c-muda))
        }
        // Baris data tersimulasi
        let baris = (
          (10pt, 7.5pt, 8pt, 7pt, c-utama),
          (17.5pt, 6.5pt, 9pt, 5.5pt, c-garis-kuat),
          (25pt, 8pt, 7pt, 7.5pt, c-utama),
          (32pt, 6pt, 8.5pt, 6.5pt, c-garis-kuat),
        )
        for (y, w1, w2, w3, c2) in baris {
          place(top + left, dx: 2.5pt, dy: y, rect(width: w1, height: 2.2pt, radius: 1pt, fill: c-garis))
          place(top + left, dx: 15pt, dy: y, rect(width: w2, height: 2.2pt, radius: 1pt, fill: c2))
          place(top + left, dx: 28pt, dy: y, rect(width: w3, height: 2.2pt, radius: 1pt, fill: c-sedang))
        }
      },
    ))
    // Lencana .CSV
    place(top + left, dx: 3pt, dy: 5pt, rect(
      width: 17pt,
      height: 7pt,
      radius: 2pt,
      fill: c-label,
      inset: 0pt,
      align(center + horizon, text(font: "Poppins", size: 4.1pt, weight: "bold", fill: white, ".CSV")),
    ))

    // Ikon Cuaca (Open-Meteo)
    place(top + left, dx: 47pt, dy: 4pt, rect(
      width: 24.5pt,
      height: 21pt,
      radius: 3.5pt,
      fill: white,
      stroke: 0.5pt + c-garis-kuat,
      inset: 0pt,
      {
        // Matahari lembut
        place(top + left, dx: 14pt, dy: 3.5pt, circle(radius: 3pt, fill: c-utama, stroke: 0.45pt + c-garis-kuat))
        // Awan (gabungan lingkaran + alas membulat)
        place(top + left, dx: 4.5pt, dy: 8pt, circle(radius: 2.8pt, fill: c-garis-kuat))
        place(top + left, dx: 7.5pt, dy: 5.5pt, circle(radius: 4.2pt, fill: c-garis-kuat))
        place(top + left, dx: 13pt, dy: 7.5pt, circle(radius: 3.2pt, fill: c-garis-kuat))
        place(top + left, dx: 5pt, dy: 10pt, rect(width: 13.5pt, height: 3.6pt, radius: 1.8pt, fill: c-garis-kuat))
        // Tetes hujan
        for x in (8.5pt, 12.5pt, 16.5pt) {
          place(top + left, line(start: (x, 15pt), end: (x - 1.2pt, 18pt), stroke: (thickness: 0.9pt, paint: c-label, cap: "round")))
        }
      },
    ))

    // Ikon Peta & Ketetanggaan (38 kab/kota)
    place(top + left, dx: 47pt, dy: 28pt, rect(
      width: 24.5pt,
      height: 19.5pt,
      radius: 3.5pt,
      fill: white,
      stroke: 0.5pt + c-garis-kuat,
      inset: 0pt,
      {
        place(top + left, line(start: (6pt, 13.5pt), end: (12.5pt, 9.5pt), stroke: 0.7pt + c-garis-kuat))
        place(top + left, line(start: (12.5pt, 9.5pt), end: (18.5pt, 14pt), stroke: 0.7pt + c-garis-kuat))
        place(top + left, line(start: (6pt, 13.5pt), end: (18.5pt, 14pt), stroke: (thickness: 0.6pt, paint: c-utama, dash: (1.3pt, 1pt))))
        place(top + left, dx: 4.4pt, dy: 11.9pt, circle(radius: 1.6pt, fill: c-sedang))
        place(top + left, dx: 16.9pt, dy: 12.4pt, circle(radius: 1.6pt, fill: c-sedang))
        // Pin lokasi
        place(top + left, curve(
          fill: c-panah,
          curve.move((12.5pt, 3.5pt)),
          curve.cubic((10.4pt, 3.5pt), (9pt, 5pt), (9pt, 6.8pt)),
          curve.cubic((9pt, 9.1pt), (12.5pt, 12pt), (12.5pt, 12pt)),
          curve.cubic((12.5pt, 12pt), (16pt, 9.1pt), (16pt, 6.8pt)),
          curve.cubic((16pt, 5pt), (14.6pt, 3.5pt), (12.5pt, 3.5pt)),
          curve.close(),
        ))
        place(top + left, dx: 11.2pt, dy: 5.4pt, circle(radius: 1.3pt, fill: white))
      },
    ))
  })

  // Ilustrasi 2: Semantic Graph (Neo4j)
  let ilustrasi-graf = box(width: 76pt, height: 52pt, {
    // Lingkaran bantu putus-putus
    place(top + left, dx: 17.5pt, dy: 5.5pt, circle(
      radius: 20.5pt,
      fill: none,
      stroke: (thickness: 0.45pt, paint: c-garis-kuat, dash: (1.5pt, 1.5pt)),
    ))
    // Relasi berarah dari Kejadian
    panah-kecil((32pt, 21pt), (20.5pt, 14pt))
    panah-kecil((44pt, 21pt), (55.5pt, 14pt))
    panah-kecil((32pt, 29pt), (20.5pt, 36.5pt))
    panah-kecil((44pt, 29pt), (55.5pt, 36.5pt))
    panah-kecil((55.5pt, 41.5pt), (44.5pt, 44pt))
    panah-kecil((20.5pt, 41.5pt), (31.5pt, 44pt), putus: true)
    // Self-loop ketetanggaan pada simpul Kab
    place(top + left, curve(
      stroke: 0.6pt + c-panah,
      curve.move((8.5pt, 38pt)),
      curve.cubic((2.5pt, 34.5pt), (2.5pt, 46.5pt), (8.5pt, 43pt)),
    ))
    // Lencana Neo4j
    place(top + left, dx: 29pt, dy: 2.5pt, rect(
      width: 18pt,
      height: 6.5pt,
      radius: 3.25pt,
      fill: white,
      stroke: 0.45pt + c-garis-kuat,
      inset: 0pt,
      align(center + horizon, text(font: "Poppins", size: 3.9pt, weight: "bold", fill: c-sub, "Neo4j")),
    ))
    // Simpul-simpul graf
    simpul-mini(38pt, 25pt, 8pt, "Kej", c-garis-kuat, tepi: c-panah, warna-teks: c-judul, uk: 4.3pt, tebal: 0.8pt)
    simpul-mini(14pt, 10.5pt, 6.75pt, "Cuaca", c-utama, uk: 3.3pt)
    simpul-mini(62pt, 10.5pt, 6.75pt, "Musim", c-utama, uk: 3.2pt)
    simpul-mini(14pt, 40.5pt, 6.75pt, "Kab", c-utama, uk: 3.5pt)
    simpul-mini(62pt, 40.5pt, 6.75pt, "Jenis", c-utama, uk: 3.5pt)
    simpul-mini(38pt, 44.5pt, 5.25pt, "Kel", white, uk: 3.5pt)
  })

  // Ilustrasi 3: Mesin Inferensi (Roda Gigi + Kartu Aturan Cypher Berantai)
  let ilustrasi-inferensi = box(width: 76pt, height: 52pt, {
    // Roda gigi di kanan atas
    let gx = 65pt
    let gy = 14pt
    for a in (0deg, 45deg, 90deg, 135deg) {
      place(top + left, dx: gx - 1.15pt, dy: gy - 8pt, rotate(
        a,
        origin: center + horizon,
        rect(width: 2.3pt, height: 16pt, radius: 0.6pt, fill: c-sedang),
      ))
    }
    place(top + left, dx: gx - 6pt, dy: gy - 6pt, circle(radius: 6pt, fill: c-utama, stroke: 0.6pt + c-aksen))
    place(top + left, dx: gx - 2.5pt, dy: gy - 2.5pt, circle(radius: 2.5pt, fill: white, stroke: 0.65pt + c-panah))

    // Kartu Lapisan 1: R1-R6
    place(top + left, dx: 3.5pt, dy: 5pt, block(
      width: 52pt,
      height: 18pt,
      radius: 3pt,
      fill: white,
      stroke: 0.6pt + c-garis-kuat,
      clip: true,
      inset: 0pt,
      {
        place(top + left, rect(width: 2.5pt, height: 100%, fill: c-garis-kuat))
        place(top + left, dx: 5pt, dy: 3pt, rect(
          width: 17pt,
          height: 6pt,
          radius: 1.5pt,
          fill: c-utama,
          inset: 0pt,
          align(center + horizon, text(font: "Poppins", size: 3.9pt, weight: "bold", fill: c-gelap, "R1-R6")),
        ))
        place(top + left, dx: 24pt, dy: 4.1pt, text(font: "Poppins", size: 3.9pt, weight: "semibold", fill: c-gelap, "Aturan Dasar"))
        place(top + left, dx: 5pt, dy: 11.2pt, text(font: "Poppins", size: 3.9pt, weight: "medium", fill: c-sub)[MATCH #text(weight: "bold", fill: c-label)[#sym.arrow.r] MERGE])
      },
    ))

    // Panah berantai antar lapisan
    place(top + left, line(start: (34.5pt, 23pt), end: (34.5pt, 28pt), stroke: 0.8pt + c-panah))
    place(top + left, dx: 33.1pt, dy: 27pt, polygon(fill: c-panah, (0pt, 0pt), (2.8pt, 0pt), (1.4pt, 2.4pt)))

    // Kartu Lapisan 2: R7-R8
    place(top + left, dx: 9.5pt, dy: 29.5pt, block(
      width: 62pt,
      height: 18pt,
      radius: 3pt,
      fill: white,
      stroke: 0.6pt + c-sedang,
      clip: true,
      inset: 0pt,
      {
        place(top + left, rect(width: 2.5pt, height: 100%, fill: c-aksen))
        place(top + left, dx: 5pt, dy: 3pt, rect(
          width: 17pt,
          height: 6pt,
          radius: 1.5pt,
          fill: c-utama,
          inset: 0pt,
          align(center + horizon, text(font: "Poppins", size: 3.9pt, weight: "bold", fill: c-gelap, "R7-R8")),
        ))
        place(top + left, dx: 24pt, dy: 4.1pt, text(font: "Poppins", size: 3.9pt, weight: "semibold", fill: c-gelap, "Berantai"))
        place(top + left, dx: 5pt, dy: 11.2pt, text(font: "Poppins", size: 3.9pt, weight: "medium", fill: c-sub)[IF fakta #text(weight: "bold", fill: c-label)[#sym.arrow.r] rekomendasi])
      },
    ))
  })

  // Ilustrasi 4: Pola Kejadian (Laporan Prioritas + Pakar + Kaca Pembesar Audit)
  let ilustrasi-keluaran = box(width: 76pt, height: 52pt, {
    // Kartu laporan dan grafik batang prioritas
    place(top + left, dx: 4.5pt, dy: 5pt, block(
      width: 48pt,
      height: 42pt,
      radius: 3pt,
      fill: white,
      stroke: 0.6pt + c-garis-kuat,
      clip: true,
      inset: 0pt,
      {
        place(top + left, rect(width: 100%, height: 7.5pt, fill: c-utama))
        place(top + left, dx: 3pt, dy: 2.6pt, circle(radius: 1.1pt, fill: c-aksen))
        place(top + left, dx: 6.5pt, dy: 2.6pt, circle(radius: 1.1pt, fill: c-sedang))
        place(top + left, dx: 11.5pt, dy: 1.8pt, text(font: "Poppins", size: 3.7pt, weight: "bold", fill: c-gelap, "Pola & Bukti"))

        place(top + left, dx: 3.5pt, dy: 9.8pt, text(font: "Poppins", size: 3.6pt, weight: "bold", fill: c-gelap, "Prioritas R7"))
        for (y, w, isi) in ((15pt, 33pt, c-aksen), (19.5pt, 26pt, c-sedang), (24pt, 21pt, c-utama), (28.5pt, 18pt, rgb("#eae1f9"))) {
          place(top + left, dx: 3.5pt, dy: y, rect(width: 38pt, height: 3pt, radius: 1.5pt, fill: c-muda))
          place(top + left, dx: 3.5pt, dy: y, rect(width: w, height: 3pt, radius: 1.5pt, fill: isi))
        }
        // place(top + left, line(start: (3.5pt, 30pt), end: (44.5pt, 30pt), stroke: 0.45pt + c-grid))
        
        // place(top + left, dx: 3.5pt, dy: 32.5pt, rect(
        //   width: 41pt,
        //   height: 6.5pt,
        //   radius: 1.8pt,
        //   fill: c-utama,
        //   stroke: 0.35pt + c-garis-kuat,
        //   inset: 0pt,
        //   align(center + horizon, text(font: "Poppins", size: 3.7pt, weight: "semibold", fill: c-gelap)[]),
        // ))
      },
    ))

    // Ikon Pakar / BPBD (kanan atas)
    place(top + left, dx: 55.5pt, dy: 6pt, circle(
      radius: 8pt,
      fill: white,
      stroke: 0.7pt + c-garis-kuat,
      inset: 0pt,
      {
       place(top + left, dx: 3.8pt, dy: 1.5pt, circle(radius: 2.2pt, fill: c-panah))
       place(top + left, dx: -2pt, dy: -2.8pt, curve(
          fill: c-panah,
          curve.move((3.8pt, 12.5pt)),
          curve.cubic((3.8pt, 9.6pt), (5.8pt, 8.7pt), (8pt, 8.7pt)),
          curve.cubic((10.2pt, 8.7pt), (12.2pt, 9.6pt), (12.2pt, 12.5pt)),
          curve.close()
        ))
      },
    ))

    // Kaca pembesar keterlacakan + centang (kanan bawah)
    place(top + left, line(start: (66.5pt, 41.5pt), end: (71pt, 46pt), stroke: (thickness: 1.6pt, paint: c-label, cap: "round")))
    place(top + left, dx: 56pt, dy: 30.5pt, circle(
      radius: 6.5pt,
      fill: white,
      stroke: 0.9pt + c-label,
      inset: 0pt,
      align(center + horizon, curve(
        stroke: (thickness: 1.1pt, paint: c-panah, cap: "round", join: "round"),
        curve.move((0pt, 2pt)),
        curve.line((2pt, 4pt)),
        curve.line((5.6pt, 0pt)),
      )),
    ))
  })

  // Template satu kartu tahap alur sistem
  let kartu-alur(nomor, tag, judul, sub, ilustrasi) = {
    block(
      width: 86pt,
      height: 98pt,
      radius: 5.5pt,
      fill: white,
      stroke: 0.6pt + c-garis,
      clip: true,
      inset: 0pt,
      {
        // Garis aksen atas #E4D9F7
        place(top + left, rect(width: 100%, height: 3pt, fill: c-utama))
        // Baris lencana nomor + tag tahap
        place(top + left, dx: 5pt, dy: 6.5pt, rect(
          width: 12pt,
          height: 8pt,
          radius: 4pt,
          fill: c-utama,
          stroke: 0.4pt + c-garis-kuat,
          inset: 0pt,
          align(center + horizon, text(font: "Poppins", size: 4.7pt, weight: "bold", fill: c-gelap, nomor)),
        ))
        place(top + right, dx: -5pt, dy: 8pt, text(font: "Poppins", size: 4.2pt, weight: "bold", tracking: 0.3pt, fill: c-label, tag))
        // Panggung ilustrasi
        place(top + left, dx: 5pt, dy: 17.5pt, rect(
          width: 76pt,
          height: 52pt,
          radius: 4.5pt,
          fill: grad-panggung,
          stroke: 0.45pt + c-garis,
          inset: 0pt,
          ilustrasi,
        ))
        // Judul & subjudul kartu
        place(top + center, dy: 74pt, text(font: "Poppins", size: 7.2pt, weight: "bold", fill: c-judul, judul))
        place(top + center, dy: 84pt, text(font: "Poppins", size: 5.3pt, fill: c-sub, sub))
      },
    )
  }

  // Panah transisi antarkartu
  let panah-antar(x, teks) = {
    place(top + left, dx: x, dy: 43pt, box(width: 15pt, align(center, text(font: "Poppins", size: 4.4pt, weight: "bold", fill: c-label, teks))))
    place(top + left, line(start: (x + 1pt, 50pt), end: (x + 12pt, 50pt), stroke: 1pt + c-label))
    place(top + left, dx: x + 10.8pt, dy: 47.8pt, polygon(fill: c-label, (0pt, 0pt), (3.6pt, 2.2pt), (0pt, 4.4pt)))
  }

  // Susunan lengkap diagram alur (4 kartu + 3 panah + alur balik materialisasi)
  align(center, box(width: 389pt, height: 130pt, {
    place(top + left, dx: 0pt, dy: 2pt, kartu-alur("01", "SUMBER DATA", "Data Historis", "DIBI + Cuaca + Tetangga", ilustrasi-data))
    panah-antar(86pt, "ETL")
    place(top + left, dx: 101pt, dy: 2pt, kartu-alur("02", "BASIS PENGETAHUAN", "Semantic Graph", "Entitas + Relasi", ilustrasi-graf))
    panah-antar(187pt, "Kueri")
    place(top + left, dx: 202pt, dy: 2pt, kartu-alur("03", "MESIN PENALARAN", "Inferensi", "Aturan Implikasi Cypher", ilustrasi-inferensi))
    panah-antar(288pt, "Hasil")
    place(top + left, dx: 303pt, dy: 2pt, kartu-alur("04", "KELUARAN", "Pola Kejadian", "Laporan, Graf & Penjelasan", ilustrasi-keluaran))

    // Panah alur balik putus-putus: Inferensi (03) -> Semantic Graph (02)
    place(top + left, curve(
      stroke: (thickness: 0.9pt, paint: c-panah, dash: (2.5pt, 1.8pt)),
      curve.move((245pt, 100pt)),
      curve.line((245pt, 116pt)),
      curve.quad((245pt, 121pt), (240pt, 121pt)),
      curve.line((149pt, 121pt)),
      curve.quad((144pt, 121pt), (144pt, 116pt)),
      curve.line((144pt, 103.5pt)),
    ))
    place(top + left, dx: 141.8pt, dy: 100.5pt, polygon(fill: c-panah, (2.2pt, 0pt), (4.4pt, 3.6pt), (0pt, 3.6pt)))

    // Lencana alur balik
    place(top + left, dx: 135.5pt, dy: 115pt, rect(
      width: 118pt,
      height: 12pt,
      radius: 6pt,
      fill: c-utama,
      stroke: 0.55pt + c-garis-kuat,
      inset: 0pt,
      align(center + horizon, text(font: "Poppins", size: 4.7pt, weight: "semibold", fill: c-gelap, "Fakta baru dimaterialisasi ke graf")),
    ))
  }))
}

#let garis-panah(dari, ke, putus: false) = {
  let sudut = calc.atan2((ke.at(0) - dari.at(0)).pt(), (ke.at(1) - dari.at(1)).pt())
  place(top + left, line(
    start: dari,
    end: ke,
    stroke: (thickness: 0.8pt, dash: if putus { "dashed" } else { none }),
  ))
  place(
    top + left,
    dx: ke.at(0) - 7pt,
    dy: ke.at(1) - 3.5pt,
    rotate(sudut, origin: right + horizon, polygon(fill: black, (0pt, 0pt), (7pt, 3.5pt), (0pt, 7pt))),
  )
}

// Titik pada tepi simpul (lebar x tinggi) ke arah vektor satuan (ux, uy)
#let tepi(pusat, lebar, tinggi, ux, uy) = {
  let hw = lebar.pt() / 2 + 1.5
  let hh = tinggi.pt() / 2 + 1.5
  let tx = if calc.abs(ux) > 0.0001 { hw / calc.abs(ux) } else { 1e9 }
  let ty = if calc.abs(uy) > 0.0001 { hh / calc.abs(uy) } else { 1e9 }
  let t = calc.min(tx, ty)
  (pusat.at(0) + ux * t * 1pt, pusat.at(1) + uy * t * 1pt)
}

#let label-relasi(pos, teks) = {
  let label = box(
    fill: white,
    inset: (x: 2.5pt, y: 1.2pt),
    radius: 1.5pt,
    text(size: 7.2pt, font: "DejaVu Sans Mono", teks),
  )
  context {
    let m = measure(label)
    place(top + left, dx: pos.at(0) - m.width / 2, dy: pos.at(1) - m.height / 2, label)
  }
}

#let relasi(a, b, teks, putus: false, geser: (0pt, 0pt), t-label: 0.5, dy-a: 0pt, dy-b: 0pt) = {
  let (pa, la, ha) = a
  let (pb, lb, hb) = b
  let p1 = (pa.at(0), pa.at(1) + dy-a)
  let p2 = (pb.at(0), pb.at(1) + dy-b)
  let dx = (p2.at(0) - p1.at(0)).pt()
  let dy = (p2.at(1) - p1.at(1)).pt()
  let d = calc.sqrt(dx * dx + dy * dy)
  let (ux, uy) = (dx / d, dy / d)
  let awal = tepi(p1, la, ha, ux, uy)
  let akhir = tepi(p2, lb, hb, -ux, -uy)
  garis-panah(awal, akhir, putus: putus)
  let pos = (
    awal.at(0) + (akhir.at(0) - awal.at(0)) * t-label + geser.at(0),
    awal.at(1) + (akhir.at(1) - awal.at(1)) * t-label + geser.at(1),
  )
  label-relasi(pos, teks)
}

#let relasi-loop-bawah(s, teks) = {
  let (p, _, h) = s
  let x1 = p.at(0) - 18pt
  let x2 = p.at(0) + 18pt
  let y0 = p.at(1) + h / 2 + 1pt
  let yb = y0 + 36pt
  place(top + left, curve(
    stroke: 0.8pt,
    curve.move((x1, y0)),
    curve.line((x1, yb)),
    curve.line((x2, yb)),
    curve.line((x2, y0 + 5pt)),
  ))
  place(
    top + left,
    dx: x2 - 3.5pt,
    dy: y0,
    polygon(fill: black, (3.5pt, 0pt), (7pt, 6.5pt), (0pt, 6.5pt)),
  )
  label-relasi((p.at(0), yb + 2pt), teks)
}

#let simpul(s, teks, warna, putus: false) = {
  let (pusat, lebar, tinggi) = s
  place(top + left, dx: pusat.at(0) - lebar / 2, dy: pusat.at(1) - tinggi / 2, rect(
    width: lebar,
    height: tinggi,
    radius: 10pt,
    fill: warna,
    stroke: if putus { (thickness: 0.85pt, dash: "dashed", paint: luma(50)) } else { (thickness: 0.6pt, paint: luma(90)) },
    align(center + horizon, {
      set par(leading: 2.5pt, justify: false, first-line-indent: 0pt)
      text(size: 8.5pt, teks)
    }),
  ))
}

#let diagram-skema = {
  // Kolom kiri: node hasil inferensi (putus-putus)
  let kandidat = ((44pt, 30pt), 82pt, 28pt)
  let penanda = ((44pt, 98pt), 82pt, 28pt)
  let klaster = ((44pt, 214pt), 82pt, 28pt)
  let rekomendasi = ((44pt, 286pt), 82pt, 24pt)

  // Kolom tengah: entitas inti
  let kejadian = ((194pt, 98pt), 84pt, 30pt)
  let kabkota = ((194pt, 250pt), 86pt, 30pt)

  // Kolom kanan: dimensi cuaca, musim, taksonomi, provinsi
  let cuaca = ((352pt, 24pt), 82pt, 28pt)
  let kondisi = ((352pt, 72pt), 82pt, 28pt)
  let musim = ((352pt, 120pt), 68pt, 24pt)
  let jenis = ((352pt, 174pt), 82pt, 28pt)
  let kelompok = ((352pt, 250pt), 84pt, 30pt)
  let provinsi = ((352pt, 314pt), 68pt, 24pt)

  align(center, stack(spacing: 8pt,
    box(width: 396pt, height: 332pt, {
      // Relasi data & pengetahuan (garis penuh)
      relasi(kejadian, cuaca, "dalam_cuaca", geser: (0pt, -3pt))
      relasi(kejadian, kondisi, "dalam_kondisi", geser: (2pt, -1pt))
      relasi(kejadian, musim, "pada_musim", geser: (2pt, 1pt))
      relasi(kejadian, jenis, "berjenis", geser: (4pt, -1pt))
      relasi(kejadian, kabkota, "terjadi_di")
      relasi(jenis, kelompok, "termasuk")
      relasi(kabkota, provinsi, "bagian_dari", geser: (2pt, 4pt))
      relasi-loop-bawah(kabkota, "bertetangga_dengan")

      // Relasi inferensi (garis putus-putus)
      relasi(kejadian, kandidat, "anggota_dari", putus: true, geser: (4pt, -4pt))
      relasi(kejadian, penanda, "ditandai", putus: true, geser: (2pt, 0pt))
      relasi(kabkota, klaster, "anggota_klaster", putus: true, geser: (9pt, -8pt))
      relasi(kabkota, rekomendasi, "direkomendasikan", putus: true, geser: (12pt, 10pt))
      relasi(kabkota, jenis, "berulang_pada", putus: true, geser: (-4pt, -1pt))
      relasi(kabkota, kelompok, "rawan_terhadap", putus: true, dy-a: -8pt, dy-b: -8pt, geser: (-2pt, -7pt))
      relasi(kabkota, kelompok, "prioritas_untuk", putus: true, dy-a: 8pt, dy-b: 8pt, geser: (-2pt, 7pt))

      // Simpul data & pengetahuan
      simpul(kejadian, [Kejadian \ Bencana], rgb("#d9c7ef"))
      simpul(kabkota, [Kabupaten/ \ Kota], rgb("#c8c0f5"))
      simpul(provinsi, [Provinsi], rgb("#f8e3a0"))
      simpul(jenis, [Jenis \ Bencana], rgb("#bfe6e1"))
      simpul(kelompok, [Kelompok \ Bencana], rgb("#f3c9d5"))
      simpul(cuaca, [Cuaca \ Mingguan], rgb("#cfe3f5"))
      simpul(kondisi, [Kondisi \ Cuaca], rgb("#f3c9d5"))
      simpul(musim, [Musim], rgb("#f3c9d5"))

      // Simpul hasil inferensi
      simpul(kandidat, [Kandidat \ Peristiwa], rgb("#f9d9b8"), putus: true)
      simpul(penanda, [Penanda \ Kejadian], rgb("#f9d9b8"), putus: true)
      simpul(klaster, [Klaster \ Wilayah], rgb("#f9d9b8"), putus: true)
      simpul(rekomendasi, [Rekomendasi], rgb("#f9d9b8"), putus: true)
    }),
    // Legenda ringkas
    text(size: 8.5pt, grid(
      columns: (auto, auto),
      column-gutter: 18pt,
      align: horizon,
      [#box(width: 14pt, height: 8pt, radius: 3pt, fill: rgb("#e6e0f8"), stroke: 0.6pt + luma(90)) Simpul & relasi data/pengetahuan (garis penuh)],
      [#box(width: 14pt, height: 8pt, radius: 3pt, fill: rgb("#f9d9b8"), stroke: (thickness: 0.8pt, dash: "dashed", paint: luma(50))) Simpul & relasi hasil inferensi (garis putus-putus)],
    )),
  ))
}

= DESAIN SISTEM

== Deskripsi Data

Data yang digunakan adalah catatan kejadian bencana Provinsi Jawa Timur dari DIBI BNPB @bnpbdibi periode 30 Januari 2008 sampai 22 November 2026 dalam format CSV, berisi 5.804 catatan dari 38 kabupaten/kota dan 12 jenis bencana. Setiap catatan dilengkapi data cuaca dari Historical Weather API milik Open-Meteo @zippenfenig2023openmeteo berupa ringkasan cuaca selama satu minggu (Senin–Minggu) di kabupaten/kota tempat kejadian, serta akumulasi curah hujan pada 1, 2, dan 4 minggu sebelumnya. Seluruhnya terdiri atas 39 atribut yang dikelompokkan pada @tab-atribut.

#figure(
  text(size: 11pt, table(
    columns: (110pt, 1fr),
    align: left + horizon,
    inset: (x: 7pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Kelompok*][*Atribut*],
    [Identitas], [ID catatan],
    [Waktu dan lokasi], [Tanggal/waktu kejadian, minggu, bulan, tahun, serta kode dan nama provinsi maupun kabupaten/kota],
    [Kejadian], [Kode jenis kejadian, nama kejadian, jenis bencana, jumlah kejadian],
    [Dampak (13 indikator)], [Korban jiwa, rumah, dan fasilitas (pendidikan, ibadat, kesehatan, kantor, jembatan)],
    [Cuaca (11 indikator)], [Curah hujan, suhu, kecepatan angin, serta akumulasi curah hujan 1, 2, dan 4 minggu sebelumnya],
    [Periode cuaca], [Tanggal awal dan akhir minggu data cuaca],
  )),
  caption: [Kelompok atribut data],
) <tab-atribut>

Sebaran catatan menurut jenis bencana dan tahun ditunjukkan pada @gbr-sebaran. Cuaca ekstrem (1.961 catatan) dan banjir (1.930 catatan) mencakup 67% dari seluruh catatan, sedangkan tujuh jenis lainnya masing-masing tercatat kurang dari 80 kali. Menurut tahunnya, jumlah catatan berfluktuasi dengan puncak 622 catatan pada 2019 dan jumlah terendah 85 catatan pada 2008.

#figure(
  image("assets/visualisasi/sebaran_data.png", width: 100%),
  placement: auto,
  caption: [Sebaran catatan kejadian bencana Jawa Timur menurut (a) jenis bencana dan (b) tahun],
) <gbr-sebaran>


== Alur Sistem

Secara umum, sistem bekerja seperti yang ditunjukkan pada @gbr-alur.

#figure(
  diagram-alur,
  kind: image,
  caption: [Alur kerja sistem],
) <gbr-alur>

+ *Data historis.* Catatan kejadian bencana DIBI yang telah dilengkapi data cuaca dibersihkan, lalu dimuat ke Neo4j.
+ *Semantic graph.* Data kejadian disimpan di graf bersama basis pengetahuan kebencanaan.
+ *Inferensi.* Aturan implikasi ditulis sebagai kueri Cypher. Pengguna memilih aturan yang dijalankan, dan fakta baru yang dihasilkan disimpan ke graf sehingga dapat dipakai aturan berikutnya.
+ *Pola kejadian.* Fakta baru tersebut merupakan pola yang tidak tercatat langsung di data. Pola disajikan sebagai laporan dan visualisasi graf, lengkap dengan aturan dan data pendukungnya.

Sistem dibangun dengan Neo4j sebagai basis data graf, Cypher untuk aturan, dan Python untuk menyiapkan data serta menjalankan aturan.

== Tahapan Pengembangan

Sistem dikembangkan melalui lima aktivitas rekayasa pengetahuan, yaitu akuisisi pengetahuan, validasi pengetahuan, representasi pengetahuan, inferensi, serta penjelasan dan justifikasi @turban1998dss, seperti pada @tab-tahap.

#[
  #show figure: set block(breakable: true)
  #set table.cell(breakable: false)
  #show figure.caption: set block(sticky: true)
#figure(
  text(size: 11pt, table(
    columns: (96pt, 1fr, 90pt, 66pt),
    align: left + horizon,
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Tahap*][*Kegiatan utama*][*Hasil*][*Dibahas pada*],
    [1\. Akuisisi pengetahuan], [Mengumpulkan pengetahuan dari referensi kebencanaan dan data], [Daftar fakta dan aturan], [Subbab 2.4],
    [2\. Validasi pengetahuan], [Memeriksa pengetahuan hasil akuisisi menggunakan kasus uji agar kualitasnya memadai], [Pengetahuan teruji], [Subbab 2.5],
    [3\. Representasi pengetahuan], [Menerjemahkan fakta dan aturan ke graf Neo4j dan kueri Cypher], [Basis pengetahuan], [Subbab 2.6 dan Bab III],
    [4\. Inferensi], [Memuat data, lalu menjalankan aturan], [Pola kejadian], [Bab III],
    [5\. Penjelasan dan justifikasi], [Menyajikan pola beserta alasan dan data pendukungnya, lalu mengevaluasi kewajarannya], [Laporan pola], [Bab IV],
  )),
  caption: [Tahapan pengembangan sistem],
) <tab-tahap>
]

== Akuisisi Pengetahuan

Akuisisi pengetahuan adalah tahap mengumpulkan pengetahuan yang akan disimpan dalam basis pengetahuan. Pada proyek ini pengetahuan diperoleh dari empat sumber, seperti yang ditunjukkan pada @tab-akuisisi.

#figure(
  text(size: 10.5pt, table(
    columns: (106pt, 1fr, 1fr),
    align: left + horizon,
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Sumber*][*Cara perolehan*][*Hasil*],
    [Catatan kejadian DIBI @bnpbdibi], [Menelaah atribut, label, dan nilai pada catatan historis], [Pola pencatatan kejadian dan dampak yang menjadi dasar fakta serta aturan],
    [Data cuaca Open-Meteo @zippenfenig2023openmeteo], [Menelaah indikator cuaca mingguan dan akumulasi curah hujan 1, 2, serta 4 minggu sebelumnya], [Atribut cuaca mingguan per wilayah sebagai dasar evaluasi kondisi curah hujan],
    [Peta batas wilayah Indonesia Atlas @hapsara2019atlas], [Menelaah persinggungan ruas batas (_arc_) antarwilayah pada berkas TopoJSON Jawa Timur], [Fakta 69 pasang kabupaten/kota bertetangga (138 relasi dua arah)],
    [Referensi kebencanaan dan klimatologi], [Mengkaji standar data dan publikasi BNPB @bnpb2017bukusaku @bnpb2023juklak @bnpb2025buletin, BMKG @bmkg2026kemarau, serta literatur meteorologi @ulfah2015musim], [Penggolongan jenis bencana, kelompok indikator dampak, pemetaan bulan ke musim, dan ambang akumulasi curah hujan 4 minggu (150 mm)],
  )),
  caption: [Sumber pengetahuan dan hasil akuisisi],
) <tab-akuisisi>

=== Fakta dari Catatan Kejadian

Fakta dari catatan menyatakan isi setiap baris dari 5.804 catatan, termasuk data cuacanya. Setiap catatan menjadi satu simpul kejadian, dan isinya dinyatakan sebagai relasi atau atribut seperti pada @tab-fakta, yang mencakup seluruh 39 atribut data.

#[
  #show figure: set block(breakable: true)
  #set table.cell(breakable: false)
  #show figure.caption: set block(sticky: true)
#figure(
  text(size: 11pt, table(
    columns: (88pt, 100pt, 1fr),
    align: left + horizon,
    inset: (x: 6pt, y: 6.5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Subjek*][*Relasi atau atribut*][*Objek atau nilai*],
    [Kejadian], [ID], [ID catatan pada DIBI],
    [Kejadian], [terjadi di], [Kabupaten/kota tempat kejadian],
    [Kejadian], [berjenis], [Jenis bencana],
    [Kejadian], [dalam cuaca], [Cuaca mingguan lokasi dan minggu kejadian],
    [Kejadian], [nama kejadian], [Nama kejadian pada DIBI],
    [Kejadian], [kode jenis], [Kode jenis kejadian pada DIBI],
    [Kejadian], [waktu kejadian], [Tanggal dan waktu kejadian],
    [Kejadian], [minggu/bulan/tahun], [Minggu, bulan, dan tahun kejadian],
    [Kejadian], [jumlah kejadian], [Bilangan lebih dari 0 sampai 1],
    [Kejadian], [dampak penduduk], [Meninggal, hilang, luka/sakit, menderita/mengungsi],
    [Kejadian], [dampak rumah], [Rumah rusak berat, sedang, ringan, dan terendam],
    [Kejadian], [dampak fasilitas], [Satuan pendidikan, rumah ibadat, fasilitas kesehatan, kantor, dan jembatan rusak],
    [Kabupaten/kota], [kode], [Kode kabupaten/kota],
    [Kabupaten/kota], [bagian dari], [Provinsi],
    [Provinsi], [kode], [Kode provinsi],
    [Cuaca mingguan], [periode], [Tanggal awal dan akhir minggu],
    [Cuaca mingguan], [curah hujan], [Total curah hujan dan total hujan],
    [Cuaca mingguan], [jam hujan], [Jumlah jam hujan],
    [Cuaca mingguan], [suhu], [Suhu rata-rata, maksimum, dan minimum],
    [Cuaca mingguan], [angin], [Kecepatan dan hembusan angin maksimum],
    [Cuaca mingguan], [hujan sebelumnya], [Akumulasi hujan 1, 2, dan 4 minggu sebelumnya],
  )),
  caption: [Pola pernyataan fakta dari catatan],
) <tab-fakta>
]

=== Fakta Pengetahuan

Selain fakta dari catatan, basis pengetahuan memuat fakta hasil akuisisi yang tidak tertulis pada data. Fakta pertama adalah penggolongan jenis bencana pada @tab-kelompok. Hanya jenis yang disebutkan sumber resmi yang digolongkan, sedangkan sisanya dikelompokkan sebagai Lainnya.

#figure(
  text(size: 10.5pt, table(
    columns: (102pt, 1fr, 138pt),
    align: left + horizon,
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Kelompok*][*Jenis bencana pada data*][*Dasar*],
    [Hidrometeorologi basah], [Banjir, Longsor, Cuaca ekstrem, Gelombang pasang / Abrasi], [#cite(<bnpb2025buletin>, form: "prose")],
    [Hidrometeorologi kering], [Kekeringan, Kebakaran hutan dan lahan], [#cite(<bnpb2025buletin>, form: "prose")],
    [Geologi], [Gempabumi, Erupsi gunung api, Tsunami], [#cite(<bnpb2017bukusaku>, form: "prose") dan #cite(<bnpb2025buletin>, form: "prose")],
    [Nonalam], [Gagal teknologi, Kebakaran permukiman], [#cite(<bnpb2023juklak>, form: "prose")],
    [Tidak digolongkan], [Lainnya], [-],
  )),
  caption: [Fakta penggolongan jenis bencana],
) <tab-kelompok>

Fakta kedua adalah pemetaan bulan ke musim pada @tab-musim. Istilah musimnya berasal dari BMKG @bmkg2026kemarau, tetapi batas bulannya disederhanakan agar berlaku untuk seluruh Jawa Timur.

#figure(
  text(size: 11pt, table(
    columns: (100pt, 1fr),
    align: left + horizon,
    inset: (x: 7pt, y: 8pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Musim*][*Bulan*],
    [Hujan], [Desember sampai Maret],
    [Peralihan], [April, Mei, Oktober, November],
    [Kemarau], [Juni sampai September],
  )),
  caption: [Fakta pemetaan bulan ke musim],
) <tab-musim>

Pemetaan ini sejalan dengan sebaran bulanan kejadian pada data, seperti yang ditunjukkan pada @gbr-musiman. Sebanyak 59,0% kejadian hidrometeorologi basah terjadi pada musim hujan dan 92,0% pada musim hujan atau peralihan, sedangkan 78,4% kejadian hidrometeorologi kering terjadi pada musim kemarau. Sebaran gempabumi tidak mengikuti pergantian musim tersebut.

#figure(
  image("assets/visualisasi/pola_musiman.png", width: 100%),
  caption: [Persentase catatan setiap jenis bencana per bulan, dikelompokkan menurut musim pada @tab-musim],
) <gbr-musiman>

Fakta ketiga adalah kondisi curah hujan pada @tab-kondisi, yang dinilai dari data cuaca tiap kejadian dengan batas 150 mm akumulasi empat minggu sebelumnya @ulfah2015musim.

#figure(
  text(size: 11pt, table(
    columns: (80pt, 1fr, 134pt),
    align: left + horizon,
    inset: (x: 6pt, y: 8pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Kondisi*][*Akumulasi curah hujan 4 minggu*][*Dasar*],
    [Basah], [150 mm atau lebih], [#cite(<ulfah2015musim>, form: "prose")],
    [Kering], [Kurang dari 150 mm], [#cite(<ulfah2015musim>, form: "prose")],
  )),
  caption: [Fakta kondisi curah hujan],
) <tab-kondisi>

Fakta keempat adalah penggolongan indikator dampak pada @tab-dampak, yang mengacu pada standar data #cite(<bnpb2023juklak>, form: "prose").

#figure(
  text(size: 10.5pt, table(
    columns: (102pt, 1fr, 138pt),
    align: left + horizon,
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Kelompok*][*Indikator dampak pada data*][*Dasar*],
    [Korban jiwa], [Meninggal, Hilang], [#cite(<bnpb2023juklak>, form: "prose")],
    [Korban terdampak], [Luka / Sakit, Menderita dan mengungsi], [#cite(<bnpb2023juklak>, form: "prose")],
    [Kerusakan rumah], [Rumah rusak berat, Rumah rusak sedang, Rumah rusak ringan, Rumah terendam], [#cite(<bnpb2023juklak>, form: "prose")],
    [Kerusakan fasilitas umum], [Satuan pendidikan, Rumah ibadat, Fasilitas pelayanan kesehatan, Kantor, Jembatan], [#cite(<bnpb2023juklak>, form: "prose")],
  )),
  caption: [Fakta penggolongan indikator dampak],
) <tab-dampak>

Fakta kelima adalah kabupaten/kota yang bertetangga, yaitu wilayah yang batas administratifnya bersinggungan berdasarkan peta TopoJSON Indonesia Atlas @hapsara2019atlas. Fakta ini mencakup 38 kabupaten/kota pada data dengan 69 pasang wilayah bertetangga, dan daftar lengkapnya ada pada @tab-tetangga di Lampiran A.3. Empat kabupaten di Madura hanya bertetangga satu sama lain karena terpisah laut dari wilayah Jawa. Persebaran relasi tersebut pada peta Jawa Timur ditunjukkan pada @gbr-tetangga.

#figure(
  image("assets/visualisasi/peta_ketetanggaan.png", width: 100%),
  caption: [Fakta kabupaten/kota bertetangga pada peta Jawa Timur],
) <gbr-tetangga>


=== Aturan Inferensi

Bagian Jika pada @tab-aturan menyatakan kondisi atas fakta yang tersedia, sedangkan bagian Maka menyatakan pengetahuan yang diturunkan. Aturan R1 sampai R6 bekerja langsung pada data dan fakta, sedangkan R7 dan R8 bekerja berantai dengan memakai hasil aturan sebelumnya. Ambang yang bersifat relatif memakai kuartil ketiga dari sebaran datanya, bukan angka yang ditetapkan sembarang. Setiap fakta baru disimpan bersama kode aturannya agar dapat ditelusuri.

#[
  #show figure: set block(breakable: true)
  #set table.cell(breakable: false)
  #show figure.caption: set block(sticky: true)
  #figure(
    text(size: 10.5pt, table(
      columns: (26pt, 1fr, 1fr, 1fr),
      align: left + top,
      inset: (x: 6pt, y: 5pt),
      stroke: 0.5pt + luma(120),
      fill: (_, y) => if y == 0 { luma(235) },
      table.header[*No*][*Jika*][*Maka*][*Penjelasan*],
      [R1],
      [Catatan di dua atau lebih kabupaten/kota memiliki waktu lengkap dan kode jenis yang sama, serta nilai jumlah kejadian lebih dari 0 dan kurang dari 1.],
      [Kelompok catatan tersebut merupakan kandidat satu peristiwa lintas wilayah.],
      [Dua catatan karhutla Magetan dan Ngawi membentuk satu kandidat. Pakar dapat memeriksa catatan asal dan total bobotnya sebelum mengonfirmasi.],

      [R2],
      [Jenis bencana yang sama tercatat pada minggu yang sama di sekelompok kabupaten/kota yang saling terhubung melalui fakta bertetangga, dengan jumlah wilayah pada kuartil ketiga ke atas dibandingkan seluruh kelompok serupa (tiga wilayah atau lebih).],
      [Kabupaten/kota tersebut membentuk satu klaster wilayah terdampak untuk jenis dan minggu itu.],
      [Banjir pada minggu 26 Januari 2009 tercatat di Bojonegoro, Jombang, Madiun, Magetan, Nganjuk, Ngawi, Pacitan, Ponorogo, dan Tuban yang saling terhubung, sehingga membentuk satu klaster sembilan wilayah.],

      [R3],
      [Catatan memuat korban jiwa, atau rumah rusak berat pada kuartil ketiga ke atas dibandingkan catatan yang memiliki rumah rusak berat (5 unit atau lebih).],
      [Kejadian tersebut berdampak besar.],
      [Banjir di Bojonegoro pada 27 November 2016 (`14e2abb9`) menelan 2 korban meninggal dan 6 rumah rusak berat, sehingga ditandai berdampak besar.],

      [R4],
      [Jenis bencana hidrometeorologi tercatat di kabupaten/kota dan musim yang sama pada jumlah tahun berbeda yang berada pada kuartil ketiga ke atas dibandingkan seluruh kombinasi wilayah, jenis, dan musim (delapan tahun atau lebih).],
      [Jenis bencana tersebut berpola berulang pada musim itu di wilayah tersebut.],
      [Banjir di Bojonegoro tercatat pada musim hujan di seluruh 19 tahun data. Musim hanya dipakai untuk kelompok hidrometeorologi karena kejadian geologi tidak mengikuti musim.],

      [R5],
      [Kejadian hidrometeorologi basah terjadi pada musim kemarau dengan kondisi kering, atau kejadian hidrometeorologi kering terjadi pada musim hujan dengan kondisi basah.],
      [Kejadian tersebut tidak lazim untuk musim dan kondisi curah hujannya.],
      [Banjir di Situbondo pada 14 Juli 2015 (`2d110b70`) terjadi pada musim kemarau dengan akumulasi hujan empat minggu hanya 1,0 mm, sehingga ditandai tidak lazim dan perlu ditelaah pakar.],

      [R6],
      [Banyaknya catatan kejadian suatu kelompok hidrometeorologi di kabupaten/kota berada pada kuartil ketiga ke atas dibandingkan seluruh kabupaten/kota.],
      [Kabupaten/kota tersebut rawan terhadap kelompok bencana itu.],
      [Bojonegoro mencatat 355 catatan kejadian hidrometeorologi basah, di atas kuartil ketiga sebesar 158 catatan, sehingga rawan terhadap kelompok tersebut.],

      [R7],
      [Wilayah rawan (R6) memiliki banyaknya catatan kejadian berdampak besar (R3) pada kelompok itu yang berada pada kuartil ketiga ke atas dibandingkan wilayah rawan lainnya.],
      [Wilayah tersebut berprioritas tinggi untuk mitigasi kelompok bencana itu.],
      [Bojonegoro mencatat 54 catatan kejadian basah berdampak besar, di atas kuartil ketiga sebesar 25 catatan pada wilayah rawan, sehingga berprioritas tinggi.],

      [R8],
      [Wilayah berprioritas tinggi (R7) memiliki pola berulang (R4) suatu jenis bencana pada suatu musim.],
      [Disarankan kesiapsiagaan terhadap jenis bencana itu menjelang musim yang bersangkutan, dan koordinasi lintas wilayah bila wilayah itu bertetangga dengan wilayah berprioritas tinggi lainnya.],
      [Banjir di Bojonegoro berpola berulang pada musim hujan, sehingga kesiapsiagaan banjir disarankan menjelang musim hujan. Karena bertetangga dengan Tuban yang juga berprioritas tinggi, disarankan pula koordinasi lintas wilayah.],
    )),
    caption: [Aturan inferensi pola dari data kejadian],
  ) <tab-aturan>
]

Ketergantungan antaraturan ditunjukkan pada @gbr-rantai. Keenam aturan dasar membaca data dan fakta pengetahuan secara langsung, R7 memakai hasil R3 dan R6, sedangkan R8 memakai hasil R4 dan R7 serta fakta bertetangga untuk menentukan koordinasi lintas wilayah.

#figure(
  image("assets/visualisasi/rantai_aturan.png", width: 100%),
  caption: [Ketergantungan antaraturan inferensi],
) <gbr-rantai>

== Validasi Pengetahuan

Validasi memeriksa pengetahuan hasil akuisisi dengan kasus uji agar kualitasnya memadai @turban1998dss. Setiap fakta dan aturan diuji dengan satu kasus dari data historis yang diperiksa langsung pada berkas CSV, dan seluruhnya sesuai harapan seperti pada @tab-uji.

// TODO: kasus uji diperiksa langsung pada CSV. Jalankan juga kueri aturan di Neo4j (Bab III) dan bandingkan hasilnya dengan tabel ini.
#[
  #show figure: set block(breakable: true)
  #set table.cell(breakable: false)
  #show figure.caption: set block(sticky: true)
#figure(
  text(size: 10.5pt, table(
    columns: (26pt, 1fr, 1fr, 52pt),
    align: left + horizon,
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*No*][*Kasus uji*][*Hasil yang diharapkan*][*Hasil*],
    [F1], [Seluruh 12 jenis bencana pada data dicocokkan dengan @tab-kelompok], [11 jenis memiliki kelompok, sedangkan jenis Lainnya (1 catatan) sengaja tidak digolongkan], [Sesuai],
    [F2], [Tiga catatan pada Februari 2025, Juli 2015, dan November 2016 dicocokkan dengan @tab-musim], [Masing-masing berada pada musim hujan, kemarau, dan peralihan], [Sesuai],
    [F3], [Akumulasi hujan empat minggu 1,0 mm (Situbondo, 14 Juli 2015) dan 329,6 mm (Bojonegoro, 27 November 2016) dicocokkan dengan @tab-kondisi], [Masing-masing berkondisi kering dan basah], [Sesuai],
    [F4], [Seluruh 13 kolom indikator dampak pada data dicocokkan dengan @tab-dampak], [Setiap indikator masuk tepat satu dari empat kelompok], [Sesuai],
    [F5], [Seluruh 38 kabupaten/kota pada data dicocokkan dengan @tab-tetangga], [Seluruh wilayah tercantum dan hubungannya timbal balik, yaitu 69 pasang atau 138 relasi], [Sesuai],
    [R1], [Dua catatan karhutla di Magetan dan Ngawi pada 14 September 2026, masing-masing bernilai 0,5], [Satu kandidat peristiwa dengan total bobot 1,0], [Sesuai],
    [R2], [Banjir pada minggu 26 Januari 2009 yang tercatat di 15 kabupaten/kota], [Tiga klaster, yaitu satu klaster sembilan wilayah dan dua klaster tiga wilayah (Gresik, Sidoarjo, Surabaya dan Jember, Lumajang, Probolinggo), semuanya memenuhi kuartil ketiga sebesar tiga wilayah], [Sesuai],
    [R3], [Catatan banjir di Bojonegoro pada 27 November 2016 dengan 2 korban meninggal dan 6 rumah rusak berat], [Kejadian ditandai berdampak besar], [Sesuai],
    [R4], [Banjir pada musim hujan di Bojonegoro], [Satu pola berulang dengan jumlah tahun 19, memenuhi kuartil ketiga sebesar delapan tahun], [Sesuai],
    [R5], [Banjir di Situbondo pada 14 Juli 2015 dengan akumulasi hujan empat minggu 1,0 mm], [Kejadian ditandai tidak lazim karena terjadi pada musim kemarau dengan kondisi kering], [Sesuai],
    [R6], [Bojonegoro dengan 355 catatan kejadian hidrometeorologi basah], [Melampaui kuartil ketiga sebesar 158 catatan, sehingga rawan], [Sesuai],
    [R7], [Bojonegoro dengan 54 catatan kejadian basah berdampak besar], [Melampaui kuartil ketiga wilayah rawan sebesar 25 catatan, sehingga berprioritas tinggi], [Sesuai],
    [R8], [Bojonegoro sebagai wilayah berprioritas tinggi dengan pola banjir pada musim hujan, bertetangga dengan Tuban], [Rekomendasi kesiapsiagaan banjir menjelang musim hujan disertai koordinasi lintas wilayah dengan Tuban], [Sesuai],
  )),
  caption: [Kasus uji validasi fakta dan aturan],
) <tab-uji>
]

== Representasi Pengetahuan

Data dan pengetahuan direpresentasikan sebagai _semantic graph_, dengan konsep sebagai _node_ dan hubungan antarkonsep sebagai relasi, sedangkan aturan dituliskan sebagai kueri Cypher pada Bab III. Rancangannya ditunjukkan pada @gbr-skema, dengan garis dan _node_ putus-putus untuk struktur hasil inferensi, dan seluruh relasi dirangkum pada @tab-relasi. Setiap relasi hasil inferensi menyimpan kode aturan pembentuknya, dan relasi `berulang_pada` juga menyimpan musim serta jumlah tahun sebagai properti.

#figure(
  diagram-skema,
  kind: image,
  caption: [Rancangan _semantic graph_ kebencanaan],
) <gbr-skema>

#[
  #show figure: set block(breakable: true)
  #set table.cell(breakable: false)
  #show figure.caption: set block(sticky: true)
#figure(
  text(size: 11pt, table(
    columns: (104pt, 1fr, 1fr, 1fr),
    align: left + horizon,
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Relasi*][*Dari*][*Ke*][*Asal*],
    [`berjenis`], [Kejadian Bencana], [Jenis Bencana], [Data],
    [`terjadi_di`], [Kejadian Bencana], [Kabupaten/Kota], [Data],
    [`dalam_cuaca`], [Kejadian Bencana], [Cuaca Mingguan], [Data],
    [`bagian_dari`], [Kabupaten/Kota], [Provinsi], [Data],
    [`termasuk`], [Jenis Bencana], [Kelompok Bencana], [Pengetahuan],
    [`pada_musim`], [Kejadian Bencana], [Musim], [Pengetahuan],
    [`dalam_kondisi`], [Kejadian Bencana], [Kondisi Cuaca], [Pengetahuan],
    [`bertetangga_dengan`], [Kabupaten/Kota], [Kabupaten/Kota], [Pengetahuan],
    [`anggota_dari`], [Kejadian Bencana], [Kandidat Peristiwa], [Inferensi (R1)],
    [`anggota_klaster`], [Kabupaten/Kota], [Klaster Wilayah], [Inferensi (R2)],
    [`ditandai`], [Kejadian Bencana], [Penanda Kejadian], [Inferensi (R3, R5)],
    [`berulang_pada`], [Kabupaten/Kota], [Jenis Bencana], [Inferensi (R4)],
    [`rawan_terhadap`], [Kabupaten/Kota], [Kelompok Bencana], [Inferensi (R6)],
    [`prioritas_untuk`], [Kabupaten/Kota], [Kelompok Bencana], [Inferensi (R7)],
    [`direkomendasikan`], [Kabupaten/Kota], [Rekomendasi], [Inferensi (R8)],
  )),
  caption: [Relasi pada _semantic graph_],
) <tab-relasi>
]


// ============================================================
// BAB III — IMPLEMENTASI
// ============================================================

// Blok kode (kueri Cypher)
#show raw.where(block: true): it => block(
  width: 100%,
  fill: luma(245),
  inset: 7pt,
  radius: 2pt,
  breakable: false,
  {
    set par(first-line-indent: 0pt, justify: false, leading: 0.5em)
    set text(size: 8.5pt)
    it
  },
)

= IMPLEMENTASI

Bab ini menguraikan pemuatan data dan basis pengetahuan ke Neo4j serta penulisan aturan R1 sampai R8 sebagai kueri Cypher. Skrip lengkapnya ada pada Lampiran A.4 dan A.5.

== Lingkungan Implementasi

Sistem memakai Neo4j sebagai basis data graf, Cypher untuk memuat data dan menulis aturan, plugin APOC untuk menelusuri wilayah yang saling terhubung pada R2, dan Python untuk menjalankan aturan yang dipilih pengguna. Data masukan adalah berkas CSV catatan DIBI yang dilengkapi data cuaca Open-Meteo, seperti pada subbab 2.1.

// TODO: cantumkan versi Neo4j, APOC, Python, dan pustaka penghubung yang dipakai.

Sistem juga dilengkapi antarmuka web berbasis FastAPI dan React yang dideploy di Vercel dan terhubung ke Neo4j AuraDB. Antarmuka ini dapat diakses pada #link("https://east-java-disaster-kbs-zeta.vercel.app/")[`https://east-java-disaster-kbs-zeta.vercel.app/`]. Tangkapan layarnya dimuat pada Lampiran A.9.

== Pemuatan Data dan Basis Pengetahuan

Sebelum dimuat ke Neo4j, data masukan diperiksa konsistensi dan kelengkapannya. Hasilnya ditunjukkan pada @tab-periksa.

#[
  #show figure: set block(breakable: true)
  #set table.cell(breakable: false)
  #show figure.caption: set block(sticky: true)
#figure(
  text(size: 11pt, table(
    columns: (76pt, 1fr, 1fr),
    align: left + horizon,
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Jenis*][*Pemeriksaan*][*Hasil*],
    [Konsistensi], [Setiap catatan memiliki ID yang unik], [5.804 ID, tanpa duplikat],
    [Konsistensi], [Setiap kabupaten/kota hanya memiliki satu kode], [38 kabupaten/kota, 38 kode],
    [Konsistensi], [Setiap nama kejadian berpasangan dengan satu kode jenis kejadian dan satu jenis bencana], [24 nama kejadian, semuanya sesuai],
    [Konsistensi], [Tanggal kejadian berada dalam minggu data cuacanya], [5.804 dari 5.804 catatan],
    [Konsistensi], [Catatan pada kabupaten/kota dan minggu yang sama memiliki data cuaca yang sama], [Sesuai untuk seluruh 4.505 data cuaca mingguan],
    [Konsistensi], [Akumulasi curah hujan 1, 2, dan 4 minggu sebelumnya tidak menurun], [Sesuai untuk seluruh catatan],
    [Konsistensi], [Nilai dampak dan curah hujan tidak negatif, dan jumlah kejadian lebih dari 0 sampai 1], [Sesuai untuk seluruh catatan],
    [Kelengkapan], [Tidak ada atribut yang kosong], [0 nilai kosong pada 5.804 catatan dan 39 atribut],
    [Kelengkapan], [Setiap jenis bencana pada data memiliki kelompok], [11 dari 12 jenis. Jenis Lainnya (1 catatan) sengaja tidak digolongkan],
  )),
  caption: [Hasil pemeriksaan konsistensi dan kelengkapan data],
) <tab-periksa>
]

Data dan basis pengetahuan dimuat dalam enam langkah berikut.

+ Membuat batasan keunikan pada setiap jenis _node_ agar pemuatan ulang tidak menggandakan data.
+ Memuat _node_ Provinsi, Kabupaten/Kota, dan Jenis Bencana, serta relasi `bagian_dari`.
+ Memuat fakta pengetahuan, yaitu Kelompok Bencana dengan relasi `termasuk` (@tab-kelompok), Musim (@tab-musim), Kondisi Cuaca (@tab-kondisi), dan relasi `bertetangga_dengan` (@tab-tetangga). Penggolongan dampak (@tab-dampak) tidak dimuat sebagai _node_ karena dipakai langsung pada kueri R3.
+ Memuat _node_ Cuaca Mingguan, satu untuk setiap kombinasi kabupaten/kota dan minggu.
+ Memuat _node_ Kejadian Bencana, satu untuk setiap catatan, lalu menghubungkannya ke Jenis Bencana, Kabupaten/Kota, dan Cuaca Mingguan.
+ Menghubungkan setiap kejadian ke Musim berdasarkan bulannya dan ke Kondisi Cuaca berdasarkan akumulasi hujan empat minggu.

Kueri berikut memuat kejadian bencana (langkah 5) dan menghubungkan musim serta kondisi (langkah 6) menggunakan `MERGE` agar pemuatan ulang bersifat idempoten. Atribut dampak dan cuaca lainnya dimuat dengan cara yang sama.

```cypher
LOAD CSV WITH HEADERS FROM
  'file:///dibi_bnpb_with_weekly_weather.csv' AS baris
MATCH (w:Kabupaten {nama: baris.Kabupaten}),
      (j:JenisBencana {nama: baris.`Jenis Bencana`}),
      (c:CuacaMingguan {
        kunci: baris.Kabupaten + '|' + baris.week_start_weather})
MERGE (k:Kejadian {id: baris.id})
  SET k.waktu = baris.`Tanggal / Waktu Kejadian`,
      k.bulan = toInteger(baris.Bulan),
      k.tahun = toInteger(baris.Tahun),
      k.jumlah = toFloat(baris.`Jumlah Kejadian`),
      k.meninggal = toInteger(baris.Meninggal),
      k.hilang = toInteger(baris.Hilang),
      k.rumah_rusak_berat = toInteger(baris.`Rumah Rusak Berat`)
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
```

// TODO: jalankan kueri di Neo4j lalu konfirmasi jumlahnya dengan: MATCH (n) RETURN labels(n), count(*)
Hasil pemuatan ditunjukkan pada @tab-ukuran. Jumlah _node_ dan relasi sesuai dengan isi berkas CSV, yaitu 5.804 catatan yang terhubung ke 4.505 data cuaca mingguan.

#figure(
  text(size: 11pt, table(
    columns: (1fr, 78pt, 1fr, 78pt),
    align: (left + horizon, right + horizon, left + horizon, right + horizon),
    inset: (x: 7pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*_Node_*][*Jumlah*][*Relasi*][*Jumlah*],
    [Kejadian Bencana], [5.804], [`berjenis`], [5.804],
    [Cuaca Mingguan], [4.505], [`terjadi_di`], [5.804],
    [Kabupaten/Kota], [38], [`dalam_cuaca`], [5.804],
    [Jenis Bencana], [12], [`pada_musim`], [5.804],
    [Kelompok Bencana], [4], [`dalam_kondisi`], [5.804],
    [Musim], [3], [`bertetangga_dengan`], [138],
    [Kondisi Cuaca], [2], [`bagian_dari`], [38],
    [Provinsi], [1], [`termasuk`], [11],
    [*Total*], [*10.369*], [*Total*], [*29.207*],
  )),
  caption: [Ukuran graf hasil pemuatan data dan basis pengetahuan],
) <tab-ukuran>

Relasi `termasuk` berjumlah 11 karena jenis Lainnya (1 catatan) tidak digolongkan, dan relasi `bertetangga_dengan` berjumlah 138 karena 69 pasang wilayah disimpan dua arah.

== Implementasi Aturan Inferensi

Setiap aturan pada @tab-aturan ditulis sebagai satu kueri Cypher. Klausa `MATCH` dan `WHERE` memuat bagian Jika, sedangkan klausa `MERGE` beserta `SET` memuat bagian Maka agar eksekusi ulang aturan bersifat idempoten dan tidak menggandakan fakta. Ambang kuartil ketiga dihitung langsung pada kueri dengan `percentileCont(..., 0.75)`, dan setiap fakta baru diberi properti `aturan` berisi kode aturan pembentuknya. @tab-kueri merangkum fakta yang dibaca dan dibentuk setiap aturan.

#figure(
  text(size: 10.5pt, table(
    columns: (26pt, 1fr, 1fr),
    align: left + horizon,
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*No*][*Fakta yang dibaca*][*Fakta yang dibentuk*],
    [R1], [Waktu, kode jenis, dan jumlah kejadian], [Kandidat Peristiwa, `anggota_dari`],
    [R2], [`bertetangga_dengan`, `berjenis`, `dalam_cuaca`], [Klaster Wilayah, `anggota_klaster`],
    [R3], [Korban jiwa dan rumah rusak berat], [`ditandai` (Berdampak besar)],
    [R4], [`termasuk`, `pada_musim`, `terjadi_di`], [`berulang_pada`],
    [R5], [`termasuk`, `pada_musim`, `dalam_kondisi`], [`ditandai` (Tidak lazim)],
    [R6], [`termasuk`, `terjadi_di`], [`rawan_terhadap`],
    [R7], [`rawan_terhadap` (R6), `ditandai` (R3)], [`prioritas_untuk`],
    [R8], [`prioritas_untuk` (R7), `berulang_pada` (R4), `bertetangga_dengan`], [Rekomendasi, `direkomendasikan`],
  )),
  caption: [Fakta yang dibaca dan dibentuk setiap aturan],
) <tab-kueri>

Dua kueri berikut mewakili aturan lainnya. R3 adalah aturan sederhana yang membaca nilai pada catatan, sedangkan R7 adalah aturan berantai yang memakai hasil R3 dan R6. Kueri R1, R2, R4, R5, R6, dan R8 ada pada Lampiran A.5.

#block(breakable: false)[
*R3: kejadian berdampak besar.* Ambang rumah rusak berat dihitung dari catatan yang memiliki rumah rusak berat, lalu setiap catatan dengan korban jiwa atau rumah rusak berat di atas ambang ditandai.

```cypher
MATCH (k:Kejadian)
WHERE k.rumah_rusak_berat > 0
WITH percentileCont(k.rumah_rusak_berat, 0.75) AS ambang
MERGE (p:PenandaKejadian {nama: 'Berdampak besar'})
WITH ambang, p
MATCH (k:Kejadian)
WHERE k.meninggal > 0 OR k.hilang > 0 OR k.rumah_rusak_berat >= ambang
MERGE (k)-[r:DITANDAI]->(p)
  SET r.aturan = 'R3';
```
]

#block(breakable: false)[
*R7: wilayah berprioritas tinggi.* Untuk setiap wilayah rawan, kueri menghitung kejadian berdampak besar (hasil R3) pada kelompok yang sama, lalu memilih wilayah pada kuartil ketiga ke atas.

```cypher
MATCH (w:Kabupaten)-[:RAWAN_TERHADAP]->(g:KelompokBencana)
OPTIONAL MATCH (k:Kejadian)-[:DITANDAI]->
                 (:PenandaKejadian {nama: 'Berdampak besar'}),
               (k)-[:TERJADI_DI]->(w),
               (k)-[:BERJENIS]->(:JenisBencana)-[:TERMASUK]->(g)
WITH w, g, count(k) AS besar
WITH percentileCont(besar, 0.75) AS ambang,
     collect({w: w, g: g, besar: besar}) AS daftar
UNWIND daftar AS d
WITH ambang, d.w AS w, d.g AS g, d.besar AS besar
WHERE besar >= ambang
MERGE (w)-[r:PRIORITAS_UNTUK]->(g)
  SET r.besar = besar,
      r.aturan = 'R7';
```
]

== Fitur Pemilihan dan Eksekusi Aturan

// TODO: sesuaikan paragraf ini dengan fitur yang benar-benar dibangun (antarmuka, nama berkas, dan cara menjalankannya).
Kedelapan aturan disimpan sebagai kueri terpisah sehingga dapat dijalankan satu per satu. Program Python menampilkan daftar aturan, menjalankan aturan yang dipilih pengguna pada Neo4j, lalu menampilkan jumlah fakta baru yang terbentuk. Aturan berantai harus dijalankan setelah aturan yang dipakainya, yaitu R3 dan R6 sebelum R7, serta R4 dan R7 sebelum R8, sesuai ketergantungan pada @gbr-rantai.



// ============================================================
// BAB IV — HASIL DAN PEMBAHASAN
// ============================================================

= HASIL DAN PEMBAHASAN

Bab ini memuat penjelasan dan justifikasi hasil inferensi, yaitu fakta baru disajikan menurut aturan pembentuknya, lalu kewajarannya dievaluasi terhadap data dan referensi.

== Ringkasan Hasil Inferensi

Kedelapan aturan dijalankan pada seluruh 5.804 catatan. Hasilnya ditunjukkan pada @tab-hasil. Secara keseluruhan, inferensi menambahkan 392 _node_ dan 2.672 relasi ke graf yang semula berisi 10.369 _node_ dan 29.207 relasi.

// TODO: samakan seluruh angka pada Bab IV dengan keluaran kueri di Neo4j. Angka di bawah dihitung langsung dari CSV dengan logika yang sama (skrip hitung_aturan.py).
#figure(
  text(size: 11pt, table(
    columns: (26pt, 1fr, 1fr),
    align: left + horizon,
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*No*][*Fakta baru yang terbentuk*][*Jumlah*],
    [R1], [_Node_ Kandidat Peristiwa dan relasi `anggota_dari`], [23 kandidat dari 94 catatan],
    [R2], [_Node_ Klaster Wilayah dan relasi `anggota_klaster`], [339 klaster, 1.525 relasi],
    [R3], [Relasi `ditandai` (Berdampak besar)], [570 kejadian],
    [R4], [Relasi `berulang_pada`], [123 pola],
    [R5], [Relasi `ditandai` (Tidak lazim)], [305 kejadian],
    [R6], [Relasi `rawan_terhadap`], [21 pasangan wilayah dan kelompok],
    [R7], [Relasi `prioritas_untuk`], [6 wilayah],
    [R8], [_Node_ Rekomendasi dan relasi `direkomendasikan`], [28 rekomendasi, 19 dengan koordinasi],
  )),
  caption: [Fakta baru hasil inferensi],
) <tab-hasil>

Komposisi 2.672 relasi baru menurut aturan pembentuknya ditunjukkan pada @gbr-komposisi. Relasi `anggota_klaster` dari R2 menyumbang bagian terbesar (1.525 relasi atau 57,1%), diikuti relasi `ditandai` dari R3 (570 relasi) dan R5 (305 relasi). Aturan berantai R7 dan R8 hanya menghasilkan 34 relasi, tetapi relasi inilah yang langsung menjadi dasar prioritas dan rekomendasi.

#figure(
  image("assets/visualisasi/komposisi_relasi.png", width: 100%),
  caption: [Komposisi relasi baru hasil inferensi menurut aturan pembentuk],
) <gbr-komposisi>

== Pola Kejadian Hasil Inferensi

=== Kandidat Peristiwa Lintas Wilayah (R1)

R1 menghasilkan 23 kandidat dari 94 catatan, terbanyak dari gempabumi (11), kebakaran hutan dan lahan (5), dan banjir (4). Kandidat terbesar adalah gempabumi pada 10 April 2021 pukul 14.00 yang tercatat di 18 kabupaten/kota. Sebanyak 14 kandidat memiliki total bobot tepat 1,0, sehingga dapat dibaca sebagai satu peristiwa utuh. Sembilan kandidat lain bertotal antara 0,24 dan 2,0 dan perlu diperiksa pakar, karena aturan ini hanya berdasar pada kesamaan waktu dan jenis kejadian.

=== Klaster Wilayah Terdampak (R2)

R2 menghasilkan 339 klaster dengan 1.525 keanggotaan wilayah pada 260 minggu berbeda. Banjir (133) dan cuaca ekstrem (111) membentuk 72% klaster. Sebagian besar klaster berukuran tiga wilayah (158) atau empat wilayah (80), dan yang terbesar berisi 18 wilayah, yaitu gempabumi pada minggu 5 April 2021.

=== Kejadian Berdampak Besar dan Tidak Lazim (R3 dan R5)

R3 menandai 570 kejadian (9,8%) sebagai berdampak besar, yaitu 309 karena korban jiwa dan 311 karena rumah rusak berat lima unit atau lebih, dengan sebagian memenuhi keduanya. Kejadian ini didominasi cuaca ekstrem (261), banjir (152), dan longsor (113).

R5 menandai 305 kejadian sebagai tidak lazim. Sebanyak 296 adalah kejadian basah pada musim kemarau dengan kondisi kering, yaitu 78,3% dari 378 kejadian basah pada kemarau, terutama cuaca ekstrem (125), banjir (85), dan longsor (71). Sisanya 9 adalah kekeringan (7) dan kebakaran hutan dan lahan (2) pada musim hujan dengan kondisi basah. Wilayah dengan kejadian tidak lazim terbanyak adalah Situbondo (31) dan Malang (30).

@gbr-hujan-r5 membandingkan akumulasi hujan empat minggu sebelum kejadian hidrometeorologi basah pada musim hujan dan musim kemarau. Median akumulasi hujan kejadian basah pada musim kemarau hanya 65,7 mm, jauh di bawah ambang 150 mm, sedangkan pada musim hujan mencapai 322,0 mm.

#figure(
  image("assets/visualisasi/hujan_r5.png", width: 100%),
  caption: [Sebaran akumulasi hujan empat minggu sebelum kejadian hidrometeorologi basah pada musim hujan dan musim kemarau],
) <gbr-hujan-r5>

=== Pola Berulang (R4)

R4 menghasilkan 123 pola, yaitu 28,5% dari 431 kombinasi kabupaten/kota, jenis bencana, dan musim. Sebanyak 118 pola berasal dari kelompok basah dan 5 dari kelompok kering. Menurut musimnya, 67 pola terjadi pada musim hujan, 47 pada peralihan, dan 9 pada kemarau, seperti yang ditunjukkan pada @gbr-r4-musim. Kelima pola dari kelompok kering seluruhnya berada pada musim kemarau. @tab-berulang menunjukkan pola yang paling sering teramati dari 19 tahun data.

#figure(
  text(size: 11pt, table(
    columns: (1fr, 1fr, 1fr, 90pt),
    align: (left + horizon, left + horizon, left + horizon, right + horizon),
    inset: (x: 8pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Kabupaten/kota*][*Jenis bencana*][*Musim*][*Jumlah tahun*],
    [Bojonegoro], [Banjir], [Hujan], [19],
    [Jember], [Banjir], [Hujan], [19],
    [Malang], [Cuaca ekstrem], [Peralihan], [19],
    [Pasuruan], [Banjir], [Hujan], [19],
    [Mojokerto], [Banjir], [Hujan], [18],
    [Sidoarjo], [Cuaca ekstrem], [Hujan], [18],
    [Gresik], [Banjir], [Hujan], [17],
    [Malang], [Cuaca ekstrem], [Hujan], [17],
  )),
  caption: [Delapan pola berulang yang paling sering teramati],
) <tab-berulang>

#figure(
  image("assets/visualisasi/r4_musim.png", width: 75%),
  caption: [Sebaran 123 pola berulang menurut musim dan kelompok bencana],
) <gbr-r4-musim>

=== Wilayah Rawan dan Berprioritas Tinggi (R6 dan R7)

R6 menetapkan 21 pasangan wilayah dan kelompok sebagai rawan, yaitu 11 basah dan 10 kering. Bojonegoro memiliki catatan basah terbanyak (355), sedangkan Situbondo memiliki catatan kering terbanyak (127). Daftar lengkapnya ada pada Lampiran A.6. R7 memilih enam di antaranya sebagai berprioritas tinggi, seluruhnya pada kelompok basah, seperti pada @tab-prioritas. Tidak ada wilayah kering yang berprioritas karena kejadian kering jarang berdampak besar (7 kejadian).

#figure(
  text(size: 11pt, table(
    columns: (1fr, 1fr, 1fr),
    align: (left + horizon, right + horizon, right + horizon),
    inset: (x: 8pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Wilayah*][*Catatan hidrometeorologi basah*][*Catatan berdampak besar*],
    [Bojonegoro], [355], [54],
    [Malang], [231], [32],
    [Jember], [302], [28],
    [Situbondo], [186], [27],
    [Pasuruan], [232], [26],
    [Tuban], [158], [25],
  )),
  caption: [Wilayah berprioritas tinggi untuk kelompok basah],
) <tab-prioritas>

Persebaran spasial wilayah rawan dan berprioritas tinggi ditunjukkan pada @gbr-peta-prioritas. Wilayah berprioritas tinggi membentuk dua pasangan yang bertetangga, yaitu Bojonegoro dan Tuban di barat laut serta Malang dan Pasuruan di bagian tengah, sedangkan Jember dan Situbondo di bagian timur tidak bertetangga dengan wilayah berprioritas tinggi lainnya.

#figure(
  image("assets/visualisasi/peta_prioritas.png", width: 100%),
  caption: [Persebaran wilayah rawan (R6), wilayah berprioritas tinggi (R7), dan koordinasi lintas wilayah (R8)],
) <gbr-peta-prioritas>

=== Rekomendasi Kesiapsiagaan (R8)

R8 menghasilkan 28 rekomendasi untuk keenam wilayah prioritas, dan 19 di antaranya disertai koordinasi lintas wilayah karena Bojonegoro bertetangga dengan Tuban serta Malang dengan Pasuruan. Kedua pasangan tersebut ditandai garis koordinasi pada @gbr-peta-prioritas. @tab-rekom merangkum rekomendasi per wilayah, dan daftar lengkapnya ada pada Lampiran A.7.

#figure(
  text(size: 10.5pt, table(
    columns: (1fr, 52pt, 1.9fr, 1fr),
    align: (left + horizon, right + horizon, left + horizon, left + horizon),
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Wilayah*][*Jumlah*][*Rekomendasi terkuat*][*Koordinasi dengan*],
    [Bojonegoro], [5], [Banjir pada musim hujan (19 tahun)], [Tuban],
    [Jember], [5], [Banjir pada musim hujan (19 tahun)], [-],
    [Malang], [6], [Cuaca ekstrem pada musim peralihan (19 tahun)], [Pasuruan],
    [Pasuruan], [4], [Banjir pada musim hujan (19 tahun)], [Malang],
    [Situbondo], [4], [Banjir pada musim hujan (17 tahun)], [-],
    [Tuban], [4], [Banjir pada musim hujan (16 tahun)], [Bojonegoro],
  )),
  caption: [Rekomendasi kesiapsiagaan per wilayah],
) <tab-rekom>

== Evaluasi Metrik & Semantik

Evaluasi dilakukan langsung pada basis data graf Neo4j 5.26.0 Community Edition menggunakan enam metrik yang mencakup analisis topologi graf (_Degree Centrality_ dan _Betweenness Centrality_), kinerja basis data (_Query Execution Time_), serta kualitas semantik (_Completeness_, _Accuracy_, serta _Provenance & Traceability_). Bukti tangkapan layar eksekusi keenam metrik tersebut pada Neo4j Browser disajikan pada Lampiran A.8.

=== Definisi dan Rumus Metrik Evaluasi

+ *_Degree Centrality_ ($C_D$).* Metrik ini mengukur tingkat keterhubungan langsung suatu simpul berdasarkan jumlah relasi yang dimilikinya @freeman1978centrality. Pada subgraf ketetanggaan $G = (V, E)$ dengan $n = |V| = 38$ kabupaten/kota, nilai _degree centrality_ ternormalisasi dirumuskan pada Persamaan berikut:
  $ C_D (v) = (op("deg")(v)) / (n - 1) $
  dengan $op("deg")(v)$ menyatakan jumlah kabupaten/kota yang bertetangga langsung dengan simpul $v$. Sebagai pelengkap analisis kebencanaan, dihitung pula jumlah kejadian (`TERJADI_DI`) dan frekuensi keterlibatan klaster lintas wilayah (`ANGGOTA_KLASTER` hasil R2) pada tiap kabupaten/kota.

+ *_Betweenness Centrality_ ($C_B$).* Metrik ini mengukur seberapa sering suatu simpul berperan sebagai jembatan pada jalur terpendek antara dua simpul lainnya @freeman1978centrality. Nilai mentah dan nilai ternormalisasinya dirumuskan sebagai:
  $ C_B (v) = sum_(s != v != t) (sigma_(s t) (v)) / (sigma_(s t)), quad C_B^("norm") (v) = (C_B (v)) / (((n - 1)(n - 2)) / 2) $
  dengan $sigma_(s t)$ menyatakan jumlah seluruh jalur terpendek antara simpul $s$ dan $t$, sedangkan $sigma_(s t) (v)$ menyatakan jumlah jalur terpendek tersebut yang melewati simpul $v$. Pada Neo4j Community Edition tanpa plugin GDS, perhitungan dilakukan secara eksak memakai fungsi `allShortestPaths` pada relasi `BERTETANGGA_DENGAN`.

+ *_Query Execution Time_ (Latensi Kueri).* Metrik kinerja basis data ini mengukur waktu eksekusi kueri Cypher (dalam milidetik) beserta jumlah akses internal basis data (_total db hits_) melalui perintah `PROFILE`. Evaluasi ini menguji efisiensi penelusuran relasi langsung (1-_hop_) maupun bertingkat (_multi-hop_) pada graf semantik.

+ *_Completeness_ (Kelengkapan).* Metrik kualitas semantik ini mengukur proporsi atribut, relasi inti, dan pemetaan taksonomi yang terisi lengkap terhadap seluruh populasi catatan kejadian pada graf @hogan2021kg:
  $ "Completeness" = (N_"terisi") / (N_"total") times 100% $
  dengan $N_"terisi"$ menyatakan jumlah kejadian yang memenuhi syarat kelengkapan dan $N_"total" = 5.804$ menyatakan seluruh simpul `Kejadian`.

+ *_Accuracy_ (Akurasi Inferensi).* Metrik ini mengukur tingkat kesesuaian keluaran aturan inferensi Cypher (R1 sampai R8) yang berjalan pada Neo4j terhadap hasil perhitungan acuan independen pada berkas CSV (`hitung_aturan.py`):
  $ "Accuracy" = (M_"sesuai") / (M_"total") times 100% $
  dengan $M_"sesuai"$ menyatakan jumlah indikator keluaran aturan yang bernilai sama persis antara Neo4j dan acuan `pandas`, sedangkan $M_"total"$ menyatakan seluruh indikator utama R1 sampai R8.

+ *_Provenance & Traceability_ (Asal-Usul dan Keterlacakan).* _Provenance_ mengukur proporsi simpul dan relasi hasil inferensi yang menyimpan label kode aturan pembentuk (`aturan`), sedangkan _traceability_ mengukur proporsi rekomendasi akhir (R8) yang dapat ditelusuri balik secara utuh melalui rantai aturan (`R8` ke `R7`, `R6`, `R4`, `R3`) hingga ke catatan kejadian DIBI asalnya:
  $ "Provenance" = (F_"berlabel") / (F_"total") times 100%, quad "Traceability" = (R_"terlacak") / (R_"total") times 100% $

  dengan $F_"berlabel"$ menyatakan jumlah fakta hasil inferensi (_node_ dan relasi baru) yang menyimpan atribut kode `aturan`, $F_"total"$ menyatakan total seluruh fakta hasil inferensi yang diperiksa, $R_"terlacak"$ menyatakan jumlah rekomendasi R8 yang rantai penalarannya terlacak utuh hingga ke simpul `Kejadian` DIBI asal, dan $R_"total"$ menyatakan seluruh simpul `Rekomendasi` yang dihasilkan.

=== Hasil Pengukuran Metrik pada Neo4j

Hasil pengukuran _Degree Centrality_ dan _Betweenness Centrality_ pada subgraf ketetanggaan 38 kabupaten/kota (kepadatan subgraf 9,82% dengan dua komponen terhubung, yaitu 34 wilayah Jawa Daratan dan 4 wilayah Pulau Madura) dirangkum pada @tab-eval-sentralitas, dengan tangkapan layar Neo4j Browser pada @gbr-eval-degree dan @gbr-eval-betweenness.

#figure(
  text(size: 10.5pt, table(
    columns: (1fr, 56pt, 62pt, 66pt, 66pt, 56pt),
    align: (left + horizon, right + horizon, right + horizon, right + horizon, right + horizon, right + horizon),
    inset: (x: 5pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Kabupaten/kota*][*Degree*][*$C_D$ norm*][*$C_B$ raw*][*$C_B$ norm*][*Klaster R2*],
    [Malang], [9], [0,2432], [222,64], [0,3343], [82],
    [Mojokerto], [8], [0,2162], [97,31], [0,1461], [98],
    [Probolinggo], [7], [0,1892], [127,68], [0,1917], [56],
    [Bojonegoro], [6], [0,1622], [71,61], [0,1075], [92],
    [Jombang], [6], [0,1622], [107,36], [0,1612], [89],
    [Pasuruan], [6], [0,1622], [66,42], [0,0997], [77],
  )),
  caption: [Hasil pengukuran _Degree Centrality_ dan _Betweenness Centrality_ (enam wilayah teratas)],
) <tab-eval-sentralitas>

Kabupaten Malang menempati peringkat pertama pada _Degree Centrality_ (9 tetangga, $C_D = 0,2432$) sekaligus _Betweenness Centrality_ ($C_B = 222,64$, $C_B^("norm") = 0,3343$). Karena Malang juga masuk enam wilayah berprioritas tinggi (R7), hasil ini menegaskan perannya sebagai simpul koridor koordinasi paling strategis di Jawa Timur yang menghubungkan wilayah tengah, selatan, dan timur. Sementara itu, Mojokerto (98 klaster), Bojonegoro (92 klaster), dan Jombang (89 klaster) menunjukkan bahwa wilayah dengan derajat ketetanggaan tinggi cenderung paling sering terlibat dalam klaster bencana lintas wilayah (R2).

@gbr-sentralitas memetakan subgraf ketetanggaan tersebut dengan ukuran simpul sebanding nilai _betweenness centrality_, dan keenam wilayah pada @tab-eval-sentralitas ditandai dengan warna ungu. Peta ini memperlihatkan posisi Malang di persimpangan jalur yang menghubungkan wilayah tengah, selatan, dan timur, sedangkan empat kabupaten di Madura membentuk komponen terpisah.

#figure(
  image("assets/visualisasi/sentralitas.png", width: 100%),
  caption: [Subgraf ketetanggaan kabupaten/kota dengan ukuran simpul sebanding _betweenness centrality_],
) <gbr-sentralitas>

Hasil pengukuran _Query Execution Time_ pada Neo4j 5.26.0 dirangkum pada @tab-eval-latensi, dengan bukti rencana eksekusi `PROFILE` kueri _multi-hop_ R8 pada @gbr-eval-latency.

#figure(
  text(size: 10pt, table(
    columns: (1.55fr, 1.05fr, 84pt),
    align: (left + horizon, left + horizon, right + horizon),
    inset: (x: 6pt, y: 4pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Jenis kueri*][*Tingkat penelusuran*][*Waktu eksekusi*],
    [Pemuatan data dan fakta (`01_muat_data.cypher`)], [18 pernyataan (10.369 _node_)], [9.520,0 ms],
    [Eksekusi aturan R1 (kandidat peristiwa)], [1-_hop_ (agregasi waktu dan jenis)], [394,3 ms],
    [Eksekusi aturan R2 (klaster wilayah, APOC)], [_Multi-hop_ komponen terhubung], [1.584,5 ms],
    [Eksekusi aturan R3 (kejadian berdampak besar)], [Pemindaian atribut dampak (Q3)], [291,2 ms],
    [Eksekusi aturan R4 (pola berulang musiman)], [2-_hop_ (wilayah, jenis, musim)], [337,6 ms],
    [Eksekusi aturan R5 (kejadian tidak lazim)], [2-_hop_ (kelompok, musim, kondisi)], [339,9 ms],
    [Eksekusi aturan R6 (wilayah rawan)], [2-_hop_ (agregasi Q3 per kelompok)], [261,4 ms],
    [Eksekusi aturan R7 (wilayah prioritas tinggi)], [2-_hop_ berantai (R3 dan R6)], [278,0 ms],
    [Eksekusi aturan R8 (rekomendasi kesiapsiagaan)], [3-_hop_ berantai (R4, R7, tetangga)], [275,0 ms],
    [Kueri pembacaan kejadian per wilayah], [1-_hop_ (median 5 uji)], [39,9 ms],
    [Kueri pembacaan kejadian per kelompok], [2-_hop_ (median 5 uji)], [23,8 ms],
    [Kueri telusur penjelasan satu wilayah (Bojonegoro)], [3-_hop_ (median 5 uji)], [13,6 ms],
    [`PROFILE` kueri koordinasi prioritas (R8)], [3-_hop_ (3.026 _db hits_)], [91,0 ms],
    [Kueri evaluasi metrik (5 kueri pada Browser)], [1 sampai _multi-hop_], [147 sampai 449 ms],
  )),
  caption: [Hasil pengukuran _Query Execution Time_ pada Neo4j 5.26.0],
) <tab-eval-latensi>


Seluruh kueri pembacaan 1-_hop_ hingga 3-_hop_ merespons di bawah 40 ms, dan profil eksekusi kueri _multi-hop_ R8 menyelesaikan 3.026 _db hits_ dalam 91 ms. Efisiensi ini tercapai karena fakta inferensi dimaterialisasi langsung pada graf serta didukung sembilan batasan keunikan dan indeks pada simpul kunci.

@gbr-latensi menyajikan hasil tersebut dalam skala logaritmik. Seluruh kueri pembacaan dan penelusuran penjelasan berada di bawah garis 100 ms, sedangkan waktu terlama terdapat pada pemuatan data dan eksekusi R2, yang dijalankan saat membangun basis pengetahuan dan menjalankan inferensi, bukan pada setiap penelusuran.

#figure(
  image("assets/visualisasi/latensi_kueri.png", width: 100%),
  caption: [Perbandingan waktu eksekusi kueri pada Neo4j 5.26.0 (skala logaritmik)],
) <gbr-latensi>

Ringkasan hasil evaluasi tiga metrik kualitas semantik (_Completeness_, _Accuracy_, serta _Provenance & Traceability_) disajikan pada @tab-eval-semantik, dengan tangkapan layar Neo4j Browser pada @gbr-eval-completeness, @gbr-eval-accuracy, dan @gbr-eval-provenance.

#figure(
  text(size: 10.5pt, table(
    columns: (116pt, 1fr, 74pt),
    align: (left + horizon, left + horizon, right + horizon),
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Metrik semantik*][*Cakupan pengujian pada Neo4j*][*Hasil*],
    [_Completeness_ (atribut dan relasi inti)], [Atribut inti (`id`, `waktu`, `tahun`) dan 5 relasi wajib (`TERJADI_DI`, `BERJENIS`, `DALAM_CUACA`, `PADA_MUSIM`, `DALAM_KONDISI`) pada 5.804 kejadian], [100,0% (5.804/5.804)],
    [_Completeness_ (taksonomi)], [Pemetaan `JenisBencana` ke `KelompokBencana` (1 catatan jenis Lainnya sengaja tidak digolongkan)], [99,98% (5.803/5.804)],
    [_Accuracy_ (kesesuaian inferensi)], [Perbandingan 11 indikator keluaran aturan R1 sampai R8 antara Neo4j 5.26.0 dan acuan `pandas`, ditambah uji eksekusi ulang (_idempotency_)], [100,0% (11/11 cocok)],
    [_Provenance_ (simpul dan relasi baru)], [Kepemilikan label `aturan` pada seluruh 390 simpul inferensi berlabel (`KandidatPeristiwa`, `KlasterWilayah`, `Rekomendasi`) dan 2.672 relasi baru], [100,0% (0 hilang)],
    [_Traceability_ (rantai berantai)], [Penelusuran utuh seluruh rekomendasi R8 melalui rantai `R8` ke `R7`, `R6`, `R4`, dan `R3` hingga simpul `Kejadian` DIBI asal], [100,0% (28/28 terlacak)],
  )),
  caption: [Ringkasan hasil evaluasi kualitas semantik pada Neo4j 5.26.0],
) <tab-eval-semantik>

Selain pencapaian kuantitatif pada @tab-eval-semantik, pemeriksaan konsistensi struktural mengonfirmasi nol pelanggaran sifat simetris maupun _self-loop_ pada `BERTETANGGA_DENGAN`, nol pelanggaran sifat fungsional pada `Kejadian`, serta hasil yang tetap identik ketika R1 sampai R8 dijalankan ulang (392 _node_ dan 2.672 relasi). Secara kewajaran domain, hasil antaraturan saling menguatkan (R1 dan R2 bekerja dengan mekanisme berbeda namun sama-sama menemukan peristiwa gempabumi April 2021 di 18 kabupaten/kota), pola berulang (R4) selaras dengan musim (banjir dominan pada musim hujan dan seluruh 5 pola kering berada pada musim kemarau), sedangkan tanda tidak lazim (R5) ditempatkan secara proporsional sebagai bahan telaah pakar karena hujan lebat jangka pendek atau angin kencang tetap dapat terjadi pada minggu yang secara akumulatif kering.



== Pemanfaatan bagi Mitigasi Bencana

Hasil inferensi dapat dipakai sebagai daftar kerja bagi pakar. Wilayah berprioritas tinggi (R7) menunjukkan tempat mitigasi perlu dipusatkan (@gbr-peta-prioritas), sedangkan rekomendasi (R8) menyebutkan jenis bencana, musim, dan wilayah tetangga yang perlu dikoordinasikan. Klaster wilayah (R2) membantu merencanakan koordinasi antarwilayah ketika satu jenis bencana melanda banyak wilayah dalam seminggu, dan kejadian tidak lazim (R5) serta kandidat peristiwa (R1) menandai catatan yang perlu diperiksa lebih dahulu. Setiap hasil dapat ditelusuri kembali ke aturan dan catatan pembentuknya.


// ============================================================
// BAB V — KESIMPULAN DAN SARAN
// ============================================================

= KESIMPULAN DAN SARAN

== Kesimpulan

+ Data historis kejadian bencana DIBI (5.804 catatan tanpa nilai kosong), data cuaca mingguan Open-Meteo (4.505 kombinasi wilayah dan minggu), topologi 69 pasang kabupaten/kota bertetangga (138 relasi dua arah), serta lima fakta pengetahuan domain berhasil direpresentasikan secara terstruktur dan konsisten ke dalam _semantic graph_ Neo4j dengan total 10.369 _node_ dan 29.207 relasi yang dilengkapi batasan keunikan serta pemuatan idempoten.
+ Delapan aturan inferensi implikasi berbasis kueri Cypher (R1 sampai R8), termasuk penalaran berantai pada R7 (memakai hasil R3 dan R6) serta R8 (memakai hasil R4, R7, dan fakta ketetanggaan), berhasil merumuskan dan menurunkan 392 _node_ dan 2.672 relasi baru, yaitu 23 kandidat peristiwa, 339 klaster wilayah, 570 kejadian berdampak besar, 123 pola berulang, 305 kejadian tidak lazim, 21 wilayah rawan, 6 wilayah berprioritas tinggi, dan 28 rekomendasi kesiapsiagaan (19 di antaranya disertai koordinasi lintas wilayah).
+ Setiap fakta hasil inferensi disimpan bersama kode aturan pembentuknya sehingga dapat ditelusuri kembali hingga ke catatan asal dan dinilai wajar karena selaras dengan sebaran data, musim, serta konsisten antaraturan (seperti R1 dan R2 yang sama-sama mendeteksi peristiwa gempabumi April 2021 di 18 wilayah). Hasil tersebut dapat dimanfaatkan pakar dan BPBD sebagai daftar kerja berbasis bukti untuk memusatkan kesiapsiagaan (terutama pada 6 wilayah prioritas basah dan koordinasi Bojonegoro dengan Tuban serta Malang dengan Pasuruan), sementara penetapan tindakan mitigasi teknis tetap berada pada kewenangan pakar dan BPBD.

== Saran

+ *Bagi pakar kebencanaan dan BPBD,* hasil kandidat peristiwa (R1), kejadian tidak lazim (R5), dan rekomendasi kesiapsiagaan (R8) disarankan untuk ditelaah serta dikonfirmasi terhadap catatan lapangan sebelum dijadikan dasar penetapan kebijakan mitigasi.
+ *Bagi pengembangan basis pengetahuan selanjutnya,* batas musim dan ambang relatif kuartil ketiga (Q3) disarankan untuk disesuaikan dengan standar operasional daerah atau disediakan sebagai parameter yang dapat diatur oleh pakar, serta memperluas indikator dampak pada R3 (seperti jumlah warga terdampak dan mengungsi) agar bencana kering seperti kekeringan ikut terwakili secara proporsional.
+ *Bagi pengembangan data dan model,* penelitian selanjutnya disarankan menggunakan data cuaca beresolusi harian yang juga mencakup periode tanpa kejadian bencana, serta menambahkan fakta pengetahuan pendukung seperti fenomena iklim (misalnya ENSO atau IOD) dan faktor fisik wilayah.
+ *Bagi pengembangan sistem,* disarankan membangun antarmuka interaktif beserta visualisasi graf bagi pengguna non-teknis, menambahkan integrasi pembaruan data secara berkala, serta memperluas cakupan analisis ke provinsi lain di Indonesia.


// ============================================================
// DAFTAR PUSTAKA
// ============================================================
#heading(numbering: none)[DAFTAR PUSTAKA]

#{
  // Format APA edisi 7 dari berkas refs/refs.bib
  set par(first-line-indent: 0pt, justify: false)
  bibliography("refs/refs.bib", style: "apa", title: none)
}


// ============================================================
// LAMPIRAN — JADWAL PENGERJAAN DAN KONTRIBUSI ANGGOTA
// ============================================================

#let panggilan = ("Abid", "Lyonel", "Ryan")

#heading(numbering: none)[LAMPIRAN]

Lampiran ini memuat jadwal pengerjaan proyek, pembagian tugas anggota, daftar kabupaten/kota yang bertetangga, skrip Cypher, daftar wilayah rawan dan rekomendasi, bukti tangkapan layar evaluasi metrik dan semantik pada Neo4j, serta tangkapan layar antarmuka web.

#heading(level: 2, numbering: none)[A.1 Jadwal Pengerjaan]

Pengerjaan proyek berlangsung selama dua minggu, mulai Senin, 30 November 2026 sampai Minggu, 13 Desember 2026, dan hasilnya dijadwalkan dipresentasikan pada Senin, 14 Desember 2026. Jadwal pengerjaan ditunjukkan pada @tab-jadwal.

#let tahap-gantt = (
  ("1. Akuisisi", 0, 1),
  ("2. Validasi", 2, 3),
  ("3. Representasi", 4, 6),
  ("4. Inferensi", 7, 10),
  ("5. Penjelasan dan justifikasi", 11, 12),
  ("Finalisasi", 13, 13),
  ("Presentasi", 14, 14),
)
#let jumlah-hari = 15
#let tanggal-gantt = range(30, 31) + range(1, 15)
#let hari-gantt = (("S", "S", "R", "K", "J", "S", "M") * 3).slice(0, jumlah-hari)

#figure(
  {
    set text(size: 8pt)
    table(
      columns: (74pt,) + (1fr,) * jumlah-hari,
      inset: (x: 1pt, y: 4pt),
      align: center + horizon,
      stroke: 0.5pt + luma(120),
      fill: (_, y) => if y < 3 { luma(235) },
      table.header(
        table.cell(rowspan: 3, align: left + horizon, inset: (x: 5pt))[*Tahap*],
        table.cell(colspan: 1)[*Nov*],
        table.cell(colspan: jumlah-hari - 1)[*Desember 2026*],
        ..tanggal-gantt.map(t => [#t]),
        ..hari-gantt.map(h => [#h]),
      ),
      ..tahap-gantt.map(((nama, a, b)) => (
        table.cell(align: left, inset: (x: 5pt, y: 4pt))[#nama],
        ..range(jumlah-hari).map(i => table.cell(fill: if i >= a and i <= b {
          if nama == "Presentasi" { rgb("#d9a441") } else { rgb("#5b7290") }
        })[]),
      )).flatten(),
    )
  },
  caption: [Jadwal pengerjaan (30 November – 14 Desember 2026)],
) <tab-jadwal>

Setiap tahap dikerjakan bersama oleh ketiga anggota. Tahap inferensi diberi waktu paling panjang karena mencakup pembuatan fitur pemilihan dan eksekusi aturan serta pengujian aturan pada seluruh data. Hari terakhir sebelum presentasi digunakan untuk finalisasi laporan dan persiapan demonstrasi.

#heading(level: 2, numbering: none)[A.2 Kontribusi Anggota per Tahap]

// TODO: sesuaikan tabel kontribusi dengan pekerjaan yang benar-benar dilakukan tiap anggota.

Setiap tahap pengembangan dibagi menjadi tiga bagian yang dikerjakan secara paralel dengan beban yang setara. Dengan pembagian ini, setiap anggota terlibat dalam seluruh tahap, mulai dari akuisisi sampai penjelasan dan justifikasi. Rincian tugas setiap anggota pada setiap tahap ditunjukkan pada @tab-tugas.

#let baris-tahap(nama, tanggal, t1, t2, t3) = (
  table.cell(rowspan: 3)[*#nama* \ #text(size: 9.5pt, tanggal)],
  panggilan.at(0), t1,
  panggilan.at(1), t2,
  panggilan.at(2), t3,
)

#pagebreak()

#[
  #show figure: set block(breakable: true)
  #figure(
    {
      set text(size: 10.5pt)
      table(
        columns: (88pt, 52pt, 1fr),
        align: left + horizon,
        inset: (x: 6pt, y: 5pt),
        stroke: 0.5pt + luma(120),
        fill: (_, y) => if y == 0 { luma(235) },
        table.header[*Tahap*][*Anggota*][*Tugas*],
        ..baris-tahap([1\. Akuisisi], [30 Nov – 1 Des],
          [Mengkaji referensi penggolongan jenis bencana dan dampaknya, serta merumuskan fakta dan aturan terkait jenis bencana],
          [Mengkaji referensi wilayah administrasi dan hubungan antarwilayah, serta merumuskan fakta dan aturan terkait wilayah],
          [Menganalisis data historis serta referensi terkait waktu kejadian dan cuaca, serta merumuskan fakta dan aturan terkait waktu dan cuaca]),
          ..baris-tahap([2\. Validasi], [2 – 3 Des],
          [Menyusun pemeriksaan konsistensi basis pengetahuan],
          [Menyusun pemeriksaan kelengkapan basis pengetahuan],
          [Menyusun contoh kasus dari data historis untuk menguji setiap aturan]),
        ..baris-tahap([3\. Representasi], [4 – 6 Des],
          [Merancang skema graf, memodelkan jenis bencana dan dampak, serta menulis aturan Cypher terkait jenis bencana],
          [Memodelkan kabupaten/kota, provinsi, dan hubungan antarwilayah, membuat skrip pemuat CSV ke Neo4j, serta menulis aturan Cypher terkait wilayah],
          [Membersihkan data, memodelkan data cuaca mingguan, serta menulis aturan Cypher terkait waktu dan cuaca]),
        ..baris-tahap([4\. Inferensi], [7 – 10 Des],
          [Membangun fitur bagi pengguna untuk memilih dan menjalankan aturan Cypher pada graf],
          [Menjalankan setiap aturan pada seluruh data dan mencatat aturan pembentuk pada setiap fakta baru],
          [Mencocokkan hasil inferensi dengan perhitungan langsung pada data serta memperbaiki aturan yang keliru]),
        ..baris-tahap([5\. Penjelasan dan justifikasi], [11 – 12 Des],
          [Menyusun laporan pola kejadian hasil inferensi],
          [Membuat visualisasi graf dan penjelasan asal-usul setiap pola],
          [Mengevaluasi kewajaran pola dengan mencocokkannya pada data kejadian, data cuaca, dan referensi]),
        ..baris-tahap([Finalisasi], [13 Des],
          [Menyusun bagian hasil pada laporan akhir],
          [Menyiapkan presentasi dan demonstrasi sistem],
          [Merapikan repositori dan dokumentasi]),
        table.cell[*Presentasi* \ #text(size: 9.5pt)[14 Des]],
        table.cell(colspan: 2)[Seluruh anggota mempresentasikan hasil proyek dan mendemonstrasikan sistem],
      )
    },
    caption: [Rincian tugas setiap anggota per tahap],
  ) <tab-tugas>
]

#pagebreak()
#heading(level: 2, numbering: none)[A.3 Daftar Kabupaten/Kota yang Bertetangga]

Daftar pada @tab-tetangga diurutkan berdasarkan jumlah tetangga, lalu menurut abjad. Nama kabupaten dan kota ditulis terpisah karena data DIBI mencatatnya sebagai wilayah yang berbeda.

#[
  #show figure: set block(breakable: true)
  #set table.cell(breakable: false)
  #show figure.caption: set block(sticky: true)
  #figure(
    text(size: 9.5pt, table(
      columns: (88pt, 1fr, 42pt),
      align: (left + top, left + top, center + top),
      inset: (x: 6pt, y: 3pt),
      stroke: 0.5pt + luma(120),
      fill: (_, y) => if y == 0 { luma(235) },
      table.header[*Kabupaten/kota*][*Bertetangga dengan*][*Jumlah*],
      [Kab. Malang], [Batu, Kab. Blitar, Jombang, Kab. Kediri, Lumajang, Kota Malang, Kab. Mojokerto, Kab. Pasuruan, Kab. Probolinggo], [9],
      [Kab. Mojokerto], [Batu, Gresik, Jombang, Lamongan, Kab. Malang, Kota Mojokerto, Kab. Pasuruan, Sidoarjo], [8],
      [Kab. Probolinggo], [Bondowoso, Jember, Lumajang, Kab. Malang, Kab. Pasuruan, Kota Probolinggo, Situbondo], [7],
      [Bojonegoro], [Jombang, Lamongan, Kab. Madiun, Nganjuk, Ngawi, Tuban], [6],
      [Jombang], [Bojonegoro, Kab. Kediri, Lamongan, Kab. Malang, Kab. Mojokerto, Nganjuk], [6],
      [Kab. Kediri], [Kab. Blitar, Jombang, Kota Kediri, Kab. Malang, Nganjuk, Tulungagung], [6],
      [Kab. Madiun], [Bojonegoro, Kota Madiun, Magetan, Nganjuk, Ngawi, Ponorogo], [6],
      [Nganjuk], [Bojonegoro, Jombang, Kab. Kediri, Kab. Madiun, Ponorogo, Tulungagung], [6],
      [Kab. Pasuruan], [Batu, Kab. Malang, Kab. Mojokerto, Kota Pasuruan, Kab. Probolinggo, Sidoarjo], [6],
      [Ponorogo], [Kab. Madiun, Magetan, Nganjuk, Pacitan, Trenggalek, Tulungagung], [6],
      [Lamongan], [Bojonegoro, Gresik, Jombang, Kab. Mojokerto, Tuban], [5],
      [Tulungagung], [Kab. Blitar, Kab. Kediri, Nganjuk, Ponorogo, Trenggalek], [5],
      [Kab. Blitar], [Kota Blitar, Kab. Kediri, Kab. Malang, Tulungagung], [4],
      [Bondowoso], [Banyuwangi, Jember, Kab. Probolinggo, Situbondo], [4],
      [Gresik], [Lamongan, Kab. Mojokerto, Sidoarjo, Surabaya], [4],
      [Jember], [Banyuwangi, Bondowoso, Lumajang, Kab. Probolinggo], [4],
      [Magetan], [Kab. Madiun, Kota Madiun, Ngawi, Ponorogo], [4],
      [Sidoarjo], [Gresik, Kab. Mojokerto, Kab. Pasuruan, Surabaya], [4],
      [Banyuwangi], [Bondowoso, Jember, Situbondo], [3],
      [Batu], [Kab. Malang, Kab. Mojokerto, Kab. Pasuruan], [3],
      [Lumajang], [Jember, Kab. Malang, Kab. Probolinggo], [3],
      [Ngawi], [Bojonegoro, Kab. Madiun, Magetan], [3],
      [Situbondo], [Banyuwangi, Bondowoso, Kab. Probolinggo], [3],
      [Trenggalek], [Pacitan, Ponorogo, Tulungagung], [3],
      [Kota Madiun], [Kab. Madiun, Magetan], [2],
      [Pacitan], [Ponorogo, Trenggalek], [2],
      [Pamekasan], [Sampang, Sumenep], [2],
      [Sampang], [Bangkalan, Pamekasan], [2],
      [Surabaya], [Gresik, Sidoarjo], [2],
      [Tuban], [Bojonegoro, Lamongan], [2],
      [Bangkalan], [Sampang], [1],
      [Kota Blitar], [Kab. Blitar], [1],
      [Kota Kediri], [Kab. Kediri], [1],
      [Kota Malang], [Kab. Malang], [1],
      [Kota Mojokerto], [Kab. Mojokerto], [1],
      [Kota Pasuruan], [Kab. Pasuruan], [1],
      [Kota Probolinggo], [Kab. Probolinggo], [1],
      [Sumenep], [Pamekasan], [1],
    )),
    caption: [Fakta kabupaten/kota yang bertetangga],
  ) <tab-tetangga>
]

#heading(level: 2, numbering: none)[A.4 Skrip Pemuatan Data dan Basis Pengetahuan]

Skrip berikut memuat data dan basis pengetahuan ke Neo4j. Berkas CSV disalin ke folder _import_ Neo4j, lalu setiap langkah dijalankan berurutan.

```cypher
// Langkah 1. Batasan keunikan
CREATE CONSTRAINT IF NOT EXISTS FOR (p:Provinsi) REQUIRE p.nama IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (k:Kejadian) REQUIRE k.id IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (w:Kabupaten) REQUIRE w.nama IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (j:JenisBencana) REQUIRE j.nama IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (g:KelompokBencana) REQUIRE g.nama IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (c:CuacaMingguan) REQUIRE c.kunci IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (m:Musim) REQUIRE m.nama IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (s:KondisiCuaca) REQUIRE s.nama IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (pk:PenandaKejadian) REQUIRE pk.nama IS UNIQUE;
```

```cypher
// Langkah 2. Provinsi, Kabupaten/Kota, Jenis Bencana
LOAD CSV WITH HEADERS FROM
  'file:///dibi_bnpb_with_weekly_weather.csv' AS baris
MERGE (p:Provinsi {nama: baris.Provinsi})
  ON CREATE SET p.kode = baris.`Kode Provinsi`
MERGE (w:Kabupaten {nama: baris.Kabupaten})
  ON CREATE SET w.kode = baris.`Kode Kabupaten`
MERGE (j:JenisBencana {nama: baris.`Jenis Bencana`})
MERGE (w)-[:BAGIAN_DARI]->(p);
```

```cypher
// Langkah 3. Fakta pengetahuan
// F1 penggolongan jenis bencana (jenis Lainnya sengaja tidak digolongkan)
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

// F2 musim dan F3 kondisi curah hujan (batas 150 mm akumulasi 4 minggu)
UNWIND [['Hujan', [12, 1, 2, 3]], ['Peralihan', [4, 5, 10, 11]],
        ['Kemarau', [6, 7, 8, 9]]] AS item
MERGE (m:Musim {nama: item[0]})
  SET m.bulan = item[1];

UNWIND ['Basah', 'Kering'] AS nama_kondisi
MERGE (s:KondisiCuaca {nama: nama_kondisi})
  SET s.batas_mm = 150;

// F5 kabupaten/kota bertetangga (disimpan dua arah)
LOAD CSV WITH HEADERS FROM 'file:///tetangga_dibi.csv' AS r
MATCH (a:Kabupaten {nama: r.dari}), (b:Kabupaten {nama: r.ke})
MERGE (a)-[:BERTETANGGA_DENGAN]->(b);
```

```cypher
// Langkah 4. Cuaca mingguan (satu node per kabupaten/kota dan minggu)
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
```

```cypher
// Langkah 5. Kejadian bencana (satu node per catatan)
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
```

```cypher
// Langkah 6. Musim dan kondisi setiap kejadian
MATCH (k:Kejadian), (m:Musim)
WHERE k.bulan IN m.bulan
MERGE (k)-[:PADA_MUSIM]->(m);

MATCH (k:Kejadian)-[:DALAM_CUACA]->(c:CuacaMingguan), (s:KondisiCuaca)
WHERE (s.nama = 'Basah' AND c.hujan_4w >= s.batas_mm)
   OR (s.nama = 'Kering' AND c.hujan_4w < s.batas_mm)
MERGE (k)-[:DALAM_KONDISI]->(s);
```

```cypher
// Pemeriksaan jumlah (bandingkan dengan tabel ukuran graf pada laporan)
// MATCH (n) RETURN labels(n) AS node, count(*) AS jumlah;
// MATCH ()-[r]->() RETURN type(r) AS relasi, count(*) AS jumlah;
```

#heading(level: 2, numbering: none)[A.5 Kueri Aturan Inferensi]

Kueri R3 dan R7 ada pada subbab 3.3. Kueri aturan lainnya adalah sebagai berikut.

#block(breakable: false)[
*R1: kandidat peristiwa lintas wilayah.*

```cypher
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
```
]

#block(breakable: false)[
*R2: klaster wilayah terdampak.* Kueri ini memerlukan plugin APOC untuk menelusuri wilayah yang saling terhubung.

```cypher
MATCH (k:Kejadian)-[:BERJENIS]->(j:JenisBencana),
      (k)-[:TERJADI_DI]->(w:Kabupaten),
      (k)-[:DALAM_CUACA]->(c:CuacaMingguan)
WITH j, c.awal_minggu AS minggu, collect(DISTINCT w) AS wilayah
UNWIND wilayah AS a
CALL apoc.path.subgraphNodes(a, {
  relationshipFilter: 'BERTETANGGA_DENGAN',
  whitelistNodes: wilayah}) YIELD node
WITH j, minggu, a, collect(node) AS komponen
WITH j, minggu, a, komponen, [x IN komponen | x.nama] AS nama
WHERE size(komponen) >= 2
  AND a.nama = reduce(m = nama[0], x IN nama |
                      CASE WHEN x < m THEN x ELSE m END)
WITH percentileCont(size(komponen), 0.75) AS ambang,
     collect({jenis: j.nama, minggu: minggu,
              wakil: a.nama, anggota: komponen}) AS semua
UNWIND semua AS g
WITH g, ambang
WHERE size(g.anggota) >= ambang
MERGE (kl:KlasterWilayah {
  jenis: g.jenis, minggu: g.minggu, wakil: g.wakil})
  SET kl.ukuran = size(g.anggota),
      kl.aturan = 'R2'
WITH kl, g
UNWIND g.anggota AS w
MERGE (w)-[r:ANGGOTA_KLASTER]->(kl)
  SET r.aturan = 'R2';
```
]

#block(breakable: false)[
*R4: pola berulang.*

```cypher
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
```
]

#block(breakable: false)[
*R5: kejadian tidak lazim.*

```cypher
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
```
]

#block(breakable: false)[
*R6: wilayah rawan.*

```cypher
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
```
]

#block(breakable: false)[
*R8: rekomendasi kesiapsiagaan.*

```cypher
MATCH (w:Kabupaten)-[:PRIORITAS_UNTUK]->(g:KelompokBencana),
      (w)-[b:BERULANG_PADA]->(j:JenisBencana)-[:TERMASUK]->(g)
OPTIONAL MATCH (w)-[:BERTETANGGA_DENGAN]->(t:Kabupaten)
               -[:PRIORITAS_UNTUK]->(g)
WITH w, j, b, t
ORDER BY t.nama
WITH w, j, b, collect(DISTINCT t.nama) AS koordinasi
MERGE (r:Rekomendasi {
  wilayah: w.nama, jenis: j.nama, musim: b.musim})
  SET r.jumlah_tahun = b.jumlah_tahun,
      r.koordinasi = koordinasi,
      r.aturan = 'R8'
MERGE (w)-[d:DIREKOMENDASIKAN]->(r)
  SET d.aturan = 'R8';
```
]

#heading(level: 2, numbering: none)[A.6 Daftar Wilayah Rawan (R6)]

@tab-rawan memuat 21 pasangan wilayah dan kelompok yang rawan menurut R6, diurutkan menurut banyaknya catatan kejadian.

#[
  #show figure: set block(breakable: true)
  #set table.cell(breakable: false)
  #show figure.caption: set block(sticky: true)
  #figure(
    text(size: 10pt, table(
      columns: (1.4fr, 1fr, 80pt, 80pt),
      align: (left + horizon, left + horizon, right + horizon, center + horizon),
      inset: (x: 6pt, y: 4pt),
      stroke: 0.5pt + luma(120),
      fill: (_, y) => if y == 0 { luma(235) },
      table.header[*Kelompok*][*Kabupaten/kota*][*Banyak catatan*][*Prioritas*],
      [Hidrometeorologi basah], [Bojonegoro], [355], [Ya],
      [Hidrometeorologi basah], [Jember], [302], [Ya],
      [Hidrometeorologi basah], [Pasuruan], [232], [Ya],
      [Hidrometeorologi basah], [Malang], [231], [Ya],
      [Hidrometeorologi basah], [Trenggalek], [203], [-],
      [Hidrometeorologi basah], [Ponorogo], [201], [-],
      [Hidrometeorologi basah], [Situbondo], [186], [Ya],
      [Hidrometeorologi basah], [Sidoarjo], [184], [-],
      [Hidrometeorologi basah], [Mojokerto], [181], [-],
      [Hidrometeorologi basah], [Gresik], [158], [-],
      [Hidrometeorologi basah], [Tuban], [158], [Ya],
      [Hidrometeorologi kering], [Situbondo], [127], [-],
      [Hidrometeorologi kering], [Ponorogo], [105], [-],
      [Hidrometeorologi kering], [Trenggalek], [73], [-],
      [Hidrometeorologi kering], [Mojokerto], [65], [-],
      [Hidrometeorologi kering], [Nganjuk], [65], [-],
      [Hidrometeorologi kering], [Bojonegoro], [50], [-],
      [Hidrometeorologi kering], [Magetan], [47], [-],
      [Hidrometeorologi kering], [Jombang], [43], [-],
      [Hidrometeorologi kering], [Bondowoso], [36], [-],
      [Hidrometeorologi kering], [Pasuruan], [34], [-],
    )),
    caption: [Wilayah rawan menurut R6],
  ) <tab-rawan>
]

#heading(level: 2, numbering: none)[A.7 Daftar Rekomendasi Kesiapsiagaan (R8)]

@tab-rekom-lengkap memuat 28 rekomendasi hasil R8 beserta wilayah tetangga yang perlu dikoordinasikan.

#[
  #show figure: set block(breakable: true)
  #set table.cell(breakable: false)
  #show figure.caption: set block(sticky: true)
  #figure(
    text(size: 10pt, table(
      columns: (1fr, 1.2fr, 1fr, 56pt, 1fr),
      align: (left + horizon, left + horizon, left + horizon, right + horizon, left + horizon),
      inset: (x: 6pt, y: 4pt),
      stroke: 0.5pt + luma(120),
      fill: (_, y) => if y == 0 { luma(235) },
      table.header[*Wilayah*][*Jenis bencana*][*Musim*][*Jumlah tahun*][*Koordinasi dengan*],
      [Bojonegoro], [Banjir], [Hujan], [19], [Tuban],
      [Bojonegoro], [Banjir], [Peralihan], [16], [Tuban],
      [Bojonegoro], [Cuaca ekstrem], [Peralihan], [16], [Tuban],
      [Bojonegoro], [Cuaca ekstrem], [Hujan], [15], [Tuban],
      [Bojonegoro], [Cuaca ekstrem], [Kemarau], [8], [Tuban],
      [Jember], [Banjir], [Hujan], [19], [-],
      [Jember], [Cuaca ekstrem], [Hujan], [15], [-],
      [Jember], [Cuaca ekstrem], [Peralihan], [15], [-],
      [Jember], [Banjir], [Peralihan], [12], [-],
      [Jember], [Longsor], [Hujan], [10], [-],
      [Malang], [Cuaca ekstrem], [Peralihan], [19], [Pasuruan],
      [Malang], [Cuaca ekstrem], [Hujan], [17], [Pasuruan],
      [Malang], [Longsor], [Peralihan], [14], [Pasuruan],
      [Malang], [Banjir], [Hujan], [12], [Pasuruan],
      [Malang], [Longsor], [Hujan], [12], [Pasuruan],
      [Malang], [Banjir], [Peralihan], [11], [Pasuruan],
      [Pasuruan], [Banjir], [Hujan], [19], [Malang],
      [Pasuruan], [Banjir], [Peralihan], [15], [Malang],
      [Pasuruan], [Cuaca ekstrem], [Hujan], [14], [Malang],
      [Pasuruan], [Cuaca ekstrem], [Peralihan], [8], [Malang],
      [Situbondo], [Banjir], [Hujan], [17], [-],
      [Situbondo], [Cuaca ekstrem], [Hujan], [15], [-],
      [Situbondo], [Cuaca ekstrem], [Peralihan], [14], [-],
      [Situbondo], [Cuaca ekstrem], [Kemarau], [11], [-],
      [Tuban], [Banjir], [Hujan], [16], [Bojonegoro],
      [Tuban], [Cuaca ekstrem], [Hujan], [14], [Bojonegoro],
      [Tuban], [Banjir], [Peralihan], [9], [Bojonegoro],
      [Tuban], [Cuaca ekstrem], [Peralihan], [9], [Bojonegoro],
    )),
    caption: [Rekomendasi kesiapsiagaan hasil R8],
  ) <tab-rekom-lengkap>
]

#pagebreak()
#heading(level: 2, numbering: none)[A.8 Bukti Hasil Evaluasi Metrik dan Semantik pada Neo4j]

Lampiran ini memuat enam tangkapan layar eksekusi langsung kueri evaluasi (`evaluasi_metrik.cypher`) pada Neo4j Browser 5.26.0 Community Edition untuk metrik _Degree Centrality_, _Betweenness Centrality_, _Query Execution Time_, _Completeness_, _Accuracy_, serta _Provenance & Traceability_.

#let bingkai-eval(berkas) = box(
  stroke: 0.5pt + luma(160),
  radius: 2pt,
  clip: true,
  image(berkas, width: 100%),
)

#figure(
  bingkai-eval("assets/evaluasi/01_degree_centrality.png"),
  caption: [Hasil evaluasi _Degree Centrality_ pada Neo4j Browser (sepuluh kabupaten teratas)],
) <gbr-eval-degree>

#figure(
  bingkai-eval("assets/evaluasi/02_betweenness_centrality.png"),
  caption: [Hasil evaluasi _Betweenness Centrality_ pada Neo4j Browser menggunakan `allShortestPaths`],
) <gbr-eval-betweenness>

#figure(
  bingkai-eval("assets/evaluasi/03_query_execution_time.png"),
  caption: [Hasil evaluasi _Query Execution Time_ dan rencana eksekusi `PROFILE` kueri _multi-hop_ R8 (3.026 _db hits_ dalam 91 ms)],
) <gbr-eval-latency>

#figure(
  bingkai-eval("assets/evaluasi/04_completeness.png"),
  caption: [Hasil evaluasi _Completeness_ atribut inti, relasi wajib, dan taksonomi pada Neo4j Browser],
) <gbr-eval-completeness>

#figure(
  bingkai-eval("assets/evaluasi/05_accuracy.png"),
  caption: [Hasil evaluasi _Accuracy_ perbandingan 11 indikator keluaran aturan R1 sampai R8 antara Neo4j dan acuan `pandas`],
) <gbr-eval-accuracy>

#figure(
  bingkai-eval("assets/evaluasi/06_provenance_traceability.png"),
  caption: [Hasil evaluasi _Provenance & Traceability_ label `aturan` dan keterlacakan rantai R8 hingga catatan DIBI asal],
) <gbr-eval-provenance>

#pagebreak()
#heading(level: 2, numbering: none)[A.9 Tangkapan Layar Antarmuka Web]

Lampiran ini memuat tangkapan layar antarmuka web yang dibangun dengan FastAPI dan React di atas basis data graf Neo4j. Antarmuka dapat diakses pada #link("https://east-java-disaster-kbs-zeta.vercel.app/")[`https://east-java-disaster-kbs-zeta.vercel.app/`]. Antarmuka terdiri atas empat halaman, yaitu Beranda, Data historis, Dasar pengetahuan, dan Hasil inferensi. Seluruh angka pada tangkapan layar dibaca langsung dari graf.

#figure(
  bingkai-eval("assets/web/01_pembuka.png"),
  caption: [Halaman pembuka yang tampil sekali pada setiap sesi],
) <gbr-web-pembuka>

#figure(
  bingkai-eval("assets/web/02_beranda_peta.png"),
  caption: [Beranda: peta sebaran catatan kejadian per kabupaten/kota dan peringkat wilayah dengan filter bulan, tahun, dan jenis bencana],
) <gbr-web-beranda>

#figure(
  bingkai-eval("assets/web/03_laporan_wilayah.png"),
  caption: [Laporan wilayah Bojonegoro: rekomendasi kesiapsiagaan (R8), status prioritas (R7) dan rawan (R6), ringkasan angka, dampak tercatat, dan catatan per jenis bencana],
) <gbr-web-laporan>

#figure(
  bingkai-eval("assets/web/04_graf_penjelasan.png"),
  caption: [Laporan wilayah Bojonegoro (lanjutan): sebaran catatan per bulan dan per tahun, graf penjelasan, dan rantai penalaran dari rawan sampai rekomendasi],
) <gbr-web-graf>

#figure(
  bingkai-eval("assets/web/05_data_historis.png"),
  caption: [Data historis: catatan DIBI BNPB beserta cuaca mingguan Open-Meteo, dengan satu catatan dibuka rinciannya],
) <gbr-web-historis>

#figure(
  bingkai-eval("assets/web/06_fakta_f5.png"),
  caption: [Dasar pengetahuan: fakta F5 kabupaten/kota yang bertetangga],
) <gbr-web-fakta>

#figure(
  bingkai-eval("assets/web/07_rantai_aturan.png"),
  caption: [Dasar pengetahuan: rantai aturan inferensi R1 sampai R8 dengan isi aturan R7 yang dipilih],
) <gbr-web-aturan>

#figure(
  bingkai-eval("assets/web/08_hasil_r8.png"),
  caption: [Hasil inferensi: pemilihan dan eksekusi aturan, serta hasil R8 berupa jadwal siaga dan daftar rekomendasi kesiapsiagaan],
) <gbr-web-hasil>
