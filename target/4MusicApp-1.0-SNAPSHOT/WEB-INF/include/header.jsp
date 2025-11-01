<%-- 
    Document   : AlbumList
    Created on : Jul 3, 2025, 9:52:22 AM
    Author     : Group 4 - SE1902
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<%-- Set flags for modal control --%>
<c:set var="openDeleteModal" value="${param.openModal == 'true'}" />
<c:set var="deleteError" value="${param.deleteError}" />

<!-- NAVBAR: Top navigation bar -->
<header class="navbar">
    <div class="navbar-left">
        <!-- Logo -->
        <img src="img/4logo.png" alt="Logo" class="navbar-logo" />

        <!-- Home icon that links to main page -->
        <a href="main" class="icon-button">
            <img src="img/home.png" alt="Home">
        </a>

        <!-- Search form -->
        <form action="${pageContext.request.contextPath}/search" method="GET">
            <input type="text" name="query" class="navbar-search" placeholder="" id="searchInput" />
        </form>

        <!-- Dynamic search result container -->
        <div id="searchResults" class="search-results"></div>
    </div>

    <div class="navbar-right">
        <!-- User avatar and dropdown menu -->
        <c:choose>
            <c:when test="${not empty sessionScope.loggedUser}">
                <!-- Show avatar when user is logged in -->
                <a href="${pageContext.request.contextPath}/${sessionScope.userType}?id=${sessionScope.userId}" 
                   class="account-button">
                    <img 
                        src="${sessionScope.avatar}" 
                        alt="Avatar" 
                        style="width:30px; height:30px; border-radius:50%;" />
                </a>

                <!-- Dropdown button (3 dots) beside avatar -->
                <div class="dropdown d-inline-block">
                    <button class="btn btn-sm btn-dark dropdown-toggle" type="button"
                            id="userDropdown" data-bs-toggle="dropdown" aria-expanded="false"
                            style="border: none; background: transparent;">
                        <i class="bi bi-three-dots-vertical" style="font-size: 1.2rem;"></i>
                    </button>

                    <!-- Dropdown menu options -->
                    <ul class="dropdown-menu dropdown-menu-end" aria-labelledby="userDropdown">
                        <li>
                            <a class="dropdown-item" href="${pageContext.request.contextPath}/history">History</a>
                        </li>

                        <li>
                            <a class="dropdown-item"
                               href="${pageContext.request.contextPath}/edit-profile?type=${sessionScope.userType}&id=${sessionScope.userId}">
                                Edit Profile
                            </a>
                        </li>

                        <!-- Admin-only: account management option -->
                        <c:if test="${not empty sessionScope.loggedUser and not empty sessionScope.role and sessionScope.role == 'admin'}">
                            <li>
                                <a class="dropdown-item" href="${pageContext.request.contextPath}/delete-account">Account Management</a>
                            </li>
                        </c:if>

                        <!-- Logout and delete account options (modals triggered) -->
                        <li>
                            <a class="dropdown-item text-danger" href="#" data-bs-toggle="modal" data-bs-target="#logoutModal">Logout</a>
                        </li>
                        <li>
                            <a class="dropdown-item text-danger" href="#" data-bs-toggle="modal" data-bs-target="#deleteAccountModal">Delete Account</a>
                        </li>
                    </ul>
                </div>
            </c:when>
            <c:otherwise>
                <a href="${pageContext.request.contextPath}/login" class="account-button">
                    <img 
                        src="${pageContext.request.contextPath}/img/avt.png" 
                        alt="Account" 
                        style="width:30px; height:30px; border-radius:50%;" />
                </a>
            </c:otherwise>
        </c:choose>
    </div>
</header>

<%-- Include logout confirmation modal --%>
<%@include file="/WEB-INF/logout.jsp" %>

<%-- Include delete account confirmation modal --%>
<%@include file="/WEB-INF/delete_account.jsp" %>
