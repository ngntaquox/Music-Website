package model;

/**
 * Represents an artist in the music system. Contains personal details and
 * metadata about their tracks and albums.
 *
 * @author Group 4 - SE1902 10/06/2025
 */
public class Artists {

    // Unique ID for the artist
    private int artistId;

    // URL or path to the artist's profile image
    private String img;

    // Display name of the artist
    private String name;

    // Email used for artist login/account
    private String email;

    // Encrypted password (should be stored hashed)
    private String password;

    // Unique username or handle for the artist
    private String userName;

    // Total number of tracks this artist has uploaded
    private int trackTotal;

    // Total number of albums created by the artist
    private int albumTotal;

    /**
     * Default constructor
     */
    public Artists() {
    }

    /**
     * Constructor with basic ID and name.
     */
    public Artists(int artistId, String name) {
        this.artistId = artistId;
        this.name = name;
    }

    /**
     * Constructor with ID, name, and profile image.
     */
    public Artists(int artistId, String name, String img) {
        this.img = img;
        this.artistId = artistId;
        this.name = name;
    }

    /**
     * Full constructor with all details including stats.
     */
    public Artists(int artistId, String img, String name, String email, String password, String userName, int trackTotal, int albumTotal) {
        this.artistId = artistId;
        this.img = img;
        this.name = name;
        this.email = email;
        this.password = password;
        this.userName = userName;
        this.trackTotal = trackTotal;
        this.albumTotal = albumTotal;
    }

    /**
     * Constructor with personal details, excluding stats.
     */
    public Artists(int artistId, String img, String name, String email, String password, String userName) {
        this.artistId = artistId;
        this.img = img;
        this.name = name;
        this.email = email;
        this.password = password;
        this.userName = userName;
    }

    // ---------- Getters and Setters ----------
    public int getArtistId() {
        return artistId;
    }

    public void setArtistId(int artistId) {
        this.artistId = artistId;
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

    public int getTrackTotal() {
        return trackTotal;
    }

    public void setTrackTotal(int trackTotal) {
        this.trackTotal = trackTotal;
    }

    public int getAlbumTotal() {
        return albumTotal;
    }

    public void setAlbumTotal(int albumTotal) {
        this.albumTotal = albumTotal;
    }

    /**
     * Custom string representation for debugging/logging.
     */
    @Override
    public String toString() {
        return "Artist{"
                + "artistId=" + artistId
                + ", img='" + img + '\''
                + ", name='" + name + '\''
                + ", email='" + email + '\''
                + ", password='" + password + '\''
                + ", userName='" + userName + '\''
                + ", trackTotal=" + trackTotal
                + ", albumTotal=" + albumTotal
                + '}';
    }
}
