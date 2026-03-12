package com.emilk.dao;

import java.util.List;
import java.util.Map;

/**
 * ReportDAO — monthly reconciliation data queries.
 */
public interface ReportDAO {

    /**
     * Returns monthly summary for all customers (IDMC_ADMIN view).
     * Each map: customerId, customerName, month, totalQuantity, totalRevenue, txnCount.
     */
    List<Map<String, Object>> getMonthlyReportAll(int year, int month);

    /**
     * Returns monthly summary for a single customer.
     */
    List<Map<String, Object>> getMonthlyReportByCustomer(int customerId, int year, int month);

    /**
     * Customer-wise revenue summary for a given year.
     * Keys: customerName, totalRevenue, totalQuantity, txnCount.
     */
    List<Map<String, Object>> getCustomerRevenueSummary(int year);

    /**
     * Available years that have transaction data.
     */
    List<Integer> getAvailableYears();
}
