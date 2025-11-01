package util;

import dao.UserDAO;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Utility class for hashing passwords using the MD5 algorithm. Note: MD5 is not
 * recommended for secure password hashing in production systems. Consider using
 * BCrypt or Argon2 instead for better security.
 *
 * @author Group 4 - SE1902 10/06/2025
 */
public class HashPwdUtil {

    /**
     * Hashes a raw input string (e.g., password) using the MD5 algorithm.
     *
     * @param raw the raw input string to be hashed
     * @return the hashed string in hexadecimal format; empty string if hashing
     * fails
     */
    public static String hashMd5(String raw) {
        try {
            // Create an instance of MessageDigest with MD5 algorithm
            MessageDigest md = MessageDigest.getInstance("MD5");

            // Generate the hash bytes from the input string
            byte[] mess = md.digest(raw.getBytes());

            // Convert byte array to hexadecimal string
            StringBuilder sb = new StringBuilder();
            for (byte b : mess) {
                sb.append(String.format("%02x", b));
            }

            return sb.toString();

        } catch (NoSuchAlgorithmException ex) {
            // Log error if MD5 algorithm is not available
            Logger.getLogger(UserDAO.class.getName()).log(Level.SEVERE, null, ex);
            return "";
        }
    }
}
