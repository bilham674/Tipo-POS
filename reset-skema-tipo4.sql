-- =====================================================================
-- RESET SKEMA TIPO 4 (hanya untuk proyek Supabase yang pernah diisi skema Tipo 4)
-- PERINGATAN: skrip ini MENGHAPUS semua tabel dan data Tipo 4 di proyek ini.
-- Akun login (Authentication > Users) tidak ikut terhapus.
-- Pakai hanya bila belum ada data penting. Kalau sudah ada, buat proyek Supabase baru.
-- Setelah ini jalankan schema.sql Tipo yang baru.
-- Jika muncul "permission denied", ubah Role di sebelah tombol Run menjadi "postgres".
-- =====================================================================
do $$ begin
  if exists (select 1 from information_schema.columns where table_schema = 'public' and table_name = 'stores' and column_name = 'nama') then
    raise exception 'Dihentikan: database ini sudah memakai skema Tipo versi Indonesia (stores.nama). Skrip reset ini tidak boleh dijalankan di sini.';
  end if;
end $$;

drop table if exists
  audit, documents, shifts, expenses, returns, purchase_payments, purchases, payments, sales,
  suppliers, customers, stocktake, stock_out, stock_in, barcodes, items, invite_email, invites, members, stores
cascade;

do $$
declare f record;
begin
  for f in select p.oid::regprocedure as sig from pg_proc p join pg_namespace n on n.oid = p.pronamespace
           where n.nspname = 'public' and (p.proname like 'tipo\_%' or p.proname like '\_tipo\_%') loop
    execute format('drop function if exists %s cascade', f.sig);
  end loop;
end $$;
