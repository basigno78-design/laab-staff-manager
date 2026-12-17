# LAAB Booking Module — Foundation

## Current intended structure

- Booking center **LAAB Brescia** combines the locations *Laab Studio Pilates Brescia 2* and *Laab Studio Pilates Mompiano*. The calendar can be shared, while each class stores its exact physical location.
- Booking center **LAAB Colombare** is independent and uses only *Laab Studio Pilates Colombare*.
- Centers start hidden (`is_visible = false`) until Barbara explicitly activates visibility.
- Each class has a fixed capacity of **4 places** at database level.
- Each center can be assigned selected instructors and one or more center-specific managers.
- Barbara remains global studio administrator. Center managers should only manage classes and reservations belonging to centers assigned to them.
- BookyWay remains the active booking platform; this module is a future alternative/internal system and is not publicly open yet.

## Database foundation already created in Supabase

- `booking_centers`: center configuration and visibility flag.
- `booking_center_locations`: locations linked to each booking center.
- `booking_classes`: class title/type, exact location, instructor, start/end, capacity, state and booking-open flag.
- `booking_reservations`: reservation records and statuses; initially admin-managed only.
- `booking_center_managers`: center-specific manager assignments.
- `booking_center_instructors`: instructor assignments per center.

All four operational tables and both assignment tables have Row Level Security enabled. The booking classes and reservations policies grant access to Barbara's admin role or an assigned center manager, scoped to the current studio and center. Center/instructor/manager assignment editing is currently reserved to Barbara's global admin role.

## Not yet implemented

- Booking module screens in the web app.
- Center visibility toggle and management of instructor/manager assignments in the UI.
- Class calendar, creation/editing and seat counter.
- Customer-facing booking portal, authentication and safe reservation/cancellation flow.
- Automated concurrency-safe capacity enforcement at reservation time, waitlist, reminders, payment/package rules and further business rules.
- Practical role-by-role testing with separate test accounts.

## Safety note

Do not expose customer booking or enable centers publicly until a transactional capacity check, customer identity/access model, cancellation rules and role-isolation tests are implemented. Use test data during development.
