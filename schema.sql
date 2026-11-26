BEGIN;

CREATE TABLE public.catatan (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id uuid NOT NULL DEFAULT auth.uid()
    REFERENCES auth.users(id) ON DELETE CASCADE,
  judul text NOT NULL
    CHECK (char_length(btrim(judul)) BETWEEN 1 AND 100),
  isi text NOT NULL
    CHECK (char_length(btrim(isi)) BETWEEN 1 AND 2000),
  tanggal date NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX catatan_user_id_idx ON public.catatan (user_id);
ALTER TABLE public.catatan ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.catatan FROM public, anon, authenticated;
GRANT SELECT, DELETE ON public.catatan TO authenticated;
GRANT INSERT (judul, isi, tanggal), UPDATE (judul, isi)
  ON public.catatan TO authenticated;

CREATE POLICY catatan_baca ON public.catatan
  FOR SELECT TO authenticated
  USING ((SELECT auth.uid()) = user_id);
CREATE POLICY catatan_tambah ON public.catatan
  FOR INSERT TO authenticated
  WITH CHECK ((SELECT auth.uid()) = user_id);
CREATE POLICY catatan_ubah ON public.catatan
  FOR UPDATE TO authenticated
  USING ((SELECT auth.uid()) = user_id)
  WITH CHECK ((SELECT auth.uid()) = user_id);
CREATE POLICY catatan_hapus ON public.catatan
  FOR DELETE TO authenticated
  USING ((SELECT auth.uid()) = user_id);

COMMIT;
