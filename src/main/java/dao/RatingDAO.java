/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dao;

import db.DBContext;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * Data Access Object (DAO) for handling rating-related operations. Provides
 * methods to retrieve the average rating of a track and to insert/update a
 * user's rating for a track.
 *
 * Author: Group 4
 */
public class RatingDAO extends DBContext {

    /**
     * Retrieves the average rating for a specific track.
     *
     * @param trackId The ID of the track to calculate the average rating for.
     * @return The average rating as a double. Returns 0.0 if no ratings are
     * found or an error occurs.
     */
    public double getAverageRating(int trackId) {
        String sql = "SELECT AVG(rating * 1.0) AS avgRating FROM RATING WHERE track_id = ?";
        try {
            Object[] params = {trackId};  // Parameterized track ID
            ResultSet rs = this.executeSelectQuery(sql, params);  // Execute SELECT query

            if (rs.next()) {
                return rs.getDouble("avgRating");  // Return the average rating if found
            }
        } catch (Exception e) {
            e.printStackTrace();  // Print error stack trace for debugging
        }
        return 0.0;  // Return 0.0 in case of exception or no data
    }

    /**
     * Inserts a new rating or updates an existing one for a user and track.
     * Uses SQL Server's MERGE statement to perform an upsert operation.
     *
     * @param userId The ID of the user giving the rating.
     * @param trackId The ID of the track being rated.
     * @param rating The rating value (e.g., 1 to 5).
     */
    public void upsertRating(int userId, int trackId, int rating) {
        String sql = "MERGE INTO Rating AS target "
                + "USING (SELECT ? AS user_id, ? AS track_id, ? AS rating) AS source "
                + "ON target.user_id = source.user_id AND target.track_id = source.track_id "
                + "WHEN MATCHED THEN "
                + "  UPDATE SET target.rating = source.rating "
                + "WHEN NOT MATCHED THEN "
                + "  INSERT (user_id, track_id, rating) VALUES (source.user_id, source.track_id, source.rating);";
        try {
            Object[] params = {userId, trackId, rating};  // Parameter values for the query
            int n = this.executeQuery(sql, params);  // Execute the upsert operation

        } catch (SQLException e) {
            e.printStackTrace();  // Log SQL exceptions for debugging
        }
    }

}
