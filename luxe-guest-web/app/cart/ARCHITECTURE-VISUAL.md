# Cart Page Architecture - Visual Guide

## Before (Client-Side Fetch - ❌ Had Issues)

```
┌─────────────────────────────────────┐
│       Browser (Cart Page)           │
│  'use client' component              │
│                                      │
│  useEffect(() => {                   │
│    fetchRoomTypeDetail(id)  ───┐    │
│  })                             │    │
└─────────────────────────────────┘    │
                                       │ Direct fetch
                                       │ ❌ CORS issues
                                       │ ❌ 500 errors
                                       │ ❌ Client-side errors
                                       ▼
                    ┌─────────────────────────────┐
                    │  Backend API                │
                    │  localhost:8088             │
                    │  /api/hotels/{id}/...       │
                    └─────────────────────────────┘
```

**Problems:**
- ❌ Client directly calls backend → CORS issues
- ❌ Proxy route sometimes failed → 500 errors
- ❌ Sequential fetching → Slow (one by one)
- ❌ Error handling in client → Poor UX
- ❌ Hard to debug → No server logs

---

## After (Server-Side Proxy - ✅ Fixed)

```
┌─────────────────────────────────────────────────────────────┐
│                    Browser (Cart Page)                       │
│              'use client' component                          │
│                                                              │
│  useEffect(() => {                                           │
│    fetch('/api/cart/room-details', {                        │
│      method: 'POST',                                         │
│      body: [{ hotelId, roomTypeId }, ...]                   │
│    })                                                        │
│  })                                                          │
└────────────────────────────┬─────────────────────────────────┘
                             │
                             │ POST /api/cart/room-details
                             │ ✅ Same origin (no CORS)
                             │ ✅ Batch request
                             │
                             ▼
         ┌────────────────────────────────────────────────┐
         │   Next.js Server (API Route)                   │
         │   app/api/cart/room-details/route.ts           │
         │                                                 │
         │   export async function POST(request) {        │
         │     const items = await request.json()         │
         │                                                 │
         │     // Parallel fetching                       │
         │     Promise.all(items.map(item => {            │
         │       fetch(BACKEND_URL + '/hotels/...')  ────┐│
         │     }))                                        ││
         │   }                                            ││
         └────────────────────────────────────────────────┘│
                                                           │
                              Multiple parallel GET        │
                              ✅ Server-side (no CORS)     │
                              ✅ Better error handling     │
                              ✅ Server logs               │
                                                           │
                                                           ▼
                           ┌─────────────────────────────────┐
                           │  Backend API (Spring Boot)      │
                           │  localhost:8088                 │
                           │                                 │
                           │  GET /api/hotels/1/room-types/1 │
                           │  GET /api/hotels/1/room-types/2 │
                           │  GET /api/hotels/2/room-types/3 │
                           │  ...                            │
                           └─────────────────────────────────┘
```

**Benefits:**
- ✅ No CORS issues (server-to-server)
- ✅ Parallel fetching → Faster
- ✅ Better error handling → Graceful degradation
- ✅ Server-side logging → Easy debugging
- ✅ Can add caching, rate limiting, auth
- ✅ Hide backend URL from client

---

## Request/Response Flow

### 1. Client Request
```typescript
// Cart page sends batch request
const requestBody = [
  { hotelId: 1, roomTypeId: 1 },
  { hotelId: 1, roomTypeId: 2 },
  { hotelId: 2, roomTypeId: 3 },
];

fetch('/api/cart/room-details', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify(requestBody),
});
```

### 2. Server Processing
```typescript
// API route handles request
export async function POST(request: NextRequest) {
  const items = await request.json();
  
  // Fetch all in parallel
  const promises = items.map(({ hotelId, roomTypeId }) =>
    fetch(`${BACKEND_URL}/hotels/${hotelId}/room-types/${roomTypeId}/detail`)
  );
  
  const results = await Promise.all(promises);
  
  return NextResponse.json({
    status: 200,
    result: results,
  });
}
```

### 3. Client Response Handling
```typescript
// Cart page receives data
const response = await fetch('/api/cart/room-details', {...});
const data = await response.json();

// Map to room IDs
data.result.forEach(result => {
  roomDetails[result.roomId] = result.data;
});
```

---

## Performance Comparison

### Before (Sequential)
```
Request 1: ████████ 200ms
Request 2:         ████████ 200ms
Request 3:                 ████████ 200ms
Total:     ████████████████████████ 600ms
```

### After (Parallel)
```
Request 1: ████████
Request 2: ████████
Request 3: ████████
Total:     ████████ 200ms  ⚡ 3x faster!
```

---

## Error Handling

### Before
```typescript
try {
  const details = await fetchRoomTypeDetail(id);
} catch (error) {
  // ❌ Client sees error, poor UX
  console.error(error); // No help for debugging
}
```

### After
```typescript
// Server catches errors
if (!response.ok) {
  return {
    roomId,
    data: null,
    error: `HTTP ${response.status}`,  // ✅ Graceful
  };
}

// Client handles gracefully
if (result.error) {
  console.warn(`Room ${result.roomId}: ${result.error}`);
  // ✅ Show placeholder or hide section
}
```

---

## Code Changes Summary

### Files Modified
1. **`app/cart/page.tsx`**
   - Removed: `fetchRoomTypeDetail()` direct calls
   - Added: POST request to `/api/cart/room-details`
   - Changed: Sequential → Batch request

2. **`app/api/cart/room-details/route.ts`** (NEW)
   - Server-side API route
   - Parallel fetching with `Promise.all()`
   - Error handling for each request
   - Server-side logging

### Lines of Code
- **Removed:** ~15 lines (client fetch logic)
- **Added:** ~90 lines (API route)
- **Net:** +75 lines but much better architecture

---

## Future Enhancements

1. **Redis Caching**
   ```typescript
   const cached = await redis.get(`room:${hotelId}:${roomTypeId}`);
   if (cached) return cached;
   ```

2. **Rate Limiting**
   ```typescript
   const rateLimit = new RateLimit({ max: 100, window: '1m' });
   await rateLimit.check(request);
   ```

3. **Response Compression**
   ```typescript
   return new Response(compress(data), {
     headers: { 'Content-Encoding': 'gzip' },
   });
   ```

4. **Request Validation**
   ```typescript
   if (hotelId < 1 || roomTypeId < 1) {
     throw new Error('Invalid ID');
   }
   ```

---

## Troubleshooting Guide

| Issue | Cause | Solution |
|-------|-------|----------|
| 500 Error | Backend down | Start backend: `docker-compose up` |
| Null data | Room doesn't exist | Check database, verify IDs |
| Network error | Wrong backend URL | Check `.env.local` |
| Slow loading | Sequential fetch | ✅ Already fixed with parallel! |
| CORS error | ❌ Should never happen | ✅ Using server proxy! |

---

**Last Updated:** November 4, 2025  
**Author:** AI Assistant  
**Status:** ✅ Production Ready
