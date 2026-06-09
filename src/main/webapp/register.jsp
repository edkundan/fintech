<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Join FinTrack and start managing your financial budgets, incomes, and expenses easily.">
    <title>Create Account | FinTrack</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="auth-wrapper">
        <div class="card auth-card">
            <div class="auth-header">
                <div class="auth-logo">F</div>
                <h1>Create Account</h1>
                <p>Register to start tracking your finances</p>
            </div>
            
            <c:if test="${not empty error}">
                <div class="error-alert">
                    <span>⚠️</span> ${error}
                </div>
            </c:if>

            <form action="${pageContext.request.contextPath}/register" method="POST">
                <div class="form-group">
                    <label for="username">Username</label>
                    <input type="text" id="username" name="username" class="form-control" 
                           placeholder="johndoe" value="${username}" required autocomplete="username">
                </div>

                <div class="form-group">
                    <label for="email">Email Address</label>
                    <input type="email" id="email" name="email" class="form-control" 
                           placeholder="johndoe@example.com" value="${email}" required autocomplete="email">
                </div>
                
                <div class="form-group">
                    <label for="password">Password</label>
                    <input type="password" id="password" name="password" class="form-control" 
                           placeholder="••••••••" required autocomplete="new-password">
                </div>

                <div class="form-group">
                    <label for="confirmPassword">Confirm Password</label>
                    <input type="password" id="confirmPassword" name="confirmPassword" class="form-control" 
                           placeholder="••••••••" required autocomplete="new-password">
                </div>
                
                <button type="submit" id="btn-register-submit" class="btn btn-primary" style="width: 100%; margin-top: 10px;">
                    Register
                </button>
            </form>
            
            <div class="auth-footer">
                Already have an account? <a href="${pageContext.request.contextPath}/login.jsp">Sign In</a>
            </div>
        </div>
    </div>
    <script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
