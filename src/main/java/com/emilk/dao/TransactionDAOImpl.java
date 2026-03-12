package com.emilk.dao;

import com.emilk.model.Transaction;
import com.emilk.util.DBConnection;
import org.springframework.stereotype.Repository;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

@Repository
public class TransactionDAOImpl implements TransactionDAO {

    private Transaction mapRow(ResultSet rs) throws SQLException {
        Transaction t = new Transaction();
        t.setId(rs.getInt("id"));
        t.setMachineId(rs.getInt("machine_id"));
        t.setCustomerId(rs.getInt("customer_id"));
        t.setQuantityLtr(rs.getDouble("quantity_ltr"));
        t.setRatePerLtr(rs.getDouble("rate_per_ltr"));
        t.setAmount(rs.getDouble("amount"));
        t.setPaymentMode(rs.getString("payment_mode"));
        t.setPaymentStatus(rs.getString("payment_status"));
        t.setTxnRef(rs.getString("txn_ref"));
        t.setTxnTime(rs.getTimestamp("txn_time"));
        try { t.setMachineCode(rs.getString("machine_code")); } catch (SQLException ignored) {}
        try { t.setCustomerName(rs.getString("customer_name")); } catch (SQLException ignored) {}
        return t;
    }

    private static final String JOIN_SQL =
        "SELECT t.*, m.machine_code, c.name AS customer_name " +
        "FROM transactions t " +
        "JOIN machines m ON t.machine_id = m.id " +
        "JOIN customers c ON t.customer_id = c.id ";

    @Override
    public List<Transaction> findAll() {
        List<Transaction> list = new ArrayList<>();
        String sql = JOIN_SQL + "ORDER BY t.txn_time DESC LIMIT 500";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) { throw new RuntimeException(e); }
        return list;
    }

    @Override
    public List<Transaction> findByCustomer(int customerId) {
        List<Transaction> list = new ArrayList<>();
        String sql = JOIN_SQL + "WHERE t.customer_id=? ORDER BY t.txn_time DESC LIMIT 300";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) { throw new RuntimeException(e); }
        return list;
    }

    @Override
    public List<Transaction> findByMachine(int machineId) {
        List<Transaction> list = new ArrayList<>();
        String sql = JOIN_SQL + "WHERE t.machine_id=? ORDER BY t.txn_time DESC LIMIT 200";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, machineId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) { throw new RuntimeException(e); }
        return list;
    }

    @Override
    public Transaction findById(int id) {
        String sql = JOIN_SQL + "WHERE t.id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapRow(rs);
        } catch (SQLException e) { throw new RuntimeException(e); }
        return null;
    }

    @Override
    public int save(Transaction t) {
        String sql = "INSERT INTO transactions " +
                     "(machine_id, customer_id, quantity_ltr, rate_per_ltr, amount, " +
                     " payment_mode, payment_status, txn_ref) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, t.getMachineId()); ps.setInt(2, t.getCustomerId());
            ps.setDouble(3, t.getQuantityLtr()); ps.setDouble(4, t.getRatePerLtr());
            ps.setDouble(5, t.getAmount()); ps.setString(6, t.getPaymentMode());
            ps.setString(7, t.getPaymentStatus()); ps.setString(8, t.getTxnRef());
            ps.executeUpdate();
            ResultSet keys = ps.getGeneratedKeys();
            if (keys.next()) return keys.getInt(1);
        } catch (SQLException e) { throw new RuntimeException(e); }
        return -1;
    }
}
