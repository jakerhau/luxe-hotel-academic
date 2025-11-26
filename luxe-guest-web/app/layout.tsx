import type { Metadata } from "next";
import { Inter } from "next/font/google";
import "./globals.css";
import { AppRouterCacheProvider } from '@mui/material-nextjs/v14-appRouter';
import { ThemeProvider } from '@mui/material/styles';
import CssBaseline from '@mui/material/CssBaseline';
import { Box } from '@mui/material';
import { theme } from '@/lib/theme';
import DesktopNav from '@/components/layout/DesktopNav';
import MobileBottomNav from '@/components/layout/MobileBottomNav';
import MobileTopBar from '@/components/layout/MobileTopBar';
import Footer from '@/components/layout/Footer';

const inter = Inter({ subsets: ["latin"] });

export const metadata: Metadata = {
  title: "Luxe Hotel - Luxury Accommodation",
  description: "Experience unparalleled luxury and comfort at Luxe Hotel",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body className={inter.className}>
        <AppRouterCacheProvider>
          <ThemeProvider theme={theme}>
            <CssBaseline />
            
            {/* Desktop Navigation */}
            <Box sx={{ display: { xs: 'none', md: 'block' } }}>
              <DesktopNav />
            </Box>

            {/* Mobile Top Bar */}
            <MobileTopBar />

            {/* Main Content */}
            <Box
              component="main"
              sx={{
                minHeight: '100vh',
                pb: { xs: 8, md: 0 },
                display: 'flex',
                flexDirection: 'column',
              }}
            >
              <Box sx={{ flex: 1 }}>
                {children}
              </Box>
              
              {/* Footer - Only on Desktop */}
              <Footer />
            </Box>

            {/* Mobile Bottom Navigation */}
            <MobileBottomNav />
          </ThemeProvider>
        </AppRouterCacheProvider>
      </body>
    </html>
  );
}
