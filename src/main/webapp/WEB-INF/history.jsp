<%-- 
    Document   : history
    Created on : Jul 3, 2025, 9:52:22 AM
    Author     : Group 4 - SE1902
--%>
<%-- Import JSP libraries and Java classes --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="model.Tracks"%>
<%@page import="model.Artists"%>
<%@page import="model.History"%>
<%@page import="java.text.SimpleDateFormat" %>


<link rel="stylesheet" href="<%=request.getContextPath()%>/asset/css/header.css"/>

<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Listening History</title>

        <!-- Include Bootstrap for styling -->
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">

        <style>
            /* Custom styling for history page */
            body {
                background-color: black;
                font-family: sans-serif;
            }
            .container {
                max-width: 900px;
                margin-top: 50px;
                padding: 20px;
                background-color: black;
                border-radius: 8px;
                box-shadow: 0 4px 8px rgba(0,0,0,0.1);
            }
            h1 {
                text-align: center;
                color: #fff;
                margin-bottom: 30px;
            }
            .track-list {
                list-style: none;
                padding: 0;
            }
            .track-item {
                display: flex;
                align-items: center;
                padding: 15px;
                border-bottom: 1px solid #e9ecef;
            }
            .track-item:last-child {
                border-bottom: none;
            }
            .track-img {
                width: 70px;
                height: 70px;
                border-radius: 8px;
                margin-right: 20px;
                object-fit: cover;
                box-shadow: 0 2px 4px rgba(0,0,0,0.1);
            }
            .track-info {
                flex-grow: 1;
            }
            .track-name {
                font-weight: bold;
                font-size: 1.2em;
                color: #007bff;
            }
            .artist-name {
                color: #6c757d;
                font-size: 0.9em;
            }
            .listened-at {
                color: #6c757d;
                font-size: 0.85em;
                margin-top: 5px;
            }
            .no-history {
                text-align: center;
                color: #6c757d;
                font-size: 1.1em;
                margin-top: 50px;
            }
            .back-link {
                display: block;
                text-align: center;
                margin-top: 30px;
                color: #007bff;
                text-decoration: none;
            }
            .back-link:hover {
                text-decoration: underline;
            }
        </style>
    </head>
    <body>
        <div class="container">
            <h1>History</h1>

            <%
                // Retrieve the history list from the request scope
                List<History> historyRecords = (List<History>) request.getAttribute("userHistory");

                // Formatter to convert Date to readable string
                SimpleDateFormat dateFormat = new SimpleDateFormat("HH:mm:ss dd-MM-yyyy");

                // Check if the user has any listening history
                if (historyRecords != null && !historyRecords.isEmpty()) {
            %>
            <ul class="track-list">
                <%
                    for (History historyRecord : historyRecords) {
                        // Get the associated track
                        Tracks track = historyRecord.getTrack();

                        // Skip record if track is null (data error)
                        if (track == null)
                            continue;
                %>
                <li class="track-item">
                    <!-- Track cover image -->
                    <img src="<%= track.getImg()%>" class="track-img" alt="Album Cover">

                    <div class="track-info">
                        <!-- Track name -->
                        <div class="track-name"><%= track.getName()%></div>

                        <!-- Artist name (if available) -->
                        <div class="artist-name">
                            <%
                                Artists artist = track.getArtist();
                                if (artist != null) {
                                    out.print("Artist: " + artist.getName());
                                } else {
                                    out.print("Artist: Unknown");
                                }
                            %>
                        </div>

                        <!-- Listening time -->
                        <div class="listened-at">
                            <%
                                if (historyRecord.getListenedAt() != null) {
                                    out.print("At: " + dateFormat.format(historyRecord.getListenedAt()));
                                } else {
                                    out.print("Listening time: Not available");
                                }
                            %>
                        </div>
                    </div>
                </li>
                <%
                    }
                %>
            </ul>
            <%
            } else {
            %>
            <!-- Message shown when there is no listening history -->
            <div class="no-history">
                <p>You haven't listened to any songs recently.</p>
            </div>
            <%
                }
            %>

            <!-- Link to go back to homepage -->
            <a href="<%= request.getContextPath()%>/main" class="back-link"> Back to home</a>
        </div>

        <!-- Include Bootstrap JS -->
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html>
