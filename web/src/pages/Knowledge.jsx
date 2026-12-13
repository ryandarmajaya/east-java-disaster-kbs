import { useEffect, useMemo, useRef, useState } from 'react'
import { F4, angka, api, nm } from '../api.js'
import { PesanGalat, RangkaTabel } from '../components.jsx'
import { BULAN, MUSIM, NAMA_BULAN, rentangMusim } from '../seasons.jsx'
import { Peta } from '../ChoroplethMap.jsx'
import { DetailAturan, DiagramRantai } from './Rules.jsx'

const DAFTAR_FAKTA = [
  { kode: 'F1', judul: 'Kelompok bencana' },
  { kode: 'F2', judul: 'Musim' },
  { kode: 'F3', judul: 'Kondisi curah hujan' },
  { kode: 'F4', judul: 'Indikator dampak' },
  { kode: 'F5', judul: 'Kabupaten/kota bertetangga' },
]

function FaktaF1({ f }) {
  const grup = useMemo(() => {
    const m = new Map()
    f.f1.forEach((x) => { const k = x.kelompok || 'Tidak digolongkan'; if (!m.has(k)) m.set(k, []); m.get(k).push(x) })
    return [...m.entries()]
  }, [f])
  return (
    <>
      <p className="pengantar">Setiap jenis bencana pada data digolongkan ke satu kelompok. Kelompok hidrometeorologi basah dan kering dipakai R4, R5, dan R6. Jenis Lainnya sengaja tidak digolongkan.</p>
      <table className="tabel">
        <thead><tr><th>Kelompok</th><th>Jenis bencana</th><th className="kanan">Catatan kejadian</th></tr></thead>
        <tbody>
          {grup.map(([k, isi]) => isi.map((x, i) => (
            <tr key={x.jenis} className={i === 0 ? 'awal-grup' : ''}>
              {i === 0 && <th scope="rowgroup" rowSpan={isi.length} className="sel-grup">{k}</th>}
              <td>{x.jenis}</td><td className="kanan">{angka(x.catatan)}</td>
            </tr>
          )))}
        </tbody>
      </table>
    </>
  )
}

function FaktaF2({ f }) {
  const per = Object.fromEntries(f.f2.map((x) => [x.musim, x.catatan]))
  return (
    <>
      <p className="pengantar">Dua belas bulan dipetakan ke tiga musim, sama untuk 38 kabupaten/kota. Bulan siaga pada R8 adalah bulan tepat sebelum musim dimulai.</p>
      <div className="kalender-musim" role="table" aria-label="Pemetaan bulan ke musim">
        {BULAN.map((b, i) => (
          <div key={b} role="row" className={`km-sel ${MUSIM[i].toLowerCase()}`}>
            <span role="cell">{NAMA_BULAN[i]}</span>
            <b role="cell">{MUSIM[i]}</b>
          </div>
        ))}
      </div>
      <table className="tabel">
        <thead><tr><th>Musim</th><th>Bulan</th><th className="kanan">Catatan kejadian</th></tr></thead>
        <tbody>
          {['Hujan', 'Peralihan', 'Kemarau'].map((m) => (
            <tr key={m}><td>Musim {m.toLowerCase()}</td><td>{rentangMusim(m)}</td><td className="kanan">{angka(per[m])}</td></tr>
          ))}
        </tbody>
      </table>
    </>
  )
}

function FaktaF3({ f }) {
  return (
    <>
      <p className="pengantar">Kondisi curah hujan setiap kejadian ditentukan dari akumulasi hujan empat minggu sebelum minggu kejadian. Dipakai R5 untuk menemukan kejadian tidak lazim.</p>
      <table className="tabel">
        <thead><tr><th>Kondisi</th><th>Akumulasi curah hujan 4 minggu</th><th className="kanan">Catatan kejadian</th></tr></thead>
        <tbody>
          {[...f.f3].sort((a, b) => (a.kondisi === 'Basah' ? -1 : b.kondisi === 'Basah' ? 1 : 0)).map((x) => (
            <tr key={x.kondisi}><td>{x.kondisi}</td><td>{x.kondisi === 'Basah' ? `${angka(x.batas_mm)} mm atau lebih` : `Kurang dari ${angka(x.batas_mm)} mm`}</td><td className="kanan">{angka(x.catatan)}</td></tr>
          ))}
        </tbody>
      </table>
    </>
  )
}

function FaktaF4() {
  return (
    <>
      <p className="pengantar">Tiga belas kolom indikator dampak pada data digolongkan ke empat kelompok, mengacu pada standar data BNPB. Penggolongan yang sama menyusun kotak dampak pada laporan wilayah dan rincian data historis. R3 memakai korban jiwa dan rumah rusak berat.</p>
      <table className="tabel">
        <thead><tr><th>Kelompok</th><th>Indikator dampak pada data</th></tr></thead>
        <tbody>
          {F4.map((g) => <tr key={g.kelompok}><td>{g.kelompok}</td><td>{g.indikator.map(([, l]) => l).join(', ')}</td></tr>)}
        </tbody>
      </table>
    </>
  )
}

function FaktaF5({ f, onBukaWilayah }) {
  const [pilih, setPilih] = useState(null)
  const pasangan = useMemo(() => f.f5.map((x) => [x.dari, x.ke]), [f])
  const sorot = useMemo(() => {
    if (!pilih) return null
    return new Set([pilih, ...pasangan.filter(([a, b]) => a === pilih || b === pilih).flat()])
  }, [pilih, pasangan])
  const tetangga = sorot ? [...sorot].filter((n) => n !== pilih).sort((a, b) => nm(a).localeCompare(nm(b))) : []
  return (
    <>
      <p className="pengantar">{angka(pasangan.length)} pasang kabupaten/kota yang batas wilayahnya bersinggungan, disimpan dua arah. Dipakai R2 untuk klaster wilayah terdampak dan R8 untuk saran koordinasi. Klik wilayah pada peta untuk menyorot tetangganya.</p>
      <div className="f5-grid">
        <Peta garis={pasangan} sorot={sorot} pilih={pilih} onPilih={(n) => setPilih(n === pilih ? null : n)}
          label={`Peta ${pasangan.length} pasangan kabupaten/kota bertetangga`}
          isiTip={(n) => <span>{pasangan.filter(([a, b]) => a === n || b === n).length} tetangga</span>} />
        <div className="f5-daftar">
          {pilih ? (
            <>
              <h4>{nm(pilih)} bertetangga dengan {tetangga.length} wilayah</h4>
              <ul className="tetangga">{tetangga.map((t) => <li key={t}><button onClick={() => setPilih(t)}>{nm(t)}</button></li>)}</ul>
              <div className="tombol-baris">
                <button onClick={() => onBukaWilayah(pilih)}>Buka laporan {nm(pilih)}</button>
                <button className="tautan-tombol" onClick={() => setPilih(null)}>Tampilkan semua pasangan</button>
              </div>
            </>
          ) : (
            <ol className="daftar-pasangan">
              {pasangan.map(([a, b]) => <li key={a + b}>{nm(a)} <span aria-label="dan">–</span> {nm(b)}</li>)}
            </ol>
          )}
        </div>
      </div>
    </>
  )
}

const FAKTA_SINGKAT = { F1: 'Kelompok', F2: 'Musim', F3: 'Curah hujan', F4: 'Dampak', F5: 'Tetangga' }

function TabPengetahuan({ pilih, onPilih }) {
  const ref = useRef({})
  const semua = [...DAFTAR_FAKTA.map((x) => x.kode), 'aturan']
  const geser = (e) => {
    const i = semua.indexOf(pilih)
    const ke = { ArrowRight: i + 1, ArrowLeft: i - 1, Home: 0, End: semua.length - 1 }[e.key]
    if (ke === undefined) return
    e.preventDefault()
    const k = semua[(ke + semua.length) % semua.length]
    onPilih(k)
    ref.current[k]?.focus()
  }
  const tombol = (k, nama) => (
    <button key={k} ref={(el) => { ref.current[k] = el }} role="tab" id={`tab-${k}`} aria-selected={k === pilih}
      aria-controls="panel-pengetahuan" tabIndex={k === pilih ? 0 : -1} onClick={() => onPilih(k)}>
      <b>{k === 'aturan' ? 'R1–R8' : k}</b><span className="ta-nama">{nama}</span>
    </button>
  )
  return (
    <div className="tab-pengetahuan" role="tablist" aria-label="Fakta dan aturan" onKeyDown={geser}>
      <div className="tab-aturan tp-fakta">
        <span className="tab-aturan-label" aria-hidden="true">Fakta</span>
        {DAFTAR_FAKTA.map((x) => tombol(x.kode, FAKTA_SINGKAT[x.kode]))}
      </div>
      <div className="tab-aturan tp-aturan">
        <span className="tab-aturan-label" aria-hidden="true">Aturan</span>
        {tombol('aturan', 'Rantai aturan inferensi')}
      </div>
    </div>
  )
}

function IsiFakta({ fakta, onBukaWilayah }) {
  const [f, setF] = useState(null)
  const [galat, setGalat] = useState(null)
  useEffect(() => { api('/fakta').then(setF).catch(setGalat) }, [])
  return (
    <>
      <PesanGalat galat={galat} apa="Fakta pengetahuan" />
      {!f && !galat && fakta !== 'F4' && <RangkaTabel kolom={3} baris={6} />}
      {f && fakta === 'F1' && <FaktaF1 f={f} />}
      {f && fakta === 'F2' && <FaktaF2 f={f} />}
      {f && fakta === 'F3' && <FaktaF3 f={f} />}
      {fakta === 'F4' && <FaktaF4 />}
      {f && fakta === 'F5' && <FaktaF5 f={f} onBukaWilayah={onBukaWilayah} />}
    </>
  )
}

function IsiAturan({ a, aturan, galat, onPilih, onLihatHasil }) {
  if (galat) return <PesanGalat galat={galat} apa="Daftar aturan" />
  if (!a) return <RangkaTabel kolom={2} baris={5} />
  return (
    <div className="aturan-isi">
      <figure className="aturan-rantai">
        <figcaption>Klik aturan pada graf untuk membaca isinya</figcaption>
        <div className="rantai-gulir">
          <DiagramRantai aturan={aturan} pilih={a.kode} setPilih={onPilih} sibuk={[]} baru={[]} tanda={{}} />
        </div>
      </figure>
      <div className="aturan-detail panel-masuk" key={a.kode} aria-live="polite">
        <DetailAturan a={a} aturan={aturan} onPilih={onPilih} onLihatHasil={onLihatHasil} />
      </div>
    </div>
  )
}

export default function HalamanPengetahuan({ bagian, setBagian, fakta, setFakta, aturan: kodeAturan, setAturan, onLihatHasil, onBukaWilayah }) {
  const [aturan, setDaftarAturan] = useState([])
  const [galatAturan, setGalatAturan] = useState(null)
  useEffect(() => { api('/aturan').then(setDaftarAturan).catch(setGalatAturan) }, [])
  const pilih = bagian === 'aturan' ? 'aturan' : fakta
  const pilihKode = (k) => {
    if (k === 'aturan') setBagian('aturan')
    else if (k.startsWith('F')) { setBagian('fakta'); setFakta(k) }
    else { setBagian('aturan'); setAturan(k) }
  }
  const a = aturan.find((x) => x.kode === kodeAturan)
  const judul = bagian === 'aturan' ? 'Rantai aturan inferensi' : DAFTAR_FAKTA.find((x) => x.kode === fakta).judul
  return (
    <div className="pengetahuan masuk">
      <header className="halaman-kepala">
        <h2>Dasar pengetahuan</h2>
        <p>Fakta F1–F5 dan aturan R1–R8 yang tersimpan di graf Neo4j, sama dengan laporan. Aturan menalar dari fakta dan catatan kejadian sampai rekomendasi kesiapsiagaan.</p>
      </header>
      <TabPengetahuan pilih={pilih} onPilih={pilihKode} />
      <section className="lembar panel-masuk panel-pengetahuan" key={pilih} id="panel-pengetahuan" role="tabpanel" aria-labelledby={`tab-${pilih}`}>
        <div className="lembar-kepala">
          <h3><span className="kode-aturan">{pilih === 'aturan' ? 'R1–R8' : pilih}</span>{judul}</h3>
        </div>
        <div className="lembar-isi">
          {bagian === 'aturan'
            ? <IsiAturan a={a} aturan={aturan} galat={galatAturan} onPilih={(k) => pilihKode(k)} onLihatHasil={onLihatHasil} />
            : <IsiFakta fakta={fakta} onBukaWilayah={onBukaWilayah} />}
        </div>
      </section>
    </div>
  )
}
