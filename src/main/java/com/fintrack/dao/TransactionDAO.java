package com.fintrack.dao;

import com.fintrack.model.Transaction;
import com.fintrack.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class TransactionDAO {

    /**
     * Adds a new transaction to the database.
     */
    public boolean addTransaction(Transaction t) {
        String query = "INSERT INTO transactions (user_id, title, amount, type, category, transaction_date, description) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {
            
            ps.setInt(1, t.getUserId());
            ps.setString(2, t.getTitle());
            ps.setDouble(3, t.getAmount());
            ps.setString(4, t.getType());
            ps.setString(5, t.getCategory());
            ps.setString(6, t.getTransactionDate());
            ps.setString(7, t.getDescription());

            int result = ps.executeUpdate();
            return result > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Updates an existing transaction.
     */
    public boolean updateTransaction(Transaction t) {
        String query = "UPDATE transactions SET title = ?, amount = ?, type = ?, category = ?, transaction_date = ?, description = ? WHERE id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {
            
            ps.setString(1, t.getTitle());
            ps.setDouble(2, t.getAmount());
            ps.setString(3, t.getType());
            ps.setString(4, t.getCategory());
            ps.setString(5, t.getTransactionDate());
            ps.setString(6, t.getDescription());
            ps.setInt(7, t.getId());
            ps.setInt(8, t.getUserId());

            int result = ps.executeUpdate();
            return result > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Deletes a transaction.
     */
    public boolean deleteTransaction(int transactionId, int userId) {
        String query = "DELETE FROM transactions WHERE id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {
            
            ps.setInt(1, transactionId);
            ps.setInt(2, userId);

            int result = ps.executeUpdate();
            return result > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Retrieves a specific transaction.
     */
    public Transaction getTransactionById(int id, int userId) {
        String query = "SELECT * FROM transactions WHERE id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {
            
            ps.setInt(1, id);
            ps.setInt(2, userId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Transaction t = new Transaction();
                    t.setId(rs.getInt("id"));
                    t.setUserId(rs.getInt("user_id"));
                    t.setTitle(rs.getString("title"));
                    t.setAmount(rs.getDouble("amount"));
                    t.setType(rs.getString("type"));
                    t.setCategory(rs.getString("category"));
                    t.setTransactionDate(rs.getString("transaction_date"));
                    t.setDescription(rs.getString("description"));
                    t.setCreatedAt(rs.getTimestamp("created_at"));
                    return t;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Fetches all transactions for a user, applying optional filters.
     */
    public List<Transaction> getTransactions(int userId, String search, String type, String category) {
        List<Transaction> list = new ArrayList<>();
        StringBuilder query = new StringBuilder("SELECT * FROM transactions WHERE user_id = ?");
        
        if (search != null && !search.trim().isEmpty()) {
            query.append(" AND (title LIKE ? OR description LIKE ?)");
        }
        if (type != null && !type.trim().isEmpty() && !type.equalsIgnoreCase("all")) {
            query.append(" AND type = ?");
        }
        if (category != null && !category.trim().isEmpty() && !category.equalsIgnoreCase("all")) {
            query.append(" AND category = ?");
        }
        query.append(" ORDER BY transaction_date DESC, id DESC");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query.toString())) {
            
            int index = 1;
            ps.setInt(index++, userId);

            if (search != null && !search.trim().isEmpty()) {
                String likePattern = "%" + search.trim() + "%";
                ps.setString(index++, likePattern);
                ps.setString(index++, likePattern);
            }
            if (type != null && !type.trim().isEmpty() && !type.equalsIgnoreCase("all")) {
                ps.setString(index++, type.toUpperCase());
            }
            if (category != null && !category.trim().isEmpty() && !category.equalsIgnoreCase("all")) {
                ps.setString(index++, category);
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Transaction t = new Transaction();
                    t.setId(rs.getInt("id"));
                    t.setUserId(rs.getInt("user_id"));
                    t.setTitle(rs.getString("title"));
                    t.setAmount(rs.getDouble("amount"));
                    t.setType(rs.getString("type"));
                    t.setCategory(rs.getString("category"));
                    t.setTransactionDate(rs.getString("transaction_date"));
                    t.setDescription(rs.getString("description"));
                    t.setCreatedAt(rs.getTimestamp("created_at"));
                    list.add(t);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Sum of all INCOME transactions for a user.
     */
    public double getTotalIncome(int userId) {
        String query = "SELECT SUM(amount) AS total FROM transactions WHERE user_id = ? AND type = 'INCOME'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {
            
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble("total");
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    /**
     * Sum of all EXPENSE transactions for a user.
     */
    public double getTotalExpenses(int userId) {
        String query = "SELECT SUM(amount) AS total FROM transactions WHERE user_id = ? AND type = 'EXPENSE'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {
            
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble("total");
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    /**
     * Returns transaction totals grouped by Category.
     * This is useful for building simple dashboard analytics.
     */
    public Map<String, Double> getCategoryTotals(int userId, String type) {
        Map<String, Double> map = new HashMap<>();
        String query = "SELECT category, SUM(amount) AS total FROM transactions WHERE user_id = ? AND type = ? GROUP BY category";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {
            
            ps.setInt(1, userId);
            ps.setString(2, type.toUpperCase());
            
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    map.put(rs.getString("category"), rs.getDouble("total"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return map;
    }
}
