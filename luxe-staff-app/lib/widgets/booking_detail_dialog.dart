import 'package:flutter/material.dart';
import 'package:ho_su_connect/config/booking_management_config.dart';
import 'package:ho_su_connect/models/booking.dart';
import 'package:intl/intl.dart';

class BookingDetailDialog extends StatelessWidget {
  final Booking booking;

  const BookingDetailDialog({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    final currencyFormat = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: booking.currency == 'VND' ? '₫' : booking.currency,
      decimalDigits: 0,
    );

    return AlertDialog(
      title: const Text(BookingManagementConfig.dialogTitle),
      content: SizedBox(
        width: 600,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoRow(
                BookingManagementConfig.labelBookingCode,
                booking.code,
                bold: true,
              ),
              const Divider(),
              _buildInfoRow(
                BookingManagementConfig.labelHotelName,
                booking.hotelName ?? '-',
              ),
              _buildInfoRow(
                BookingManagementConfig.labelRoomType,
                booking.roomTypeName ?? '-',
              ),
              _buildInfoRow(
                BookingManagementConfig.labelRatePlan,
                booking.ratePlanName ?? '-',
              ),
              if (booking.packageName != null)
                _buildInfoRow(
                  BookingManagementConfig.labelPackage,
                  booking.packageName!,
                ),
              if (booking.qty != null)
                _buildInfoRow(
                  BookingManagementConfig.labelQuantity,
                  booking.qty.toString(),
                ),
              const Divider(),
              _buildInfoRow(
                BookingManagementConfig.labelState,
                booking.stateLabel,
                color: _getStateColor(booking.state),
              ),
              _buildInfoRow(
                BookingManagementConfig.labelCheckinDate,
                dateFormat.format(booking.checkinDate),
              ),
              _buildInfoRow(
                BookingManagementConfig.labelCheckoutDate,
                dateFormat.format(booking.checkoutDate),
              ),
              _buildInfoRow(
                BookingManagementConfig.labelNights,
                '${booking.nights} đêm',
              ),
              const Divider(),
              if (booking.adults != null)
                _buildInfoRow(
                  BookingManagementConfig.labelAdults,
                  booking.adults.toString(),
                ),
              if (booking.children != null)
                _buildInfoRow(
                  BookingManagementConfig.labelChildren,
                  booking.children.toString(),
                ),
              const Divider(),
              _buildInfoRow(
                BookingManagementConfig.labelTotalPrice,
                currencyFormat.format(booking.totalPrice),
                bold: true,
              ),
              if (booking.channel != null)
                _buildInfoRow(
                  BookingManagementConfig.labelChannel,
                  booking.channel!,
                ),
              const Divider(),
              if (booking.guestName != null)
                _buildInfoRow(
                  BookingManagementConfig.labelGuestName,
                  booking.guestName!,
                ),
              if (booking.guestPhone != null)
                _buildInfoRow(
                  BookingManagementConfig.labelGuestPhone,
                  booking.guestPhone!,
                ),
              if (booking.guestEmail != null)
                _buildInfoRow(
                  BookingManagementConfig.labelGuestEmail,
                  booking.guestEmail!,
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(BookingManagementConfig.btnClose),
        ),
      ],
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    bool bold = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStateColor(String state) {
    switch (state) {
      case 'RESERVED':
        return Colors.blue;
      case 'CHECKED_IN':
        return Colors.green;
      case 'CHECKED_OUT':
        return Colors.grey;
      case 'CANCELLED':
        return Colors.red;
      case 'CONFIRMED':
        return Colors.teal;
      case 'PENDING':
        return Colors.orange;
      default:
        return Colors.black;
    }
  }
}
