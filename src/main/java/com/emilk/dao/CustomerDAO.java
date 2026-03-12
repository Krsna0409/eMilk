package com.emilk.dao;

import com.emilk.model.Customer;
import java.util.List;

/**
 * CustomerDAO — CRUD interface for customers.
 */
public interface CustomerDAO {
    List<Customer> findAll();
    Customer findById(int id);
    int save(Customer c);
    void update(Customer c);
    void delete(int id);
}
