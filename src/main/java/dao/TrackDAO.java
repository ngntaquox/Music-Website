package dao;

import db.DBContext;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;
import model.Albums;
import model.Artists;
import model.Tracks;
import util.AudioUtil;
import util.PaginationUtil;

/**
 * TrackDAO handles all database operations related to tracks, including CRUD,
 * queries for albums, pagination, and relationships with artists and albums. It
 * also manages cascading deletions and rating retrieval for each track.
 *
 * Author: Group 4
 */
public class TrackDAO extends DBContext {

    // DAO instances to fetch related entities (Artist, Album, Ratings)
    ArtistDAO artistDao = new ArtistDAO();
    AlbumDAO albumDao = new AlbumDAO();
    RatingDAO ratingDAO = new RatingDAO();

    // Counts the total number of tracks in the TRACKS table
    public int countItem() {
        try {
            String query = "SELECT COUNT(track_id) AS numrow FROM TRACKS";
            ResultSet rs = this.executeSelectQuery(query, null);
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException ex) {
            Logger.getLogger(TrackDAO.class.getName()).log(Level.SEVERE, null, ex);
        }
        return 0;
    }

    // Retrieves a paginated list of all tracks with associated artist, album, and rating
    public List<Tracks> getAll(int page) {
        List<Tracks> list = new ArrayList<>();
        int offset = (page - 1) * PaginationUtil.NUMBER_OF_ITEMS_PER_PAGE;
        try {
            String query = "SELECT tr.track_id, tr.img, tr.name, tr.artist_id, tr.upload_date, "
                    + "tr.album_id, tr.file_path, tr.view_count, tr.duration "
                    + "FROM TRACKS tr ORDER BY track_id ASC "
                    + "OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
            Object[] params = {offset, PaginationUtil.NUMBER_OF_ITEMS_PER_PAGE};
            ResultSet rs = executeSelectQuery(query, params);
            while (rs.next()) {
                Tracks t = new Tracks();
                t.setTrackId(rs.getInt("track_id"));
                t.setName(rs.getString("name"));
                t.setArtist(artistDao.getArtistById(rs.getInt("artist_id")));  // N+1 query risk
                t.setAlbum(albumDao.getAlbumById(rs.getInt("album_id")));      // N+1 query risk
                t.setImg(rs.getString("img"));
                t.setUploadDate(rs.getDate("upload_date"));
                t.setFilePath(rs.getString("file_path"));
                t.setViewCount(rs.getInt("view_count"));
                t.setDuration(rs.getString("duration"));
                t.getRating().setRating(ratingDAO.getAverageRating(rs.getInt("track_id")));
                list.add(t);
            }
        } catch (SQLException e) {
            Logger.getLogger(TrackDAO.class.getName()).log(Level.SEVERE, null, e);
        }
        return list;
    }

    // Retrieves all tracks (without pagination), including artist, album, and rating
    public List<Tracks> getAll() {
        List<Tracks> list = new ArrayList<>();
        try {
            String query = "SELECT tr.track_id, tr.img, tr.name, tr.artist_id, tr.upload_date, "
                    + "tr.album_id, tr.file_path, tr.view_count, tr.duration FROM TRACKS tr";
            ResultSet rs = this.executeSelectQuery(query, null);
            while (rs.next()) {
                Tracks t = new Tracks();
                t.setTrackId(rs.getInt("track_id"));
                t.setName(rs.getString("name"));
                t.setArtist(artistDao.getArtistById(rs.getInt("artist_id")));
                t.setAlbum(albumDao.getAlbumById(rs.getInt("album_id")));
                t.setImg(rs.getString("img"));
                t.setUploadDate(rs.getDate("upload_date"));
                t.setFilePath(rs.getString("file_path"));
                t.setViewCount(rs.getInt("view_count"));
                t.setDuration(rs.getString("duration"));
                t.getRating().setRating(ratingDAO.getAverageRating(rs.getInt("track_id")));
                list.add(t);
            }
        } catch (SQLException e) {
            Logger.getLogger(TrackDAO.class.getName()).log(Level.SEVERE, null, e);
        }
        return list;
    }

    // Retrieves all tracks belonging to a specific album by album ID
    public List<Tracks> getTrackOfAlbum(int albumId) {
        List<Tracks> list = new ArrayList<>();
        try {
            String query = "SELECT tr.track_id, tr.img, tr.name, tr.artist_id, tr.upload_date, "
                    + "tr.album_id, tr.file_path, tr.view_count, tr.duration FROM TRACKS tr WHERE tr.album_id = ?";
            Object[] params = {albumId};
            ResultSet rs = this.executeSelectQuery(query, params);
            while (rs.next()) {
                Tracks t = new Tracks();
                t.setTrackId(rs.getInt("track_id"));
                t.setName(rs.getString("name"));
                t.setArtist(artistDao.getArtistById(rs.getInt("artist_id")));
                t.setAlbum(albumDao.getAlbumById(rs.getInt("album_id")));
                t.setImg(rs.getString("img"));
                t.setUploadDate(rs.getDate("upload_date"));
                t.setFilePath(rs.getString("file_path"));
                t.setViewCount(rs.getInt("view_count"));
                t.setDuration(rs.getString("duration"));
                t.getRating().setRating(ratingDAO.getAverageRating(rs.getInt("track_id")));
                list.add(t);
            }
        } catch (SQLException e) {
            Logger.getLogger(TrackDAO.class.getName()).log(Level.SEVERE, null, e);
        }
        return list;
    }

    // Retrieves the top 5 most viewed (trending) tracks
    public List<Tracks> getTop5TrendingTrack() {
        List<Tracks> list = new ArrayList<>();
        try {
            String query = "SELECT TOP 5 tr.track_id, tr.img, tr.name, tr.artist_id, tr.upload_date, "
                    + "tr.album_id, tr.file_path, tr.view_count, tr.duration FROM TRACKS tr ORDER BY tr.view_count DESC";
            ResultSet rs = this.executeSelectQuery(query, null);
            ArtistDAO artistDAO = new ArtistDAO();
            AlbumDAO albumDAO = new AlbumDAO();
            while (rs.next()) {
                Tracks t = new Tracks();
                t.setTrackId(rs.getInt("track_id"));
                t.setName(rs.getString("name"));
                t.setArtist(artistDAO.getArtistById(rs.getInt("artist_id")));
                t.setAlbum(albumDAO.getById(rs.getInt("album_id")));
                t.setImg(rs.getString("img"));
                t.setUploadDate(rs.getDate("upload_date"));
                t.setFilePath(rs.getString("file_path"));
                t.setViewCount(rs.getInt("view_count"));
                t.setDuration(rs.getString("duration"));
                t.getRating().setRating(ratingDAO.getAverageRating(rs.getInt("track_id")));
                list.add(t);
            }
        } catch (SQLException e) {
            Logger.getLogger(AlbumDAO.class.getName()).log(Level.SEVERE, null, e);
        }
        return list;
    }

    // Retrieves all tracks of a specific artist (with joined artist/album info)
    public List<Tracks> getListTracksByArtistId(int artistId) throws SQLException {
        String sql = "SELECT t.track_id, t.file_path, t.img, t.name, arr.name AS artist_name, "
                + "al.name AS album_name, al.img AS album_img, al.track_total AS album_total, "
                + "al.upload_date AS album_uploaddate, t.view_count, t.upload_date, "
                + "t.album_id, t.artist_id, t.duration FROM TRACKS t "
                + "JOIN ARTISTS arr ON t.artist_id = arr.artist_id "
                + "LEFT JOIN ALBUMS al ON t.album_id = al.album_id "
                + "WHERE arr.artist_id = ? ORDER BY t.view_count DESC";
        List<Tracks> list = new ArrayList<>();
        Object[] params = {artistId};
        try ( ResultSet rs = this.executeSelectQuery(sql, params)) {
            while (rs.next()) {
                Tracks track = new Tracks();
                track.setTrackId(rs.getInt("track_id"));
                track.setImg(rs.getString("img"));
                track.setName(rs.getString("name"));
                track.getArtist().setName(rs.getString("artist_name"));
                String albumName = rs.getString("album_name");
                if (albumName == null) {
                    track.getAlbum().setName("Single"); // Default if no album
                } else {
                    track.getAlbum().setName(albumName);
                }
                track.setViewCount(rs.getInt("view_count"));
                track.setUploadDate(rs.getDate("upload_date"));
                track.setFilePath(rs.getString("file_path"));
                Artists art = artistDao.getArtistById(rs.getInt("artist_id"));
                track.setArtist(art);
                track.setAlbum(new Albums(
                        rs.getInt("album_id"),
                        rs.getString("album_img"),
                        track.getAlbum().getName(),
                        rs.getDate("album_uploaddate"),
                        rs.getInt("album_total"),
                        art
                ));
                list.add(track);
            }
        }
        return list;
    }

    // Inserts a new track into the TRACKS table with a generated ID
    public void insertTrack(Tracks track) throws SQLException {
        String getNextID = "SELECT ISNULL(MAX(track_id), 0) + 1 FROM TRACKS";
        try ( PreparedStatement psId = this.getConnection().prepareStatement(getNextID);  ResultSet rs = psId.executeQuery()) {
            int nextId = 1;
            if (rs.next()) {
                nextId = rs.getInt(1);
            }
            String sql = "INSERT INTO TRACKS "
                    + "(track_id, name, artist_id, album_id, img, file_path, view_count, duration) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
            try ( PreparedStatement ps = this.getConnection().prepareStatement(sql)) {
                int idx = 1;
                ps.setInt(idx++, nextId);
                ps.setString(idx++, track.getName());
                ps.setInt(idx++, track.getArtist().getArtistId());
                if (track.getAlbum() != null) {
                    ps.setInt(idx++, track.getAlbum().getAlbumId());
                } else {
                    ps.setNull(idx++, java.sql.Types.INTEGER);
                }
                ps.setString(idx++, track.getImg());
                ps.setString(idx++, track.getFilePath());
                ps.setInt(idx++, track.getViewCount());
                ps.setString(idx++, track.getDuration());
                ps.executeUpdate();
            }
        }
    }

    // Updates track name, image, file path, and duration by track ID
    public void updateTrack(String newName, String newImg, String newMP3, String duration, int trackId) {
        String sql = "UPDATE TRACKS SET name = ?, img = ?, file_path = ?, duration = ? WHERE track_id = ?";
        try {
            PreparedStatement ps = this.getConnection().prepareStatement(sql);
            ps.setString(1, newName);
            ps.setString(2, newImg);
            ps.setString(3, newMP3);
            ps.setString(4, duration);
            ps.setInt(5, trackId);
            ps.executeUpdate();
        } catch (SQLException ex) {
            Logger.getLogger(AlbumDAO.class.getName()).log(Level.SEVERE, null, ex);
        }
    }

    // Updates file and image paths for all tracks within an album by replacing a prefix
    public void updatePathsForAlbum(int albumId, String oldPrefix, String newPrefix) throws SQLException {
        String sql = "UPDATE TRACKS "
                + "SET file_path = REPLACE(file_path, ?, ?), "
                + "img = REPLACE(img, ?, ?) WHERE album_id = ?";
        try ( PreparedStatement ps = this.getConnection().prepareStatement(sql)) {
            ps.setString(1, oldPrefix);
            ps.setString(2, newPrefix);
            ps.setString(3, oldPrefix);
            ps.setString(4, newPrefix);
            ps.setInt(5, albumId);
            ps.executeUpdate();
        }
    }

    // Deletes a track and all associated data (playlist links, ratings, comments, history)
    public void deleteTrack(int track_id) {
        String deletePlayListTrack = "DELETE FROM PLAYLIST_TRACKS WHERE track_id = ?";
        String deleteRating = "DELETE FROM RATING WHERE track_id = ?";
        String deleteComments = "DELETE FROM COMMENTS WHERE track_id = ?";
        String deleteHistory = "DELETE FROM HISTORY WHERE track_id = ?";
        String deleteTrack = "DELETE FROM TRACKS WHERE track_id = ?";
        try {
            this.executeQuery(deletePlayListTrack, new Object[]{track_id});
            this.executeQuery(deleteRating, new Object[]{track_id});
            this.executeQuery(deleteComments, new Object[]{track_id});
            this.executeQuery(deleteHistory, new Object[]{track_id});
            this.executeQuery(deleteTrack, new Object[]{track_id});
        } catch (SQLException e) {
            e.printStackTrace();
            Logger.getLogger(TrackDAO.class.getName()).log(Level.SEVERE, null, e);
        }
    }

    // Retrieves a track by ID with associated artist and album (nullable)
    public Tracks getTrackById(int id) {
        String sql = "SELECT track_id, img, name, upload_date, file_path, view_count, duration, artist_id, album_id "
                + "FROM TRACKS WHERE track_id = ?";
        try ( ResultSet rs = this.executeSelectQuery(sql, new Object[]{id})) {
            if (rs.next()) {
                Tracks track = new Tracks();
                track.setTrackId(rs.getInt("track_id"));
                track.setImg(rs.getString("img"));
                track.setName(rs.getString("name"));
                track.setUploadDate(rs.getDate("upload_date"));
                track.setFilePath(rs.getString("file_path"));
                track.setViewCount(rs.getInt("view_count"));
                track.setDuration(rs.getString("duration"));
                ArtistDAO artDao = new ArtistDAO();
                Artists artist = artDao.getById(rs.getInt("artist_id"));
                track.setArtist(artist);
                AlbumDAO alDao = new AlbumDAO();
                Integer album_id = rs.getInt("album_id");
                if (album_id == null) {
                    track.setAlbum(null);
                } else {
                    Albums album = alDao.getAlbumById(rs.getInt("album_id"));
                    track.setAlbum(album);
                }
                return track;
            }
        } catch (SQLException ex) {
            Logger.getLogger(AlbumDAO.class.getName()).log(Level.SEVERE, null, ex);
        }
        return null;
    }
}
