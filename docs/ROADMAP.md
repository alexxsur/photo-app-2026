# Roadmap

Implementation checklist. Mark an item complete when its code or configuration
is present; a checked item does not mean production deployment has been tested.
The application has a public welcome page, Devise authentication, Bootstrap
styles compiled through cssbundling-rails, and Stripe Checkout for one-time
payments. `/up` remains available for health checks; the remaining roadmap
covers production readiness and product features.

## Step 1 — Home page

- [x] Create `WelcomeController#index`
- [x] Set `root "welcome#index"` (keep `/up`)
- [x] Minimal welcome view
- [x] App title in the layout (`PhotoApp`)

## Step 2 — Production ready

- [ ] Review and adjust `config/deploy.yml` (Kamal)
- [x] Configure SQLite for production with persistent storage
- [x] Keep secrets in encrypted credentials / environment variables (never commit the master key)

## Step 3 — Authentication and styling

- [x] Add Devise (without `devise-bootstrap-views`)
- [x] `User` model with the confirmable module
- [x] Devise views styled directly with Bootstrap 5
- [x] `authenticate_user!` in `ApplicationController`
- [x] Skip authentication on `WelcomeController#index`
- [x] Navbar: Sign In (signed out); email, edit profile, and Logout (signed in)
- [x] Logout with `button_to` DELETE (Turbo-compatible)
- [x] Bootstrap 5 via `cssbundling-rails` (without `twitter-bootstrap-rails`)
- [x] `bin/rails db:migrate`

## Step 4 — Sign-up email

- [x] `default_url_options` in development (`localhost:3000`)
- [ ] `default_url_options` in production (replace the `example.com` placeholder with the real domain)
- [x] Development delivery through local MailCatcher (SMTP `127.0.0.1:1025`, inbox `127.0.0.1:1080`)
- [x] Use a local development sender and allow production `MAILER_FROM` configuration
- [ ] Production SMTP from credentials
- [ ] Verify the flow: sign up → email → confirm account

## Step 5 — Landing with plans

- [x] Welcome hero (unauthenticated users)
- [x] Premium plan ($10 one-time) and Amaze plan ($20 one-time) with a sign-up button
- [x] “Welcome” message with email when signed in
- [x] Landing styles (gradient hero and plan cards)

## Step 6 — Payment at sign-up

- [x] Stripe gem and initializer (keys in credentials or environment)
- [x] `Payment` model and migration (email, Stripe Checkout session id, `user_id`)
- [x] `User has_one :payment`
- [x] Registration form selects a one-time $10/$20 plan (card data stays on Stripe Checkout)
- [x] Custom `RegistrationsController` creates the user and pending payment checkout
- [x] Devise route points at the custom registrations controller
- [x] Stripe Checkout and signed webhooks activate confirmed one-time payments
- [ ] Configure Stripe test keys and verify the full checkout/webhook flow

## Step 7 — Turbo + Stripe compatibility

- [ ] Verify hosted Checkout navigation and retry work alongside Turbo (those forms use normal browser navigation)
- [ ] Verify other forms and Logout still work with Turbo
- [x] Do not disable Turbo

## Step 8 — Image uploads

- [ ] Install Active Storage (`bin/rails active_storage:install`) and migrate
- [ ] Scaffold `Image` (`name`, `user`)
- [ ] `has_one_attached :picture` (no string filename column)
- [ ] `User has_many :images`
- [ ] Validate image content type and size &lt; 5 MB
- [ ] Display a resized variant (300×300)
- [ ] CRUD: assign `current_user`; index only that user’s images
- [ ] Images link in the navbar
- [ ] Local disk in development; S3 in production (`config/storage.yml`)

## Done

_(Optionally move completed items here.)_
