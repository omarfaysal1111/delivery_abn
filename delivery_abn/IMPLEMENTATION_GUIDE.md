# Delivery Management System - Implementation Guide

## Overview
This Flutter app supports 5 user roles with role-based navigation and screens.

## Completed Foundation

### ✅ Core Infrastructure
- User role enum (`UserRole`) with 5 roles
- User entity updated with role field
- UserModel updated to parse role from API
- Auto-login check with `CheckAuthEvent`
- Splash screen with auto-login
- Common widgets: StatusBadge, EmptyState, ErrorRetry

### ✅ Authentication Flow
- Login screen
- Splash screen with auto-login check
- AuthBloc with CheckAuthEvent
- Token-based authentication

## Next Steps - Role-Based Screens

### 1. Delivery Worker (Partially Complete)
**Current:** Orders list and order details exist
**Needs:** Minor enhancements

### 2. Admin Manager Screens Needed
Create these screens in `lib/presentation/pages/admin_manager/`:
- `dashboard_page.dart` - Statistics overview
- `maintenance_requests_page.dart` - List with filters (status, region, workshop, unassigned)
- `maintenance_request_detail_page.dart` - Details with assign to city
- `delivery_orders_page.dart` - Delivery orders list
- `users_page.dart` - Users management
- `cities_workshops_page.dart` - Cities & workshops list

### 3. General Distributor Screens Needed
Create in `lib/presentation/pages/general_distributor/`:
- `dashboard_page.dart`
- `maintenance_requests_page.dart`
- `unassigned_requests_page.dart`
- `maintenance_request_detail_page.dart` - With assign to city
- `done_requests_page.dart` - Create delivery from done requests
- `regional_managers_page.dart` - Performance stats

### 4. Regional Manager Screens Needed
Create in `lib/presentation/pages/regional_manager/`:
- `dashboard_page.dart`
- `maintenance_requests_page.dart` - Their region only
- `assigned_requests_page.dart`
- `maintenance_request_detail_page.dart` - Assign to workshop
- `done_requests_page.dart` - Create delivery
- `delivery_orders_page.dart` - Assign to worker
- `workshops_page.dart`
- `delivery_workers_page.dart`
- `worker_tracking_page.dart` - Map with worker locations

### 5. Workshop Manager Screens Needed
Create in `lib/presentation/pages/workshop_manager/`:
- `dashboard_page.dart`
- `maintenance_requests_page.dart` - Their workshop only
- `maintenance_request_detail_page.dart` - Status update, comments, mark as done

## API Integration Points

### Admin Manager APIs
- `GET /api/admin-manager/dashboard`
- `GET /api/admin-manager/maintenance-requests` (with query params)
- `GET /api/admin-manager/maintenance-requests/{id}`
- `POST /api/admin-manager/maintenance-requests/{id}/assign-city`
- `GET /api/admin-manager/delivery-orders`
- `GET /api/admin-manager/users`
- `GET /api/admin-manager/cities`
- `GET /api/admin-manager/workshops`

### General Distributor APIs
- `GET /api/general-distributor/dashboard`
- `GET /api/general-distributor/maintenance-requests`
- `GET /api/general-distributor/maintenance-requests/unassigned`
- `GET /api/general-distributor/maintenance-requests/{id}`
- `POST /api/general-distributor/maintenance-requests/{id}/assign-city`
- `GET /api/general-distributor/maintenance-requests/done`
- `POST /api/general-distributor/maintenance-requests/{id}/create-delivery`
- `GET /api/general-distributor/regional-managers`
- `GET /api/general-distributor/cities`

### Regional Manager APIs
- `GET /api/regional-manager/dashboard`
- `GET /api/regional-manager/maintenance-requests`
- `GET /api/regional-manager/maintenance-requests/assigned`
- `GET /api/regional-manager/maintenance-requests/done`
- `GET /api/regional-manager/maintenance-requests/{id}`
- `POST /api/regional-manager/maintenance-requests/{id}/assign-workshop`
- `POST /api/regional-manager/maintenance-requests/{id}/create-delivery`
- `GET /api/regional-manager/delivery-orders`
- `POST /api/regional-manager/delivery-orders/{id}/assign-worker`
- `GET /api/regional-manager/workshops`
- `GET /api/regional-manager/delivery-workers`
- `GET /api/regional-manager/workers` - Tracking
- `GET /api/regional-manager/workers/{workerId}/location`
- `GET /api/regional-manager/workers/{workerId}/assignments`

### Workshop Manager APIs
- `GET /api/workshop-manager/dashboard`
- `GET /api/workshop-manager/maintenance-requests`
- `GET /api/workshop-manager/maintenance-requests/{id}`
- `PUT /api/workshop-manager/maintenance-requests/{id}/status`
- `POST /api/workshop-manager/maintenance-requests/{id}/done`
- `GET /api/workshop-manager/maintenance-requests/{id}/comments`
- `POST /api/workshop-manager/maintenance-requests/{id}/comments`

### Delivery Worker APIs (Already Implemented)
- `GET /api/delivery-worker/orders`
- `GET /api/delivery-worker/orders/{id}`
- `PUT /api/delivery-worker/orders/{id}/status`
- `POST /api/delivery-worker/location`
- `POST /api/delivery-worker/orders/{id}/photo`

## Common Patterns to Implement

### 1. List Screens Pattern
- Pull to refresh
- Pagination support
- Filtering (status, date, etc.)
- Empty states
- Loading states
- Error handling with retry

### 2. Detail Screens Pattern
- Form validations
- Status updates
- Action buttons (assign, update, etc.)
- Comments section (where applicable)
- Photo upload (where applicable)

### 3. Dashboard Pattern
- Statistics cards
- Quick actions
- Recent items list
- Charts/graphs (optional)

## Navigation Updates Needed

Update `lib/core/router/app_router.dart` to include all role-based routes:
- Admin Manager routes
- General Distributor routes
- Regional Manager routes
- Workshop Manager routes
- Delivery Worker routes (already exist)

## Data Models Needed

Create models for:
- MaintenanceRequest entity and model
- City entity and model
- Workshop entity and model
- DeliveryWorker entity and model
- RegionalManager entity and model
- Dashboard statistics model

## BLoC Implementation Needed

Create BLoCs for each role's features:
- AdminManagerBloc
- GeneralDistributorBloc
- RegionalManagerBloc
- WorkshopManagerBloc
- (Delivery Worker already has OrdersBloc)

## Status Flow

### Maintenance Requests
- pending → processing → done

### Delivery Orders
- pending → received → shipped → delivered

Use `StatusBadge` widget for visual status representation.

## Testing Checklist

- [ ] Login with each role type
- [ ] Auto-login on app restart
- [ ] Role-based navigation
- [ ] All list screens with pagination
- [ ] Pull to refresh
- [ ] Form validations
- [ ] Error handling
- [ ] Empty states
- [ ] Status updates
- [ ] Photo uploads
- [ ] Location tracking






