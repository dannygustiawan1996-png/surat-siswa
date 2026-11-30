-- Cek Status: kolom ada_pdf di requests_public supaya tombol/kotak unduh hanya muncul
-- untuk surat yang PDF-nya memang tersedia. Surat tanpa PDF (mis. tanpa nomor, transkrip,
-- surat lama) cukup diambil di TL. Kolom baru ditambah di akhir -> create or replace cukup.
create or replace view requests_public as
  select
    id,
    type,
    submitted_at,
    status,
    data->>'namaLengkap' as nama_lengkap,
    case when type = 'REKOMENDASI' then null else admin_note end as admin_note,
    data->>'namaGuru' as guru1_nama,
    coalesce(data->>'guruStatus1', status) as guru1_status,
    data->>'guruCatatan1' as guru1_catatan,
    data->>'guruCompletedAt1' as guru1_completed_at,
    data->>'namaGuru2' as guru2_nama,
    coalesce(data->>'guruStatus2', status) as guru2_status,
    data->>'guruCatatan2' as guru2_catatan,
    data->>'guruCompletedAt2' as guru2_completed_at,
    data->>'namaGuru3' as guru3_nama,
    coalesce(data->>'guruStatus3', status) as guru3_status,
    data->>'guruCatatan3' as guru3_catatan,
    data->>'guruCompletedAt3' as guru3_completed_at,
    case when type = 'IZIN_KLINIK' then data->>'namaSiswa' end as klinik_nama_siswa,
    case when type = 'IZIN_KLINIK' then data->>'namaPengaju' end as klinik_nama_pengaju,
    case when type = 'IZIN_KLINIK' then
      coalesce(nullif(concat_ws(' · ', data->>'kelas', data->>'asrama'), ''), data->>'kelasAsrama')
    end as klinik_kelas_asrama,
    case when type = 'IZIN_KLINIK' then data->>'keluhan' end as klinik_keluhan,
    case when type = 'IZIN_KLINIK' then data->>'peranPengaju' end as klinik_peran_pengaju,
    case when type = 'IZIN_KLINIK' then data->>'diagnosa' end as klinik_diagnosa,
    case when type = 'IZIN_KLINIK' then data->>'lamaIstirahat' end as klinik_lama_istirahat,
    case when type = 'IZIN_KLINIK' then data->>'jenisObat' end as klinik_jenis_obat,
    data->>'feedbackAt' as feedback_at,
    case when type <> 'IZIN_KLINIK' then data->>'completedAt' end as completed_at,
    -- true kalau PDF surat masih tersedia untuk diunduh siswa (tabel surat_pdf)
    exists (select 1 from surat_pdf sp where sp.request_id = requests.id) as ada_pdf
  from requests;
grant select on requests_public to anon;
notify pgrst, 'reload schema';
