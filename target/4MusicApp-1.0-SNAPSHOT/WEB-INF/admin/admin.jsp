<%-- 
    Document   : admin
    Created on : Jul 15, 2025, 5:57:46 PM
    Author     : Nguyen Trung Kien - CE190036
--%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Admin Panel</title>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
        <style>
            .admin-container {
                display: flex;
                justify-content: space-between;
                gap: 40px;
                padding: 40px;
            }
            .list-section {
                flex: 1;
                border: 1px solid #ddd;
                border-radius: 10px;
                padding: 20px;
            }
            .user-img {
                width: 50px;
                height: 50px;
                object-fit: cover;
                border-radius: 50%;
            }
            .header {
                font-weight: bold;
                font-size: 1.2rem;
                margin-bottom: 20px;
            }
        </style>
    </head>
    <body>
        <a href=" <%= request.getContextPath()%>/main ">Back Home</a>
        <div class="container admin-container">
            <!-- Artist list -->
            <div class="list-section">
                <div class="header">Artist List</div>
                <table class="table table-hover">
                    <thead>
                        <tr>
                            <th>Avatar</th>
                            <th>Name</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="artist" items="${artistList}">
                            <tr>
                                <td><img src="${artist.img}" alt="${artist.name}" class="user-img"></td>
                                <td>${artist.name}</td>
                                <td>
                                    <form action="delete-account" method="post">
                                        <input type="hidden" name="artistId" value="${artist.artistId}">
                                        <input type="hidden" name="userName" value="${artist.userName}">
                                        <button type="submit" class="btn btn-danger btn-sm">Delete</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>

            <!-- User list -->
            <div class="list-section">
                <div class="header">User List</div>
                <table class="table table-hover">
                    <thead>
                        <tr>
                            <th>Avatar</th>
                            <th>Name</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                    <form action="delete-account" method="post">
                        <c:forEach var="user" items="${userList}">
                            <c:if test="${user.role ne 'admin'}">
                                <tr>
                                    <td><img src="${user.img}" alt="${user.name}" class="user-img"/></td>
                                    <td>${user.name}</td>
                                    <td>
                                        <form action="delete-account" method="post">
                                            <input type="hidden" name="userId"   value="${user.userId}"/>
                                            <input type="hidden" name="userName" value="${user.userName}"/>
                                            <button type="submit" class="btn btn-danger btn-sm">Delete</button>
                                        </form>
                                    </td>
                                </tr>
                            </c:if>
                        </c:forEach>

                    </form>
                    </tbody>
                </table>
            </div>
        </div>

    </body>
</html>
