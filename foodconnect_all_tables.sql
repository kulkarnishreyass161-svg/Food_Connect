-- FoodConnect PostgreSQL schema (tables used by the backend routes)
-- Run in the NEW Layerbase database SQL editor.
-- This creates tables only; it does not recover records from the expired Render DB.

BEGIN;

CREATE TABLE IF NOT EXISTS public.users (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    phone VARCHAR(20) NOT NULL,
    role VARCHAR(30) NOT NULL,
    location TEXT NOT NULL,
    password_hash TEXT NOT NULL,
    terms_accepted BOOLEAN NOT NULL DEFAULT FALSE,
    email_verified BOOLEAN NOT NULL DEFAULT FALSE,
    email_verification_token_hash TEXT,
    email_verification_expires_at TIMESTAMPTZ,
    address TEXT,
    city VARCHAR(120),
    state VARCHAR(120),
    pincode VARCHAR(20),
    bio VARCHAR(500),
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    email_notifications BOOLEAN NOT NULL DEFAULT TRUE,
    sms_notifications BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT users_role_check CHECK (UPPER(role) IN ('DONOR','NGO','VOLUNTEER','BENEFICIARY'))
);

CREATE TABLE IF NOT EXISTS public.donations (
    id BIGSERIAL PRIMARY KEY,
    donor_id BIGINT NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    food_name VARCHAR(200) NOT NULL,
    category VARCHAR(100) NOT NULL,
    quantity NUMERIC(12,2) NOT NULL CHECK (quantity > 0),
    unit VARCHAR(80) NOT NULL,
    details TEXT,
    prepared_at TIMESTAMPTZ NOT NULL,
    expires_at TIMESTAMPTZ NOT NULL,
    pickup_location TEXT NOT NULL,
    pickup_latitude DOUBLE PRECISION,
    pickup_longitude DOUBLE PRECISION,
    photos TEXT[] NOT NULL DEFAULT ARRAY[]::TEXT[],
    status VARCHAR(40) NOT NULL DEFAULT 'Available',
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS public.donation_requests (
    id BIGSERIAL PRIMARY KEY,
    donation_id BIGINT NOT NULL REFERENCES public.donations(id) ON DELETE CASCADE,
    requester_id BIGINT NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    status VARCHAR(40) NOT NULL DEFAULT 'Requested',
    requested_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT donation_requests_donation_requester_unique UNIQUE (donation_id, requester_id)
);

CREATE TABLE IF NOT EXISTS public.deliveries (
    id BIGSERIAL PRIMARY KEY,
    donation_id BIGINT NOT NULL REFERENCES public.donations(id) ON DELETE CASCADE,
    request_id BIGINT NOT NULL UNIQUE REFERENCES public.donation_requests(id) ON DELETE CASCADE,
    volunteer_id BIGINT REFERENCES public.users(id) ON DELETE SET NULL,
    pickup_location TEXT NOT NULL,
    drop_location TEXT NOT NULL,
    delivery_status VARCHAR(40) NOT NULL DEFAULT 'Available',
    distance_km NUMERIC(10,2),
    accepted_at TIMESTAMPTZ,
    pickup_started_at TIMESTAMPTZ,
    in_transit_at TIMESTAMPTZ,
    delivered_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS public.notifications (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    title VARCHAR(250) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(80) NOT NULL,
    related_id BIGINT,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS public.qr_scan_history (
    id BIGSERIAL PRIMARY KEY,
    delivery_id BIGINT NOT NULL REFERENCES public.deliveries(id) ON DELETE CASCADE,
    donation_id BIGINT NOT NULL REFERENCES public.donations(id) ON DELETE CASCADE,
    scanned_by BIGINT NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    scan_type VARCHAR(30) NOT NULL,
    scan_status VARCHAR(30) NOT NULL,
    scanned_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_donations_donor_id ON public.donations(donor_id);
CREATE INDEX IF NOT EXISTS idx_donations_status_expires ON public.donations(status, expires_at);
CREATE INDEX IF NOT EXISTS idx_donation_requests_requester_id ON public.donation_requests(requester_id);
CREATE INDEX IF NOT EXISTS idx_donation_requests_status ON public.donation_requests(status);
CREATE INDEX IF NOT EXISTS idx_deliveries_volunteer_status ON public.deliveries(volunteer_id, delivery_status);
CREATE INDEX IF NOT EXISTS idx_deliveries_status ON public.deliveries(delivery_status);
CREATE INDEX IF NOT EXISTS idx_notifications_user_created ON public.notifications(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_qr_scan_history_delivery ON public.qr_scan_history(delivery_id);

COMMIT;

-- Verify the tables were created:
SELECT table_name FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_name IN ('users','donations','donation_requests','deliveries','notifications','qr_scan_history')
ORDER BY table_name;
