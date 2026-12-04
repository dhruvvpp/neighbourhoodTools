-- TOOLX hackathon MVP: simple rental request workflow.
-- Run this once in Supabase SQL Editor after the existing listings schema is in place.
-- No real payment processing is included.

CREATE TABLE IF NOT EXISTS public.rental_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  listing_id UUID NOT NULL REFERENCES public.listings(id) ON DELETE CASCADE,
  borrower_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  owner_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  status TEXT NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'approved', 'rejected', 'cancelled')),
  requested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (borrower_id <> owner_id)
);

CREATE INDEX IF NOT EXISTS rental_requests_borrower_idx
  ON public.rental_requests(borrower_id, requested_at DESC);
CREATE INDEX IF NOT EXISTS rental_requests_owner_idx
  ON public.rental_requests(owner_id, requested_at DESC);
CREATE INDEX IF NOT EXISTS rental_requests_listing_idx
  ON public.rental_requests(listing_id);

ALTER TABLE public.rental_requests ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Borrowers can create requests" ON public.rental_requests;
CREATE POLICY "Borrowers can create requests"
ON public.rental_requests FOR INSERT TO authenticated
WITH CHECK (
  borrower_id = (SELECT auth.uid())
  AND EXISTS (
    SELECT 1 FROM public.listings l
    WHERE l.id = listing_id
      AND l.owner_id = owner_id
      AND l.status = 'active'
  )
);

DROP POLICY IF EXISTS "Participants can view requests" ON public.rental_requests;
CREATE POLICY "Participants can view requests"
ON public.rental_requests FOR SELECT TO authenticated
USING (
  borrower_id = (SELECT auth.uid())
  OR owner_id = (SELECT auth.uid())
);

DROP POLICY IF EXISTS "Owners can update request status" ON public.rental_requests;
CREATE POLICY "Owners can update request status"
ON public.rental_requests FOR UPDATE TO authenticated
USING (owner_id = (SELECT auth.uid()))
WITH CHECK (owner_id = (SELECT auth.uid()));

-- Keep the updated timestamp current.
CREATE OR REPLACE FUNCTION public.set_rental_request_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS rental_requests_updated_at ON public.rental_requests;
CREATE TRIGGER rental_requests_updated_at
BEFORE UPDATE ON public.rental_requests
FOR EACH ROW EXECUTE FUNCTION public.set_rental_request_updated_at();
