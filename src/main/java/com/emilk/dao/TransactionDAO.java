package com.emilk.dao;

import com.emilk.model.Transaction;
import java.util.List;

/**
 * TransactionDAO — read and write transaction records.
 */
public interface TransactionDAO {
    List<Transaction> findAll();
    List<Transaction> findByCustomer(int customerId);
    List<Transaction> findByMachine(int machineId);
    Transaction findById(int id);
    int save(Transaction t);
}
