-- Jalankan script SQL ini di Supabase SQL Editor (https://ammxzdaphyzwinnymjyl.supabase.co)
-- untuk memastikan kolom & tabel tambahan berjalan penuh.

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 1. Penyesuaian tabel store_settings (kecepatan top bar berjalan)
ALTER TABLE public.store_settings
  ADD COLUMN IF NOT EXISTS announcement_speed integer DEFAULT 22;

-- 2. Penyesuaian tabel orders (username Instagram & nama metode pembayaran + izin hapus admin)
ALTER TABLE public.orders
  ADD COLUMN IF NOT EXISTS instagram_username text,
  ADD COLUMN IF NOT EXISTS payment_method_name text;

DROP POLICY IF EXISTS "Admin dan Owner dapat menghapus pesanan" ON public.orders;
CREATE POLICY "Admin dan Owner dapat menghapus pesanan"
  ON public.orders FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = auth.uid() AND role IN ('admin', 'owner')
    )
  );

-- 3. Tabel promo_codes untuk diskon 10%
CREATE TABLE IF NOT EXISTS public.promo_codes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text UNIQUE NOT NULL,
  discount_percent integer NOT NULL DEFAULT 10,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.promo_codes ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Semua dapat membaca kode promo aktif" ON public.promo_codes;
CREATE POLICY "Semua dapat membaca kode promo aktif"
  ON public.promo_codes FOR SELECT
  USING (true);

DROP POLICY IF EXISTS "Admin dan Owner mengelola kode promo" ON public.promo_codes;
CREATE POLICY "Admin dan Owner mengelola kode promo"
  ON public.promo_codes FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = auth.uid() AND role IN ('admin', 'owner')
    )
  );

-- 4. Pastikan role Admin 1 dan Owner 2 terdaftar di profiles
INSERT INTO public.profiles (id, email, full_name, role)
VALUES
  ('9aa9ef9f-3705-48d3-94b9-31cadddfca8d', 'admin@kpopyours.com', 'Admin E-Commerce', 'admin'),
  ('4c658e0a-1993-45ec-9295-883f45d0cb0a', 'owner@onlineshop.id', 'Owner Store', 'owner')
ON CONFLICT (id) DO UPDATE
  SET email = EXCLUDED.email, role = EXCLUDED.role;