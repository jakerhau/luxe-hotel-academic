package com.luxe.hotelbe;

import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import io.github.cdimascio.dotenv.Dotenv;
import org.springframework.cache.annotation.EnableCaching;
import org.springframework.context.annotation.Bean;
import org.springframework.scheduling.annotation.EnableScheduling;

import javax.sql.DataSource;

@SpringBootApplication(exclude = {
        org.springframework.boot.autoconfigure.security.servlet.SecurityAutoConfiguration.class,
        org.springframework.boot.autoconfigure.security.servlet.UserDetailsServiceAutoConfiguration.class
})
@EnableCaching
@EnableScheduling
public class LuxeHotelBeApplication {

    public static void main(String[] args) {
        // Load .env file only if it exists (for local development)
        // In Docker, environment variables are already set via docker-compose.yml
        try {
            Dotenv dotenv = Dotenv.configure()
                    .directory("./luxe-backend")
                    .filename(".env")
                    .ignoreIfMissing()
                    .ignoreIfMalformed()
                    .load();

            // Only set system properties if dotenv successfully loaded and values exist
            if (dotenv.get("URL_DATABASE") != null) {
                System.setProperty("URL_DATABASE", dotenv.get("URL_DATABASE"));
            }
            if (dotenv.get("USERNAME_DATABASE") != null) {
                System.setProperty("USERNAME_DATABASE", dotenv.get("USERNAME_DATABASE"));
            }
            if (dotenv.get("PASSWORD_DATABASE") != null) {
                System.setProperty("PASSWORD_DATABASE", dotenv.get("PASSWORD_DATABASE"));
            }
        } catch (Exception e) {
            System.out.println("Dotenv file not found or failed to load. Using environment variables from system/docker.");
        }
        
        System.setProperty("user.timezone", "Asia/Ho_Chi_Minh");

        SpringApplication.run(LuxeHotelBeApplication.class, args);
    }


    @Bean
    CommandLineRunner checkDatabaseConnection(DataSource dataSource) {
        return args -> {
            try {
                dataSource.getConnection().isValid(1000);
                System.out.println("Database connection is valid.");
            } catch (Exception e) {
                System.err.println("Failed to connect to the database: " + e.getMessage());
            }
        };
    }
}
