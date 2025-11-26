'use client';

import { Container, Typography, Box, Divider } from '@mui/material';
import TopPad from '@/components/layout/TopPad';

export default function PrivacyPage() {
  return (
    <Container maxWidth="md" sx={{ py: { xs: 4, md: 6 } }}>
      <TopPad />
      <Typography variant="h3" fontWeight="bold" gutterBottom>
        Chính Sách Bảo Mật
      </Typography>
      <Typography variant="body2" color="text.secondary" paragraph>
        Cập nhật lần cuối: {new Date().toLocaleDateString('vi-VN')}
      </Typography>

      <Divider sx={{ my: 3 }} />

      <Box sx={{ '& > *': { mb: 3 } }}>
        <Box>
          <Typography variant="h5" fontWeight="bold" gutterBottom>
            1. Thu Thập Thông Tin
          </Typography>
          <Typography variant="body1" paragraph>
            Chúng tôi thu thập thông tin cá nhân như tên, email, số điện thoại khi bạn đặt phòng hoặc đăng ký tài khoản.
          </Typography>
        </Box>

        <Box>
          <Typography variant="h5" fontWeight="bold" gutterBottom>
            2. Sử Dụng Thông Tin
          </Typography>
          <Typography variant="body1" paragraph>
            Thông tin của bạn được sử dụng để xử lý đặt phòng, cải thiện dịch vụ và liên lạc về các ưu đãi đặc biệt.
          </Typography>
        </Box>

        <Box>
          <Typography variant="h5" fontWeight="bold" gutterBottom>
            3. Bảo Mật Thông Tin
          </Typography>
          <Typography variant="body1" paragraph>
            Chúng tôi cam kết bảo vệ thông tin cá nhân của bạn bằng các biện pháp bảo mật tiên tiến.
          </Typography>
        </Box>

        <Box>
          <Typography variant="h5" fontWeight="bold" gutterBottom>
            4. Chia Sẻ Thông Tin
          </Typography>
          <Typography variant="body1" paragraph>
            Chúng tôi không chia sẻ thông tin cá nhân của bạn với bên thứ ba trừ khi được yêu cầu bởi pháp luật.
          </Typography>
        </Box>

        <Box>
          <Typography variant="h5" fontWeight="bold" gutterBottom>
            5. Quyền Của Bạn
          </Typography>
          <Typography variant="body1" paragraph>
            Bạn có quyền truy cập, chỉnh sửa hoặc xóa thông tin cá nhân của mình bất kỳ lúc nào.
          </Typography>
        </Box>
      </Box>
    </Container>
  );
}

