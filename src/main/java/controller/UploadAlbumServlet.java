package controller;

import com.amazonaws.services.s3.AmazonS3;
import com.amazonaws.services.s3.model.ObjectMetadata;
import dao.TrackDAO;
import util.AWSUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.Albums;
import dao.AlbumDAO;
import model.Artists;

import java.io.IOException;
import java.io.InputStream;
import java.net.URLEncoder;
import java.nio.file.Paths;
import java.sql.SQLException;
import java.util.List;
import java.util.UUID;
import model.Tracks;

/**
 * @author Group 4
 */
@WebServlet(name = "UploadAlbumServlet", urlPatterns = {"/uploadAlbum"})
@MultipartConfig
public class UploadAlbumServlet extends HttpServlet {

    private final AmazonS3 s3 = AWSUtil.getS3Client();
    private final AlbumDAO albumDAO = new AlbumDAO();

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
        // 1. Kiểm tra session
        HttpSession session = request.getSession(false);
        Artists artist = session != null ? (Artists) session.getAttribute("loggedUser") : null;
        if (artist == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        // 2. Lấy form data
        String albumName = request.getParameter("albumName").trim();
        if (albumName == null || albumName.trim().isEmpty()) {
            request.setAttribute("error", "Invalid name. Cannot be blank!");
            request.getRequestDispatcher("/WEB-INF/upload/uploadAlbum.jsp").forward(request, response);
            return;
        }
        // Validate ký tự: chỉ cho phép chữ, số, dấu cách, - _
        if (!albumName.matches("[\\p{L}0-9 \\-_]+")) {
            request.setAttribute("error", "Invalid name. Cannot contain special characters.");
            request.getRequestDispatcher("/WEB-INF/upload/uploadAlbum.jsp").forward(request, response);
            return;
        }

        Part coverPart = request.getPart("albumCover");
        if (coverPart == null || coverPart.getSize() == 0) {
            request.setAttribute("error", "Invalid image. Cannot be blank!");
            request.getRequestDispatcher("/WEB-INF/upload/uploadAlbum.jsp")
                    .forward(request, response);
            return;
        }
        String contentType = coverPart.getContentType();
        if (!contentType.startsWith("image/")) {
            request.setAttribute("error", "Invalid image file (only jpg, png, gif…).");
            request.getRequestDispatcher("/WEB-INF/upload/uploadAlbum.jsp").forward(request, response);
            return;
        }
        // 3. Tạo key S3
        String safeArtist = URLEncoder.encode(artist.getUserName(), "UTF-8");
        String safeAlbum = URLEncoder.encode(albumName, "UTF-8");
        String origCover = Paths.get(coverPart.getSubmittedFileName())
                .getFileName().toString();
        String coverKey = String.format("msmp3/%s/%s/cover_%s_%s",
                safeArtist, safeAlbum,
                UUID.randomUUID(), origCover);

        // 4. Upload cover lên S3
        ObjectMetadata meta = new ObjectMetadata();
        meta.setContentLength(coverPart.getSize());
        meta.setContentType(coverPart.getContentType());
        try ( InputStream in = coverPart.getInputStream()) {
            s3.putObject(AWSUtil.BUCKET, coverKey, in, meta);
        }
        String coverUrl = s3.getUrl(AWSUtil.BUCKET, coverKey).toString();
        // 5. Lưu vào DB
        Albums album = new Albums();
        album.setName(albumName);
        album.setImg(coverUrl);
        album.setArtist(artist);
        int newAlbumId = albumDAO.insertAlbum(album);
        if (newAlbumId < 0) {
            request.setAttribute("error", "Tạo album không thành công.");
            request.getRequestDispatcher("/WEB-INF/upload/uploadAlbum.jsp")
                    .forward(request, response);
            return;
        }
        session.setAttribute("loggedInArtist", artist);
        loadList(request, artist);
        // 6. Chuyển về trang artist với danh sách mới
        response.sendRedirect(request.getContextPath() + "/artist");
    }
}
