/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import dao.AlbumDAO;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.List;
import model.Albums;

/**
 * This servlet handles requests to view albums. It fetches all albums and the
 * latest 10 albums, then forwards the data to the JSP page for rendering.
 *
 * Author: Group 4
 */
@WebServlet(name = "AlbumServlet", urlPatterns = {"/album"})
public class AlbumServlet extends HttpServlet {

    /**
     * Handles HTTP GET requests. Retrieves album data and forwards it to the
     * JSP page.
     *
     * @param request the HttpServletRequest object
     * @param response the HttpServletResponse object
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Create an instance of AlbumDAO to access album data
        AlbumDAO dao = new AlbumDAO();

        // Get the full list of albums from the database
        List<Albums> list = dao.getAll();
        request.setAttribute("albumList", list); // Set it as a request attribute for the JSP page

        // Get the latest 10 albums
        List<Albums> latest = dao.getTop10Latest();
        request.setAttribute("Top10Lastest", latest); // Set it as another request attribute

        // Forward the request to the JSP page for rendering album list
        request.getRequestDispatcher("/WEB-INF/album/AlbumList.jsp").forward(request, response);
    }

    /**
     * Handles HTTP POST requests. Redirects the user to the "display" page.
     *
     * @param request the HttpServletRequest object
     * @param response the HttpServletResponse object
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Redirect to another page (could be a default display page or handler)
        response.sendRedirect("display");
    }

}
