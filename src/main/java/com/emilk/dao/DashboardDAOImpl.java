package com.emilk.dao;

import com.emilk.util.DBConnection;
import org.springframework.stereotype.Repository;

import java.sql.*;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * DashboardDAOImpl — JDBC implementation of DashboardDAO.
 */
@Repository
public class DashboardDAOImpl implements DashboardDAO {

    @Override
    public int getTotalMachines() {
        return countQuery("SELECT COUNT(*) FROM machines");
    }

    @Override
    public int getActiveMachines() {
        return countQuery("SELECT COUNT(*) FROM machines WHERE status = 'ACTIVE'");
    }

    @Override
    public long getTotalTransactions() {
        return countQuery("SELECT COUNT(*) FROM transactions");
    }

    @Override
    public double getTotalRevenue() {
        String sql = "SELECT COALESCE(SUM(amount), 0) FROM transactions WHERE payment_status = 'SUCCESS'";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getDouble(1);
        } catch (SQLException e) {
            throw new RuntimeException("getTotalRevenue failed", e);
        }
        return 0;
    }

    @Override
    public List<Map<String, Object>> getMonthlyRevenue() {
        // Last 12 months, grouped by year-month
        String sql = "SELECT DATE_FORMAT(txn_time, '%b %Y') AS month_label, " +
                "DATE_FORMAT(txn_time, '%Y-%m') AS sort_key, " +
                "COALESCE(SUM(amount), 0) AS revenue " +
                "FROM transactions " +
                "WHERE payment_status = 'SUCCESS' " +
                "  AND txn_time >= DATE_SUB(NOW(), INTERVAL 12 MONTH) " +
                "GROUP BY sort_key, month_label " +
                "ORDER BY sort_key ASC";
        List<Map<String, Object>> result = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("month",   rs.getString("month_label"));
                row.put("revenue", rs.getDouble("revenue"));
                result.add(row);
            }
        } catch (SQLException e) {
            throw new RuntimeException("getMonthlyRevenue failed", e);
        }
        return result;
    }

    @Override
    public List<Map<String, Object>> getDailyTransactions() {
        String sql = "SELECT DATE_FORMAT(txn_time, '%a') AS day_label, " +
                "DATE(txn_time) AS sort_day, " +
                "COUNT(*) AS txn_count " +
                "FROM transactions " +
                "WHERE txn_time >= DATE_SUB(NOW(), INTERVAL 7 DAY) " +
                "GROUP BY sort_day, day_label " +
                "ORDER BY sort_day ASC";
        List<Map<String, Object>> result = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("day",      rs.getString("day_label"));
                row.put("txnCount", rs.getInt("txn_count"));
                result.add(row);
            }
        } catch (SQLException e) {
            throw new RuntimeException("getDailyTransactions failed", e);
        }
        return result;
    }

    // ---- Helper ----
    private int countQuery(String sql) {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            throw new RuntimeException("countQuery failed: " + sql, e);
        }
        return 0;
    }
}
