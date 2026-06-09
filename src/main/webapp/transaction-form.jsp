<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<jsp:useBean id="now" class="java.util.Date" />
<fmt:formatDate var="today" value="${now}" pattern="yyyy-MM-dd" />
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Add a new income or expense log, select a category, and describe your transaction.">
    <title>${editMode ? 'Edit' : 'New'} Transaction | FinTrack</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <div class="auth-wrapper">
        <div class="card auth-card" style="max-width: 500px;">
            <div class="auth-header" style="margin-bottom: 24px;">
                <div class="auth-logo">${editMode ? '✏️' : '📝'}</div>
                <h1>${editMode ? 'Edit' : 'Log'} Transaction</h1>
                <p>${editMode ? 'Modify transaction logs details below' : 'Record a new income or expense log'}</p>
            </div>
            
            <c:if test="${not empty error}">
                <div class="error-alert">
                    <span>⚠️</span> ${error}
                </div>
            </c:if>

            <form action="${pageContext.request.contextPath}/transaction" method="POST">
                <input type="hidden" name="action" value="${editMode ? 'update' : 'insert'}">
                <c:if test="${editMode}">
                    <input type="hidden" name="id" value="${transaction.id}">
                </c:if>

                <!-- Title -->
                <div class="form-group">
                    <label for="title">Transaction Title *</label>
                    <input type="text" id="title" name="title" class="form-control" 
                           placeholder="Grocery shopping, Salary bonus..." value="<c:out value="${transaction.title}"/>" required autocomplete="off">
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px;">
                    <!-- Amount -->
                    <div class="form-group">
                        <label for="amount">Amount (₹) *</label>
                        <input type="number" id="amount" name="amount" class="form-control" 
                               placeholder="0.00" step="0.01" min="0.01" value="${transaction.amount > 0 ? transaction.amount : ''}" required>
                    </div>

                    <!-- Date -->
                    <div class="form-group">
                        <label for="transactionDate">Transaction Date *</label>
                        <input type="date" id="transactionDate" name="transactionDate" class="form-control" 
                               value="${editMode ? transaction.transactionDate : today}" required>
                    </div>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px;">
                    <!-- Type -->
                    <div class="form-group">
                        <label for="type">Flow Type *</label>
                        <select id="type" name="type" class="form-control" required>
                            <option value="EXPENSE" <c:if test="${transaction.type == 'EXPENSE'}">selected</c:if>>Expense</option>
                            <option value="INCOME" <c:if test="${transaction.type == 'INCOME'}">selected</c:if>>Income</option>
                        </select>
                    </div>

                    <!-- Category -->
                    <div class="form-group">
                        <label for="category">Category *</label>
                        <!-- JavaScript will fill options based on Type. data-selected is read by app.js -->
                        <select id="category" name="category" class="form-control" 
                                data-selected="<c:out value="${transaction.category}"/>" required>
                            <!-- Dynamically populated by app.js -->
                        </select>
                    </div>
                </div>

                <!-- Description -->
                <div class="form-group">
                    <label for="description">Optional Description</label>
                    <textarea id="description" name="description" class="form-control" rows="3" 
                              placeholder="Add notes about this transaction..."><c:out value="${transaction.description}"/></textarea>
                </div>

                <!-- Submit / Cancel actions -->
                <div style="display: flex; gap: 12px; margin-top: 24px;">
                    <button type="submit" id="btn-transaction-save" class="btn btn-primary" style="flex-grow: 1;">
                        ${editMode ? 'Save Changes' : 'Record Transaction'}
                    </button>
                    <a href="${pageContext.request.contextPath}/dashboard" id="btn-transaction-cancel" class="btn btn-secondary">
                        Cancel
                    </a>
                </div>
            </form>
        </div>
    </div>
    <script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
