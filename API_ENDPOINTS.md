# API Endpoints for Doctor Time Slots

This document describes the expected API endpoints that the Flutter app will call to fetch and manage doctor time slots.

## Base URL
- Development: `http://localhost:3000` (web) or `http://10.0.2.2:3000` (Android emulator)
- Production: Your production server URL

## Authentication
All endpoints require JWT authentication via Bearer token in the Authorization header:
```
Authorization: Bearer <jwt_token>
```

## Endpoints

### 1. Get Current Doctor's Time Slots
**GET** `/doctor/me/time-slots`

Returns the time slots for the currently authenticated doctor.

**Headers:**
```
Authorization: Bearer <jwt_token>
Content-Type: application/json
```

**Response (200):**
```json
{
  "id": "0206d751-4cb6-40b8-8aca-8036ff7962...",
  "name": "ben",
  "email": "ben@mail.com",
  "specialization": "neuro",
  "contactNumber": "0147852",
  "nic": "2001366987",
  "gender": "Male",
  "availableTimeSlots": ["Friday 9-11"],
  "userId": "56016e9f-3791-424b-acc0-07d354e1e7ae"
}
```

**Response (401):**
```json
{
  "message": "Authentication failed"
}
```

### 2. Get Doctor Time Slots by User ID
**GET** `/doctor/user/{userId}/time-slots`

Returns the time slots for a specific doctor by their user ID.

**Headers:**
```
Authorization: Bearer <jwt_token>
Content-Type: application/json
```

**Response (200):**
```json
{
  "id": "0206d751-4cb6-40b8-8aca-8036ff7962...",
  "name": "ben",
  "email": "ben@mail.com",
  "specialization": "neuro",
  "contactNumber": "0147852",
  "nic": "2001366987",
  "gender": "Male",
  "availableTimeSlots": ["Friday 9-11"],
  "userId": "56016e9f-3791-424b-acc0-07d354e1e7ae"
}
```

### 3. Update Doctor Time Slots
**PATCH** `/doctor/{doctorId}`

Updates the available time slots for a doctor.

**Headers:**
```
Authorization: Bearer <jwt_token>
Content-Type: application/json
```

**Body:**
```json
{
  "availableTimeSlots": ["Monday 9-11", "Wednesday 14-16"]
}
```

**Response (200):**
```json
{
  "id": "0206d751-4cb6-40b8-8aca-8036ff7962...",
  "name": "ben",
  "email": "ben@mail.com",
  "specialization": "neuro",
  "contactNumber": "0147852",
  "nic": "2001366987",
  "gender": "Male",
  "availableTimeSlots": ["Monday 9-11", "Wednesday 14-16"],
  "userId": "56016e9f-3791-424b-acc0-07d354e1e7ae"
}
```

## Database Schema

The `doctors` table should have the following structure:

```sql
CREATE TABLE doctors (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  specialization VARCHAR(255),
  contactNumber VARCHAR(50),
  nic VARCHAR(50),
  gender VARCHAR(20),
  availableTimeSlots TEXT, -- JSON array or comma-separated string
  userId UUID REFERENCES users(id),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

## Example PostgreSQL Query

To get a doctor's time slots by user ID:

```sql
SELECT 
  id,
  name,
  email,
  specialization,
  contactNumber,
  nic,
  gender,
  availableTimeSlots,
  userId
FROM doctors 
WHERE userId = $1;
```

## Error Handling

The Flutter app expects the following error responses:

- **401 Unauthorized**: Invalid or expired token
- **404 Not Found**: Doctor not found
- **500 Internal Server Error**: Server error

All error responses should include a message:
```json
{
  "message": "Error description"
}
``` 