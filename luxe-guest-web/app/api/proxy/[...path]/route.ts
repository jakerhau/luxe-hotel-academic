// ============================================
// LUXE GUEST WEB - API Proxy Dynamic Route
// ============================================

import { NextRequest, NextResponse } from 'next/server';

const BACKEND_URL = process.env.BACKEND_API_URL || 'http://localhost:8088/api';

export async function GET(
  request: NextRequest,
  { params }: { params: { path: string[] } }
) {
  try {
    // Construct the path from the dynamic segments
    const path = params.path.join('/');
    const url = new URL(request.url);
    const search = url.search;
    
    // Construct backend URL
    const backendUrl = `${BACKEND_URL}/${path}${search}`;
    
    console.log('[Proxy] Forwarding GET request to:', backendUrl);
    
    // Forward request to backend
    const response = await fetch(backendUrl, {
      method: 'GET',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      cache: 'no-store',
    });
    
    const data = await response.json();
    
    return NextResponse.json(data, { status: response.status });
  } catch (error) {
    console.error('[Proxy] Error:', error);
    return NextResponse.json(
      { 
        status: 500, 
        message: 'Proxy error: ' + (error instanceof Error ? error.message : 'Unknown error'),
        result: null 
      },
      { status: 500 }
    );
  }
}

export async function POST(
  request: NextRequest,
  { params }: { params: { path: string[] } }
) {
  try {
    const path = params.path.join('/');
    const url = new URL(request.url);
    const search = url.search;
    
    // Try to parse body, but handle empty/non-JSON requests
    let body = null;
    try {
      const text = await request.text();
      if (text && text.trim()) {
        body = JSON.parse(text);
      }
    } catch {
      // No body or invalid JSON - that's OK for some endpoints
    }
    
    const backendUrl = `${BACKEND_URL}/${path}${search}`;
    
    console.log('[Proxy] Forwarding POST request to:', backendUrl);
    
    const fetchOptions: RequestInit = {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      cache: 'no-store',
    };
    
    // Only add body if we have one
    if (body !== null) {
      fetchOptions.body = JSON.stringify(body);
    }
    
    const response = await fetch(backendUrl, fetchOptions);
    
    const data = await response.json();
    
    return NextResponse.json(data, { status: response.status });
  } catch (error) {
    console.error('[Proxy] Error:', error);
    return NextResponse.json(
      { 
        status: 500, 
        message: 'Proxy error: ' + (error instanceof Error ? error.message : 'Unknown error'),
        result: null 
      },
      { status: 500 }
    );
  }
}

export async function PUT(
  request: NextRequest,
  { params }: { params: { path: string[] } }
) {
  try {
    const path = params.path.join('/');
    const url = new URL(request.url);
    const search = url.search;
    const body = await request.json();
    
    const backendUrl = `${BACKEND_URL}/${path}${search}`;
    
    console.log('[Proxy] Forwarding PUT request to:', backendUrl);
    
    const response = await fetch(backendUrl, {
      method: 'PUT',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: JSON.stringify(body),
      cache: 'no-store',
    });
    
    const data = await response.json();
    
    return NextResponse.json(data, { status: response.status });
  } catch (error) {
    console.error('[Proxy] Error:', error);
    return NextResponse.json(
      { 
        status: 500, 
        message: 'Proxy error: ' + (error instanceof Error ? error.message : 'Unknown error'),
        result: null 
      },
      { status: 500 }
    );
  }
}

export async function DELETE(
  request: NextRequest,
  { params }: { params: { path: string[] } }
) {
  try {
    const path = params.path.join('/');
    const url = new URL(request.url);
    const search = url.search;
    
    const backendUrl = `${BACKEND_URL}/${path}${search}`;
    
    console.log('[Proxy] Forwarding DELETE request to:', backendUrl);
    
    const response = await fetch(backendUrl, {
      method: 'DELETE',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      cache: 'no-store',
    });
    
    const data = await response.json();
    
    return NextResponse.json(data, { status: response.status });
  } catch (error) {
    console.error('[Proxy] Error:', error);
    return NextResponse.json(
      { 
        status: 500, 
        message: 'Proxy error: ' + (error instanceof Error ? error.message : 'Unknown error'),
        result: null 
      },
      { status: 500 }
    );
  }
}
