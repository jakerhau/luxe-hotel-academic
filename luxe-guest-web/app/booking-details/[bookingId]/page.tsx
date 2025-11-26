// ============================================
// LUXE GUEST WEB - Booking Details Page
// ============================================

// Generate static params for static export
export async function generateStaticParams() {
  // Generate some sample booking IDs for static export
  return [
    { bookingId: 'booking-001' },
    { bookingId: 'booking-002' },
    { bookingId: 'booking-003' },
  ];
}

import BookingDetailsClient from './BookingDetailsClient';

export default function BookingDetailsPage() {
  return <BookingDetailsClient />;
}