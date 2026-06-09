<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<jsp:useBean id="now" class="java.util.Date" />
<fmt:formatDate var="today" value="${now}" pattern="yyyy-MM-dd" />
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Sleek, minimalist dashboard to manage your personal finance balances, budget limits, and transaction summaries.">
    <title>Dashboard | FinTrack</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <!-- Chart.js CDN -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body>
    <div class="dashboard-container">
        
        <!-- Header -->
        <header class="dashboard-header">
            <div class="user-profile">
                <div class="avatar">
                    <c:out value="${fn:substring(sessionScope.user.username, 0, 1).toUpperCase()}" />
                </div>
                <div class="user-info">
                    <h2>Hi, <c:out value="${sessionScope.user.username}" /></h2>
                    <p>Financial Hub Overview</p>
                </div>
            </div>
            <div class="header-actions">
                <a href="${pageContext.request.contextPath}/logout" id="btn-logout" class="btn">
                    Sign Out
                </a>
            </div>
        </header>

        <!-- Budget Tracker Banner Section -->
        <section class="budget-section">
            <div class="budget-card">
                <div class="budget-info">
                    <div class="budget-label">
                        <span>🎯</span> Monthly Spending Budget 
                        <button type="button" id="budget-edit-trigger" class="budget-edit-btn" title="Edit Budget">✏️</button>
                    </div>
                    <div class="budget-limit-val">
                        <fmt:formatNumber value="${sessionScope.user.monthlyBudget}" type="currency" currencySymbol="₹" />
                    </div>
                </div>

                <!-- Inline Edit Form -->
                <div class="inline-budget-form" id="budget-edit-container" style="display: none;">
                    <form action="${pageContext.request.contextPath}/transaction" method="POST" style="display: flex; gap: 8px; align-items: center; width: 100%;">
                        <input type="hidden" name="action" value="updateBudget">
                        <input type="number" name="monthlyBudget" step="1" min="1" class="form-control" style="width: 140px; height: 34px;" value="${fn:substringBefore(sessionScope.user.monthlyBudget, '.')}" required>
                        <button type="submit" id="btn-budget-submit" class="btn btn-primary" style="height: 34px; padding: 4px 12px; font-size: 0.78rem;">Save</button>
                        <button type="button" id="budget-edit-cancel" class="btn" style="height: 34px; padding: 4px 12px; font-size: 0.78rem;">Cancel</button>
                    </form>
                </div>

                <!-- Progress Bar calculations -->
                <c:set var="budgetPercent" value="${sessionScope.user.monthlyBudget > 0 ? (totalExpenses / sessionScope.user.monthlyBudget) * 100 : 0}" />
                <div class="budget-progress-track">
                    <div class="budget-progress-bar <c:if test="${budgetPercent >= 100}">warning-bar</c:if>" style="width: <c:out value="${budgetPercent > 100 ? 100 : budgetPercent}" />%;"></div>
                </div>

                <div class="budget-summary-text">
                    <span>Spent <fmt:formatNumber value="${totalExpenses}" type="currency" currencySymbol="₹" /> of your budget</span>
                    <c:choose>
                        <c:when test="${totalExpenses > sessionScope.user.monthlyBudget}">
                            <span class="budget-alert-badge">Exceeded budget limit</span>
                        </c:when>
                        <c:otherwise>
                            <span><fmt:formatNumber value="${budgetPercent}" maxFractionDigits="1" />% utilized</span>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </section>

        <!-- Stats Grid (Balance, Income, Expenses) -->
        <section class="stats-grid">
            <div class="stat-card">
                <div class="stat-title">Net Balance</div>
                <div class="stat-value <c:choose><c:when test="${netBalance < 0}">expense-val</c:when><c:otherwise>income-val</c:otherwise></c:choose>">
                    <fmt:formatNumber value="${netBalance}" type="currency" currencySymbol="₹" />
                </div>
                <div class="stat-sub">Net position</div>
            </div>

            <div class="stat-card">
                <div class="stat-title">Monthly Income</div>
                <div class="stat-value income-val">
                    <fmt:formatNumber value="${totalIncome}" type="currency" currencySymbol="₹" />
                </div>
                <div class="stat-sub">Inbound logs</div>
            </div>

            <div class="stat-card">
                <div class="stat-title">Monthly Expenses</div>
                <div class="stat-value expense-val">
                    <fmt:formatNumber value="${totalExpenses}" type="currency" currencySymbol="₹" />
                </div>
                <div class="stat-sub">Outbound logs</div>
            </div>
        </section>

        <!-- Financial Analytics Graph Section -->
        <section class="card-section" style="margin-bottom: 40px;">
            <h3 class="card-title">Financial Analytics</h3>
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 32px; align-items: center; justify-items: center; min-height: 260px;">
                <div style="width: 100%; max-width: 450px; height: 250px; position: relative;">
                    <canvas id="balanceChart"></canvas>
                </div>
                <div style="width: 100%; max-width: 450px; height: 250px; position: relative;">
                    <canvas id="categoryChart"></canvas>
                </div>
            </div>
        </section>

        <!-- Main Dashboard Split Layout -->
        <div class="dashboard-grid">
            
            <!-- Left Side: Filter and Transactions History -->
            <main>
                <div class="card-section">
                    <div class="card-title">
                        <span>Transactions Log</span>
                    </div>

                    <!-- Toolbar Filters -->
                    <div class="filter-row">
                        <form action="${pageContext.request.contextPath}/dashboard" method="GET" style="display: flex; gap: 8px; flex-wrap: wrap; width: 100%;">
                            <input type="hidden" name="action" value="list">
                            
                            <input type="text" name="query" class="form-control filter-input" placeholder="Search logs..." value="<c:out value="${query}"/>">
                            
                            <select name="type" class="form-control filter-dropdown">
                                <option value="all" <c:if test="${type == 'all'}">selected</c:if>>All Types</option>
                                <option value="income" <c:if test="${type == 'income'}">selected</c:if>>Income</option>
                                <option value="expense" <c:if test="${type == 'expense'}">selected</c:if>>Expense</option>
                            </select>

                            <select name="category" class="form-control filter-dropdown">
                                <option value="all" <c:if test="${category == 'all'}">selected</c:if>>All Categories</option>
                                <option value="Salary" <c:if test="${category == 'Salary'}">selected</c:if>>Salary</option>
                                <option value="Investment" <c:if test="${category == 'Investment'}">selected</c:if>>Investment</option>
                                <option value="Food" <c:if test="${category == 'Food'}">selected</c:if>>Food & Dining</option>
                                <option value="Rent" <c:if test="${category == 'Rent'}">selected</c:if>>Rent & Housing</option>
                                <option value="Utilities" <c:if test="${category == 'Utilities'}">selected</c:if>>Utilities & Bills</option>
                                <option value="Leisure" <c:if test="${category == 'Leisure'}">selected</c:if>>Leisure</option>
                                <option value="Others" <c:if test="${category == 'Others'}">selected</c:if>>Others</option>
                            </select>

                            <button type="submit" id="btn-filter-apply" class="btn">Search</button>

                            <!-- Export CSV Button -->
                            <a href="${pageContext.request.contextPath}/transaction?action=export&query=${query}&type=${type}&category=${category}" id="btn-export-csv" class="btn" title="Export Current List to CSV">
                                📥 Export
                            </a>
                        </form>
                    </div>

                    <!-- Items List -->
                    <div class="transaction-list">
                        <c:forEach var="t" items="${transactions}">
                            <div class="transaction-item">
                                <div class="item-left">
                                    <div class="item-details">
                                        <h4><c:out value="${t.title}" /></h4>
                                        <div class="item-meta">
                                            <span style="font-weight: 500;"><c:out value="${t.category}" /></span>
                                            <span>•</span>
                                            <span><c:out value="${t.transactionDate}" /></span>
                                            <c:if test="${not empty t.description}">
                                                <span>•</span>
                                                <span style="opacity: 0.7;"><c:out value="${t.description}" /></span>
                                            </c:if>
                                        </div>
                                    </div>
                                </div>
                                <div class="item-right">
                                    <div class="item-amount <c:choose><c:when test="${t.type == 'INCOME'}">inc</c:when><c:otherwise>exp</c:otherwise></c:choose>">
                                        <c:choose><c:when test="${t.type == 'INCOME'}">+</c:when><c:otherwise>-</c:otherwise></c:choose><fmt:formatNumber value="${t.amount}" type="currency" currencySymbol="₹" />
                                    </div>
                                    <div class="item-actions">
                                        <a href="${pageContext.request.contextPath}/transaction?action=edit&id=${t.id}" class="item-action-icon" title="Edit Log">
                                            ✏️
                                        </a>
                                        <a href="${pageContext.request.contextPath}/transaction?action=delete&id=${t.id}" class="item-action-icon delete" title="Delete Log">
                                            🗑️
                                        </a>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>

                        <c:if test="${empty transactions}">
                            <div class="no-records">
                                <div class="no-records-icon">📭</div>
                                <p>No transaction logs matched your filters.</p>
                            </div>
                        </c:if>
                    </div>
                </div>
            </main>

            <!-- Right Side Sidebar: Quick Add & Category breakdowns -->
            <aside>
                
                <!-- Quick Log Transaction -->
                <div class="card-section">
                    <h3 class="card-title">Quick Log</h3>
                    
                    <form action="${pageContext.request.contextPath}/transaction" method="POST">
                        <input type="hidden" name="action" value="insert">
                        
                        <div class="sidebar-form-group">
                            <label for="title">Title *</label>
                            <input type="text" id="title" name="title" class="form-control" placeholder="Dinner, Salary..." required autocomplete="off">
                        </div>

                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px;">
                            <div class="sidebar-form-group">
                                <label for="amount">Amount (₹) *</label>
                                <input type="number" id="amount" name="amount" class="form-control" placeholder="0.00" step="0.01" min="0.01" required>
                            </div>
                            <div class="sidebar-form-group">
                                <label for="transactionDate">Date *</label>
                                <input type="date" id="transactionDate" name="transactionDate" class="form-control" value="${today}" required>
                            </div>
                        </div>

                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px;">
                            <div class="sidebar-form-group">
                                <label for="type">Flow Type *</label>
                                <select id="type" name="type" class="form-control" required>
                                    <option value="EXPENSE">Expense</option>
                                    <option value="INCOME">Income</option>
                                </select>
                            </div>
                            <div class="sidebar-form-group">
                                <label for="category">Category *</label>
                                <select id="category" name="category" class="form-control" required>
                                    <!-- Populated dynamically by app.js -->
                                </select>
                            </div>
                        </div>

                        <div class="sidebar-form-group">
                            <label for="description">Notes</label>
                            <textarea id="description" name="description" class="form-control" rows="2" placeholder="Description details..."></textarea>
                        </div>

                        <button type="submit" id="btn-quick-log" class="btn btn-primary" style="width: 100%; margin-top: 4px;">
                            Record
                        </button>
                    </form>
                </div>

                <!-- Expense Categories Breakdown -->
                <div class="card-section">
                    <h3 class="card-title">Expense Categories</h3>
                    <div class="cat-breakdown-list">
                        <c:forEach var="entry" items="${categoryExpense}">
                            <div class="cat-breakdown-item">
                                <span class="cat-breakdown-name">
                                    <c:choose>
                                        <c:when test="${entry.key == 'Food'}">🍔 Food & Dining</c:when>
                                        <c:when test="${entry.key == 'Rent'}">🏠 Rent & Housing</c:when>
                                        <c:when test="${entry.key == 'Utilities'}">⚡ Utilities & Bills</c:when>
                                        <c:when test="${entry.key == 'Leisure'}">🍿 Leisure</c:when>
                                        <c:otherwise>🔍 Others</c:otherwise>
                                    </c:choose>
                                </span>
                                <span class="cat-breakdown-val">
                                    <fmt:formatNumber value="${entry.value}" type="currency" currencySymbol="₹" />
                                </span>
                            </div>
                        </c:forEach>
                        <c:if test="${empty categoryExpense}">
                            <div style="color: var(--text-secondary); font-size: 0.78rem; text-align: center;">
                                No expenses recorded.
                            </div>
                        </c:if>
                    </div>
                </div>

                <!-- Income Breakdown -->
                <div class="card-section">
                    <h3 class="card-title">Income Sources</h3>
                    <div class="cat-breakdown-list">
                        <c:forEach var="entry" items="${categoryIncome}">
                            <div class="cat-breakdown-item">
                                <span class="cat-breakdown-name">
                                    <c:choose>
                                        <c:when test="${entry.key == 'Salary'}">💼 Salary</c:when>
                                        <c:when test="${entry.key == 'Investment'}">📈 Investment</c:when>
                                        <c:otherwise>🔍 Others</c:otherwise>
                                    </c:choose>
                                </span>
                                <span class="cat-breakdown-val">
                                    <fmt:formatNumber value="${entry.value}" type="currency" currencySymbol="₹" />
                                </span>
                            </div>
                        </c:forEach>
                        <c:if test="${empty categoryIncome}">
                            <div style="color: var(--text-secondary); font-size: 0.78rem; text-align: center;">
                                No income recorded.
                            </div>
                        </c:if>
                    </div>
                </div>

                <!-- Expense Control Tips Card -->
                <div class="card-section" style="background: rgba(129, 140, 248, 0.02); border-color: rgba(129, 140, 248, 0.15);">
                    <h3 class="card-title" style="color: var(--color-indigo); margin-bottom: 12px;">💡 Expense Saving Tips</h3>
                    <div id="expense-tips-container" style="font-size: 0.78rem; line-height: 1.5; color: var(--text-secondary);">
                        <ul style="padding-left: 14px; display: flex; flex-direction: column; gap: 8px;">
                            <li><strong>50/30/20 Rule</strong>: Direct 50% of income for Needs, 30% for Wants, and 20% to Savings.</li>
                            <li><strong>48-Hour Delay</strong>: Wait 48 hours before purchasing non-essentials to prevent impulse buys.</li>
                            <li><strong>Subscription Check</strong>: Cancel digital services or streaming plans you haven't used this month.</li>
                            <li><strong>Auto-Save Payday</strong>: Set up automatic savings transfers on the day your salary is received.</li>
                        </ul>
                    </div>
                </div>

            </aside>
        </div>
    </div>
    
    <script src="${pageContext.request.contextPath}/js/app.js"></script>

    <!-- Chart.js configuration scripts -->
    <script>
        document.addEventListener('DOMContentLoaded', () => {
            // 1. Balance Comparison Chart
            const ctxBalance = document.getElementById('balanceChart').getContext('2d');
            const totalIncome = ${totalIncome > 0 ? totalIncome : 0};
            const totalExpenses = ${totalExpenses > 0 ? totalExpenses : 0};

            new Chart(ctxBalance, {
                type: 'bar',
                data: {
                    labels: ['Income', 'Expenses'],
                    datasets: [{
                        label: 'Totals (₹)',
                        data: [totalIncome, totalExpenses],
                        backgroundColor: ['#34d399', '#fb7185'],
                        borderWidth: 0,
                        borderRadius: 6,
                        barThickness: 40
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: { display: false },
                        tooltip: {
                            callbacks: {
                                label: function(context) {
                                    return ' ₹' + context.parsed.y.toLocaleString('en-IN');
                                }
                            }
                        }
                    },
                    scales: {
                        y: {
                            grid: { color: 'rgba(255, 255, 255, 0.05)' },
                            ticks: { 
                                color: '#94a3b8',
                                font: { family: 'Inter', size: 10 },
                                callback: function(value) { return '₹' + value; }
                            }
                        },
                        x: {
                            grid: { display: false },
                            ticks: { color: '#94a3b8', font: { family: 'Inter', size: 11 } }
                        }
                    }
                }
            });

            // 2. Category Breakdown Chart
            const ctxCategory = document.getElementById('categoryChart').getContext('2d');
            const catLabels = [];
            const catData = [];
            
            <c:forEach var="entry" items="${categoryExpense}">
                catLabels.push('${entry.key}');
                catData.push(${entry.value});
            </c:forEach>

            // If empty, show placeholder
            if (catLabels.length === 0) {
                catLabels.push('No Expenses');
                catData.push(1);
            }

            const chartColors = ['#fb7185', '#f59e0b', '#3b82f6', '#8b5cf6', '#ec4899', '#6b7280'];

            new Chart(ctxCategory, {
                type: 'doughnut',
                data: {
                    labels: catLabels,
                    datasets: [{
                        data: catData,
                        backgroundColor: catLabels[0] === 'No Expenses' ? ['#1e293b'] : chartColors.slice(0, catLabels.length),
                        borderWidth: 0
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            position: 'right',
                            labels: {
                                color: '#94a3b8',
                                font: { family: 'Inter', size: 10 },
                                boxWidth: 10
                            }
                        },
                        tooltip: {
                            enabled: catLabels[0] !== 'No Expenses',
                            callbacks: {
                                label: function(context) {
                                    return ' ' + context.label + ': ₹' + context.parsed.toLocaleString('en-IN');
                                }
                            }
                        }
                    },
                    cutout: '65%'
                }
            });
        });
    </script>
</body>
</html>
