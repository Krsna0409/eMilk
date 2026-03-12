package com.emilk.dao;

import com.emilk.model.Machine;
import com.emilk.util.DBConnection;
import org.springframework.stereotype.Repository;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

@Repository
public class MachineDAOImpl implements MachineDAO {

    private Machine mapRow(ResultSet rs) throws SQLException {
        Machine m = new Machine();
        m.setId(rs.getInt("id"));
        m.setMachineCode(rs.getString("machine_code"));
        m.setLocation(rs.getString("location"));
        m.setCustomerId(rs.getInt("customer_id"));
        m.setCapacityLtr(rs.getDouble("capacity_ltr"));
        m.setStatus(rs.getString("status"));
        Date d = rs.getDate("installed_on");
        if (d != null) m.setInstalledOn(d);
        // customer name via join (optional column)
        try { m.setCustomerName(rs.getString("customer_name")); } catch (SQLException ignored) {}
        return m;
    }

    @Override
    public List<Machine> findAll() {
        List<Machine> list = new ArrayList<>();
        String sql = "SELECT m.*, c.name AS customer_name FROM machines m " +
                     "JOIN customers c ON m.customer_id = c.id ORDER BY m.machine_code";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) { throw new RuntimeException(e); }
        return list;
    }

    @Override
    public List<Machine> findByCustomer(int customerId) {
        List<Machine> list = new ArrayList<>();
        String sql = "SELECT m.*, c.name AS customer_name FROM machines m " +
                     "JOIN customers c ON m.customer_id = c.id WHERE m.customer_id=? ORDER BY m.machine_code";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) { throw new RuntimeException(e); }
        return list;
    }

    @Override
    public Machine findById(int id) {
        String sql = "SELECT m.*, c.name AS customer_name FROM machines m " +
                     "JOIN customers c ON m.customer_id = c.id WHERE m.id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return mapRow(rs);
        } catch (SQLException e) { throw new RuntimeException(e); }
        return null;
    }

    @Override
    public int save(Machine m) {
        String sql = "INSERT INTO machines (machine_code, location, customer_id, capacity_ltr, status, installed_on) " +
                     "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, m.getMachineCode()); ps.setString(2, m.getLocation());
            ps.setInt(3, m.getCustomerId()); ps.setDouble(4, m.getCapacityLtr());
            ps.setString(5, m.getStatus()); ps.setDate(6, m.getInstalledOn());
            ps.executeUpdate();
            ResultSet keys = ps.getGeneratedKeys();
            if (keys.next()) return keys.getInt(1);
        } catch (SQLException e) { throw new RuntimeException(e); }
        return -1;
    }

    @Override
    public void update(Machine m) {
        String sql = "UPDATE machines SET machine_code=?, location=?, customer_id=?, " +
                     "capacity_ltr=?, status=?, installed_on=? WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, m.getMachineCode()); ps.setString(2, m.getLocation());
            ps.setInt(3, m.getCustomerId()); ps.setDouble(4, m.getCapacityLtr());
            ps.setString(5, m.getStatus()); ps.setDate(6, m.getInstalledOn());
            ps.setInt(7, m.getId()); ps.executeUpdate();
        } catch (SQLException e) { throw new RuntimeException(e); }
    }

    @Override
    public void delete(int id) {
        String sql = "DELETE FROM machines WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id); ps.executeUpdate();
        } catch (SQLException e) { throw new RuntimeException(e); }
    }
}
