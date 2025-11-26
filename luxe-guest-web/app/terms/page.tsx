'use client';

import { Container, Typography, Box, Divider } from '@mui/material';
import TopPad from '@/components/layout/TopPad';

export default function TermsPage() {
  return (
    <Container maxWidth="md" sx={{ py: { xs: 4, md: 6 } }}>
      <TopPad />
      <Typography variant="h3" fontWeight="bold" gutterBottom>
        Điều Khoản Sử Dụng
      </Typography>
      <Typography variant="body2" color="text.secondary" paragraph>
        Cập nhật lần cuối: {new Date().toLocaleDateString('vi-VN')}
      </Typography>

      <Divider sx={{ my: 3 }} />

      <Box sx={{ '& > *': { mb: 3 } }}>
        <Box>
          <Typography variant="h5" fontWeight="bold" gutterBottom>
            1. Chấp Nhận Điều Khoản
          </Typography>
          <Typography variant="body1" paragraph>
            Bằng cách sử dụng dịch vụ của chúng tôi, bạn đồng ý với các điều khoản và điều kiện này.
          </Typography>
        </Box>

        <Box>
          <Typography variant="h5" fontWeight="bold" gutterBottom>
            2. Đặt Phòng
          </Typography>
          <Typography variant="body1" paragraph>
            Tất cả các đặt phòng phải tuân theo chính sách giá và tính sẵn có tại thời điểm đặt phòng.
          </Typography>
        </Box>

        <Box>
          <Typography variant="h5" fontWeight="bold" gutterBottom>
            3. Thanh Toán
          </Typography>
          <Typography variant="body1" paragraph>
            Thanh toán phải được thực hiện theo các phương thức thanh toán được chấp nhận.
          </Typography>
        </Box>

        <Box>
          <Typography variant="h5" fontWeight="bold" gutterBottom>
            4. Hủy & Hoàn Tiền
          </Typography>
          <Typography variant="body1" paragraph>
            Chính sách hủy phòng và hoàn tiền khác nhau tùy theo loại phòng và thời gian đặt.
          </Typography>
        </Box>

        <Box>
          <Typography variant="h5" fontWeight="bold" gutterBottom>
            5. Trách Nhiệm
          </Typography>
          <Typography variant="body1" paragraph>
            Khách hàng chịu trách nhiệm về tài sản và thiết bị trong phòng trong thời gian lưu trú.
          </Typography>
        </Box>
      </Box>
    </Container>
  );
}

