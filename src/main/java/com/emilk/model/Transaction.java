package com.emilk.model;

import java.sql.Timestamp;

/**
 * Transaction — represents a milk dispensing event.
 */
public class Transaction {
    private int    id;
    private int    machineId;
    private String machineCode;      // joined
    private int    customerId;
    private String customerName;     // joined
    private double quantityLtr;
    private double ratePerLtr;
    private double amount;
    private String paymentMode;      // CASH|UPI|CARD|RFID
    private String paymentStatus;    // SUCCESS|FAILED|PENDING
    private String txnRef;
    private Timestamp txnTime;

    public Transaction() {}

    public int       getId()            { return id; }
    public int       getMachineId()     { return machineId; }
    public String    getMachineCode()   { return machineCode; }
    public int       getCustomerId()    { return customerId; }
    public String    getCustomerName()  { return customerName; }
    public double    getQuantityLtr()   { return quantityLtr; }
    public double    getRatePerLtr()    { return ratePerLtr; }
    public double    getAmount()        { return amount; }
    public String    getPaymentMode()   { return paymentMode; }
    public String    getPaymentStatus() { return paymentStatus; }
    public String    getTxnRef()        { return txnRef; }
    public Timestamp getTxnTime()       { return txnTime; }

    public void setId(int id)                        { this.id = id; }
    public void setMachineId(int mid)                { this.machineId = mid; }
    public void setMachineCode(String mc)            { this.machineCode = mc; }
    public void setCustomerId(int cid)               { this.customerId = cid; }
    public void setCustomerName(String cn)           { this.customerName = cn; }
    public void setQuantityLtr(double q)             { this.quantityLtr = q; }
    public void setRatePerLtr(double r)              { this.ratePerLtr = r; }
    public void setAmount(double a)                  { this.amount = a; }
    public void setPaymentMode(String pm)            { this.paymentMode = pm; }
    public void setPaymentStatus(String ps)          { this.paymentStatus = ps; }
    public void setTxnRef(String ref)                { this.txnRef = ref; }
    public void setTxnTime(Timestamp t)              { this.txnTime = t; }
}
