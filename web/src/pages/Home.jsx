import { useEffect, useMemo, useRef, useState } from 'react'
import { F4, angka, api, kodeBps, kueri, nm } from '../api.js'
import { Cap, GrafikBatang, KotakDampak, PesanGalat, PilihBanyak, barisMasuk } from '../components.jsx'
import { BULAN, MUSIM, NAMA_BULAN, PilihBulan, PitaMusim, bulanSiaga, siagaTerdekat, teksJarak, teksRentang } from '../seasons.jsx'
import { Peta } from '../ChoroplethMap.jsx'
import { GrafWilayahLebar, LegendaGraf } from './RegionGraph.jsx'

const daftarKata = (xs) => (xs.length < 2 ? xs.join('') : `${xs.slice(0, -1).join(', ')}${xs.length > 2 ? ',' : ''} dan ${xs.at(-1)}`)
const kecil = (s) => s.charAt(0).toLowerCase() + s.slice(1)

function beriPeringkat(baris) {
  let n = 0, sebelum = null
  return baris.map((b, i) => {
    if (b.kejadian !== sebelum) { n = i + 1; sebelum = b.kejadian }
    return { ...b, peringkat: n }
  })
}

function Peringkat({ baris, pilih, onPilih, saring, setSaring, opsi, memuat }) {
  const maks = Math.max(1, ...baris.map((b) => b.kejadian))
  const daftar = useRef(null)
  useEffect(() => {
    const el = daftar.current?.querySelector('[aria-current="true"]')
    if (!el) return
    const d = daftar.current
    if (el.offsetTop < d.scrollTop || el.offsetTop + el.offsetHeight > d.scrollTop + d.clientHeight) {
      d.scrollTop = el.offsetTop - d.clientHeight / 2
    }
  }, [pilih, baris])
  const kelompok = useMemo(() => {
    const m = new Map()
    for (const j of opsi?.jenis || []) {
      const k = j.kelompok || 'Tidak digolongkan'
      if (!m.has(k)) m.set(k, [])
      m.get(k).push(j.nama)
    }
    return [...m.entries()].sort().map(([k, js]) => [k, js.sort()])
  }, [opsi])
  const tahun = opsi ? Array.from({ length: opsi.akhir - opsi.awal + 1 }, (_, i) => opsi.akhir - i) : []
  const nol = baris.filter((b) => b.kejadian === 0).length

  return (
    <section className="lembar peringkat" aria-labelledby="judul-peringkat">
      <div className="lembar-kepala">
        <h2 id="judul-peringkat">Peringkat kab/kota</h2>
        <span>menurut banyak catatan kejadian</span>
      </div>
      <div className="saring-peringkat">
        <PilihBulan awal={saring.awal} akhir={saring.akhir} onUbah={(awal, akhir) => setSaring((s) => ({ ...s, awal, akhir }))} />
        <div className="saring-baris">
          <fieldset className="rentang-tahun">
            <legend>Tahun</legend>
            <select aria-label="Dari tahun" value={saring.tahunAwal} onChange={(e) => setSaring((s) => ({ ...s, tahunAwal: e.target.value }))}>
              <option value="">{opsi ? opsi.awal : 'Awal'}</option>
              {tahun.slice().reverse().map((t) => <option key={t} value={t} disabled={saring.tahunAkhir && t > +saring.tahunAkhir}>{t}</option>)}
            </select>
            <span aria-hidden="true">sampai</span>
            <select aria-label="Sampai tahun" value={saring.tahunAkhir} onChange={(e) => setSaring((s) => ({ ...s, tahunAkhir: e.target.value }))}>
              <option value="">{opsi ? opsi.akhir : 'Akhir'}</option>
              {tahun.map((t) => <option key={t} value={t} disabled={saring.tahunAwal && t < +saring.tahunAwal}>{t}</option>)}
            </select>
          </fieldset>
          <div className="saring-jenis">
            <span id="label-jenis">Jenis bencana</span>
            <PilihBanyak kelompok={kelompok} nilai={saring.jenis} semua="Semua jenis" satuan="jenis"
              onUbah={(jenis) => setSaring((s) => ({ ...s, jenis }))} />
          </div>
        </div>
      </div>
      <ol className={`daftar-peringkat ${memuat ? 'memuat' : ''}`} ref={daftar} aria-busy={memuat} key={baris.map((b) => b.kejadian).join()}>
        {baris.map((b, i) => (
          <li key={b.nama} {...barisMasuk(i)}>
            <button aria-current={b.nama === pilih ? 'true' : undefined} onClick={() => onPilih(b.nama)}
              aria-label={`Peringkat ${b.peringkat}, ${nm(b.nama)}, ${angka(b.kejadian)} catatan${b.prioritas ? ', berprioritas tinggi' : b.rawan ? ', rawan' : ''}`}>
              <span className="dp-no">{b.peringkat}</span>
              <span className="dp-nama">
                {nm(b.nama)}
                {b.prioritas ? <Cap jenis="kritis">prioritas</Cap> : b.rawan ? <Cap jenis="siaga">rawan</Cap> : null}
              </span>
              <span className="dp-trek" aria-hidden="true"><span style={{ transform: `scaleX(${b.kejadian / maks})` }} /></span>
              <span className="dp-angka">{angka(b.kejadian)}</span>
            </button>
          </li>
        ))}
      </ol>
      <p className="catatan-kaki">
        {nol > 0 ? `${nol} wilayah tanpa catatan pada filter ini. ` : ''}
        Gulir untuk melihat ke-38 wilayah. Cap menandai wilayah rawan dan berprioritas tinggi.
      </p>
    </section>
  )
}

function Kewaspadaan({ w, perBulan, kini, onLihatHasil }) {
  const total = Math.max(1, perBulan.reduce((s, b) => s + b.nilai, 0))
  const bulanAtas = [...perBulan].map((b, i) => ({ ...b, i })).sort((a, b) => b.nilai - a.nilai).slice(0, 3).filter((b) => b.nilai > 0)
  const maksBulan = Math.max(1, ...bulanAtas.map((b) => b.nilai))
  const pola = [...w.pola].sort((a, b) => b.tahun - a.tahun)
  const jenisAtas = [...w.per_jenis].sort((a, b) => b.jumlah - a.jumlah).slice(0, 3)
  return (
    <>
      <p className="kw-status">
        {w.prioritas.length === 0
          ? <>{nm(w.nama)} tidak termasuk wilayah prioritas, jadi belum ada jadwal siaga khusus. Pola di bawah dapat menjadi acuan kewaspadaan.</>
          : <>Rekomendasi siaga belum dibuat karena aturan rekomendasi belum dijalankan. <button className="tautan-tombol" onClick={() => onLihatHasil('R8')}>Jalankan di Hasil inferensi</button></>}
      </p>
      {bulanAtas.length > 0 && (
        <div className="kw-blok">
          <h4>Bulan paling sering terjadi</h4>
          <ul className="kw-daftar">
            {bulanAtas.map((b) => (
              <li key={b.kunci}>
                <span className="kw-nama">{NAMA_BULAN[b.i]} <small>musim {MUSIM[b.i].toLowerCase()}</small></span>
                <span className="dp-trek" aria-hidden="true"><span style={{ transform: `scaleX(${b.nilai / maksBulan})` }} /></span>
                <span className="kw-angka">{angka(b.nilai)} <small>{Math.round((b.nilai / total) * 100)}%</small></span>
              </li>
            ))}
          </ul>
        </div>
      )}
      <div className="kw-blok">
        <h4>Pola berulang</h4>
        {pola.length ? (
          <ul className="rekomendasi">
            {pola.map((p) => (
              <li key={p.jenis + p.musim}>
                <p className="rek-judul">{p.jenis} pada musim {p.musim.toLowerCase()}</p>
                <p className="rek-ket">Berulang {p.tahun} dari 19 tahun data.</p>
                <PitaMusim ringkas sorot={p.musim} sekarang={kini} />
              </li>
            ))}
          </ul>
        ) : <p className="rek-ket">Tidak ada jenis bencana yang berulang cukup sering untuk disebut pola musiman.</p>}
      </div>
      {jenisAtas.length > 0 && (
        <div className="kw-blok">
          <h4>Jenis paling sering</h4>
          <p className="rek-ket">{daftarKata(jenisAtas.map((j) => `${j.jenis.toLowerCase()} (${angka(j.jumlah)} catatan)`))}.</p>
        </div>
      )}
      {pola.length > 0 && (
        <ul className="legenda-pita" aria-label="Arti warna pita bulan">
          <li><i className="contoh sorot" />Musim berpola berulang</li>
          <li><i className="contoh kini" />Bulan berjalan ({NAMA_BULAN[kini]})</li>
        </ul>
      )}
    </>
  )
}

function Rekomendasi({ w, perBulan, onLihatHasil }) {
  const kini = new Date().getMonth()
  const rek = useMemo(() => w.rekomendasi.map((r) => ({ ...r, siaga: siagaTerdekat(r.musim, kini) }))
    .sort((a, b) => a.siaga[0].dalam - b.siaga[0].dalam || b.tahun - a.tahun), [w, kini])
  if (!rek.length) return <Kewaspadaan w={w} perBulan={perBulan} kini={kini} onLihatHasil={onLihatHasil} />
  return (
    <>
      <ul className="rekomendasi">
        {rek.map((r) => (
          <li key={r.jenis + r.musim}>
            <p className="rek-judul">Siaga {r.jenis.toLowerCase()} menjelang musim {r.musim.toLowerCase()}</p>
            <p className="rek-ket">
              Berulang {r.tahun} dari 19 tahun data. Bersiap pada {daftarKata(r.siaga.map((s) => `${NAMA_BULAN[s.bulan]} (${teksJarak(s.dalam)})`))}.
              {r.koordinasi.length > 0 && <> Koordinasi dengan {r.koordinasi.map((k, i) => (
                <span key={k}>{i > 0 && (i === r.koordinasi.length - 1 ? ' dan ' : ', ')}<a className="tautan" href={`#beranda/${encodeURIComponent(k)}`}>{nm(k)}</a></span>
              ))}.</>}
            </p>
            <PitaMusim ringkas sorot={r.musim} siaga={bulanSiaga(r.musim)} sekarang={kini} />
          </li>
        ))}
      </ul>
      <ul className="legenda-pita" aria-label="Arti warna pita bulan">
        <li><i className="contoh sorot" />Musim berpola berulang</li>
        <li><i className="contoh siaga" />Bulan siaga, sebulan sebelum musim</li>
        <li><i className="contoh kini" />Bulan berjalan ({NAMA_BULAN[kini]})</li>
      </ul>
    </>
  )
}

function SitrepWilayah({ nama, saring, ringkasSaring, onPilih, onLihatHasil, onLihatData }) {
  const [w, setW] = useState(null)
  const [r, setR] = useState(null)
  const [galat, setGalat] = useState(null)
  const akar = useRef(null)

  useEffect(() => {
    let batal = false
    setGalat(null)
    const q = kueri({ bulan_awal: saring.awal + 1, bulan_akhir: saring.akhir + 1, tahun_awal: saring.tahunAwal, tahun_akhir: saring.tahunAkhir, jenis: saring.jenis })
    Promise.all([api(`/wilayah/${encodeURIComponent(nama)}${q}`), api(`/wilayah/${encodeURIComponent(nama)}/ringkas${q}`)])
      .then(([a, b]) => { if (!batal) { setW(a); setR(b) } })
      .catch((e) => { if (!batal) setGalat(e) })
    return () => { batal = true }
  }, [nama, saring])

  const perTahun = useMemo(() => {
    if (!r) return []
    const m = new Map(r.per_tahun.map((x) => [x.tahun, x.jumlah]))
    return Array.from({ length: 19 }, (_, i) => 2008 + i).map((t) => ({ kunci: t, label: `’${String(t).slice(2)}`, judulTip: String(t), nilai: m.get(t) || 0 }))
  }, [r])
  const tersaring = saring.awal !== 0 || saring.akhir !== 11 || saring.tahunAwal || saring.tahunAkhir || saring.jenis.length > 0
  const perBulan = useMemo(() => {
    if (!r) return []
    return BULAN.map((b, i) => {
      const isi = r.per_bulan.filter((x) => x.bulan === i + 1)
      return {
        kunci: b, label: b, judulTip: `${NAMA_BULAN[i]}, musim ${MUSIM[i].toLowerCase()}`, nilai: isi.reduce((s, x) => s + x.jumlah, 0),
        tip: <ul>{isi.sort((a, b) => b.jumlah - a.jumlah).map((x) => <li key={x.kelompok || '-'}>{x.kelompok || 'Tidak digolongkan'}: {angka(x.jumlah)}</li>)}</ul>,
      }
    })
  }, [r])

  if (galat) return <section className="lembar sitrep"><PesanGalat galat={galat} apa={`Data ${nm(nama)}`} /></section>
  const siap = w && r && w.nama === nama
  if (!siap) return <section className="lembar sitrep rangka" aria-busy="true"><span className="batang judul" /><span className="batang" style={{ width: '40%' }} /><div className="rangka-blok" /></section>

  return (
    <section className="lembar sitrep masuk" ref={akar} aria-labelledby="judul-wilayah">
      <header className="sitrep-kepala">
        <div className="sitrep-nama">
          <h2 id="judul-wilayah">{nm(w.nama)}</h2>
          <span className="kode">Kode BPS {kodeBps(w.kode)}</span>
        </div>
        <div className="sitrep-cap">
          {w.prioritas.map((p) => <Cap key={p.kelompok} jenis="kritis">Prioritas tinggi: {kecil(p.kelompok)}</Cap>)}
          {w.rawan.filter((x) => !w.prioritas.some((p) => p.kelompok === x.kelompok)).map((x) => <Cap key={x.kelompok} jenis="siaga">Rawan: {kecil(x.kelompok)}</Cap>)}
          {!w.rawan.length && !w.prioritas.length && <Cap>Tidak rawan dan tidak prioritas</Cap>}
        </div>
        <button className="tombol" onClick={() => onLihatData({ wilayah: w.nama })}>Lihat {angka(w.kejadian_total)} catatan kejadian</button>
      </header>

      <div className="sitrep-grid">
        <div className="sitrep-kolom">
        <section className="sitrep-bagian rek-bagian">
          <h3>{w.rekomendasi.length ? 'Rekomendasi kesiapsiagaan' : 'Kewaspadaan berdasarkan pola'}</h3>
          <Rekomendasi w={w} perBulan={perBulan} onLihatHasil={onLihatHasil} />
        </section>
        </div>
        <div className="sitrep-kolom tanpa-garis">
        {tersaring && <p className="sitrep-saring">Angka di kolom ini mengikuti filter peringkat: {ringkasSaring}.</p>}
        <dl className="sitrep-bidang">
          <div><dt>Catatan kejadian</dt><dd>{angka(w.kejadian)}</dd></div>
          {[['Berdampak besar', 'R3', w.berdampak_besar], ['Tidak lazim', 'R5', w.tidak_lazim], ['Ikut klaster', 'R2', w.klaster], ['Catatan lintas wilayah', 'R1', w.anggota_kandidat]].map(([label, kode, nilai]) => (
            <div key={kode}>
              <dt>{label}</dt>
              <dd>{nilai ? <button className="angka-tautan" onClick={() => onLihatHasil(kode, { wilayah: w.nama })} aria-label={`${angka(nilai)} ${label.toLowerCase()}, buka daftarnya untuk ${nm(w.nama)}`}>{angka(nilai)}</button> : angka(nilai)}</dd>
            </div>
          ))}
        </dl>
        <section className="sitrep-bagian">
          <h3>Dampak tercatat</h3>
          <KotakDampak dampak={r.dampak} F4={F4} />
          <p className="catatan-kaki">Jumlah dari {angka(w.kejadian)} catatan, dikelompokkan menurut jenis dampak.</p>
        </section>
        <section className="sitrep-bagian sambung">
          <h3>Catatan per jenis bencana</h3>
          <div className="gulir-x"><table className="tabel ringkas">
            <thead><tr><th>Jenis</th><th className="sembunyi-hp">Kelompok</th><th className="kanan">Catatan</th><th className="kanan">Berdampak besar</th></tr></thead>
            <tbody>
              {!w.per_jenis.length && <tr><td colSpan={4} className="kosong-sel">Tidak ada catatan pada filter ini</td></tr>}
              {w.per_jenis.map((j) => (
                <tr key={j.jenis}><td>{j.jenis}</td><td className="sembunyi-hp">{j.kelompok || 'Tidak digolongkan'}</td><td className="kanan">{angka(j.jumlah)}</td><td className="kanan">{angka(j.berdampak_besar)}</td></tr>
              ))}
            </tbody>
          </table></div>
        </section>
        </div>
      </div>

      <section className="sitrep-bagian grafik-penuh" aria-labelledby="judul-sebaran">
        <h3 id="judul-sebaran" className="sr">Sebaran waktu catatan</h3>
        <div className="grafik-dua">
          <div>
            <h3>Catatan per bulan</h3>
            <GrafikBatang judul={`Catatan kejadian ${nm(w.nama)} per bulan`} data={perBulan} />
          </div>
          <div>
            <h3>Catatan per tahun</h3>
            <GrafikBatang judul={`Catatan kejadian ${nm(w.nama)} per tahun`} data={perTahun} labelSetiap={2} />
          </div>
        </div>
        <p className="catatan-kaki">Seluruh {angka(w.kejadian_total)} catatan 2008–2026{tersaring ? ', tidak mengikuti filter peringkat' : ''}. Arahkan kursor ke batang untuk melihat angkanya.</p>
      </section>

      <section className="sitrep-bagian graf-penuh">
        <h3>Graf penjelasan</h3>
        <div className="graf-gulir"><GrafWilayahLebar w={w} /></div>
        <LegendaGraf w={w} />
      </section>

      <section className="sitrep-bagian rantai-penuh">
          <h3>Rantai penalaran</h3>
          <ol className="langkah mendatar">
            <li><span className="langkah-titik" aria-hidden="true" /><p><b>Rawan.</b>{' '}
              {w.rawan.length ? w.rawan.map((x) => `${x.kelompok} dengan ${angka(x.banyak)} catatan`).join('; ') + ', di atas kuartil ketiga seluruh kabupaten/kota.'
                : 'Banyak catatan hidrometeorologi masih di bawah kuartil ketiga seluruh kabupaten/kota.'}
              {' '}<button className="tautan-tombol" onClick={() => onLihatHasil('R6')}>Lihat semua wilayah rawan</button></p></li>
            <li><span className="langkah-titik" aria-hidden="true" /><p><b>Prioritas tinggi.</b>{' '}
              {w.prioritas.length ? w.prioritas.map((p) => `${p.kelompok} dengan ${angka(p.besar)} catatan berdampak besar`).join('; ') + ', di atas kuartil ketiga wilayah rawan lain.'
                : w.rawan.length ? 'Catatan berdampak besarnya belum melampaui kuartil ketiga wilayah rawan lain.' : 'Tidak dinilai karena wilayah tidak rawan.'}
              {' '}<button className="tautan-tombol" onClick={() => onLihatHasil('R7')}>Lihat wilayah prioritas</button></p></li>
            <li><span className="langkah-titik" aria-hidden="true" /><p><b>Pola berulang.</b>{' '}
              {w.pola.length ? [...w.pola].sort((a, b) => b.tahun - a.tahun).map((p) => `${p.jenis.toLowerCase()} pada musim ${p.musim.toLowerCase()} (${p.tahun} tahun)`).join(', ') + '.'
                : 'Tidak ada jenis bencana yang berulang di atas kuartil ketiga.'}</p></li>
            <li><span className="langkah-titik" aria-hidden="true" /><p><b>Rekomendasi.</b>{' '}
              {w.rekomendasi.length ? `${w.rekomendasi.length} rekomendasi dari gabungan status prioritas dan pola berulang, seperti di atas.` : 'Tidak terbentuk karena wilayah belum berprioritas tinggi sekaligus berpola berulang.'}</p></li>
          </ol>
      </section>

    </section>
  )
}

export default function HalamanBeranda({ wilayah, setWilayah, onLihatHasil, onLihatData }) {
  const [saring, setSaring] = useState({ awal: 0, akhir: 11, tahunAwal: '', tahunAkhir: '', jenis: [] })
  const [opsi, setOpsi] = useState(null)
  const [baris, setBaris] = useState([])
  const [memuat, setMemuat] = useState(true)
  const [galat, setGalat] = useState(null)
  const sitrep = useRef(null)

  useEffect(() => { api('/opsi').then(setOpsi).catch(() => {}) }, [])
  useEffect(() => {
    let batal = false
    setMemuat(true)
    api(`/ranking${kueri({ bulan_awal: saring.awal + 1, bulan_akhir: saring.akhir + 1, tahun_awal: saring.tahunAwal, tahun_akhir: saring.tahunAkhir, jenis: saring.jenis })}`)
      .then((d) => { if (!batal) { setBaris(beriPeringkat(d)); setGalat(null) } })
      .catch((e) => { if (!batal) setGalat(e) })
      .finally(() => { if (!batal) setMemuat(false) })
    return () => { batal = true }
  }, [saring])

  const nilai = useMemo(() => new Map(baris.map((b) => [b.nama, b.kejadian])), [baris])
  const per = useMemo(() => Object.fromEntries(baris.map((b) => [b.nama, b])), [baris])
  const total = baris.reduce((s, b) => s + b.kejadian, 0)
  const teksTahun = saring.tahunAwal && saring.tahunAkhir ? (saring.tahunAwal === saring.tahunAkhir ? saring.tahunAwal : `${saring.tahunAwal}–${saring.tahunAkhir}`)
    : saring.tahunAwal ? `sejak ${saring.tahunAwal}` : saring.tahunAkhir ? `hingga ${saring.tahunAkhir}` : 'semua tahun'
  const teksJenis = saring.jenis.length === 0 ? 'semua jenis' : saring.jenis.length <= 2 ? saring.jenis.map((j) => j.toLowerCase()).join(' dan ') : `${saring.jenis.length} jenis`
  const ringkasSaring = [teksRentang(saring.awal, saring.akhir), teksTahun, teksJenis].join(', ')

  const pilih = (nama) => {
    setWilayah(nama)
    const el = sitrep.current
    if (el && el.getBoundingClientRect().top > window.innerHeight - 80) {
      el.scrollIntoView({ behavior: window.matchMedia('(prefers-reduced-motion: reduce)').matches ? 'auto' : 'smooth', block: 'start' })
    }
  }

  return (
    <div className="beranda">
      <div className="beranda-atas masuk">
        <section className="lembar lembar-peta" aria-labelledby="judul-peta">
          <div className="lembar-kepala">
            <h2 id="judul-peta">Sebaran catatan kejadian</h2>
            <span>{ringkasSaring}{baris.length > 0 && <>, {angka(total)} catatan</>}</span>
          </div>
          <PesanGalat galat={galat} apa="Peringkat wilayah" />
          <Peta nilai={baris.length ? nilai : null} pilih={wilayah} onPilih={pilih}
            label={`Peta sebaran catatan kejadian, ${ringkasSaring}. Daftar peringkat di samping memuat angka yang sama.`}
            isiTip={(n) => {
              const b = per[n]
              if (!b) return null
              return (
                <>
                  <span>{angka(b.kejadian)} catatan, peringkat {b.peringkat}</span>
                  {b.korban_jiwa > 0 && <span className="tip-kritis">{angka(b.korban_jiwa)} korban jiwa</span>}
                  {b.prioritas ? <span className="tip-kritis">Berprioritas tinggi</span> : b.rawan ? <span className="tip-siaga">Rawan</span> : null}
                </>
              )
            }} />
          <p className="catatan-kaki peta-catatan">Arahkan kursor untuk melihat angka, klik untuk membuka laporan wilayah. Perbesar dengan tombol di kanan atas, klik ganda, atau Ctrl + gulir; seret untuk menggeser. Pulau kecil seperti Bawean dan Kepulauan Kangean tidak digambar; catatannya tetap dihitung pada kabupaten induknya.</p>
        </section>
        <Peringkat baris={baris} pilih={wilayah} onPilih={pilih} saring={saring} setSaring={setSaring} opsi={opsi} memuat={memuat} />
      </div>
      <div ref={sitrep} className="jangkar-sitrep">
        <SitrepWilayah nama={wilayah} saring={saring} ringkasSaring={ringkasSaring} onPilih={pilih} onLihatHasil={onLihatHasil} onLihatData={onLihatData} />
      </div>
    </div>
  )
}
