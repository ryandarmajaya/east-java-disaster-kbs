export const kunci = {
  ambil: () => localStorage.getItem('kunci-akses') || '',
  simpan: (v) => localStorage.setItem('kunci-akses', v),
}

export class GalatApi extends Error {
  constructor(status, detail) {
    super(typeof detail === 'string' ? detail : detail?.pesan || `Galat ${status}`)
    this.status = status
    this.detail = detail
  }
}

export const putus = (e) => e?.status === 0 || e?.status === 503 || e?.status === 502 || e?.status === 504

export async function api(jalur, { method = 'GET' } = {}) {
  let r
  try {
    r = await fetch(`/api${jalur}`, {
      method,
      headers: kunci.ambil() ? { 'X-Kunci-Akses': kunci.ambil() } : {},
    })
  } catch {
    const e = new GalatApi(0, 'Server API tidak dapat dihubungi.')
    window.dispatchEvent(new CustomEvent('koneksi-putus', { detail: e.message }))
    throw e
  }
  const isi = await r.json().catch(() => ({}))
  if (!r.ok) {
    const e = new GalatApi(r.status, isi.detail ?? (r.status >= 500 ? 'Server API sedang bermasalah.' : isi))
    if (putus(e)) window.dispatchEvent(new CustomEvent('koneksi-putus', { detail: e.message }))
    throw e
  }
  return isi
}

export const angka = (n) =>
  n === null || n === undefined ? '-' : Number(n).toLocaleString('id-ID', { maximumFractionDigits: 3 })

export function unduhCsv(namaBerkas, kolom, baris) {
  const sel = (v) => {
    const s = Array.isArray(v) ? v.join('; ') : v === null || v === undefined ? '' : String(v)
    return /[",\n;]/.test(s) ? `"${s.replace(/"/g, '""')}"` : s
  }
  const isi = [kolom.map((k) => sel(k.label)).join(','),
    ...baris.map((b) => kolom.map((k) => sel(b[k.kunci])).join(','))].join('\n')
  const a = document.createElement('a')
  a.href = URL.createObjectURL(new Blob(['\ufeff' + isi], { type: 'text/csv;charset=utf-8' }))
  a.download = namaBerkas
  a.click()
  URL.revokeObjectURL(a.href)
}

export const nm = (n) => (n ? n.replace(/^Kota(?=[A-Z])/, 'Kota ') : n)

export const kunciNama = (n) => String(n ?? '').replace(/\s+/g, '').toLowerCase()

export const kueri = (p) => {
  const u = new URLSearchParams()
  for (const [k, v] of Object.entries(p)) {
    for (const x of Array.isArray(v) ? v : [v]) if (x !== '' && x !== null && x !== undefined) u.append(k, x)
  }
  const s = u.toString()
  return s ? `?${s}` : ''
}

export const kodeBps = (k) => {
  if (!k) return '-'
  const [a, b = ''] = String(k).split('.')
  return `${a}.${b.padEnd(2, '0')}`
}

export const F4 = [
  { kelompok: 'Korban jiwa', indikator: [['meninggal', 'Meninggal'], ['hilang', 'Hilang']], kritis: true },
  { kelompok: 'Korban terdampak', indikator: [['luka', 'Luka/sakit'], ['menderita_mengungsi', 'Menderita dan mengungsi']] },
  { kelompok: 'Kerusakan rumah', indikator: [['rumah_rusak_berat', 'Rusak berat'], ['rumah_rusak_sedang', 'Rusak sedang'], ['rumah_rusak_ringan', 'Rusak ringan'], ['rumah_terendam', 'Terendam']] },
  { kelompok: 'Kerusakan fasilitas umum', indikator: [['satuan_pendidikan_rusak', 'Pendidikan'], ['rumah_ibadat_rusak', 'Rumah ibadat'], ['fasilitas_kesehatan_rusak', 'Kesehatan'], ['kantor_rusak', 'Kantor'], ['jembatan_rusak', 'Jembatan']] },
]
