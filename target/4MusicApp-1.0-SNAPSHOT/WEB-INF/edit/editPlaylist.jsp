<%-- 
    Document   : editPlaylist
    Created on : July 11, 2025, 02:37:20 PM
    Author     : Le Viet Anh - CE190674
--%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %> <!-- Import JSTL core taglib for conditionals -->
<%@ page contentType="text/html;charset=UTF-8" %> <!-- Set content type and encoding to UTF-8 -->

<!DOCTYPE html>
<html>
    <head>
        <title>Edit Playlist</title>

        <!-- Include Bootstrap and Bootstrap Icons CDN -->
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

        <style>
            /* Style tweaks for dark theme appearance */
            body {
                background-color: #212529; /* Bootstrap dark background */
            }
            .card {
                border: 1px solid #495057; /* Slight border for contrast */
            }
        </style>
    </head>

    <body class="bg-dark text-light">

        <div class="container mt-5">
            <div class="row justify-content-center">
                <div class="col-md-6">
                    <!-- Card container for the edit form -->
                    <div class="card bg-dark text-light shadow-lg">
                        <div class="card-header">
                            <!-- Title with icon -->
                            <h3 class="mb-0"><i class="bi bi-pencil-square"></i> Edit Playlist Name</h3>
                        </div>
                        <div class="card-body">
                            <!-- Playlist edit form sends POST to 'user' -->
                            <form action="user" method="post">
                                <!-- Hidden inputs for action, playlistId, and user id -->
                                <input type="hidden" name="action" value="edit"/>
                                <input type="hidden" name="playlistId" value="${param.playlistId}"/>
                                <input type="hidden" name="id" value="${param.id}">

                                <!-- Playlist name input field -->
                                <div class="mb-3">
                                    <label for="playlistName" class="form-label">New playlist name:</label>
                                    <input type="text" 
                                           class="form-control" 
                                           id="playlistName" 
                                           name="playlistName" 
                                           value="${playlistName}" 
                                           placeholder="Enter a new name for the playlist" 
                                           required 
                                           autofocus>
                                </div>

                                <!-- Action buttons: Back and Save -->
                                <div class="d-grid gap-2 d-md-flex justify-content-md-end">
                                    <a href="user?view=list&id=${param.id}" class="btn btn-secondary me-md-2">
                                        <i class="bi bi-arrow-left-circle"></i> Back
                                    </a>
                                    <button type="submit" class="btn btn-primary">
                                        <i class="bi bi-check-circle"></i> Save Changes
                                    </button>
                                </div>
                            </form>
                        </div>
                    </div>


                    <!-- Display success message if available -->
                    <c:if test="${not empty successMessage}">
                        <div class="alert alert-success mt-3" role="alert">
                            ${successMessage}
                        </div>
                    </c:if>

                    <!-- Display error message if available -->
                    <c:if test="${not empty errorMessage}">
                        <div class="alert alert-danger mt-3" role="alert">
                            ${errorMessage}
                        </div>
                    </c:if>
                </div>
            </div>
        </div>
        <!-- Include Bootstrap JS bundle for modal/alert functionality -->
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html>
