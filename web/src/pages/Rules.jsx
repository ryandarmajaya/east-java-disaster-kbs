import { useEffect, useState } from 'react'
import { api, angka } from '../api.js'
import { Angka, Cap, useGulir } from '../components.jsx'

const DY = 96
const POSISI = {
  R1: [62, 66 + DY], R2: [164, 66 + DY], R5: [266, 66 + DY],
  R4: [400, 66 + DY], R3: [502, 66 + DY], R6: [604, 66 + DY],
  R7: [553, 188 + DY], R8: [476, 306 + DY],
}
export const URUTAN = ['R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8']
export const SINGKAT = {
  R1: 'Lintas wilayah', R2: 'Klaster', R3: 'Dampak besar', R4: 'Pola berulang',
  R5: 'Tidak lazim', R6: 'Rawan', R7: 'Prioritas', R8: 'Rekomendasi',
}
const W = 94, H = 70

export const FAKTA = [
  { kode: 'Data', nama: 'Catatan DIBI', ket: '5.804 catatan kejadian 2008–2026 beserta cuaca mingguan Open-Meteo', dalam: 'catatan kejadian' },
  { kode: 'F1', nama: 'Kelompok bencana', ket: 'Penggolongan 11 jenis bencana ke dalam empat kelompok', dalam: 'F1 (kelompok bencana)' },
  { kode: 'F2', nama: 'Musim', ket: 'Pemetaan 12 bulan ke musim hujan, peralihan, dan kemarau', dalam: 'F2 (musim)' },
  { kode: 'F3', nama: 'Kondisi hujan', ket: 'Basah atau kering, dengan batas 150 mm akumulasi empat minggu', dalam: 'F3 (kondisi curah hujan)' },
  { kode: 'F4', nama: 'Indikator dampak', ket: 'Penggolongan 13 indikator dampak ke dalam empat kelompok', dalam: 'F4 (indikator dampak)' },
  { kode: 'F5', nama: 'Bertetangga', ket: '69 pasang kabupaten/kota yang batas wilayahnya bersinggungan', dalam: 'F5 (kabupaten/kota bertetangga)' },
]
export const MEMBACA = {
  R1: ['Data'], R2: ['Data', 'F5'], R3: ['Data', 'F4'], R4: ['Data', 'F1', 'F2'],
  R5: ['Data', 'F1', 'F2', 'F3'], R6: ['Data', 'F1'], R7: [], R8: ['F5'],
}
export const BATAS_TETAP = {
  R1: 'Jumlah kejadian pada catatan di antara 0 dan 1',
  R5: 'Kondisi basah atau kering memakai batas 150 mm akumulasi hujan empat minggu (F3)',
}
export const PUNYA_AMBANG = ['R2', 'R3', 'R4', 'R6', 'R7']

export const daftarKata = (xs, kata = 'dan') => (xs.length < 2 ? xs.join('')
  : xs.length === 2 ? `${xs[0]} ${kata} ${xs[1]}` : `${xs.slice(0, -1).join(', ')}, ${kata} ${xs.at(-1)}`)

function SimpulAturan({ a, pilih, sibuk, baru, tanda, setPilih }) {
  const jumlah = useGulir(a.jumlah_hasil)
  const [x, y] = POSISI[a.kode]
  const kelas = ['simpul-aturan', a.jumlah_hasil > 0 ? 'ada' : 'kosong', pilih === a.kode ? 'dipilih' : '',
    sibuk.includes(a.kode) ? 'berjalan' : '', baru ? 'baru' : '', tanda || ''].join(' ')
  return (
    <g className={kelas} transform={`translate(${x - W / 2},${y - H / 2})`}
      tabIndex={0} role="button" aria-pressed={pilih === a.kode}
      aria-label={`${a.kode} ${a.nama}, ${a.jumlah_hasil > 0 ? `${a.jumlah_hasil} ${a.satuan}` : 'belum dijalankan'}`}
      onClick={() => setPilih(a.kode)}
      onKeyDown={(e) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); setPilih(a.kode) } }}>
      <rect width={W} height={H} rx={8} />
      <text x={12} y={23} className="sa-kode">{a.kode}</text>
      <text x={12} y={41} className="sa-nama">{SINGKAT[a.kode]}</text>
      <text x={12} y={59} className="sa-jumlah">{sibuk.includes(a.kode) ? 'berjalan' : a.jumlah_hasil > 0 || jumlah > 0 ? angka(jumlah) : 'belum ada'}</text>
    </g>
  )
}

export function DiagramRantai({ aturan, pilih, setPilih, sibuk, baru, tanda }) {
  const sisi = aturan.flatMap((a) => a.prasyarat.map((p) => [p, a.kode]))
  const dibaca = MEMBACA[pilih] || []
  const LF = 121, JF = 8.25
  const fakta = FAKTA.filter((f) => f.kode !== 'Data')
  return (
    <svg viewBox={`0 0 666 ${352 + DY}`} className="rantai-svg" role="group" aria-label="Rantai aturan inferensi">
      <text x={14} y={22} className="rantai-ket">Fakta pengetahuan, dibaca bersama 5.804 catatan kejadian</text>
      {fakta.map((f, i) => {
        const x = 14 + i * (LF + JF)
        const aktif = dibaca.includes(f.kode)
        return (
          <g key={f.kode} className={`fakta ${aktif ? 'aktif' : ''}`} transform={`translate(${x},32)`}>
            <title>{`Fakta ${f.kode}: ${f.ket}`}</title>
            <rect width={LF} height={46} rx={6} />
            <text x={10} y={19} className="fk-kode">{f.kode}</text>
            <text x={10} y={36} className="fk-nama">{f.nama}</text>
          </g>
        )
      })}
      <text x={14} y={114} className="rantai-ket">Aturan yang membaca data dan fakta langsung</text>
      <line x1={14} y1={128 + DY} x2={652} y2={128 + DY} className="rantai-batas" />
      <text x={14} y={154 + DY} className="rantai-ket">Penalaran berantai</text>
      <foreignObject x={14} y={166 + DY} width={330} height={176}>
        <div className="rantai-catatan">
          <p>Aturan di bawah garis membaca hasil aturan lain yang sudah tersimpan di graf, mengikuti arah panah.</p>
          <ul>
            <li><i className="kotak-pilih" />Aturan yang dipilih</li>
            <li><i className="kotak-ada" />Sudah dijalankan, angka adalah banyak hasil</li>
            <li><i className="kotak-kosong" />Belum dijalankan</li>
            <li><i className="kotak-fakta" />Fakta yang dibaca aturan yang dipilih</li>
          </ul>
        </div>
      </foreignObject>
      <defs>
        <marker id="panah" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">
          <path d="M0,0 L10,5 L0,10 z" className="rantai-panah" />
        </marker>
      </defs>
      {sisi.map(([d, k]) => {
        const [x1, y1] = POSISI[d], [x2, y2] = POSISI[k]
        const aktif = pilih === k || pilih === d
        return (
          <path key={d + k} d={`M${x1},${y1 + H / 2} C${x1},${(y1 + y2) / 2 + 10} ${x2},${(y1 + y2) / 2 - 10} ${x2},${y2 - H / 2 - 6}`}
            className={`rantai-sisi ${aktif ? 'aktif' : ''}`} markerEnd="url(#panah)" />
        )
      })}
      {aturan.map((a) => (
        <SimpulAturan key={a.kode} a={a} pilih={pilih} sibuk={sibuk} baru={baru.includes(a.kode)} tanda={tanda[a.kode]} setPilih={setPilih} />
      ))}
    </svg>
  )
}

const ingatAmbang = new Map()
export function useAmbang(kode, versi = 0) {
  const [am, setAm] = useState(null)
  useEffect(() => {
    if (!PUNYA_AMBANG.includes(kode)) { setAm(null); return }
    const k = `${kode}:${versi}`
    if (ingatAmbang.has(k)) { setAm(ingatAmbang.get(k)); return }
    let batal = false
    setAm('muat')
    api(`/ambang/${kode}`)
      .then((d) => { ingatAmbang.set(k, d); if (!batal) setAm(d) })
      .catch(() => { if (!batal) setAm('galat') })
    return () => { batal = true }
  }, [kode, versi])
  return am
}

export function KotakAmbang({ kode, am }) {
  if (!PUNYA_AMBANG.includes(kode) && !BATAS_TETAP[kode]) return null
  return (
    <div className="ambang-q3">
      <span className="ambang-judul">{BATAS_TETAP[kode] ? 'Batas tetap' : 'Ambang kuartil ketiga saat ini'}</span>
      {BATAS_TETAP[kode] ? <span>{BATAS_TETAP[kode]}</span>
        : am === 'muat' || !am ? <span className="kecil">Menghitung dari graf…</span>
          : am === 'galat' ? <span className="kecil">Ambang belum dapat dihitung.</span>
            : am.map((x) => <span key={x.nama}>{x.nama}: <b>{x.nilai == null ? 'belum ada data' : angka(x.nilai)}</b></span>)}
    </div>
  )
}

export function DetailAturan({ a, aturan, onPilih, onLihatHasil, tanpaKepala = false }) {
  const am = useAmbang(a.kode)
  const [kueri, setKueri] = useState(false)
  const dipakai = aturan.filter((x) => x.prasyarat.includes(a.kode)).map((x) => x.kode)
  const fakta = (MEMBACA[a.kode] || []).map((k) => FAKTA.find((f) => f.kode === k).dalam)
  const taut = (kodes) => kodes.map((p, i) => (
    <span key={p}>{i > 0 && (i === kodes.length - 1 ? ' dan ' : ', ')}<button className="kode-tautan" onClick={() => onPilih(p)}>{p}</button></span>
  ))
  useEffect(() => { setKueri(false) }, [a.kode])
  return (
    <>
      {!tanpaKepala && (
        <div className="detail-kepala">
          <span className="kode-aturan besar">{a.kode}</span>
          <h3>{a.nama}</h3>
        </div>
      )}
      <p className="detail-status">
        {a.jumlah_hasil > 0
          ? <><Cap>Tersimpan</Cap> <b><Angka nilai={a.jumlah_hasil} /></b> {a.satuan} di graf</>
          : <><Cap jenis="kosong">Belum dijalankan</Cap> Hasilnya akan disimpan ke graf bersama kode aturannya.</>}
      </p>
      <dl className="jika-maka">
        <dt>Jika</dt><dd>{a.jika}</dd>
        <dt>Maka</dt><dd>{a.maka}</dd>
      </dl>
      <KotakAmbang kode={a.kode} am={am} />
      <p className="detail-rantai">
        {fakta.length > 0 && <>Membaca {daftarKata(fakta)}.</>}
        {fakta.length > 0 && a.prasyarat.length > 0 && ' '}
        {a.prasyarat.length > 0 && <>Memakai hasil {taut(a.prasyarat)}.</>}
        {dipakai.length > 0 && <> Hasilnya dipakai {taut(dipakai)}.</>}
      </p>
      <div className="tombol-baris">
        <button className="utama" onClick={() => onLihatHasil(a.kode)}>{a.jumlah_hasil > 0 ? `Buka hasil ${a.kode}` : `Jalankan ${a.kode} di Hasil inferensi`}</button>
        <button className="sakelar" aria-expanded={kueri} onClick={() => setKueri((k) => !k)}>
          {kueri ? 'Sembunyikan kueri Cypher' : 'Tampilkan kueri Cypher'}
        </button>
      </div>
      {kueri && <pre className="kueri">{a.kueri}</pre>}
    </>
  )
}
