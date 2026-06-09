<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Log in to FinTrack to manage and track your daily budget, expenses, and income logs.">
    <title>Log In | FinTrack Expense Tracker</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="auth-wrapper">
        <div class="card auth-card">
            <div class="auth-header">
                <div class="auth-logo">F</div>
                <h1>Welcome Back</h1>
                <p>Enter your details to access your dashboard</p>
            </div>
            
            <!-- Handle Errors -->
            <c:if test="${not empty error}">
                <div class="error-alert">
                    <span>⚠️</span> ${error}
                </div>
            </c:if>

            <!-- Handle Registration Success -->
            <c:if test="${param.registered == 'true'}">
                <div class="success-alert">
                    <span>🎉</span> Registration successful! Please log in.
                </div>
            </c:if>
            
            <!-- Handle Logged Out Alert -->
            <c:if test="${param.loggedOut == 'true'}">
                <div class="success-alert">
                    <span>🔒</span> You have been securely logged out.
                </div>
            </c:if>

            <form action="${pageContext.request.contextPath}/login" method="POST">
                <div class="form-group">
                    <label for="identifier">Username or Email</label>
                    <input type="text" id="identifier" name="identifier" class="form-control" 
                           placeholder="Enter your username or email" value="${identifier}" required autocomplete="username">
                </div>
                
                <div class="form-group">
                    <label for="password">Password</label>
                    <input type="password" id="password" name="password" class="form-control" 
                           placeholder="••••••••" required autocomplete="current-password">
                </div>
                
                <button type="submit" id="btn-login-submit" class="btn btn-primary" style="width: 100%; margin-top: 10px;">
                    Sign In
                </button>
            </form>
            
            <div class="auth-footer">
                Don't have an account? <a href="${pageContext.request.contextPath}/register.jsp">Create Account</a>
            </div>
        </div>
    </div>
    <script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
