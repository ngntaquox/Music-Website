package controller;

import util.AWSUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import model.Tracks;
import util.AudioUtil;

import com.amazonaws.services.s3.AmazonS3;
import com.amazonaws.services.s3.model.ObjectMetadata;
import dao.TrackDAO;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.InputStream;
import java.net.URLEncoder;
import java.nio.file.Paths;
import java.sql.SQLException;
import java.text.Normalizer;
import java.util.List;
import java.util.UUID;
import model.Albums;
import dao.AlbumDAO;
import dao.ArtistDAO;
import model.Artists;

/**
 * @author Group 4
 */
@WebServlet(name = "UploadServlet", urlPatterns = {"/upload"})
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024, // 1MB
        maxFileSize = 50 * 1024 * 1024, // 50MB
        maxRequestSize = 100 * 1024 * 1024 // 100MB
)
public class UploadTrackServlet extends HttpServlet {

    private final AmazonS3 s3 = AWSUtil.getS3Client();

    private void loadList(HttpServletRequest request, Artists artist) {
        try {
            AlbumDAO albumDAO = new AlbumDAO();
            TrackDAO trackDAO = new TrackDAO();
            List<Tracks> listTracks = trackDAO.getListTracksByArtistId(artist.getArtistId());
            List<Albums> albums = albumDAO.getAlbumsByArtistId(artist.getArtistId());
            request.setAttribute("albumList", albums);
            request.setAttribute("listTracks", listTracks);
        } catch (SQLException ex) {
            log("Lỗi khi lấy danh sách tracks", ex);
            request.setAttribute("error", "Không thể tải danh sách bài hát.");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        ArtistDAO artistDao = new ArtistDAO();
        AlbumDAO albumDao = new AlbumDAO();
        Albums album = null;
        String action = request.getParameter("action");
        if (!"uploadTrack".equals(action)) {
            return;
        }
        HttpSession session = request.getSession();
        Artists artist = (Artists) session.getAttribute("loggedUser");
        if (artist == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        try {
            // 1. Lấy form data
            String trackNameRaw = request.getParameter("trackName");
            String trackName = (trackNameRaw != null) ? trackNameRaw.trim() : "";
            if (trackName.isEmpty()) {
                request.setAttribute("error", "Invalid name. Cannot be blank!");
                request.getRequestDispatcher("/WEB-INF/upload/uploadSingle.jsp").forward(request, response);
                return;
            }
            if (!trackName.matches("^[\\p{L}0-9\\s]+$")) {
                request.setAttribute("error", "Invalid name. Cannot contain special characters.");
                request.getRequestDispatcher("/WEB-INF/upload/uploadSingle.jsp").forward(request, response);
                return;
            }
            // 2. Check file upload (image và mp3)
            Part imgPart = request.getPart("trackImg");
            if (imgPart != null && imgPart.getSize() > 0) {
                String imgType = imgPart.getContentType();
                if (!imgType.startsWith("image/")) {
                    request.setAttribute("error", "Invalid image file (only jpg, png, gif…).");
                    request.getRequestDispatcher("/WEB-INF/upload/uploadSingle.jsp").forward(request, response);
                    return;
                }
            }

            Part mp3Part = request.getPart("trackFile");
            if (mp3Part == null || mp3Part.getSize() == 0) {
                request.setAttribute("error", "MP3 file cannot be empty.");
                request.getRequestDispatcher("/WEB-INF/upload/uploadSingle.jsp").forward(request, response);
                return;
            }
            String mp3Type = mp3Part.getContentType();
            if (!mp3Type.startsWith("audio/")) {
                request.setAttribute("error", "Invalid audio file (only mp3, wav…).");
                request.getRequestDispatcher("/WEB-INF/upload/uploadSingle.jsp").forward(request, response);
                return;
            }
            String albumIdStr = request.getParameter("existingAlbumId"); // có thể null
            Integer albumId = (albumIdStr != null && !albumIdStr.isEmpty()) ? Integer.valueOf(albumIdStr) : null;
            // 2. Xác định tên album (dùng "Singles" nếu không chọn album)
            String albumName = "Singles";
            if (albumId != null) {
                album = albumDao.getAlbumById(albumId);
                if (album != null) {
                    albumName = album.getName();
                }
            }
            // 3. Chuẩn bị key base (đã encode) cho S3
            String safeArtist = URLEncoder.encode(artist.getUserName(), "UTF-8");
            String safeAlbum = URLEncoder.encode(albumName, "UTF-8");
            String safeTrack = Normalizer.normalize(trackName, Normalizer.Form.NFD).replaceAll("\\p{M}", "").toLowerCase().replaceAll("[^a-z0-9]+", "-").replaceAll("(^-|-$)", "");
            // 4. Upload trackImg (nếu có)
//            Part imgPart = request.getPart("trackImg");
            String imgUrl = null;
            if (imgPart != null && imgPart.getSize() > 0) {
                String origImgName = Paths.get(imgPart.getSubmittedFileName())
                        .getFileName().toString();
                String imgKey = String.format("msmp3/%s/%s/%s/cover_%s",
                        safeArtist, safeAlbum, safeTrack, UUID.randomUUID() + "_" + origImgName);
                ObjectMetadata imgMeta = new ObjectMetadata();
                imgMeta.setContentLength(imgPart.getSize());
                imgMeta.setContentType(imgPart.getContentType());
                try ( InputStream in = imgPart.getInputStream()) {
                    s3.putObject(AWSUtil.BUCKET, imgKey, in, imgMeta);
                }
                imgUrl = s3.getUrl(AWSUtil.BUCKET, imgKey).toString();
            }
            // 5. Upload MP3 file
//            Part mp3Part = request.getPart("trackFile");
            if (mp3Part == null || mp3Part.getSize() == 0) {
                throw new IllegalArgumentException("Empty.");
            }
            String origMp3Name = Paths.get(mp3Part.getSubmittedFileName())
                    .getFileName().toString();
            String mp3Key = String.format("msmp3/%s/%s/%s/%s",
                    safeArtist, safeAlbum, safeTrack, UUID.randomUUID() + "_" + origMp3Name);
            ObjectMetadata mp3Meta = new ObjectMetadata();
            mp3Meta.setContentLength(mp3Part.getSize());
            mp3Meta.setContentType(mp3Part.getContentType());
            try ( InputStream in = mp3Part.getInputStream()) {
                s3.putObject(AWSUtil.BUCKET, mp3Key, in, mp3Meta);
            }
            String fileUrl = s3.getUrl(AWSUtil.BUCKET, mp3Key).toString();
            System.out.println(fileUrl);
            // 6. Lấy duration trực tiếp từ URL S3
            String duration = AudioUtil.getDuration(fileUrl);
            // 7. Lưu vào database
            Tracks track = new Tracks();
            track.setName(trackName);
            track.setArtist((artist));
            track.setAlbum(album);
            track.setImg(imgUrl);
            track.setFilePath(fileUrl);
            track.setDuration(duration);
            System.out.println(duration);
            new TrackDAO().insertTrack(track);
            request.setAttribute("message", "Upload Successfully! Duration: " + track.getDuration());
        } catch (Exception ex) {
            request.setAttribute("error", "Upload Single Fail: " + ex.getMessage());
            ex.printStackTrace();
        }
        session.setAttribute("loggedUser", artist);
        loadList(request, artist);
        response.sendRedirect("artist");
    }

}
