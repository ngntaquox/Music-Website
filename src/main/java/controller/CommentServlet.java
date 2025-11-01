/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import com.google.gson.Gson;
import dao.CommentDAO;
import dao.TrackDAO;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import model.Artists;
import model.Comments;
import model.Users;

/**
 * @author Group 4
 */
@WebServlet(name = "CommentServlet", urlPatterns = {"/comments"}) // Maps servlet to "/comments"
public class CommentServlet extends HttpServlet {

    /**
     * Handles both GET and POST requests
     */
    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        Gson gson = new Gson();

        Map<String, Object> responseData = new HashMap<>();

        try {
            String action = request.getParameter("action");
            String trackIdStr = request.getParameter("trackId");
            int trackId = -1;

            // Validate and parse trackId
            if (trackIdStr != null && !trackIdStr.isEmpty()) {
                try {
                    trackId = Integer.parseInt(trackIdStr);
                } catch (NumberFormatException e) {
                    responseData.put("status", "error");
                    responseData.put("message", "Invalid track ID format.");
                    response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    out.print(gson.toJson(responseData));
                    return;
                }
            } else {
                responseData.put("status", "error");
                responseData.put("message", "Track ID is required.");
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.print(gson.toJson(responseData));
                return;
            }

            CommentDAO commentDAO = new CommentDAO();
            TrackDAO trackDAO = new TrackDAO(); // For possible future use (e.g., fetching track info)

            // Handle add comment
            if ("add".equals(action)) {
                HttpSession session = request.getSession();
                Object loggedUserObject = session.getAttribute("loggedUser");
                String commentContent = request.getParameter("commentContent");

                Integer userIdForComment = null;
                Integer artistIdForComment = null;

                // Identify logged in user or artist
                if (loggedUserObject instanceof Users) {
                    Users userCmt = (Users) loggedUserObject;
                    userIdForComment = userCmt.getUserId();
                } else if (loggedUserObject instanceof Artists) {
                    Artists artistCmt = (Artists) loggedUserObject;
                    artistIdForComment = artistCmt.getArtistId();
                }

                // Validate comment content and user
                if ((userIdForComment != null || artistIdForComment != null) && commentContent != null && !commentContent.trim().isEmpty()) {
                    commentContent = commentContent.trim();

                    if (commentContent.length() > 500) {
                        responseData.put("status", "error");
                        responseData.put("message", "Comment too long (max 500 characters).");
                        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                        out.print(gson.toJson(responseData));
                        return;
                    }
                    if (commentContent.length() < 1) {
                        responseData.put("status", "error");
                        responseData.put("message", "Comment cannot be empty.");
                        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                        out.print(gson.toJson(responseData));
                        return;
                    }

                    // Insert comment
                    int nextCommentId = commentDAO.getNextId();
                    boolean success = commentDAO.insertCmt(nextCommentId, trackId, userIdForComment, artistIdForComment, commentContent);

                    if (success) {
                        responseData.put("status", "success");
                        responseData.put("message", "Comment added successfully.");
                    } else {
                        responseData.put("status", "error");
                        responseData.put("message", "Failed to add comment to database.");
                        response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                    }
                } else {
                    responseData.put("status", "error");
                    if (userIdForComment == null && artistIdForComment == null) {
                        responseData.put("message", "You must be logged in to comment.");
                        response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                    } else {
                        responseData.put("message", "Comment content cannot be empty.");
                        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    }
                }
            } // Handle comment edit
            else if ("edit".equals(action)) {
                HttpSession session = request.getSession();
                Object loggedUserObject = session.getAttribute("loggedUser");

                String commentContent = request.getParameter("commentContent");
                int commentId = Integer.parseInt(request.getParameter("commentId"));

                boolean updated = commentDAO.updateCommentContent(commentId, commentContent);

                if (updated) {
                    responseData.put("status", "success");
                    responseData.put("message", "Comment updated successfully.");
                } else {
                    responseData.put("status", "error");
                    responseData.put("message", "Failed to update comment.");
                    response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                }
            } // Handle comment delete
            else if ("delete".equals(action)) {
                int commentId = Integer.parseInt(request.getParameter("commentId"));

                boolean deleted = commentDAO.deleteComment(commentId);
                if (deleted) {
                    responseData.put("status", "success");
                    responseData.put("message", "Comment deleted successfully.");
                } else {
                    responseData.put("status", "error");
                    responseData.put("message", "Failed to delete comment.");
                    response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                }

                // Return updated comment list after deletion
                List<Comments> commentsList = commentDAO.getCommentsByTrackId(trackId);
                responseData.put("comments", commentsList);
            } // Handle unknown action
            else {
                responseData.put("status", "error");
                responseData.put("message", "Invalid action specified.");
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            }

            // Always return the updated comment list (ensures client UI stays up-to-date)
            List<Comments> commentsList = commentDAO.getCommentsByTrackId(trackId);
            responseData.put("comments", commentsList);

        } catch (Exception e) {
            responseData.put("status", "error");
            responseData.put("message", "An unexpected error occurred: " + e.getMessage());
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            e.printStackTrace();
        } finally {
            out.print(gson.toJson(responseData));
            out.flush();
            out.close();
        }
    }

    // Optionally used to fetch comments initially
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    // Used to handle comment actions (add/edit/delete)
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    public String getServletInfo() {
        return "Handles comment operations (add, edit, delete, load)";
    }
}
