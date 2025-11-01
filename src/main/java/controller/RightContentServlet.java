/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import dao.CommentDAO; // DAO for handling comment data from the database
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.List;
import model.Comments; // Model class representing a comment
import dao.RatingDAO; // DAO for handling rating data from the database

/**
 *
 * @author Group 4
 */
@WebServlet(name = "RightContentServlet", urlPatterns = {"/right"}) // Registering the servlet with the URL pattern "/right"
public class RightContentServlet extends HttpServlet {

    /**
     * Processes requests for both HTTP GET and POST methods.
     *
     * @param request the HttpServletRequest object
     * @param response the HttpServletResponse object
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    private void processRightContent(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RatingDAO ratingDao = new RatingDAO(); // Create DAO instance to access rating data
        String name = request.getParameter("name"); // Get track name from request
        String img = request.getParameter("img"); // Get image path from request
        String artist = request.getParameter("artist"); // Get artist name from request
        int trackId = Integer.parseInt(request.getParameter("trackId")); // Get track ID and parse it to int

        double avgRating = ratingDao.getAverageRating(trackId); // Get average rating of the track
        request.setAttribute("rating", avgRating); // Set rating as request attribute

        // ✅ Use request scope to share data with the JSP
        request.setAttribute("name", name); // Set track name attribute
        request.setAttribute("img", img); // Set image path attribute
        request.setAttribute("artist", artist); // Set artist name attribute
        request.setAttribute("trackId", trackId); // Set track ID attribute

        // Get comments from database
        CommentDAO cmt = new CommentDAO(); // Create DAO instance to access comment data
        List<Comments> comments = cmt.getCommentsByTrackId(trackId); // Get list of comments for the track
        System.out.println(comments.size()); // Debug: print number of comments
        request.setAttribute("comments", comments); // Set comments list as request attribute

        // Forward the request to the JSP page to display the right content
        request.getRequestDispatcher("/WEB-INF/include/rightcontent.jsp").forward(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRightContent(request, response); // Handle GET request using common logic
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRightContent(request, response); // Handle POST request using common logic
    }

    /**
     * Returns a short description of the servlet.
     *
     * @return a String containing servlet description
     */
    @Override
    public String getServletInfo() {
        return "Short description"; // Default servlet description
    }// </editor-fold>

}
