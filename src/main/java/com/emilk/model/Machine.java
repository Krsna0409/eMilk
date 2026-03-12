package com.emilk.model;

import java.sql.Date;

/**
 * Machine — represents a single milk ATM unit.
 */
public class Machine {
    private int    id;
    private String machineCode;
    private String location;
    private int    customerId;
    private String customerName;   // joined from customers table (read-only)
    private double capacityLtr;
    private String status;         // ACTIVE | INACTIVE | MAINTENANCE
    private Date   installedOn;

    public Machine() {}

    public int     getId()           { return id; }
    public String  getMachineCode()  { return machineCode; }
    public String  getLocation()     { return location; }
    public int     getCustomerId()   { return customerId; }
    public String  getCustomerName() { return customerName; }
    public double  getCapacityLtr()  { return capacityLtr; }
    public String  getStatus()       { return status; }
    public Date    getInstalledOn()  { return installedOn; }

    public void setId(int id)                     { this.id = id; }
    public void setMachineCode(String c)          { this.machineCode = c; }
    public void setLocation(String l)             { this.location = l; }
    public void setCustomerId(int cid)            { this.customerId = cid; }
    public void setCustomerName(String n)         { this.customerName = n; }
    public void setCapacityLtr(double cap)        { this.capacityLtr = cap; }
    public void setStatus(String s)               { this.status = s; }
    public void setInstalledOn(Date d)            { this.installedOn = d; }
}
