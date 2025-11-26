// ============================================
// LUXE GUEST WEB - Colored Top Padding Bar (Desktop)
// ============================================

'use client';

import React from 'react';
import { Box } from '@mui/material';

interface TopPadProps {
  color?: string; // MUI color value or CSS color; if undefined uses CSS var --top-pad-color with white fallback
  heightPx?: number; // Override height in px; defaults to 72 to match layout pt on desktop
}

export default function TopPad({ color, heightPx = 80 }: TopPadProps) {
  return (
    <Box
      sx={{
        display: { xs: 'none', md: 'block' },
        height: `${heightPx}px`,
        bgcolor: color ?? 'var(--top-pad-color, transparent)',
        width: '100%',
      }}
    />
  );
}


