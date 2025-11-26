package com.luxe.hotelbe.util;

import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.jwt.Jwt;

/**
 * SecurityUtil - Utility class to extract current authenticated user information
 * from Spring Security context
 */
public class SecurityUtil {
    
    /**
     * Get current authenticated user ID from JWT claims
     * @return User ID or null if not authenticated
     */
    public static Long getCurrentUserId() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        
        if (authentication == null || !authentication.isAuthenticated()) {
            return null;
        }
        
        Object principal = authentication.getPrincipal();
        
        if (principal instanceof Jwt jwt) {
            Object userIdClaim = jwt.getClaims().get("userId");
            if (userIdClaim != null) {
                return Long.valueOf(userIdClaim.toString());
            }
        }
        
        return null;
    }
    
    /**
     * Get current authenticated user email from JWT claims
     * @return User email or null if not authenticated
     */
    public static String getCurrentUserEmail() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        
        if (authentication == null || !authentication.isAuthenticated()) {
            return null;
        }
        
        Object principal = authentication.getPrincipal();
        
        if (principal instanceof Jwt jwt) {
            Object emailClaim = jwt.getClaims().get("email");
            if (emailClaim != null) {
                return emailClaim.toString();
            }
        }
        
        return null;
    }
    
    /**
     * Check if current user is authenticated
     * @return true if authenticated, false otherwise
     */
    public static boolean isAuthenticated() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        return authentication != null && authentication.isAuthenticated();
    }
}

