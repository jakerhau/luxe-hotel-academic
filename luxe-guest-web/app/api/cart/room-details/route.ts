// ============================================
// LUXE GUEST WEB - Cart Room Details API
// ============================================
// Server-side route to fetch room details for cart items

import { NextRequest, NextResponse } from 'next/server';

const BACKEND_URL = process.env.BACKEND_API_URL || 'http://localhost:8088/api';

interface RoomDetailRequest {
  hotelId: number;
  roomTypeId: number;
}

export async function POST(request: NextRequest) {
  try {
    const body: RoomDetailRequest[] = await request.json();
    
    console.log('[Cart Room Details] Fetching details for', body.length, 'rooms');
    
    // Fetch all room details in parallel
    const promises = body.map(async ({ hotelId, roomTypeId }) => {
      try {
        const url = `${BACKEND_URL}/hotels/${hotelId}/room-types/${roomTypeId}/detail`;
        console.log('[Cart Room Details] Fetching:', url);
        
        const response = await fetch(url, {
          method: 'GET',
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          cache: 'no-store',
        });
        
        if (!response.ok) {
          console.error(`[Cart Room Details] Failed to fetch room ${roomTypeId}:`, response.status);
          return {
            roomId: `${roomTypeId}`,  // Use clean ID without prefix
            hotelId: `${hotelId}`,
            data: null,
            error: `HTTP ${response.status}`,
          };
        }
        
        const data = await response.json();
        
        return {
          roomId: `${roomTypeId}`,  // Use clean ID without prefix
          hotelId: `${hotelId}`,
          data: data.status === 200 ? data.result : null,
          error: data.status !== 200 ? data.message : null,
        };
      } catch (error) {
        console.error(`[Cart Room Details] Error fetching room ${roomTypeId}:`, error);
        return {
          roomId: `${roomTypeId}`,  // Use clean ID without prefix
          hotelId: `${hotelId}`,
          data: null,
          error: error instanceof Error ? error.message : 'Unknown error',
        };
      }
    });
    
    const results = await Promise.all(promises);
    
    console.log('[Cart Room Details] Fetched', results.filter(r => r.data).length, 'successful');
    
    return NextResponse.json({
      status: 200,
      message: 'Room details fetched',
      result: results,
    });
  } catch (error) {
    console.error('[Cart Room Details] API Error:', error);
    return NextResponse.json(
      {
        status: 500,
        message: 'Failed to fetch room details: ' + (error instanceof Error ? error.message : 'Unknown error'),
        result: null,
      },
      { status: 500 }
    );
  }
}
