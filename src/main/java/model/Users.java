package model;

/**
 * Represents a user in the music platform system. A user can have different
 * roles such as regular user or admin, and is identified by email/username
 * credentials.
 *
 * @author Group 4 - SE1902 10/06/2025
 */
public class Users {

    // Unique identifier for the user
    private int userId;

    // URL or path to the user's profile image
    private String img;

    // Full name of the user
    private String name;

    // User's email address (used for login and communication)
    private String email;

    // User's password (should be securely hashed in production)
    private String password;

    // Display name or login username
    private String userName;

    // Role of the user (e.g., "user", "admin", etc.)
    private String role;

    /**
     * Default constructor
     */
    public Users() {
    }

    /**
     * Constructor with minimal fields used for quick access or listings.
     *
     * @param userId ID of the user
     * @param name Name of the user
     * @param img Profile image path
     */
    public Users(int userId, String name, String img) {
        this.userId = userId;
        this.name = name;
        this.img = img;
    }

    /**
     * Full constructor with all user details.
     *
     * @param userId ID of the user
     * @param img Profile image
     * @param name Full name
     * @param email Email address
     * @param password Password (plaintext or hashed)
     * @param userName Login or display username
     * @param role Role in the system (e.g., admin, user)
     */
    public Users(int userId, String img, String name, String email, String password, String userName, String role) {
        this.userId = userId;
        this.img = img;
        this.name = name;
        this.email = email;
        this.password = password;
        this.userName = userName;
        this.role = role;
    }

    // ----------------- Getters and Setters -----------------
    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getImg() {
        return img;
    }

    public void setImg(String img) {
        this.img = img;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getUserName() {
        return userName;
    }

    public void setUserName(String userName) {
        this.userName = userName;
    }

    public String getRole() {
        return role;
    }

    public void setRole(String role) {
        this.role = role;
    }
}
