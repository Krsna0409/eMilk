package com.emilk.dao;

import com.emilk.util.DBConnection;
import org.springframework.stereotype.Repository;

import java.sql.*;
import java.util.*;

/**
 * ReportDAOImpl — JDBC implementation for reports.
 */
@Repository
public class ReportDAOImpl implements ReportDAO {

    @Override
    public List<Map<String, Object>> getMonthlyReportAll(int year, int month) {
        String sql =
            "SELECT c.id AS customer_id, c.name AS customer_name, " +
            "  COUNT(t.id) AS txn_count, " +
            "  COALESCE(SUM(t.quantity_ltr), 0) AS total_quantity, " +
            "  COALESCE(SUM(t.amount), 0)        AS total_revenue " +
            "FROM customers c " +
            "LEFT JOIN transactions t " +
            "  ON t.customer_id = c.id " +
            "  AND YEAR(t.txn_time) = ? " +
            "  AND MONTH(t.txn_time) = ? " +
            "  AND t.payment_status = 'SUCCESS' " +
            "WHERE c.is_active = 1 " +
            "GROUP BY c.id, c.name " +
            "ORDER BY total_revenue DESC";
        return runQuery(sql, year, month);
    }

    @Override
    public List<Map<String, Object>> getMonthlyReportByCustomer(int customerId, int year, int month) {
        String sql =
            "SELECT m.machine_code, m.location, " +
            "  COUNT(t.id) AS txn_count, " +
            "  COALESCE(SUM(t.quantity_ltr), 0) AS total_quantity, " +
            "  COALESCE(SUM(t.amount), 0)        AS total_revenue " +
            "FROM machines m " +
            "LEFT JOIN transactions t " +
            "  ON t.machine_id = m.id " +
            "  AND YEAR(t.txn_time) = ? " +
            "  AND MONTH(t.txn_time) = ? " +
            "  AND t.payment_status = 'SUCCESS' " +
            "WHERE m.customer_id = ? " +
            "GROUP BY m.id, m.machine_code, m.location " +
            "ORDER BY total_revenue DESC";
        List<Map<String, Object>> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, year);
            ps.setInt(2, month);
            ps.setInt(3, customerId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("machineCode",   rs.getString("machine_code"));
                row.put("location",      rs.getString("location"));
                row.put("txnCount",      rs.getInt("txn_count"));
                row.put("totalQuantity", rs.getDouble("total_quantity"));
                row.put("totalRevenue",  rs.getDouble("total_revenue"));
                list.add(row);
            }
        } catch (SQLException e) { throw new RuntimeException(e); }
        return list;
    }

    @Override
    public List<Map<String, Object>> getCustomerRevenueSummary(int year) {
        String sql =
            "SELECT c.name AS customer_name, " +
            "  COUNT(t.id) AS txn_count, " +
            "  COALESCE(SUM(t.quantity_ltr), 0) AS total_quantity, " +
            "  COALESCE(SUM(t.amount), 0)        AS total_revenue " +
            "FROM customers c " +
            "LEFT JOIN transactions t " +
            "  ON t.customer_id = c.id " +
            "  AND YEAR(t.txn_time) = ? " +
            "  AND t.payment_status = 'SUCCESS' " +
            "WHERE c.is_active = 1 " +
            "GROUP BY c.id, c.name " +
            "ORDER BY total_revenue DESC";
        List<Map<String, Object>> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, year);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("customerName",  rs.getString("customer_name"));
                row.put("txnCount",      rs.getInt("txn_count"));
                row.put("totalQuantity", rs.getDouble("total_quantity"));
                row.put("totalRevenue",  rs.getDouble("total_revenue"));
                list.add(row);
            }
        } catch (SQLException e) { throw new RuntimeException(e); }
        return list;
    }

    @Override
    public List<Integer> getAvailableYears() {
        String sql = "SELECT DISTINCT YEAR(txn_time) AS yr FROM transactions ORDER BY yr DESC";
        List<Integer> years = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) years.add(rs.getInt("yr"));
        } catch (SQLException e) { throw new RuntimeException(e); }
        // Always include current year even if no transactions yet
        int currentYear = java.util.Calendar.getInstance().get(java.util.Calendar.YEAR);
        if (!years.contains(currentYear)) years.add(0, currentYear);
        return years;
    }

    // Helper — runs a 2-param (year, month) query
    private List<Map<String, Object>> runQuery(String sql, int year, int month) {
        List<Map<String, Object>> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, year);
            ps.setInt(2, month);
            ResultSet rs = ps.executeQuery();
            ResultSetMetaData meta = rs.getMetaData();
            int cols = meta.getColumnCount();
            while (rs.next()) {
                Map<String, Object> row = new LinkedHashMap<>();
                for (int i = 1; i <= cols; i++) {
                    row.put(meta.getColumnLabel(i), rs.getObject(i));
                }
                list.add(row);
            }
        } catch (SQLException e) { throw new RuntimeException(e); }
        return list;
    }
}
