-- UNIQUEMENT dans le projet Supabase existant de Saint-Nicolas.
-- ATTENTION : suppression définitive des anciennes commandes. Exporter le CSV et
-- rapprocher les paiements Mollie / virements avant d'exécuter.
-- Exécuter d'abord : UPDATE public.event_settings SET booking_open=false WHERE id=1;
-- Ce script est volontairement non réexécutable après la bascule.
BEGIN;
LOCK TABLE public.event_settings, public.menus, public.bookings IN ACCESS EXCLUSIVE MODE;
DO $$
BEGIN
 IF NOT EXISTS (SELECT 1 FROM public.event_settings WHERE id=1 AND title ILIKE '%Saint-Nicolas%' AND NOT booking_open) THEN
   RAISE EXCEPTION 'Arrêt : fermer les réservations Saint-Nicolas avant migration. Ne pas relancer après la bascule.';
 END IF;
END $$;
DELETE FROM public.bookings;
DELETE FROM public.menus;
INSERT INTO public.menus(name,category,price_cents,sort_order,active) VALUES
 ('Planche duo','enfant',1000,1,true),
 ('Planche à partager','adulte',1800,2,true);
-- Catégories techniques conservées pour compatibilité avec les Edge Functions.
-- Date limite non fournie : à définir via administration avant ouverture.
UPDATE public.event_settings SET title='La planche apéro 2027',event_details='',booking_open=false,booking_deadline=NULL WHERE id=1;
COMMIT;
SELECT name,category,price_cents,active FROM public.menus ORDER BY sort_order;
SELECT count(*) AS reservations FROM public.bookings;
