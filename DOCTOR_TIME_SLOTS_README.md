# Doctor Time Slots Feature

This feature allows doctors to view their available time slots after logging into the application.

## How It Works

1. **Authentication**: When a doctor logs in, their user information and JWT token are stored locally
2. **Time Slot Fetching**: The app fetches the doctor's time slots from the database using their user ID
3. **Display**: The time slots are displayed in a clean, organized interface

## Testing the Feature

### Prerequisites
1. Ensure your backend server is running on the correct URL
2. Make sure you have a doctor account in the database with time slots
3. The database should have the `doctors` table with the `availableTimeSlots` column

### Steps to Test

1. **Login as a Doctor**
   - Open the app
   - Login with a doctor account (e.g., ben@mail.com)
   - Ensure the login is successful

2. **Navigate to Time Slots**
   - After login, you'll be taken to the main menu
   - Tap on "Available Time Slot" button
   - The app will fetch and display the doctor's time slots

3. **Verify Display**
   - You should see the doctor's name and information
   - The time slots should be displayed as cards
   - For "ben", you should see "Friday 9-11"

### Debug Information

The app includes a debug feature to help troubleshoot issues:

1. **Access Debug Info**: Tap the info icon (ℹ️) in the app bar
2. **Check Debug Data**: The debug dialog shows:
   - Authentication token status
   - User information
   - User ID
   - User roles
   - API response data

### Expected Behavior

- **Successful Load**: Shows doctor info and time slots
- **No Time Slots**: Shows "No time slots available" message
- **Authentication Error**: Shows "Authentication failed" message
- **Network Error**: Shows error message with retry option

## API Endpoints Required

The backend needs to implement these endpoints:

1. `GET /doctor/user/{userId}/time-slots` - Get doctor time slots by user ID
2. `GET /doctor/me/time-slots` - Get current doctor's time slots
3. `PATCH /doctor/{doctorId}` - Update doctor time slots

See `API_ENDPOINTS.md` for detailed API specifications.

## Database Requirements

The `doctors` table should have:
- `id` (UUID, Primary Key)
- `name` (VARCHAR)
- `email` (VARCHAR, Unique)
- `availableTimeSlots` (TEXT) - JSON array or comma-separated string
- `userId` (UUID) - References users table

## Example Database Data

```sql
INSERT INTO doctors (id, name, email, specialization, contactNumber, nic, gender, availableTimeSlots, userId) 
VALUES (
  '0206d751-4cb6-40b8-8aca-8036ff7962...',
  'ben',
  'ben@mail.com',
  'neuro',
  '0147852',
  '2001366987',
  'Male',
  '["Friday 9-11"]',
  '56016e9f-3791-424b-acc0-07d354e1e7ae'
);
```

## Troubleshooting

### Common Issues

1. **"Authentication token not found"**
   - Solution: Re-login to the application

2. **"User information not found"**
   - Solution: Check if user data is properly saved after login

3. **"Failed to load time slots"**
   - Solution: Check backend server and API endpoints

4. **Empty time slots**
   - Solution: Verify doctor has time slots in database

### Debug Steps

1. Check debug information in the app
2. Verify backend server is running
3. Check database connection and data
4. Verify API endpoints are implemented correctly
5. Check network connectivity

## Files Modified

- `lib/availableTimeSlot.dart` - Main time slots display screen
- `lib/doctor_time_slots_service.dart` - API service for time slots
- `lib/providers/auth_provider.dart` - Authentication provider
- `lib/services/auth_service.dart` - Authentication service
- `lib/models/user.dart` - User model with time slots support 