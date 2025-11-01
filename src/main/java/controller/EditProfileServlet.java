package controller;

import com.amazonaws.services.s3.AmazonS3;
import com.amazonaws.services.s3.model.ObjectListing;
import com.amazonaws.services.s3.model.ObjectMetadata;
import com.amazonaws.services.s3.model.S3ObjectSummary;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Artists;
import dao.ArtistDAO;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import java.io.InputStream;
import java.sql.SQLException;
import util.AWSUtil;

/**
 * Servlet for handling artist/user profile editing, including image upload to
 * AWS S3 and updating display name.
 *
 * @author Group 4
 */
@WebServlet(name = "EditProfileServlet", urlPatterns = {"/edit-profile"})
@MultipartConfig
public class EditProfileServlet extends HttpServlet {

    /**
     * Handles GET requests: Load the current profile info for editing.
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            // Redirect to login if user is not logged in
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");
        String userType = (String) session.getAttribute("userType");

        // Load user profile based on user type
        if ("artist".equals(userType)) {
            ArtistDAO artistDAO = new ArtistDAO();
            Artists artist = artistDAO.getById(userId);
            request.setAttribute("displayName", artist.getName());
            request.setAttribute("avatar", artist.getImg());
        } else if ("user".equals(userType)) {
            dao.UserDAO userDAO = new dao.UserDAO();
            model.Users user = userDAO.getUserById(userId);
            request.setAttribute("displayName", user.getName());
            request.setAttribute("avatar", user.getImg());
        } else {
            // Invalid user type, redirect to main
            response.sendRedirect("main");
            return;
        }

        // Forward to the profile editing JSP
        request.getRequestDispatcher("/WEB-INF/change.jsp").forward(request, response);
    }

    /**
     * Handles POST requests: Process form submission to update profile.
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            // Redirect to login if not logged in
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");
        String userType = (String) session.getAttribute("userType");
        String name = request.getParameter("displayName");
        String username = (String) session.getAttribute("userName");

        // Construct S3 folder path based on user type and name
        String folderName = "img/" + userType + "/" + username.toUpperCase().replaceAll("\\s+", "") + "/";

        // Validate the display name
        if (name == null || name.trim().isEmpty() || !name.matches("^[\\p{L}0-9\\s]+$")) {
            request.setAttribute("error", "Invalid name. Cannot be blank or contain special characters.");
            doGet(request, response);
            return;
        }

        Part filePart = request.getPart("avatar");
        if (filePart == null) {
            request.setAttribute("error", "Invalid file. Cannot be blank!");
            doGet(request, response);
            return;
        }

        // Use current image if no new one is uploaded
        String fileUrl = (String) session.getAttribute("avatar");
        String contentType = filePart.getContentType();

        // Validate image type
        if (!contentType.startsWith("image/") && (fileUrl.isEmpty() || fileUrl.isBlank())) {
            request.setAttribute("error", "Invalid file. Must be an image.");
            doGet(request, response);
            return;
        }

        // If new file is uploaded, handle upload to AWS S3
        if (filePart != null && filePart.getSize() > 0) {
            AmazonS3 s3Client = AWSUtil.getS3Client();
            String bucket = AWSUtil.BUCKET;

            // Delete old image from S3
            ObjectListing listing = s3Client.listObjects(bucket, folderName);
            for (S3ObjectSummary obj : listing.getObjectSummaries()) {
                if (!obj.getKey().endsWith("/")) {
                    s3Client.deleteObject(bucket, obj.getKey());
                }
            }

            // Upload new image to S3
            String fileName = filePart.getSubmittedFileName();
            String newKey = folderName + fileName;
            ObjectMetadata metadata = new ObjectMetadata();
            metadata.setContentLength(filePart.getSize());
            metadata.setContentType(filePart.getContentType());

            try ( InputStream input = filePart.getInputStream()) {
                s3Client.putObject(bucket, newKey, input, metadata);
            }

            // Get public URL of new image
            fileUrl = s3Client.getUrl(bucket, newKey).toString();
        }

        // Update profile info in database (name and avatar URL)
        boolean updated = false;
        try {
            if ("artist".equals(userType)) {
                ArtistDAO dao = new ArtistDAO();
                updated = dao.updateProfile(fileUrl, name, userId);
            } else if ("user".equals(userType)) {
                dao.UserDAO dao = new dao.UserDAO();
                updated = dao.updateProfile(fileUrl, name, userId);
            }
        } catch (SQLException ex) {
            log("Error updating profile", ex);
        }

        if (updated) {
            // Update session with new info
            session.setAttribute("avatar", fileUrl);
            session.setAttribute("name", name);
        }

        // Redirect user back to their profile page
        if ("artist".equals(userType)) {
            response.sendRedirect(request.getContextPath() + "/artist?id=" + userId);
        } else if ("user".equals(userType)) {
            response.sendRedirect(request.getContextPath() + "/user?id=" + userId);
        } else {
            response.sendRedirect(request.getContextPath() + "/main");
        }
    }

    @Override
    public String getServletInfo() {
        return "Servlet that handles editing of user or artist profile with AWS S3 avatar upload.";
    }
}
