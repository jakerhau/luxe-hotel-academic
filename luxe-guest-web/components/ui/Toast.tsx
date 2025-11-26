// ============================================
// LUXE GUEST WEB - Toast Component
// ============================================

'use client';

import React, { useState, useEffect } from 'react';
import {
  Box,
  Typography,
  Button,
  LinearProgress,
  IconButton,
  useTheme,
  useMediaQuery,
} from '@mui/material';
import {
  CheckCircle as SuccessIcon,
  Error as ErrorIcon,
  Warning as WarningIcon,
  Info as InfoIcon,
  Close as CloseIcon,
} from '@mui/icons-material';

export interface ToastProps {
  open: boolean;
  onClose: () => void;
  title: string;
  message?: string;
  type?: 'success' | 'error' | 'warning' | 'info';
  duration?: number; // in seconds
  showProgress?: boolean;
  showCountdown?: boolean;
  actions?: {
    primary?: {
      label: string;
      onClick: () => void;
      variant?: 'contained' | 'outlined' | 'text';
    };
    secondary?: {
      label: string;
      onClick: () => void;
      variant?: 'contained' | 'outlined' | 'text';
    };
  };
  position?: 'bottom-right' | 'bottom-left' | 'top-right' | 'top-left' | 'center' | 'top' | 'bottom';
  maxWidth?: number;
  autoClose?: boolean;
}

const Toast: React.FC<ToastProps> = ({
  open,
  onClose,
  title,
  message,
  type = 'success',
  duration = 4,
  showProgress = true,
  showCountdown = true,
  actions,
  position = 'bottom-right',
  maxWidth = 400,
  autoClose = true,
}) => {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));
  const [countdown, setCountdown] = useState(duration);
  const [progress, setProgress] = useState(0);
  const [isPaused, setIsPaused] = useState(false);

  // Get icon and color based on type
  const getIconAndColor = () => {
    switch (type) {
      case 'success':
        return {
          icon: <SuccessIcon sx={{ fontSize: 20, color: 'success.main' }} />,
          color: 'success.main',
          bgColor: 'success.50',
          borderColor: 'success.main',
        };
      case 'error':
        return {
          icon: <ErrorIcon sx={{ fontSize: 20, color: 'error.main' }} />,
          color: 'error.main',
          bgColor: 'error.50',
          borderColor: 'error.main',
        };
      case 'warning':
        return {
          icon: <WarningIcon sx={{ fontSize: 20, color: 'warning.main' }} />,
          color: 'warning.main',
          bgColor: 'warning.50',
          borderColor: 'warning.main',
        };
      case 'info':
        return {
          icon: <InfoIcon sx={{ fontSize: 20, color: 'info.main' }} />,
          color: 'info.main',
          bgColor: 'info.50',
          borderColor: 'info.main',
        };
      default:
        return {
          icon: <SuccessIcon sx={{ fontSize: 20, color: 'success.main' }} />,
          color: 'success.main',
          bgColor: 'success.50',
          borderColor: 'success.main',
        };
    }
  };

  const { icon, color, bgColor, borderColor } = getIconAndColor();

  // Get position styles with responsive behavior
  const getPositionStyles = () => {
    // Mobile responsive behavior
    if (isMobile) {
      switch (position) {
        case 'top-right':
        case 'top-left':
        case 'top':
          return {
            position: 'fixed' as const,
            top: 20,
            left: '50%',
            transform: 'translateX(-50%)',
            width: 'calc(100% - 32px)',
            maxWidth: 400,
          };
        case 'bottom-right':
        case 'bottom-left':
        case 'bottom':
        default:
          return {
            position: 'fixed' as const,
            bottom: 20,
            left: '50%',
            transform: 'translateX(-50%)',
            width: 'calc(100% - 32px)',
            maxWidth: 400,
          };
        case 'center':
          return {
            position: 'fixed' as const,
            top: '50%',
            left: '50%',
            transform: 'translate(-50%, -50%)',
            width: 'calc(100% - 32px)',
            maxWidth: 400,
          };
      }
    }

    // Desktop behavior
    switch (position) {
      case 'bottom-right':
        return {
          position: 'fixed' as const,
          bottom: 20,
          right: 20,
        };
      case 'bottom-left':
        return {
          position: 'fixed' as const,
          bottom: 20,
          left: 20,
        };
      case 'top-right':
        return {
          position: 'fixed' as const,
          top: 20,
          right: 20,
        };
      case 'top-left':
        return {
          position: 'fixed' as const,
          top: 20,
          left: 20,
        };
      case 'top':
        return {
          position: 'fixed' as const,
          top: 20,
          left: '50%',
          transform: 'translateX(-50%)',
        };
      case 'bottom':
        return {
          position: 'fixed' as const,
          bottom: 20,
          left: '50%',
          transform: 'translateX(-50%)',
        };
      case 'center':
        return {
          position: 'fixed' as const,
          top: '50%',
          left: '50%',
          transform: 'translate(-50%, -50%)',
        };
      default:
        return {
          position: 'fixed' as const,
          bottom: 20,
          right: 20,
        };
    }
  };

  // Countdown effect with pause support
  useEffect(() => {
    if (open && autoClose && countdown > 0 && !isPaused) {
      const timer = setTimeout(() => {
        setCountdown(countdown - 1);
      }, 1000);
      return () => clearTimeout(timer);
    } else if (open && autoClose && countdown === 0) {
      onClose();
      setCountdown(duration);
      setProgress(0);
    }
  }, [open, countdown, duration, autoClose, onClose, isPaused]);

  // Progress effect - smooth animation using requestAnimationFrame with pause support
  useEffect(() => {
    if (open && autoClose && !isPaused) {
      const startTime = Date.now() - (progress / 100) * duration * 1000; // Resume from current progress
      const totalDuration = duration * 1000; // Convert to milliseconds
      let animationFrameId: number;
      
      const updateProgress = () => {
        const elapsed = Date.now() - startTime;
        const progressPercent = Math.min((elapsed / totalDuration) * 100, 100);
        setProgress(progressPercent);
        
        if (progressPercent < 100) {
          animationFrameId = requestAnimationFrame(updateProgress);
        }
      };
      
      animationFrameId = requestAnimationFrame(updateProgress);
      
      return () => {
        if (animationFrameId) {
          cancelAnimationFrame(animationFrameId);
        }
      };
    }
  }, [open, duration, autoClose, isPaused, progress]);

  // Reset when opening
  useEffect(() => {
    if (open) {
      setCountdown(duration);
      setProgress(0);
    }
  }, [open, duration]);

  if (!open) return null;

  return (
    <Box
      onMouseEnter={() => setIsPaused(true)}
      onMouseLeave={() => setIsPaused(false)}
      sx={{
        ...getPositionStyles(),
        zIndex: theme.zIndex.snackbar,
        maxWidth,
        width: '100%',
        bgcolor: 'white',
        borderRadius: 2,
        boxShadow: 3,
        border: `1px solid ${theme.palette[type].main}`,
        overflow: 'hidden',
        animation: 'slideIn 0.3s ease-out',
        transition: 'transform 0.2s ease, box-shadow 0.2s ease',
        '&:hover': {
          transform: isMobile 
            ? 'translateX(-50%) translateY(0) scale(1.02)'
            : 'translateY(0) scale(1.02)',
          boxShadow: 4,
        },
        '@keyframes slideIn': {
          from: {
            opacity: 0,
            transform: isMobile 
              ? (position === 'top' || position === 'top-right' || position === 'top-left'
                  ? 'translateX(-50%) translateY(-100%)' 
                  : 'translateX(-50%) translateY(100%)')
              : (position === 'bottom-right' || position === 'bottom-left' 
                  ? 'translateY(100%)' 
                  : position === 'top-right' || position === 'top-left'
                  ? 'translateY(-100%)'
                  : 'scale(0.8)'),
          },
          to: {
            opacity: 1,
            transform: isMobile 
              ? 'translateX(-50%) translateY(0)'
              : 'translateY(0) scale(1)',
          },
        },
      }}
    >
      {/* Header */}
      <Box sx={{ p: { xs: 1.5, md: 2 }, pb: message ? { xs: 1, md: 1 } : { xs: 1.5, md: 2 } }}>
        <Box sx={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <Box sx={{ display: 'flex', alignItems: 'center', gap: { xs: 1, md: 1.5 } }}>
            <Box
              sx={{
                width: { xs: 28, md: 32 },
                height: { xs: 28, md: 32 },
                borderRadius: '50%',
                bgcolor: bgColor,
                border: `2px solid ${borderColor}`,
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              {React.cloneElement(icon, { sx: { fontSize: { xs: 16, md: 20 } } })}
            </Box>
            <Box sx={{ flex: 1 }}>
              <Typography 
                variant={isMobile ? "body1" : "subtitle1"} 
                fontWeight={600} 
                color={color}
                sx={{ fontSize: { xs: '0.875rem', md: '1rem' } }}
              >
                {title}
              </Typography>
              {message && (
                <Typography 
                  variant="body2" 
                  color="text.secondary" 
                  sx={{ 
                    mt: 0.5,
                    fontSize: { xs: '0.75rem', md: '0.875rem' },
                    lineHeight: { xs: 1.3, md: 1.4 }
                  }}
                >
                  {message}
                </Typography>
              )}
            </Box>
          </Box>
          <IconButton
            size="small"
            onClick={(e) => {
              e.preventDefault();
              e.stopPropagation();
              onClose();
            }}
            sx={{ 
              color: 'text.secondary',
              '&:hover': { bgcolor: 'grey.100' },
              ml: 1
            }}
          >
            <CloseIcon fontSize="small" />
          </IconButton>
        </Box>
      </Box>

      {/* Countdown */}
      {showCountdown && autoClose && (
        <Box sx={{ px: { xs: 1.5, md: 2 }, pb: 1 }}>
          <Typography 
            variant="caption" 
            color="text.secondary"
            sx={{ fontSize: { xs: '0.7rem', md: '0.75rem' } }}
          >
            Tự động đóng sau {countdown} giây
          </Typography>
        </Box>
      )}

      {/* Actions */}
      {actions && (
        <Box sx={{ 
          px: { xs: 1.5, md: 2 }, 
          pb: { xs: 1.5, md: 2 }, 
          display: 'flex', 
          gap: { xs: 0.5, md: 1 }, 
          justifyContent: 'flex-end',
          flexDirection: { xs: 'column', sm: 'row' }
        }}>
          {actions.secondary && (
            <Button
              size="small"
              variant={actions.secondary.variant || 'outlined'}
              onClick={(e) => {
                e.preventDefault();
                e.stopPropagation();
                actions.secondary!.onClick();
              }}
              sx={{ 
                minWidth: { xs: '100%', sm: 60 },
                fontSize: { xs: '0.75rem', md: '0.875rem' },
                py: { xs: 0.75, md: 0.5 }
              }}
            >
              {actions.secondary.label}
            </Button>
          )}
          {actions.primary && (
            <Button
              size="small"
              variant={actions.primary.variant || 'contained'}
              onClick={(e) => {
                e.preventDefault();
                e.stopPropagation();
                actions.primary!.onClick();
              }}
              sx={{ 
                minWidth: { xs: '100%', sm: 60 },
                fontSize: { xs: '0.75rem', md: '0.875rem' },
                py: { xs: 0.75, md: 0.5 }
              }}
            >
              {actions.primary.label}
            </Button>
          )}
        </Box>
      )}

      {/* Progress Bar */}
      {showProgress && autoClose && (
        <Box sx={{ position: 'relative', height: 4 }}>
          <LinearProgress
            variant="determinate"
            value={progress}
            sx={{
              height: 4,
              bgcolor: 'grey.200',
              '& .MuiLinearProgress-bar': {
                backgroundColor: color,
                transition: isPaused ? 'none' : 'transform 0.1s linear',
              },
            }}
          />
          {isPaused && (
            <Box
              sx={{
                position: 'absolute',
                top: 0,
                left: 0,
                right: 0,
                height: 4,
                bgcolor: 'rgba(0, 0, 0, 0.1)',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <Typography
                variant="caption"
                sx={{
                  fontSize: '0.5rem',
                  color: 'white',
                  textShadow: '0 0 2px rgba(0,0,0,0.5)',
                  fontWeight: 600,
                }}
              >
                PAUSED
              </Typography>
            </Box>
          )}
        </Box>
      )}
    </Box>
  );
};

export default Toast;
