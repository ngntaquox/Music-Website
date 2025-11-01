package dao;

import db.DBContext;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import model.Comments;
import dao.TrackDAO;
import java.util.Date;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.sql.Types;
import java.util.logging.Level;
import java.util.logging.Logger;
import model.Tracks;
import model.Users;
import model.Artists;

/**
 * Data Access Object (DAO) for managing Comments in the database. Handles CRUD
 * operations related to comment functionality.
 *
 * Author: Group 4
 */
public class CommentDAO extends DBContext {

    /**
     * Retrieves all comments for a specific track by track ID. Includes user or
     * artist info depending on who made the comment.
     */
    public List<Comments> getCommentsByTrackId(int trackId) {
        List<Comments> list = new ArrayList<>();
        TrackDAO trackDao = new TrackDAO();
        UserDAO userDao = new UserDAO();
        ArtistDAO artistDAO = new ArtistDAO();

        String sql = "SELECT c.comment_id,c.track_id,c.user_id,c.artist_id,c.content,c.created_at "
                + "FROM COMMENTS c "
                + "JOIN TRACKS t ON c.track_id = t.track_id "
                + "WHERE c.track_id = ? ORDER BY c.created_at DESC";

        try {
            Object[] params = {trackId};
            ResultSet rs = this.executeSelectQuery(sql, params);

            while (rs.next()) {
                Users users = null;
                Artists artists = null;

                // Retrieve track object
                Tracks track = trackDao.getTrackById(rs.getInt("track_id"));

                // Retrieve user info if exists
                if (rs.getString("user_id") != null) {
                    users = userDao.getUserById(rs.getInt("user_id"));
                }

                // Retrieve artist info if exists
                if (rs.getString("artist_id") != null) {
                    artists = artistDAO.getArtistById(rs.getInt("artist_id"));
                }

                // Create comment object and set its fields
                Comments comment = new Comments();
                comment.setCommentId(rs.getInt("comment_id"));
                comment.setContent(rs.getString("content"));
                Timestamp listenedAtTimestamp = rs.getTimestamp("created_at");
                java.util.Date createdAt = new java.util.Date(listenedAtTimestamp.getTime());
                comment.setCreatedAt(createdAt);
                comment.setTrack(track);
                comment.setUser(users);
                comment.setArtist(artists);

                // Add to result list
                list.add(comment);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    /**
     * Counts the number of comments for a given track ID.
     */
    public int countItem(int trackId) {
        try {
            String query = "SELECT COUNT(comment_id) FROM COMMENTS WHERE track_id = ?";
            Object[] params = {trackId};
            ResultSet rs = this.executeSelectQuery(query, params);
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException ex) {
            Logger.getLogger(CommentDAO.class.getName()).log(Level.SEVERE, null, ex);
        }
        return 0;
    }

    // -- The following method is commented out. It may have been used for paginated fetching of comments --
    // public Object getAll(int id, int page) { ... }
    /**
     * Returns the next available comment ID by selecting the max comment_id and
     * adding 1.
     */
    public int getNextId() {
        try {
            String query = "SELECT MAX(comment_id) FROM COMMENTS";
            ResultSet rs = this.executeSelectQuery(query, null);
            if (rs.next()) {
                return rs.getInt(1) + 1;
            }
        } catch (SQLException ex) {
            Logger.getLogger(CommentDAO.class.getName()).log(Level.SEVERE, null, ex);
        }
        return 0;
    }

    /**
     * Inserts a new comment into the COMMENTS table. Allows for either a
     * user_id or artist_id to be associated.
     */
    public boolean insertCmt(int commentId, int track_id,
            Integer user_id, Integer artist_id,
            String content) {
        String sql = "INSERT INTO COMMENTS "
                + "(comment_id, track_id, user_id, artist_id, content, created_at) "
                + "VALUES (?, ?, ?, ?, ?, ?)";

        try ( PreparedStatement ps = this.getConnection().prepareStatement(sql)) {
            ps.setInt(1, commentId);
            ps.setInt(2, track_id);

            // Set user_id or null
            if (user_id != null) {
                ps.setInt(3, user_id);
            } else {
                ps.setNull(3, Types.INTEGER);
            }

            // Set artist_id or null
            if (artist_id != null) {
                ps.setInt(4, artist_id);
            } else {
                ps.setNull(4, Types.INTEGER);
            }

            // Set content and current timestamp
            ps.setString(5, content);
            ps.setTimestamp(6, new Timestamp(System.currentTimeMillis()));

            ps.executeUpdate();
            return true;

        } catch (SQLException ex) {
            Logger.getLogger(CommentDAO.class.getName())
                    .log(Level.SEVERE, "Error inserting comment", ex);
            return false;
        }
    }

    /**
     * Updates the content of an existing comment based on its comment ID.
     */
    public boolean updateCommentContent(int commentId, String commentContent) {
        try {
            String query = "UPDATE COMMENTS \n"
                    + "SET content = ?\n"
                    + "WHERE comment_id = ? ";
            Object params[] = {commentContent, commentId};
            int n = this.executeQuery(query, params);
            return n > 0;

        } catch (SQLException ex) {
            Logger.getLogger(CommentDAO.class.getName())
                    .log(Level.SEVERE, "Error updating comment", ex);
            return false;
        }
    }

    /**
     * Deletes a comment from the COMMENTS table by comment ID.
     */
    public boolean deleteComment(int commentId) {
        String sql = "DELETE FROM Comments WHERE comment_id = ?";
        try {
            Object params[] = {commentId};
            int n = this.executeQuery(sql, params);
            return n > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

}
