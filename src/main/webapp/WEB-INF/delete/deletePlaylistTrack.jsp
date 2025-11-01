<%-- 
    Document   : deletePlaylistTrack
    Created on : July 13, 2025, 9:02:44 AM
    Author     : Le Viet Anh - CE190674
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%> <!-- Set HTML content type and UTF-8 encoding -->

<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Delete Track Confirmation</title>

        <!-- Include Bootstrap 5 CSS for layout and buttons -->
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">

        <style>
            /* Full-screen dark layout centered both vertically and horizontally */
            body {
                background-color: #0C1825;
                color: white;
                display: flex;
                justify-content: center;
                align-items: center;
                height: 100vh;
                font-family: 'Segoe UI', sans-serif;
            }

            /* Confirmation card container */
            .card {
                background-color: #1C2A3A;
                border-radius: 12px;
                padding: 30px;
                max-width: 400px;
                text-align: center;
                box-shadow: 0 4px 12px rgba(0,0,0,0.5);
            }

            /* Cancel button styling */
            .btn-cancel {
                background-color: #6c757d;
                color: white;
            }

            /* Hover effect for cancel button */
            .btn-cancel:hover {
                background-color: #5a6268;
                color: white;
            }
        </style>
    </head>
    <body>
        <div class="card">
            <!-- Confirmation heading -->
            <h4 style="color:white">Confirm Delete</h4>

            <!-- Dynamic message with track and playlist names -->
            <p style="color:white">
                Are you sure you want to delete
                <strong>${trackName}</strong> from playlist
                <strong>${playlistName}</strong>?
            </p>

            <!-- Form to process deletion request -->
            <form method="post" action="playlist" class="d-flex flex-column gap-2 mt-3">

                <!-- Hidden field: ID of the track to delete -->
                <input type="hidden" name="trackId" value="<%= request.getParameter("trackId")%>">

                <!-- Hidden field: ID of the playlist containing the track -->
                <input type="hidden" name="playlistId" value="<%= request.getParameter("id")%>">

                <!-- Submit deletion -->
                <button type="submit" name="action" value="delete" class="btn btn-danger">Delete</button>

                <!-- Cancel and go back to playlist view -->
                <a href="<%= request.getContextPath()%>/playlist?id=<%= request.getParameter("id")%>" class="btn btn-cancel">Cancel</a>
            </form>
        </div>
    </body>
</html>
