// ============================================
// Test Cart Room Details API Route
// ============================================
// Run: node test-cart-api.mjs

const API_URL = 'http://localhost:3000/api/cart/room-details';

const testData = [
  { hotelId: 1, roomTypeId: 1 },
  { hotelId: 1, roomTypeId: 2 },
  { hotelId: 2, roomTypeId: 3 },
];

async function testAPI() {
  console.log('🧪 Testing Cart Room Details API...\n');
  console.log('📤 Request:', JSON.stringify(testData, null, 2));
  
  try {
    const response = await fetch(API_URL, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(testData),
    });
    
    console.log('\n📥 Response Status:', response.status, response.statusText);
    
    const data = await response.json();
    
    console.log('\n📊 Response Data:');
    console.log(JSON.stringify(data, null, 2));
    
    if (data.status === 200) {
      console.log('\n✅ API Test PASSED');
      console.log(`   - Fetched ${data.result.length} room details`);
      console.log(`   - Successful: ${data.result.filter(r => r.data).length}`);
      console.log(`   - Failed: ${data.result.filter(r => r.error).length}`);
      
      data.result.forEach((result) => {
        if (result.data) {
          console.log(`   ✓ ${result.roomId}: ${result.data.name || 'OK'}`);
        } else {
          console.log(`   ✗ ${result.roomId}: ${result.error}`);
        }
      });
    } else {
      console.log('\n❌ API Test FAILED');
      console.log('   Error:', data.message);
    }
  } catch (error) {
    console.log('\n❌ API Test FAILED');
    console.log('   Error:', error.message);
  }
}

testAPI();
