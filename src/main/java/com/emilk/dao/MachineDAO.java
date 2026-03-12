package com.emilk.dao;

import com.emilk.model.Machine;
import java.util.List;

/**
 * MachineDAO — CRUD interface for machines.
 */
public interface MachineDAO {
    List<Machine> findAll();
    List<Machine> findByCustomer(int customerId);
    Machine findById(int id);
    int save(Machine m);
    void update(Machine m);
    void delete(int id);
}
