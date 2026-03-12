package com.emilk.dao;

import java.util.List;
import java.util.Map;

/**
 * DashboardDAO — read-only queries for the dashboard KPIs and charts.
 */
public interface DashboardDAO {

    int getTotalMachines();
    int getActiveMachines();
    long getTotalTransactions();
    double getTotalRevenue();

    /**
     * Returns a list of 12 maps, one per month (last 12 months).
     * Each map has keys: "month" (label, e.g. "Mar 2025") and "revenue" (double).
     */
    List<Map<String, Object>> getMonthlyRevenue();

    /**
     * Returns a list of 7 maps — last 7 days.
     * Keys: "day" (label, e.g. "Mon") and "txnCount" (int).
     */
    List<Map<String, Object>> getDailyTransactions();
}
