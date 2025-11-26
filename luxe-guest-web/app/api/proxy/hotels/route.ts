// ============================================
// LUXE GUEST WEB - API Proxy Route
// Proxy requests to backend to avoid CORS issues
// ============================================

import { NextRequest, NextResponse } from 'next/server';

const BACKEND_URL = process.env.BACKEND_API_URL || 'http://localhost:8088/api';

export async function GET(request: NextRequest) {
  try {
    console.log('[Proxy] Forwarding request to backend:', `${BACKEND_URL}/hotels`);
    
    // Add timeout for backend request
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 8000); // 8s timeout

    // Forward the request to backend
    const response = await fetch(`${BACKEND_URL}/hotels`, {
      method: 'GET',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      cache: 'no-store',
      signal: controller.signal,
    });

    clearTimeout(timeoutId);

    console.log('[Proxy] Backend response status:', response.status);

    if (!response.ok) {
      console.error('[Proxy] Backend error:', response.statusText);
      return NextResponse.json(
        {
          status: response.status,
          message: `Backend error: ${response.statusText}`,
          result: null,
        },
        { status: response.status }
      );
    }

    const data = await response.json();
    console.log('[Proxy] Backend data received, hotels count:', data.result?.length || 0);

    // Return the data with CORS headers
    return NextResponse.json(data, {
      status: 200,
      headers: {
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
        'Access-Control-Allow-Headers': 'Content-Type, Authorization',
      },
    });
  } catch (error) {
    if (error instanceof Error && error.name === 'AbortError') {
      console.error('[Proxy] Request timeout');
      return NextResponse.json(
        {
          status: 504,
          message: 'Backend timeout - không phản hồi trong 8 giây',
          result: null,
        },
        { status: 504 }
      );
    }
    
    console.error('[Proxy] Error:', error);
    return NextResponse.json(
      {
        status: 500,
        message: error instanceof Error ? error.message : 'Internal server error',
        result: null,
      },
      { status: 500 }
    );
  }
}

// Handle OPTIONS for CORS preflight
export async function OPTIONS() {
  return NextResponse.json({}, {
    status: 200,
    headers: {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization',
    },
  });
}






