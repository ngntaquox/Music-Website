/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Artists;
import model.Users;
import server.LoginServer;

/**
 * @author Group 4
 */
@WebServlet(name = "LoginServlet", urlPatterns = {"/login"})
public class LoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        if (username == null || username.isEmpty() || password == null || password.isEmpty()) {
            request.setAttribute("errorMessage", "Vui lòng điền đầy đủ thông tin.");

            // Forward back to login.jsp to display error message
            request.getRequestDispatcher("/WEB-INF/login.jsp").forward(request, response);
        }

        System.out.println("Nhận được: username = " + username + ", password = " + password);

        System.out.println("--- Bắt đầu xử lý POST trong LoginServlet ---");
        System.out.println("Username: " + username);
        System.out.println("Password: " + password);
        String pwd = util.HashPwdUtil.hashMd5(password);
        LoginServer loginServer = new LoginServer();
        Object authenticatedUser = loginServer.authenticate(username, pwd);

        System.out.println("Kết quả xác thực: " + (authenticatedUser != null ? "Thành công" : "Thất bại"));
        if (authenticatedUser != null) {
            HttpSession session = request.getSession();

            if (authenticatedUser instanceof Users) {
                Users user = (Users) authenticatedUser;
                session.setAttribute("loggedUser", user);
                session.setAttribute("userId", user.getUserId());
                session.setAttribute("roleUser", "user");
                session.setAttribute("userType", "user");
                session.setAttribute("name1", user.getName());
                session.setAttribute("userName", user.getUserName());
                System.out.println(user.getImg());
                session.setAttribute("avatar", user.getImg());
                Cookie cookie = new Cookie("username", user.getUserName());
                cookie.setMaxAge(3600 * 24);
                if ("admin".equals(user.getRole())) {
                    session.setAttribute("role", user.getRole());
                    System.out.println("Đăng nhập thành công với vai trò Admin");
                }
                session.setAttribute("roler", user.getRole());
                System.out.println("Đăng nhập thành công với vai trò User");
                response.sendRedirect("main");
            } else if (authenticatedUser instanceof Artists) {
                Artists artist = (Artists) authenticatedUser;
                session.setAttribute("loggedUser", artist);
                session.setAttribute("userId", artist.getArtistId());
                session.setAttribute("userType", "artist");
                session.setAttribute("userName", artist.getUserName());
                session.setAttribute("name1", artist.getName());
                session.setAttribute("avatar", artist.getImg());
                Cookie cookie = new Cookie("username", artist.getUserName());
                cookie.setMaxAge(3600 * 24);
                System.out.println("Đăng nhập thành công với vai trò Artist");
                response.sendRedirect(request.getContextPath() + "/main");
            }
        } else {
            // Đăng nhập THẤT BẠI
            // (authenticatedUser là NULL)
            System.out.println("Đăng nhập thất bại: Tên đăng nhập hoặc mật khẩu không đúng.");
            request.setAttribute("errorMessage", "Tên đăng nhập hoặc mật khẩu không đúng.");

            // Sử dụng forward thay vì redirect để giữ lại errorMessage
            request.getRequestDispatcher("/WEB-INF/login.jsp").forward(request, response);
        }

        // Dòng debug cuối
        System.out.println("--- Kết thúc doPost ---");
    }

}
