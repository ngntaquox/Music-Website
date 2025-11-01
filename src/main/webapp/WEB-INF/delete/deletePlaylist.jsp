<%-- 
    Document   : deletePlaylist
    Created on : July 12, 2025, 4:35:22 PM
    Author     : Le Viet Anh - CE190674
--%>
<%@page import="dao.PlaylistDAO"%> <!-- Import PlaylistDAO to retrieve playlist info -->
<%@page contentType="text/html" pageEncoding="UTF-8"%> <!-- Set response content type and encoding -->

<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Delete Track Confirmation</title>

        <!-- Include Bootstrap for styling -->
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">

        <style>
            /* Center the content vertically and horizontally with dark background */
            body {
                background-color: #0C1825;
                color: white;
                display: flex;
                justify-content: center;
                align-items: center;
                height: 100vh;
                font-family: 'Segoe UI', sans-serif;
            }

            /* Style the confirmation card */
            .card {
                background-color: #1C2A3A;
                border-radius: 12px;
                padding: 30px;
                max-width: 400px;
                text-align: center;
                box-shadow: 0 4px 12px rgba(0,0,0,0.5);
            }

            /* Cancel button styles */
            .btn-cancel {
                background-color: #6c757d;
                color: white;
            }
            .btn-cancel:hover {
                background-color: #5a6268;
                color: white;
            }
        </style>
    </head>
    <body>
        <%
            // Get the playlistId from the request parameter
            int playlistId = Integer.parseInt(request.getParameter("playlistId"));

            // Create DAO object to access playlist details
            PlaylistDAO pldao = new PlaylistDAO();
        %>
        <div class="card">
            <!-- Confirmation title -->
            <h4 style="color:white">Confirm Delete</h4>

            <!-- Display playlist name retrieved using DAO -->
            <p style="color:white">
                Are you sure you want to delete
                <strong><%= pldao.getPlaylistName(playlistId)%></strong>?
            </p>

            <!-- Form to confirm deletion -->
            <form method="post" action="user" class="d-flex flex-column gap-2 mt-3">
                <!-- Pass playlist ID as hidden input -->
                <input type="hidden" name="playlistId" value="<%= playlistId%>">

                <!-- Optional: Pass current user ID or context -->
                <input type="hidden" name="id" value="${id}">

                <!-- Submit button to confirm deletion -->
                <button type="submit" name="action" value="delete" class="btn btn-danger">Delete</button>

                <!-- Button to go back without deleting -->
                <button class="btn btn-cancel" onclick="window.history.back()">Go Back</button>
            </form>
        </div>
    </body>
</html>
