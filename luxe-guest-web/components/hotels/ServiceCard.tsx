// ============================================
// HOTEL SERVICE CARD COMPONENT
// Reusable service card for hotel services
// ============================================

import React from 'react';
import {
  Card,
  CardContent,
  Box,
  Typography,
  Chip,
} from '@mui/material';

interface ServiceInfo {
  id: number;
  name: string;
  description?: string;
  coverImage?: string;
  status?: string;
  price?: number;
  pricingModel?: string;
  maxCapacity?: number;
  bookingDiscount?: number;
}

interface ServiceCardProps {
  service: ServiceInfo;
  showDiscount?: boolean;
}

// Helper function to translate status
const translateStatus = (status?: string): string => {
  switch (status) {
    case 'AVAILABLE':
      return 'Có sẵn';
    case 'FULL':
      return 'Hết chỗ';
    case 'DISABLED':
      return 'Tạm ngưng';
    default:
      return status || '';
  }
};

export default function ServiceCard({ service, showDiscount = true }: ServiceCardProps) {
  return (
    <Card sx={{ 
      height: '100%',
      display: 'flex',
      flexDirection: 'column',
      border: service.status === 'AVAILABLE' ? '1px solid' : undefined,
      borderColor: service.status === 'AVAILABLE' ? 'success.main' : undefined,
      opacity: service.status === 'DISABLED' ? 0.6 : 1,
      '&:hover': {
        boxShadow: 4,
      }
    }}>
      {/* Service Image */}
      {service.coverImage && (
        <Box sx={{
          height: 160,
          position: 'relative',
          bgcolor: 'grey.200'
        }}>
          <Box
            component="img"
            src={service.coverImage}
            alt={service.name}
            sx={{
              width: '100%',
              height: '100%',
              objectFit: 'cover',
            }}
          />
          {showDiscount && service.bookingDiscount && service.bookingDiscount > 0 && (
            <Chip
              label={`Giảm ${service.bookingDiscount.toFixed(0)}%`}
              size="small"
              color="warning"
              sx={{
                position: 'absolute',
                top: 12,
                right: 12,
                bgcolor: 'rgba(255, 152, 0, 0.9)',
                color: 'white',
                fontWeight: 'bold',
              }}
            />
          )}
        </Box>
      )}

      <CardContent sx={{ flexGrow: 1, display: 'flex', flexDirection: 'column', p: 2 }}>
        {/* Service Name */}
        <Box sx={{ mb: 1, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <Typography variant="h6" fontWeight="bold">
                {service.name}
            </Typography>
            <Chip 
                label={translateStatus(service.status)} 
                size="small" 
                color={
                    service.status === 'AVAILABLE' ? 'success' : 
                    service.status === 'FULL' ? 'warning' : 
                    'default'
                } 
            />
        </Box>

        {service.description && (
          <Typography variant="body2" color="text.secondary" sx={{ mb: 2, flexGrow: 1 }}>
            {service.description}
          </Typography>
        )}

        <Box sx={{ mt: 'auto' }}>
          {/* Pricing Model + Price */}
          {service.price && (
            <Box sx={{ mb: 0.5 }}>
              <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                <Typography variant="h5" fontWeight="bold" color="primary">
                  {service.price.toLocaleString('vi-VN')} {service.pricingModel}
                    <Typography component="span" variant="body2" color="text.secondary" sx={{ ml: 0.5 }}>
                      / người
                    </Typography>
                </Typography>
              </Box>
            </Box>
          )}
          {service.maxCapacity && (
            <Typography variant="caption" color="text.secondary" sx={{ display: 'block' }}>
              Sức chứa tối đa: {service.maxCapacity} người
            </Typography>
          )}
        </Box>
      </CardContent>
    </Card>
  );
}
