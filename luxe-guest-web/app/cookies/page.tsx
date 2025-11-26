'use client';

import { Container, Typography, Box, Divider } from '@mui/material';
import TopPad from '@/components/layout/TopPad';

export default function CookiesPage() {
  return (
    <Container maxWidth="md" sx={{ py: { xs: 4, md: 6 } }}>
      <TopPad />
      <Typography variant="h3" fontWeight="bold" gutterBottom>
        Chính Sách Cookie
      </Typography>
      <Typography variant="body2" color="text.secondary" paragraph>
        Cập nhật lần cuối: {new Date().toLocaleDateString('vi-VN')}
      </Typography>

      <Divider sx={{ my: 3 }} />

      <Box sx={{ '& > *': { mb: 3 } }}>
        <Box>
          <Typography variant="h5" fontWeight="bold" gutterBottom>
            1. Cookie Là Gì?
          </Typography>
          <Typography variant="body1" paragraph>
            Cookies là các tệp văn bản nhỏ được lưu trữ trên thiết bị của bạn khi bạn truy cập trang web của chúng tôi.
          </Typography>
        </Box>

        <Box>
          <Typography variant="h5" fontWeight="bold" gutterBottom>
            2. Cách Chúng Tôi Sử Dụng Cookies
          </Typography>
          <Typography variant="body1" paragraph>
            Chúng tôi sử dụng cookies để cải thiện trải nghiệm người dùng, phân tích lưu lượng truy cập và cá nhân hóa nội dung.
          </Typography>
        </Box>

        <Box>
          <Typography variant="h5" fontWeight="bold" gutterBottom>
            3. Loại Cookies Chúng Tôi Sử Dụng
          </Typography>
          <Typography variant="body1" paragraph>
            - Cookies cần thiết: Giúp trang web hoạt động bình thường<br />
            - Cookies phân tích: Giúp chúng tôi hiểu cách người dùng tương tác với trang web<br />
            - Cookies tiếp thị: Được sử dụng để hiển thị quảng cáo phù hợp
          </Typography>
        </Box>

        <Box>
          <Typography variant="h5" fontWeight="bold" gutterBottom>
            4. Quản Lý Cookies
          </Typography>
          <Typography variant="body1" paragraph>
            Bạn có thể quản lý hoặc xóa cookies thông qua cài đặt trình duyệt của mình.
          </Typography>
        </Box>

        <Box>
          <Typography variant="h5" fontWeight="bold" gutterBottom>
            5. Thay Đổi Chính Sách
          </Typography>
          <Typography variant="body1" paragraph>
            Chúng tôi có thể cập nhật chính sách cookie này theo thời gian. Vui lòng kiểm tra thường xuyên.
          </Typography>
        </Box>
      </Box>
    </Container>
  );
}

