/*
 * This class handles all database operations related to USERS.
 * It includes CRUD operations, login verification, registration, 
 * duplicate email/username checking across USERS and ARTISTS tables,
 * as well as profile updates and account deletion.
 */
package dao;

import db.DBContext;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;
import model.Users;
import util.HashPwdUtil;

/**
 * @author Group 4
 */
public class UserDAO extends DBContext {

    // Retrieves all users from the USERS table (excluding password)
    public List<Users> getAll() {
        List<Users> list = new ArrayList<>();
        String query = "SELECT * FROM USERS";

        try {
            ResultSet rs = executeSelectQuery(query, null);

            while (rs.next()) {
                Users user = new Users();
                user.setUserId(rs.getInt("user_id"));
                user.setImg(rs.getString("img"));
                user.setName(rs.getString("name"));
                user.setEmail(rs.getString("email"));
                user.setPassword(null); // Do not expose passwords
                user.setUserName(rs.getString("user_name"));
                user.setRole(rs.getString("role"));

                list.add(user);
            }
            return list;
        } catch (SQLException ex) {
            Logger.getLogger(ArtistDAO.class.getName()).log(Level.SEVERE, null, ex);
        }

        return list;
    }

    // Retrieves a single user by their unique ID
    public Users getUserById(int userId) {
        Users user = null;
        String sql = "SELECT * FROM USERS WHERE user_id = ?";

        try {
            Object[] params = {userId};
            ResultSet rs = this.executeSelectQuery(sql, params);

            if (rs.next()) {
                user = new Users();
                user.setUserId(rs.getInt("user_id"));
                user.setImg(rs.getString("img"));
                user.setName(rs.getString("name"));
                user.setEmail(rs.getString("email"));
                user.setPassword(null); // Hide password
                user.setUserName(rs.getString("user_name"));
                user.setRole(rs.getString("role"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return user;
    }

    // Verifies login credentials by checking username and password
    public Users getUserByUsername(String username, String password) {
        String sql = "SELECT * FROM Users WHERE user_name = ? AND password = ?";
        try ( PreparedStatement pstmt = this.getConnection().prepareStatement(sql)) {
            pstmt.setString(1, username);
            pstmt.setString(2, password);
            try ( ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    Users user = new Users();
                    user.setName(rs.getString("name"));
                    user.setUserId(rs.getInt("user_id"));
                    user.setUserName(rs.getString("user_name"));
                    user.setEmail(rs.getString("email"));
                    user.setImg(rs.getString("img"));
                    user.setRole(rs.getString("role"));
                    return user;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace(); // Log SQL errors
        }
        return null;
    }

    // Checks if an email already exists in USERS or ARTISTS table
    public static boolean isEmailExists(String mail) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            DBContext dbContext = new DBContext();
            conn = dbContext.getConnection();

            // Return true if DB connection fails (prevent registration)
            if (conn == null) {
                Logger.getLogger(UserDAO.class.getName()).log(Level.SEVERE, "Database connection is null. Cannot check for email existence.");
                return true;
            }

            // Check email existence in both USERS and ARTISTS using UNION ALL
            String sql = "SELECT email FROM USERS WHERE email = ? "
                    + "UNION ALL "
                    + "SELECT email FROM ARTISTS WHERE email = ?";

            ps = conn.prepareStatement(sql);
            ps.setString(1, mail);
            ps.setString(2, mail);

            rs = ps.executeQuery();

            // Return true if email exists in any table
            return rs.next();

        } catch (SQLException ex) {
            Logger.getLogger(UserDAO.class.getName()).log(Level.SEVERE, "SQL Exception while checking email existence.", ex);
        } finally {
            // Close resources to avoid leaks
            try {
                if (rs != null) {
                    rs.close();
                }
                if (ps != null) {
                    ps.close();
                }
                if (conn != null) {
                    conn.close();
                }
            } catch (SQLException ex) {
                Logger.getLogger(UserDAO.class.getName()).log(Level.SEVERE, "Failed to close database resources.", ex);
            }
        }
        // Return false if not found or error occurred
        return false;
    }

    // Registers a new user by hashing the password and inserting into USERS table
    public boolean register(Users user) {
        try {
            // Generate next user_id manually (increment MAX ID)
            String getNextID = "SELECT ISNULL(MAX(user_id), 0) + 1 FROM USERS";
            PreparedStatement ps = this.getConnection().prepareStatement(getNextID);
            ResultSet rs = ps.executeQuery();
            int nextId = 1;
            if (rs.next()) {
                nextId = rs.getInt(1);
            }

            // Hash the password using MD5 before storing
            String hashPwd = HashPwdUtil.hashMd5(user.getPassword());

            String sql = "INSERT INTO Users (user_id, img, name, email, password, user_name, role) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?)";
            Object[] params = {
                nextId,
                null, // Default image
                user.getName(),
                user.getEmail(),
                hashPwd,
                user.getUserName(),
                user.getRole()
            };

            int rows = this.executeQuery(sql, params);
            return rows > 0;
        } catch (SQLException ex) {
            Logger.getLogger(UserDAO.class.getName()).log(Level.SEVERE, null, ex);
        }
        return false;
    }

    // Checks if a username already exists in USERS or ARTISTS table
    public static boolean isUsernameExists(String username) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            DBContext dbContext = new DBContext();
            conn = dbContext.getConnection();

            // Return true if DB connection fails (prevent registration)
            if (conn == null) {
                Logger.getLogger(UserDAO.class.getName()).log(Level.SEVERE, "Database connection is null. Cannot check for username existence.");
                return true;
            }

            // Check username in both USERS and ARTISTS
            String sql = "SELECT user_name FROM USERS WHERE user_name = ? "
                    + "UNION ALL "
                    + "SELECT user_name FROM ARTISTS WHERE user_name = ?";

            ps = conn.prepareStatement(sql);
            ps.setString(1, username);
            ps.setString(2, username);

            rs = ps.executeQuery();

            // Return true if username exists
            return rs.next();

        } catch (SQLException ex) {
            Logger.getLogger(UserDAO.class.getName()).log(Level.SEVERE, "SQL Exception while checking username existence.", ex);
        } finally {
            // Close all resources
            try {
                if (rs != null) {
                    rs.close();
                }
                if (ps != null) {
                    ps.close();
                }
                if (conn != null) {
                    conn.close();
                }
            } catch (SQLException ex) {
                Logger.getLogger(UserDAO.class.getName()).log(Level.SEVERE, "Failed to close database resources.", ex);
            }
        }
        // Return false if not found or error
        return false;
    }

    // Updates user profile image and name by user ID
    public boolean updateProfile(String avatarUrl, String name, int userId) throws SQLException {
        String sql = "UPDATE USERS SET img = ?, name = ? WHERE user_id = ?";
        try ( Connection conn = DBContext.getConnection();  PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, avatarUrl);
            ps.setString(2, name);
            ps.setInt(3, userId);
            return ps.executeUpdate() > 0;
        }
    }

    // Deletes a user by their ID
    public void deleteUser(int userId) {
        String sql = "DELETE FROM USERS WHERE user_id = ?";
        try {
            PreparedStatement ps = this.getConnection().prepareStatement(sql);
            ps.setInt(1, userId);
            ps.executeUpdate();
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
    }

    // Verifies password (hashed) before allowing account deletion
    public boolean checkForDeleteAccount(String password) {
        boolean check = false;
        String pass = util.HashPwdUtil.hashMd5(password);
        String sql = "SELECT * FROM USERS WHERE password = ?";
        try {
            PreparedStatement ps = this.getConnection().prepareStatement(sql);
            ps.setString(1, pass);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                check = true;
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
        return check;
    }
}
