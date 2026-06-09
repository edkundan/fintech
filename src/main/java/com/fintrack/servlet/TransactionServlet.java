package com.fintrack.servlet;

import com.fintrack.dao.TransactionDAO;
import com.fintrack.model.Transaction;
import com.fintrack.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import java.util.Map;

@WebServlet({"/dashboard", "/transaction"})
public class TransactionServlet extends HttpServlet {
    private final TransactionDAO transactionDAO = new TransactionDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        User user = (User) session.getAttribute("user");
        int userId = user.getId();

        String servletPath = request.getServletPath();
        String action = request.getParameter("action");
        if (action == null) {
            action = servletPath.equals("/dashboard") ? "dashboard" : "list";
        }

        switch (action) {
            case "dashboard":
            case "list":
                showDashboard(request, response, userId);
                break;
            case "new":
                showNewForm(request, response);
                break;
            case "edit":
                showEditForm(request, response, userId);
                break;
            case "delete":
                deleteTransaction(request, response, userId);
                break;
            case "export":
                exportTransactionsToCSV(request, response, userId);
                break;
            default:
                response.sendRedirect(request.getContextPath() + "/dashboard");
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        User user = (User) session.getAttribute("user");
        int userId = user.getId();

        String action = request.getParameter("action");
        if (action == null) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        switch (action) {
            case "insert":
                insertTransaction(request, response, userId);
                break;
            case "update":
                updateTransaction(request, response, userId);
                break;
            case "updateBudget":
                updateBudget(request, response, userId);
                break;
            default:
                response.sendRedirect(request.getContextPath() + "/dashboard");
                break;
        }
    }

    private void showDashboard(HttpServletRequest request, HttpServletResponse response, int userId) 
            throws ServletException, IOException {
        
        String query = request.getParameter("query");
        String type = request.getParameter("type");
        String category = request.getParameter("category");

        // Defaults
        if (type == null) type = "all";
        if (category == null) category = "all";

        List<Transaction> list = transactionDAO.getTransactions(userId, query, type, category);
        double totalIncome = transactionDAO.getTotalIncome(userId);
        double totalExpenses = transactionDAO.getTotalExpenses(userId);
        double netBalance = totalIncome - totalExpenses;

        Map<String, Double> categoryIncome = transactionDAO.getCategoryTotals(userId, "INCOME");
        Map<String, Double> categoryExpense = transactionDAO.getCategoryTotals(userId, "EXPENSE");

        request.setAttribute("transactions", list);
        request.setAttribute("totalIncome", totalIncome);
        request.setAttribute("totalExpenses", totalExpenses);
        request.setAttribute("netBalance", netBalance);
        request.setAttribute("categoryIncome", categoryIncome);
        request.setAttribute("categoryExpense", categoryExpense);
        
        request.setAttribute("query", query);
        request.setAttribute("type", type);
        request.setAttribute("category", category);

        request.getRequestDispatcher("/dashboard.jsp").forward(request, response);
    }

    private void showNewForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.setAttribute("editMode", false);
        request.getRequestDispatcher("/transaction-form.jsp").forward(request, response);
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response, int userId) 
            throws ServletException, IOException {
        
        String idStr = request.getParameter("id");
        if (idStr != null) {
            try {
                int id = Integer.parseInt(idStr);
                Transaction existingTransaction = transactionDAO.getTransactionById(id, userId);
                if (existingTransaction != null) {
                    request.setAttribute("transaction", existingTransaction);
                    request.setAttribute("editMode", true);
                    request.getRequestDispatcher("/transaction-form.jsp").forward(request, response);
                    return;
                }
            } catch (NumberFormatException e) {
                e.printStackTrace();
            }
        }
        response.sendRedirect(request.getContextPath() + "/dashboard");
    }

    private void deleteTransaction(HttpServletRequest request, HttpServletResponse response, int userId) 
            throws IOException {
        
        String idStr = request.getParameter("id");
        if (idStr != null) {
            try {
                int id = Integer.parseInt(idStr);
                transactionDAO.deleteTransaction(id, userId);
            } catch (NumberFormatException e) {
                e.printStackTrace();
            }
        }
        response.sendRedirect(request.getContextPath() + "/dashboard");
    }

    private void insertTransaction(HttpServletRequest request, HttpServletResponse response, int userId) 
            throws ServletException, IOException {
        
        String title = request.getParameter("title");
        String amountStr = request.getParameter("amount");
        String type = request.getParameter("type");
        String category = request.getParameter("category");
        String date = request.getParameter("transactionDate");
        String description = request.getParameter("description");

        double amount = 0;
        boolean hasError = false;

        if (title == null || title.trim().isEmpty() ||
            amountStr == null || amountStr.trim().isEmpty() ||
            type == null || category == null || date == null) {
            
            request.setAttribute("error", "All marked fields are required.");
            hasError = true;
        } else {
            try {
                amount = Double.parseDouble(amountStr);
                if (amount <= 0) {
                    request.setAttribute("error", "Amount must be greater than zero.");
                    hasError = true;
                }
            } catch (NumberFormatException e) {
                request.setAttribute("error", "Invalid amount value.");
                hasError = true;
            }
        }

        if (hasError) {
            request.setAttribute("editMode", false);
            // Re-populate values
            Transaction t = new Transaction(0, userId, title, amount, type, category, date, description, null);
            request.setAttribute("transaction", t);
            request.getRequestDispatcher("/transaction-form.jsp").forward(request, response);
            return;
        }

        Transaction t = new Transaction();
        t.setUserId(userId);
        t.setTitle(title.trim());
        t.setAmount(amount);
        t.setType(type);
        t.setCategory(category);
        t.setTransactionDate(date);
        t.setDescription(description != null ? description.trim() : "");

        boolean success = transactionDAO.addTransaction(t);
        if (success) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
        } else {
            request.setAttribute("error", "Failed to add transaction. Database error.");
            request.setAttribute("editMode", false);
            request.setAttribute("transaction", t);
            request.getRequestDispatcher("/transaction-form.jsp").forward(request, response);
        }
    }

    private void updateTransaction(HttpServletRequest request, HttpServletResponse response, int userId) 
            throws ServletException, IOException {
        
        String idStr = request.getParameter("id");
        String title = request.getParameter("title");
        String amountStr = request.getParameter("amount");
        String type = request.getParameter("type");
        String category = request.getParameter("category");
        String date = request.getParameter("transactionDate");
        String description = request.getParameter("description");

        int id = 0;
        double amount = 0;
        boolean hasError = false;

        try {
            id = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        if (title == null || title.trim().isEmpty() ||
            amountStr == null || amountStr.trim().isEmpty() ||
            type == null || category == null || date == null) {
            
            request.setAttribute("error", "All fields are required.");
            hasError = true;
        } else {
            try {
                amount = Double.parseDouble(amountStr);
                if (amount <= 0) {
                    request.setAttribute("error", "Amount must be greater than zero.");
                    hasError = true;
                }
            } catch (NumberFormatException e) {
                request.setAttribute("error", "Invalid amount value.");
                hasError = true;
            }
        }

        if (hasError) {
            request.setAttribute("editMode", true);
            Transaction t = new Transaction(id, userId, title, amount, type, category, date, description, null);
            request.setAttribute("transaction", t);
            request.getRequestDispatcher("/transaction-form.jsp").forward(request, response);
            return;
        }

        Transaction t = new Transaction();
        t.setId(id);
        t.setUserId(userId);
        t.setTitle(title.trim());
        t.setAmount(amount);
        t.setType(type);
        t.setCategory(category);
        t.setTransactionDate(date);
        t.setDescription(description != null ? description.trim() : "");

        boolean success = transactionDAO.updateTransaction(t);
        if (success) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
        } else {
            request.setAttribute("error", "Failed to update transaction. Database error.");
            request.setAttribute("editMode", true);
            request.setAttribute("transaction", t);
            request.getRequestDispatcher("/transaction-form.jsp").forward(request, response);
        }
    }

    private void exportTransactionsToCSV(HttpServletRequest request, HttpServletResponse response, int userId) 
            throws IOException {
        
        String query = request.getParameter("query");
        String type = request.getParameter("type");
        String category = request.getParameter("category");

        List<Transaction> list = transactionDAO.getTransactions(userId, query, type, category);

        response.setContentType("text/csv");
        response.setHeader("Content-Disposition", "attachment; filename=\"transactions_report.csv\"");

        try (java.io.PrintWriter writer = response.getWriter()) {
            // CSV Header
            writer.println("Date,Title,Type,Category,Amount,Description");

            for (Transaction t : list) {
                String cleanTitle = t.getTitle().replace("\"", "\"\"");
                if (cleanTitle.contains(",") || cleanTitle.contains("\"")) {
                    cleanTitle = "\"" + cleanTitle + "\"";
                }
                String cleanDesc = t.getDescription() != null ? t.getDescription().replace("\"", "\"\"") : "";
                if (cleanDesc.contains(",") || cleanDesc.contains("\"")) {
                    cleanDesc = "\"" + cleanDesc + "\"";
                }

                writer.printf("%s,%s,%s,%s,%.2f,%s\n",
                        t.getTransactionDate(),
                        cleanTitle,
                        t.getType(),
                        t.getCategory(),
                        t.getAmount(),
                        cleanDesc
                );
            }
        }
    }

    private void updateBudget(HttpServletRequest request, HttpServletResponse response, int userId) 
            throws IOException {
        
        String budgetStr = request.getParameter("monthlyBudget");
        if (budgetStr != null) {
            try {
                double budget = Double.parseDouble(budgetStr);
                if (budget >= 0) {
                    com.fintrack.dao.UserDAO userDAO = new com.fintrack.dao.UserDAO();
                    boolean success = userDAO.updateBudget(userId, budget);
                    if (success) {
                        HttpSession session = request.getSession(false);
                        User user = (User) session.getAttribute("user");
                        user.setMonthlyBudget(budget); // Update session object
                    }
                }
            } catch (NumberFormatException e) {
                e.printStackTrace();
            }
        }
        response.sendRedirect(request.getContextPath() + "/dashboard");
    }
}
