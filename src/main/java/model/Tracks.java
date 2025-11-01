package model;

import java.util.Date;

/**
 * Represents a music track uploaded by an artist. A track includes metadata
 * such as image, file path, duration, views, and associations to artist, album,
 * and rating.
 *
 * @author Group 4 - SE1902 10/06/2025
 */
public class Tracks {

    // Unique identifier for the track
    private int trackId;

    // URL or path to the track's image or thumbnail
    private String img;

    // Name/title of the track
    private String name;

    // The date the track was uploaded
    private Date uploadDate;

    // File path to the audio file
    private String filePath;

    // Number of times the track has been played or viewed
    private int viewCount;

    // Duration of the track (e.g., "03:45")
    private String duration;

    // Artist who owns or uploaded the track
    private Artists artist;

    // Album that contains this track (if any)
    private Albums album;

    // Rating given to this track (optional)
    private Rating rating;

    /**
     * Default constructor initializes associated objects
     */
    public Tracks() {
        this.artist = new Artists();
        this.album = new Albums();
        this.rating = new Rating();
    }

    /**
     * Constructor for creating a minimal track (for upload or preview).
     *
     * @param name Track name
     * @param artist Associated artist
     * @param filePath File path to the audio file
     */
    public Tracks(String name, Artists artist, String filePath) {
        this.name = name;
        this.artist = artist;
        this.filePath = filePath;
    }

    /**
     * Full constructor with all fields.
     *
     * @param trackId Track ID
     * @param img Image path
     * @param name Track name
     * @param uploadDate Upload date
     * @param filePath Audio file path
     * @param viewCount View or play count
     * @param duration Track duration
     * @param artist Artist who uploaded the track
     * @param album Album the track belongs to
     */
    public Tracks(int trackId, String img, String name, Date uploadDate, String filePath,
            int viewCount, String duration, Artists artist, Albums album) {
        this.trackId = trackId;
        this.img = img;
        this.name = name;
        this.uploadDate = uploadDate;
        this.filePath = filePath;
        this.viewCount = viewCount;
        this.duration = duration;
        this.artist = artist;
        this.album = album;
    }

    /**
     * Constructor used for statistics or ranking views by artist.
     *
     * @param artist Artist object
     * @param artistName (Not used - likely an error)
     * @param viewCount View count of the track
     */
    public Tracks(Artists artist, String artistName, int viewCount) {
        this();
        this.name = name; // Note: 'name' is uninitialized, possibly a logic issue
        this.artist = artist;
        this.viewCount = viewCount;
    }

    /**
     * Constructor for tracks without full metadata.
     */
    public Tracks(int trackId, String img, String name, Date uploadDate,
            String duration, Artists artist, Albums album) {
        this.trackId = trackId;
        this.img = img;
        this.name = name;
        this.uploadDate = uploadDate;
        this.duration = duration;
        this.artist = artist;
        this.album = album;
    }

    // ----------------- Getters and Setters -----------------
    public int getTrackId() {
        return trackId;
    }

    public void setTrackId(int trackId) {
        this.trackId = trackId;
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

    public Date getUploadDate() {
        return uploadDate;
    }

    public void setUploadDate(Date uploadDate) {
        this.uploadDate = uploadDate;
    }

    public String getFilePath() {
        return filePath;
    }

    public void setFilePath(String filePath) {
        this.filePath = filePath;
    }

    public int getViewCount() {
        return viewCount;
    }

    public void setViewCount(int viewCount) {
        this.viewCount = viewCount;
    }

    public String getDuration() {
        return duration;
    }

    public void setDuration(String duration) {
        this.duration = duration;
    }

    public Artists getArtist() {
        return artist;
    }

    public void setArtist(Artists artist) {
        this.artist = artist;
    }

    public Albums getAlbum() {
        return album;
    }

    public void setAlbum(Albums album) {
        this.album = album;
    }

    public Rating getRating() {
        return rating;
    }

    public void setRating(Rating rating) {
        this.rating = rating;
    }
}
