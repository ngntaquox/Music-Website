package model;

/**
 * Represents a user's rating for a specific track. Each rating is associated
 * with a user and a track, and has a numeric score.
 *
 * @author Group 4 - SE1902 10/06/2025
 */
public class Rating {

    // ID of the user who gave the rating
    private int userId;

    // ID of the track that was rated
    private int trackId;

    // Rating score given by the user (e.g., from 1.0 to 5.0)
    private double rating;

    /**
     * Default constructor
     */
    public Rating() {
    }

    /**
     * Constructor with all fields.
     *
     * @param userId ID of the user who gave the rating
     * @param trackId ID of the track being rated
     * @param rating Rating score
     */
    public Rating(int userId, int trackId, double rating) {
        this.userId = userId;
        this.trackId = trackId;
        this.rating = rating;
    }

    // --------- Getters and Setters ---------
    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public int getTrackId() {
        return trackId;
    }

    public void setTrackId(int trackId) {
        this.trackId = trackId;
    }

    public double getRating() {
        return rating;
    }

    public void setRating(double rating) {
        this.rating = rating;
    }
}
