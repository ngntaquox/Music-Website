/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package util;

import java.util.regex.Pattern;

/**
 * Utility class for handling pagination configuration across the application.
 *
 * This class defines constants related to pagination behavior, such as how many
 * items should be displayed per page.
 *
 * @author Group 4 - SE1902 10/06/2025
 */
public class ValidationUtil {

    private static final String EMAIL_REGEX = "^[a-zA-Z][a-zA-Z0-9_.]*[a-zA-Z0-9]@gmail\\.com$";
    private static final String USERNAME_REGEX = "^[a-z][a-z0-9_.]*[a-z0-9]$";

    public static boolean isValidEmail(String email) {
        if (email == null) {
            return false;
        }
        // Sử dụng Pattern.matches() để kiểm tra email với regex
        return Pattern.matches(EMAIL_REGEX, email);
    }

    public static boolean isValidUsername(String username) {
        if (username == null) {
            return false;
        }
        // Sử dụng Pattern.matches() để kiểm tra email với regex
        return Pattern.matches(USERNAME_REGEX, username);
    }
}
