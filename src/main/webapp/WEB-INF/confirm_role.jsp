<%-- 
    Document   : confirm_role
    Created on : Jun 24, 2025
    Author     : Group 4 - SE1902
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <title>Select Your Role</title>
        <style>
            /* Set overall background and text styles */
            body {
                font-family: Arial, sans-serif;
                text-align: center;
                margin-top: 50px;
                background-color: black;
            }

            /* Page title style */
            h1 {
                color: white;
                margin-bottom: 40px;
            }

            /* Flex container to arrange role options */
            .role-container {
                display: flex;
                justify-content: center;
                gap: 40px;
            }

            /* Style for each role card */
            .role-card {
                border: 2px solid #ccc;
                border-radius: 10px;
                padding: 20px 30px;
                width: 250px;
                cursor: pointer;
                transition: all 0.3s ease;
                background-color: white;
                height: 180px;
            }

            /* Hover effect for better UI feedback */
            .role-card:hover {
                background-color: #f0f0ff;
                border-color: #888;
            }

            /* Highlight selected role card */
            .role-card.selected {
                border-color: #007bff;
                background-color: #e6f0ff;
            }

            /* List inside card is aligned left */
            ul {
                text-align: left;
                margin-top: 10px;
            }

            /* Remove underline from links (if any) */
            a {
                text-decoration: none;
                color: inherit;
            }
        </style>
    </head>

    <body>

        <h1>Select your role</h1>

        <div class="role-container">
            <%-- Role: User --%>
            <form action="signin" method="GET">
                <button type="submit" class="role-btn">
                    <div class="role-card" id="card-user">
                        <input type="hidden" name="role" value="user" />
                        <h2>Are you a user?</h2>
                        <ul>
                            <li>🎵 Enjoy tracks and playlists</li>
                            <li>📁 Create your own playlist</li>
                            <li>🔔 Get notifications</li>
                            <li>📤 Share your experience</li>
                        </ul>
                    </div>
                </button>
            </form>

            <%-- Role: Artist --%>
            <form action="signin" method="GET">
                <button type="submit" class="role-btn">
                    <div class="role-card" id="card-artist">
                        <input type="hidden" name="role" value="artist" />
                        <h2>Are you an artist?</h2>
                        <ul>
                            <li>🎵 Enjoy tracks and playlists</li>
                            <li>📁 Create your own playlist</li>
                            <li>🔔 Get notifications</li>
                            <li>📤 Publish your brand-new song</li>
                        </ul>
                    </div>
                </button>
            </form>
        </div>

        <script>
            // Store selected role to localStorage for later use
            let isRole = null;

            // This function is currently unused in the UI
            // It was meant to highlight the selected card visually
            function selectRole(role) {
                isRole = role;
                localStorage.setItem("isRole", role);

                // Remove 'selected' class from both cards
                document.getElementById("card-user").classList.remove("selected");
                document.getElementById("card-artist").classList.remove("selected");

                // Add 'selected' to the chosen role
                if (role === 0) {
                    document.getElementById("card-user").classList.add("selected");
                } else {
                    document.getElementById("card-artist").classList.add("selected");
                }

                console.log("isRole = " + isRole);
            }
        </script>

    </body>
</html>
