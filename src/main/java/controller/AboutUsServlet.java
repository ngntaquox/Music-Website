/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to view the license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * This servlet handles requests to the "About Us" page. It is mapped to the URL
 * pattern "/about-us".
 *
 * Author: Group 4
 */
@WebServlet(name = "AboutUsServlet", urlPatterns = {"/about-us"})
public class AboutUsServlet extends HttpServlet {

    /**
     * Handles HTTP GET requests.
     *
     * @param request The HttpServletRequest object that contains the request
     * the client made
     * @param response The HttpServletResponse object that contains the response
     * to the client
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Forward the request to the aboutus.html page
        request.getRequestDispatcher("aboutus.html").forward(request, response);
    }

}
