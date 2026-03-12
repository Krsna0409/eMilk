package com.emilk.model;

/**
 * Customer — represents a company/organization that owns milk ATM machines.
 */
public class Customer {
    private int    id;
    private String name;
    private String contactName;
    private String email;
    private String phone;
    private String address;
    private String city;
    private String state;
    private boolean active;

    public Customer() {}

    public int     getId()          { return id; }
    public String  getName()        { return name; }
    public String  getContactName() { return contactName; }
    public String  getEmail()       { return email; }
    public String  getPhone()       { return phone; }
    public String  getAddress()     { return address; }
    public String  getCity()        { return city; }
    public String  getState()       { return state; }
    public boolean isActive()       { return active; }

    public void setId(int id)                     { this.id = id; }
    public void setName(String name)              { this.name = name; }
    public void setContactName(String n)          { this.contactName = n; }
    public void setEmail(String email)            { this.email = email; }
    public void setPhone(String phone)            { this.phone = phone; }
    public void setAddress(String address)        { this.address = address; }
    public void setCity(String city)              { this.city = city; }
    public void setState(String state)            { this.state = state; }
    public void setActive(boolean active)         { this.active = active; }
}
