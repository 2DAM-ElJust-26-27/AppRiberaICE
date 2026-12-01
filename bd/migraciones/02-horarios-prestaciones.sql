-- Migración de la base ya instalada. Ejecutar antes de reconstruir la API.
-- No se ejecuta durante una instalación nueva (está en un subdirectorio).
-- Toda la operación es atómica; no se usan IDs de una instalación concreta.
DO $$
BEGIN
    LOCK TABLE public.horari, public.prestacio IN SHARE ROW EXCLUSIVE MODE;

    -- Conservamos las asociaciones acordadas para los dos servicios sin prestador.
    IF EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = 'public' AND table_name = 'horari' AND column_name = 'servei_id') THEN
        INSERT INTO public.prestacio (servei_id, entitat_id)
        SELECT s.registre_id, e.registre_id
          FROM (VALUES ('SER04', 'ENT01'), ('SER05', 'ENT02')) AS v(servei, entitat)
          JOIN public.font_importacio f ON f.nom = 'ribera-sprint1'
          JOIN public.identitat_importacio s ON s.font_importacio_id = f.id
               AND s.tipus_registre = 'servei' AND s.codi_origen = v.servei
          JOIN public.identitat_importacio e ON e.font_importacio_id = f.id
               AND e.tipus_registre = 'entitat' AND e.codi_origen = v.entitat
        ON CONFLICT (servei_id, entitat_id) DO NOTHING;

        -- Si hay varios prestadores o ninguno, no elegimos arbitrariamente.
        IF EXISTS (SELECT 1 FROM public.horari h WHERE h.servei_id IS NOT NULL
                   AND (SELECT count(*) FROM public.prestacio p WHERE p.servei_id = h.servei_id) <> 1) THEN
            RAISE EXCEPTION 'Hay horarios sin una prestación inequívoca; revisar antes de migrar';
        END IF;

        ALTER TABLE public.horari DROP CONSTRAINT horari_servei_id_fkey;
        ALTER TABLE public.horari RENAME COLUMN servei_id TO prestacio_id;
        UPDATE public.horari h SET prestacio_id = p.id
          FROM public.prestacio p WHERE h.prestacio_id = p.servei_id;
        ALTER TABLE public.horari ADD CONSTRAINT horari_prestacio_id_fkey
            FOREIGN KEY (prestacio_id) REFERENCES public.prestacio(id) ON DELETE CASCADE;
        ALTER INDEX public.idx_horari_servei RENAME TO idx_horari_prestacio;
    ELSIF NOT EXISTS (SELECT 1 FROM information_schema.columns
                      WHERE table_schema = 'public' AND table_name = 'horari' AND column_name = 'prestacio_id') THEN
        RAISE EXCEPTION 'No se reconoce la estructura de horari';
    END IF;

    -- La procedencia se conserva en dades/. Solo borramos font si está vacía.
    IF to_regclass('public.font') IS NOT NULL THEN
        LOCK TABLE public.font IN ACCESS EXCLUSIVE MODE;
        IF EXISTS (SELECT 1 FROM public.font) THEN
            RAISE EXCEPTION 'font contiene datos; exportar y revisar antes de eliminar';
        END IF;
        ALTER TABLE public.municipi DROP COLUMN font_id;
        ALTER TABLE public.entitat DROP COLUMN font_id, DROP COLUMN adreca_font_id;
        ALTER TABLE public.centre DROP COLUMN font_id, DROP COLUMN adreca_font_id, DROP COLUMN font_punt_id;
        ALTER TABLE public.servei DROP COLUMN font_id;
        ALTER TABLE public.prestacio DROP COLUMN font_id;
        ALTER TABLE public.prestacio_centre DROP COLUMN font_id;
        ALTER TABLE public.contacte DROP COLUMN font_id;
        ALTER TABLE public.horari DROP COLUMN font_id;
        DROP TABLE public.font;
    END IF;
END;
$$;
