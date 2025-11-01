package controller;

/**
 * @author Group 4
 */
import com.amazonaws.auth.AWS3Signer;
import com.amazonaws.services.s3.AmazonS3;
import com.amazonaws.services.s3.model.CopyObjectRequest;
import com.amazonaws.services.s3.model.ListObjectsV2Request;
import com.amazonaws.services.s3.model.ListObjectsV2Result;
import com.amazonaws.services.s3.model.ObjectMetadata;
import com.amazonaws.services.s3.model.S3ObjectSummary;
import dao.AlbumDAO;
import dao.TrackDAO;
import dao.ArtistDAO;
import util.AWSUtil;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import java.io.InputStream;
import java.net.URLEncoder;
import java.nio.file.Paths;
import java.sql.SQLException;
import java.text.Normalizer;
import java.util.UUID;
import model.Albums;
import model.Artists;
import model.Tracks;
import util.AudioUtil;

/**
 * ArtistServlet handles requests for artist-related operations such as: -
 * Displaying artist page - Uploading/editing/deleting albums and tracks -
 * Managing file uploads to AWS S3 (MP3 and cover images)
 */
@WebServlet(name = "ArtistServlet", urlPatterns = {"/artist"})
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024, // 1MB
        maxFileSize = 50 * 1024 * 1024, // 50MB
        maxRequestSize = 100 * 1024 * 1024 // 100MB
)
public class ArtistServlet extends HttpServlet {

    // AWS S3 client for file operations
    private final AmazonS3 s3 = AWSUtil.getS3Client();
    // DAO to handle artist database operations
    private final ArtistDAO artistDAO = new ArtistDAO();

    /**
     * Handles GET requests (rendering artist page, loading albums/tracks, and
     * serving edit/upload views).
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 1. Verify user session
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loggedUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // 2. Fetch artist by ID or from session if no ID provided
        String idParam = request.getParameter("id");
        request.setAttribute("id", idParam);

        Artists artist;
        if (idParam != null) {
            try {
                int id = Integer.parseInt(idParam);
                artist = artistDAO.getById(id);
            } catch (NumberFormatException e) {
                // If ID is invalid, show artist page with no artist info
                request.getRequestDispatcher("/WEB-INF/artist/artist.jsp")
                        .forward(request, response);
                return;
            }
            if (artist == null) {
                request.getRequestDispatcher("/WEB-INF/artist/artist.jsp")
                        .forward(request, response);
                return;
            }
        } else {
            // Default to logged-in artist
            artist = (Artists) session.getAttribute("loggedUser");
        }
        request.setAttribute("artist", artist);
        // 3. Handle different views (upload, edit, delete, etc.)
        String view = request.getParameter("view");
        // Upload single track view
        if ("single".equals(view)) {
            request.setAttribute("existingAlbumId", null);
            request.getRequestDispatcher("/WEB-INF/upload/uploadSingle.jsp")
                    .forward(request, response);
            return;
        }
        // Upload album view
        if ("album".equals(view)) {
            request.getRequestDispatcher("/WEB-INF/upload/uploadAlbum.jsp")
                    .forward(request, response);
            return;
        }
        // Add track to album view
        if ("addTrack".equals(view)) {
            String sAlbumId = request.getParameter("albumId");
            request.setAttribute("existingAlbumId", sAlbumId);
            request.getRequestDispatcher("/WEB-INF/upload/uploadSingle.jsp")
                    .forward(request, response);
            return;
        }
        // Edit track view
        if ("editTrack".equals(view)) {
            int trackId = Integer.parseInt(request.getParameter("trackId"));
            TrackDAO trackDAO = new TrackDAO();
            Tracks track = trackDAO.getTrackById(trackId);
            request.setAttribute("trackId", trackId);
            request.setAttribute("name", track.getName());
            request.setAttribute("img", track.getImg());
            request.getRequestDispatcher("/WEB-INF/edit/edit.jsp").forward(request, response);
            return;
        }
        // Delete track view
        if ("deleteTrack".equals(view)) {
            int trackId = Integer.parseInt(request.getParameter("trackId"));
            TrackDAO trackDAO = new TrackDAO();
            Tracks track = trackDAO.getTrackById(trackId);
            request.setAttribute("trackId", trackId);
            request.setAttribute("name", track.getName());
            request.setAttribute("img", track.getImg());
            request.getRequestDispatcher("/WEB-INF/delete.jsp").forward(request, response);
            return;
        }
        // Edit album view
        if ("editAlbum".equals(view)) {
            int albumId = Integer.parseInt(request.getParameter("albumId"));
            AlbumDAO albumDAO = new AlbumDAO();
            Albums editAlbum = albumDAO.getAlbumById(albumId);
            request.setAttribute("editAlbum", editAlbum);
            request.getRequestDispatcher("/WEB-INF/editAlbum.jsp").forward(request, response);
            return;
        }
        // Delete album view
        if ("deleteAlbum".equals(view)) {
            int albumId = Integer.parseInt(request.getParameter("albumId"));
            AlbumDAO albumDAO = new AlbumDAO();
            Albums albums = albumDAO.getAlbumById(albumId);
            request.setAttribute("albumId", albumId);
            request.setAttribute("albumname", albums.getName());
            request.setAttribute("albumimg", albums.getImg());
            request.getRequestDispatcher("/WEB-INF/deleteAlbum.jsp").forward(request, response);
            return;
        }
        // 4. Load main data for artist page
        AlbumDAO albumDAO = new AlbumDAO();
        TrackDAO trackDAO = new TrackDAO();

        try {
            // 4.1 Load all albums and tracks of the artist
            List<Albums> albums = albumDAO.getAlbumsByArtistId(artist.getArtistId());
            request.setAttribute("albumList", albums);
            List<Tracks> allTracks = trackDAO.getListTracksByArtistId(artist.getArtistId());
            request.setAttribute("allTracks", allTracks);
            System.out.println("size cuar all track " + allTracks.size());
            List<Tracks> displayList = trackDAO.getAll();
            request.setAttribute("displayList", displayList);
            System.out.println("++++++++++++++++++++");
            System.out.println(displayList.size());
            // 4.2 If view=albumTracks, load tracks of specific album
            if ("albumTracks".equals(view)) {
                String sAlbumId = request.getParameter("albumId");
                if (sAlbumId != null && !sAlbumId.isBlank()) {
                    int albumId = Integer.parseInt(sAlbumId);
                    List<Tracks> albumTracks = trackDAO.getTrackOfAlbum(albumId);
                    Albums currentAlbum = albumDAO.getAlbumById(albumId);
                    request.setAttribute("currentAlbum", currentAlbum);
                    request.setAttribute("listTracks", albumTracks);
                }
            }
        } catch (Exception ex) {
            // Log error and notify user
            log("Lỗi khi load data", ex);
            request.setAttribute("error", "Không thể tải dữ liệu.");
        }

        // 5. Forward về JSP
        request.getRequestDispatcher("/WEB-INF/artist/artist.jsp")
                .forward(request, response);
    }

    /**
     * Handles POST requests (CRUD operations for albums and tracks).
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        // 1. Kiểm tra session
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loggedUser") == null || !"artist".equals(session.getAttribute("userType"))) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // 2. Lấy artist từ session
        Artists artist = (Artists) session.getAttribute("loggedUser");
        String view = request.getParameter("view");

        // === DELETE ALBUM ===
        AlbumDAO album = new AlbumDAO();
        if ("deleteAlbum".equals(view)) {
            AWSUtil s3 = new AWSUtil();
            int albumId = Integer.parseInt(request.getParameter("albumId"));
            AlbumDAO dao = new AlbumDAO();
            Albums albums = dao.getAlbumById(albumId);
            String albumName = albums.getName();

            String username = (String) session.getAttribute("userName");
            String folderMp3 = "msmp3/" + username + "/" + URLEncoder.encode(albumName, "UTF-8") + "/";
            s3.deleteFolder(folderMp3);
            album.deleteAlbum(albumId);
            response.sendRedirect(request.getContextPath() + "/artist");
            return;
        }

        // === EDIT ALBUM ===
        if ("editAlbum".equals(view)) {
            System.out.println("sai 0");
            // 1. Parse albumId và lấy album cũ
            int albumId = Integer.parseInt(request.getParameter("albumId"));
            AlbumDAO albumDAO = new AlbumDAO();
            Albums oldAlbum = albumDAO.getAlbumById(albumId);
            if (oldAlbum == null) {
                System.out.println("sai 1");
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Album không tồn tại");
                return;
            }
            String newAlbumName = request.getParameter("albumName").trim();
            if (newAlbumName == null || newAlbumName.trim().isEmpty()) {
                System.out.println("sai 2");
                request.setAttribute("error", "Invalid name. Cannot be blank!");
                request.getRequestDispatcher("/WEB-INF/editAlbum.jsp").forward(request, response);
                return;
            }
            System.out.println(">>> newAlbumName = '" + newAlbumName + "'");

            if (!newAlbumName.matches("[\\p{L}0-9 _\\-]+")) {
                System.out.println("sai 3");
                String url = String.format("artist?albumId=%d&view=editAlbum", albumId);
                request.setAttribute("error", "Invalid name. Cannot contain special characters.");
                response.sendRedirect(url);
//                request.getRequestDispatcher("/WEB-INF/editAlbum.jsp").forward(request, response);
                return;
            }

            // 2b. Validate coverPart nếu có
            Part coverPart = request.getPart("albumCover");
            System.out.println(">>> coverPart size = " + coverPart.getSize());
            if (coverPart != null && coverPart.getSize() > 0) {
                String contentType = coverPart.getContentType();
                if (contentType == null || !contentType.startsWith("image/")) {
                    request.setAttribute("error", "Invalid image file (only jpg, png, gif…).");
                    request.getRequestDispatcher("/WEB-INF/editAlbum.jsp").forward(request, response);
                    return;
                }
                // 2. Lấy tên mới và file cover (nếu có)

                String newCoverUrl = oldAlbum.getImg();

                // 3. Tạo safeArtist và safeAlbum giống UploadTrackServlet
                String safeArtist = URLEncoder.encode(artist.getUserName(), "UTF-8");
                String safeOldRaw = URLEncoder.encode(oldAlbum.getName(), "UTF-8");  // ví dụ "Ai+biet"
                String safeNewRaw = URLEncoder.encode(newAlbumName, "UTF-8");

                String oldPrefix = String.format("msmp3/%s/%s/", safeArtist, safeOldRaw);
                String newPrefix = String.format("msmp3/%s/%s/", safeArtist, safeNewRaw);

                // 4. Nếu folder thay đổi, copy+delete trên S3 và update DB
                if (!safeOldRaw.equals(safeNewRaw)) {
                    // 4.1 Copy + Delete tất cả object từ oldPrefix → newPrefix
                    ListObjectsV2Request listReq = new ListObjectsV2Request()
                            .withBucketName(AWSUtil.BUCKET)
                            .withPrefix(oldPrefix);
                    ListObjectsV2Result listRes;
                    do {
                        listRes = s3.listObjectsV2(listReq);
                        for (S3ObjectSummary obj : listRes.getObjectSummaries()) {
                            String oldKey = obj.getKey();
                            String newKey = newPrefix + oldKey.substring(oldPrefix.length());
                            s3.copyObject(new CopyObjectRequest(
                                    AWSUtil.BUCKET, oldKey,
                                    AWSUtil.BUCKET, newKey));
                            s3.deleteObject(AWSUtil.BUCKET, oldKey);
                        }
                        listReq.setContinuationToken(listRes.getNextContinuationToken());
                    } while (listRes.isTruncated());

                    // 4.2 Cập nhật đường dẫn trong DB cho tất cả tracks của album
                    TrackDAO trackDAO = new TrackDAO();
                    try {
                        trackDAO.updatePathsForAlbum(albumId, oldPrefix, newPrefix);
                    } catch (SQLException ex) {
                        log("Lỗi update đường dẫn tracks", ex);
                    }
                }

                // 5. Upload cover mới nếu có
                if (coverPart != null && coverPart.getSize() > 0) {
                    // Xóa cover cũ
                    if (oldAlbum.getImg() != null) {
                        String oldKey = AWSUtil.extractKeyFromUrl(oldAlbum.getImg());
                        s3.deleteObject(AWSUtil.BUCKET, oldKey);
                    }
                    // Upload file cover mới vào newPrefix
                    String orig = Paths.get(coverPart.getSubmittedFileName())
                            .getFileName().toString();

                    // THÊM DÒNG NÀY: Mã hóa tên file để nhất quán với track đã upload
                    String safeOrig = URLEncoder.encode(orig, "UTF-8");

                    // Sửa lại dòng này để dùng tên file đã mã hóa
                    String coverKey = newPrefix + "cover_" + UUID.randomUUID() + "_" + safeOrig;
                    ObjectMetadata meta = new ObjectMetadata();
                    meta.setContentType(coverPart.getContentType());
                    meta.setContentLength(coverPart.getSize());
                    try ( InputStream in = coverPart.getInputStream()) {
                        s3.putObject(AWSUtil.BUCKET, coverKey, in, meta);
                    }
                    newCoverUrl = s3.getUrl(AWSUtil.BUCKET, coverKey).toString();
                }
                System.out.println(albumId + " " + newAlbumName + " " + newCoverUrl);

                // 6. Cập nhật Album trong DB (tên + cover)
                albumDAO.updateAlbum(albumId, newAlbumName, newCoverUrl);

                // 7. Message và redirect
                session.setAttribute("message", "Album và tracks đã cập nhật thành công!");
                response.sendRedirect(request.getContextPath() + "/artist");
                return;
            }
            System.out.println("sai 4");
        }

        // === DELETE TRACK ===
        TrackDAO trackDAO = new TrackDAO();
        if ("deleteTrack".equals(view)) {
            AWSUtil s3 = new AWSUtil();
            AlbumDAO dao = new AlbumDAO();
            int trackId = Integer.parseInt(request.getParameter("trackId"));
            Tracks oldTrack = trackDAO.getTrackById(trackId);
            String albumName = "Singles";
            if (oldTrack.getAlbum() != null) {
                albumName = oldTrack.getAlbum().getName();
            }
            String trackName = Normalizer.normalize(oldTrack.getName(), Normalizer.Form.NFD).replaceAll("\\p{M}", "").toLowerCase().replaceAll("[^a-z0-9]+", "-").replaceAll("(^-|-$)", "");

            String username = (String) session.getAttribute("userName");

            if ("Singles".equals(albumName)) {
                String folderMp3Single = "msmp3/" + username + "/" + "Singles" + "/" + trackName;
                s3.deleteFolder(folderMp3Single);

            } else {
                String folderMp3 = "msmp3/" + username + "/" + URLEncoder.encode(albumName, "UTF-8") + "/" + trackName;
                s3.deleteFolder(folderMp3);
            }
            trackDAO.deleteTrack(trackId);
            response.sendRedirect(request.getContextPath() + "/artist");
            return;
        }

        // === EDIT TRACK ===
        if ("editTrack".equals(view)) {
            System.out.println("helllo");
            try {
                int trackId = Integer.parseInt(request.getParameter("trackId"));
                Tracks oldTrack = trackDAO.getTrackById(trackId);
                if (oldTrack == null) {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND, "Track không tồn tại");
                    return;
                }
                String newNameRaw = request.getParameter("name");
                String newName = (newNameRaw != null) ? newNameRaw.trim() : "";
                if (newName.isEmpty()) {
                    request.setAttribute("error", "Invalid name. Cannot be blank!");
                    doGet(request, response);
                    return;
                }
                if (!newName.matches("^[\\p{L}0-9\\s]+$")) {
                    request.setAttribute("error", "Invalid name. Cannot be contain special characters.");
                    doGet(request, response);
                    return;
                }
                Part imgPart = request.getPart("trackImg");
                Part mp3Part = request.getPart("trackFile");
                if (imgPart != null && imgPart.getSize() > 0) {
                    String imgType = imgPart.getContentType();
                    if (!imgType.startsWith("image/")) {
                        request.setAttribute("error", "Invalid file (jpg, png, gif…).");
                        doGet(request, response);
                        return;
                    }
                }
                if (mp3Part != null && mp3Part.getSize() > 0) {
                    String mp3Type = mp3Part.getContentType();
                    if (!mp3Type.startsWith("audio/")) {
                        request.setAttribute("error", "Invalid file (mp3, wav…).");
                        doGet(request, response);
                        return;
                    }
                }

                String newImgUrl = oldTrack.getImg();
                String newFileUrl = oldTrack.getFilePath();

                // 3. Chuẩn bị các tham số S3
                String safeArtist = URLEncoder.encode(artist.getUserName(), "UTF-8");
                Albums albumObj = oldTrack.getAlbum();
                System.out.println(">>> DEBUG albumObj: " + albumObj);
                System.out.println(">>> DEBUG albumObj.getName(): "
                        + (albumObj != null ? albumObj.getName() : "albumObj null"));

                // Xác định rawAlbum an toàn
                String rawAlbum;
                if (albumObj != null && albumObj.getName() != null) {
                    rawAlbum = albumObj.getName();
                } else {
                    rawAlbum = "Singles";
                }
                System.out.println(">>> DEBUG rawAlbum after fix: " + rawAlbum);

                // Encode album
                String safeAlbum = URLEncoder.encode(rawAlbum, "UTF-8");
                System.out.println(">>> DEBUG safeAlbum (encoded): " + safeAlbum);
                // slug track mới từ tên mới
                String newSlug = Normalizer.normalize(newName, Normalizer.Form.NFD)
                        .replaceAll("\\p{M}", "")
                        .toLowerCase()
                        .replaceAll("[^a-z0-9]+", "-")
                        .replaceAll("(^-|-$)", "");

                if (imgPart != null && imgPart.getSize() > 0) {
                    // Xóa file cover cũ
                    if (oldTrack.getImg() != null) {
                        String oldKey = AWSUtil.extractKeyFromUrl(oldTrack.getImg());
                        s3.deleteObject(AWSUtil.BUCKET, oldKey);
                    }
                    // Upload file mới
                    String origImg = Paths.get(imgPart.getSubmittedFileName()).getFileName().toString();
                    String imgKey = String.format("msmp3/%s/%s/%s/cover_%s",
                            safeArtist, safeAlbum, newSlug,
                            UUID.randomUUID() + "_" + origImg);
                    ObjectMetadata imgMeta = new ObjectMetadata();
                    imgMeta.setContentLength(imgPart.getSize());
                    imgMeta.setContentType(imgPart.getContentType());
                    try ( InputStream in = imgPart.getInputStream()) {
                        s3.putObject(AWSUtil.BUCKET, imgKey, in, imgMeta);
                    }
                    newImgUrl = s3.getUrl(AWSUtil.BUCKET, imgKey).toString();
                }

                if (mp3Part != null && mp3Part.getSize() > 0) {
                    // Xóa file MP3 cũ
                    if (oldTrack.getFilePath() != null) {
                        String oldMp3Key = AWSUtil.extractKeyFromUrl(oldTrack.getFilePath());
                        s3.deleteObject(AWSUtil.BUCKET, oldMp3Key);
                    }
                    // Upload MP3 mới
                    String origMp3 = Paths.get(mp3Part.getSubmittedFileName()).getFileName().toString();
                    String mp3Key = String.format("msmp3/%s/%s/%s/%s",
                            safeArtist, safeAlbum, newSlug,
                            UUID.randomUUID() + "_" + origMp3);
                    ObjectMetadata mp3Meta = new ObjectMetadata();
                    mp3Meta.setContentLength(mp3Part.getSize());
                    mp3Meta.setContentType(mp3Part.getContentType());
                    try ( InputStream in = mp3Part.getInputStream()) {
                        s3.putObject(AWSUtil.BUCKET, mp3Key, in, mp3Meta);
                    }
                    newFileUrl = s3.getUrl(AWSUtil.BUCKET, mp3Key).toString();
                }

                // 6. Lấy duration (nếu cần cập nhật)
                String duration = AudioUtil.getDuration(newFileUrl);

                // 7. Cập nhật vào database
                trackDAO.updateTrack(newName, newImgUrl, newFileUrl, duration, trackId);

                // 8. Chuyển hướng về trang artist với message
                session.setAttribute("message", "Cập nhật thành công!");
                response.sendRedirect(request.getContextPath() + "/artist");
            } catch (Exception ex) {
                log("Lỗi khi cập nhật track", ex);
                request.setAttribute("error", "Cập nhật thất bại: " + ex.getMessage());
                request.getRequestDispatcher("/WEB-INF/edit/edit.jsp").forward(request, response);
            }
            return;
        }
        doGet(request, response);
    }
}
