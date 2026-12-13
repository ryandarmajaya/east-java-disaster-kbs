import { useEffect, useRef, useState } from 'react'

export const BULAN = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des']
export const NAMA_BULAN = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus',
  'September', 'Oktober', 'November', 'Desember']
export const MUSIM = ['Hujan', 'Hujan', 'Hujan', 'Peralihan', 'Peralihan', 'Kemarau', 'Kemarau',
  'Kemarau', 'Kemarau', 'Peralihan', 'Peralihan', 'Hujan']

export function bulanSiaga(musim) {
  const hasil = []
  for (let i = 0; i < 12; i++) {
    const sebelum = (i + 11) % 12
    if (MUSIM[i] === musim && MUSIM[sebelum] !== musim) hasil.push(sebelum)
  }
  return hasil
}

export function siagaTerdekat(musim, kini) {
  return bulanSiaga(musim)
    .map((bulan) => ({ bulan, dalam: (bulan - kini + 12) % 12 }))
    .sort((a, b) => a.dalam - b.dalam)
}

export const teksJarak = (dalam) => (dalam === 0 ? 'bulan ini' : dalam === 1 ? 'bulan depan' : `${dalam} bulan lagi`)

export function musimBerikut(b) {
  let i = b
  while (MUSIM[i % 12] === MUSIM[b]) i++
  return { musim: MUSIM[i % 12], mulai: i % 12 }
}

export function akhirMusim(b) {
  let i = b
  while (MUSIM[(i + 1) % 12] === MUSIM[b]) i++
  return i % 12
}

export function rentangMusim(musim) {
  const awal = MUSIM.findIndex((m, i) => m === musim && MUSIM[(i + 11) % 12] !== musim)
  const runs = []
  for (let k = 0; k < 12; k++) {
    const i = (awal + k) % 12
    if (MUSIM[i] !== musim) continue
    const akhir = runs.at(-1)
    if (akhir && (akhir[1] + 1) % 12 === i) akhir[1] = i
    else runs.push([i, i])
  }
  return runs
    .sort((a, b) => a[0] - b[0])
    .map(([a, b]) => (a === b ? NAMA_BULAN[a] : `${NAMA_BULAN[a]}–${NAMA_BULAN[b]}`))
    .join(', ')
}

const kelasMusim = (m) => m.toLowerCase()

export function PitaMusim({ sorot, siaga = [], sekarang, ringkas = false }) {
  return (
    <div className={`pita ${ringkas ? 'ringkas' : ''} ${sorot ? 'ada-sorot' : ''}`} role="img"
      aria-label={sorot ? `Musim ${sorot.toLowerCase()}, siaga pada ${siaga.map((i) => NAMA_BULAN[i]).join(' dan ')}` : 'Kalender musim'}>
      {BULAN.map((b, i) => (
        <div key={b} title={[NAMA_BULAN[i], `musim ${MUSIM[i].toLowerCase()}`,
          siaga.includes(i) ? 'bulan siaga' : '', i === sekarang ? 'bulan berjalan' : ''].filter(Boolean).join(', ')}
          className={[
          'sel', kelasMusim(MUSIM[i]),
          sorot && MUSIM[i] === sorot ? 'sorot' : '',
          siaga.includes(i) ? 'siaga' : '',
          i === sekarang ? 'kini' : '',
        ].join(' ')}>
          <span>{b}</span>
        </div>
      ))}
    </div>
  )
}

export const dalamRentang = (i, a, b) => (a <= b ? i >= a && i <= b : i >= a || i <= b)
export const teksRentang = (a, b) => (a === 0 && b === 11 ? 'Semua bulan'
  : a === b ? NAMA_BULAN[a] : `${NAMA_BULAN[a]}–${NAMA_BULAN[b]}`)

export function PilihBulan({ awal, akhir, onUbah }) {
  const [tunggu, setTunggu] = useState(null)
  const seret = useRef(null)
  const lepas = () => { seret.current = null }
  useEffect(() => {
    window.addEventListener('pointerup', lepas)
    return () => window.removeEventListener('pointerup', lepas)
  }, [])
  const klik = (i) => {
    if (seret.current?.geser) return
    if (tunggu === null) { onUbah(i, i); setTunggu(i) } else { onUbah(tunggu, i); setTunggu(null) }
  }
  const penuh = awal === 0 && akhir === 11
  return (
    <div className="pilih-bulan">
      <div className="pilih-bulan-sel" role="group" aria-label="Rentang bulan">
        {BULAN.map((b, i) => (
          <button key={b} type="button"
            className={[MUSIM[i].toLowerCase(), !penuh && dalamRentang(i, awal, akhir) ? 'masuk' : '', tunggu === i ? 'tunggu' : ''].join(' ')}
            aria-pressed={!penuh && dalamRentang(i, awal, akhir)}
            aria-label={`${NAMA_BULAN[i]}, musim ${MUSIM[i].toLowerCase()}`}
            onPointerDown={(e) => { if (e.button === 0) seret.current = { mulai: i, geser: false } }}
            onPointerEnter={() => {
              const s = seret.current
              if (!s || s.mulai === i) return
              s.geser = true
              setTunggu(null)
              onUbah(Math.min(s.mulai, i), Math.max(s.mulai, i))
            }}
            onClick={() => klik(i)}>
            {b}
          </button>
        ))}
      </div>
      <div className="pilih-bulan-kaki">
        <span aria-live="polite">
          {tunggu !== null ? `Mulai ${NAMA_BULAN[tunggu]}, klik bulan akhir` : teksRentang(awal, akhir)}
        </span>
        <span className="pilih-cepat">
          <button type="button" className="tautan-tombol" aria-pressed={awal === 11 && akhir === 2} onClick={() => { setTunggu(null); onUbah(11, 2) }}>Musim hujan</button>
          <button type="button" className="tautan-tombol" aria-pressed={awal === 5 && akhir === 8} onClick={() => { setTunggu(null); onUbah(5, 8) }}>Kemarau</button>
          <button type="button" className="tautan-tombol" disabled={penuh && tunggu === null} onClick={() => { setTunggu(null); onUbah(0, 11) }}>Setahun penuh</button>
        </span>
      </div>
    </div>
  )
}
