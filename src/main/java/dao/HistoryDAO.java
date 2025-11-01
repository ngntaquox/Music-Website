package dao;

import db.DBContext;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;
import model.Tracks;
import model.Artists;
import model.History;
import model.Users;

/**
 * @author Group 4
 */
public class HistoryDAO extends DBContext {

    private final TrackDAO trackDAO = new TrackDAO();
    private final UserDAO userDAO = new UserDAO();
    private final ArtistDAO artistDAO = new ArtistDAO();

    /**
     * Adds a new listening history record to the database.
     *
     * @param userId ID of the user (0 if not applicable).
     * @param trackId ID of the track being listened to.
     * @param artistId ID of the artist (0 if not applicable).
     * @return true if the history was added successfully, false otherwise.
     */
    public boolean addHistory(int userId, int trackId, int artistId) {
        try {
            // Get the next available history_id
            String getNextID = "SELECT ISNULL(MAX(history_id), 0) + 1 FROM HISTORY ";
            PreparedStatement ps = this.getConnection().prepareStatement(getNextID);
            ResultSet rs = ps.executeQuery();
            int nextId = 1;
            if (rs.next()) {
                nextId = rs.getInt(1);
            }

            // Build the insert SQL statement depending on user/artist
            String sql;
            Object[] params;

            if (userId > 0 && artistId == 0) {
                // Insert for a regular user
                sql = "INSERT INTO HISTORY (history_id, user_id, track_id, listened_at) "
                        + "VALUES (?, ?, ?, GETDATE())";
                params = new Object[]{nextId, userId, trackId};
            } else if (artistId > 0 && userId == 0) {
                // Insert for an artist
                sql = "INSERT INTO HISTORY (history_id, artist_id, track_id, listened_at) "
                        + "VALUES (?, ?, ?, GETDATE())";
                params = new Object[]{nextId, artistId, trackId};
            } else {
                // Invalid case: both IDs are zero or both are non-zero
                System.err.println("Error: Cannot determine user type (User/Artist) for history insert.");
                return false;
            }

            // Execute insert
            int rows = this.executeQuery(sql, params);
            return rows > 0;

        } catch (SQLException ex) {
            Logger.getLogger(HistoryDAO.class.getName()).log(Level.SEVERE, null, ex);
            System.err.println("Error inserting listening history (addHistory): " + ex.getMessage());
        }

        return false;
    }

    /**
     * Retrieves the listening history for a specific user or artist. Each
     * history record contains detailed track, user, or artist info.
     *
     * @param userId ID of the user (0 if querying artist).
     * @param artistId ID of the artist (0 if querying user).
     * @return List of history records, ordered by most recent first.
     */
    public List<History> getListenHistory(int userId, int artistId) {
        List<History> historyRecords = new ArrayList<>();

        String sql;
        int idToQuery = 0;

        if (userId > 0 && artistId == 0) {
            sql = "SELECT h.history_id, h.user_id, h.track_id, h.listened_at, h.artist_id "
                    + "FROM HISTORY h WHERE h.user_id = ? ORDER BY h.listened_at DESC";
            idToQuery = userId;
        } else if (artistId > 0 && userId == 0) {
            sql = "SELECT h.history_id, h.user_id, h.track_id, h.listened_at, h.artist_id "
                    + "FROM HISTORY h WHERE h.artist_id = ? ORDER BY h.listened_at DESC";
            idToQuery = artistId;
        } else {
            // Invalid input
            return historyRecords;
        }

        try ( Connection conn = this.getConnection();  PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idToQuery);

            try ( ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int historyId = rs.getInt("history_id");
                    int currentUserIdFromDB = rs.getInt("user_id");
                    int currentArtistIdFromDB = rs.getInt("artist_id");
                    int trackId = rs.getInt("track_id");

                    Timestamp listenedAtTimestamp = rs.getTimestamp("listened_at");
                    java.util.Date listenedAt = new java.util.Date(listenedAtTimestamp.getTime());

                    // Fetch the track details
                    Tracks track = null;
                    try {
                        track = trackDAO.getTrackById(trackId);
                    } catch (RuntimeException e) {
                        Logger.getLogger(HistoryDAO.class.getName()).log(Level.SEVERE,
                                "Error fetching track (ID: " + trackId + ") for history ID: " + historyId, e);
                        continue;
                    }

                    History historyRecord = new History();
                    historyRecord.setHistoryId(historyId);
                    historyRecord.setTrack(track);
                    historyRecord.setListenedAt(listenedAt);

                    // Depending on who listened, load user or artist details
                    if (currentUserIdFromDB > 0) {
                        Users user = null;
                        try {
                            user = userDAO.getUserById(currentUserIdFromDB);
                        } catch (RuntimeException e) {
                            Logger.getLogger(HistoryDAO.class.getName()).log(Level.SEVERE,
                                    "Error fetching user (ID: " + currentUserIdFromDB + ") for history ID: " + historyId, e);
                        }
                        historyRecord.setUser(user);
                    } else if (currentArtistIdFromDB > 0) {
                        Artists artist = null;
                        try {
                            artist = artistDAO.getArtistById(currentArtistIdFromDB);
                        } catch (RuntimeException e) {
                            Logger.getLogger(HistoryDAO.class.getName()).log(Level.SEVERE,
                                    "Error fetching artist (ID: " + currentArtistIdFromDB + ") for history ID: " + historyId, e);
                        }
                        historyRecord.setArtist(artist);
                    }

                    // Only add to result if valid
                    if (track != null && (historyRecord.getUser() != null || historyRecord.getArtist() != null)) {
                        historyRecords.add(historyRecord);
                    } else {
                        Logger.getLogger(HistoryDAO.class.getName()).log(Level.WARNING,
                                "Incomplete history record (missing Track/User/Artist), skipped. History ID: " + historyId);
                    }
                }
            }

        } catch (SQLException ex) {
            Logger.getLogger(HistoryDAO.class.getName()).log(Level.SEVERE, "SQL error while fetching listen history.", ex);
            throw new RuntimeException("Database error while fetching listen history: " + ex.getMessage(), ex);
        }

        return historyRecords;
    }

    /**
     * Returns detailed listening history for a user or artist. This method
     * delegates to getListenHistory().
     *
     * @param userId ID of the user.
     * @param artistId ID of the artist.
     * @return List of detailed history records.
     */
    public List<History> getDetailedHistory(int userId, int artistId) {
        return getListenHistory(userId, artistId);
    }
}
