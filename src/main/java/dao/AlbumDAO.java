/*
 * This class, AlbumDAO, provides data access operations for Albums in the database.
 * It extends DBContext to leverage database connection and query utilities.
 * It interacts with ALBUMS and ARTISTS tables and related data (tracks, ratings, etc.).
 */
package dao;

import db.DBContext;
import java.sql.Connection;
import java.sql.PreparedStatement;
import model.Albums;
import model.Artists;
import model.Tracks;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;
import util.PaginationUtil;

/**
 * @author Group 4
 */
public class AlbumDAO extends DBContext {

    // Fetches all albums with their artist information (without pagination)
    public List<Albums> getAll() {
        List<Albums> list = new ArrayList<>();
        String query = "SELECT al.album_id, al.img, al.name AS album_name, al.upload_date, al.track_total, ar.artist_id, ar.name AS artist_name "
                + "FROM ALBUMS al JOIN ARTISTS ar ON al.artist_id = ar.artist_id";
        try ( ResultSet rs = this.executeSelectQuery(query, null)) {
            while (rs.next()) {
                // Extract album and artist fields from result set
                int albumId = rs.getInt("album_id");
                String img = rs.getString("img");
                String albumName = rs.getString("album_name");
                java.sql.Date uploadDate = rs.getDate("upload_date");
                int trackTotal = rs.getInt("track_total");
                int artistId = rs.getInt("artist_id");
                String artistName = rs.getString("artist_name");

                // Build Artist and Album objects
                Artists artist = new Artists(artistId, artistName);
                Albums album = new Albums(albumId, img, albumName, uploadDate, trackTotal, artist);

                list.add(album);
            }
        } catch (SQLException ex) {
            Logger.getLogger(AlbumDAO.class.getName()).log(Level.SEVERE, null, ex);
        }
        return list;
    }

    // Fetches albums with pagination, using OFFSET and FETCH to limit results
    public List<Albums> getAll(int page) {
        List<Albums> list = new ArrayList<>();
        int offset = (page - 1) * PaginationUtil.NUMBER_OF_ITEMS_PER_PAGE;
        String query = "SELECT al.album_id, al.img, al.name AS album_name, al.upload_date, al.track_total, ar.artist_id, ar.name AS artist_name "
                + "FROM ALBUMS al JOIN ARTISTS ar ON al.artist_id = ar.artist_id "
                + "ORDER BY artist_id ASC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        try {
            Object[] params = {offset, PaginationUtil.NUMBER_OF_ITEMS_PER_PAGE};
            ResultSet rs = executeSelectQuery(query, params);
            while (rs.next()) {
                // Extract album and artist fields
                int albumId = rs.getInt("album_id");
                String img = rs.getString("img");
                String albumName = rs.getString("album_name");
                java.sql.Date uploadDate = rs.getDate("upload_date");
                int trackTotal = rs.getInt("track_total");
                int artistId = rs.getInt("artist_id");
                String artistName = rs.getString("artist_name");

                Artists artist = new Artists(artistId, artistName);
                Albums album = new Albums(albumId, img, albumName, artist, uploadDate, trackTotal);

                list.add(album);
            }
        } catch (SQLException ex) {
            Logger.getLogger(AlbumDAO.class.getName()).log(Level.SEVERE, null, ex);
        }
        System.out.println("List size: " + list.size());
        return list;
    }

    // Fetches all albums for a specific artist by artist ID
    public List<Albums> getAlbumsByArtistId(int artistId) throws SQLException {
        List<Albums> list = new ArrayList<>();
        String sql = "SELECT album_id, img, name AS album_name, upload_date, track_total "
                + "FROM ALBUMS WHERE artist_id = ?";
        try ( ResultSet rs = executeSelectQuery(sql, new Object[]{artistId})) {
            while (rs.next()) {
                Albums al = new Albums(
                        rs.getInt("album_id"),
                        rs.getString("img"),
                        rs.getString("album_name"),
                        rs.getDate("upload_date"),
                        rs.getInt("track_total"),
                        null // Artist object not fetched here (can be added if needed)
                );
                list.add(al);
            }
        }
        return list;
    }

    // Counts the total number of albums in the database
    public int countItem() {
        try {
            String query = "SELECT COUNT(album_id) AS numrow FROM ALBUMS";
            ResultSet rs = this.executeSelectQuery(query, null);
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException ex) {
            Logger.getLogger(AlbumDAO.class.getName()).log(Level.SEVERE, null, ex);
        }
        return 0;
    }

    // Fetches the top 10 most recently uploaded albums
    public List<Albums> getTop10Latest() {
        List<Albums> list = new ArrayList<>();
        String query = "SELECT TOP 10 al.album_id, al.img, al.name AS album_name, al.upload_date, al.track_total, ar.artist_id, ar.name AS artist_name "
                + "FROM ALBUMS al JOIN ARTISTS ar ON al.artist_id = ar.artist_id ORDER BY al.upload_date DESC";
        try ( ResultSet rs = this.executeSelectQuery(query, null)) {
            while (rs.next()) {
                int albumId = rs.getInt("album_id");
                String img = rs.getString("img");
                String albumName = rs.getString("album_name");
                java.sql.Date uploadDate = rs.getDate("upload_date");
                int trackTotal = rs.getInt("track_total");
                int artistId = rs.getInt("artist_id");
                String artistName = rs.getString("artist_name");

                Artists artist = new Artists(artistId, artistName);
                Albums album = new Albums(albumId, img, albumName, uploadDate, trackTotal, artist);
                list.add(album);
            }
        } catch (SQLException ex) {
            Logger.getLogger(AlbumDAO.class.getName()).log(Level.SEVERE, null, ex);
        }
        return list;
    }

    // Retrieves a single album by its ID (includes associated artist)
    public Albums getById(int id) {
        String query = "SELECT al.album_id, al.img, al.name AS album_name, al.upload_date, al.track_total, ar.artist_id, ar.name AS artist_name "
                + "FROM ALBUMS al JOIN ARTISTS ar ON al.artist_id = ar.artist_id WHERE al.album_id = ?";
        try ( ResultSet rs = this.executeSelectQuery(query, new Object[]{id})) {
            if (rs.next()) {
                Artists artist = new Artists(
                        rs.getInt("artist_id"),
                        rs.getString("artist_name")
                );
                return new Albums(
                        rs.getInt("album_id"),
                        rs.getString("img"),
                        rs.getString("album_name"),
                        rs.getDate("upload_date"),
                        rs.getInt("track_total"),
                        artist
                );
            }
        } catch (SQLException ex) {
            Logger.getLogger(AlbumDAO.class.getName()).log(Level.SEVERE, null, ex);
        }
        return null;
    }

    // Retrieves an album by its ID with a fallback name ("Singles") if album name is null
    public Albums getAlbumById(int albumId) {
        String sql = "SELECT al.album_id, al.img, al.name AS album_name, al.upload_date, al.track_total, "
                + "ar.artist_id, ar.name AS artist_name FROM ALBUMS al "
                + "JOIN ARTISTS ar ON al.artist_id = ar.artist_id WHERE al.album_id = ?";
        try ( ResultSet rs = executeSelectQuery(sql, new Object[]{albumId})) {
            if (rs.next()) {
                Artists artist = new Artists(
                        rs.getInt("artist_id"),
                        rs.getString("artist_name")
                );
                String albumName = rs.getString("album_name");
                if (albumName == null) {
                    albumName = "Singles";
                }
                return new Albums(
                        rs.getInt("album_id"),
                        rs.getString("img"),
                        albumName,
                        rs.getDate("upload_date"),
                        rs.getInt("track_total"),
                        artist
                );
            }
        } catch (SQLException ex) {
            Logger.getLogger(AlbumDAO.class.getName())
                    .log(Level.SEVERE, "Error in getAlbumById", ex);
        }
        return null;
    }

    // Inserts a new album into the database and returns its generated ID
    public int insertAlbum(Albums album) {
        String nextIdSql = "SELECT ISNULL(MAX(album_id),0) + 1 FROM ALBUMS";
        String insertSql = "INSERT INTO ALBUMS (album_id, name, img, artist_id) VALUES (?, ?, ?, ?)";
        try ( Connection conn = getConnection()) {
            conn.setAutoCommit(false);

            int newId;
            // Step 1: Generate next album ID
            try ( PreparedStatement ps1 = conn.prepareStatement(nextIdSql);  ResultSet rs = ps1.executeQuery()) {
                rs.next();
                newId = rs.getInt(1);
            }

            // Step 2: Insert new album record
            try ( PreparedStatement ps2 = conn.prepareStatement(insertSql)) {
                ps2.setInt(1, newId);
                ps2.setString(2, album.getName());
                ps2.setString(3, album.getImg());
                ps2.setInt(4, album.getArtist().getArtistId());
                ps2.executeUpdate();
            }

            conn.commit();
            return newId;
        } catch (SQLException ex) {
            Logger.getLogger(AlbumDAO.class.getName())
                    .log(Level.SEVERE, "Error in insertAlbum", ex);
            return -1;
        }
    }

    // Updates the name and cover image URL for an album
    public void updateAlbum(int albumId, String newAlbumName, String newCoverUrl) {
        String sql = "UPDATE ALBUMS SET name = ?, img = ? WHERE album_id = ?";
        try {
            PreparedStatement ps = this.getConnection().prepareStatement(sql);
            ps.setString(1, newAlbumName);
            ps.setString(2, newCoverUrl);
            ps.setInt(3, albumId);
            ps.executeUpdate();
        } catch (SQLException ex) {
            Logger.getLogger(AlbumDAO.class.getName()).log(Level.SEVERE, null, ex);
        }
    }

    // Deletes an album and its related tracks, ratings, comments, and history
    public void deleteAlbum(int albumId) {
        String sql = "SELECT track_id FROM TRACKS WHERE album_id = ?";
        List<Integer> trackIds = new ArrayList<>();
        try {
            PreparedStatement ps = this.getConnection().prepareStatement(sql);
            ps.setInt(1, albumId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                trackIds.add(rs.getInt("track_id"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        // Cascading deletions in related tables (RATING, COMMENTS, HISTORY, TRACKS)
        String deleteRating = "DELETE FROM RATING WHERE track_id = ?";
        String deleteComments = "DELETE FROM COMMENTS WHERE track_id = ?";
        String deleteHistory = "DELETE FROM HISTORY WHERE track_id = ?";
        String deleteTrack = "DELETE FROM TRACKS WHERE track_id = ?";
        String deleteAlbum = "DELETE FROM ALBUMS WHERE album_id = ?";
        try {
            for (int id : trackIds) {
                this.executeQuery(deleteRating, new Object[]{id});
                this.executeQuery(deleteComments, new Object[]{id});
                this.executeQuery(deleteHistory, new Object[]{id});
                this.executeQuery(deleteTrack, new Object[]{id});
            }
            this.executeQuery(deleteAlbum, new Object[]{albumId});
        } catch (SQLException e) {
            e.printStackTrace();
            Logger.getLogger(TrackDAO.class.getName()).log(Level.SEVERE, null, e);
        }
    }
}
