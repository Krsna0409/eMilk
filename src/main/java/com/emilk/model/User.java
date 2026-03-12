package com.emilk.model;

/**
 * User — represents a system user (IDMC Admin, Customer Admin, or Operator).
 */
public class User {

    private int    id;
    private String fullName;
    private String email;
    private String password;   // BCrypt hashed  — never expose in views
    private String role;       // IDMC_ADMIN | CUST_ADMIN | USER
    private Integer customerId; // NULL for IDMC_ADMIN
    private boolean active;

    public User() {}

    // ---- Getters ----
    public int     getId()         { return id; }
    public String  getFullName()   { return fullName; }
    public String  getEmail()      { return email; }
    public String  getPassword()   { return password; }
    public String  getRole()       { return role; }
    public Integer getCustomerId() { return customerId; }
    public boolean isActive()      { return active; }

    // ---- Setters ----
    public void setId(int id)                  { this.id = id; }
    public void setFullName(String fullName)   { this.fullName = fullName; }
    public void setEmail(String email)         { this.email = email; }
    public void setPassword(String password)   { this.password = password; }
    public void setRole(String role)           { this.role = role; }
    public void setCustomerId(Integer cid)     { this.customerId = cid; }
    public void setActive(boolean active)      { this.active = active; }

    @Override
    public String toString() {
        return "User{id=" + id + ", email='" + email + "', role='" + role + "'}";
    }
}
