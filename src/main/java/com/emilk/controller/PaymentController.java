package com.emilk.controller;

import com.emilk.dao.TransactionDAO;
import com.emilk.model.Transaction;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

/**
 * PaymentController — mock REST endpoint simulating Razorpay payment initiation.
 * POST /api/payment/initiate → { "status": "success", "txnId": "TXN-..." }
 */
@RestController
@RequestMapping("/api/payment")
public class PaymentController {

    @Autowired
    private TransactionDAO transactionDAO;

    /**
     * Mock payment initiation.
     * In a real implementation this would call Razorpay/Paytm SDK.
     */
    @PostMapping("/initiate")
    public Map<String, Object> initiate(
            @RequestParam int    machineId,
            @RequestParam int    customerId,
            @RequestParam double quantityLtr,
            @RequestParam double ratePerLtr,
            @RequestParam(defaultValue = "UPI") String paymentMode) {

        Map<String, Object> response = new HashMap<>();

        try {
            double amount = Math.round(quantityLtr * ratePerLtr * 100.0) / 100.0;
            String txnRef = "TXN-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();

            // Save the transaction record
            Transaction txn = new Transaction();
            txn.setMachineId(machineId);
            txn.setCustomerId(customerId);
            txn.setQuantityLtr(quantityLtr);
            txn.setRatePerLtr(ratePerLtr);
            txn.setAmount(amount);
            txn.setPaymentMode(paymentMode);
            txn.setPaymentStatus("SUCCESS");
            txn.setTxnRef(txnRef);
            int newId = transactionDAO.save(txn);

            response.put("status",  "success");
            response.put("txnId",   txnRef);
            response.put("txnDbId", newId);
            response.put("amount",  amount);
            response.put("message", "Payment processed successfully");
        } catch (Exception e) {
            response.put("status",  "failed");
            response.put("message", e.getMessage());
        }

        return response;
    }
}
