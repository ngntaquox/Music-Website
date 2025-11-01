/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import com.amazonaws.services.s3.AmazonS3;
import com.amazonaws.services.s3.model.ObjectMetadata;
import com.amazonaws.AmazonServiceException;
import util.AWSUtil;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Users;
import dao.UserDAO;
import dao.ArtistDAO;
import java.io.ByteArrayInputStream;
import java.io.InputStream;
import model.Artists;

/**
 * @author Group 4
 */
@WebServlet(name = "SigninServlet", urlPatterns = {"/signin"})
public class SigninServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String role = request.getParameter("role");
        if ("user".equals(role) || "artist".equals(role)) {
            request.setAttribute("role", role);
            request.getRequestDispatcher("/WEB-INF/signin.jsp").forward(request, response);
        } else {
            response.sendRedirect("confirm_role");
        }

    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String role = request.getParameter("role");
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        if (name == null || name.isEmpty() || email == null || email.isEmpty() || username == null || username.isEmpty() || password == null || password.isEmpty()) {
            request.setAttribute("error", "Vui lòng điền đầy đủ thông tin.");
            request.setAttribute("role", role); // Giữ lại role để truyền sang JSP
            request.getRequestDispatcher("/WEB-INF/signin.jsp").forward(request, response);
            return;
        }

        if (dao.UserDAO.isEmailExists(email)) {
            request.setAttribute("error", "Email đã tồn tại. Vui lòng nhập lại.");
            request.getRequestDispatcher("/WEB-INF/signin.jsp").forward(request, response);
            return;
        }

        if (!util.ValidationUtil.isValidEmail(email)) {
            request.setAttribute("error", "Định dạng email không hợp lệ. Vui lòng nhập lại.");
            request.getRequestDispatcher("/WEB-INF/signin.jsp").forward(request, response);
            return;
        }

        if (!util.ValidationUtil.isValidUsername(username)) {
            request.setAttribute("error", "Định dạng username không hợp lệ. Vui lòng nhập lại.");
            request.getRequestDispatcher("/WEB-INF/signin.jsp").forward(request, response);
            return;
        }

        if (dao.UserDAO.isUsernameExists(username)) {
            request.setAttribute("error", "Username đã tồn tại. Vui lòng nhập lại.");
            request.getRequestDispatcher("/WEB-INF/signin.jsp").forward(request, response);
            return;
        }

        // Tạo đối tượng user
        boolean success = false;

        if (role.equals("user")) {
            Users user = new Users(0, null, name, email, password, username, role);
            UserDAO dao = new UserDAO();
            success = dao.register(user);
        } else if (role.equals("artist")) {
            Artists artist = new Artists(0, null, name, email, password, username);
            ArtistDAO dao = new ArtistDAO();
            success = dao.register(artist);
        } else {
            System.out.println("Role: null");
            request.getRequestDispatcher("/WEB-INF/signin.jsp").forward(request, response);
        }

        if (success) {
            // --- BẮT ĐẦU PHẦN CODE TẠO THƯ MỤC S3 SỬ DỤNG AWSUtil ---
            try {
                // 1. Lấy S3 client từ lớp tiện ích 
                AmazonS3 s3Client = AWSUtil.getS3Client();

                // 2. Lấy tên bucket từ lớp tiện ích
                final String bucketName = AWSUtil.BUCKET;

                // 3. Tạo key cho "thư mục"
                final String folderKey = "img/" + role + "/" + username.toUpperCase().replaceAll("\\s+", "") + "/";

                // 4. Tạo một object metadata rỗng
                ObjectMetadata metadata = new ObjectMetadata();
                metadata.setContentLength(0);

                // 5. Tạo một input stream rỗng
                InputStream emptyContent = new ByteArrayInputStream(new byte[0]);

                // 6. Gọi hàm putObject để tạo thư mục
                s3Client.putObject(bucketName, folderKey, emptyContent, metadata);

                System.out.println("Successfully created folder '" + folderKey + "' in S3.");

            } catch (AmazonServiceException e) {
                // Ghi lại lỗi nếu không tạo được thư mục trên S3
                System.err.println("Error while creating S3 folder for user '" + username + "': " + e.getErrorMessage());
            }
            // --- KẾT THÚC PHẦN CODE S3 ---
            response.sendRedirect("login");
        } else {
            request.setAttribute("error", "Đăng ký thất bại.");
            request.getRequestDispatcher("/WEB-INF/signin.jsp").forward(request, response);
        }
    }

}
