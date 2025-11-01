/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/license-default.txt to change this license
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
 * Servlet for displaying the role confirmation page. This servlet forwards both
 * GET and POST requests to the confirm_role.jsp page, which likely allows the
 * user to confirm their role (e.g., Artist or User).
 *
 * Author: Group 4
 */
@WebServlet(name = "ConfirmServlet", urlPatterns = {"/confirm"})
public class ConfirmServlet extends HttpServlet {

    /**
     * Handles the HTTP <code>GET</code> method. Forwards the request to the
     * confirm_role.jsp page.
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/confirm_role.jsp").forward(request, response);
    }

    /**
     * Handles the HTTP <code>POST</code> method. Also forwards the request to
     * the confirm_role.jsp page. This can be used after a form submission or
     * redirection.
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/confirm_role.jsp").forward(request, response);
    }
}
