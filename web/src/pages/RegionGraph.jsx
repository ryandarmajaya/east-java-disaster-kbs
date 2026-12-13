import { useEffect, useRef, useState } from 'react'
import { angka, nm } from '../api.js'

const kelasKelompok = (g) => `k-${g.split(' ').pop().toLowerCase()}`

export function GrafWilayah({ w, lebar = 720 }) {
  const L = Math.round(Math.min(1200, Math.max(720, lebar)))
  const kelompok = [...new Set([...w.rawan.map((r) => r.kelompok), ...w.prioritas.map((p) => p.kelompok)])]
  const jenis = [...new Set(w.pola.map((p) => p.jenis))]
  const rek = new Set(w.rekomendasi.map((r) => r.jenis))

  const ketKiri = kelompok.map((g) => {
    const pr = w.prioritas.find((p) => p.kelompok === g)
    const ra = w.rawan.find((r) => r.kelompok === g)
    return [ra && `rawan, ${angka(ra.banyak)} catatan`, pr && `prioritas, ${angka(pr.besar)} berdampak besar`].filter(Boolean)
  })
  const ketKanan = jenis.map((j) => w.pola.filter((p) => p.jenis === j).sort((a, b) => b.tahun - a.tahun)
    .map((m) => `musim ${m.musim.toLowerCase()}, ${m.tahun} tahun`))

  const BARIS_KET = 17, JARAK = 24
  const tinggiBlok = (ket) => 40 + 10 + ket.length * BARIS_KET
  const tinggiKolom = (kets) => kets.reduce((s, k) => s + tinggiBlok(k), 0) + JARAK * Math.max(0, kets.length - 1)
  const atas = 132
  const H = Math.max(48, tinggiKolom(ketKiri), tinggiKolom(ketKanan))
  const T = atas + H + 16
  const pusat = { x: L / 2, y: atas + H / 2 }
  const posisiKolom = (kets) => {
    let y = atas + (H - tinggiKolom(kets)) / 2
    return kets.map((k) => { const tengah = y + 20; y += tinggiBlok(k) + JARAK; return tengah })
  }
  const yKiri = posisiKolom(ketKiri), yKanan = posisiKolom(ketKanan)
  const tet = w.tetangga
  const tepi = 12 + Math.max(0, (L - 720) * 0.3)
  const xTet = (i) => tepi + ((L - 2 * tepi) / (tet.length + 1)) * (i + 1)
  const lebarTet = Math.min(112, (L - 2 * tepi) / (tet.length + 1) - 8)
  const KIRI = tepi, KANAN = L - tepi - 196, LK = 196
  const lebarPusat = 170
  const REL = 90
  const koor = (t) => t.prioritas && w.prioritas.length > 0
  const siku = (x1, x2, y2) => { const xm = (x1 + x2) / 2; return `M${x1},${pusat.y} H${xm} V${y2} H${x2}` }
  const yJudul = (ys) => ys[0] - 20 - 12

  const keterangan = (x, y, isi) => (
    <text x={x} y={y + 20 + 10 + 12} textAnchor="middle" className="label-sisi">
      {isi.map((t, i) => <tspan key={t} x={x} dy={i === 0 ? 0 : BARIS_KET}>{t}</tspan>)}
    </text>
  )

  return (
    <svg viewBox={`0 0 ${L} ${T}`} className="graf" role="group"
      aria-label={`Graf penjelasan ${nm(w.nama)}: ${tet.length} tetangga, ${kelompok.length} kelompok rawan, ${jenis.length} jenis berpola berulang`}>
      {tet.length > 0 && (
        <g>
          <line x1={Math.min(xTet(0), pusat.x)} y1={REL} x2={Math.max(xTet(tet.length - 1), pusat.x)} y2={REL} className="sisi tipis" />
          {tet.map((t, i) => (
            <line key={t.nama} x1={xTet(i)} y1={74} x2={xTet(i)} y2={REL} className={koor(t) ? 'sisi koordinasi' : 'sisi tipis'} />
          ))}
          {tet.filter(koor).map((t) => {
            const i = tet.indexOf(t)
            return <line key={`rel-${t.nama}`} x1={xTet(i)} y1={REL} x2={pusat.x} y2={REL} className="sisi koordinasi" />
          })}
          <line x1={pusat.x} y1={REL} x2={pusat.x} y2={pusat.y - 24} className={tet.some(koor) ? 'sisi koordinasi' : 'sisi tipis'} />
        </g>
      )}
      {kelompok.map((g, i) => {
        const pr = w.prioritas.find((p) => p.kelompok === g)
        const y = yKiri[i]
        return (
          <g key={g}>
            <path d={siku(pusat.x - lebarPusat / 2, KIRI + LK, y)} className={pr ? 'sisi tebal' : 'sisi putus'} />
            <rect x={KIRI} y={y - 20} width={LK} height={40} rx={6} className={`simpul ${kelasKelompok(g)}`} />
            <text x={KIRI + LK / 2} y={y + 5} textAnchor="middle" className="label-simpul">{g}</text>
            {keterangan(KIRI + LK / 2, y, ketKiri[i])}
          </g>
        )
      })}
      {jenis.map((j, i) => {
        const y = yKanan[i]
        return (
          <g key={j}>
            <path d={siku(pusat.x + lebarPusat / 2, KANAN, y)} className={rek.has(j) ? 'sisi tebal' : 'sisi putus'} />
            <rect x={KANAN} y={y - 20} width={LK} height={40} rx={6} className={`simpul jenis ${rek.has(j) ? 'rek' : ''}`} />
            <text x={KANAN + LK / 2} y={y + 5} textAnchor="middle" className="label-simpul">{j}</text>
            {keterangan(KANAN + LK / 2, y, ketKanan[i])}
          </g>
        )
      })}
      {tet.map((t, i) => (
        <a key={t.nama} href={`#beranda/${encodeURIComponent(t.nama)}`} className="klik" aria-label={`Telusuri ${nm(t.nama)}${t.prioritas ? ', berprioritas tinggi' : ''}`}>
          <rect x={xTet(i) - lebarTet / 2} y={32} width={lebarTet} height={42} rx={21} className={`simpul tetangga ${t.prioritas ? 'prior' : ''}`} />
          {t.nama.startsWith('Kota') ? (
            <text x={xTet(i)} y={50} textAnchor="middle" className="label-kecil">
              <tspan x={xTet(i)}>Kota</tspan><tspan x={xTet(i)} dy={14}>{t.nama.slice(4)}</tspan>
            </text>
          ) : (
            <text x={xTet(i)} y={58} textAnchor="middle" className="label-kecil">{t.nama}</text>
          )}
          <title>{nm(t.nama)}{t.prioritas ? ' (berprioritas tinggi)' : ''}</title>
        </a>
      ))}
      <text x={L / 2} y={18} textAnchor="middle" className="label-sisi">Bertetangga dengan, klik untuk menelusuri</text>
      {kelompok.length > 0 && <text x={KIRI + LK / 2} y={yJudul(yKiri)} textAnchor="middle" className="label-kolom">Kelompok bencana</text>}
      {jenis.length > 0 && <text x={KANAN + LK / 2} y={yJudul(yKanan)} textAnchor="middle" className="label-kolom">Jenis berpola berulang</text>}
      <rect x={pusat.x - lebarPusat / 2} y={pusat.y - 24} width={lebarPusat} height={48} rx={6} className="simpul pusat" />
      <text x={pusat.x} y={pusat.y + 6} textAnchor="middle" className="label-pusat">{nm(w.nama)}</text>
    </svg>
  )
}

export function LegendaGraf({ w }) {
  const kelompok = new Set([...w.rawan.map((r) => r.kelompok), ...w.prioritas.map((p) => p.kelompok)])
  const kelompokRawanSaja = [...kelompok].some((g) => !w.prioritas.some((p) => p.kelompok === g))
  const rek = new Set(w.rekomendasi.map((r) => r.jenis))
  const polaTanpaRek = w.pola.some((p) => !rek.has(p.jenis))
  const tetanggaPrior = w.tetangga.some((t) => t.prioritas)
  const koordinasi = tetanggaPrior && w.prioritas.length > 0
  const garis = (kelas) => <svg viewBox="0 0 28 10" aria-hidden="true"><line x1="1" y1="5" x2="27" y2="5" className={`sisi ${kelas}`} /></svg>
  const kotak = (kelas, rx = 3) => <svg viewBox="0 0 28 16" aria-hidden="true"><rect x="1.5" y="1.5" width="25" height="13" rx={rx} className={`simpul ${kelas}`} /></svg>
  const butir = [
    w.tetangga.length > 0 && [garis('tipis'), 'Bertetangga'],
    koordinasi && [garis('koordinasi'), 'Tetangga berprioritas, mitra koordinasi'],
    !koordinasi && tetanggaPrior && [kotak('tetangga prior', 7), 'Tetangga berprioritas tinggi'],
    (w.prioritas.length > 0 || rek.size > 0) && [garis('tebal'), 'Berprioritas tinggi, atau menjadi rekomendasi siaga'],
    (kelompokRawanSaja || polaTanpaRek) && [garis('putus'), 'Rawan saja, atau pola berulang tanpa rekomendasi'],
    [...kelompok].some((g) => g.endsWith('basah')) && [kotak('k-basah'), 'Kelompok hidrometeorologi basah'],
    [...kelompok].some((g) => g.endsWith('kering')) && [kotak('k-kering'), 'Kelompok hidrometeorologi kering'],
    rek.size > 0 && [kotak('jenis rek'), 'Jenis bencana dengan rekomendasi siaga'],
    polaTanpaRek && [kotak('jenis'), 'Jenis bencana berpola berulang'],
  ].filter(Boolean)
  return (
    <ul className="legenda-graf graf" aria-label="Arti garis dan warna pada graf">
      {butir.map(([ikon, teks]) => <li key={teks}>{ikon}{teks}</li>)}
    </ul>
  )
}

export function GrafWilayahLebar({ w }) {
  const ref = useRef(null)
  const [lebar, setLebar] = useState(720)
  useEffect(() => {
    const el = ref.current
    const ro = new ResizeObserver(([e]) => setLebar(e.contentRect.width))
    ro.observe(el)
    return () => ro.disconnect()
  }, [])
  return <div ref={ref} className="graf-ukur"><GrafWilayah w={w} lebar={lebar} /></div>
}
