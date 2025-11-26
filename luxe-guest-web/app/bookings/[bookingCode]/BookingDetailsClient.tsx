'use client';

import React, { useState, useEffect, useRef } from 'react';
import { useParams, useRouter } from 'next/navigation';
import {
  Container,
  Typography,
  Box,
  Card,
  CardContent,
  Button,
  Chip,
  Divider,
  List,
  ListItem,
  ListItemIcon,
  ListItemText,
  CircularProgress,
  Alert,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions,
  TextField,
  IconButton,
  Tooltip,
} from '@mui/material';
import {
  ArrowBack,
  Bed,
  AttachMoney,
  Print as PrintIcon,
  Share as ShareIcon,
  Download as DownloadIcon,
  Phone,
  Email,
  Hotel as HotelIcon,
  MeetingRoom,
  People,
  ContentCopy,
} from '@mui/icons-material';
import { format } from 'date-fns';
import TopPad from '@/components/layout/TopPad';
import { getBookingDetails, BookingDetails } from '@/lib/bookingApi';

export default function BookingDetailsClient() {
  const params = useParams();
  const router = useRouter();

  const bookingCode = params.bookingCode as string;

  // State
  const [booking, setBooking] = useState<BookingDetails | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [shareDialogOpen, setShareDialogOpen] = useState(false);
  const [copiedToClipboard, setCopiedToClipboard] = useState(false);

  const printRef = useRef<HTMLDivElement>(null);

  // Fetch booking
  useEffect(() => {
    if (!bookingCode) {
      setError('Không tìm thấy mã đặt phòng');
      setLoading(false);
      return;
    }

    const fetchBookingDetails = async () => {
      try {
        setLoading(true);
        const data = await getBookingDetails(bookingCode);
        setBooking(data);
      } catch (err) {
        console.error('Error fetching booking:', err);
        setError(
          err instanceof Error
            ? err.message
            : 'Không thể tải thông tin đặt phòng'
        );
      } finally {
        setLoading(false);
      }
    };

    fetchBookingDetails();
  }, [bookingCode]);

  // Helpers
  const formatCurrency = (amount: number) => {
    return amount.toLocaleString('vi-VN') + '₫';
  };

  const getStatusColor = (status: string) => {
    switch (status) {
      case 'CHECKED_OUT': return 'success';
      case 'CHECKED_IN':
      case 'IN_HOUSE': return 'info';
      case 'CONFIRMED':
      case 'RESERVED': return 'warning';
      case 'CANCELLED': return 'error';
      default: return 'default';
    }
  };

  const getStatusText = (status: string) => {
    switch (status) {
      case 'CHECKED_OUT': return 'Đã trả phòng';
      case 'CHECKED_IN':
      case 'IN_HOUSE': return 'Đang lưu trú';
      case 'CONFIRMED':
      case 'RESERVED': return 'Đã xác nhận';
      case 'CANCELLED': return 'Đã hủy';
      default: return status;
    }
  };

  // Print
  const handlePrint = () => {
    if (!booking) return;

    const printWindow = window.open('', '', 'height=600,width=800');
    if (!printWindow) return;

    const htmlContent = `
      <!DOCTYPE html>
      <html>
        <head>
          <meta charset="UTF-8">
          <title>Chi tiết đặt phòng - ${booking.bookingCode}</title>
          <style>
            * { margin: 0; padding: 0; box-sizing: border-box; }
            body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
            .container { max-width: 800px; margin: 0 auto; padding: 20px; }
            .header { text-align: center; margin-bottom: 30px; border-bottom: 2px solid #1976d2; padding-bottom: 20px; }
            .section-title { font-size: 18px; font-weight: bold; color: #1976d2; margin: 20px 0 10px 0; border-bottom: 1px solid #ddd; padding-bottom: 10px; }
            .info-row { display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px solid #f0f0f0; }
            .summary { background-color: #f9f9f9; padding: 20px; border-radius: 5px; margin: 20px 0; }
            .summary-total { display: flex; justify-content: space-between; font-size: 18px; font-weight: bold; color: #1976d2; margin-top: 15px; padding-top: 15px; border-top: 2px solid #ddd; }
            @media print { body { margin: 0; padding: 0; } }
          </style>
        </head>
        <body>
          <div class="container">
            <div class="header">
              <h1>🏨 LUXE HOTELS - Chi tiết đặt phòng</h1>
              <p>Mã: ${booking.bookingCode}</p>
            </div>
            
            <div class="section-title">Thông tin phòng</div>
            ${booking.room ? `
              <div class="info-row"><span>Phòng:</span><strong>${booking.room.name}</strong></div>
              <div class="info-row"><span>Sức chứa:</span><strong>${booking.room.capacity} khách</strong></div>
              <div class="info-row"><span>Giá/đêm:</span><strong>${formatCurrency(booking.room.pricePerNight)}</strong></div>
              ${booking.assignedRoomNumber ? `<div class="info-row"><span>Phòng số:</span><strong>${booking.assignedRoomNumber}</strong></div>` : ''}
            ` : ''}
            
            <div class="section-title">Chi tiết lưu trú</div>
            <div class="info-row"><span>Nhận phòng:</span><strong>${format(new Date(booking.checkInDate), 'dd/MM/yyyy')}</strong></div>
            <div class="info-row"><span>Trả phòng:</span><strong>${format(new Date(booking.checkOutDate), 'dd/MM/yyyy')}</strong></div>
            <div class="info-row"><span>Số đêm:</span><strong>${booking.numberOfNights} đêm</strong></div>
            <div class="info-row"><span>Số khách:</span><strong>${booking.guests.length || 1} khách</strong></div>
            
            ${booking.guests && booking.guests.length > 0 ? `
              <div class="section-title">Khách</div>
              ${booking.guests.map((g: any) => `<div class="info-row"><span>${g.fullName}</span><span>${g.role}</span></div>`).join('')}
            ` : ''}
            
            ${booking.hotel ? `
              <div class="section-title">Khách sạn</div>
              <div class="info-row"><span>Tên:</span><strong>${booking.hotel.name}</strong></div>
              <div class="info-row"><span>Địa chỉ:</span><strong>${booking.hotel.address}, ${booking.hotel.city}</strong></div>
              <div class="info-row"><span>Điện thoại:</span><strong>${booking.hotel.contactPhone}</strong></div>
            ` : ''}
            
            <div class="summary">
              <div class="section-title">Thanh toán</div>
              ${booking.room ? `<div class="info-row"><span>Phòng (${booking.numberOfNights} đêm)</span><strong>${formatCurrency(booking.room.pricePerNight * booking.numberOfNights)}</strong></div>` : ''}
              ${booking.service ? `<div class="info-row"><span>${booking.service.name}</span><strong>${formatCurrency(booking.service.price)}</strong></div>` : ''}
              <div class="summary-total">
                <span>TỔNG CỘNG</span>
                <span>${formatCurrency(booking.totalAmount)}</span>
              </div>
            </div>
            
            <p style="text-align: center; margin-top: 30px; color: #999; font-size: 12px;">
              In lúc: ${format(new Date(), 'dd/MM/yyyy HH:mm:ss')} | © 2024 LUXE HOTELS
            </p>
          </div>
          <script>window.onload = function() { window.print(); };</script>
        </body>
      </html>
    `;

    printWindow.document.write(htmlContent);
    printWindow.document.close();
  };

  // Share
  const handleShare = async () => {
    if (!booking) return;

    const bookingUrl = `${window.location.origin}/bookings/${booking.bookingCode}`;
    const shareText = `Xem chi tiết đặt phòng của tôi: ${bookingUrl}`;

    if (navigator.share) {
      try {
        await navigator.share({
          title: `Đặt phòng: ${booking.bookingCode}`,
          text: shareText,
          url: bookingUrl,
        });
      } catch (err) {
        console.log('Share cancelled');
      }
    } else {
      setShareDialogOpen(true);
    }
  };

  const handleCopyToClipboard = async () => {
    if (!booking) return;

    const bookingUrl = `${window.location.origin}/bookings/${booking.bookingCode}`;
    const shareText = `Xem chi tiết đặt phòng: ${bookingUrl}\nMã: ${booking.bookingCode}`;

    try {
      await navigator.clipboard.writeText(shareText);
      setCopiedToClipboard(true);
      setTimeout(() => setCopiedToClipboard(false), 2000);
    } catch (err) {
      console.error('Failed to copy:', err);
    }
  };

  // Download Invoice
  const handleDownloadInvoice = () => {
    if (!booking) return;

    const csvContent = [
      ['LUXE HOTELS - HÓA ĐƠN DỊCH VỤ'],
      [''],
      ['Mã đặt phòng', booking.bookingCode],
      ['Ngày đặt', booking.createdAt ? format(new Date(booking.createdAt), 'dd/MM/yyyy') : ''],
      [''],
      ['CHI TIẾT'],
      ['Mô tả', 'Số lượng', 'Đơn giá', 'Thành tiền'],
      ...(booking.room ? [
        [`Phòng ${booking.room.name} (${booking.numberOfNights} đêm)`, booking.numberOfNights, booking.room.pricePerNight, booking.room.pricePerNight * booking.numberOfNights],
      ] : []),
      ...(booking.service ? [[booking.service.name, 1, booking.service.price, booking.service.price]] : []),
      ...(booking.folioLines ? booking.folioLines.filter((l: any) => l.lineType === 'CHARGE').map((l: any) => [l.description, l.quantity, l.unitPrice, l.amount]) : []),
      [''],
      ['TỔNG CỘNG', '', '', booking.totalAmount],
    ]
      .map((row: any) => row.map((cell: any) => `"${String(cell).replace(/"/g, '""')}"`).join(','))
      .join('\n');

    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const link = document.createElement('a');
    const url = URL.createObjectURL(blob);
    link.href = url;
    link.download = `hoa-don-${booking.bookingCode}.csv`;
    link.style.display = 'none';
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  };

  // Loading
  if (loading) {
    return (
      <>
        <TopPad />
        <Container maxWidth="lg" sx={{ py: 6, textAlign: 'center' }}>
          <CircularProgress />
          <Typography variant="body1" color="text.secondary" sx={{ mt: 2 }}>
            Đang tải...
          </Typography>
        </Container>
      </>
    );
  }

  // Error
  if (error || !booking) {
    return (
      <>
        <TopPad />
        <Container maxWidth="lg" sx={{ py: 6 }}>
          <Alert severity="error" sx={{ mb: 2 }}>
            {error || 'Không tìm thấy booking'}
          </Alert>
          <Button startIcon={<ArrowBack />} variant="outlined" onClick={() => router.back()}>
            Quay lại
          </Button>
        </Container>
      </>
    );
  }

  // Main
  return (
    <>
      <TopPad />
      <Container maxWidth="lg" sx={{ py: { xs: 2, md: 4 }, px: { xs: 2, md: 3 } }}>
        {/* Header */}
        <Box sx={{ mb: 4 }}>
          <Button startIcon={<ArrowBack />} variant="outlined" sx={{ mb: 2 }} onClick={() => router.back()}>
            Quay lại
          </Button>

          <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', flexWrap: 'wrap', gap: 2 }}>
            <Box sx={{ flex: 1, minWidth: 200 }}>
              <Typography variant="h4" fontWeight="bold" gutterBottom>
                Chi tiết đặt phòng
              </Typography>
              <Typography variant="body1" color="text.secondary">
                {booking.bookingCode}
              </Typography>
            </Box>

            <Box sx={{ display: 'flex', gap: 1.5, flexWrap: 'wrap', alignItems: 'center' }}>
              <Chip label={getStatusText(booking.status)} color={getStatusColor(booking.status) as any} variant="filled" />

              <Tooltip title="In">
                <IconButton onClick={handlePrint} sx={{ p: 1.5, backgroundColor: 'action.hover', '&:hover': { backgroundColor: 'action.selected' } }}>
                  <PrintIcon />
                </IconButton>
              </Tooltip>

              <Tooltip title="Chia sẻ">
                <IconButton onClick={handleShare} sx={{ p: 1.5, backgroundColor: 'action.hover', '&:hover': { backgroundColor: 'action.selected' } }}>
                  <ShareIcon />
                </IconButton>
              </Tooltip>

              <Tooltip title="Tải hóa đơn">
                <IconButton onClick={handleDownloadInvoice} sx={{ p: 1.5, backgroundColor: 'action.hover', '&:hover': { backgroundColor: 'action.selected' } }}>
                  <DownloadIcon />
                </IconButton>
              </Tooltip>
            </Box>
          </Box>
        </Box>

        {/* Content */}
        <Box ref={printRef} sx={{ display: 'grid', gridTemplateColumns: { xs: '1fr', lg: '2fr 1fr' }, gap: 4, mb: 4 }}>
          {/* Left */}
          <Box>
            {/* Room */}
            {booking.room && (
              <Card sx={{ mb: 3 }}>
                <CardContent>
                  <Typography variant="h6" fontWeight="bold" gutterBottom>
                    Thông tin phòng
                  </Typography>
                  <Box sx={{ display: 'flex', gap: 2, mb: 2 }}>
                    {booking.room.coverImage && (
                      <Box sx={{ width: { xs: 100, sm: 150 }, height: { xs: 80, sm: 120 }, borderRadius: 1, backgroundImage: `url(${booking.room.coverImage})`, backgroundSize: 'cover', backgroundPosition: 'center', flexShrink: 0 }} />
                    )}
                    <Box sx={{ flex: 1 }}>
                      <Typography variant="h6" fontWeight="bold" gutterBottom>
                        {booking.room.name}
                      </Typography>
                      <Typography variant="body2" sx={{ mb: 1 }}>
                        <Bed sx={{ mr: 1, fontSize: 18, verticalAlign: 'middle' }} />
                        Sức chứa: {booking.room.capacity} khách
                      </Typography>
                      <Typography variant="body2" sx={{ mb: 1 }}>
                        <AttachMoney sx={{ mr: 1, fontSize: 18, verticalAlign: 'middle' }} />
                        {formatCurrency(booking.room.pricePerNight)}/đêm
                      </Typography>
                      {booking.assignedRoomNumber && (
                        <Typography variant="body2">
                          <MeetingRoom sx={{ mr: 1, fontSize: 18, verticalAlign: 'middle' }} />
                          Phòng: {booking.assignedRoomNumber}
                        </Typography>
                      )}
                    </Box>
                  </Box>
                  <Divider sx={{ my: 2 }} />
                  <Box sx={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 2 }}>
                    <Box>
                      <Typography variant="body2" color="text.secondary">Nhận</Typography>
                      <Typography variant="body1" fontWeight="bold">{format(new Date(booking.checkInDate), 'dd/MM/yyyy')}</Typography>
                    </Box>
                    <Box>
                      <Typography variant="body2" color="text.secondary">Trả</Typography>
                      <Typography variant="body1" fontWeight="bold">{format(new Date(booking.checkOutDate), 'dd/MM/yyyy')}</Typography>
                    </Box>
                    <Box>
                      <Typography variant="body2" color="text.secondary">Số đêm</Typography>
                      <Typography variant="body1" fontWeight="bold">{booking.numberOfNights}</Typography>
                    </Box>
                    <Box>
                      <Typography variant="body2" color="text.secondary">Khách</Typography>
                      <Typography variant="body1" fontWeight="bold">{booking.guests.length || 1}</Typography>
                    </Box>
                  </Box>
                </CardContent>
              </Card>
            )}

            {/* Guests */}
            {booking.guests && booking.guests.length > 0 && (
              <Card sx={{ mb: 3 }}>
                <CardContent>
                  <Typography variant="h6" fontWeight="bold" gutterBottom>
                    <People sx={{ mr: 1, verticalAlign: 'middle' }} />
                    Khách
                  </Typography>
                  <List disablePadding>
                    {booking.guests.map((guest: any, i: number) => (
                      <ListItem key={i} sx={{ px: 0, py: 1.5, display: 'block' }}>
                        <Typography variant="subtitle2" fontWeight="bold">{guest.fullName}</Typography>
                        <Typography variant="body2" color="text.secondary">Vai trò: {guest.role}</Typography>
                        {guest.note && <Typography variant="caption" sx={{ display: 'block', mt: 0.5 }}>Ghi chú: {guest.note}</Typography>}
                      </ListItem>
                    ))}
                  </List>
                </CardContent>
              </Card>
            )}

            {/* Folio */}
            {booking.folioLines && booking.folioLines.length > 0 && (
              <Card sx={{ mb: 3 }}>
                <CardContent>
                  <Typography variant="h6" fontWeight="bold" gutterBottom>
                    Chi tiết dịch vụ
                  </Typography>
                  <List disablePadding>
                    {booking.folioLines.map((line: any, i: number) => {
                      const totalPrice = line.unitPrice * line.quantity;
                      const isPaid = line.amount > 0;
                      const isFullyPaid = line.amount >= totalPrice;
                      
                      return (
                        <ListItem 
                          key={i} 
                          sx={{ 
                            px: 0, 
                            py: 2, 
                            display: 'flex', 
                            flexDirection: 'column',
                            alignItems: 'stretch',
                            borderBottom: '1px solid', 
                            borderColor: 'divider', 
                            '&:last-child': { borderBottom: 'none' } 
                          }}
                        >
                          <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 1 }}>
                            <Box sx={{ flex: 1 }}>
                              <Typography variant="body2" fontWeight="bold">{line.description}</Typography>
                              <Typography variant="caption" color="text.secondary">
                                {format(new Date(line.date), 'dd/MM/yyyy')} · {line.quantity}x @ {formatCurrency(line.unitPrice)}
                              </Typography>
                            </Box>
                            <Box sx={{ textAlign: 'right', ml: 2 }}>
                              <Typography variant="body1" fontWeight="bold" color="primary">
                                {formatCurrency(totalPrice)}
                              </Typography>
                            </Box>
                          </Box>
                          
                          <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mt: 0.5 }}>
                            <Box sx={{ display: 'flex', gap: 1, flexWrap: 'wrap' }}>
                              <Box
                                sx={{
                                  px: 1.5,
                                  py: 0.5,
                                  borderRadius: 1,
                                  bgcolor: isFullyPaid ? 'success.main' : isPaid ? 'warning.main' : 'error.main',
                                  color: 'white',
                                  fontSize: '0.75rem',
                                  fontWeight: 600,
                                }}
                              >
                                {isFullyPaid ? '✓ Đã trả' : isPaid ? '⚠ Trả một phần' : '✗ Ghi nợ'}
                              </Box>
                              {isPaid && (
                                <Typography variant="caption" color="text.secondary" sx={{ display: 'flex', alignItems: 'center' }}>
                                  Đã trả: {formatCurrency(line.amount)}
                                </Typography>
                              )}
                              {isPaid && !isFullyPaid && (
                                <Typography variant="caption" color="error.main" sx={{ display: 'flex', alignItems: 'center', fontWeight: 600 }}>
                                  Còn nợ: {formatCurrency(totalPrice - line.amount)}
                                </Typography>
                              )}
                            </Box>
                          </Box>
                        </ListItem>
                      );
                    })}
                  </List>
                </CardContent>
              </Card>
            )}

            {/* Hotel */}
            {booking.hotel && (
              <Card>
                <CardContent>
                  <Typography variant="h6" fontWeight="bold" gutterBottom>
                    <HotelIcon sx={{ mr: 1, verticalAlign: 'middle' }} />
                    Khách sạn
                  </Typography>
                  <List disablePadding>
                    <ListItem sx={{ px: 0, py: 0.5, display: 'block' }}>
                      <Typography variant="subtitle2" fontWeight="bold">{booking.hotel.name}</Typography>
                    </ListItem>
                    <ListItem sx={{ px: 0, py: 0.5 }}>
                      <Typography variant="body2" color="text.secondary">{booking.hotel.address}, {booking.hotel.city}</Typography>
                    </ListItem>
                    <ListItem component="a" href={`tel:${booking.hotel.contactPhone}`} sx={{ px: 0, py: 0.5, cursor: 'pointer', '&:hover': { color: 'primary.main' } }}>
                      <ListItemIcon sx={{ minWidth: 32 }}><Phone fontSize="small" /></ListItemIcon>
                      <ListItemText primary={booking.hotel.contactPhone} />
                    </ListItem>
                    <ListItem component="a" href={`mailto:${booking.hotel.contactEmail}`} sx={{ px: 0, py: 0.5, cursor: 'pointer', '&:hover': { color: 'primary.main' } }}>
                      <ListItemIcon sx={{ minWidth: 32 }}><Email fontSize="small" /></ListItemIcon>
                      <ListItemText primary={booking.hotel.contactEmail} />
                    </ListItem>
                  </List>
                </CardContent>
              </Card>
            )}
          </Box>

          {/* Right */}
          <Box sx={{ position: { xs: 'relative', lg: 'sticky' }, top: { lg: 24 }, height: 'fit-content' }}>
            <Card>
              <CardContent>
                <Typography variant="h6" fontWeight="bold" gutterBottom>
                  Tóm tắt
                </Typography>
                <Divider sx={{ my: 2 }} />

                {booking.room && (
                  <Box sx={{ mb: 2 }}>
                    <Typography variant="body2" color="text.secondary">Phòng ({booking.numberOfNights} đêm)</Typography>
                    <Typography variant="h6" fontWeight="bold">{formatCurrency(booking.room.pricePerNight * booking.numberOfNights)}</Typography>
                  </Box>
                )}

                {booking.service && (
                  <Box sx={{ mb: 2 }}>
                    <Typography variant="body2" color="text.secondary">{booking.service.name}</Typography>
                    <Typography variant="h6" fontWeight="bold">{formatCurrency(booking.service.price)}</Typography>
                  </Box>
                )}

                {booking.folioLines && booking.folioLines.filter((l: any) => l.lineType === 'CHARGE').length > 0 && (
                  <>
                    {booking.folioLines
                      .filter((l: any) => l.lineType === 'CHARGE')
                      .map((line: any, i: number) => {
                        const totalPrice = line.unitPrice * line.quantity;
                        const isPaid = line.amount > 0;
                        return (
                          <Box key={i} sx={{ mb: 1 }}>
                            <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                              <Typography variant="body2" color="text.secondary" noWrap sx={{ flex: 1 }}>{line.description}</Typography>
                              <Typography variant="body2" fontWeight="bold" sx={{ ml: 1 }}>+{formatCurrency(totalPrice)}</Typography>
                            </Box>
                            {isPaid && (
                              <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mt: 0.5 }}>
                                <Typography variant="caption" color="success.main" sx={{ fontWeight: 600 }}>Đã trả: {formatCurrency(line.amount)}</Typography>
                                {line.amount < totalPrice && (
                                  <Typography variant="caption" color="error.main" sx={{ fontWeight: 600 }}>Còn nợ: {formatCurrency(totalPrice - line.amount)}</Typography>
                                )}
                              </Box>
                            )}
                          </Box>
                        );
                      })}
                  </>
                )}

                <Divider sx={{ my: 2 }} />

                <Box sx={{ mb: 3 }}>
                  {booking.folioLines && booking.folioLines.length > 0 ? (
                    <>
                      <Box sx={{ mb: 2 }}>
                        <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 1 }}>
                          <Typography variant="body2" fontWeight="bold" color="text.secondary">Tổng cộng:</Typography>
                          <Typography variant="body1" fontWeight="bold">{formatCurrency(
                            booking.folioLines.reduce((sum: number, line: any) => sum + (line.unitPrice * line.quantity), 0)
                          )}</Typography>
                        </Box>
                      </Box>
                    </>
                  ) : (
                    <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 1 }}>
                      <Typography variant="body1" fontWeight="bold">Tổng:</Typography>
                      <Typography variant="h5" fontWeight="bold" color="primary">{formatCurrency(booking.totalAmount)}</Typography>
                    </Box>
                  )}
                </Box>

                <Box sx={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 1 }}>
                  <Button variant="outlined" size="small" onClick={handlePrint} startIcon={<PrintIcon />}>In</Button>
                  <Button variant="outlined" size="small" onClick={handleShare} startIcon={<ShareIcon />}>Chia sẻ</Button>
                </Box>
              </CardContent>
            </Card>
          </Box>
        </Box>
      </Container>

      {/* Share Dialog */}
      <Dialog open={shareDialogOpen} onClose={() => setShareDialogOpen(false)} maxWidth="sm" fullWidth>
        <DialogTitle>Chia sẻ</DialogTitle>
        <DialogContent>
          <Box sx={{ pt: 2 }}>
            <TextField fullWidth multiline rows={3} value={`Xem đặt phòng: ${window.location.href}\nMã: ${booking?.bookingCode}`} variant="outlined" disabled sx={{ mb: 2 }} />
            <Typography variant="body2" color="text.secondary">{copiedToClipboard ? '✅ Đã sao chép!' : 'Sao chép để chia sẻ'}</Typography>
          </Box>
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setShareDialogOpen(false)}>Đóng</Button>
          <Button onClick={handleCopyToClipboard} variant="contained" startIcon={<ContentCopy />} color={copiedToClipboard ? 'success' : 'primary'}>
            {copiedToClipboard ? 'Sao chép' : 'Sao chép'}
          </Button>
        </DialogActions>
      </Dialog>
    </>
  );
}
