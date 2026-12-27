-- FoodConnect users table (based on the uploaded backend/routes/auth.js and profile.js)
-- Run this in Layerbase SQL Editor while connected to foodconnect_db.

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
    CONSTRAINT users_role_check
        CHECK (UPPER(role) IN ('DONOR', 'NGO', 'VOLUNTEER', 'BENEFICIARY'))
);

-- Confirm table creation:
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_name = 'users';
