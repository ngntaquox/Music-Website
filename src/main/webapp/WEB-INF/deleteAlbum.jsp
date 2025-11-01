<%-- 
    Document   : deleteAlbum
    Created on : Jul 3, 2025, 9:52:22 AM
    Author     : Group 4 - SE1902
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Delete Album</title>

        <%-- Load Bootstrap for styling --%>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">

        <style>
            /* Full-screen center layout with animated gradient background */
            body {
                height: 100vh;
                margin: 0;
                display: flex;
                justify-content: center;
                align-items: center;
                flex-direction: column;
                background: linear-gradient(135deg, #e22134, #1db954, #8e44ad, #1ed760);
                background-size: 600% 600%;
                animation: gradientShift 15s ease infinite;
                color: #FFFFFF;
                font-family: 'Helvetica Neue', Helvetica, Arial, sans-serif;
                text-align: center;
            }

            /* Animated gradient background */
            @keyframes gradientShift {
                0%   {
                    background-position: 0% 50%;
                }
                50%  {
                    background-position: 100% 50%;
                }
                100% {
                    background-position: 0% 50%;
                }
            }

            /* Heading style */
            h1 {
                font-size: 42px;
                font-weight: bold;
                margin-bottom: 20px;
                text-shadow: 0 2px 5px rgba(0,0,0,0.3);
            }

            /* Subtext / warning message */
            p {
                font-size: 20px;
                color: #f0f0f0;
            }

            /* Album name block */
            .track-name {
                font-size: 26px;
                font-weight: bold;
                color: #ffffff;
                margin: 30px 0;
                background: rgba(0, 0, 0, 0.25);
                padding: 10px 20px;
                border-radius: 12px;
                display: inline-block;
            }

            /* Form container spacing */
            form {
                margin-top: 30px;
            }

            /* Delete button */
            .btn-delete {
                background-color: #ff2c46;
                color: white;
                font-weight: bold;
                border: none;
                border-radius: 30px;
                padding: 14px 36px;
                font-size: 18px;
                transition: background-color 0.3s ease, transform 0.2s;
            }

            .btn-delete:hover {
                background-color: #ff4d66;
                transform: scale(1.05);
            }

            /* Cancel button to go back */
            .btn-cancel {
                display: inline-block;
                margin-top: 25px;
                color: #000;
                background: linear-gradient(135deg, #a8ff78, #78ffd6);
                border: none;
                border-radius: 30px;
                padding: 12px 26px;
                font-size: 16px;
                font-weight: 600;
                text-decoration: none;
                transition: all 0.3s ease-in-out;
                box-shadow: 0 4px 15px rgba(0, 0, 0, 0.2);
            }

            .btn-cancel:hover {
                transform: translateY(-2px) scale(1.03);
                box-shadow: 0 6px 20px rgba(0, 0, 0, 0.35);
                color: #000;
                text-decoration: none;
            }

            /* Album cover image */
            .track-img {
                width: 240px;
                height: 240px;
                object-fit: cover;
                border-radius: 20px;
                box-shadow:
                    0 4px 10px rgba(0, 0, 0, 0.3),
                    0 0 30px rgba(255, 255, 255, 0.05),
                    0 0 40px rgba(255, 0, 0, 0.15); /* Soft red glow */
                margin-bottom: 25px;
                transition: transform 0.4s ease, filter 0.4s ease;
                filter: grayscale(30%) brightness(90%) contrast(110%);
            }

            .track-img:hover {
                transform: scale(1.05) rotate(-1deg);
                filter: grayscale(0%) brightness(105%);
            }
        </style>
    </head>

    <body>
        <%-- Heading and warning message --%>
        <h1>Delete Album</h1>
        <p>Are you absolutely sure you want to delete this album? All tracks in this album will also be deleted!</p>

        <%-- Album cover image from server --%>
        <img src="${albumimg}" alt="Album cover" class="track-img" />

        <%-- Album name displayed --%>
        <div class="track-name">🎵 ${albumname}</div>

        <%-- Delete form: submit via POST to the deleteAlbum servlet action --%>
        <form method="post" action="${pageContext.request.contextPath}/artist?view=deleteAlbum">
            <input type="hidden" name="albumId" value="${albumId}" />
            <input type="submit" class="btn-delete" value="Yes, Delete It Forever">
        </form>

        <%-- Cancel and go back to artist page --%>
        <a href="artist" class="btn-cancel">← Cancel and go back</a>
    </body>
</html>
s