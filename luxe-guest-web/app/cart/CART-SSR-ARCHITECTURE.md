# Cart Page - Server-Side Rendering Architecture

## Problem Statement

**Original Issue:**
- Cart page was fetching room details directly from backend using client-side `fetch()`
- This caused HTTP 500 errors due to proxy/CORS issues
- Error: `fetchRoomTypeDetail` failed with status 500

**Error Stack:**
```
HTTP error! status: 500
  at fetchRoomTypeDetail (lib/api.ts:311:13)
  at async CartPage.useEffect.fetchAllDetails (app/cart/page.tsx:54:29)
```

## Solution Architecture

### 1. Created Server-Side API Route

**File:** `app/api/cart/room-details/route.ts`

**Endpoint:** `POST /api/cart/room-details`

**Request Body:**
```json
[
  { "hotelId": 1, "roomTypeId": 1 },
  { "hotelId": 1, "roomTypeId": 2 }
]
```

**Response:**
```json
{
  "status": 200,
  "message": "Room details fetched",
  "result": [
    {
      "roomId": "room-1",
      "hotelId": "hotel-1", 
      "data": { /* RoomTypeDetailResponse */ },
      "error": null
    }
  ]
}
```

### 2. Updated Cart Page

**File:** `app/cart/page.tsx`

**Changes:**
- ✅ Removed direct `fetchRoomTypeDetail()` calls
- ✅ Changed to POST request to `/api/cart/room-details`
- ✅ Batch fetch all room details in parallel
- ✅ Better error handling with graceful degradation

**Before (Client-side):**
```typescript
for (const item of items) {
  const details = await fetchRoomTypeDetail(hotelId, roomTypeId);
  // Sequential fetching, CORS issues
}
```

**After (Server-side proxy):**
```typescript
const response = await fetch('/api/cart/room-details', {
  method: 'POST',
  body: JSON.stringify(requestBody),
});
// Parallel fetching, no CORS, better error handling
```

## Request Flow

```
┌─────────────┐
│   Browser   │
│ (Cart Page) │
└──────┬──────┘
       │ POST /api/cart/room-details
       │ Body: [{ hotelId, roomTypeId }, ...]
       ▼
┌─────────────────────────┐
│  Next.js Server         │
│  API Route Handler      │
│  (route.ts)             │
└──────┬──────────────────┘
       │ Multiple parallel GET requests
       │ /api/hotels/{id}/room-types/{id}/detail
       ▼
┌─────────────────────────┐
│  Backend (Spring Boot)  │
│  localhost:8088         │
│  RoomTypeController     │
└─────────────────────────┘
```

## Benefits

### 1. **No CORS Issues**
- Server-side requests bypass browser CORS restrictions
- API route runs on same origin as frontend

### 2. **Better Error Handling**
- Server can catch and log errors properly
- Client gets graceful degradation (null data instead of crash)
- Console logs on server for debugging

### 3. **Parallel Fetching**
- Uses `Promise.all()` to fetch all room details simultaneously
- Much faster than sequential loop
- Better UX with single loading state

### 4. **Type Safety**
- Request/response types defined in API route
- Client gets properly typed data
- No runtime type errors

### 5. **Security**
- Backend URL hidden from client
- Can add authentication headers easily
- Rate limiting possible at API route level

## Environment Variables

**`.env.local`:**
```bash
# Backend API URL for server-side requests
BACKEND_API_URL=http://localhost:8088/api

# Client-side proxy (not used for cart anymore)
NEXT_PUBLIC_API_BASE_URL=/api/proxy
```

## Testing

### Check Server Logs
Look for console output in Next.js terminal:
```
[Cart Room Details] Fetching details for 3 rooms
[Cart Room Details] Fetching: http://localhost:8088/api/hotels/1/room-types/1/detail
[Cart Room Details] Fetched 3 successful
```

### Check Network Tab
- Request to `/api/cart/room-details` should return 200
- No direct requests to `localhost:8088` from browser
- Response should contain room detail data

### Check Cart Page
- Room details should load without errors
- Description, capacity, services should display
- No console errors about CORS or 500 status

## Troubleshooting

### If backend is not running:
```bash
cd luxe-backend
docker-compose -f docker-compose.backend-dev.yml up
```

### If still getting 500 errors:
1. Check backend logs for actual error
2. Verify room type exists in database
3. Check hotelId/roomTypeId are correct numbers
4. Ensure backend endpoint `/api/hotels/{id}/room-types/{id}/detail` works in Bruno

### If data is null but no errors:
- Backend might return 404 (room not found)
- Check database has room types created
- Verify hotel ID and room type ID match

## Related Files

- `app/cart/page.tsx` - Cart page component (client)
- `app/api/cart/room-details/route.ts` - Server-side API route
- `lib/api.ts` - Backend API client (still used by other pages)
- `lib/hotelHelpers.ts` - Hotel/room lookup utilities
- `store/cartStore.ts` - Cart state management

## Future Improvements

1. **Add caching** - Cache room details in API route for performance
2. **Add rate limiting** - Prevent abuse of batch fetch endpoint
3. **Add request validation** - Validate hotelId/roomTypeId ranges
4. **Add response compression** - Compress large responses
5. **Add monitoring** - Track API route performance metrics
