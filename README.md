# Dompet Rumah: cara online-kan (gratis)

1. **Supabase**: buat project di supabase.com. Buka SQL Editor, tempel seluruh `schema.sql`, klik Run (sekali saja).
2. Buka Project Settings > API. Salin Project URL dan anon/publishable key ke dua baris `URL_SB` dan `KEY` di `index.html`. Jangan pakai service_role key.
3. **GitHub**: buat repository, upload `index.html`.
4. **Vercel**: Add New > Project, pilih repository tadi, Framework Preset "Other", lalu Deploy.
5. Supabase > Authentication > URL Configuration: isi Site URL dan Redirect URLs dengan alamat Vercel.
6. **Login Google**: di Google Cloud Console buat OAuth Client (Web), isi redirect URI dengan callback URL yang tampil di Supabase > Authentication > Providers > Google, lalu tempel Client ID dan Secret di sana.

## Uji sebelum dipakai
Daftar, buat keluarga, tambah/ubah/hapus transaksi, unduh PDF dan XLSX. Lalu daftar akun lain dengan keluarga baru dan pastikan datanya tidak kelihatan.
